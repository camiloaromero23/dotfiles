-- SPEC.md 2.4: buffers in bufferline.nvim, visible even for a single buffer; vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/akinsho/bufferline.nvim" } }
-- bufferline 4.9.1 still calls vim.F.if_nil at setup and on every ColorScheme; Neovim 0.13 deprecates
-- it and warns at startup. Keep the same helper here until the plugin drops the call.
vim.F.if_nil = function(a, b)
  if a == nil then
    return b
  end
  return a
end

local icons = require "config.user.icons"

-- SPEC.md 2.2, 2.4: one indicator per tab, glyphs from the app-wide vocabulary, counts after each glyph.
local function diagnostics_indicator(_, _, diagnostics)
  local entries = {
    { icons.diagnostics.Error, diagnostics.error },
    { icons.diagnostics.Warning, diagnostics.warning },
    { icons.diagnostics.Information, diagnostics.info },
  }

  local parts = {}
  for _, entry in ipairs(entries) do
    if entry[2] then
      parts[#parts + 1] = entry[1] .. " " .. entry[2]
    end
  end
  return table.concat(parts, " ")
end

-- SPEC.md 2.4: the tab bar takes catppuccin's own bufferline theme, so its groups read the theme palette
-- instead of the derived palette bufferline builds from Normal and friends. ui.lua adds catppuccin to the
-- runtime path after this file is loaded and then loads the colorscheme, so the theme is not requireable
-- while setup runs; bufferline recomputes the user highlights on every ColorScheme, and that re-resolve
-- is when the theme arrives. themable = false lets it override the groups this setup already defined.
local function catppuccin_theme()
  local loaded, theme = pcall(require, "catppuccin.special.bufferline")
  if not loaded then
    return {}
  end
  return theme.get_theme()()
end

require("bufferline").setup {
  highlights = catppuccin_theme,
  options = {
    themable = false,
    always_show_bufferline = true,
    tab_size = 21,
    modified_icon = "●",
    buffer_close_icon = icons.ui.Close,
    close_icon = icons.ui.BoldClose,
    left_trunc_marker = icons.ui.ArrowCircleLeft,
    right_trunc_marker = icons.ui.ArrowCircleRight,
    diagnostics = "nvim_lsp", -- off by default in bufferline, so the per-tab indicator is requested
    diagnostics_indicator = diagnostics_indicator,
    -- SPEC.md 2.4: filetypes only, so each offset stays inert until its panel plugin lands (3.4, 3.5, 6.4).
    -- An offset is read off `winlayout()`, which holds no floating window, so it can only ever fire for a
    -- buffer sitting in a tabline split. LazyGit is a float (6.3): its buffer is filetype
    -- `snacks_terminal` (the terminal style snacks' lazygit window inherits), and no offset of that
    -- filetype could reach it -- nor could it separate one snacks terminal from another. There is
    -- therefore no lazygit offset here.
    offsets = {
      { filetype = "minifiles", text = "Explorer", highlight = "PanelHeading", padding = 1 },
      { filetype = "undotree", text = "Undotree", highlight = "PanelHeading", padding = 1 },
      { filetype = "DiffviewFiles", text = "Diff View", highlight = "PanelHeading", padding = 1 },
    },
  },
}
