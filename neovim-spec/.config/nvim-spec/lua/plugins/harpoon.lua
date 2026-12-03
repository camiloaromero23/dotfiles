-- SPEC.md 3.5: file marks are Harpoon's. vim.pack records the revision (1.1); a plain string version is
-- a git branch, and `harpoon2` is the plugin's v2 line, where the module is `harpoon` itself.
-- harpoon2 loads plenary.nvim as its dependency -- `harpoon/data.lua` requires `plenary.path` before
-- anything else runs -- so it installs in the same call, as a library. It is not a topic of its own (1.1),
-- and nothing else in this config uses plenary.
vim.pack.add {
  { src = "https://github.com/ThePrimeagen/harpoon", version = "harpoon2" },
  { src = "https://github.com/nvim-lua/plenary.nvim" },
}

-- The reference config's own options, taken as they stand (0.4): the menu saves the list before it opens
-- and syncs it again when it closes, and the list is keyed by the project's working directory, so marks
-- are per project. The module is callable, so this is the call its `opts` table makes.
require("harpoon"):setup {
  settings = {
    save_on_toggle = true,
    sync_on_ui_close = true,
    key = function()
      return vim.uv.cwd()
    end,
  },
}

-- SPEC.md 3.5: the eight keys the step names and no others. The four jumps address slots 1-4 in order.
vim.keymap.set("n", "<leader>ha", function()
  require("harpoon"):list():add()
end, { desc = "Add the current file to the marks" })

vim.keymap.set("n", "<leader>hm", function()
  require("harpoon").ui:toggle_quick_menu(require("harpoon"):list())
end, { desc = "Open the marks menu" })

vim.keymap.set("n", "<leader>hq", function()
  require("harpoon"):list():select(1)
end, { desc = "Jump to mark 1" })

vim.keymap.set("n", "<leader>hw", function()
  require("harpoon"):list():select(2)
end, { desc = "Jump to mark 2" })

vim.keymap.set("n", "<leader>he", function()
  require("harpoon"):list():select(3)
end, { desc = "Jump to mark 3" })

vim.keymap.set("n", "<leader>hr", function()
  require("harpoon"):list():select(4)
end, { desc = "Jump to mark 4" })

-- The daily-note shortcuts call the user command of 1.5 with the offsets it defines: -1 yesterday,
-- nothing today, 1 tomorrow.
vim.keymap.set("n", "<leader>hs", function()
  vim.cmd "DailyNote -1"
end, { desc = "Open yesterday's daily note" })

vim.keymap.set("n", "<leader>hd", function()
  vim.cmd "DailyNote"
end, { desc = "Open today's daily note" })

vim.keymap.set("n", "<leader>hf", function()
  vim.cmd "DailyNote 1"
end, { desc = "Open tomorrow's daily note" })
