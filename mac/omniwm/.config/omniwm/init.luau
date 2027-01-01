--!strict
-- OmniWM shortcuts, app rules and events, ported from
-- mac/aerospace/.config/aerospace/aerospace.toml.

local wm = omniwm
local cmd = wm.cmd
local bind = wm.keymap.set

-- ── Launchers ───────────────────────────────────────────────────────────────
-- Launched apps get only these variables, never OmniWM's own environment (same
-- as AeroSpace's [exec] inherit-env-vars = false). Starting OmniWM from an
-- agent pane would otherwise hand that pane's tokens to every app.
local CLEAN_ENV = [[exec /usr/bin/env -i HOME="$HOME" USER="$USER" LOGNAME="$LOGNAME" ]]
    .. [[SHELL=/bin/zsh TMPDIR="$TMPDIR" ]]
    .. [[PATH=/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin ]]
    .. [[/bin/bash -c "$1"]]

local function sh(command: string): { string }
    return { "/bin/bash", "-c", CLEAN_ENV, "omniwm", command }
end

local function launch(chord: string, label: string, command: string)
    bind(chord, wm.act.launch(sh(command)), { label = label })
end

launch("Command+Return", "Ghostty", "open -a Ghostty")
launch("Control+Command+T", "tmux attach", "open -na Ghostty --args -e tmux attach")
launch("Control+Shift+Command+N", "Neovim session",
    "open -na Ghostty --args -e tmux new-session -A -s Neovim nvim")
launch("Control+Command+N", "Notes session",
    [[open -na Ghostty --args -e bash -lc "/opt/homebrew/bin/sesh connect notes"]])

launch("Shift+Command+B", "Zen", "open -na Zen")
launch("Shift+Command+Y", "YouTube", [[open -a Zen "https://youtube.com"]])
launch("Shift+Command+G", "Chrome", [[open -a "Google Chrome"]])
launch("Shift+Command+C", "Codex", "open -a Codex || open -a ChatGPT")
launch("Shift+Command+K", "Claude", "open -a Claude")
launch("Shift+Command+Return", "Jump to waiting agent", "~/.config/sketchybar/plugins/agent_jump.sh all")
launch("Shift+Command+U", "Antigravity", "open -a Antigravity")
launch("Shift+Command+J", "Discord", "open -a Discord")
launch("Shift+Command+I", "iPhone Mirroring", [[open -a "iPhone Mirroring"]])
launch("Shift+Command+M", "Messages", "open -a Messages")
launch("Shift+Command+S", "Sidecar iPad", "~/dotfiles/mac/scripts/sidecar-ipad.sh")
launch("Shift+Command+O", "Obsidian", "open -a Obsidian")

-- ── Focus and move ──────────────────────────────────────────────────────────
-- moveColumn swaps whole tiles, like AeroSpace's `move`. OmniWM's `move` merges
-- windows into a tab group, so it stands in for `join-with`.
bind("Control+Shift+H", cmd.focus("left"))
bind("Control+Shift+J", cmd.focus("down"))
bind("Control+Shift+K", cmd.focus("up"))
bind("Control+Shift+L", cmd.focus("right"))

-- Inverted, as in aerospace.toml
bind("Control+Option+H", cmd.moveColumn("right"))
bind("Control+Option+J", cmd.moveColumn("up"))
bind("Control+Option+K", cmd.moveColumn("down"))
bind("Control+Option+L", cmd.moveColumn("left"))

bind("Control+Option+Shift+H", cmd.moveColumn("left"))
bind("Control+Option+Shift+J", cmd.moveColumn("down"))
bind("Control+Option+Shift+K", cmd.moveColumn("up"))
bind("Control+Option+Shift+L", cmd.moveColumn("right"))

bind("Option+Shift+Command+H", cmd.move("left"))
bind("Option+Shift+Command+J", cmd.move("down"))
bind("Option+Shift+Command+K", cmd.move("up"))
bind("Option+Shift+Command+L", cmd.move("right"))

