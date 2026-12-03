--[[
    CooldownCompanion - Core/EntryRuntime
    Shared cooldown runtime helpers for display entries.
    Cooldown only: aura display runs through Core/AuraDisplay.lua (12.1 AuraContainer).
]]

local ADDON_NAME, ST = ...
local CooldownCompanion = ST.Addon
local CooldownLogic = ST.CooldownLogic
local IsNoCooldownSpell = ST.IsNoCooldownSpell
local HasPositiveResourceGateCost = ST.HasPositiveResourceGateCost

local ipairs = ipairs
local wipe = wipe
local issecretvalue = issecretvalue

local COOLDOWN_STATE_READY = CooldownLogic.STATE_READY
local COOLDOWN_STATE_GCD = CooldownLogic.STATE_GCD
local COOLDOWN_STATE_COOLDOWN = CooldownLogic.STATE_COOLDOWN
local CHARGE_STATE_FULL = CooldownLogic.CHARGE_STATE_FULL
local CHARGE_STATE_MISSING = CooldownLogic.CHARGE_STATE_MISSING
local CHARGE_STATE_ZERO = CooldownLogic.CHARGE_STATE_ZERO
-- Reusable scratch opts — single call site each; wiped immediately before
-- each fill, so a previous call can never leak values into the next one
-- even if an error aborts an update mid-call.
local buttonSpellCooldownLaneOpts = {}

local EntryRuntime = ST.EntryRuntime or {}
ST.EntryRuntime = EntryRuntime

-- Hidden scratch CooldownFrame for probing DurationObject activity: feed the
-- object to a Cooldown widget and read IsShown().
local scratchParent = CreateFrame("Frame")
scratchParent:Hide()
local scratchCooldown = CreateFrame("Cooldown", nil, scratchParent, "CooldownFrameTemplate")

-- Returns true/false, or nil when the client will not say. Since 12.1.7 the
-- widget's IsShown() can come back secret (first seen 2026-12-02, build
-- 71240), and IsZero() is secret for a duration built from secret values.
-- Never return a secret: every caller stores or branches on the answer, so
-- each one falls back to a NeverSecret field (SpellChargeInfo.isActive,
-- SpellCooldownInfo.isActive / isOnGCD) when this returns nil.
local function DurationObjectShowsCooldown(durationObj)
    if not durationObj then return false end
    scratchCooldown:SetCooldownFromDurationObject(durationObj)
    local shown = scratchCooldown:IsShown()
    -- Reset AFTER reading, and with Clear(): SetCooldown(0, 0) does not
    -- auto-hide a CooldownFrame (see CooldownUpdate.lua's compact-mode hide
    -- comment), so on its own it could leave the widget shown and let a later
    -- probe read this call's result instead of its own.
    scratchCooldown:SetCooldown(0, 0)
    scratchCooldown:Clear()
    if not issecretvalue(shown) then return shown end
    local isZero = durationObj:IsZero()
    if not issecretvalue(isZero) then return not isZero end
    return nil
end
EntryRuntime.DurationObjectShowsCooldown = DurationObjectShowsCooldown

-- Charge recharge activity for a charge-info table (C_Spell.GetSpellCharges):
-- the duration probe when it answers, otherwise the NeverSecret isActive.
local function ChargeDurationShowsCooldown(durationObj, chargeInfo)
    local shown = DurationObjectShowsCooldown(durationObj)
    if shown == nil then
        shown = chargeInfo ~= nil and chargeInfo.isActive == true
    end
    return shown
end
EntryRuntime.ChargeDurationShowsCooldown = ChargeDurationShowsCooldown

-- Cooldown activity for a cooldown-info table (C_Spell.GetSpellCooldown or
-- C_ActionBar.GetActionCooldown). Returns shown, realShown, where realShown
-- ignores the GCD. When the probe cannot answer, isActive stands in for
-- shown, and an active cooldown that is not the GCD counts as real.
-- slot: read the info from this action slot, only if the probe cannot answer.
local function CooldownDurationsShowCooldown(durationObj, realDurationObj, info, slot)
    local shown = DurationObjectShowsCooldown(durationObj)
    local realShown = DurationObjectShowsCooldown(realDurationObj)
    if shown == nil or realShown == nil then
        if slot then
            info = C_ActionBar.GetActionCooldown(slot)
        end
        local active = info ~= nil and info.isActive == true
        if shown == nil then
            shown = active
        end
        if realShown == nil then
            realShown = active and info.isOnGCD ~= true
        end
    end
    return shown, realShown
