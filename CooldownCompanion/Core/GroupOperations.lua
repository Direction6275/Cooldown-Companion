--[[
    CooldownCompanion - GroupOperations
    Group refresh, availability rebuilding, dormant frames, and runtime coordination.

    Part of the GroupOperations family; see its ordered block in the addon TOC.
    Public methods attach to ST.Addon; local state stays with its owner.
]]

local ADDON_NAME, ST = ...
local CooldownCompanion = ST.Addon
local pairs = pairs
local ipairs = ipairs
local type = type
local UnitExists = UnitExists
local UnitCanAttack = UnitCanAttack
local InCombatLockdown = InCombatLockdown
local GetTime = GetTime

local function ClearButtonVisualState(button)
    local clear = ST._ClearButtonVisualState
    if clear then
        clear(button)
    end
end

local function UnregisterKeyPressHighlightFrame(frame)
    local unregisterButton = ST._UnregisterKeyPressHighlightButton
    if not (unregisterButton and frame and frame.buttons) then return end
    for _, button in ipairs(frame.buttons) do
        unregisterButton(button)
    end
end

-- A returning panel missed every keybind change made while it was parked
-- (OnKeybindsChanged walks live frames), so its key text and key press
-- highlight cache are both caught up here.
local function RefreshKeybindFrame(frame)
    local refreshKeybind = ST._RefreshButtonKeybind
    local refreshButton = ST._RefreshKeyPressHighlightEnrollment
    if not (frame and frame.buttons) then return end
    if not (refreshKeybind or refreshButton) then return end

    for _, button in ipairs(frame.buttons) do
        if refreshKeybind then
            refreshKeybind(button, button.buttonData)
        else
            refreshButton(button)
        end
    end
end

local function GetFrameName(frame)
    if not frame then
        return nil
    end
    if frame.GetName then
        return frame:GetName()
    end
    if frame.groupId then
        return "CooldownCompanionGroup" .. frame.groupId
    end
    return frame.name
end

local function GetCurrentAnchorTargetName(frame)
    if not frame then
        return nil
    end
    if frame.anchoredToParent then
        return GetFrameName(frame.anchoredToParent)
    end
    if frame.GetPoint then
        local _, relativeFrame = frame:GetPoint(1)
        return GetFrameName(relativeFrame)
    end
    return frame.relativeTo
end

local function IsFrameAnchoredToSavedTarget(frame, anchor)
    local relativeTo = type(anchor) == "table" and anchor.relativeTo or nil
    if not relativeTo or relativeTo == "UIParent" then
        return true
    end
    return GetCurrentAnchorTargetName(frame) == relativeTo
end

local function GetPanelAnchorDepth(groups, groupId, visiting)
    visiting = visiting or {}
    if visiting[groupId] then
        return 0
    end
    visiting[groupId] = true

    local group = groups and groups[groupId]
    local relativeTo = CooldownCompanion:GetActivePanelAnchorRelativeTo(group)
    local kind, targetGroupId = CooldownCompanion:ParseAddonAnchorFrameName(relativeTo)
    if kind ~= "group" then
        visiting[groupId] = nil
        return 0
    end

    local target = groups[targetGroupId]
    if not (target and target.parentContainerId) then
        visiting[groupId] = nil
        return 0
    end

    local depth = GetPanelAnchorDepth(groups, targetGroupId, visiting) + 1
    visiting[groupId] = nil
    return depth
end

ST.LOAD_CONDITION_OPTIONS = ST.LOAD_CONDITION_OPTIONS or {
    { key = "raid",          label = "Raid" },
    { key = "dungeon",       label = "Dungeon" },
    { key = "delve",         label = "Delve" },
    { key = "battleground",  label = "Battleground" },
    { key = "arena",         label = "Arena" },
    { key = "openWorld",     label = "Open World" },
    { key = "rested",        label = "Rested Area" },
    { key = "petBattle",     label = "Pet Battle", default = true },
    { key = "vehicleUI",     label = "Vehicle / Override UI", default = true },
}

--- Return the per-spec order for a container, falling back to the
--- global .order field and then to the supplied default (typically the ID).
--- @param obj table  groupContainer with optional specOrders
--- @param specId number|nil  current specialization ID
--- @param default number|nil  fallback when no order exists
function CooldownCompanion:GetOrderForSpec(obj, specId, default)
    if obj.specOrders and specId then
        local so = obj.specOrders[specId]
        if so then return so end
    end
    return obj.order or default
end

--- Write a per-spec order value to a container.
--- Creates the specOrders table if it doesn't exist.
function CooldownCompanion:SetOrderForSpec(obj, specId, value)
    if not specId then
        obj.order = value
        return
    end
    if not obj.specOrders then obj.specOrders = {} end
    obj.specOrders[specId] = value
end

