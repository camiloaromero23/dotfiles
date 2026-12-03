-- SPEC.md 3.5: undo history is a plugin window, not the picker surface (3.3), so no picker key is spent
-- on it. vim.pack records the revision (1.1); the plugin is Vim script with no setup function, and the
-- reference config (0.4) sets no option of its own, so its defaults are the configuration.
vim.pack.add { { src = "https://github.com/mbbill/undotree" } }

vim.keymap.set("n", "<leader>u", "<Cmd>UndotreeToggle<CR>", { desc = "Toggle the undo tree" })
