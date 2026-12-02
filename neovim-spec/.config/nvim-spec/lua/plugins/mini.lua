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