function CooldownCompanion:ClearUnsupportedProfileRuntime()
    if InCombatLockdown() then
        self._pendingUnsupportedLegacyHide = true
        return
    end

    self._pendingUnsupportedLegacyHide = nil

    local activeGroupIds = {}
    for groupId in pairs(self.groupFrames or {}) do
        activeGroupIds[#activeGroupIds + 1] = groupId
    end
    for _, groupId in ipairs(activeGroupIds) do
        self:UnloadGroup(groupId)
    end

    for containerId, frame in pairs(self.containerFrames or {}) do
        frame:Hide()
        self.containerFrames[containerId] = nil
    end

    for _, frame in pairs(self._dormantFrames or {}) do
        frame:Hide()
    end

    if self.RevertResourceBars then
        self:RevertResourceBars()
    end
    if self.RevertCastBar then
        self:RevertCastBar()
    end
    if self.RevertFrameAnchoring then
        self:RevertFrameAnchoring()
    end
end

-- Automatic anchoring's Group-level opt-in. Global Groups start opted out,
-- character Groups opted in; the Group's General tab saves the player's choice.
function CooldownCompanion:IsContainerAutoAnchorEligible(container)
    if not container then return true end
    if container.isGlobal then return container.anchorEligible == true end
    return container.anchorEligible ~= false
end

function CooldownCompanion:IsGroupAvailableForAnchoring(groupId, specId, options)
    local group = self.db.profile.groups[groupId]
    if not group then return false end
    if not group.parentContainerId then return false end
    -- Refuses cursor-rooted panels and Aura Panels (see AnchorPolicy). The host
    -- check below also refuses Totem Panels and non-icon panels, the same rule
    -- as CanModuleAnchorToPanel.
    if not self:CanGroupBeExternalAnchorTarget(groupId) then return false end
    if not ST.PanelSupportsAttachedBars(group) then return false end
    if group.anchorEligible == false then return false end
    if not self:IsContainerAutoAnchorEligible(self:GetParentContainer(group)) then return false end
    -- Automatic keeps a panel hidden by its unlock-toolbar eye as its pick,
    -- so the modules on it hide too instead of moving (ModuleAnchoring.lua).
    -- requireShown callers still pass it over: its frame is unloaded.
    if not self:IsGroupActive(groupId, {
        group = group,
        specId = specId,
        configurationOnly = options and options.configured,
        checkCharVisibility = true,
        checkLoadConditions = true,
        ignoreArrangeHidden = true,
    }) then
        return false
    end

    return true
end

function CooldownCompanion:IsGroupAvailableForPanelAnchorTarget(groupId)
    local group = self.db.profile.groups[groupId]
    if not group then return false end
    if not self:CanGroupBePanelAnchorTarget(groupId) then return false end

    -- No auto-anchoring gate here: that opt-in is Automatic's, and a panel
    -- picked by hand is the player's choice.
    if not self:IsGroupActive(groupId, {
        group = group,
        checkCharVisibility = true,
        checkLoadConditions = true,
    }) then
        return false
    end

    return true
end

-- Pass-scoped anchor memo. ACTIVE ONLY between BeginModuleAnchorPass and
-- EndModuleAnchorPass, which wrap the module phase of a panel attachment
-- refresh (BarsAndFramesRuntime.lua), the compact suppression read below and a
-- cast bar re-attach. Panel visibility has settled before each opens, and the
-- bar, cast bar and frame-anchor layouts inside ask this same question many
-- times (about 60 walks of every panel per Cat/Bear swap, 2026-10-22 trace).
-- With no pass open the search runs unmemoized. A remembered panel is checked
-- again on every hit, so one that dropped out mid-pass takes the full walk, and
-- an empty answer is never remembered. The stamp is the frame time the pass
-- opened, so an error escaping before the end call cannot carry the memo into
-- a later frame.
local anchorPassDepth = 0
local anchorPassStamp = 0
local anchorMemo = {}

function ST.BeginModuleAnchorPass()
    local now = GetTime()
    if anchorPassDepth == 0 or anchorPassStamp ~= now then
        anchorPassDepth, anchorPassStamp = 0, now
        wipe(anchorMemo)
    end
    anchorPassDepth = anchorPassDepth + 1
end

function ST.EndModuleAnchorPass()
    if anchorPassDepth > 0 then anchorPassDepth = anchorPassDepth - 1 end
    if anchorPassDepth == 0 then wipe(anchorMemo) end
end

function CooldownCompanion:GetFirstAvailableAnchorGroup(specId, options)
    local db = self.db.profile
    local groups = db.groups
    if not groups then return nil end
    local containers = db.groupContainers
    if not containers then return nil end
    specId = specId or self._currentSpecId
    local requireShown = options and options.requireShown

    local memoKey
    if anchorPassDepth > 0 and anchorPassStamp == GetTime() then
        memoKey = tostring(specId) .. (requireShown and "|shown" or "")
            .. (options and options.configured and "|configured" or "")
        local remembered = anchorMemo[memoKey]
        if remembered and self:IsGroupAvailableForAnchoring(remembered, specId, options) then
            local frame = self.groupFrames and self.groupFrames[remembered]
            if not requireShown or (frame and frame:IsShown()) then
                return remembered
            end
        end
    end

    -- One walk over the panels, bucketed by container, in place of one
    -- GetPanels walk-and-sort per container: this runs on the bars-and-frames
    -- gate path, so its cost lands on every bar evaluation. Same ordering as
    -- GetPanels (order, then numeric id, then string id).
    local panelsByContainer = {}
    for groupId, group in pairs(groups) do
        local cid = group.parentContainerId
        if cid ~= nil and containers[cid] then
            local bucket = panelsByContainer[cid]
            if not bucket then
                bucket = {}
                panelsByContainer[cid] = bucket
            end
            bucket[#bucket + 1] = { groupId = groupId, group = group }
        end
    end

    local orderedContainers = {}
    for cid in pairs(panelsByContainer) do
        orderedContainers[#orderedContainers + 1] = {
            id = cid,
            order = self:GetOrderForSpec(containers[cid], specId, cid),
        }
    end
    table.sort(orderedContainers, function(a, b)
        if a.order ~= b.order then
            return a.order < b.order
        end

        local aId = tonumber(a.id)
        local bId = tonumber(b.id)
        if aId and bId and aId ~= bId then
            return aId < bId
        end
        return tostring(a.id) < tostring(b.id)
    end)

    for _, containerInfo in ipairs(orderedContainers) do
        -- A container hidden from this character can never supply a panel:
        -- every IsGroupActive branch ends in the character check. Ask once per
        -- container, and only for containers the walk reaches, instead of
        -- running the full check on each of its panels. On shared profiles
        -- most panels belong to other characters.
        if self:IsContainerVisibleToCurrentChar(containerInfo.id) then
            local panels = panelsByContainer[containerInfo.id]
            table.sort(panels, ST.ComparePanelOrder)
            for _, panelInfo in ipairs(panels) do
                if self:IsGroupAvailableForAnchoring(panelInfo.groupId, specId, options) then
                    local frame = self.groupFrames and self.groupFrames[panelInfo.groupId]
                    if not requireShown or (frame and frame:IsShown()) then
                        if memoKey then anchorMemo[memoKey] = panelInfo.groupId end
                        return panelInfo.groupId
                    end
                end
            end
        end
    end
    return nil
end

function CooldownCompanion:IsResourceBarAnchorIndependent()
    return self:IsModuleAnchorIndependent("resources")
end

local function CollectStableExternalAnchorCompactReasons(self)
    local byPanel = {}
    local function AddReason(panelId, reason)
        local reasons = byPanel[panelId] or {}
        byPanel[panelId] = reasons
        for _, existing in ipairs(reasons) do if existing == reason then return end end
        reasons[#reasons + 1] = reason
    end
    local frameSettings = self:GetFrameAnchoringSettings()
    ST.BeginModuleAnchorPass()
    for _, kind in ipairs({ "resources", "castbar", "player", "target" }) do
        local settings = kind == "resources" and self:GetResourceBarSettings()
            or kind == "castbar" and self:GetCastBarSettings() or frameSettings
        if settings and settings.enabled == true then
            local target = self:ResolveModulePanel(kind)
            local reason = (kind == "player" or kind == "target") and "frameAnchoring"
                or kind == "resources" and "resourceBars" or "castBar"
            -- Protect the intended eligible panel before layout/frame creation,
            -- even while a visible Automatic panel temporarily hosts the module.
            -- Otherwise hiding the selected panel could oscillate its geometry.
            if target.selectedEligible then AddReason(target.selectedPanelId, reason) end
            if target.eligible then
                AddReason(target.panelId, reason)
            end
        end
    end
    ST.EndModuleAnchorPass()
    return byPanel
end

function CooldownCompanion:GetGroupCompactLayoutSuppressionReasons(groupId)
    return self._compactLayoutSuppressionByPanel and self._compactLayoutSuppressionByPanel[tonumber(groupId)]
end

function CooldownCompanion:IsGroupCompactLayoutActive(groupId, group)
    group = group or (self.db and self.db.profile and self.db.profile.groups and self.db.profile.groups[groupId])
    -- A Totem Panel's slots are fixed, and an Indicator is one box.
    if ST.IsTotemPanelGroup(group) or ST.IsIndicatorGroup(group) then return false end
    if not group or group.compactLayout ~= true then return false end
    return self:GetGroupCompactLayoutSuppressionReasons(groupId) == nil
end

local function AreCompactSuppressionReasonsEqual(left, right)
    if left == right then return true end
    if type(left) ~= "table" or type(right) ~= "table" or #left ~= #right then
        return false
    end
    for index = 1, #left do
        if left[index] ~= right[index] then
            return false
        end
    end
    return true
end

local function RefreshCompactSuppressionAffectedGroup(self, groupId)
    groupId = tonumber(groupId)
    if not groupId then return end

    local group = self.db and self.db.profile and self.db.profile.groups and self.db.profile.groups[groupId]
    if not group or group.compactLayout ~= true then return end

    local frame = self.groupFrames and self.groupFrames[groupId]
    if frame then
        frame._layoutDirty = true
    end

    if (InCombatLockdown and InCombatLockdown() and frame and frame:IsProtected()) or not frame then
        self._pendingFullRefresh = true
    elseif self.RefreshGroupFrame then
        self:RefreshGroupFrame(groupId)
    end
end

function CooldownCompanion:RefreshStableExternalAnchorCompactSuppression(options)
    options = options or {}

    local old = self._compactLayoutSuppressionByPanel or {}
    local new = CollectStableExternalAnchorCompactReasons(self)
    local affected = {}
    for id, reasons in pairs(old) do
        if not AreCompactSuppressionReasonsEqual(reasons, new[id]) then affected[id] = true end
    end
    for id, reasons in pairs(new) do
        if not AreCompactSuppressionReasonsEqual(reasons, old[id]) then affected[id] = true end
    end
    if not next(affected) then return false end
    self._compactLayoutSuppressionByPanel = new
    if options.refreshAffected ~= false then
        for id in pairs(affected) do
            if (old[id] == nil) ~= (new[id] == nil) then RefreshCompactSuppressionAffectedGroup(self, id) end
        end
    end
    return true
end

function CooldownCompanion:PopulatePanelAnchorTargetDropdown(dropdown, sourceGroupId)
    local db = self.db.profile
    local containers = db.groupContainers or {}
    local groupedPanels = {}
    local eligibleCount = 0

    dropdown:SetList({}, {})

    for groupId, group in pairs(db.groups) do
        local targetFrameName = "CooldownCompanionGroup" .. groupId
        if groupId ~= sourceGroupId
            and _G[targetFrameName]
            and not self:WouldCreateCircularAnchor(sourceGroupId, groupId)
            and self:IsGroupAvailableForPanelAnchorTarget(groupId) then
            eligibleCount = eligibleCount + 1
            local cid = group.parentContainerId
            local ctr = containers[cid]
            local contName = ctr and ctr.name or "Group"
            local containerBucket = groupedPanels[cid]
            if not containerBucket then
                containerBucket = {
                    id = cid,
                    name = contName,
                    order = self:GetOrderForSpec(ctr or {}, self._currentSpecId, cid),
                    panels = {},
                }
                groupedPanels[cid] = containerBucket
            end
            table.insert(containerBucket.panels, {
                id = groupId,
                key = tostring(groupId),
                name = group.name or ("Panel " .. groupId),
                contName = contName,
                order = group.order or groupId,
            })
        end
    end

    local sortedContainers = {}
    for _, container in pairs(groupedPanels) do
        table.insert(sortedContainers, container)
    end
    table.sort(sortedContainers, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.name < b.name
    end)
    for _, container in ipairs(sortedContainers) do
        local containerHdrKey = "_panel_ctr_" .. tostring(container.id)
        dropdown:AddItem(containerHdrKey, "|cffffd100" .. container.name .. "|r")
        dropdown:SetItemDisabled(containerHdrKey, true)

        table.sort(container.panels, function(a, b)
            if a.order ~= b.order then return a.order < b.order end
            return a.name < b.name
        end)
        for _, panel in ipairs(container.panels) do
            dropdown:AddItem(panel.key, "   " .. panel.name)
            dropdown.list[panel.key] = panel.contName .. ": " .. panel.name
        end
    end

    return eligibleCount
end

local function GetFrameForButtonSetComparison(addon, groupId)
    local frame = addon.groupFrames and addon.groupFrames[groupId]
    if frame then return frame end
    return addon._dormantFrames and addon._dormantFrames[groupId] or nil
end

function CooldownCompanion:GroupButtonSetNeedsRebuild(groupId, group, opts)
    if ST.IsTotemPanelGroup(group) then return false end
    opts = opts or {}
    local frame = GetFrameForButtonSetComparison(self, groupId)
    if not frame or not frame.buttons then
        return false
    end
    if ST.PanelSupportsAttachedBars(group)
        and frame._panelLayoutKind ~= ST.GetPanelGeometryKind(group) then
        return true
    end
    -- An Aura Panel's button list is empty by design, so the entry-count
    -- comparison below would report "needs rebuild" forever: one such panel
    -- would force a full refresh of EVERY group on every availability pass.
    -- Answering a flat false instead deleted the panel's OWN refresh trigger --
    -- nothing re-ran population when a talent or load-condition change altered
    -- WHICH entries are usable, so the footprint, the unlock placeholders and
    -- the aura rebind all went stale. Compare the ordered entry signature
    -- PopulateGroupButtons stamped on the frame instead. It holds still for a
    -- panel whose entries did not change -- so the every-sweep refresh storm the
    -- flat false was guarding against stays prevented -- and differs the moment
    -- they do, including a same-count swap between two mutually exclusive talent
    -- auras, which no count comparison could see.
    if ST.IsAuraPanelGroup(group) then
        -- Resolved exactly the way PopulateGroupButtons resolves it, so an
        -- unlock preview (which relaxes load conditions for the stored
        -- signature) cannot make stored and current disagree on every sweep.
        local buttonUsabilityOptions = opts.buttonUsabilityOptions
            or self:GetGroupButtonUsabilityOptions(groupId, group)
        -- A frame that has never been populated carries no signature. Reading
        -- that as the empty signature mirrors the non-aura path below exactly:
        -- an empty button list needs a rebuild when there are usable entries,
        -- and does not when there are none.
        return (frame._auraPanelEntrySig or "")
            ~= self:GetAuraPanelEntrySignature(group, buttonUsabilityOptions)
    end
    if not group.buttons then
        return #frame.buttons > 0
    end

    local usableButtons = {}
    local usableCount = 0
    local buttonUsabilityOptions = opts.buttonUsabilityOptions
    -- Aura-section members leave both sides of the comparison below: they never
    -- materialize a button, so counting them would report "needs rebuild" every
    -- sweep. Their identity rides the signature instead, diffed here first so a
    -- talent swap inside a section still triggers the rebuild the button
    -- comparison can no longer see.
    local auraSectionPanel = ST.PanelHasAuraSection(group)
    if auraSectionPanel then
        local options = buttonUsabilityOptions
            or self:GetGroupButtonUsabilityOptions(groupId, group)
        if (frame._auraSectionEntrySig or "")
            ~= self:GetAuraSectionEntrySignature(group, options) then
            return true
        end
    end
    for _, buttonData in ipairs(group.buttons) do
        if self:IsButtonUsable(buttonData, group, buttonUsabilityOptions)
            and not (auraSectionPanel and ST.IsAuraSectionEntry(group, buttonData)) then
            usableCount = usableCount + 1
            usableButtons[usableCount] = buttonData
        end
    end

    if #frame.buttons ~= usableCount then
        return true
    end

    for i = 1, usableCount do
        local button = frame.buttons[i]
        if not button or ST.GetConfiguredButtonData(button.buttonData) ~= usableButtons[i] then
            return true
        end
    end

    return false
end

function CooldownCompanion:AnyGroupButtonSetNeedsRebuild()
    if not self.db or not self.db.profile or not self.db.profile.groups then
        return false
    end

    for groupId, group in pairs(self.db.profile.groups) do
        if self:IsGroupVisibleToCurrentChar(groupId)
            and self:IsGroupActive(groupId, {
                group = group,
                checkCharVisibility = false,
                checkLoadConditions = true,
                requireButtons = false,
            })
            and self:GroupButtonSetNeedsRebuild(groupId, group)
        then
            return true
        end
    end

    return false
end

function CooldownCompanion:ResetSpellAvailabilityButtonRuntime()
    local function resetFrameButtons(frame)
        if not frame or not frame.buttons then return end
        for _, button in ipairs(frame.buttons) do
            local buttonData = button.buttonData
            if buttonData and buttonData.type == "spell" then
                ST.EntryRuntime.ClearSpellTraitCaches(button)
                button._displaySpellId = nil
                button._liveOverrideSpellId = nil
                button._lastSpellTexture = nil
                button._lastTextureCheckAt = nil
                button._iconDirty = true
                button._cooldownDeferred = nil
                button._durationObj = nil
                button._chargeRenderCount = nil
                button._chargeDurationObj = nil
                button._chargeRecharging = nil
                button._chargeState = nil
                button._currentReadableCharges = nil
                button._chargeCountReadable = nil
                button._zeroChargesConfirmed = nil
                ClearButtonVisualState(button)
            end
        end
    end

    if self.groupFrames then
        for _, frame in pairs(self.groupFrames) do
            resetFrameButtons(frame)
        end
    end
    if self._dormantFrames then
        for _, frame in pairs(self._dormantFrames) do
            resetFrameButtons(frame)
        end
    end

    self:MarkCooldownsDirty("availability-rebuild")
end

-- opts.perGroupRebuild: never escalate to RefreshAllGroups. The visibility
-- pass already repopulates each panel whose entry set moved and re-finalizes
-- anchors afterwards, so a caller that cannot have changed container
-- visibility (SPELLS_CHANGED on a shapeshift, a zone crossing, the settling
-- pass) gets the changed panels rebuilt without a from-scratch refresh of
-- every panel in the profile. Spec and talent callers keep the escalation:
-- they can flip which containers exist for the character.
function CooldownCompanion:RefreshAllGroupsForSpellAvailability(opts)
    local attachmentOperation = self:BeginPanelAttachmentRefresh()
    local needsFullRefresh = not (opts and opts.perGroupRebuild)
        and self:AnyGroupButtonSetNeedsRebuild()
    self:ResetSpellAvailabilityButtonRuntime()

    local changed
    if needsFullRefresh then
        self:RefreshAllGroups()
    else
        changed = self:RefreshAllGroupsVisibilityOnly()
    end

    if needsFullRefresh or changed then self:RequestAuraRebind("availability") end

    ST.TagRefreshPass("availability-rebuild")
    self:UpdateAllCooldowns()

    -- D3: spec/talent/spell-availability churn can change override identity
    -- without repopulating buttons — refresh the identity index (coalesced).
    self:RequestSpellButtonIndexRebuild("availability")
    self:EndPanelAttachmentRefresh(attachmentOperation, false, "spell-availability")
end

function CooldownCompanion:CreateAllGroupFrames()
    local attachmentOperation = self:BeginPanelAttachmentRefresh()
    local previousCreatingAllGroupFrames = self._creatingAllGroupFrames
    self._creatingAllGroupFrames = true
    local sizedFrames = {}
    for groupId, _ in pairs(self.db.profile.groups) do
        if self:IsGroupVisibleToCurrentChar(groupId) then
            local existing = self.groupFrames[groupId]
            self:CreateGroupFrame(groupId)
            if not existing then sizedFrames[groupId] = self.groupFrames[groupId] end
        end
    end
    self._creatingAllGroupFrames = previousCreatingAllGroupFrames
    self:FinalizePanelAnchors(sizedFrames)
    self:FinalizeNonPanelGroupAnchors()
    if self.RefreshAlphaUpdateDriver then
        self:RefreshAlphaUpdateDriver()
    end
    self:RefreshCursorAnchorLayoutPreview()
    self:EndPanelAttachmentRefresh(attachmentOperation, true, "create-all-panels")
end

function CooldownCompanion:FinalizePanelAnchors(sizedFrames)
    local groups = self.db and self.db.profile and self.db.profile.groups
    if not (groups and self.groupFrames) then
        return
    end

    local attachmentOperation = self:BeginPanelAttachmentRefresh()
    self:RefreshStableExternalAnchorCompactSuppression()

    -- This is the post-create/post-refresh owner for panel lifecycle order:
    -- size every panel first, then re-apply saved anchors from roots outward.
    local panels = {}
    for groupId, group in pairs(groups) do
        local frame = self.groupFrames[groupId]
        if group and group.parentContainerId and group.anchor and frame then
            local previousCount = frame.layoutButtonCount
            -- Totem surfaces own their live or three-slot editing footprint.
            if not ST.IsTotemPanelGroup(group) and not self:IsGroupCompactLayoutActive(groupId, group) then
                -- Same usability options as the layout pass's writer
                -- (ApplyActiveButtonLayout), so an unlock preview counts alike.
                frame.layoutButtonCount = self:GetGroupLayoutButtonCount(groupId, group, {
                    buttonUsabilityOptions = self:GetGroupButtonUsabilityOptions(groupId, group),
                })
            else
                frame.layoutButtonCount = nil
            end
            -- Bulk construction/population already sized these exact frames.
            -- A changed reservation or deferred resize still needs this pass;
            -- all standalone finalization callers keep the full sizing walk.
            if not sizedFrames or sizedFrames[groupId] ~= frame or frame._sizeDirty
                or previousCount ~= frame.layoutButtonCount then
                self:ResizeGroupFrame(groupId)
            end
            panels[#panels + 1] = {
                groupId = groupId,
                group = group,
                frame = frame,
                depth = GetPanelAnchorDepth(groups, groupId),
            }
        end
    end

    table.sort(panels, function(a, b)
        if a.depth ~= b.depth then
            return a.depth < b.depth
        end
        return tostring(a.groupId) < tostring(b.groupId)
    end)

    for _, panel in ipairs(panels) do
        local compactLayoutActive = self:IsGroupCompactLayoutActive(panel.groupId, panel.group)
        if not (compactLayoutActive and IsFrameAnchoredToSavedTarget(panel.frame, panel.group.anchor)) then
            self:AnchorGroupFrame(panel.frame, panel.group.anchor)
        end
    end

    self:RebuildPanelAlphaDependencyTargets(groups)
    -- Every bulk frame pass ends here, so the stable external anchor
    -- re-points once per pass, after the marked panel's frame object settles.
    self:RefreshExternalAnchorFrame()
    self:EndPanelAttachmentRefresh(attachmentOperation)
end

function CooldownCompanion:FinalizeNonPanelGroupAnchors()
    local groups = self.db and self.db.profile and self.db.profile.groups
    if not (groups and self.groupFrames) then
        return
    end

    for groupId, group in pairs(groups) do
        local anchor = group and group.anchor
        local relativeTo = type(anchor) == "table" and anchor.relativeTo or nil
        local targetKind = self:ParseAddonAnchorFrameName(relativeTo)
        local frame = self.groupFrames[groupId]
        if frame
            and group
            and not group.parentContainerId
            and (targetKind == "group" or targetKind == "container") then
            self:AnchorGroupFrame(frame, anchor)
        end
    end
end

-- opts.profileReplaced: the profile was replaced under the live frames.
-- Every door that replaces it passes this (profile change, copy, reset, full
-- import). Every Group frame is marked to be placed from the current
-- profile's saved anchor: by this refresh when shown, later when it is next
-- shown, or by the layout tick after a combat deferral. Other refreshes
-- re-place a kept frame only while it is still marked. Any Arrange session
-- ends here too (EndArrangeForReplacedProfile), after the marking; its
-- lock-all then runs this refresh with this reason, so every Group is
-- rebuilt once.
function CooldownCompanion:RefreshAllGroups(reason, opts)
    if opts and opts.profileReplaced then
        if self.containerFrames then
            for _, frame in pairs(self.containerFrames) do
                frame._anchorDirty = true
            end
        end
        if self:EndArrangeForReplacedProfile({ refreshReason = reason }) then
            return
        end
    end
    if self._unsupportedLegacyProfile then
        self:ClearUnsupportedProfileRuntime()
        return
    end

    -- Defer entire refresh during combat — protected frame operations
    -- (Show/Hide/SetSize/SetPoint/SetFrameStrata/RegisterForDrag/EnableMouse)
    -- are all blocked. Per-tick cooldown updates continue independently.
    if InCombatLockdown() then
        self._pendingFullRefresh = true
        if self.RefreshAlphaUpdateDriver then
            self:RefreshAlphaUpdateDriver()
        end
        return
    end
    local attachmentOperation = self:BeginPanelAttachmentRefresh()
    self:RefreshStableExternalAnchorCompactSuppression({ refreshAffected = false })
    -- Clean up stale container frames (e.g. after profile switch)
    if self.containerFrames then
        local containers = self.db.profile.groupContainers or {}
        for containerId, frame in pairs(self.containerFrames) do
            if not containers[containerId] then
                frame:Hide()
                self.containerFrames[containerId] = nil
            end
        end
        -- Ensure all current-profile containers have frames
        for containerId, container in pairs(containers) do
            if self:IsContainerVisibleToCurrentChar(containerId) then
                if not self.containerFrames[containerId] then
                    self:CreateContainerFrame(containerId)
                else
                    local frame = self.containerFrames[containerId]
                    if frame._anchorDirty then
                        self:AnchorContainerFrame(frame, container.anchor)
                    end
                    frame:Show()
                end
            else
                if self.containerFrames[containerId] then
                    self.containerFrames[containerId]:Hide()
                end
            end
        end
    end

    -- Fully unload frames for groups not in the current profile
    -- (e.g. after a profile switch).
    for groupId, _ in pairs(self.groupFrames) do
        if not self.db.profile.groups[groupId] then
            self:UnloadGroup(groupId)
            self:DiscardDormantFrame(groupId)
        end
    end
    -- Also discard dormant frames for deleted groups
    if self._dormantFrames then
        for groupId, _ in pairs(self._dormantFrames) do
            if not self.db.profile.groups[groupId] then
                self:DiscardDormantFrame(groupId)
            end
        end
    end

    -- Refresh current profile's groups: load active ones, unload inactive ones
    local sizedFrames = {}
    for groupId, group in pairs(self.db.profile.groups) do
        local visible = self:IsGroupVisibleToCurrentChar(groupId)
        if not visible then
            self:UnloadGroup(groupId)
        elseif self:IsGroupActive(groupId, {
            group = group,
            checkCharVisibility = false,
            checkLoadConditions = true,
            requireButtons = false,
        }) then
            self:RefreshGroupFrame(groupId)
            sizedFrames[groupId] = self.groupFrames[groupId]
        else
            self:UnloadGroup(groupId)
        end
    end

    self:FinalizeContainerAnchorsToScreenOffsets()
    self:FinalizePanelAnchors(sizedFrames)
    if self.RefreshAllContainerWrappers then
        self:RefreshAllContainerWrappers()
    end
    if self.RefreshCursorAnchorTicker then
        self:RefreshCursorAnchorTicker()
    end
    if self.RefreshAlphaUpdateDriver then
        self:RefreshAlphaUpdateDriver()
    end
    self:RefreshCursorAnchorLayoutPreview()
    self:RefreshUnlockToolbar()
    self:EndPanelAttachmentRefresh(attachmentOperation, true, reason or "all-panels")
end

-- Refresh only frame-level visibility/load-state without rebuilding buttons.
-- Used by zone/resting/pet-battle transitions to avoid compact-layout flash
-- caused by full button repopulation.
function CooldownCompanion:RefreshAllGroupsVisibilityOnly(opts)
    if self._unsupportedLegacyProfile then
        self:ClearUnsupportedProfileRuntime()
        return
    end

    local attachmentOperation = self:BeginPanelAttachmentRefresh()
    -- Finalize anchors only when panel topology changed. Independent module
    -- load-condition events explicitly request evaluation through opts.
    local changed = self:RefreshStableExternalAnchorCompactSuppression() == true
    local completed = changed

    -- Fully unload frames for groups not in the current profile
    for groupId, _ in pairs(self.groupFrames) do
        if not self.db.profile.groups[groupId] then
            self:UnloadGroup(groupId)
            self:DiscardDormantFrame(groupId)
            changed = true
        end
    end
    -- Also discard dormant frames for deleted groups
    if self._dormantFrames then
        for groupId, _ in pairs(self._dormantFrames) do
            if not self.db.profile.groups[groupId] then
                self:DiscardDormantFrame(groupId)
            end
        end
    end

    for groupId, group in pairs(self.db.profile.groups) do
        local visible = self:IsGroupVisibleToCurrentChar(groupId)
        if not visible then
            if self.groupFrames[groupId] then
                self:UnloadGroup(groupId)
                changed = true
            end
        else
            local active = self:IsGroupActive(groupId, {
                group = group,
                checkCharVisibility = true,
                checkLoadConditions = true,
                requireButtons = true,
            })

            if not active then
                if self.groupFrames[groupId] then
                    self:UnloadGroup(groupId)
                    changed = true
                end
            else
                local frame = self.groupFrames[groupId]
                if frame and self:GroupButtonSetNeedsRebuild(groupId, group) then
                    self:RefreshGroupFrame(groupId)
                    frame = self.groupFrames[groupId]
                    changed = true
                elseif not frame then
                    changed = true
                    -- Its look was edited while it was put away
                    -- (UpdateGroupStyleRuntime). Out of combat it is rebuilt
                    -- before it shows; in combat it returns at once with its
                    -- old look and the rebuild waits for combat to end.
                    local dormant = self._dormantFrames and self._dormantFrames[groupId]
                    local restyle = dormant and dormant._styleDirty
                    if self:GroupButtonSetNeedsRebuild(groupId, group)
                        or (restyle and not InCombatLockdown()) then
                        -- Recover the shell and repopulate it rather than
                        -- discarding it: frames cannot be destroyed, so a
                        -- discard leaks the whole tree (buttons, cooldowns and
                        -- their irremovable aura slot containers) and leaves a
                        -- second frame answering to the same global name, which
                        -- the by-name anchor checks then match against.
                        -- RefreshGroupFrame recovers the dormant shell into
                        -- groupFrames and repopulates its children.
                        self:RefreshGroupFrame(groupId)
                        frame = self.groupFrames[groupId]
                    else
                        -- Recover dormant frame with buttons intact (no repopulation needed)
                        frame = self:RecoverDormantFrame(groupId)
                        completed = completed or frame ~= nil
                        if restyle then self._pendingFullRefresh = true end
                    end
                end
                if not frame then
                    if InCombatLockdown() then
                        self._pendingVisibilityRefresh = true
                    else
                        frame = self:CreateGroupFrame(groupId)
                    end
                end

                if frame then
                    local wasShown = frame:IsShown()
                    if InCombatLockdown() and frame:IsProtected() then
                        if not wasShown then
                            self._pendingVisibilityRefresh = true
                        end
                    else
                        frame:Show()
                    end
                    -- During an unlock a ghost that now loads, or the reverse,
                    -- follows at once; the full refresh owns the chrome its
                    -- marks move. Otherwise the one paint, so the frame doesn't
                    -- flash at 1.0 or keep a ghost's 0.4 after the session.
                    if self:RefreshPanelUnlockMarks(frame, groupId, group, true) then
                        self:RefreshGroupFrame(groupId)
                    else
                        self:ApplyGroupOwnAlpha(frame)
                    end

                    -- When transitioning hidden -> shown, refresh button state
                    -- immediately so compact groups never show stale slots.
                    if not wasShown then
                        changed = true
                        completed = completed or frame:IsShown()
                        if frame.UpdateCooldowns then
                            frame:UpdateCooldowns()
                        end
                        if self:IsGroupCompactLayoutActive(groupId, group) then
                            frame._layoutDirty = true
                            self:UpdateGroupLayout(groupId)
                        end
                    end
                end
            end
        end
    end

    if changed then
        self:FinalizeContainerAnchorsToScreenOffsets()
        self:FinalizePanelAnchors()
        if self.RefreshAllContainerWrappers then
            self:RefreshAllContainerWrappers()
        end
    end
    if self.RefreshCursorAnchorTicker then
        self:RefreshCursorAnchorTicker()
    end
    if self.RefreshAlphaUpdateDriver then
        self:RefreshAlphaUpdateDriver()
    end
    self:RefreshCursorAnchorLayoutPreview()
    self:EndPanelAttachmentRefresh(attachmentOperation,
        completed or (opts and opts.evaluateModules), opts and opts.reason or "panel-visibility")
    return changed
end

-- Fully unload a group: save/clear button OnUpdate scripts, clear runtime
-- state, hide the frame, and move it to a dormant cache for reuse. Config
-- data (db.profile.groups) is preserved so the group can reload when load
-- conditions change. Buttons remain attached to the frame so visibility-only
-- transitions can reuse them without creating new C-side frame objects, and
-- Masque registration is left intact for the same reason -- it is torn down
-- in DiscardDormantFrame, the true-teardown path.
function CooldownCompanion:UnloadGroup(groupId)
    local frame = self.groupFrames[groupId]
    if not frame then return end
    local attachmentOperation = self:BeginPanelAttachmentRefresh()
    UnregisterKeyPressHighlightFrame(frame)

    -- Save and clear button OnUpdate scripts.
    -- Buttons stay attached to the frame for potential reuse.
    if frame.buttons then
        for _, button in ipairs(frame.buttons) do
            if self.HideAuraTextureVisual then
                self:HideAuraTextureVisual(button)
            end
            local onUpdate = button:GetScript("OnUpdate")
            if onUpdate then
                button._savedOnUpdate = onUpdate
                button:SetScript("OnUpdate", nil)
            end
        end
    end

    -- Clear alpha fade state
    if self.alphaState then
        self.alphaState[groupId] = nil
    end
    -- A dormant frame is never previewed; recovery paints it afresh.
    self:ClearPanelUnlockMarks(frame)

    -- Stop alphaSyncFrame OnUpdate
    if frame.alphaSyncFrame then
        frame.alphaSyncFrame:SetScript("OnUpdate", nil)
    end

    -- Hide and move to dormant cache for reuse
    if InCombatLockdown() and frame:IsProtected() then
        if frame:IsShown() then
            self._pendingVisibilityRefresh = true
        end
    else
        frame:Hide()
    end
    frame._triggerSoundInitialized = nil
    frame._triggerSoundWasVisible = nil
    self._dormantFrames = self._dormantFrames or {}
    self._dormantFrames[groupId] = frame
    self.groupFrames[groupId] = nil
    -- D3: frame left the live set — refresh the identity index (coalesced).
    self:RequestSpellButtonIndexRebuild("unload")
    -- Native aura sounds are Blizzard-side registrations keyed on unit+spell,
    -- not on this frame, so parking the panel does not stop them: a hidden
    -- panel keeps alerting until a pass parks its records. Same reason the
    -- delete paths rebind.
    self:RequestAuraRebind("unload")
    if self.RefreshCursorAnchorTicker then
        self:RefreshCursorAnchorTicker()
    end
    if self.RefreshAlphaUpdateDriver then
        self:RefreshAlphaUpdateDriver()
    end
    self:EndPanelAttachmentRefresh(attachmentOperation, true, "unload-panel")
end

-- Recover a dormant frame: restore it to groupFrames and re-enable button
-- OnUpdate scripts. Used by visibility-only transitions to avoid recreating
-- buttons.
function CooldownCompanion:RecoverDormantFrame(groupId)
    if not self._dormantFrames then return nil end
    local frame = self._dormantFrames[groupId]
    if not frame then return nil end

    self._dormantFrames[groupId] = nil
    self.groupFrames[groupId] = frame

    -- Restore button OnUpdate scripts
    if frame.buttons then
        for _, button in ipairs(frame.buttons) do
            if button._savedOnUpdate then
                button:SetScript("OnUpdate", button._savedOnUpdate)
                button._savedOnUpdate = nil
            end
        end
    end
    RefreshKeybindFrame(frame)

    -- Masque registration survives dormancy, so reconcile it in both directions:
    -- rebuild it when the group should be skinned but isn't, and release it when
    -- the group stopped being skinned while the frame was parked. The second case
    -- matters because writers that bypass ToggleGroupMasque (panel settings copies,
    -- combat-deferred edits) can clear masqueEnabled on a dormant group, and only
    -- RemoveButtonFromMasque restores CC's native borders.
    local group = self.db.profile.groups[groupId]
    if group and group.masqueEnabled and self.Masque and not self.MasqueGroups[groupId] then
        self:CreateMasqueGroup(groupId)
        for _, button in ipairs(frame.buttons) do
            if self:IsMasqueSkinnedButton(group, button) then
                self:AddButtonToMasque(groupId, button)
            end
        end
    elseif self.Masque and self.MasqueGroups[groupId] and not (group and group.masqueEnabled) then
        for _, button in ipairs(frame.buttons) do
            self:RemoveButtonFromMasque(groupId, button)
        end
        self:DeleteMasqueGroup(groupId)
    end

    -- A frame marked while it was parked (ReanchorGroupFrame, or a combat
    -- deferral) is placed now, which also restores its alpha connection.
    -- Otherwise only the alpha connection is restored; a protected frame in
    -- combat stays marked for the layout ticker.
    if frame._anchorDirty and group and not (InCombatLockdown() and frame:IsProtected()) then
        self:AnchorGroupFrame(frame, group.anchor)
    elseif frame.anchoredToParent and not frame._anchorDirty then
        self:SetupAlphaSync(frame, frame.anchoredToParent)
    end

    -- D3: frame re-entered the live set without repopulation — refresh the
    -- identity index (coalesced).
    self:RequestSpellButtonIndexRebuild("recover")
    -- The counterpart to the unload rebind: recovery skips PopulateGroupButtons
    -- (that is the point of the dormant path), so nothing else re-binds these
    -- buttons. Any pass that ran while the panel was parked left its records
    -- parked — container hidden, sounds released — and they stay that way.
    self:RequestAuraRebind("recover")

    return frame
end

-- Discard a dormant frame permanently (used by delete operations). This is the
-- true-teardown path, so the Masque group is released here rather than when the
-- frame is merely parked.
function CooldownCompanion:DiscardDormantFrame(groupId)
    local frame = self._dormantFrames and self._dormantFrames[groupId] or nil
    UnregisterKeyPressHighlightFrame(frame)
    if frame and frame.buttons then
        for _, button in ipairs(frame.buttons) do
            self:RemoveButtonFromMasque(groupId, button)
            if self.ReleaseAuraTextureVisual then
                self:ReleaseAuraTextureVisual(button)
            end
        end
    end
    self:DeleteMasqueGroup(groupId)
    if frame and self.ReleaseGroupButtonPools then
        self:ReleaseGroupButtonPools(frame)
    end
    if self._dormantFrames then
        self._dormantFrames[groupId] = nil
    end
end

-- A1 shared per-pass input snapshot: the GCD state (spell 61304), the
-- assisted-highlight hostile-target gate, and the CDM viewer CVar -- the three
-- reads every button in a pass must see identically (D4 inventory A1). Extracted
-- so routed mini-passes (F1 3b) take the same once-per-batch snapshot the broad
-- walk uses. Deliberately does NOT touch _cooldownUpdatePassActive or
-- _passTimeStateSeen: a mini-pass must not set either (3b constraints 4-5), so
-- those stay in UpdateAllCooldowns below.
function CooldownCompanion:SnapshotCooldownPassContext()
    self._gcdInfo = C_Spell.GetSpellCooldown(61304)
    -- GCD activity: isActive is NeverSecret (12.0.1 hotfix)
    self._gcdActive = self._gcdInfo and self._gcdInfo.isActive or false
    -- Cache for GCD overlay display in CooldownUpdate (only when GCD is active)
    self._gcdDurationObj = self._gcdActive and C_Spell.GetSpellCooldownDuration(61304) or nil

    -- Assisted highlight target gate:
    -- hard target has priority; if none exists, allow soft enemy fallback.
    local hasHostileTarget = false
    if UnitExists("target") then
        hasHostileTarget = UnitCanAttack("player", "target") and true or false
    elseif UnitExists("softenemy") then
        hasHostileTarget = UnitCanAttack("player", "softenemy") and true or false
    end
    self._assistedHighlightHasHostileTarget = hasHostileTarget
end

function CooldownCompanion:UpdateAllCooldowns()
    -- This pass covers only routed requests that existed before it began.
    -- Clear them before any snapshot/button callback can enqueue newer work.
    self:ResetRoutedCooldownBatch()
    local T = ST.RefreshTelemetry
    local telemetryOn = T and T.enabled
    local t0, frames, buttons
    if telemetryOn then
        t0 = debugprofilestop()
        frames, buttons = 0, 0
    end

    self:SnapshotCooldownPassContext()
    self._cooldownUpdatePassActive = true
    -- F2 idle skip: reset the per-pass time-animation flag. Any button that renders
    -- time-driven state this walk sets it true (PinCooldownTicker); a walk that
    -- ends with it still false latches idle-eligible below. Fail open.
    self._passTimeStateSeen = false

    for groupId, frame in pairs(self.groupFrames) do
        if frame and frame.UpdateCooldowns and frame:IsShown() then
            frame:UpdateCooldowns()
            if telemetryOn then
                frames = frames + 1
                buttons = buttons + (frame.buttons and #frame.buttons or 0)
            end
        end
    end

    self._cooldownUpdatePassActive = nil
    -- F2 idle-skip eligibility: a completed full walk that saw no time-animated
    -- button latches idle-eligible. Only this line may latch it true; every
    -- other writer (PinCooldownTicker) may only clear it to false. It is thus
    -- never older than the last completed walk. Maintained unconditionally (not
    -- gated on telemetry) so the live-skip predicate (CanSkipIdleTickerRefresh)
    -- can read it. Fail open.
    self._tickerIdleEligible = not self._passTimeStateSeen
    -- F2: any completed walk restarts the idle-skip safety clock (see
    -- TICKER_MAX_CONSECUTIVE_SKIPS). Covers every walk path, not just the ticker.
    self._tickerSkipStreak = 0
    if telemetryOn then
        local elapsed = debugprofilestop() - t0
        T:RecordPass(frames, buttons, elapsed)
    end
end

function CooldownCompanion:UpdateAllGroupLayouts()
    local attachmentOperation
    -- Combat state cannot change part-way through a synchronous pass, so the
    -- lockdown read is per pass, not per frame.
    local inCombat = InCombatLockdown()
    for groupId, frame in pairs(self.groupFrames) do
        if frame and frame:IsShown() then
            local protected = inCombat and frame:IsProtected()
            if not attachmentOperation and (frame._sizeDirty or frame._layoutDirty
                or (frame._strataDirty and not protected)) then
                attachmentOperation = self:BeginPanelAttachmentRefresh()
            end
            if frame._strataDirty and not protected then
                self:RefreshGroupFrame(groupId)
            end
            if frame._sizeDirty then
                self:ResizeGroupFrame(groupId)
            end
            if frame._layoutDirty then
                self:UpdateGroupLayout(groupId)
            end
            if frame._anchorDirty and not protected then
                local group = self.db.profile.groups[groupId]
                if group then
                    self:AnchorGroupFrame(frame, group.anchor)
                end
            end
        end
    end
    -- Recover deferred container anchors
    if self.containerFrames then
        for containerId, frame in pairs(self.containerFrames) do
            if frame and frame:IsShown() and frame._anchorDirty then
                if not (inCombat and frame:IsProtected()) then
                    local container = self.db.profile.groupContainers[containerId]
                    if container then
                        self:AnchorContainerFrame(frame, container.anchor)
                    end
                end
            end
        end
    end
    if attachmentOperation then
        self:EndPanelAttachmentRefresh(attachmentOperation)
    end
end
