-- Neovim config built step by step from ../../SPEC.md.
-- The spec, not this file, is the source of truth: add only what a named step says.

require "config.options"
require "config.keymaps"
require "config.autocmds"

local plugin_dir = vim.fn.stdpath "config" .. "/lua/plugins"
for _, file in ipairs(vim.fn.sort(vim.fn.glob(plugin_dir .. "/*.lua", false, true))) do
  require("plugins." .. vim.fn.fnamemodify(file, ":t:r"))
end
