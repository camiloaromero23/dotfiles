-- SPEC.md 6.4: the side-by-side change-set view, with per-file and repo history beside it; the same step's
-- in-file overlay rides on gitsigns and is mapped here, beside it. vim.pack records the revision (1.1).
-- No options of its own: this step asks for the view, not for a layout or a colour, so diffview's defaults
-- are the configuration, as the base configuration leaves them.
vim.pack.add { { src = "https://github.com/sindrets/diffview.nvim" } }

-- SPEC.md 6.4 / 2.4: one key, the view or nothing. The plugin exports `open()` and `close()` and no toggle
-- of its own, so the key asks `diffview.lib.get_current_view()` which of the two applies -- `close()` alone
-- never opens, and `open()` on an open view would open a second one.
vim.keymap.set("n", "<leader>gd", function()
  local diffview = require "diffview"
  if require("diffview.lib").get_current_view() then
    diffview.close()
  else
    diffview.open()
  end
end, { desc = "Toggle the diff view" })

-- SPEC.md 6.4: the in-file overlay is gitsigns' own `gitsigns.diffthis()`, in its `unified` layout: deleted
-- lines are drawn inline in this buffer instead of a second window, and calling it again on the same buffer
-- closes the view. It sits in this file because 6.4 is the step that spends the key, not 6.2's hunk set.
vim.keymap.set("n", "<leader>gv", function()
  require("gitsigns").diffthis(nil, { unified = true })
end, { desc = "Toggle the in-file diff" })
