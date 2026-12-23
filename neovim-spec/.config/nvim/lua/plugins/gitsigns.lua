-- SPEC.md 6.1: signs, inline blame and hunk previews; 6.2 adds the hunk keymaps at the end of this file.
-- vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/lewis6991/gitsigns.nvim" } }

local icons = require "config.user.icons"

-- 6.1 / 2.2: every sign is a glyph from the shared vocabulary's `ui` table, never the plugin's own
-- `┃ ▁ ▔ ~ ┆`. One marker stands for a line that changed, was added or is untracked; an arrow stands
-- for one that went away, at the top of the file or not. It is the base configuration's sign table.
local signs = {
  add = { text = icons.ui.BoldLineLeft },
  change = { text = icons.ui.BoldLineLeft },
  delete = { text = icons.ui.TriangleShortArrowRight },
  topdelete = { text = icons.ui.TriangleShortArrowRight },
  changedelete = { text = icons.ui.BoldLineLeft },
  untracked = { text = icons.ui.BoldLineLeft },
}

require("gitsigns").setup {
  -- One `text` per sign type; this table is what the sign column draws for unstaged hunks. Staged hunks
  -- keep the plugin's own `signs_staged` table, as the base configuration does -- it sets no staged
  -- variant either -- so a staged sign is the plugin's glyph, not this vocabulary's.
  signs = signs,
  -- 6.1: no intra-line word highlighting. `diff_opts.internal` is on already, inherited from this
  -- Neovim's default `'diffopt'`, which is all word diff would need, so the option is written explicitly.
  word_diff = false,
  -- 6.1: untracked files are attached, which is what makes the `untracked` sign above ever appear.
  attach_to_untracked = true,
  -- 6.1 / 2.5: the preview needs no `border` of its own. `preview_config` is passed to `nvim_open_win`
  -- without one, so the float inherits `'winborder'` "rounded" (options.lua) like every other float.
  -- 6.1: inline blame on every line, always -- author, relative time, summary.
  current_line_blame = true,
  -- 6.1: the annotation does not wait for its default. The plugin's `delay` is 1000 ms, so blame
  -- lands a second after the cursor stops; it is zeroed. The plugin's `virt_text_priority` is 100,
  -- which loses to virtual text drawn later on the same line, so it is raised to sit on top.
  -- Both values are the base configuration's, kept as it holds them.
  current_line_blame_opts = {
    delay = 0,
    virt_text_priority = 10000,
  },
  current_line_blame_formatter = "    <author>, <author_time:%R> • <summary>",
  -- 6.1: a line git has never seen says so, in the spec's own words.
  current_line_blame_formatter_nc = "    Not Commited Yet",
}

-- SPEC.md 6.2: the eight hunk keys, normal mode only, each one a call to the plugin's own action, so
-- the behaviour -- the float, the git writes, the messages -- stays the plugin's. No range is passed
-- anywhere: `stage_hunk` and `reset_hunk` take one and are visual-aware, but the step names normal
-- mode, so both act on the hunk under the cursor. `nav_hunk` supersedes `next_hunk` / `prev_hunk`,
-- which this revision still ships as deprecated wrappers, and `undo_stage_hunk` is likewise deprecated
-- in favour of `stage_hunk` on a staged sign; both are kept because 6.2's wording is unstage, not
-- unstage-on-a-staged-sign.
vim.keymap.set("n", "<leader>gj", function()
  require("gitsigns").nav_hunk "next"
end, { desc = "Jump to the next hunk" })

vim.keymap.set("n", "<leader>gk", function()
  require("gitsigns").nav_hunk "prev"
end, { desc = "Jump to the previous hunk" })

vim.keymap.set("n", "<leader>gp", function()
  require("gitsigns").preview_hunk()
end, { desc = "Preview the hunk" })

-- Deliberately unguarded: at this revision `reset_hunk` and `reset_buffer` write the buffer back at
-- once and the API holds no prompt to leave on, so the destructive keys reset what 6.2 says they reset.
vim.keymap.set("n", "<leader>gr", function()
  require("gitsigns").reset_hunk()
end, { desc = "Reset the hunk" })

vim.keymap.set("n", "<leader>gR", function()
  require("gitsigns").reset_buffer()
end, { desc = "Reset the buffer" })

vim.keymap.set("n", "<leader>gs", function()
  require("gitsigns").stage_hunk()
end, { desc = "Stage the hunk" })

vim.keymap.set("n", "<leader>gu", function()
  require("gitsigns").undo_stage_hunk()
end, { desc = "Undo the staged hunk" })

vim.keymap.set("n", "<leader>gl", function()
  require("gitsigns").blame_line()
end, { desc = "Blame the line" })

-- SPEC.md 6.4: the hunk jumps, kept beside 6.2's keys because they are the same navigation over the same
-- hunks; `nav_hunk` is also the name 6.2 settled on. The two keys were unmapped until now, and the built-in
-- ones they shadow are `:help ]c`, which only fires inside a 'diff' buffer -- where these still run, because
-- a Lua mapping is a mapping and the built-in is a command. They wrap like `<leader>gj` / `<leader>gk`:
-- `nav_hunk`'s `wrap` follows `'wrapscan'`, which is on.
vim.keymap.set("n", "]c", function()
  require("gitsigns").nav_hunk "next"
end, { desc = "Jump to the next hunk" })

vim.keymap.set("n", "[c", function()
  require("gitsigns").nav_hunk "prev"
end, { desc = "Jump to the previous hunk" })