-- ── Layout ──────────────────────────────────────────────────────────────────
bind("Control+Shift+E", cmd.toggleFocusedWindowFloating())
bind("Option+Shift+T", cmd.toggleFocusedWindowFloating())
bind("Control+Shift+Q", cmd.toggleFocusedWindowFloating())
bind("Control+Shift+V", cmd.toggleSplit())
bind("Control+Shift+T", cmd.setWorkspaceLayout("dwindle"))
bind("Control+Shift+A", cmd.setWorkspaceLayout("niri"))
bind("Control+Shift+W", cmd.toggleFullscreen())
bind("Control+Shift+R", cmd.balanceSizes())
bind("Control+Option+Command+J", cmd.resizeFocused("shrink"))
bind("Control+Option+Command+K", cmd.resizeFocused("grow"))

-- ── Workspaces ──────────────────────────────────────────────────────────────
for number, key in { "J", "K", "L", "U", "I", "O" } do
    bind("Command+" .. key, cmd.switchWorkspace(number))
    bind("Option+Shift+" .. key, cmd.moveToWorkspace(number))
end
for number = 7, 9 do
    bind("Command+" .. number, cmd.switchWorkspace(number))
end
for number = 1, 9 do
    bind("Control+Shift+" .. number, cmd.switchWorkspace(number))
    bind("Option+Shift+" .. number, cmd.moveToWorkspace(number))
end

bind("Control+Shift+N", cmd.switchWorkspace("next"))
bind("Control+Shift+P", cmd.switchWorkspace("prev"))

-- Move to the previous/next workspace, wrapping 1 <-> 9
local function moveBy(step: number)
    return function(ctx: ConfigContext)
        local current = tonumber(ctx.workspace)
        if current then
            wm.dispatch(cmd.moveToWorkspace((current - 1 + step) % 9 + 1))
        end
    end
end
bind("Option+Shift+P", moveBy(-1), { label = "Move to previous workspace" })
bind("Option+Shift+N", moveBy(1), { label = "Move to next workspace" })

bind("Option+Shift+S", cmd.moveToMonitor("left"))
bind("Option+Shift+G", cmd.moveToMonitor("right"))

-- ── Service mode ────────────────────────────────────────────────────────────
-- One key, then back to normal. Escape leaves. Config reloads on save.
bind("Option+Shift+Command+R", wm.keymap.mode("service", { oneShot = true }))
bind("R", cmd.balanceSizes(), { mode = "service" })
bind("F", cmd.toggleFocusedWindowFloating(), { mode = "service" })
bind("H", cmd.move("left"), { mode = "service" })
bind("J", cmd.move("down"), { mode = "service" })
bind("K", cmd.move("up"), { mode = "service" })
bind("L", cmd.move("right"), { mode = "service" })
bind("Delete", function(ctx: ConfigContext)
    if not ctx.windowId then
        return
    end
    for _, window in ctx.workspaceWindows or {} do
        if window.id ~= ctx.windowId then
            wm.dispatch("window", "close", window.id)
        end
    end
end, { mode = "service", label = "Close other windows", reads = { "workspaceWindows" } })

-- ── App rules ───────────────────────────────────────────────────────────────
local assigned = {
    ["com.anthropic.claudefordesktop"] = "3",
    ["com.openai.codex"] = "3",
    ["com.hnc.Discord"] = "4",
    ["io.open-design.desktop"] = "5",
}
for bundleId, name in assigned do
    wm.rule({ bundleId = bundleId, assignToWorkspace = name, assignToWorkspaceForAllWindows = true })
end

for _, bundleId in
    {
        "com.apple.systempreferences",
        "com.apple.SystemProfiler",
        "com.apple.calculator",
        "com.apple.ActivityMonitor",
        "com.apple.notificationcenterui",
        "com.apple.SetupAssistant",
        "com.apple.ScreenSaver.Engine",
        "com.apple.AppStore",
        "com.apple.SoftwareUpdate",
        "com.apple.SecurityAgent",
        "com.apple.archiveutility",
    }
do
    wm.rule({ bundleId = bundleId, layout = "float" })
end
wm.rule({ bundleId = "com.apple.finder", titleRegex = "Info|Copy|Move|Delete|Trash", layout = "float" })

-- ── SketchyBar ──────────────────────────────────────────────────────────────
-- Moves the highlight at once; refresh_spaces.sh fixes counts on its 5s poll.
wm.on("workspace.active", function(event: ConfigWorkspaceEvent)
    local name = event.name
    if name and string.match(name, "^%d+$") then
        wm.launch(sh("FOCUSED_WORKSPACE=" .. name .. " ~/.config/sketchybar/plugins/highlight_space.sh"))
    end
end)
