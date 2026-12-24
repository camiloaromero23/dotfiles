-- SPEC.md 4.3: TODO/FIXME highlighting is folke/todo-comments.nvim, the plugin the base config uses.
-- vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/folke/todo-comments.nvim" } }

-- SPEC.md 4.3: the keymaps are off, and at this revision there is no option to turn them on or off:
-- the plugin maps no key of its own. Its entry points are the `:TodoQuickFix`, `:TodoLocList`,
-- `:TodoTelescope`, `:TodoFzfLua` and `:TodoTrouble` commands plus `jump_next` / `jump_prev`; the
-- `]t` and `[t` jumps its README shows are `vim.keymap.set` examples a config may copy, and the base
-- config's `<leader>xt`, `<leader>xT`, `<leader>st` and `<leader>sT` keys come from its plugin
-- manager's key list. Setup is still needed -- it is what starts the highlighting -- and with no key
-- list declared beside it, none of those keys is taken here (1.3).
require("todo-comments").setup {}