end

local function IsSpellCooldownDeferred(info)
    if not info or info.isEnabled ~= false or info.isActive == true then
        return false
    end

    if info.isOnGCD == true then
        return false
    end

    local recoveryTime = info.timeUntilEndOfStartRecovery
    if recoveryTime == nil then
        return true
    end

    if issecretvalue(recoveryTime) then
        -- Secret recovery values are unreadable in restricted states; when they
        -- coincide with the GCD the earlier guard already classifies them as
        -- recovery-only. Outside that case, keep the existing deferred-cooldown
        -- behavior until a concrete counterexample is observed in game.
        return true
    end

    return recoveryTime <= 0
end

local actionSlotSeenScratch = {}
-- Reusable probe/lane scratch tables, wiped at the start of every fill; each
-- keeps its previous fill's contents (including Blizzard info/duration/charge
-- references) until then. The two probe scratches must stay separate tables:
-- ProbeActionSlotCooldownForSpell fills actionSlotCooldownProbeScratch while
-- MergeActionSlotProbe reads from actionSlotProbeScratch, so sharing one
-- table would wipe the merged result mid-probe.
local actionSlotProbeScratch = {}
local actionSlotCooldownProbeScratch = {}
local spellCooldownLaneResultScratch = {}

local function MergeActionSlotProbe(result, probe)
    if probe.sawAnySlot then result.sawAnySlot = true end
    if probe.sawUnknown then result.sawUnknown = true end
    if probe.slot and not result.slot then result.slot = probe.slot end
    if probe.matchedSpellID and not result.matchedSpellID then result.matchedSpellID = probe.matchedSpellID end
    if probe.shown ~= nil then result.shown = probe.shown end
    if probe.realShown ~= nil then result.realShown = probe.realShown end
    if probe.durationObj then result.durationObj = result.durationObj or probe.durationObj end
    if probe.realDurationObj then result.realDurationObj = result.realDurationObj or probe.realDurationObj end
    if probe.shown or probe.realShown then
        result.shown = probe.shown == true
        result.durationObj = probe.durationObj or result.durationObj
        result.realShown = probe.realShown == true
        result.realDurationObj = probe.realDurationObj or result.realDurationObj
        result.slot = probe.slot or result.slot
        result.matchedSpellID = probe.matchedSpellID or result.matchedSpellID
        return true
    end
    return false
end

-- Returns a module-local scratch table. Read it only synchronously in the
-- current probe/merge path; never retain it across calls.
local function ProbeActionSlotsForSpellID(spellID)
    local result = actionSlotProbeScratch
    wipe(result)

    if not spellID then return result end

    local slots = C_ActionBar.FindSpellActionButtons(spellID)
    if not slots then return result end

    for _, slot in ipairs(slots) do
        if not actionSlotSeenScratch[slot] then
            actionSlotSeenScratch[slot] = true
            result.sawAnySlot = true
            result.slot = result.slot or slot
            result.matchedSpellID = result.matchedSpellID or spellID

            local durationObj = C_ActionBar.GetActionCooldownDuration(slot)
            local realDurationObj = C_ActionBar.GetActionCooldownDuration(slot, true)
            local shown, realShown = CooldownDurationsShowCooldown(
                durationObj, realDurationObj, nil, slot)
            if not realDurationObj then
                realShown = nil
            end

            if shown or realShown then
                result.shown = shown == true
                result.durationObj = durationObj
                result.realShown = realShown == true
                result.realDurationObj = realDurationObj
                result.slot = slot
                result.matchedSpellID = spellID
                return result
            end
        end
    end

    if result.sawAnySlot then
        result.shown = false
    end

    return result
