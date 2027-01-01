-- Focus follows mouse via Accessibility API
local lastWinKey = nil

local EMOJI_PICKER_BUNDLE_IDS = {
  "com.apple.CharacterPaletteIM",
}

local function emojiPickerOpen()
  for _, bid in ipairs(EMOJI_PICKER_BUNDLE_IDS) do
    if hs.application.find(bid) then return true end
  end
  return false
end

local function frontmostIsDialog()
  local app = hs.application.frontmostApplication()
  if not app then return false end
  if app:name() == "System Settings" then return true end
  local axApp = hs.axuielement.applicationElement(app)
  if not axApp then return false end
  local focused = axApp:attributeValue("AXFocusedWindow")
  if not focused then return false end
  local subrole = focused:attributeValue("AXSubrole") or ""
  local modal = focused:attributeValue("AXModal")
  if modal == true then return true end
  if subrole == "AXDialog" or subrole == "AXSystemDialog"
     or subrole == "AXSheet" or subrole == "AXSystemFloatingWindow" then
    return true
  end
  return false
end

local function focusCheck()
  pcall(function()
    if frontmostIsDialog() or emojiPickerOpen() then
      hs.timer.doAfter(0.05, focusCheck)
      return
    end

    local mousePos = hs.mouse.absolutePosition()
    local element = hs.axuielement.systemWideElement():elementAtPosition(mousePos)

    if element then
      local current = element
      while current do
        local role = current:attributeValue("AXRole")
        if role == "AXWindow" then
          local pid = current:pid()
          local title = current:attributeValue("AXTitle") or ""
          local winKey = tostring(pid) .. ":" .. title

          if winKey ~= lastWinKey then
            lastWinKey = winKey
            local app = hs.application.applicationForPID(pid)
            if app then
              current:performAction("AXRaise")
              app:activate(false)
            end
          end
          break
        end
        current = current:attributeValue("AXParent")
      end
    end
  end)

  hs.timer.doAfter(0.05, focusCheck)
end

focusCheck()

-- ── herdr summon ────────────────────────────────────────────────────────────
-- alt+e anywhere: focus (or launch) the Ghostty window running herdr, then
-- open the sesh-bro picker by posting the alt+e chord (bound to the
-- sesh-bro.open plugin action in mac/herdr/.config/herdr/config.toml)
-- straight at the app.
--
-- Hammerspoon owns this rather than aerospace + osascript: AppleScript
-- keystrokes spawned from aerospace never reached Ghostty (verified — nothing
-- landed in the pane), while hs.eventtap posts events to the app directly.
-- But window *focus* across aerospace workspaces needs the aerospace CLI: a
-- bare hs.window:focus() silently no-ops when the window lives on another
-- workspace (e.g. an empty space), so we switch workspaces explicitly first.
require("hs.ipc")

local HERDR_PICKER = os.getenv("HOME") .. "/dotfiles/mac/scripts/herdr-picker.sh"
local HERDR = "/opt/homebrew/bin/herdr"
-- Talks to whichever window manager is running (OmniWM or AeroSpace).
local WM = os.getenv("HOME") .. "/.config/sketchybar/plugins/wm.sh"

local function herdrWindow()
  local app = hs.application.get("Ghostty")
  if not app then return nil end
  for _, w in ipairs(app:allWindows()) do
    local title = w:title() or ""
    if title == "herdr" or title:match("^herdr%s") then return w end
  end
  return nil
end

-- Find which workspace holds the herdr window, then switch to it.
-- Returns true on success (window exists and we switched/focused).
local function focusHerdrWorkspace(win)
  if not win then return false end
  local title = win:title() or ""
  if title ~= "herdr" and not title:match("^herdr%s") then return false end

  local ok, out = pcall(hs.execute, WM .. " windows")
  if not ok or not out then return false end
  for line in out:gmatch("[^\n]+") do
    local wpid, ws, wtitle = line:match("^[^\t]*\t(%d+)\t[^\t]*\t([^\t]*)\t(.*)$")
    if wpid and wtitle and (wtitle == "herdr" or wtitle:match("^herdr%s")) then
      local sw = pcall(hs.execute, WM .. " workspace " .. ws)
      if sw then
        -- Let the window manager finish the workspace switch before focusing the
        -- window, otherwise focus can land before the space is visible.
        hs.timer.doAfter(0.1, function() win:focus() end)
        return true
      end
      return false
    end
  end
  return false
