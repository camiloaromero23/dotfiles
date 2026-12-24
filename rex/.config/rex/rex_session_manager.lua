-- rex_session_manager.lua: the Rex side of `rex-session-manager init`.
--
-- Written by `rex-session-manager init`, which also appends the require line
-- below to your Rex `init.lua`, creating that file when it is missing. Run
-- `init` again after the binary moves (a mise upgrade installs it in a new
-- directory). It takes your prefix and, optionally, the shell new tabs should
-- start and the Rex server to operate on:
--
--   require("rex_session_manager").setup("ctrl+a")
--   require("rex_session_manager").setup("ctrl+a", { shell = "/opt/homebrew/bin/fish" })
--   require("rex_session_manager").setup("ctrl+a", { server = "THD MacBook Pro" })
--   require("rex_session_manager").setup("ctrl+a", { shell = "/opt/homebrew/bin/fish", server = "THD MacBook Pro" })
--
-- The binary owns the session logic: it reads and validates the project
-- presets in `sessions/` beside this file, lists, creates, and destroys
-- sessions through `rex api call`, and builds the menus. Only two things stay
-- in Lua, because only Lua can do them:
--
-- * `rex.ui.pick`, which asks only from inside an action's `run` function and
--   the functions it calls directly. A key-bound closure, a `pcall`/`xpcall`
--   wrapper, a handler registered with `rex.on`, or a function reached through
--   `rex.invoke` gets `nil, "failed"` instead of a prompt, so every `ask` below
--   stays on the action's own stack;
-- * `rex.client.queue("session.select", ...)`, which shows a local session in
--   the invoking app after the action returns. A remote target is selected
--   through the target server's matching app client by the binary's `select`
--   command instead, never queued on the local server.
--
-- Every binary call passes `--sessions-dir` and `--marks-dir` explicitly, so
-- the presets are the ones beside this config and the marks land in the same
-- state directory every time. The binary reads both on every call: a preset
-- change needs no `rex config reload`.
--
-- `M.SHELL` is the shell new tabs start, sent as the binary's `--shell` and
-- from there as Rex's `shell` option. Left nil, no shell is sent and Rex starts
-- its own default shell (your login shell), not the Rex app's
-- `Workspace.terminalStartupCommand` preference. `setup`'s options set it; a
-- call made directly on `M.run` may set `M.SHELL` itself.
--
-- `M.SERVER` is the Rex server host to operate on, sent as the binary's
-- `--server HOST` (and from there as `rex -S HOST api call ...`). Left nil,
-- commands talk to the local Rex server. A preset's own top-level `server`
-- overrides it for that preset's jump. `setup`'s options set it; a call made
-- directly on `M.run` may set `M.SERVER` itself.

local NAME = "rex-session-manager"
-- An absolute path: actions run with Rex's restricted PATH
-- (/usr/bin:/bin:/usr/sbin:/sbin), which holds neither Homebrew, mise, nor
-- ~/.cargo/bin.
local BINARY = "/opt/homebrew/bin/rex-session-manager"
local SESSIONS_DIRECTORY = "sessions"
-- The marks live in state, not in the config. Actions run without
-- XDG_STATE_HOME, so the path is named here instead of left to the binary's
-- environment. Read HOME without failing the config load: a missing HOME
-- surfaces as an error when an action runs.
local MARKS_PATH = (os.getenv("HOME") or "") .. "/.local/state/rex-session-manager"

-- Rex prepends the loaded config's directory to package.path, so the first
-- entry names the directory holding this module.
local function config_directory()
  local entry = package.path:match("^([^;]+)")
  local directory = entry and entry:match("^(.*)%?%.lua$")
  directory = directory and directory:gsub("/+$", "")
  if directory == nil or directory == "" then
    error("cannot locate the Rex config directory from package.path", 0)
  end
  return directory
end

local SESSIONS_PATH = config_directory() .. "/" .. SESSIONS_DIRECTORY

local M = {}

