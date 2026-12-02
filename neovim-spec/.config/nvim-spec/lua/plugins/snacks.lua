-- SPEC.md 2.6: indent guides come from snacks with a thin guide glyph, animation and scope highlight
-- off. Only the indent module is configured here: pickers, terminal, lazygit, explorer, dashboard and
-- animate belong to later steps. vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/folke/snacks.nvim" } }

-- The guide glyph is the app-wide LineLeft (2.2), the same one the reference config renders: ▏.
local icons = require "config.user.icons"

require("snacks").setup {
  indent = {
    indent = {
      char = icons.ui.LineLeft,
    },
    animate = {
      enabled = false,
    },
    scope = {
      enabled = false,
    },
  },
}