end
-- Returns a module-local scratch table. Read it only synchronously in the
-- current update/probe path; never retain it across ticks/events.
local function ProbeActionSlotCooldownForSpell(baseSpellID, displaySpellID)
    local result = actionSlotCooldownProbeScratch
    wipe(result)

    if not baseSpellID then return result end

    wipe(actionSlotSeenScratch)

    if MergeActionSlotProbe(result, ProbeActionSlotsForSpellID(baseSpellID)) then
        return result
    end

    if displaySpellID and displaySpellID ~= baseSpellID then
        if MergeActionSlotProbe(result, ProbeActionSlotsForSpellID(displaySpellID)) then
            return result
        end
    end

    if result.sawAnySlot and not result.sawUnknown then
        result.shown = false
        result.realShown = false
    end

    return result
end

-- Resolve the action-slot probe state cached on a lane result, re-probing when
-- the lane stored none (nil slotProbeShown means "not probed"). Returns
-- shown, realShown; both nil when no action slot matches the spell.
local function ResolveSlotProbeShown(result, baseSpellID, cooldownSpellID)
    local probeShown = result and result.slotProbeShown
    local probeRealShown = result and result.slotProbeRealShown
    if probeShown == nil then
        local slotProbe = ProbeActionSlotCooldownForSpell(baseSpellID, cooldownSpellID)
        probeShown = slotProbe.shown
        probeRealShown = slotProbe.realShown
    end
    return probeShown, probeRealShown
end
EntryRuntime.ResolveSlotProbeShown = ResolveSlotProbeShown

-- Returns a module-local scratch table. Read it only synchronously within the
-- current button update; never retain it across ticks/events.
local function EvaluateSpellCooldownLane(spellID, secrecy, baseSpellID, options)
    local result = spellCooldownLaneResultScratch
    wipe(result)
    result.spellID = spellID
    result.fetchOk = false
    result.state = COOLDOWN_STATE_READY
    result.source = "ready"
    result.realCooldownShown = false
    result.isOnGCD = false
    result.deferred = false

    if not spellID then
        return result
    end

    options = options or {}
    local suppressCooldownSurface = options.suppressCooldownSurface == true

    local info = C_Spell.GetSpellCooldown(spellID)
    result.info = info
    if not info then
        if secrecy ~= 0 and not suppressCooldownSurface then
            local slotProbe = ProbeActionSlotCooldownForSpell(baseSpellID or spellID, spellID)
            if slotProbe.shown ~= nil then
                result.fetchOk = true
                result.normalCooldownShown = slotProbe.shown == true
                result.realCooldownShown = slotProbe.realShown == true
                result.durationObj = slotProbe.durationObj
                result.realDurationObj = slotProbe.realDurationObj
                result.slotProbeShown = slotProbe.shown
                result.slotProbeRealShown = slotProbe.realShown
                if result.realCooldownShown and slotProbe.realDurationObj then
                    result.state = COOLDOWN_STATE_COOLDOWN
                    result.source = "action-slot-real-no-spell-info"
                    result.renderDurationObj = slotProbe.realDurationObj
                    result.isOnGCD = CooldownCompanion._gcdActive == true
                elseif slotProbe.shown and slotProbe.durationObj then
                    result.source = "action-slot-gcd-no-spell-info"
                    result.presentationState = COOLDOWN_STATE_GCD
                    result.renderDurationObj = slotProbe.durationObj
                    result.isOnGCD = true
                end
            end
        end
        return result
    end

    result.fetchOk = true
    result.isOnGCD = info.isOnGCD or false
    result.deferred = not suppressCooldownSurface and IsSpellCooldownDeferred(info) or false

    if info.isActive and not suppressCooldownSurface then
        result.durationObj = C_Spell.GetSpellCooldownDuration(spellID)
        result.realDurationObj = C_Spell.GetSpellCooldownDuration(spellID, true)
        result.normalCooldownShown, result.realCooldownShown =
            CooldownDurationsShowCooldown(result.durationObj, result.realDurationObj, info)
    end

    if suppressCooldownSurface then
        if result.isOnGCD == true and CooldownCompanion._gcdDurationObj then
            result.source = "resource-gated-gcd"
            result.presentationState = COOLDOWN_STATE_GCD
            result.renderDurationObj = CooldownCompanion._gcdDurationObj
        else
            result.source = "resource-gated-no-cooldown"
        end
        return result
    elseif result.deferred then
        result.state = COOLDOWN_STATE_COOLDOWN
        result.source = "spell-deferred"
    elseif result.realCooldownShown and result.realDurationObj then
        result.state = COOLDOWN_STATE_COOLDOWN
        result.source = "spell-real-ignore-gcd"
        result.renderDurationObj = result.realDurationObj
    elseif CooldownLogic.IsSpellGCDOnly(info, result.normalCooldownShown, result.realCooldownShown) then
        result.source = "spell-gcd"
        result.presentationState = COOLDOWN_STATE_GCD
        result.renderDurationObj = result.durationObj or CooldownCompanion._gcdDurationObj
    end

    local needsRealCooldownFallback = result.state ~= COOLDOWN_STATE_COOLDOWN
        and (result.isOnGCD == true
            or result.normalCooldownShown == true
            or options.allowActionSlotReadyFallback == true)

    if needsRealCooldownFallback
        and options.allowActionSlotRealFallback then
        local slotProbe = ProbeActionSlotCooldownForSpell(baseSpellID or spellID, spellID)
        if slotProbe.realShown == true and slotProbe.realDurationObj then
            result.slotProbeShown = slotProbe.shown
            result.slotProbeRealShown = slotProbe.realShown
            result.normalCooldownShown = slotProbe.shown == true or result.normalCooldownShown
            result.realCooldownShown = true
            result.durationObj = slotProbe.durationObj or result.durationObj
            result.realDurationObj = slotProbe.realDurationObj
            result.state = COOLDOWN_STATE_COOLDOWN
            result.source = "action-slot-real-fallback"
            result.renderDurationObj = slotProbe.realDurationObj
        end
    end

    return result
