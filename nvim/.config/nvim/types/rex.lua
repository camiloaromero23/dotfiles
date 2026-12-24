-- Rex Lua API as a lua-language-server stub.
--
-- Transcribed from Rex's own documentation: https://www.superlogical.com/rex/docs/reference/lua,
-- which is the index of the whole API and defers every signature to the pages it links, so the
-- per-call detail below comes from those pages where the index only names the call:
--   customize/keyboard-shortcuts  bind, unbind, bindings, modes, the binding table
--   customize/key-modes           rex.mode, mode-prefixed keys
--   customize/actions             rex.action's fields, ctx, rex.invoke, rex.client.queue
--   customize/custom-ui           rex.ui.input, rex.ui.pick and their fields
--   automate/lua-scripts          rex.exec and its options/handle, layouts, timers, rex.wait
--   automate/lua-events           rex.on and the handler ctx
--   customize/resume-rules        rex.set's keys and rex.match
--   reference/api                 the control API methods rex.session.* calls
--
-- Every function carries the page's own availability tag, because Rex runs Lua in two places and
-- the two are not the same API: [Config] is the configuration file, [Script] is a file run with
-- `rex do`. "at load" narrows a tag to the file's top level; "later" to an action, a key function,
-- an event handler or a timer. Where a call is missing in the other place it is nil there, so
-- calling it is an error, and a file shared by both should check for it first.
--
-- Declarations only. `---@meta` tells lua_ls this is a type library rather than code, and the
-- `error` line below makes it unrunnable too: nothing should ever load it. It also sits outside
-- `lua/` on purpose, so it is not on `package.path` and `require` cannot reach it — this file is a
-- stub, not a module.
--
-- The dialect is Rex's, not Neovim's: Rex runs Lua 5.1 with the full standard library, so the
-- declarations avoid 5.2+ syntax. The workspace that reads this library is configured as LuaJIT,
-- which accepts Lua 5.1 as a subset; see SPEC.md 5.3.

---@meta

error "Cannot require a meta file"

--- Where an action, key function, event handler or timer runs. A field is absent when Rex doesn't
--- know its value. `client_id` and `origin` are set for an action; `block_id` is set when the
--- thing it describes has one.
---@class rex.ctx
---@field session_id string|nil  # the session the action, key press, event or timer applies to
---@field block_id string|nil    # the block it applies to, usually the focused one
---@field client_id string|nil   # actions: the client that asked for the action
---@field origin string|nil      # actions: "key" | "palette" | "cli" | "api" | "script"

--- One call's result table, as Rex's control API returns it. Rex's own `rex.call` hands back the
--- method's result unchanged, so the fields depend on the method.
---@alias rex.result table<string, any>

--- Options for `rex.exec` and `rex.exec.start`.
---@class rex.exec.opts
---@field cwd? string            # the command's working directory
---@field env? table<string, string>  # extra environment variables for the command
---@field timeout? number        # seconds to let the command run
---@field detach? boolean        # keep the command running after its script, handler or timer ends
---@field stdout? fun(data: string)|true   # a function receives each chunk; `true` discards it
---@field stderr? fun(data: string)|true   # a function receives each chunk; `true` discards it

--- What `rex.exec` returns once a command has exited. A non-zero exit is still a result: check
--- `ok`, or `code` for the exact status.
---@class rex.exec.result
---@field ok boolean      # the command exited with status 0
---@field code integer    # the exit status
---@field stdout string   # what the command wrote to standard output
---@field stderr string   # what it wrote to standard error

--- A command started with `rex.exec.start`. It keeps running until `wait` returns, or until the
--- script, handler or timer that started it ends, unless the command was started with
--- `detach = true`.
---@class rex.exec.handle
rex.exec.handle = {}

--- Wait for the command to exit and return its result.
---@return rex.exec.result|nil result, string|nil err
function rex.exec.handle:wait() end

--- A timer from `rex.after` or `rex.every`. It keeps running even if the script drops it, so keep
--- the value around if it may need to be cancelled.
---@class rex.timer
rex.timer = {}

--- Stop the timer. Cancelling an already-run `rex.after` timer is harmless.
function rex.timer:cancel() end

