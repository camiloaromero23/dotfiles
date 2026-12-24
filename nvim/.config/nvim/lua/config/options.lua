-- SPEC.md 1.2: leader is a space, local leader a backslash; set first, so every later module inherits both.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.expandtab = true
vim.o.smartindent = true

-- The reference turns the native text on the message row off: LazyVim's own defaults are noruler and
-- noshowmode, and its showcmd text only ever reaches the bar because noice attaches an ext_messages UI
-- that leaves cmdheight at 0. This config keeps the message row (2.5: messages stay on the built-in
-- ui2) and draws the mode block and the pending command in the bar (2.3), so the native copies go.
-- SPEC 1.2 does not list these three; the reference's values are the ones set here.
vim.o.ruler = false
vim.o.showmode = false
vim.o.showcmd = false

-- SPEC 2.5: messages and the command line are the built-in ui2; nothing wraps or replaces them.
-- 'winborder' is the built-in mechanism that rounds every float, including ui2's own message window
-- (the one ui2 window whose border it leaves unset) and the floats later steps open without a border.
vim.o.winborder = "rounded"
-- ui2 keeps four windows: cmd, dialog, msg and pager. It opens cmd, dialog and pager borderless
-- itself and leaves only the msg window to 'winborder', so each message id is routed to the window it
-- belongs in: message kinds to the rounded msg float, errors and shell/verbose output to the pager,
-- interactive input to the command line. "" is a Lua pattern that matches every message id, so it is
-- the fallback for any id no other entry names. The heights cap each window against 'lines'
-- (msg 30%, pager and dialog 50%); the 5 s message lifetime is the 'messagesopt' "timeout" item,
-- the only mechanism ui2 still reads for it (the removed msg.timeout key errors out).
vim.opt.messagesopt:append "timeout:5000"
require("vim._core.ui2").enable {
  enable = true,
  msg = {
    targets = {
      [""] = "msg",
      empty = "cmd",
      bufwrite = "msg",
      confirm = "cmd",
      emsg = "pager",
      echo = "msg",
      echomsg = "msg",
      echoerr = "pager",
      completion = "cmd",
      list_cmd = "pager",
      lua_error = "pager",
      lua_print = "msg",
      progress = "pager",
      rpc_error = "pager",
      quickfix = "msg",
      search_cmd = "cmd",
      search_count = "cmd",
      shell_cmd = "pager",
      shell_err = "pager",
      shell_out = "pager",
      shell_ret = "msg",
      undo = "msg",
      verbose = "pager",
      wildlist = "cmd",
      wmsg = "msg",
      typed_cmd = "cmd",
    },
    dialog = { height = 0.5 },
    msg = { height = 0.3 },
    pager = { height = 0.5 },
  },
}

vim.o.signcolumn = "yes"
vim.o.number = true
vim.o.relativenumber = true
-- SPEC 1.2: long lines scroll sideways instead of wrapping, in buffers and picker previews alike.
vim.o.wrap = false
vim.o.linebreak = true
vim.o.laststatus = 3 -- one global statusline
vim.o.scrolloff = 8
vim.o.sidescrolloff = 8
vim.o.updatetime = 50 -- hover and blame react immediately
vim.o.timeoutlen = 250 -- sequenced mappings do not feel sticky
vim.o.undofile = true
vim.o.hlsearch = false
-- The system clipboard is shared: yanks, deletes and pastes use the `+` register.
vim.o.clipboard = "unnamedplus"

-- Extended to <,>,[,],h,l; Neovim's b,s defaults stay.
vim.o.whichwrap = "b,s,<,>,[,],h,l"

-- SPEC 1.2: tabs and trailing spaces are made visible: a tab shows as "> " and each trailing space
-- as "-" ('listchars' is already Neovim's default here, so only the boolean is set), and the cursor
-- line is painted.
vim.o.list = true
vim.o.cursorline = true

-- SPEC 1.2: a blockwise selection stays a rectangle past the end of a short line, so <C-v> over a
-- ragged block highlights the same empty cells the reference highlights; the default stops the
-- rectangle at the shortest line's end.
vim.o.virtualedit = "block"

-- Fold and diff glyphs only: appending keeps Neovim's other fillchars defaults.
-- Nerd Font: foldopen U+F078 chevron-down, foldclose U+F054 chevron-right, diff U+F07D arrows-v.
vim.opt.fillchars:append {
  foldopen = "\u{f078}",
  foldclose = "\u{f054}",
  fold = " ",
  diff = "\u{f07d}",
}

-- Neovim already maps .env and .env.* to `env`; the positive priority makes this rule win.
vim.filetype.add {
  pattern = {
    ["%.env%..+"] = { "dotenv", { priority = 1 } },
  },
}

vim.opt.spelllang = { "en", "es" }
