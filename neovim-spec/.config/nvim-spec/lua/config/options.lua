-- SPEC.md 1.2: leader and local leader first, so every module loaded after this inherits them.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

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

vim.o.signcolumn = "yes"
vim.o.number = true
vim.o.relativenumber = true
vim.o.laststatus = 3 -- one global statusline
vim.o.scrolloff = 8
vim.o.sidescrolloff = 8
vim.o.updatetime = 50 -- hover and blame react immediately
vim.o.timeoutlen = 250 -- sequenced mappings do not feel sticky
vim.o.undofile = true
vim.o.hlsearch = false

-- Extended to <,>,[,],h,l; Neovim's b,s defaults stay.
vim.o.whichwrap = "b,s,<,>,[,],h,l"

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