--- One entry of `rex.bindings()`: a single key binding, as the configuration file made it.
---@class rex.binding
---@field key string        # the key, with the mode and sequence prefixes as written
---@field mode string|nil   # the key mode it was bound in, if any
---@field action string|nil # the action's name; absent for a binding to a Lua function
---@field args table|nil    # the arguments passed to the action
---@field source string     # where it was bound, such as "init.lua:2"

--- The table `rex.action` takes. `name`, `title` and `run` are required.
---@class rex.action
---@field name string        # how `rex.bind` and the CLI refer to it: lowercase letters, digits, underscores, no dot
---@field title string       # the text the command palette shows
---@field run fun(ctx: rex.ctx, args: table): any  # returns the action's result; nothing, nil or true means no result
---@field description? string
---@field category? string   # a group for the command palette; defaults to "Actions"
---@field keywords? string|string[]  # extra words the command palette search should match
---@field args? table<string, string>|table  # { file = "string", ratio = "number?" }, or a JSON Schema as a Lua table
---@field repeats? boolean   # run the action again while its key is held down

--- The table `rex.host` takes. The reference names no fields for it.
---@alias rex.host table

--- The one field `rex.mode` accepts.
---@class rex.mode.opts
---@field exclusive? boolean  # ignore keys the mode doesn't bind; off by default

--- The filter `rex.bindings()` accepts.
---@class rex.binding.filter
---@field key? string
---@field mode? string
---@field action? string

--- An item of `rex.ui.pick`'s `items` list, or a plain string, which is short for an item whose
--- `id` and `title` are both that string.
---@class rex.ui.item
---@field id string        # what `rex.ui.pick` returns for the item; required and unique
---@field title? string    # defaults to `id`
---@field subtitle? string
---@field icon? string     # document, folder, branch, terminal, code, server, database, package, globe, link, person, tag, clock, star, gear, plus
---@field detail? string   # short text at the far end of the row
---@field selected? boolean  # start ticked; only with `multiple = true`

--- The table `rex.ui.input` takes.
---@class rex.ui.input.opts
---@field title string          # names the question; required
---@field placeholder? string
---@field value? string         # the text the field starts with
---@field confirm? string       # the label of the row that submits
---@field timeout? number       # seconds to wait for an answer; defaults to 300, at most 3600

--- The table `rex.ui.pick` takes: `rex.ui.input`'s fields, `placeholder` and `value` applying to
--- the filter field, plus the list.
---@class rex.ui.pick.opts
---@field title string
---@field placeholder? string
---@field value? string
---@field confirm? string
---@field timeout? number
---@field items rex.ui.item[]|string[]  # in the order to show them; at most 2000
---@field multiple? boolean             # tick any number; the result is a list of ids
---@field allow_other? boolean          # accept typed text instead; the result is { text = "..." } and not with `multiple`

--- One element of a resume rule's `command` list: a fixed string, a list of strings where any one
--- matches, or a matcher such as `rex.match.uuid`.
---@alias rex.match.element string|string[]|fun(...): unknown

--- Rex's Lua API. Rex adds nothing to Lua's own globals: the whole API is this one table.
---@class rex
rex = {}

--- Bind a key to an action. Replaces any binding the key already had. A key is zero or more
--- modifiers joined by `+` and one key, written without shift applied; a mode's name and a slash
--- go in front (`"resize/left"`), and a sequence joins several keys with `>` (`"ctrl+b>c"`).
--- A binding in a mode must name an action. [Config, at load]
---@overload fun(key: string, fn: fun(ctx: rex.ctx, ev: table): boolean?): nil
---@param key string
---@param action string  # an action's name; clients provide theirs, `rex.action` defines more
---@param args? table    # the action's arguments
function rex.bind(key, action, args) end

--- Remove bindings. With a key, every binding for it goes and the key is then handled by nothing
--- Rex does; with a key and an action, only that binding goes. A binding from `rex.bindings()`
--- removes exactly that one, and `{ mode = name }` removes a whole mode with its bindings,
--- blocked keys and options. [Config]
---@overload fun(key: string, target: string): nil
---@overload fun(key: string): nil
---@overload fun(binding: rex.binding): nil
---@overload fun(spec: { mode: string }): nil
---@param spec string|rex.binding|{ mode: string }
function rex.unbind(spec) end

--- Set a mode's options. A mode exists as soon as a key is bound in it, so this is only needed to
--- make it exclusive. A mode name may hold only lowercase letters, digits, underscores and
--- hyphens. [Config, at load]
---@param name string
---@param options? rex.mode.opts
function rex.mode(name, options) end