end

-- keys.command alt+e = sesh-bro.open (see mac/herdr/.config/herdr/config.toml).
-- Rebind there and this must follow. Both keys go in one sequence — sending
-- the second from a timer callback left herdr stuck waiting for the chord.
local function sendPickerChord()
  local app = hs.application.get("Ghostty")
  if not app then return end
  hs.eventtap.keyStroke({ "alt" }, "e", 100000, app)
end

-- The popup is a pure overlay (not in `pane list`), so there's no pane id to
-- close. Detect whether it's already open via `plugin pane open`'s
-- "popup already open" error, and close it by sending escape (fzf's exit key).
-- Returns "opened", "closed", or "error".
local function togglePicker()
  local ok, out = pcall(hs.execute, HERDR .. " plugin pane open --plugin sesh-bro --entrypoint picker 2>&1")
  local alreadyOpen = ok and (out or ""):find("popup already open", 1, true) ~= nil
  if not ok and not alreadyOpen then
    return "error"
  end
  if alreadyOpen then
    local app = hs.application.get("Ghostty")
    if app then
      hs.eventtap.keyStroke({}, "escape", 100000, app)
    end
    return "closed"
  end
  return "opened"
end

-- Which machine the herdr client is showing. Local means its own selection file
-- names no saved machine, which is the only state where `plugin pane open` on
-- the local server puts the popup on screen: a popup belongs to one server's
-- surface, and the surface of a machine that is not selected is not drawn.
local ENDPOINT_SELECTION = os.getenv("HOME") .. "/.local/state/herdr/client/endpoint-selection.json"

local function showingLocal()
  local file = io.open(ENDPOINT_SELECTION, "r")
  if not file then return true end
  local body = file:read("*a") or ""
  file:close()
  return body:match('"selected_profile"%s*:%s*null') ~= nil
end

-- On Local, open the popup through the API: that is what makes alt+e a toggle,
-- since `plugin pane open` reports a popup that is already open and escape
-- closes it. On another machine, press the key instead: stock herdr runs a
-- plugin key on the machine the window shows, and sesh-bro is not installed
-- there, so alt+e does nothing until the window is back on Local.
local function openOrToggle()
  if showingLocal() then
    return togglePicker()
  end
  sendPickerChord()
  return "chord"
end

local function summonHerdr()
  local win = herdrWindow()
  if win then
    if focusHerdrWorkspace(win) then
      hs.timer.doAfter(0.15, openOrToggle)
    end
    return
  end

  hs.execute(string.format("open -na Ghostty --args --title=herdr -e %q", HERDR_PICKER))

  local tries = 0
  local poll
  poll = hs.timer.doEvery(0.2, function()
    tries = tries + 1
    local w = herdrWindow()
    if w then
      poll:stop()
      if focusHerdrWorkspace(w) then
        hs.timer.doAfter(0.6, openOrToggle) -- let the TUI paint first
      end
    elseif tries > 30 then
      poll:stop()
    end
  end)
end

hs.hotkey.bind({ "alt" }, "e", summonHerdr)

-- Hide sketchybar while WoW is frontmost (it runs windowed-maximized, so the
-- bar draws over it). Event-driven here because a hidden bar stops running its
-- own poll items, and front_app_switched never reaches sketchybar's Lua side.
-- LaunchServices names the WoW process "Wow".
local SKETCHYBAR = "/opt/homebrew/bin/sketchybar"
local function isWow(name)
  return name == "Wow" or (name or ""):find("^World of Warcraft") ~= nil
end
local function syncBarToApp(app)
  local hide = app and isWow(app:name())
  hs.execute(SKETCHYBAR .. " --bar hidden=" .. (hide and "on" or "off"))
end
barGameWatcher = hs.application.watcher.new(function(_, event, app)
  if event == hs.application.watcher.activated then syncBarToApp(app) end
end)
barGameWatcher:start()
syncBarToApp(hs.application.frontmostApplication())
