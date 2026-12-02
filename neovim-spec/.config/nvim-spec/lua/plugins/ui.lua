-- SPEC.md 2.1: catppuccin mocha with auto-integrations; vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/catppuccin/nvim" } }

require("catppuccin").setup {
  flavour = "mocha",
  -- Plugins that ship catppuccin support use its highlights instead of their own defaults.
  auto_integrations = true,
  custom_highlights = function(colors)
    return {
      -- blink.cmp menu and documentation (5.4): theme text, no competing boxes.
      BlinkCmpDoc = { fg = colors.text },
      BlinkCmpDocBorder = { fg = colors.text },
      BlinkCmpDocSeparator = { fg = colors.text },
      BlinkCmpMenu = { fg = colors.text },
      BlinkCmpMenuBorder = { fg = colors.text },
      BlinkCmpSignatureHelp = { fg = colors.text },
      BlinkCmpSignatureHelpBorder = { fg = colors.text },

      -- Diagnostic annotations read as text, not as a box: italic, no background.
      DiagnosticVirtualTextError = { fg = colors.red, bg = "", italic = true },
      DiagnosticVirtualTextWarn = { fg = colors.yellow, bg = "", italic = true },
      DiagnosticVirtualTextInfo = { fg = colors.sky, bg = "", italic = true },
      DiagnosticVirtualTextHint = { fg = colors.mauve, bg = "", italic = true },
      DiagnosticVirtualTextOk = { fg = colors.green, bg = "", italic = true },

      DiagnosticFloatingTextError = { fg = colors.red, bg = "", italic = true },
      DiagnosticFloatingTextWarn = { fg = colors.yellow, bg = "", italic = true },
      DiagnosticFloatingTextInfo = { fg = colors.sky, bg = "", italic = true },
      DiagnosticFloatingTextHint = { fg = colors.mauve, bg = "", italic = true },
      DiagnosticFloatingTextOk = { fg = colors.green, bg = "", italic = true },

      -- The border diagnostic and other custom floats are drawn with (2.5).
      FloatBorder = { fg = colors.blue, bg = colors.mantle },

      -- Picker chrome.
      SnacksPickerInput = { bg = colors.surface0, fg = colors.text },
      SnacksPickerInputBorder = { bg = colors.surface0 },
      SnacksPickerInputTitle = { bg = colors.red, fg = colors.surface0 },
      SnacksPickerListCursorLine = { bg = colors.surface0 },
      SnacksPickerPreviewTitle = { bg = colors.green, fg = colors.surface0 },
      SnacksPickerTitle = { bg = colors.lavender, fg = colors.surface0 },

      SupermavenSuggestion = { link = "Comment" },
    }
  end,
}

vim.cmd.colorscheme "catppuccin-mocha"