--- Every binding made so far, in the order they were made, optionally only those matching the
--- filter. It sees the configuration file and the files it loads, never the client's own
--- shortcuts. [Config, at load]
---@param filter? rex.binding.filter
---@return rex.binding[]
function rex.bindings(filter) end

--- The key modes the configuration file declared. It sees the same files `rex.bindings()` does.
--- The reference describes the result only as `rex keymap` prints it, one row per mode.
--- [Config, at load]
---@return table[]
function rex.modes() end

--- Define a custom action: once defined it is bound by name, listed in the command palette and
--- runnable from the CLI, exactly like a client's own action. [Config, at load; Script, at load]
---@param spec rex.action
function rex.action(spec) end

--- Run another custom action with the same session, block and client, and return its result.
--- [Config, later; Script]
---@param name string
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.invoke(name, args) end

--- The client that ran the action. It has one call: asking for its own actions, never the
--- server's. [Config, later; Script]
---@class rex.client
rex.client = {}

--- Ask the client that ran the action to perform one of its own actions, such as
--- `"pane.zoom"`. Queued actions run in order after the action's `run` returns and are discarded
--- if it fails; with no client to ask this raises an error. [Config, later; Script]
---@param name string
---@param args? table
function rex.client.queue(name, args) end

--- Call any server method by name, including the ones outside `rex.session` such as
--- `"client.list"`; the whole list, with each method's fields, is the control API reference. A
--- failed call returns nil and an error message instead of raising. [Config, later; Script]
---@param method string
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.call(method, args) end

--- Calls into a block, by the creator that made it, never into the server directly.
--- [Config, later; Script]
---@class rex.block
rex.block = {}

--- Call a method a block provides, such as writing to a terminal, or reading its screen. The
--- creator is the block's flavor, such as `"com.superlogical.terminal"`. [Config, later; Script]
---@param creator string
---@param method string
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.block.call(creator, method, args) end

--- The methods `rex.session` calls, all of which default to the script's or action's own session
--- unless `args.session_id` names another. Each takes one table and returns one table, or nil and
--- an error message; the fields each one takes and returns are listed at
--- https://www.superlogical.com/rex/docs/reference/api. [Config, later; Script]
---@class rex.session
rex.session = {}

--- Attach to a session: start receiving its events and get its current view.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.attach(args) end

--- Start receiving events from the whole server and get the list of sessions.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.attach_all(args) end

--- Set up a new connection in one call: receive events, list sessions, and attach.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.bootstrap(args) end

--- Close a floating layer and every block in it.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.close_layer(args) end

--- Close a window and every block in it.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.close_window(args) end

--- Create a session, optionally with its first windows already in it.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.create(args) end

--- Get a block's details and the methods, events, and actions it provides.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.describe_block(args) end

--- Destroy a session and close every block in it.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.destroy(args) end

--- Detach the connection from a session. The connection stays open and the session keeps running.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.detach(args) end

--- Take a block out of its window without closing it. The block keeps running.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.detach_block(args) end

--- Give up the calling client's claim on blocks. The result lists each block's owner.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.disown_block(args) end

--- Move a block out of its window's layout into a new floating layer.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.float_block(args) end

--- Focus a block, and make its window the active window if it isn't.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.focus_block(args) end

--- Move focus to the nearest block to the left, right, above, or below.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.focus_direction(args) end

--- Move focus to the next block in the active window.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.focus_next_pane(args) end

--- Make the next window the active window.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.focus_next_window(args) end

--- Move focus to the previous block in the active window.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.focus_previous_pane(args) end

--- Make the previous window the active window.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.focus_previous_window(args) end

--- Make a window the active window. Focus goes to the block it last had focused.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.focus_window(args) end

--- Describe the methods this session accepts and the methods its blocks provide.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.help(args) end

--- List the sessions on the server.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.list(args) end

--- List every block in the session, including detached blocks.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.list_blocks(args) end

--- List the clients attached to the session.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.list_clients(args) end

--- Move a floating layer to the back, or just below another floating layer.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.lower_layer(args) end

--- Move a session to another place in the order that `session.list` returns.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.move(args) end

--- Move a block, or place a detached one, in a new split beside another block.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.move_block(args) end

