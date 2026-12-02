-- SPEC.md 2.6: rainbow delimiters with a global strategy, a tsx-specific query and a 3-color cycle.
-- The plugin ships the tsx query itself (queries/tsx/rainbow-parens.scm), so no user query file is
-- needed. Highlighting reads Treesitter (4.1): a buffer without a parser attaches and stops silently.
-- vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/hiphish/rainbow-delimiters.nvim" } }

local rainbow = require "rainbow-delimiters"

vim.g.rainbow_delimiters = {
  strategy = {
    [""] = rainbow.strategy["global"],
  },
  query = {
    [""] = "rainbow-delimiters",
    tsx = "rainbow-parens",
  },
  highlight = {
    "RainbowDelimiterYellow",
    "RainbowDelimiterViolet",
    "RainbowDelimiterBlue",
  },
}
