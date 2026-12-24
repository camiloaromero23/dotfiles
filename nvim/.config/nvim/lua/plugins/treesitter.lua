-- SPEC.md 4.1: nvim-treesitter tracks the `main` branch, a rewrite with a different API from
-- `master`. vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" } }

-- SPEC.md 4.1: highlighting, indent and folding are enabled by this config, not by the plugin:
-- the plugin installs parsers and ships queries, highlighting and folds are Neovim's own, and only
-- indent comes from the plugin. The FileType autocmd that starts them per buffer, only when a
-- parser exists, is the fourth custom group in lua/config/autocmds.lua (1.5).

-- Folds come from Treesitter through Neovim's own foldexpr, and the glyphs are the foldopen,
-- foldclose and fold fillchars that 1.2 already sets: nothing new to draw here.
-- A buffer with no parser gets fold level 0 from it, so the global setting folds nothing there.
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- SPEC.md 4.1: the folds start open. 'foldlevel' is the live level of the window and its default 0
-- closes every fold; 'foldlevelstart' is the level each buffer starts editing with in a window, so it
-- covers files opened later and every new window, and is unused while negative. Both take 99, the
-- documented "no folds closed" value, so the window at hand and the ones opened later start unfolded.
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