--- Move a window to another place in the session's window order.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.move_window(args) end

--- Create a block without placing it in a window. Place it later with `session.move_block`.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.new_block(args) end

--- Create blocks in a new floating layer at the front of a window.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.new_layer(args) end

--- Create blocks in a new split beside an existing block or split.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.new_split(args) end

--- Create a window and the blocks in its layout. It becomes the active window by default.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.new_window(args) end

--- Claim blocks for the calling client. The result lists each block's owner.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.own_block(args) end

--- Move a floating layer to the front, or just above another floating layer.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.raise_layer(args) end

--- Move or resize a floating layer.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.resize_layer(args) end

--- Move the border between two blocks to change their sizes.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.resize_pane(args) end

--- Set a block's label.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.set_block_label(args) end

--- Set the session's label.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.set_label(args) end

--- Minimize a floating layer or return it to normal, optionally raising and focusing it.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.set_layer_state(args) end

--- Set a window's label.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.set_window_label(args) end

--- Swap the places of two blocks.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.swap_blocks(args) end

--- Move a window, with its blocks still running, to another session.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.transfer_window(args) end

--- Get the session's windows, their layouts, and their blocks in one snapshot.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.view(args) end

--- Zoom a block to fill its window, or undo the zoom.
---@param args? table
---@return rex.result|nil result, string|nil err
function rex.session.zoom_block(args) end

--- Build the layouts a call that creates blocks takes. [Config; Script]
---@class rex.layout
rex.layout = {}

--- One block. `flavor` is the block creator, such as `"com.superlogical.terminal.shell"`, and
--- `options` is whatever that creator takes. [Config; Script]
---@param spec { flavor: string, options?: table }
---@return table
function rex.layout.block(spec) end

--- Two layouts side by side, the first one's share given by `ratio`. Nests. [Config; Script]
---@param ratio number
---@param first table
---@param second table
---@return table
function rex.layout.horizontal(ratio, first, second) end

--- Two layouts one above the other, the first one's share given by `ratio`. Nests. [Config; Script]
---@param ratio number
---@param first table
---@param second table
---@return table
function rex.layout.vertical(ratio, first, second) end

--- Register a handler for an event. The script then runs until it is stopped instead of exiting at
--- its last line. Handlers are registered while the script first runs: calling this later, from a
--- handler, is an error. The event's fields are in `ev`; the configuration file is never sent
--- events, so a handler registered there is only a warning. [Script, at load]
---@param event string  # "terminal.pwd_changed", "block_closed", "block_event", …
---@param fn fun(ctx: rex.ctx, ev: table)
function rex.on(event, fn) end

--- Pause until the matching event arrives and return it. `filter` matches an event whose fields
--- equal its own when it is a table, and when it is a function it is called with the event and
--- matches when it returns true. Without `timeout` (in seconds) it waits forever. [Script]
---@param event string
---@param filter? table|fun(ev: table): boolean
---@param timeout? number
---@return table|nil ev, string|nil err  # nil and "timeout" when the timeout passes first
function rex.wait(event, filter, timeout) end

--- Pause the script for a number of seconds. Also works inside a handler, where no other event is
--- handled until it returns. [Script]
---@param seconds number
function rex.sleep(seconds) end

--- End the script at once with an exit status; 0 when it is left out. [Script]
---@param code? integer
function rex.stop(code) end

--- Add another Rex server to the hosts this one connects to, by label. [Config, at load] The
--- reference names no fields for the table.
---@param host rex.host
function rex.host(host) end

--- The server's hosts: the other Rex servers it connects to by label. The reference gives this
--- call and `rex.server` no availability tag, so where they work is left unsaid, and it describes
--- only the CLI's output for them. [Config; Script?]
function rex.servers() end

--- One host, by its label. The reference gives no availability tag for this call and states
--- neither its argument's form nor its result. [Config; Script?]
---@param label string
function rex.server(label) end

--- Set a Rex setting. The name is a dot-delimited key, such as `"resume.trust.codex"`, and the
--- value's type depends on the key: a boolean, number, string or table. A key this version
--- doesn't know is a warning, not an error. Settings are only set while the configuration file
--- loads; calling this from an action is an error. [Config, at load]
---@param key string
---@param value boolean|number|string|table
function rex.set(key, value) end

