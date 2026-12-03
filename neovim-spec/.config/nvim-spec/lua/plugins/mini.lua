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
-- Its `setup` also clears Neovim's default-explorer groups (`FileExplorer`, `nvim.dir`), which do not
-- exist yet at this point, so `v:errmsg` keeps an E216 on every start; 9.1 is where that is checked.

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