end
-- Returns the spell cooldown lane scratch; read only synchronously in the
-- current button update and never retain across ticks/events.
local function EvaluateButtonSpellCooldown(buttonData, cooldownSpellId, noCooldown, resourceGateCost, baseNoCooldown, baseResourceGateCost)
    local resourceGatedNoCooldown = noCooldown == true
        and (resourceGateCost == true
            or (cooldownSpellId ~= buttonData.id
                and baseNoCooldown == true
                and baseResourceGateCost == true))
    local allowActionSlotRealFallback = buttonData.hasCharges ~= true
        and (noCooldown ~= true
            or (cooldownSpellId ~= buttonData.id and baseNoCooldown ~= true))
    local allowActionSlotReadyFallback = allowActionSlotRealFallback
        and cooldownSpellId ~= buttonData.id

    wipe(buttonSpellCooldownLaneOpts)
    buttonSpellCooldownLaneOpts.allowActionSlotRealFallback = allowActionSlotRealFallback
    buttonSpellCooldownLaneOpts.allowActionSlotReadyFallback = allowActionSlotReadyFallback
    buttonSpellCooldownLaneOpts.suppressCooldownSurface = resourceGatedNoCooldown == true
    return EvaluateSpellCooldownLane(cooldownSpellId, buttonData._cooldownSecrecy, buttonData.id, buttonSpellCooldownLaneOpts)
end
EntryRuntime.EvaluateButtonSpellCooldown = EvaluateButtonSpellCooldown

local function ResolveCachedSpellBooleanState(owner, spellID, valueKey, spellKey, resolver)
    -- No early-out on a nil spellID: the resolvers tolerate nil, and caching
    -- the answer (keyed on nil) keeps the owner fields fresh instead of
    -- silently retaining the previous spell's classification.
    if owner and owner[valueKey] ~= nil and owner[spellKey] == spellID then
        return owner[valueKey] == true
    end

    local value = resolver(spellID)
    if owner then
        owner[spellKey] = spellID
        owner[valueKey] = value
    end
    return value
end

