-- SPEC.md 4.3: nvim-highlight-colors paints every colour form this step lists. vim.pack records the
-- revision (1.1).
vim.pack.add { { src = "https://github.com/brenoprata10/nvim-highlight-colors" } }

-- SPEC.md 4.3: the paint mode is the background, so the colour fills the span behind the text and the
-- colorscheme's foreground stays readable; `foreground` would replace it and `virtual` would add a
-- symbol instead of painting. Each form is enabled by its own option, so the list this step names is
-- visible here rather than inherited from a default: hex and short hex, rgb, hsl, CSS variable usage,
-- named colours and Tailwind classes.
require("nvim-highlight-colors").setup {
  render = "background",
  enable_hex = true,
  enable_short_hex = true,
  enable_rgb = true,
  enable_hsl = true,
  enable_var_usage = true,
  enable_named_colors = true,
  enable_tailwind = true,
}
