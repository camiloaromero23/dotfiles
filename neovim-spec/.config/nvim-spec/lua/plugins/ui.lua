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

      -- Hint text keeps that mauve in the plain text, the sign and the float border, including the
      -- deprecated LspDiagnostics names a statusline still reads (2.1, 2.3).
      DiagnosticFloatingHint = { fg = colors.mauve },
      DiagnosticHint = { fg = colors.mauve, italic = true },
      DiagnosticSignHint = { fg = colors.mauve },
      LspDiagnosticsDefaultHint = { fg = colors.mauve },
      LspDiagnosticsHint = { fg = colors.mauve },
      LspDiagnosticsVirtualTextHint = { fg = colors.mauve, italic = true },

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

-- SPEC.md 2.1: a compiled palette outlives the plugin set. Catppuccin rebuilds its cache when the options
-- it is given or its own revision change, not when a plugin arrives, so a plugin added later leaves the
-- highlight groups only it integrates missing from the cache and the colours it owns wrong. Recompile
-- when a plugin directory moved after the cache was written, and only then: an unchanged tree costs two
-- timestamps, and the write stays inside the plugin's own cache directory.
local catppuccin = require "catppuccin"
if type(catppuccin.compile) == "function" then
  local cache = catppuccin.options.compile_path .. catppuccin.path_sep .. catppuccin.options.flavour
  local compiled = vim.fn.getftime(cache)
  local plugins = 0
  for _, dir in ipairs(vim.fn.glob(vim.fn.stdpath "data" .. "/site/pack/*/opt", false, true)) do
    plugins = math.max(plugins, vim.fn.getftime(dir))
  end
  if compiled <= plugins then
    catppuccin.compile()
  end
end

vim.cmd.colorscheme "catppuccin-mocha"
