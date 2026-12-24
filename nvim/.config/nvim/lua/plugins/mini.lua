-- SPEC.md 2.2: mini.icons is the single icon source; vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/echasnovski/mini.nvim" } }

require("mini.icons").setup {
  -- Dotfiles have no extension to resolve, so each one is named.
  file = {
    [".dockerignore"] = { glyph = "󰡨", hl = "MiniIconsBlue" },
    [".gitignore"] = { hl = "MiniIconsRed" },
    [".DS_Store"] = { hl = "MiniIconsGrey" },
  },
  extension = {
    -- Fonts.
    otf = { glyph = "", hl = "MiniIconsGrey" },
    ttf = { glyph = "", hl = "MiniIconsGrey" },
    woff = { glyph = "", hl = "MiniIconsGrey" },
    woff2 = { glyph = "", hl = "MiniIconsGrey" },
    -- Test files: matched on the last suffix, so "button.test.tsx" resolves here.
    ["test.jsx"] = { glyph = "" },
    ["test.tsx"] = { glyph = "" },
  },
  filetype = {
    dotenv = { glyph = "", hl = "MiniIconsYellow" },
  },
}

-- Plugins that only know nvim-web-devicons (2.2) read their icons from mini.icons instead.
MiniIcons.mock_nvim_web_devicons()

-- SPEC.md 3.4: mini.files is the primary file explorer. The keys it owns inside its own buffers:
-- go_in opens a directory or a file in the window the explorer was opened from, and keeps it open;
-- go_in_plus does the same and closes the explorer on a file; go_out focuses the parent directory;
-- go_out_plus also drops the windows to the right of it; synchronize applies the edits (a rename is
-- typed into the entry line) and takes the place of the module's own `=`, so one key does one action.
-- `<leader>w` is buffer-local here, which keeps the global force-write of 1.3 untouched everywhere else.
-- Its `setup` also clears Neovim's default-explorer groups (`FileExplorer`, `nvim.dir`).

-- SPEC.md 9.1: those two clears run before the owners of the groups do — netrw's `netrwPlugin.vim` and
-- Neovim 0.13's `plugin/dir.lua` load after this file — so `silent! autocmd!` left an E216 in
-- `v:errmsg` on every start. The groups are Neovim's own, not this config's: creating them empty here
-- lets the clear find them, each owner creates its own again with `clear = true`, and mini.files clears
-- them a second time on `VimEnter` as it already intends to. Nothing else about the start changes.
vim.api.nvim_create_augroup("FileExplorer", { clear = true })
vim.api.nvim_create_augroup("nvim.dir", { clear = true })

require("mini.files").setup {
  -- SPEC.md 3.4: a preview pane beside the focused window, at the same widths the base config uses.
  windows = {
    preview = true,
    width_focus = 30,
    width_preview = 80,
  },
  mappings = {
    go_in = "L",
    go_in_plus = "<CR>",
    go_out = "H",
    go_out_plus = "-",
    synchronize = "<leader>w",
    reset = "=",
  },
}

-- SPEC.md 4.5: mini.surround's own default mappings are exactly the six keys this step names —
-- sa add, sd delete, sr replace, sf find right, sF find left, sh highlight — so `setup` passes no
-- `mappings` at all: an override here would be a second copy of what the module already does. The
-- defaults also carry the `sfl` / `sFn` search variants and the `cover` search method (4.5).
require("mini.surround").setup {}

-- SPEC.md 4.5: mini.pairs with its defaults, which are the whole configuration: typing an opener in
-- insert mode inserts its pair, and no key is spent on an action with no mapping.
require("mini.pairs").setup {}

-- SPEC.md 4.5: mini.ai with its defaults: `a` / `i` textobjects, `an` / `in` / `al` / `il` reaching the
-- next and last one, and `g[` / `g]` for its edge. Calling `setup` is what installs those mappings,
-- and they replace Neovim's own `an` / `in` incremental selection (see `:h MiniAi-default-an-in`).
require("mini.ai").setup {}