--- The matchers a resume rule's `command` can hold. Used directly as an element, or called with
--- `prefix` to require fixed text, case included, in front of what it matches. [Config; Script]
---@class rex.match
rex.match = {}

--- A UUID, such as `015d3962-6f9e-45c3-92bc-c7cef5068215`. [Config; Script]
---@param opts? { prefix?: string }
---@return rex.match.element
function rex.match.uuid(opts) end

--- 1 to 128 letters, digits and underscores. [Config; Script]
---@param opts? { prefix?: string }
---@return rex.match.element
function rex.match.id(opts) end

--- A name, such as `my-proj`, `1234.tty.host` or `deploy/web`. [Config; Script]
---@param opts? { prefix?: string }
---@return rex.match.element
function rex.match.name(opts) end

--- An absolute path inside `dir`, but not `dir` itself. The path is compared as text, so a path
--- with `..` in it never matches, and it is checked again after following symbolic links right
--- before Rex resumes the program. [Config; Script]
---@param dir string
---@return rex.match.element
function rex.match.under(dir) end

--- Any one argument. The reference shows it used as a command element, never called.
--- [Config; Script]
---@type unknown
rex.match.any = nil

--- Run a command and return what it printed and how it exited. The command is a list — the
--- program, then each argument — so no shell reads it; ask for one by naming it
--- (`{ "sh", "-c", line }`). A non-zero exit still returns a result; nil and an error message mean
--- the command couldn't run at all. [Config; Script]
---@param argv string[]
---@param opts? rex.exec.opts
---@return rex.exec.result|nil result, string|nil err
function rex.exec(argv, opts) end

--- Start a command without waiting for it and return a handle. The command is stopped when the
--- script's top level finishes, or when the handler or timer that started it returns, unless
--- `detach = true`. [Config; Script]
---@param argv string[]
---@param opts? rex.exec.opts
---@return rex.exec.handle handle, string|nil err
function rex.exec.start(argv, opts) end

--- Call `fn` once, `seconds` from now, and return the timer. A timer doesn't pause the script. Its
--- `ctx` and its API calls default to the script's own session and block. [Script]
---@param seconds number
---@param fn fun(ctx: rex.ctx)
---@return rex.timer
function rex.after(seconds, fn) end

--- Call `fn` every `seconds`, and return the timer. A tick that comes due while the script is busy
--- runs once when it is free. [Script]
---@param seconds number
---@param fn fun(ctx: rex.ctx)
---@return rex.timer
function rex.every(seconds, fn) end

--- JSON, converting a table the same way an API call does. [Config; Script]
---@class rex.json
rex.json = {}

---@param value any
---@param opts? { indent?: boolean }  # indented output instead of one line
---@return string
function rex.json.encode(value, opts) end

---@param text string
---@return any
function rex.json.decode(text) end

--- Write a log line. The level is one of "debug", "info", "warn" and "error". [Config; Script]
---@overload fun(level: string, message: string)
---@param message string
function rex.log(message) end

--- Questions in the command palette, asked from an action. Both work only where Rex can pause the
--- action: inside `run` and the functions it calls directly — not in a key function, an event
--- handler, the top of the configuration file, a `pcall`ed function, an action run by
--- `rex.invoke`, or a library callback. [Config, later; Script]
---@class rex.ui
rex.ui = {}

--- Ask for a line of text and return it exactly as typed, spaces included; it may be empty.
---@param opts rex.ui.input.opts
---@return string|nil text, string|nil why, string|nil detail
---   # nil, then "cancelled" | "timeout" | "no_client" | "unsupported" | "busy" | "failed";
---   # detail is a sentence, only for "failed"
function rex.ui.input(opts) end

--- Show a list and return the id of the item chosen, or with `multiple` the ids chosen in item
--- order, or with `allow_other` the table `{ text = "..." }`.
---@param opts rex.ui.pick.opts
---@return string|string[]|{ text: string }|nil result, string|nil why, string|nil detail
---   # nil and the same reasons as `rex.ui.input`
function rex.ui.pick(opts) end

--- The script's arguments: `key=value` pairs passed after the script, or one JSON table with
--- `--args`. Empty when none were passed. [Script]
rex.args = {}

--- The ID of the session the script runs against. [Script]
---@type string
rex.session_id = nil

--- The ID of the block the script runs against, or nil when the script was not run against one.
--- [Script]
---@type string|nil
rex.block_id = nil
