-- Rex configuration.
--
-- Keymap migrated from ~/.config/herdr/config.toml, ~/.config/tmux/tmux.conf,
-- and Kitty's project jumps. KEYMAPS.md is the reference: every shortcut, the
-- resize mode, the project sessions, and what has no Rex client equivalent.
-- Ctrl+A is the prefix, as in every source. Run `rex config reload` after
-- editing.
--
-- Session management lives in rex_session_manager.lua, the bridge printed by
-- `rex-session-manager init` (the session manager, marks, and project
-- jumps), and in sessions.lua (native session keys and project keys). The
-- project presets are the sessions/ directory beside this file; this file
-- keeps the pane and tab shortcuts.
--
-- No Cmd shortcut or bare Ctrl+H/J/K/L is bound here, so the client's own
-- defaults stay reachable.

local PREFIX = "ctrl+a"

-- Pane focus and resize share these directions.
local DIRECTIONS = {
  { key = "h", direction = "left" },
  { key = "j", direction = "down" },
  { key = "k", direction = "up" },
  { key = "l", direction = "right" },
}

-- Resize mode is available through `rex do client.mode.enter name=resize`.
-- Exclusive, so typing cannot leak into a pane while resizing; Escape and
-- Enter leave it. Prefix+Shift+R is reserved for reload.
rex.mode("resize", { exclusive = true })
for _, entry in ipairs(DIRECTIONS) do
  rex.bind("resize/" .. entry.key, "pane.resize", { direction = entry.direction })
end
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })
rex.bind("resize/esc", "client.mode.exit")
rex.bind("resize/enter", "client.mode.exit")

-- Reload, and send the prefix itself with a double press.
rex.bind(PREFIX .. ">shift+r", "client.config.reload")
rex.bind(PREFIX .. ">" .. PREFIX, "pane.send_key", { key = PREFIX })

