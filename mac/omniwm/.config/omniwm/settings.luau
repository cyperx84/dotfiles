--!strict
-- OmniWM settings, ported from mac/aerospace/.config/aerospace/aerospace.toml.
-- Shortcuts, app rules and the SketchyBar hook live in init.luau.

local settings: OmniWMSettings = {
    general = {
        defaultLayoutType = "dwindle",
        ipcEnabled = true, -- omniwmctl: SketchyBar and Hammerspoon need it
        workspaceSwitchWrapAround = false,
        animationSpeed = 2,
        slideWorkspaceSwitches = false,
    },

    -- AeroSpace: inner 20, outer 20, top 52 (room for SketchyBar)
    gaps = {
        size = 20,
        outer = { left = 20, right = 20, bottom = 20, top = 52 },
        fullscreenUsesOuterGaps = true,
    },

    -- AeroSpace moves were ['move-node-to-workspace N', 'workspace N']
    focus = { followsWindowToMonitor = true },

    -- Ctrl+Shift+A stands in for accordion: one full-width window at a time
    niri = { defaultContainerPrimarySpan = 1 },

    -- Already covered by JankyBorders, SketchyBar and Ghostty
    borders = { enabled = false, width = 1, },
    workspaceBar = { enabled = false },
    hiddenBar = { enabled = false },
    quakeTerminal = { enabled = false },
    mouseWarp = { enabled = false },

    -- Empty on purpose: clears OmniWM's default Option shortcuts, which would
    -- take Option+Arrow, Option+Tab etc. away from the terminal.
    hotkeys = {},

    workspaces = {
        { name = "1", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "AD36F001-C57E-41A5-AC1D-DF5249D007F0" },
        { name = "2", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "454CECD4-5E9D-4ED1-95D7-979D48817F5F" },
        { name = "3", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "BEB842B5-E894-4791-9FD1-397C3CDD3538" },
        { name = "4", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "248AA883-2261-4D45-943C-79C0E46A232B" },
        { name = "5", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "8B8C45D6-CE9E-41D9-BD50-BE4989D5E3DE" },
        { name = "6", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "5953F2BF-A378-4266-91B2-287174C4FA4D" },
        { name = "7", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "A7D5E104-6985-4516-8ED5-07F144F2A33D" },
        { name = "8", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "0E18F6B0-345A-4078-8B21-33641F07A861" },
        { name = "9", layoutType = "dwindle", monitorAssignment = { type = "main" }, id = "8D4D711C-2B2F-4FEC-86BF-FA952037738A" },
    },
    statusBar = {
        enabled = false,
    },
    statusMenu = {
        hiddenControls = {
        },
    },
}

return settings
