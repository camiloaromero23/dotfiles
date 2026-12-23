-- SPEC.md 4.5: treesj splits and joins a nested node, the edit an agent's diff most often needs by hand.
-- vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/Wansmer/treesj" } }

-- SPEC.md 4.5 / 1.3: `<space>j` is the only key this step names for it, and the leader is a space
-- (1.2), so the lhs is literally `<Space>j`. The plugin's own keys are `<space>m`, `<space>j` and
-- `<space>s`; left on, they would add two keys no step names, so the default keymaps are off and the
-- one key is mapped here. Split and join are the plugin's `toggle`, which splits a joined node and
-- joins a split one, so one key does the one action of the step.
require("treesj").setup { use_default_keymaps = false }

vim.keymap.set("n", "<space>j", function()
  require("treesj").toggle()
end, { desc = "Split or join the node under the cursor" })