-- No-cooldown and resource-gate traits for the base spell and the live
-- (override) spell, each cached against the spell it was read for.
function EntryRuntime.ResolveSpellTraits(owner, baseSpellID, spellID)
    ResolveCachedSpellBooleanState(owner, baseSpellID,
        "_baseNoCooldown", "_baseNoCooldownSpellId", IsNoCooldownSpell)
    ResolveCachedSpellBooleanState(owner, baseSpellID,
        "_baseResourceGateCost", "_baseResourceGateCostSpellId", HasPositiveResourceGateCost)
    ResolveCachedSpellBooleanState(owner, spellID,
        "_noCooldown", "_noCooldownSpellId", IsNoCooldownSpell)
    ResolveCachedSpellBooleanState(owner, spellID,
        "_resourceGateCost", "_resourceGateCostSpellId", HasPositiveResourceGateCost)
end

-- notApplicable: what the walk stores for entries the traits do not apply to
-- (false); resets pass nothing and leave nil.
function EntryRuntime.ClearSpellTraitCaches(owner, notApplicable)
    owner._noCooldown = notApplicable
    owner._noCooldownSpellId = nil
    owner._baseNoCooldown = nil
    owner._baseNoCooldownSpellId = nil
    owner._resourceGateCost = notApplicable
    owner._resourceGateCostSpellId = nil
    owner._baseResourceGateCost = nil
    owner._baseResourceGateCostSpellId = nil
end

function EntryRuntime.RecordChargeSpent(owner)
    if not owner then return end
    if not owner._chargeRecharging then
        owner._chargesSpent = 1
    else
        owner._chargesSpent = (owner._chargesSpent or 0) + 1
    end
end

-- Single charge-state classifier for the button tick (via the
-- ResolveChargeState adapter in CooldownUpdate).
-- readableCharges: plain (non-secret) current charge count, or nil when the
-- count is unreadable; nil routes to the confirmation/recharge fallback.
-- Owner-specific input policy (e.g. stack-quantity items) stays in the
-- adapters; this classifier only speaks charges.
local function ClassifyChargeState(readableCharges, maxCharges, zeroConfirmed, chargeRecharging)
    if readableCharges ~= nil then
        if readableCharges <= 0 then
            return CHARGE_STATE_ZERO
        end
        if maxCharges and maxCharges > 0 then
            if readableCharges >= maxCharges then
                return CHARGE_STATE_FULL
            end
            return CHARGE_STATE_MISSING
        end
        return CHARGE_STATE_FULL
    end

    if zeroConfirmed == true then
        return CHARGE_STATE_ZERO
    end
    if chargeRecharging == true then
        return CHARGE_STATE_MISSING
    end
    if chargeRecharging == false then
        return CHARGE_STATE_FULL
    end
    return nil
end
EntryRuntime.ClassifyChargeState = ClassifyChargeState

-- Shared zero-charge confirmation heuristic. mainCDShown is the raw "main
-- cooldown sweep shown" signal; the regular-cooldown surface is not
-- charge-aware and can show during per-cast lockouts and recharge, so while
-- the charge count is unreadable (countUnreadable), cast-history evidence
-- (owner._chargesSpent) suppresses the zero claim when it says charges remain.
local function ResolveZeroChargesConfirmed(owner, mainCDShown, countUnreadable, maxCharges, spellCooldownInfo)
    local zeroConfirmed = mainCDShown == true
    -- Owner-approved recovery heuristic: the live Fire Blast trace showed
    -- brief start-recovery lockouts surviving ignoreGCD with no active category.
    -- They do not establish zero charges, even after the cast counter reaches max.
    -- Keep category-backed, deferred, and ambiguous cooldown evidence unchanged.
    if zeroConfirmed and countUnreadable and maxCharges and maxCharges > 1
            and spellCooldownInfo and spellCooldownInfo.isActive == true
            and spellCooldownInfo.isEnabled == true and spellCooldownInfo.isOnGCD ~= true then
        local category = spellCooldownInfo.activeCategory
        if not issecretvalue(category) and category == nil then
            local recovery = spellCooldownInfo.timeUntilEndOfStartRecovery
            if issecretvalue(recovery) or (type(recovery) == "number" and recovery > 0) then
                return false
            end
        end
    end
    if zeroConfirmed and countUnreadable and owner then
        local spent = owner._chargesSpent
        if maxCharges and maxCharges > 1 and spent and spent < maxCharges then
            zeroConfirmed = false
        end
    end
    return zeroConfirmed
end
EntryRuntime.ResolveZeroChargesConfirmed = ResolveZeroChargesConfirmed
