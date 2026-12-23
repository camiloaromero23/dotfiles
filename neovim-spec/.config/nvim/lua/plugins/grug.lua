-- SPEC.md 3.2: <leader>r is project-wide search-and-replace through grug-far, which shows the full
-- result set as editable text before anything is written. vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/MagicDuck/grug-far.nvim" } }

-- The reference config's own grug options, kept identical to it: headerMaxWidth is the only one it sets.
-- The plugin at the recorded revision does not read that key (it is absent from its defaults), so the
-- header renders the same either way and this line only keeps the two configs aligned.
-- windowCreationCommand is added on top of the reference's set. The plugin's default 'vsplit' honours
-- 'splitright', which this config leaves off, so grug would land on the left. The plugin runs this string
-- through vim.cmd, so its documented 'botright' command-modifier form pins the full-height split to the
-- right edge without touching that global option.
require("grug-far").setup { headerMaxWidth = 80, windowCreationCommand = "botright vsplit" }

-- The filter starts as the current buffer's file extension, so a replace is scoped to files like this
-- one. A buffer with no name or no extension has none: the prefill is left unset instead of "*.", which
-- would filter every file out. Normal and visual mode, as the reference config maps it.
vim.keymap.set({ "n", "v" }, "<leader>r", function()
  local ext = vim.bo.buftype == "" and vim.fn.expand "%:e"
  require("grug-far").open {
    transient = true,
    prefills = {
      filesFilter = ext and ext ~= "" and "*." .. ext or nil,
    },
  }
end, { desc = "Search and Replace" })