-- The session manager, the marks, and the `jump_project` action come from
-- rex_session_manager.lua, written by `rex-session-manager init` (run it
-- again after the binary moves). New tabs start fish: Rex's API otherwise
-- starts the login shell, not the app's terminal startup command. The binary
-- reads the presets from sessions/*.json on every action, so adding, editing,
-- or deleting one needs no Lua edit and no reload.
require("rex_session_manager").setup(PREFIX, { shell = "/opt/homebrew/bin/fish" })

-- Native session keys and the project keys live in sessions.lua, with the same
-- prefix. It binds keys to `jump_project`, registered just above.
require("sessions").setup(PREFIX)

-- The app client showing the session the key was pressed in, so a Mac with
-- more than one Rex app connected still acts on the one in front of the user.
-- Without an attached client, the only connected app client is taken. The
-- subject names the calling action in the errors.
local function app_client(ctx, subject)
  local session_id = ctx ~= nil and ctx.session_id or nil
  local function app_clients(query)
    local listed, list_error = rex.call("client.list", query)
    if type(listed) ~= "table" then
      error(subject .. " could not list the Rex clients: " .. tostring(list_error), 0)
    end
    return listed.clients or {}
  end

  local clients = {}
  if session_id ~= nil then
    clients = app_clients({ kinds = { "app" }, session_id = session_id })
  end
  if #clients == 0 then
    clients = app_clients({ kinds = { "app" } })
  end
  if #clients == 1 then
    return clients[1].client_id
  end
  if #clients == 0 then
    error(subject .. " found no Rex app to act on", 0)
  end
  local labels = {}
  for _, client in ipairs(clients) do
    labels[#labels + 1] = tostring((client.info or {}).label or client.client_id)
  end
  error(subject .. " found more than one Rex app to act on: " .. table.concat(labels, ", "), 0)
end

-- Tabs. Titles come from Rex's generated naming (Workspace.prefersGeneratedTitles
-- in preferences.plist), so tab rename is not bound and sessions.lua sets no
-- window_label.
rex.bind(PREFIX .. ">c", "client.tab.new")
rex.bind(PREFIX .. ">p", "client.tab.previous")
rex.bind(PREFIX .. ">shift+x", "client.tab.close")

-- Cmd+1…9 in the app goes to the last tab when the number is past the last
-- one, but client.tab.goto refuses such an index instead of clamping it. The
-- session's windows are its tabs, in tab order, so count them first and ask
-- for the smaller of the requested index and that count.
rex.action{
  name = "goto_tab",
  title = "Go to Tab",
  description = "Go to a tab by number, or to the last tab when the number is past the last one.",
  category = "Tabs",
  keywords = "tab window switch index last",
  args = { index = "integer" },
  run = function(ctx, args)
    local session_id = ctx ~= nil and ctx.session_id or nil
    if session_id == nil then
      error("go to tab needs the session it was invoked from", 0)
    end
    local viewed, view_error = rex.call("session.view", { session_id = session_id })
    if type(viewed) ~= "table" or type(viewed.windows) ~= "table" then
      error("go to tab could not read the session's tabs: " .. tostring(view_error), 0)
    end
    local index = math.min(args.index, #viewed.windows)
    local performed, perform_error = rex.call("client.perform", {
      client_id = app_client(ctx, "go to tab"),
      action = "client.tab.goto",
      args = { index = index },
    })
    if type(performed) ~= "table" then
      error("go to tab failed: " .. tostring(perform_error), 0)
    end
    return { index = index }
  end,
}
for index = 1, 9 do
  rex.bind(PREFIX .. ">" .. tostring(index), "goto_tab", { index = index })
end

-- Pane focus wraps at the edge, like tmux select-pane.
for _, entry in ipairs(DIRECTIONS) do
  rex.bind(PREFIX .. ">" .. entry.key, "pane.focus", {
    direction = entry.direction,
    wrap = true,
  })
end
rex.bind(PREFIX .. ">tab", "pane.focus_next")
rex.bind(PREFIX .. ">shift+tab", "pane.focus_previous")

-- Splits: v and minus in Herdr, % and " in tmux (written as the key without
-- shift applied). Split-down keeps only tmux's `"`, because prefix+- is a
-- project jump.
rex.bind(PREFIX .. ">v", "pane.split", { direction = "right" })
rex.bind(PREFIX .. ">shift+5", "pane.split", { direction = "right" })
rex.bind(PREFIX .. ">shift+'", "pane.split", { direction = "down" })

-- Close the focused pane first, then the tab (Rex falls back to the window).
rex.bind(PREFIX .. ">x", "client.close")
rex.bind(PREFIX .. ">z", "pane.zoom")
rex.bind(PREFIX .. ">b", "client.sidebar.toggle")

-- ? opened help in Herdr; the command palette is the closest Rex client
-- surface. Settings moved from prefix+s (now the project browser) to
-- prefix+Shift+S.
rex.bind(PREFIX .. ">shift+/", "client.palette.toggle")
rex.bind(PREFIX .. ">shift+s", "client.settings")

-- The Option key either composes characters or sends Alt, and which it does is
-- a client setting, not a keymap: `client.setting.terminal.keyboard.option`
-- takes automatic, composes_characters, sends_alt, left_sends_alt, and
-- right_sends_alt, and moves to the next choice when it gets none. It cannot
-- report the current choice, so this toggle reads the preference the setting
-- writes and asks the client for the other of the two choices below.
local OPTION_KEY_ACTION = "client.setting.terminal.keyboard.option"
local OPTION_KEY_PREFERENCE = "Workspace.terminalOptionKeyBehavior"
local DEFAULTS = "/usr/bin/defaults"

-- Read the choice the setting wrote, or nil when the preference is absent or
-- unreadable and the fallback applies.
local function option_key_preference()
  local result = rex.exec({ DEFAULTS, "read", "com.superlogical.rex", OPTION_KEY_PREFERENCE })
  if type(result) ~= "table" or result.code ~= 0 then
    return nil
  end
  return (tostring(result.stdout or ""):gsub("%s+$", ""))
end

local function option_key_value(current)
  -- macOS stores the composing choice as composesText and the left key
  -- sending Alt as leftActsAsAlt. Anything else (automatic, the right key
  -- sending Alt, or no preference yet) goes to the left key sending Alt, the
  -- change a fresh install can show.
  if current == "leftActsAsAlt" then
    return "composes_characters"
  end
  return "left_sends_alt"
end

rex.action{
  name = "toggle_option_key",
  title = "Toggle Option Key",
  description = "Switch the Option key between composing characters and the left key sending Alt.",
  category = "Settings",
  keywords = "option alt meta compose accents special characters left",
  run = function(ctx)
    local value = option_key_value(option_key_preference())
    local performed, perform_error = rex.call("client.perform", {
      client_id = app_client(ctx, "toggle Option key"),
      action = OPTION_KEY_ACTION,
      args = { value = value },
    })
    if type(performed) ~= "table" then
      error("toggle Option key failed: " .. tostring(perform_error), 0)
    end
    return { option_key = value }
  end,
}
rex.bind(PREFIX .. ">shift+o", "toggle_option_key")