M.SESSIONS_PATH = SESSIONS_PATH

M.MARKS_PATH = MARKS_PATH

-- The shell new tabs start, by path or by name such as "/opt/homebrew/bin/fish".
-- nil leaves the choice to Rex. Set it with `setup(PREFIX, { shell = ... })`,
-- or directly when calling the functions below without `setup`.
M.SHELL = nil

-- The Rex server host to operate on, such as "THD MacBook Pro". nil talks to the
-- local Rex server. Set it with `setup(PREFIX, { server = ... })`, or directly
-- when calling the functions below without `setup`.
M.SERVER = nil

local function fail(message)
  error(message, 0)
end

-- Run the binary with the given arguments and decode its JSON output. A
-- command that prints nothing (`kill`) returns an empty table. Any failure
-- raises the binary's own message plus its exit status.
function M.run(...)
  -- The global arguments first, so the caller's own can follow `--`; `--shell`
  -- and `--server` go in only when this module sets them.
  local arguments = {
    BINARY,
    "--sessions-dir",
    SESSIONS_PATH,
    "--marks-dir",
    MARKS_PATH,
  }
  if M.SHELL ~= nil then
    arguments[#arguments + 1] = "--shell"
    arguments[#arguments + 1] = M.SHELL
  end
  if M.SERVER ~= nil then
    arguments[#arguments + 1] = "--server"
    arguments[#arguments + 1] = M.SERVER
  end
  for index = 1, select("#", ...) do
    arguments[#arguments + 1] = select(index, ...)
  end

  local result, exec_error = rex.exec(arguments)
  if type(result) ~= "table" then
    fail(NAME .. " did not run: " .. tostring(exec_error or result))
  end
  if result.ok ~= true then
    -- The binary already prefixes its messages with its name; keep one.
    local reason = tostring(result.stderr or "")
      :gsub("^" .. NAME:gsub("%-", "%%-") .. ": ", "")
      :gsub("%s+$", "")
    fail(
      ("%s exited %s%s"):format(
        NAME,
        tostring(result.code),
        reason ~= "" and (": " .. reason) or ""
      )
    )
  end

  local output = tostring(result.stdout or "")
  if output:match("^%s*$") then
    return {}
  end
  -- rex.json.decode returns nil plus a reason instead of raising.
  local decoded, reason = rex.json.decode(output)
  if decoded == nil then
    fail(NAME .. " printed invalid JSON: " .. tostring(reason))
  end
  return decoded
end

-- Select through the existing Rex client connections without spawning three
-- rex CLI processes. Returns true only when the target server's matching app
-- client accepted `session.select`; false falls back to the binary, which
-- polls and retries within its 10-second timeout for slow connections.
local function select_remote_direct(server, client_id, session_id, window_id)
  local available = false
  for _, label in ipairs(rex.servers() or {}) do
    if label == server then
      available = true
      break
    end
  end
  if not available then
    return false
  end
  local inspected = rex.call("client.inspect", { client_id = client_id })
  if inspected == nil or inspected.client == nil or inspected.client.info == nil then
    return false
  end
  local local_info = inspected.client.info
  local remote = rex.server(server)
  local listed = remote.call("client.list", {})
  if listed == nil then
    return false
  end
  local args = { session_id = session_id }
  if window_id ~= nil and window_id ~= "" then
    args.window_id = window_id
  end
  for _, candidate in ipairs(listed.clients or {}) do
    local info = candidate.info or {}
    local same_label = local_info.label == nil
      or local_info.label == ""
      or info.label == local_info.label
    if candidate.connection_state == "connected"
      and info.kind == local_info.kind
      and info.platform == local_info.platform
      and info.name == local_info.name
      and same_label
    then
      local performed = remote.call("client.perform", {
        client_id = candidate.client_id,
        action = "session.select",
        args = args,
        timeout_ms = 1000,
      })
      if type(performed) == "table" and performed.performed_by ~= nil then
        return true
      end
    end
  end
  return false
end

-- Select a remote session through the target server's matching app client.
-- The direct Rex API path is the fast path; the binary handles a missing or
-- slow connection with polling and its 10-second deadline.
local function select_remote(server, client_id, session_id, window_id)
  local ok, selected = pcall(
    select_remote_direct,
    server,
    client_id,
    session_id,
    window_id
  )
  if ok and selected then
    return
  end
  if window_id ~= nil and window_id ~= "" then
    M.run(
      "select",
      "--target-server",
      server,
      "--client-id",
      client_id,
      "--window-id",
      window_id,
      "--",
      session_id
    )
  else
    M.run(
      "select",
      "--target-server",
      server,
      "--client-id",
      client_id,
      "--",
      session_id
    )
  end
end

-- Show a target session in the invoking app: a remote target is selected
-- through the target server's matching app client; a local target is queued,
-- so it runs after the calling action returns.
local function select_target(target, client_id)
  if target.server ~= nil and target.server ~= "" then
    if client_id == nil or client_id == "" then
      fail(
        "selecting a session on a remote server needs the invoking client; "
          .. "run it from a Rex shortcut or pass -C"
      )
    end
    select_remote(target.server, client_id, target.session_id, target.window_id)
    return
  end
  rex.client.queue("session.select", {
    session_id = target.session_id,
    window_id = target.window_id,
  })
end

-- Reuse or create the project's session, then show it in the invoking client.
-- `client_id` is the invoking app client, used when the target is remote.
function M.jump(project, client_id)
  local target = M.run("jump", "--", project)
  select_target(target, client_id)
  return target
end

-- Like M.jump_mark, with the invoking app client id for remote targets.
local function jump_mark_with_client(client_id, ...)
  local target = M.run("jump-mark", ...)
  select_target(target, client_id)
  return target
end

-- Go to a mark: its recorded session while it runs, else the session labelled
-- with its name, else a new session from its preset. The extra arguments are
-- the binary's own selector: `--position N` from the q/w/e/r keys, or `--` and
-- the name the marks menu returned.
function M.jump_mark(...)
  return jump_mark_with_client(nil, ...)
end

local MODES = { projects = true, active = true, close = true, save = true, delete = true }

local MODE_ARGS = {
  type = "object",
  properties = {
    mode = {
      type = "string",
      enum = { "projects", "active", "close", "save", "delete" },
    },
  },
  required = { "mode" },
  additionalProperties = false,
}

-- The only call that asks the person. It must run on the action's own stack:
-- see the note at the top of this file before moving it behind an `invoke` or
-- a `pcall`. `menu` is the binary's `{title, confirm, items}`, passed as is.
local function ask(mode, menu)
  local id, why, detail = rex.ui.pick{
    title = menu.title,
    confirm = menu.confirm,
    items = menu.items,
  }
  if id ~= nil then
    return id
  end
  if why == "cancelled" then
    return nil
  end
  fail(
    "could not show the " .. mode .. " menu: "
      .. tostring(why or "unknown")
      .. (detail and (" — " .. detail) or "")
  )
end

local function needs_client(ctx, action)
  -- The prompt is delivered through this client, and session.select acts on
  -- it. Guessing a client could act on another app.
  if ctx.client_id == nil or ctx.client_id == "" then
    fail(action .. " needs the invoking client; run it from a Rex shortcut or pass -C")
  end
end

local function session_manager(ctx, args)
  local mode = args.mode
  if not MODES[mode] then
    fail("unknown session manager mode: " .. tostring(mode))
  end
  needs_client(ctx, "session_manager")

  local menu = M.run("menu", mode)
  if menu.items == nil or #menu.items == 0 then
    return {}
  end
  local choice = ask(mode, menu)
  if choice == nil then
    return {}
  end

  if mode == "projects" then
    M.jump(choice, ctx.client_id)
  elseif mode == "active" then
    -- A remote row's encoded id names its own server; M.SERVER covers the
    -- base rows too. Either way the binary selects through the target
    -- server's matching app client. A local row stays queued.
    local encoded_remote = type(choice) == "string" and choice:sub(1, 7) == "remote:"
    if M.SERVER ~= nil or encoded_remote then
      -- M.run adds the global --server when set; the binary parses the
      -- encoded id's own server first.
      M.run("select", "--client-id", ctx.client_id, "--", choice)
    else
      -- pcall keeps the native message free of a Lua file:line prefix. It wraps
      -- only the queue, never the prompt.
      local ok, err = pcall(rex.client.queue, "session.select", { session_id = choice })
      if not ok then
        fail(tostring(err))
      end
    end
  elseif mode == "close" then
    -- Choosing the row is the whole decision: the binary destroys exactly
    -- this ID, never a substitute.
    M.run("kill", "--", choice)
  elseif mode == "delete" then
    -- The first call removes nothing: it locates the preset and returns the
    -- binary's confirmation menu. Running sessions are never touched.
    local target = M.run("delete", "--", choice)
    if ask("delete", target.menu) ~= "delete" then
      return {}
    end
    M.run("delete", "--confirmed", "--", choice)
  else
    -- A new preset is written at once. An existing one is only reported, with
    -- the binary's overwrite menu; replacing it passes the confirmed name, so
    -- a session renamed meanwhile is refused instead of replacing another.
    local saved = M.run("save", "--", choice)
    if saved.status == "exists" then
      if ask("overwrite", saved.menu) ~= "overwrite" then
        return {}
      end
      M.run("save", "--overwrite", saved.name, "--", choice)
    end
  end
  return {}
end

-- Mark the session the key press names; when it names none, ask which running
-- session to mark. The binary writes the preset first when the session has
-- none, and never duplicates a mark.
local function mark_session(ctx)
  local session_id = ctx.session_id
  if session_id == nil or session_id == "" then
    needs_client(ctx, "mark_session")
    local menu = M.run("menu", "save")
    if menu.items == nil or #menu.items == 0 then
      return {}
    end
    session_id = ask("mark", menu)
    if session_id == nil then
      return {}
    end
  end
  M.run("mark", "--", session_id)
  return {}
end

-- The marks menu. Choosing a mark jumps to it; the binary's `Move…` row (id
-- `move_id`) and `Unmark…` row (id `unmark_id`) open their own prompts. Neither
-- id ever equals a mark's name. Escape at any prompt changes nothing.
local function marks_menu(ctx)
  needs_client(ctx, "marks_menu")

  local menu = M.run("menu", "marks")
  if menu.items == nil or #menu.items == 0 then
    return {}
  end
  local choice = ask("marks", menu)
  if choice == nil then
    return {}
  end

  if choice == menu.move_id then
    local marked = M.run("menu", "move")
    if marked.items == nil or #marked.items == 0 then
      return {}
    end
    local name = ask("move", marked)
    if name == nil then
      return {}
    end
    local choose = M.run("move", "--", name)
    local position = ask("move", choose.menu)
    if position == nil then
      return {}
    end
    M.run("move", "--to", position, "--", name)
    return {}
  end

  if choice == menu.unmark_id then
    local marked = M.run("menu", "unmark")
    if marked.items == nil or #marked.items == 0 then
      return {}
    end
    local name = ask("unmark", marked)
    if name == nil then
      return {}
    end
    M.run("unmark", "--", name)
    return {}
  end

  jump_mark_with_client(ctx.client_id, "--", choice)
  return {}
end

-- Register the actions and their default keys. Call once with your prefix,
-- and optionally the shell new tabs should start and/or the Rex server to talk
-- to:
--
--   require("rex_session_manager").setup("ctrl+a", { shell = "/opt/homebrew/bin/fish" })
--   require("rex_session_manager").setup("ctrl+a", { server = "THD MacBook Pro" })
--   require("rex_session_manager").setup(
--     "ctrl+a",
--     { shell = "/opt/homebrew/bin/fish", server = "THD MacBook Pro" }
--   )
--
-- `options.shell` is a path or a name such as "/opt/homebrew/bin/fish". Left
-- out, Rex starts its own default shell, your login shell. `options.server` is
-- a non-empty Rex server host; left out, the local Rex server is used. Bind
-- `jump_project` to your own projects, for example:
--
--   rex.bind(PREFIX .. ">n", "jump_project", { project = "nvim" })
function M.setup(PREFIX, options)
  if options ~= nil then
    if type(options) ~= "table" then
      fail(
        "setup takes an options table as its second argument, for example "
          .. 'setup(PREFIX, { shell = "/opt/homebrew/bin/fish" })'
      )
    end
    if options.shell ~= nil then
      if type(options.shell) ~= "string" or options.shell == "" then
        fail(
          "setup: shell must be a non-empty string, the shell new tabs start, "
            .. 'for example "/opt/homebrew/bin/fish"'
        )
      end
      M.SHELL = options.shell
    end
    if options.server ~= nil then
      if type(options.server) ~= "string" or options.server == "" then
        fail(
          "setup: server must be a non-empty string, the Rex server host to "
            .. 'operate on, for example "THD MacBook Pro"'
        )
      end
      M.SERVER = options.server
    end
  end

  rex.action{
    name = "session_manager",
    title = "Session Manager",
    description = "Browse project presets, switch running sessions, close one at once, save one as a preset, or delete a preset.",
    category = "Sessions",
    keywords = "projects presets active close save delete picker",
    args = MODE_ARGS,
    run = session_manager,
  }
  rex.action{
    name = "jump_project",
    title = "Jump to Project",
    description = "Open the project preset from " .. SESSIONS_PATH .. ", reusing its session when one is running.",
    category = "Sessions",
    args = { project = "string" },
    run = function(ctx, args)
      local target = M.jump(args.project, ctx.client_id)
      return { session_id = target.session_id }
    end,
  }
  rex.action{
    name = "mark_session",
    title = "Mark Session",
    description = "Mark the current session as one of q, w, e, r, saving it as a preset first when it has none.",
    category = "Sessions",
    keywords = "mark harpoon add pin q w e r",
    run = mark_session,
  }
  rex.action{
    name = "marks_menu",
    title = "Marks Menu",
    description = "Jump to a mark saved in " .. MARKS_PATH .. "/marks.json, move one, or remove one.",
    category = "Sessions",
    keywords = "marks harpoon jump move unmark remove",
    run = marks_menu,
  }
  rex.action{
    name = "jump_mark",
    title = "Jump to Mark",
    description = "Jump to the mark at a position: its running session, its preset, or a new session from that preset.",
    category = "Sessions",
    keywords = "marks harpoon position q w e r",
    args = { position = "string" },
    run = function(ctx, args)
      local target = jump_mark_with_client(ctx.client_id, "--position", args.position)
      return { session_id = target.session_id }
    end,
  }

  rex.bind(PREFIX .. ">s", "session_manager", { mode = "projects" })
  rex.bind(PREFIX .. ">ctrl+s", "session_manager", { mode = "active" })
  rex.bind(PREFIX .. ">ctrl+k", "session_manager", { mode = "close" })
  rex.bind(PREFIX .. ">ctrl+w", "session_manager", { mode = "save" })
  rex.bind(PREFIX .. ">ctrl+d", "session_manager", { mode = "delete" })
  rex.bind(PREFIX .. ">ctrl+h>a", "mark_session")
  rex.bind(PREFIX .. ">ctrl+h>m", "marks_menu")
  rex.bind(PREFIX .. ">ctrl+h>ctrl+m", "marks_menu")
  -- Marks 1-4; the marks menu reaches the rest. The position travels as a
  -- string, like every other action argument.
  for position, key in ipairs({ "q", "w", "e", "r" }) do
    rex.bind(PREFIX .. ">" .. key, "jump_mark", { position = tostring(position) })
  end
end

return M
