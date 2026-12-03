--[[
    CooldownCompanion_Config - Config/ChangelogData.lua
    Repo-authored release notes bundled with the addon. Paste these same notes into the GitHub release body when publishing.
]]

local ADDON_NAME, ST = ...

ST._changelogData = {
    order = {
        "2.13",
        "2.12",
        "2.11",
        "2.10",
        "2.9",
        "2.8",
        "2.7.2",
        "2.7.1",
        "2.7",
        "2.6.3",
        "2.6.2",
        "2.6.1",
        "2.5.3",
        "2.5.2",
        "2.5.1",
        "2.5",
        "2.4",
        "2.3",
        "2.2.1",
        "2.2",
        "2.1.4",
        "2.1.3",
        "2.1.2",
        "2.1.1",
        "2.1",
        "2.0.1",
        "2.0",
        "1.22.1",
        "1.22",
        "1.21",
        "1.20.1",
        "1.20",
        "1.19.5",
        "1.19.4",
        "1.19.3",
        "1.19.2",
        "1.19.1",
        "1.19",
        "1.18",
        "1.17",
        "1.16",
        "1.15",
    },
    entries = {
        ["2.13"] = {
            markdown = [[
## Polish | QoL

- **Damaged share strings are caught:** Group, panel and backup strings now detect when they were cut short or altered while being shared, and the import says so plainly. Older strings still import. Versions before 2.5.2 cannot read strings made by this version.

## Bug Fixes

- **Patch 12.1.7:** Fixed the constant error from panels holding a charge spell, which also stopped the rest of that panel from updating. The addon no longer shows as out of date.
- **Changes to a hidden panel:** Changing a panel's look, Compact Mode or keybinds while a hide rule has it put away now shows when the panel returns, without a /reload.
- **Export popups:** Export, backup and bug-report popups always show the whole string. They could be cut short after another game popup, such as a friend note.
- **External Anchor:** Addons anchored to the External Anchor, such as BigWigs, keep their anchor on a spec or character that has no External Anchor panel.
]],
        },
        ["2.12"] = {
            markdown = [[
## New Features

- **Cast Bar and Unit Frames shared by class:** Like Resource Bars, every character of a class now uses the same Cast Bar and Unit Frames setup. Your first login converts once and tells you in chat. The copy button on those pages can bring back any character's old one.
- **More to export:** Panel Templates and the Cast Bar can go into a setup string, and profile backups carry your templates. Importing skips templates you already have.
- **More glow styles:** Proc Glow and Ready Glow offer every style the aura glow has. The old Pixel Glow is now called Pixel Dashes and looks the same.
- **Cancel a single unlock:** Unlocking one Group, one panel, the Cast Bar or the Resource Bars now shows Cancel, and Esc cancels too.

## Polish | QoL

- **Indicators move like panels:** Unlocked Indicators have the same title bar, arrows and coordinates as panels, stay attached when dragged, and can be picked as an anchor target. They also get a Frame Strata setting. Nothing moves when you update.
- **Padlocking while arranging:** A padlocked panel stays on screen as it looks in normal play, with its attached bars in place. It used to vanish for the session.
- **Greyed settings say why:** Hover a greyed row to see the reason.
- **Settings window:** An edit in progress is no longer thrown away when the game changes something behind the window. Aura Panels, Totem Panels, Indicators and Groups reopen on the tab you last used, and double-clicking any spellbook row adds it to the selected panel.
- **Simpler names, less text:** The Indicators tab on panels is now Effects, each setting has one name everywhere, and many hint lines are gone. Search still finds the old names.

## Bug Fixes

- **Pet battles and vehicles:** Panels and Groups now hide there by default, as the Visibility tab always showed. Before, they stayed visible until that tab had been opened once.
- **Resource Bars fading:** Resource Bars no longer stay faded after they stop following a panel's opacity.
- **Profiles:** Switching, copying or restoring a profile puts every Group at that profile's saved spot without a /reload. Profiles last saved before 1.15 are refused from the profile dropdown, the same as at login.
- **Deleting and moving:** Deleting a panel or Group keeps whatever was attached to it where it was on screen, and moving a Group's last panel away no longer deletes the Group.
- **Settings saving on open:** Opening a settings page no longer saves anything by itself. Opening a resource's Text section used to stop later shared changes from reaching that spec.
- **Masque:** Turning Masque on no longer strips bars of their background and border, and the checkbox restyles the panel right away.
- **Keybinds on addon bars:** Items that live only on an addon's action bar keep their keybind text and press highlight after a reload, form change or rebind.
- **Cooldown Manager setup:** Tracked Bars are built as bars again, and running setup twice no longer adds a second copy.
- **Items with several uses:** They count as ready when their own timer ends, and are no longer hidden or greyed by At Zero Stacks while you still hold them.
- **Import:** A share string from a newer addon version is refused with "update the addon", and importing no longer asks to replace Resource Bars for a class that never changed them.

## Performance

- **Even lighter at rest:** Resource Bars and the Enemy Only target fade now wait for something to change before updating. Cancelling an unlock is also quicker.
]],
        },
        ["2.11"] = {
            markdown = [[
**Restart the game after updating.** A /reload is not enough for this version.

## New Features

- **Hide while arranging:** Groups and panels in the "Panels unlocked" window have an eye next to the padlock. Click it to hide that group or panel, and the bars attached to it, while you arrange the rest. Done, Cancel, or the padlock brings it back, and nothing is saved.
- **Compact Mode on bar panels:** Panels made only of bars now collapse hidden cooldown bars like icon panels, using the panel's one Compact Mode. Collapsing Stack is gone: panels that used it become a one-line Grid with Compact Mode on. To collapse auras, use an Aura Panel.

## Polish | QoL

- **Bars anchored to Indicators:** A cast bar or resource bar anchored to an Indicator now lines up with the Indicator's visible box instead of its center. Bars already anchored this way shift once.
- **Unlock polish:** Aura entries show their Override Icon on unlock tiles, and cast bar and resource stack grips use the same corner bracket as panels. Unnamed panels read "Panel N" in anchor menus.
- **Talent Conditions for several entries:** Shows "Multiple" when the selected entries' lists differ, and Edit opens with the shared list when they match.
- **Pandemic preview:** The settings preview draws the pandemic look with the game's own glow, and animated styles no longer restart on unrelated redraws.
- **Settings polish:** Rows remove with the same small X, Resources Bar Width moves in 0.1 steps, and aura entries on icon panels get the Low Time row. A new panel's add box gets the cursor right away, and Navigator rows that would refuse a drop no longer light up.

## Bug Fixes

- **Fading while unlocked:** A panel unlocked by itself inside a locked group no longer stays faded, and a group left unlocked when combat starts now fades by its combat settings.
- **Shadowform keybinds on ElvUI:** Spells on the Shadowform action bar now show their keybinds.
- **Aura Panel bars:** Bar fills, text, and stack segments stay inside the border.
- **Aura Panel units:** Aura Panels and aura sections choose between your buff and the target's debuff the same way as other aura displays, so an aura watches the same unit wherever you place it.
- **Reversed resource bars:** Bars that fill from the far end fill their aura stack overlay from the same end.
- **Resource Bars turning off:** Turning Resource Bars off or switching profiles with the resource stack unlocked no longer brings the bars back partway through.
- **Switch to Bars:** Works again on Aura and Totem Panels, and no longer appears on ordinary panels, where it did nothing.
- **Arrange Mode:** Cancel returns a padlocked Indicator along with its moved Group, and hovering a nudge arrow no longer saves anything.
- **Popups and profiles:** Switching, copying, or resetting a profile closes open popups and the docked spellbook, so they can't act on the wrong profile. A Delete Group popup left open after its Group is gone no longer deletes an unrelated panel, and new profiles no longer show the attached bars message at login.
- **Import and export:** Classes whose Resources were never set up no longer ask to replace them on import or appear in Export, and Export keeps panels that share a position in order.
- **Moving aura entries:** A Show While Inactive entry moved into an Indicator, or back, keeps showing while the aura is missing.
- **Settings window:** Settings reopen when you padlock the last thing you can move, and recover on your next click after an internal error instead of freezing until /reload. Duplicating another class's panel while browsing keeps its hero talent limits.

## Performance

- **Lower idle CPU:** Panels set to show with a focus, panels resting at a partial fade, and Aura Panels with animated glows no longer keep the addon busy while nothing changes. With animated Aura Panel glows, your frame rate now matches having them off.
- **Lighter form swaps:** Cat and Bear form swaps cost the addon about half as much.
- **Less background work:** Talent, hero talent, and spec swaps refresh once, and zone, roster, pet, and trinket changes skip work they don't need. Mouse-following panels stop re-placing themselves while the mouse is still, and logging in with media packs rebuilds panels once.
- **Smoother settings resize:** Dragging the config window's resize grip with a panel selected no longer stutters.
]],
        },
        ["2.10"] = {
            markdown = [[
## New Features

- **Pandemic Start and Refresh:** The Pandemic Effect can play a Flash or Swell as the refresh window opens, and a Fade or Flash when you refresh in time. Both are off by default, and Preview Pandemic Effect loops so you can see them.
- **Pandemic Timer Color:** Replaces the "!!" Pandemic Marker. The aura timer changes color during the aura's real refresh window, and your marker setting carries over. Aura Indicators with a timer get the option too, off by default.
- **Aura sound Minimum Gap:** A new slider under aura sound alerts stops the same sound from repeating sooner than the gap you set, up to 5 seconds.

## Polish | QoL

- **Pandemic glow replaces the Aura Glow:** With both on, only the Pandemic glow shows during the refresh window instead of both drawing at once.
- **Override Icon on aura entries:** Aura and passive entries keep their Override Icon while the aura is active. Reset Icon brings back the live aura icon.
- **Quieter status marks:** The red warning now only marks spells or items that no longer exist. Entries off your current talents or loadout simply grey out and say why on hover, and customized entries show a small gold corner bracket.
- **Live Preview polish:** Config-only marks step aside while a preview plays, the hide toggles show their state, and hovering a panel's entry count shows how many entries are active.
- **Indicator polish:** Aura rules in an Indicator's preview are clickable and jump to that aura's setting, and Bounce now moves in one smooth loop.
- **Aura sound previews:** Previewing an aura sound stops after 5 seconds, matching how long the game plays it.

## Bug Fixes

- **Login error:** Fixed a "script ran too long" error at login that could leave Aura Panels empty until a reload.

- **Creating groups on 12.1.5:** Creating a group no longer shows an error.
- **Blizzard Edit Mode:** Opening Edit Mode no longer swaps CC's aura entries to placeholder auras.
- **Change... on Indicators:** Making a listed aura the main one keeps its Also During Pandemic setting.
]],
        },
        ["2.9"] = {
            markdown = [[
## New Features

- **Missing-aura reminders:** Aura Indicators can show **While Missing**, and icon and bar panel entries can use **Show While Inactive**, so you get a reminder when a buff drops or your debuff isn't on the target. Works in combat; target auras need a hostile target. With group tracking, they show while nobody in your party or raid has your buff.
- **Also During Pandemic:** Missing-aura Indicators and Show While Inactive entries can also return in the aura's refresh window with their normal timer and look. Recasting hides them again. Not available with group tracking.
- **Smarter aura Indicators:** One Indicator can check several auras, each with its own When and unit, combined with **All** or **Any**. Spell and item rules can apply on top, and new stack rules (At Least, Fewer Than, Exactly, At Max Stacks) show it at a stack count.
- **Indicator timers and pandemic visuals:** Indicators get Low Time timer colors, a Pandemic effect and marker, and several effects at once on aura Indicators. Texture and Text Indicators recolor during the pandemic window. The Live Preview's new Countdown option shows these kick in.

## Polish | QoL

- **One set of bar options:** Bar panels, the cast bar, resource bars, and Health share the same appearance, segment, and text settings. Attached bars follow their panel's look unless you Customize them, and settings search still finds moved or renamed rows.
    - **Check your attached bars:** An attached cast bar or resource bar you styled on its own now takes its panel's look, such as texture and fill direction. The Blizzard cast bar border, cast icon size, class textures, and resource fonts carry over. Use Customize to restore a different look.
- **Shared segment gaps:** One Segment Gap slider controls charges, aura stacks, and attached resources, with per-entry Customize. Standalone aura stacks get adjustable pixel gaps.
- **Cooldown swipe:** The swipe toggles now draw the fill themselves, replacing Show Swipe Fill. Set Swipe Fill Opacity to 0 for an edge-only swipe.
- **Indicator settings match panels:** Indicators use the same Layout, Appearance, Effects, and Visibility tabs. Rules live under Visibility, where single sources and rules can be removed, and label, timer, and count text each get their own font.
- **Three-column config:** The config window always uses the three-column layout and opens wider. The stacked layout and its option are gone.
- **Text Indicators in unlock mode:** Coordinates now sit right under the text instead of well below it.

## Bug Fixes

- **Aura bar backgrounds:** Aura-only bars keep their configured background color and transparency with Bar Shows Stacks on, and dimmed aura entries keep the intended opacity.
- **Shrink / Expand:** Aura Indicators now match the Live Preview in game, growing from the center with the border following the icon.
- **One-pixel borders:** Border Thickness Mode shows One-pixel when Profile One-pixel Borders is on, instead of a mode that isn't drawn.

## Performance

- **Smoother unlock mode:** Hovering panels, groups, and names no longer stutters, and entering or leaving unlock mode no longer stalls.
- **Faster settings clicks:** Ticking checkboxes, switching between icons and bars, and picking groups or panels no longer briefly freeze the game.
]],
        },
        ["2.8"] = {
            markdown = [[
## New Features

- **Unified Indicators:** Texture, Text, and Trigger panels are now one Indicator panel type, with Icon, Texture, or Text displays. This brings their overlapping features into a much simpler system focused on what you want to track and how you want to see it, while preserving nearly all existing functionality. Configure labels, timers, charges, aura stacks, and item counts through familiar settings tabs.

  - **Updating:** Existing panels, older imports, and saved templates convert automatically. Multi-entry Text panels split into separate Indicators; check their placement.
  - **Text changes:** Custom wording and formatting may be lost, and specialized charge readouts are simplified. Combined cooldown/aura displays keep aura readouts; add a separate cooldown Indicator to show both.
  - **Migration caveats:** Unsupported Trigger conditions can leave Indicators hidden until edited. Original settings are backed up locally but excluded from exports.

- **Rotation Assistant in panels:** Add Rotation Assistant from CDC's spellbook, or drag it from Blizzard's spellbook, into a normal panel or icon section. Existing Assistant Panels automatically become normal panels with one assistant icon, preserving placement, appearance, enabled state, and saved conditions.

## Polish | QoL

- **Simpler panel creation:** Panel and Indicator are the main choices, with Aura and Totem options beneath them. Saved templates have a separate card browser, and Cooldown Manager Panels is now under Templates > Prefilled Templates, even if you have no saved templates.
- **Stable settings scrolling:** Editing Group settings keeps your place. Switching settings views or collapsing and reopening sections no longer brings back unrelated or stale scroll positions.

## Bug Fixes

- **Copied layouts:** Duplicating groups preserves panel anchors, offsets, cursor anchoring, and links between copied panels, including when copying several groups together.
- **Adding entries:** Name, ID, autocomplete, and spellbook additions consistently honor Icon or Bar presentation. Navigator drops preserve your editing selection, and items still loading keep their intended destination.
- **Arrange Mode:** Cancel correctly restores cast-bar height when thickness is customized.
- **Charge text:** Text keeps the correct size when talent changes alter charge capacity.
- **Ellesmere unit frames:** Fixed repeated position corrections when attaching player or target frames to CDC panels, addressing a reported CPU spike while preserving Ellesmere's saved layouts and size controls.

## Performance

- **Fewer repeated updates:** Reduced repeated panel and aura work during loading, talent/spec changes, and settings updates. Spell and item Indicators reuse unchanged appearance settings while keeping timers, counts, and effects on their existing update cadence.
]],
        },
        ["2.7.2"] = {
            markdown = [[
## New Features

- **Combined previews:** New Cooldown Active and Aura Active choices show your configured effects together in Live Preview. Preview one selected entry or the whole panel.

## Performance

- **Major optimization pass:** Simplified cooldown, charge, resource, and layout updates to reduce repeated work while preserving update timing. Resource bars and editing controls are reused where possible.
- **Target and resource changes:** Target switches and maximum health or power changes cause fewer unnecessary display rebuilds. Hidden Aura Panels and sections stay ready to reappear.
- **Settings and previews:** Less rebuilding while editing settings or dragging previews. Playback keeps its progress through supported navigation, and appearance edits preserve active cooldowns and effects.
- **Display consistency:** Cast previews better match live bars, toggled bar icons regain their borders, and resource bars show current values immediately after form or display changes.
- **Resource editing:** Canceling color previews preserves inherited settings and defaults. Tick-marker and threshold-color edits retain earlier changes.
]],
        },
        ["2.7.1"] = {
            markdown = [[
## Bug Fixes

- **Independent resource bars:** Fixed an anchoring error that could leave resource bars frozen on login or when enabling Independent mode.
]],
        },
        ["2.7"] = {
            markdown = [[
## New Features

- **Unified icon and bar panels:** Ordinary panels can now contain icons, bars, or both. Add either type to the same panel, then use **Display as: Icon / Bar** to change how an entry appears.
    - **Automatic conversion:** Existing Bar Panels and Resources Custom Bars convert automatically, preserving saved appearance and spec restrictions. Bars previously available to all specs remain available to all specs.
    - **Where to edit bars:** Find former Custom Bars in panel and entry settings instead of Resources. They now use the usual panel defaults, Customize/Revert, copying, and templates.
    - **Check your layout:** Attached bars, Resources, and the Cast Bar share **Bar Thickness**, **Stack Spacing**, and **Distance from Panel** controls. Spacing becomes uniform on upgrade, so check your gaps and bar positions. Individual thickness overrides and resource-specific colors and tracking remain available.
    - **Review individual overrides:** Converted bars may retain custom settings to preserve their appearance. If a panel-wide style change does not affect a bar, check that entry's Customize/Revert settings.

## Polish | QoL

- **Faster adding:** Choose Icon or Bar below Add search results, or press Tab to switch without losing your search.
- **Easier navigation:** The Select row stays on one line, with extra destinations under More. Player and Target settings now share a Unit Frames page while keeping their independent positions and panel choices.
- **Clearer group previews:** Group overviews now show attached resources, plus clearer custom-bar names, colors, and spell/aura labels.
- **Better bar previews:** Dragging bars shows animated placement previews that match their configured size. Hover over a bar in the settings preview to see its name.
]],
        },
        ["2.6.3"] = {
            markdown = [[
## New Features

- **Separate panel anchors:** Choose a panel per spec for Resources, Cast Bar, Player Frame, and Target Frame, including panels excluded from auto-anchoring. Unavailable choices temporarily fall back to Automatic and return when available.

## Polish | QoL

- **More complete templates:** Newly saved or updated templates retain more panel settings, defaults, and visible-icon limits. Applying them preserves existing entries, customizations, position, and anchors.
- **Flexible Aura Only templates:** Templates now apply to sections containing ordinary spells or items, turning Aura Only off for those sections while keeping the rest of the setup.
- **Clearer section drops:** Incompatible Aura Only drops show a red outline and explanation. Visible sections take priority over overlapping empty sections.
- **Aura Panel previews:** Preview controls now show only options that apply to Aura Panels.

## Bug Fixes

- **Text positioning:** Edge anchors center text across the border, and changing anchors resets offsets to sensible defaults. Keybind text supports all nine anchors.
    - You may need to adjust your existing text positions after this update.
- **Moving panels:** Moving panels between groups preserves their chosen anchors and offsets. Panels anchored to their group follow the new group with the same relative placement.
]],
        },
        ["2.6.2"] = {
            markdown = [[
## New Features

- **Totem Panels:** Track active totems and summons with new Totem Icon and Totem Bar Panels. Create one from a Group's right-click menu; it fills automatically, with no entries to add.

## Tracking Changes

- **Totem aura tracking retired:** Totem and summon durations can no longer be tracked as auras; aura tracking now follows actual buffs and debuffs only. Existing spell entries are kept, but use a Totem Panel for summon timers such as Tyrant, Dreadstalkers, and Chi-Ji.

## Bug Fixes

- **Pixel glows:** Glow dashes stay aligned around corners, with more consistent sizing and spacing and fewer overlapping bright spots.
]],
        },
        ["2.6.1"] = {
            markdown = [[
## New Features

- **Missing aura reminders:** Optional custom markers and glows highlight missing buffs in combat and missing debuffs on hostile targets. Available on icon and bar panels, with a visible icon required for bars; Aura Panels and Aura Only Sections are not supported.

## Polish | QoL

- **Group buff tracking:** More buffs support “You and your group” tracking on compatible displays. Tracking still follows only buffs you apply.
- **Disabled panels:** Disabled panels appear gray in the Group overview, with clearer badges and tooltips. Disabled badges are also easier to read in Navigator.
- **Clearer aura settings:** Aura Visibility uses simpler choices, and misleading summon-duration descriptions have been removed.

## Bug Fixes

- **Config stability:** Reopening the optional three-column layout no longer overlaps entry tabs. Switching between panel and entry settings keeps your scroll position steady.
]],
        },
        ["2.5.3"] = {
            markdown = [[
## New Features

- **Resource sounds:** Optional alerts when supported resources reach maximum or a chosen amount. Off by default, with per-spec settings and a Combat Only option.
- **Spellbook auras:** Browse Spells, Auras, and Unavailable tabs, search across all three, and double-click auras to add them to a compatible panel.
- **Autocast Shine:** Now available for Aura Glow, Pandemic Glow, and bar aura effects, with size and frequency controls.

## Polish | QoL

- **Panel copying:** Copy Visibility, Arrangement, or Position separately, or choose All Except Position. Compact Mode now copies with Arrangement.
- **Better templates:** Save more of your panel setup, including visibility and layout. Applying a template keeps your panel in place.
- **Cleaner settings:** Menus group related actions, headings share a consistent style, and text toggles sit closer to their labels. Panel conversions are under Panel Type; Visibility and auto-anchoring remain in settings.

## Bug Fixes

- **Multiselect menus:** Enable, disable, duplicate, move, or delete all selected entries from the right-click menu. Moved entries and new copies stay selected.
]],
        },
        ["2.5.2"] = {
            markdown = [[
## New Features

- **Bar text positioning:** Choose from nine anchors, including Center, and fine-tune horizontal and vertical offsets for names and cooldown/ready text. Set panel defaults or customize individual entries, and position Aura Duration separately when needed.
- **Custom bar text positioning:** Position Duration and Stack/Count text independently. Automatic keeps the existing layout.
- **Ready Glow usability filter:** Enable Only While Usable to show Ready Glow only when the spell or item is usable. This optional setting is off by default.

## Polish | QoL

- **Advanced settings in place:** Click a setting name or gear to expand its options directly beneath it. Related controls stay together, with one editor open at a time and checkboxes working independently.
- **Smoother settings navigation:** Expanded options scroll into view, and changing settings preserves your scroll position. Settings Finder and preview shortcuts open the right editor reliably, while narrow layouts keep setting names readable with full details in tooltips.
- **Easier first-time setup:** Empty profiles open a welcome page with New Group as the main action. Optional Modules appears below groups and starts collapsed when all modules are disabled.
- **Clearer empty groups:** Eligible groups and panels stay in the normal Navigator section before you add entries. Empty groups show an Empty badge, and panel counts make room for group names in narrow layouts.

## Bug Fixes

- **Cursor-anchored panel movement:** Unlock panels through the Navigator menu or middle-click and manage them in the unlock toolbar. Panels stay visible while dragging, mover previews clear correctly afterward, and selecting a locked panel no longer shows a dummy cursor.
- **Stable panel positioning:** Adding, removing, hiding, or resizing sections and changing compact layouts no longer cause panel position drift. Offsets and snapping consistently use the base icon grid. Existing offset numbers may change once to preserve the visible base position.
- **Count text without an icon:** Bar count text now respects its saved anchor and offsets when the icon is hidden.

## Development

- **Smaller bug reports:** Standard reports focus on your character's class across all specs while retaining related settings. Generate Full Profile Bug Report includes every class and character when needed. Incomplete or altered reports show clearer errors, and scoped reports cannot replace an entire profile.
]],
        },
        ["2.5.1"] = {
            markdown = [[
## Polish | QoL

- **Attached settings in one place:** Edit resources, custom bars, the cast bar, and player/target frame anchoring from their panel. Choose Icon or Custom Bar beside the Add field.
- **Optional Modules in the Navigator:** Find independent, disabled, or unplaced features here. Disabled modules show a short introduction and an Enable button. Badges mark groups and panels with attached resources.
- **Live Preview on first open:** After login or reload, opening config selects the first loaded group for your class and shows its full preview.
- **Panel rename reminders:** Default-named panels now show an orange exclamation mark in the Navigator. Click it to rename the panel.

## Performance

- **Faster settings pages:** Entry and custom-bar settings with Sound Alerts open faster.
- **Less resource-bar overhead:** Reduced repeated settings work, especially with aura overlays.
]],
        },
        ["2.5"] = {
            markdown = [[
## New Features

- **Panel Templates:** Right-click a panel and choose Templates > Save as Template to keep its look, layout, sections, and Group position. Templates are account-wide, so new panels on any character or spec can start from one, or apply one to an existing panel. Entries are never saved.
- **Aura text in text panels:** `{aura}` shows the tracked aura's remaining time, `{aurastacks}` its stacks, and `{?aura}...{/aura}` shows text only while the aura is active. On an aura entry, `{status}` becomes a live countdown. Spell entries on text panels gain the Aura Tracking section.
- **Cooldown Press Flash:** An optional Effects tab setting for icon panels. Pressing a spell that is still on cooldown or out of charges flashes its icon red. Presses blocked only by the global cooldown do not flash. Color, duration, and combat-only are adjustable.
- **External anchor for other addons:** Right-click a panel in the Navigator and choose Use as External Anchor. Addons like BigWigs can then anchor to CooldownCompanionExternalAnchor once, and it follows the chosen panel for each spec.

## Polish | QoL

- **Advanced settings always reachable:** Gears no longer vanish when a feature is off or inherited. Clicking one opens its panel read-only with a single gold button to turn it on or customize it. The settings finder now finds these too.
- **One dropdown per visibility rule:** Show & Hide Rules are now dropdowns instead of stacked checkboxes, for panel entries and custom bars. Conflicting choices grey out instead of unchecking each other, and multi-select shows Mixed until you pick.
- **Tracked on covers group and pet:** You and your group and Your pet are now choices in the Tracked on dropdown.
- **Drop ghost in the Live Preview:** While dragging a spell or hovering an add suggestion, a dimmed copy of the panel's cell shows exactly where the entry will land. Empty placeholder boxes are gone.
- **Easier section drops:** Drop anywhere to add to the row, or bring the cursor near an edge or an existing section to land there. Gold chevrons show the growth direction, and moving a section previews where it will sit.
- **Ghosted entries on unlocked panels:** Entries hidden by their rules show at ghost opacity while the panel or Group is unlocked, so an empty-looking panel can still be seen and dragged.
- **Copy Panel Settings carries Max Visible Buttons:** Copying onto an empty panel now includes the source's visible limit.

## Bug Fixes

- **Summon timers stay on the right spell:** An instant cast right before a summon appeared or expired no longer steals the summon timer. Summons also track from their first cast in combat.
- **Aura-only summon entries:** A standalone Aura entry for a guardian summon now shows its remaining duration on icon and bar panels. Its aura settings note that the timer comes from the totem slot.
- **Attached bars no longer overlap sections:** Resource bars and the cast bar now sit past a sectioned panel's full footprint, matching the Live Preview.

## Performance

- **No more shapeshift stutter:** Druid form changes and rogue Stealth or Shadow Dance no longer hitch the game.
]],
        },
        ["2.4"] = {
            markdown = [[
## New Features

- **Settings Finder:** A new Find field searches settings for the Group, Panel, Entry, Resource, Custom Bar, Cast Bar, or Unit Frame currently being edited. Results can jump across tabs, open collapsed or Advanced sections, and highlight the exact option.
- **Timer text visibility:** Cooldown and aura timers can appear always or only during independent 1–60 second windows across icons, bars, Aura Panels, and custom bars. Warning, Critical, decimal, and Pandemic marker behavior now follows these choices more clearly.

## Polish | QoL

- **Middle-click lock toggles:** Middle-click a Group or Panel row in the Navigator, or an eligible Panel tile in the Group overview, to toggle its locked state wherever an on-screen mover is available.
- **Settings in predictable homes:** Cooldown/spell, aura, and interaction settings are grouped more consistently. Text, color, layout, alpha, tooltip, and ping controls now appear where players are more likely to look for them.
- **Clearer Preview Command Center:** Preview choices are grouped into Cooldowns & Charges, Auras, and Feedback & States, with shorter labels and cleaner spacing.
- **Better empty-panel guidance:** Empty panels explain how to add the first spell or item through search, direct IDs, or drag-and-drop. Aura Panels also clarify how the first aura determines buff or debuff tracking.

## Bug Fixes

- **Summon timers stay on the right spell:** Casting an instant right before a summon appeared or expired could label that summon as the instant, so an unrelated icon (Implosion after Call Dreadstalkers, for example) later showed a summon timer instead of its cooldown. Summons are now only matched to spells known to create them.
- **Standalone Aura entries for summons:** An Aura-only entry for a guardian summon such as Call Dreadstalkers now shows the summon's remaining duration on icons and bars, just like the matching spell entry, and returns to its hidden or dimmed state when the summon ends. The entry's aura settings note when an ID is a summon shown from the totem slot.
]],
        },
        ["2.3"] = {
            markdown = [[
## New Features

- **Unlock Mode, rebuilt:** Unlocking your layout is now a focused workspace for positioning, sizing, and managing every mover directly on screen.
  - **Quieter controls:** Movers rest cleanly until hovered or selected, and dragging hides extra chrome so your real layout stays easy to see.
  - **One complete toolbar:** Browse groups, panels, sections, the Cast Bar, and Resource Bars in a scrollable tree, then solo, hide, lock, open settings, change anchors, or reset them from one place.
  - **Resize in place:** Drag, scroll, or type exact sizes for panels and independent bars. Cursor-anchored panels park beside a movable Dummy Cursor while you work instead of chasing the mouse.
  - **Smarter layout tools:** Crisp color-coded snap guides hold steady, Panel Sections can wrap into rows, and sections can be selected and adjusted with the same on-screen controls as their panel.
- **More capable Custom Bars:** Buff bars can track your group or pet, dim while inactive, and hide based on cooldown or charge state without shifting the surrounding stack.
- **Low-time colors for auras:** Aura timers can use your Low Time Threshold colors and forced decimals. Mixed cooldown and aura displays opt in with Apply to Aura Text, while aura-only displays use the setting automatically.
- **Druid resources across forms:** Balance, Feral, and Guardian Druids can keep their specialization resources visible while shapeshifting without losing the resource used by the current form.
- **Active-aura resource colors:** Continuous resource bars can use a separate fill color while their tracked aura is active, with matching Live Preview support.

## Polish | QoL

- **Faster Live Preview customization:** Selecting an entry now cleanly switches the preview and settings to that entry, preserves your place, and offers a one-click Customize action for inherited settings. Irrelevant options stay hidden and stacked aura previews more closely match the finished result.
- **Cleaner panel setup:** Empty groups now open with a focused panel picker, and the preview filter can hide disabled entries alongside unavailable ones.
- **Sharper layout chrome:** Unlock borders, lock badges, and resize grips are now crisp and consistent, including after UI scale or resolution changes.

## Bug Fixes

- **More reliable aura tracking:** Blade Flurry and Dancing Rune Weapon now detect the correct buffs, while Heating Up and Hot Streak can be tracked separately. New unit and Aura ID overrides handle future detection misses, and Aura-only entries can track pet buffs directly.
- **Auras stay visible through unusual states:** Aura displays no longer go blank in vehicles, during teleports, or through cutscenes, while friendly-target debuffs and dismissed pets still fail closed correctly.
- **Attached layouts stay stable:** Anchored unit frames no longer blink back to their original position for a frame. Compact Mode preferences also survive reloads and automatically resume when an attachment no longer needs the full panel footprint.
- **Entry colors apply correctly:** Clicking an inherited Border Color now starts entry customization immediately, and active aura bars respect entry-level Aura Timer and Bar colors before falling back to the panel color.
]],
        },
        ["2.2.1"] = {
            markdown = [[
## Polish | QoL

- **Max Stack Border for every segmented resource:** Combo Points, Holy Power, Chi, Arcane Charges, Runes, Soul Shards, and Essence can now show the Max Stack Border, joining Maelstrom Weapon and the aura-stack bars. The border lights when the resource is completely full, works in combat, and now always draws as one continuous outline around the entire bar instead of ringing each segment. Each resource gets its own Max Stack Border section in its settings panel, off by default.

## Performance

- **Lower CPU usage:** A general efficiency pass trimmed background work throughout the addon, most noticeably during busy combat. Fades now rest once settled and hidden bars pause their updates until they reappear. Nothing looks or behaves differently.

## Bug Fixes

- **Config preview bars keep their identity:** A preview bar in the config canvas that gets reused for a different resource no longer briefly shows the previous resource's text maximum or border settings.
- **Resized bars drop stale borders:** Resizing a resource bar in the config canvas can no longer leave an outdated border outline behind.
]],
        },
        ["2.2"] = {
            markdown = [[
## New Features

- **Panel Sections:** Icon panels can now grow sections: small clusters of icons pinned to any of eight anchor spots around the panel's main row, each with its own icon size, spacing, and offsets. Build them entirely by drag and drop in the config preview: drag an icon past the row to create one, drag into a section to join it, and grab a section's handle to move the whole cluster to another spot. Sections ride the main row as it grows and shrinks, and anything anchored to the panel stays put.
  - **Aura Only Sections:** any section can be flipped to show only its auras that are actually active. They appear when applied, pack together, and take no space when they fade, just like an Aura Panel, while the rest of the panel keeps its normal fixed buttons.
- **Copy panel settings with a click:** Right-clicking a panel in the Navigator now offers Copy Panel Settings To... with a choice of Appearance, Indicators, or All Panel Settings. Eligible panels glow green, and clicking one applies the settings instantly. The mode stays armed, so setting up a new class to match your main is a few clicks through Browse Other Classes. The copy carries the panel's look but never touches its position, layout, visibility rules, name, or entries. This replaces the old presets and Copy Style From menu.

## Polish | QoL

- **Live buff names on bars:** Bars tracking a buff now show the name of the buff that is actually active, so a Roll the Bones bar reads the roll you got instead of always saying "Roll the Bones".
- **Multi-outcome buffs match every outcome:** A spell entry with aura tracking now lights up for every buff its cast can apply, with the matching icon and aura sounds, no hand-typed Aura IDs needed.
- **Escape cancels config drags:** Pressing Escape during any drag in the config preview, reordering included, now snaps everything back without closing the config window.
- **Layout tab moved first:** The Layout tab now leads a panel's settings tabs, and the Resources and cast bar pages follow the same order. Since Layout always edits the whole panel, it now shows a small note saying so while an entry is selected.

## Bug Fixes

- **Smooth max-stack borders and colors:** Resource bars no longer stutter, blink, or flash the wrong color for a moment when a resource hits max stacks. Pixel-style glows across the addon also no longer visibly restart their animation during internal refreshes.
- **Buffs with enemy-facing effects track correctly:** Buffs like Galactic Guardian, whose spell data looks enemy-facing to the game, are now tracked on you instead of your target, so their icons light up when the buff procs. Existing profiles heal themselves on next login.
- **Proc and Ants glows work on Aura Panel entries:** Choosing the Proc or Ants aura glow style on an Aura Panel entry no longer throws an error, and the glow renders at the expected size.
- **Segmented stack bars stay inside their borders:** On bars showing an aura's stacks as segmented blocks, the fill color no longer bleeds a hairline outside the segment borders into the gaps.
]],
        },
        ["2.1.4"] = {
            markdown = [[
## New Features

- **Track buffs on your pet:** Buff entries can now track auras on your summoned pet, including their icon, timer, and aura sounds. The option appears only for characters that can command a pet and is separate from group-member tracking. If a pet buff does not match automatically, correct the tracked aura in the entry's aura list.

## Polish | QoL

- **Navigation points to the exact setting:** Clicking a gear or Customizations link now scrolls the destination setting into view and briefly highlights it, so you no longer have to hunt through the opened tab.
- **Duplicate and edit immediately:** Duplicating a single panel entry now selects the new copy automatically, keeping the preview and editing controls focused on the result.
- **Selected entries stay visible while filtering:** With Hide unavailable entries enabled, unavailable entries currently selected for editing remain visible in the panel preview until you deselect them.
]],
        },
        ["2.1.3"] = {
            markdown = [[
## New Features

- **Channel tick marks:** Channeled spells can optionally show configurable tick marks on the cast bar when damage or healing occurs. The second-to-last tick can have its own highlight color, and chained Disintegrate or Arcane Missiles casts carry the final tick into the next cast.

## Polish | QoL

- **Tidier cast effect settings:** Cast bar spark controls now live together under Appearance, and the spark trail option only appears while the spark is enabled.

## Bug Fixes

- **Cast bar works with name text hidden:** Hiding the cast name no longer causes an error every time a cast begins.
- **Cast bar spark stays inside the bar:** The spark trail no longer bleeds past the cast bar's edges.
- **Cursor-anchored panels work reliably:** Enabling, configuring, or closing a preview for a cursor-anchored panel no longer causes an error that interrupts cursor positioning.
- **Aura glows use the correct dash count:** Pixel Dashes aura glows now use the configured five-dash default in live displays instead of falling back to two.
- **Unit frames stay attached after reloads:** Player and target frames anchored through Cooldown Companion remain attached to the intended panel after reloads and delayed layout updates from unit-frame addons.
]],
        },
        ["2.1.2"] = {
            markdown = [[
## New Features

- **Totem and summon durations:** Entries for spells that summon totems or guardians can now show the summon’s remaining duration like a tracked aura, including aura-style swipes, bar fills, duration text, and glows. Turn on Track an Aura for the entry to use it.
- **One-stack aura counts:** Aura-tracked panel entries and Custom Bars can optionally show a count of 1 on the first stack. The existing behavior remains the default, and the option only appears for auras that can stack.

## Bug Fixes

- **Aura Panels stay visible while arranging:** Aura Icon and Aura Bar panels now remain visible while unlocked, dragged, nudged, or while another panel is selected. Their previews also preserve configured icon proportions, borders, icon placement, and bar layout.
- **Aura and resource bars stay in order:** Resource bars that disappear during form changes no longer leave aura glows behind, and hide-when-inactive Custom Bars no longer overlap resource bars as resources come and go.
- **Charge counts remain visible during active auras:** Icon entries using Show Text or Show Swipe and Text now keep their charge count visible and updating alongside the cooldown countdown.
]],
        },
        ["2.1.1"] = {
            markdown = [[
## Performance

- **Reduced UI overhead:** Cooldown displays now do less unnecessary work during updates, and the configuration window creates fewer unused controls.
]],
        },
        ["2.1"] = {
            markdown = [[
## New Features

- **Config redesign: one set of tabs for everything.** The separate Overrides tab is gone. Selecting an entry now turns the panel's own styling tabs into a view of that entry, so panel-wide settings and per-entry customizations live in the same place.
  - Settings that follow the panel appear grayed with a gold "Customize for this entry" button. Customized sections edit live and offer "Revert". Hovering a grayed control explains why it is locked.
  - A Customizations list at the top of each entry's Settings tab shows everything the entry customizes, with per-section Revert, Revert All, and links that jump straight to where each setting is edited.
  - **Copy Customization To...:** right-click an entry to copy one or all of its customizations to other entries. Compatible targets get a green ring in the Live Preview; click to apply, and keep clicking to spread the look across several entries, even on other panels.
  - The Visibility tab is now the home for everything that decides when an entry shows: Show & Hide Rules and Talent Conditions moved there under a Load Conditions heading. The entry Settings tab is leaner as a result.
  - Custom bars now use a single Settings tab with the same sections and order as panel entries, replacing their old four-tab cluster.
- **Aura Panels:** New Aura Icon and Aura Bar panel types show only the auras that are currently active, packed tightly in your configured order. Inactive auras take no space, so no more permanent gaps. A Collapse Direction setting controls whether the block packs from the start, the center, or the end, and it all works in combat.
- **New resource bars:** Icicles for Frost Mages, Tip of the Spear for Survival Hunters, and a Devourer Demon Hunter bar that tracks progress toward Void Metamorphosis, then becomes the Collapsing Star bar while transformed. All support the full resource kit, including segmented display and a max-stack border glow.
- **Stack threshold colors:** Aura-tracked entries can recolor their stack count at a chosen stack threshold, with an optional second color at max stacks. Works in combat on icons, bars, and custom bars.
- **Low Time Threshold:** Cooldown text can change to an alert color and/or show tenths (like `4.8`) below a chosen number of seconds, with an optional second, more urgent window (for example orange under 10, red under 3).
- **Centered growth:** Panels can now grow from the center. A partial last row sits centered under the full rows, and the panel's midpoint stays put as entries come and go, including Compact Mode repacking.
- **While Aura Active section:** One place on the Appearance tab now controls what the aura display does to a button, with a clear Cooldown dropdown: Hidden by Aura, Show Text, or Show Swipe and Text. The text options keep the cooldown countdown and the charge count readable during the aura. Keeping the spell's cooldown swipe visible during the aura is back for the first time since 1.22, and old imports that used it recover the setting automatically.
- **Desaturate while aura active:** Aura-tracked entries can gray out their icon while the tracked aura is running, alongside the existing option for while it is missing.
- **Per-entry Pandemic:** The pandemic marker is now an Auto (Debuffs Only) / On / Off dropdown, and both the marker and the effect can be customized per entry.
- **Block bar upgrades:** Segmented stack bars gain a Segment Gap setting with five preset widths, and auras with up to 30 max stacks now render as blocks (the old cap was 20).

## Polish | QoL

- **Tracked Aura ID:** The Aura Tracking section now shows the spell ID of the aura an entry actually tracks (Moonfire shows the debuff's ID, not the cast spell's), so there is no guessing what an entry resolved to.
- **Hide unavailable entries from the preview:** A corner toggle on the panel preview hides unlearned or talent-gated entries and reflows the layout to what your current character actually sees. View-only and session-only; nothing saved changes.
- **Settings hide with their text:** Options that only affect a hidden text no longer clutter the config. Turn the text back on and they return exactly as configured.
- **Orientation switches keep your growth choice:** Changing a panel's orientation converts a centered growth direction to the new axis instead of dropping it.

## Bug Fixes

- **Cast bar survives talent changes:** The addon's cast bar no longer stays hidden after applying talents or switching specializations.
- **Aura tracking watches the right aura:** Track an Aura now follows the aura a spell actually applies, on the right unit. Fire Breath tracks its debuff on your target instead of the cast spell on you, and Shield of the Righteous tracks its buff on you. Aura suggestions in the add box now offer the applied aura directly.
- **Glows turn off when disabled:** Turning off Show Ready Glow removes the glow immediately instead of leaving it stuck until a reload. The same fix protects the proc glow, aura glow, and key press highlight.
- **Per-entry "off" now sticks:** Disabling a checkbox on a customized entry when the panel has it enabled (for example Flip Icon Side) now persists instead of silently reverting to the panel's setting.
]],
        },
        ["2.0.1"] = {
            markdown = [[
## Bug Fixes

- **Indirect target aura tracking:** Frost Mages can now add Freezing from Aura suggestions when Shatter is available. Other player-applied harmful auras that are not directly castable can be added by entering their exact spell ID.
- **No stale cooldown numbers:** Ready icons no longer retain old countdowns after config changes or cooldown previews. Real cooldown, charge-recharge, displayed GCD, and preview timers remain visible while active.
- **Reliable cast bar ownership:** The Blizzard player cast bar remains hidden whenever Cooldown Companion's cast bar is enabled, even after Edit Mode changes or overlay transitions. The talent-change progress bar still appears, and disabling Cooldown Companion's cast bar restores an active Blizzard contextual overlay.
- **Player-owned target debuffs:** Harmful target aura trackers no longer activate for the same debuff applied by another group member. Helpful aura tracking on yourself or group members is unchanged.
- **Combat-safe aura displays:** Aura displays continue updating through combat instead of freezing. Changes requested while aura access is restricted wait safely and apply after combat ends.
- **Correct aura state in vehicles:** Aura icons, bars, texture panels, and custom aura bars no longer all appear active from an unrelated aura when vehicle or unit reaction changes. Groups hidden for Vehicle / Override UI also now recognize vehicle occupancy even without a vehicle action bar.

## Performance

- **Smoother panel configuration:** Selecting entries and adjusting settings now causes fewer unnecessary updates to gameplay displays, reducing short stutters. Changes still appear immediately in Live Preview and apply to gameplay displays when you finish the interaction.
- **Faster Arrange Mode exit:** Finishing Arrange Mode now uses one combined layout refresh, reducing the noticeable pause on larger profiles.
]],
        },
        ["2.0"] = {
            markdown = [[
## Cooldown Companion 2.0

Cooldown Companion 2.0 is the 12.1 release, and it is the largest update the addon has ever shipped. The settings interface has been redesigned from scratch, aura tracking has been rebuilt on a new foundation, and layout editing is completely new. One goal drove virtually every interface decision: make the addon more approachable and intuitive. Your displays themselves should still look and behave the way you remember. Existing profiles migrate automatically, but export a backup before updating.

## The 12.1 Rework

### The aura rebuild

- **Why everything aura changed:** 12.1 tightened addon security, and auras were the main target. Blizzard's reasoning: just knowing an aura appeared is enough for an addon to detect a combat event and automate a decision around it. So while you are in combat, in an encounter, in Mythic+, or in a PvP match, the game no longer answers addon questions about auras at all. No addon can ask what auras a unit has, how much time is left on one, or how many stacks it is at. Instead, Blizzard provides new display building blocks: the addon builds and styles the display and declares what it should track, and the game itself fills in the icon, timer, and stacks and decides when it appears. The addon can never read back what its own display is showing; even asking whether one of its own aura icons is currently visible returns a value it is not allowed to look at.
- **Aura tracking, rebuilt from the ground up:** Cooldown Companion's aura tracking is rebuilt on those building blocks, so every aura display keeps working and always agrees with the game. The trade shows up all through this changelog as one rule: showing aura state works, reacting to it does not. That is why features like glowing while an aura is missing, hiding while it is active, stack-reactive effects, and live tooltip values are gone; Changed & Removed below covers each one. Tracking is also narrower by design: an entry tracks your own buffs on yourself (or your group, see below) or your own debuffs on your target, and never a mix of buffs and debuffs. The rebuild also upgraded what these systems can do:
  - **Aura glow styles:** Active auras can now glow with Solid, Pulse, Color Shift, Dashes, Ants, Proc, or Overlay styles, each with its own controls.
  - **Pandemic visuals:** Pandemic display now uses the game's own pandemic timing, with one Pandemic section in the config covering the glow, the bar marker, and the duration-text marker.
  - **Smarter aura search:** Autocomplete and typed names now resolve to the aura a spell actually applies, so entries like Rake find the debuff instead of the ability.
  - **Aura sounds:** Sound alerts now play through the game's native aura sound system and can fire on aura applied, stack gained, and removed.
  - **No more Cooldown Manager dependency:** Aura tracking no longer relies on Blizzard's Cooldown Manager in any way. You can disable the Cooldown Manager entirely in Blizzard's settings and keep full addon functionality.
  - **Snappier aura displays:** The old system needed layers of addon work to keep aura displays feeling responsive; the game now drives them directly. Target-based auras no longer have any update delay, so switching targets shows the right auras instantly.
### The interface redesign

- **A brand-new settings window:** The configuration interface has been redesigned end to end. A searchable Navigator tree on the left replaces the old column layout, and everything is edited in one wide workspace with a Live Preview at the top and settings laid out in clean two-column rows below.
  - **Edit from the preview:** Click an entry in the Live Preview to select it, drag entries to reorder them, and watch every setting apply to the preview as you change it. Previews never touch your real displays.
  - **Visibility, in one place:** Load Conditions mixed two different ideas under a name that suggested neither. It is now a Visibility tab split into two plain questions, who can use this and where to hide it, with the panel's Alpha settings moved in alongside.
  - **One home for bars:** Resource Bars, Cast Bar, and Unit Frames now live in a single Bars & Frames workspace with the same preview-first editing.
  - **Panels are created from the group overview:** Selecting a group shows a preview of all its panels, and new panels are created right there from panel-type cards.
  - **One Import and Export:** All of the scattered import and export buttons are consolidated into single Import and Export modes that handle profiles, groups, panels, Custom Bars, and Resources.
- **Unlocking and arranging, redone:** Unlocking your layout now opens a full arrange mode with drag snapping, edge resizing, one-pixel nudging, and live coordinates. Escape or the Cancel button reverts every move you have not yet saved (locking a frame saves its position), the minimap button toggles arrange mode with a right-click, and the config shows clear locked/unlocked state at all times.

## New Features

- **Track a buff on your group:** Buff entries have a new Track on Group Members option for spells like Lifebloom that usually sit on someone else. It tracks your own casts across your party or raid, with the same 12.1 limits as everything else: it cannot tell you who has the buff, and if several people have it at once the displays overlap.
- **Entry pings:** Turn on Allow Pings for a panel and its entries answer the ping keybind exactly like Blizzard's Cooldown Manager, letting you ping your cooldowns to your group. Spell entries ping; aura entries stay quiet, matching what Blizzard pings in the Cooldown Manager.
- **Spellbook window:** A compact spellbook side window lists your known spells so you can drag them straight into panels while configuring.
- **Icon Zoom:** Icons, bar icons, the cast bar icon, and trigger icon displays now offer a WeakAuras-style zoom that crops the icon's borders.
- **Duration Format:** One Duration Format setting now controls how both cooldown countdowns and aura duration text are written, per panel.
- **Custom Icon Strata:** The icon layering editor now exposes eight real, reorderable layers. Put Cooldown Swipe above Aura Display to keep a spell's own cooldown visible while its aura runs.
- **Text panel redesign:** Text panels now size themselves automatically from their font and content, with a Padding control, and formats are edited in a live in-config editor instead of a popup.
- **Resource bar aura borders and stack lane:** Resource aura tracking can now draw a whole-bar border and an independent stack lane, each with its own toggle and color.
- **Maelstrom Weapon stack shapes:** Maelstrom Weapon's stack display now offers three shapes: the classic overlay, one segment per stack, or a single continuous bar.
- **Group multi-select actions:** Groups now support batch actions from the group list, including enable, disable, duplicate, and delete across many panels at once.
- **Tooltip controls:** Tooltips now have position options and a hide-in-combat setting.
- **Per-panel auto-anchoring control:** Individual panels can now be included in or excluded from resource bar, cast bar, and unit frame auto-anchoring.

## Polish | QoL

- **Preview command center:** All config previews (glows, conditional visuals, health effects, casts, and more) are grouped into one picker with a play/stop button on the Live Preview.
- **Browse Other Classes, full workspace:** Browsing another class now opens the same full editing workspace as your own class instead of a limited read-only view.
- **Segmented stack bars restyled:** Each stack block now draws its own border ring in place of the bar's single outer ring and background, so stacks read as separate blocks.
- **Panel orientation sticks per mode:** Icon, bar, and text panels each remember their own horizontal or vertical arrangement, and switching display modes no longer resets a panel to vertical. Existing panels keep their current layout on update.
- **Adding entries keeps single-line panels single-line:** When a panel shows one full row or column, adding entries now widens the line instead of starting a surprise second row. Deliberately wrapped panels are untouched.
- **UI skin friendly:** Addon skins such as ElvUI can now style the config window's checkboxes and sliders, and a skinned settings pane keeps its own colors.
- **The config window remembers itself:** Window size and position persist between sessions, the preview/settings split is draggable, and double-clicking the resize grip resets it.
- **Clickable breadcrumbs:** Every ancestor in the Editing breadcrumb is clickable for fast navigation back up.
- **Color pickers save on close:** Color changes apply live while you drag and save when the picker closes, so previews and undo behave predictably.
- **Slider input polish:** Typed slider values snap to the slider's step, and mouse-wheel edits apply to the live display immediately.
- **Clearer preview tooltips:** Preview entries spell out their status (hidden, unavailable, overridden) instead of leaving you guessing.

## Changed & Removed

12.1 aura restrictions (Blizzard-imposed; no addon can work around these):

- **Aura tracking is player-and-target only:** An aura entry tracks your own buffs on yourself or your own debuffs on your current target. Tracking auras on arbitrary units, or auras cast by other players, is no longer possible for any addon. This also means debuffs that enemies put on you cannot be tracked; the game hides which debuffs you have from every addon. Existing entries are converted automatically based on whether the aura is a buff or a debuff. Custom bars follow the same rule: the manual tracked-unit picker is gone, and any saved unit choice switches to automatic on update.
- **Buffs or debuffs, never both:** An entry tracks buffs or debuffs, never a mixed list. Mixed lists from old profiles keep whichever side had more auras.
- **Live aura tooltip values are gone:** Tooltips on active tracked auras can no longer show live values such as Ignite's damage or Blazing Barrier's absorb. The game no longer shares that live aura data with addons; entries show the normal spell tooltip instead.
- **Trigger panels no longer take aura conditions:** Aura conditions on trigger panels have been retired. Saved aura conditions stay in your profile but never count as met, so a trigger relying on one will not fire until you reconfigure it.
- **Hide While Aura Active is gone:** 12.1 gives addons no allowed way to hide an entry only while its aura is running, so Hide While Aura Active and its Except in Pandemic variant are removed everywhere, including custom bars. The settings are cleared on update and those entries stay visible.
- **Aura glows only show while the aura is active:** Glowing while an aura is missing and combat-only glows cannot run on the protected aura display, so the Show When Missing and Show Only In Combat glow options are removed on update. The same qualifiers on Texture panel aura effects are removed for the same reason; those effects keep their chosen style, color, and speed.
- **The Icon Fill Timer no longer fills for auras:** The fill has to know how much time is left in order to animate, and the game no longer shares that, so the Icon Fill Timer now runs for cooldowns only. Its Aura Fill Color setting is removed and cleared on update. The aura's own duration text and swipe still show the time remaining.
- **Stack effects that react to the count are removed:** Stack counts are protected values in combat, so the features that read them are gone: the Overlay stack display (existing bars convert to Segmented), the Max Stack Color and threshold colors, the Max Stack Indicator glow, pulse, and color shift, the Stack Text Format choice, and the manual Max Stacks value. This applies to panel entries and custom bars alike; the maximum now comes from the game's spell data.
- **The {?pandemic} text tag is retired:** Pandemic state can no longer be read by addons, so custom text formats cannot branch on it. Saved formats that used the tag are rewritten automatically; the duration-text pandemic marker replaces it.
- **Aura sounds are sound files only:** The addon can no longer hear aura changes, so it cannot play its own sounds anymore; each sound is registered with the game up front and the game plays it, and the game only accepts actual sound files. Aura sound choices that used a built-in Blizzard sound or text-to-speech are cleared on update and need re-picking from file-based sounds.
- **Hidden aura entries reserve their slot:** In Compact Mode, an aura entry that is hidden still holds its layout position. The addon is never told whether an aura is active, so it cannot know a gap opened up, let alone close it mid-combat. Every other hide rule reflows normally; only aura entries hold their space.
- **Dracthyr Soar counts as a regular mount while auras are restricted:** Soar is a buff, and the addon cannot see buffs in combat, encounters, Mythic+, or PvP. In those situations the Regular Mount alpha rule applies instead of the Skyriding one. It corrects itself as soon as auras are readable again.
- **Hide-when-inactive aura bars live in buckets:** Aura custom bars that hide while inactive now collapse through the game's own aura containers, grouped into a player bucket and a target bucket on each side of the resource bar. Bars order freely inside their bucket, a swap control flips which bucket comes first, and an empty bucket can leave a small gap the addon cannot close, because aura state is secret. New aura entries now default to hiding while inactive.

Other changes on update:

- **Folders are retired:** The new Navigator tree took over the organizing job folders used to do, so the folder level above groups is gone. On update, the groups inside each folder move to the top level of the list in the folder's place, keeping their order, and folder-level visibility rules (spec, hero talent, class, character, load conditions) are applied directly to those groups so nothing loads differently. No group is created for the folder itself, so that layer of organization is lost.
- **Adding an entry asks Spell or Aura:** The addon no longer guesses what you meant. New entries always state whether they track the spell's cooldown or the aura it applies, the autocomplete labels each result, and suggestions only offer what can actually work under the 12.1 rules. The rule of thumb the suggestions follow: if it can appear as a buff on you, or it is yours, you can track it. Existing entries keep their converted behavior.
- **Cooldown swipe edge is off by default:** The 12.1 client draws the swipe edge detached from the swipe, and Blizzard's own cooldowns ship with it off. All existing panels flip to edge-off once on update; you can re-enable it per display in the swipe advanced settings.
- **Glows use a new engine:** The LibCustomGlow library is retired; glows are now drawn by Cooldown Companion's own engine. Autocast Shine survives as an addon-rendered style, and the separate Action Button Glow choice merges into the standard Glow. Existing glow settings convert to the closest new style; minor visual differences are possible.
- **Resource aura overlays are borders now:** The old Resource Aura Overlay recolored the bar while the tracked aura ran. That is no longer possible: under the new aura system the addon cannot tell when the aura is active, so it cannot change the bar's own fill color. The only aura-driven look left was covering the whole bar with a translucent wash, which hurt readability, so the overlay now draws an Aura Border around the whole bar instead, in Solid Border or Pixel Glow styles. Your existing overlay settings and color carry over automatically and keep working in combat. The stack lane's maximum now comes from the game's spell data rather than a manual setting.
- **The cast bar is now Cooldown Companion's own:** Blizzard's player cast bar can no longer anchor into the new aura displays, so the addon now draws its own cast bar and hides Blizzard's while the feature is on. It still steps aside for Blizzard's special cast bars, such as crafting and talent commits, and it now always sits at the end of its side of the bar stack instead of at a saved position in the order. The old Enable Cast Bar Styling switch is retired; styling lives behind the Appearance tab's enable toggle.
- **The Hide Cooldown Manager toggle is removed:** Cooldown Companion no longer offers hiding Blizzard's Cooldown Manager. If you hid it through the addon, it will be visible again; use Blizzard's own Edit Mode and settings to manage it. Since aura tracking no longer depends on the Cooldown Manager, disabling it there is completely safe.
- **Custom Icon Strata orders reset:** The layer set changed from six entries to eight real ones, so saved custom layer orders no longer apply and the Custom Icon Strata checkbox turns off.
- **Text panels size themselves:** The manual Width and Height sliders are gone. Custom sizes from old profiles are recalculated automatically.
- **Bar aura effects are border styles now:** The bar Active Aura effect is limited to border styles. Old fill-style choices convert to the closest border style (Pixel becomes Dashes, glow-type fills become Pulse).
- **Dim Instead Of Hide:** The old Use Baseline Alpha Fallback options under the Hide While rules are now called Dim Instead Of Hide (Dim While Aura Inactive for aura entries) and dim at one consistent strength instead of the group's baseline alpha.
- **Middle-click locking is retired:** Middle-click was an undiscoverable second way to lock that behaved differently depending on where you clicked. Use arrange mode, the minimap button, or `/cdc lock`, which now toggles.
- **Slash commands trimmed:** `/cdc bars`, `/cdc frames`, and `/cdc buttons` are retired; the redesigned config makes them unnecessary.
- **Entry reordering is drag-only:** The old reorder menu actions are gone; drag entries in the Live Preview instead.
- **Item fallbacks come from the add box only:** You can no longer set an item fallback by dropping an item from your bags. Use the add box and autocomplete instead.
- **Eclipse is no longer special:** Nothing in the game's data connects the Eclipse ability to its Solar and Lunar buffs, and the built-in exception that papered over that gap aged badly. Druid Eclipse now presents like everything else: one spell entry, plus its two buffs as ordinary aura entries.

## Bug Fixes

- **Rotation Assistant icons show the right state again:** When the recommended action briefly disappeared and came back, the icon could return bright and untinted even though the ability was unusable, because the reset left the addon believing the icon was already dimmed. Dimming and tint now clear properly, so a returning recommendation always draws its real state.

## Profile Compatibility

- **Automatic migration:** Existing profiles migrate automatically on first login, including the folder flattening and every aura conversion above. The addon prints one-time chat notices listing settings it had to adjust or drop; a few documented changes, like the swipe edge default and the Custom Icon Strata reset, happen without a notice. Exporting a profile backup before updating is strongly recommended.
- **1.15 checkpoint unchanged:** Import strings and backups must still have passed through the 1.15 compatibility checkpoint. Strings older than that continue to show recovery guidance.
]],
        },
        ["1.22.1"] = {
            markdown = [[
## New Features

- **Outline + Slug font outlines:** Added an Outline + Slug font outline option for addon text.
]],
        },
        ["1.22"] = {
            markdown = [[
## Polish | QoL

- **Separate cooldown and aura duration swipes:** The single combined swipe toggle is now split into Show Cooldown Swipe and Show Aura Duration Swipe, so you can control each independently. The Blizzard Cooldown Manager aura swipe style now lives inside the Aura Duration Swipe advanced settings. Existing swipe settings carry over automatically after updating.
- **Open bar settings from previews:** In Bars & Frames, clicking a Resource or Custom Bar preview in Layout & Order now opens that bar's settings, matching the Custom Bars & Resources list.

## Bug Fixes

- **Custom Bars follow talent swaps:** Custom Bars with talent or load conditions now appear and disappear correctly right after you change talents, with no reload needed. The config panel's Active and Inactive lists, along with indicator previews, now reflect only the bars that will actually load for your current spec, talents, and conditions.
- **Aura displays ignore spell-only states:** While a tracked aura is active, its entry now reflects aura state only. It no longer dims or hides based on the spell's castability, turns red for range, or desaturates for usability. Normal range and usability visuals return once the aura fades.
- **GCD swipe works with the cooldown swipe off:** On icon panels, Show GCD Swipe now draws the global-cooldown sweep even when Show Cooldown Swipe is turned off. Previously that exact combination showed nothing, so the toggle appeared to do nothing.

## Performance

- **Much lower combat CPU:** A large backend restructuring makes Cooldown Companion now uses roughly a third of the CPU it previously used during combat, and close to none while you are out of combat or idle. Every display behaves exactly as before, including swipes, charges, text countdowns, pandemic glow, proc glows, target-switch behavior, panels, and bars.
]],
        },
        ["1.21"] = {
            markdown = [[
## New Features

- **Cooldown Manager Starter Panels:** Empty groups can now build editable panels from Blizzard's Cooldown Manager in one click, including Essential Cooldowns, Utility Cooldowns, Tracked Buffs, and Tracked Bars.
- **Starter Panel Defaults:** New starter panels use cleaner ordering, centered compact layouts, tracked aura defaults, and safer placement.
- **Zero-Charge Visibility:** Charge-based spell buttons can now be set to appear only when every charge is spent, so abilities like Monk Roll can stay hidden until they are fully out of charges.

## Polish | QoL

- **Better Defaults:**  New icon and bar panels default the following to enabled: Compact Mode, Loss of Control visuals, and Unusable Dimming/Visuals.
  - Compact Mode is disabled if resources, cast bar, or Unit Frames are anchored to the panel in order to maintain stable sizing of those elements.
- **Autocomplete Type Labels:** Add-entry search results now show a simple right-side type label, such as Spell, Aura, Equipment, or Item, making similar spell and aura entries easier to tell apart.
- **Cleaner Manual Adds:** The older Auto Add wizard and extra Manual Add/Add Entry button have been removed. Individual entries still use the add box, autocomplete, and arrow keys + Enter.
]],
        },
        ["1.20.1"] = {
            markdown = [[
## Polish | QoL

- **Live Tracked Aura Tooltips:** With Show Tooltips enabled, active tracked aura entries can now show Blizzard's live aura values, such as Ignite damage over time or Blazing Barrier absorb amount. Bar-mode icon hovers use the same aura-aware tooltip behavior.
- **Custom Bars List Ordering:** In Bars and Frames, the Custom Bars list now follows the layout preview order, making dragged bar positions easier to match with their settings.
- **First-Run Tutorial:** The tutorial now reflects same-class group sharing and folds the empty-panel guidance into the first ability step.
- **Addon Chat Messages:** Messages shown when adding transformed spells now use the same addon chat output style as the rest of Cooldown Companion.

## Bug Fixes

- **Deferred Cooldown Swipes:** Spells such as Nature's Swiftness and Tip the Scales should no longer flash an empty radial cooldown swipe while active and waiting for their real cooldown timer.
- **Charge Display Reliability:** Charge text color and icon desaturation return to the safer pre-Zenith-suppression behavior for charge-based abilities. The Zenith Stomp-specific suppression from 1.20 is backed out for now.
- **Zenith Stomp Follow-Up:** The Zenith Stomp suppression was reverted because it caused broader charge display issues. A safer Zenith Stomp-specific solution will be revisited in a future update.

## Performance

- **Bar Timer Text:** Bar-mode cooldown and aura timers, plus custom resource bar duration text, keep the same selected formatting while doing less background timer text work.
- **Timer Cleanup:** Timer labels now clear more reliably when bars are hidden, reused, or switch display modes.
]],
        },
        ["1.20"] = {
            markdown = [[
## New Features

- **Class-Wide Profile Controls:** Profiles now share more setup across same-class characters, instead of treating every character as a fully separate setup.
  - **Groups:** New groups default to the current class. Same-class alts share those class groups, while Browse Other Classes lets you preview off-class groups without making them active in normal play.
  - **Load Conditions:** Character, class, specialization, and hero talent filters are shown together. Character filters can still narrow visibility inside the class setup.
  - **Resource Bars:** Resource Bars, Resource Aura overlays, and Resource Bar Custom Bars now use one saved setup per class, so same-class characters can share the same bars.
  - **Update Resolver:** On update, if you have multiple same-class characters using the resource module, you will be prompted to pick a character whose setup will be inherited as the new class-wide setup.
  - **Resolver Details:** The kept setup provides the class Resource Bar settings and Resource Aura overlays; Custom Bars from the other same-class setups are preserved and merged into the class setup before the old character-specific Resource Bar copies are cleared.
- **Browse Other Classes:** Browse Other Characters has been expanded into a class browser built for the new class-wide setup model.
  - **Class Library:** Browse Other Classes opens as a class list. Pick a class to inspect that class's saved groups and folders without mixing them into your current class list.
  - **Selection-Based Previews:** Selecting an other-class panel can show a config-only preview of that panel and its parent container. The preview does not make the panel active in normal play and does not change saved data by itself.
  - **Hide Active:** The new Hide Active button can temporarily hide panels from your currently played character, making overlapping other-class layouts easier to inspect.

## Bug Fixes

- **Zenith Stomp Display:** Windwalker Monk Zenith entries now hide the base Zenith cooldown, charges, glow, texture effects, and sound alerts while Zenith Stomp replaces Zenith, then restore the normal Zenith display when the override ends.
]],
        },
        ["1.19.5"] = {
            markdown = [[
## Bug Fixes

- **Death Strike Tracking:** Blood Death Knights can add Death Strike as a normal spell entry again, without it turning into Coagulating Blood unless that aura is intentionally tracked.
- **Surging Totem Cooldowns:** Enhancement Shamans should no longer see Surging Totem as ready while its real cooldown is still running, including in Spell Custom Bars while the totem is active.
]],
        },
        ["1.19.4"] = {
            markdown = [[
## Bug Fixes

- **Timerless Active Auras:** Active auras with no visible duration, such as Sweeping Strikes, now keep their steady active-aura icon instead of briefly showing a cooldown swipe.
- **Unavailable Spell Entries:** Unknown, unlearned, or otherwise unavailable spells no longer stay in live displays or reserve attached-bar space just because their config panel is selected.
]],
        },
        ["1.19.3"] = {
            markdown = [[
## New Features

- **Assistant Panels:** A new Assistant Panel type can show the in-game rotation assistant's recommended next action as a simple locked icon. It supports the display behavior players expect from a cooldown icon while keeping setup focused and avoiding normal manual-entry controls.

## Other

- 12.0.7 ToC Update
]],
        },
        ["1.19.2"] = {
            markdown = [[
## New Features

- **Group Alpha:** Panel groups can now use one Group Alpha setting for directly anchored panels, including texture and trigger panels in the default group anchor mode.

## Polish | QoL

- **Clearer bar indicators:** Active aura and max stack indicators now share the same advanced settings layout, with border choices grouped together and bar effects separated into their own controls.
- **Max stack Pixel Glow controls:** Max stack Pixel Glow can now use the same line controls as active aura indicators, including the number of glow lines.
- **Bar Icon overrides:** Bar-mode buttons can now edit per-button Bar Icon overrides, and promoted Bar Icon overrides keep their flip, offset, and size behavior if group defaults change later.
- **Smaller default solid borders:** Newly enabled solid borders now start at a less oversized default.

## Bug Fixes

- **Duplicated profiles:** Duplicating a profile now keeps character-only groups assigned to their original characters instead of loading every copied character's groups on the current character.
- **Appearance Overrides tabs:** Saved overrides that are inactive for the selected button now show as inactive rows with Revert buttons instead of leaving the tab blank.
]],
        },
        ["1.19.1"] = {
            markdown = [[
## Performance

- **On-demand settings UI:** Normal gameplay can now run without loading the full settings interface until you open it. Release downloads now include the main addon and its companion settings folder, and settings still open from all the usual places.
- **Focused player updates:** CDC now skips extra power and spell-cast activity from other units, keeping cooldown updates focused on your character.
- **Fewer duplicate refreshes:** Cooldown displays should stay just as responsive during event-heavy moments while the addon avoids repeating the same refresh work when several updates happen at once.
- **Lighter key press highlights:** Key press highlights should look and respond the same, while the addon does less background work when no highlight is active.
- **Quieter alpha updates:** Profiles without active alpha fading or forced alpha rules now stop that background updater until something actually needs it.
- **Smoother group refreshes:** Group refreshes, mode switches, and visibility changes should do less rebuilding, while reused buttons still start clean.
- **Faster style-only setting edits:** Changes like icon size, spacing, bar dimensions, text size, and texture styling should update cooldown groups with less rebuilding.
- **Less unrelated aura work:** Player and target aura tracking should behave the same, while busy group, raid, and other activity from unrelated units creates less background work.
- **Refresh reliability cleanup:** Cooldown refresh handling was simplified behind the scenes to keep the recent performance work easier to maintain, with no intended gameplay change.
]],
        },
        ["1.19"] = {
            markdown = [[
## New Features

- **Trinket slot tracking:** Players can add Trinket Slot 1 or Trinket Slot 2 and have the entry follow the on-use trinket currently equipped in that slot.
- **Multiple resource thresholds and ticks:** Resource bars can now show up to three threshold colors or tick markers per resource and specialization.
- **Segmented smoothing controls:** Segmented resource bars and Stack Count bars in Segmented or Overlay mode can now keep smooth animation or snap immediately between segment values per spec or entry.
- **EllesmereUI unit-frame anchoring:** Frame Anchoring now includes one EllesmereUI Unit Frames option for both the full EllesmereUI addon and the standalone unit-frame package, with auto-detect choosing active player and target frames.

## Polish | QoL

- **Resource settings redesign:** Custom Bars & Resources now lets players select enabled resources directly and edit each resource/spec's text, colors, thresholds, ticks, and aura overlay settings from a focused Resource panel.
- **Resource Aura Overlay setup:** Overlay settings have been modernized and now use a compact Aura Tracking-style editor with Overlay Aura, CDM Settings, Pick CDM, selected-aura display, and clear controls.
- **Feral snapshot icons:** Feral Druid aura entries for Rake, Rip, and Moonfire can show the actual active aura icon so Tiger's Fury-snapshotted debuffs are easier to distinguish.

## Bug Fixes

- **Pandemic glow timing:** Pandemic glow now stays stable while a tracked aura remains in its pandemic refresh window and clears as soon as a refresh leaves that range. Button panels and resource-attached custom aura bars use the same behavior.
- **Soul Immolation charges:** Soul Immolation now displays as a charge-based spell when the Devourer Demon Hunter talent gives it 2 charges.
- **Frame-anchored alpha inheritance:** Panels that inherit alpha now keep that inheritance when anchored through unit frames or other external frames.

## Performance

- **Large-profile config refreshes:** The left group list should refresh more smoothly on large profiles, especially when sorting loaded/unloaded groups or searching.
- **Lighter aura updates:** Aura-heavy setups do less repeated work when many auras change at once, helping buttons and aura-backed resource bars stay responsive.
]],
        },
        ["1.18"] = {
            markdown = [[
## New Features

- **Profile-wide visual styles:** The gear menu now includes profile-level font, outline, and bar texture options so players can set one shared look across configurable addon text and bars while preserving local choices for later.
- **Passive cooldown tracking:** Passive abilities that Blizzard exposes as real cooldowns, such as Shaman Reincarnation, can now be added and tracked as cooldown entries.
- **Rune recharge text:** Death Knight Rune bars can now show optional per-segment recharge countdown text, either only on recharging Runes or across all Rune segments.
- **Unusable Visual modes:** The Indicators setting is now Show Unusable Visual, with separate Dim Icon and Desaturate Icon controls so players can use dimming, desaturation, both, or neither.

## Polish | QoL

- **Smoother bar motion:** Bar panels, Custom Bars, resource bars, health bars, and previews now fill and drain more smoothly instead of stepping through choppy value updates.
- **Smarter group and folder icons:** Top-level group rows and folder rows now show the first available child icon when no custom icon is set.
- **Talent picker help:** The talent picker now includes an in-panel help icon that explains border colors, choice talents, spec and hero tree dropdowns, and how multiple talent conditions combine.
- **Rune and Essence spenders:** Death Knight rune spenders and Evoker Essence spenders without real cooldowns no longer show resource recharge as a button cooldown or desaturation. These displays were simplified in order to avoid inconsistent Blizzard-provided information.

## Bug Fixes

- **Form action-bar keybinds:** Keybind text should now stay accurate for abilities on form-replacement action bars, such as Druid Bear Form replacing Action Bar 1.
- **Panel anchoring and alpha:** Panels anchored to other panels should now keep their intended positions on fresh login, and inherited alpha should follow parent visibility and mouseover behavior more reliably.
]],
        },
        ["1.17"] = {
            markdown = [[
## New Features

- **Cursor-anchored panels:** Panels can now use the mouse cursor as an anchor target during gameplay.
  - Cursor-anchored panels keep their normal cooldowns, glows, visibility rules, hide conditions, click behavior, and other panel settings while following the mouse.
  - Resource bars, cast bar, and unit frames cannot anchor to the cursor-anchored panels.
- **Panel Alpha controls:** Panels anchored to another panel can now inherit the target panel's alpha or use their own custom alpha settings.
- **Texture and Trigger Panel anchoring:** Texture Panels and Trigger Panels can now anchor standalone displays to another panel or to a picked frame.

## Polish | QoL

- **Smoother panel movement:** Unlocked panels now use more consistent drag headers, coordinate readouts, help tooltips, reset controls, and one-pixel nudging across regular panels, textures, and trigger panels.

## Bug Fixes

- **Loaded-to-unloaded group dragging:** Dragging a loaded group over the Unloaded Groups section no longer causes a Lua error.
- **Import review window layering:** Import review windows and confirmation popups now open above the main config panel, and import mode uses stable radio-style choices instead of a dropdown that could cover review text.
]],
        },
        ["1.16"] = {
            markdown = [[
## New Features

- **Reviewable imports and profile backups:** Imports now open one review flow for profile backups, groups, panels, folders, Custom Bars, and diagnostic profile strings before anything is applied.
- **Selected-piece profile imports:** Profile backups can restore the full profile or import selected current-class pieces, so players can pull useful panels, groups, folders, and Custom Bars from a backup without replacing everything.
- **Custom Bar cooldown and aura parity:** Custom Bars now follow the same cooldown, charge, global cooldown, and aura tracking behavior as regular bar panels, including player/target aura tracking, target switching, stacks, expiry, pandemic display, and Hide When Inactive.
- **Aura Unit for Custom Bars:** Aura Custom Bars can manually track Player or Target auras, matching standalone aura entries elsewhere in the addon.
- **Optional IconBrowser support:** Settings icon pickers can use IconBrowser for folder, button, trigger-panel, and container icons when it is installed, while the native picker remains the fallback.

## Polish | QoL

- **Clearer import reviews:** The import review window is easier to read over the game background, with larger shadowed review text, clearer spacing, and action buttons that stay attached to the bottom while resizing.
- **More consistent visuals:** Cooldown, aura, charge, visibility, glow, text, texture, trigger-panel, resource bar, custom bar, and health-bar visuals should line up more reliably across the addon.
- **More useful Bug Reports:** Bug Reports now include clearer display context, reasons something may be hidden, and compact profile data, making support reports easier to understand.

## Bug Fixes

- **Spell override visibility:** Cooldown icons set to hide while not on cooldown should stay hidden during temporary spell override states, including (eg Downpour), while still appearing when their saved spell is actually on cooldown.
- **Character auto-anchoring exclusions:** Character-only groups excluded from auto-anchoring now stay excluded, so auto-anchored resource bars, cast bars, and unit frames can move to the next eligible icon panel.
- **Cleaner picker cleanup:** Icon picker windows and sound preview dropdown rows clean up after themselves more reliably.

## Performance

- **Disabled Bars & Frames stay cold:** Resource Bars, Cast Bar anchoring, and Frame Anchoring now stop their ongoing background work when those features are disabled, reducing addon work for players who do not use them.

## Profile Compatibility

- **1.15 checkpoint required:** Cooldown Companion now requires profiles and import strings to have passed through the 1.15 compatibility checkpoint. Older profiles and very old compact import strings now show recovery guidance instead of trying outdated migrations.
]],
        },
        ["1.15"] = {
            markdown = [[
## New Features

- **Custom Bars import and export:** Custom Bars can now be imported and exported directly from the Custom Bars settings, including single bars, selected bars, or all Custom Bars.
- **Spec-aware Custom Bars:** Custom Bars now show as Loaded for the active spec or under Inactive Specs for other specs, with spec icon badges and spec filters to control where each bar belongs.
- **Custom Bars batch actions:** Multi-select actions now work for Custom Bars, including enable/disable, export, and delete.
- **Aura tracking cooldown display:** Aura-tracked icon buttons now have an opt-in Keep Spell Cooldown Swipe setting, letting the spell's own cooldown stay visible while the tracked aura still controls aura icon, glow, visibility, and stack behavior.
- **Profile-wide one-pixel borders:** A new Profile One-pixel Borders option in the config gear menu makes panel, resource bar, and cast bar borders render at one-pixel thickness without overwriting each saved border setting.

## Polish | QoL

- **Advanced settings side panel:** Gear buttons beside enabled config settings now open a focused Advanced Settings editor on the right instead of expanding extra controls inline.
- **Cleaner config previews:** Many preview actions now appear as compact play badges beside their setting, keeping dense config sections easier to scan.
- **Config drag visibility:** The main config window and attached tools now fade while being dragged, making it easier to see the game world and addon layout behind them.

## Profile Compatibility

- **1.15 import checkpoint:** Existing local profiles still open and migrate normally, while newly exported profiles, groups, folders, Custom Bars, and diagnostic strings now include a 1.15 compatibility marker.
- **Older import strings:** Import strings created before the 1.15 checkpoint are now rejected with recovery guidance instead of relying on very old import paths indefinitely.
- **Future migration cleanup:** 1.15 is the bridge release for older local profiles. Open your existing profiles in 1.15 before later cleanup releases remove older migration support.
]],
        },
    },
}
