-- SPEC.md 6.1: signs, inline blame and hunk previews. Hunk keymaps are 6.2's step, not this one.
-- vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/lewis6991/gitsigns.nvim" } }

local icons = require "config.user.icons"

-- 6.1 / 2.2: every sign is a glyph from the shared vocabulary's `git` table, never the plugin's own
-- `┃ ▁ ▔ ~ ┆`. `topdelete` (a deletion at the top of the file) and `changedelete` (a modified line that also
-- drops lines) have no entry of their own there, so they reuse `LineRemoved` and `LineModified` rather than
-- putting a glyph in this file that the vocabulary does not hold.
local signs = {
  add = { text = icons.git.LineAdded },
  change = { text = icons.git.LineModified },
  delete = { text = icons.git.LineRemoved },
  topdelete = { text = icons.git.LineRemoved },
  changedelete = { text = icons.git.LineModified },
  untracked = { text = icons.git.FileUntracked },
}

require("gitsigns").setup {
  -- One `text` per sign type; this table is what the sign column draws for unstaged hunks.
  signs = signs,
  -- Staged hunks read a separate table that defaults to the plugin's own glyphs, so it points at the same
  -- vocabulary: a staged sign is not the one sign drawn from outside `config.user.icons`.
  signs_staged = signs,
  -- 6.1: no intra-line word highlighting. `diff_opts.internal` is on already, inherited from this
  -- Neovim's default `'diffopt'`, which is all word diff would need, so the option is written explicitly.
  word_diff = false,
  -- 6.1: untracked files are attached, which is what makes the `untracked` sign above ever appear.
  attach_to_untracked = true,
  -- 6.1 / 2.5: the preview needs no `border` of its own. `preview_config` is passed to `nvim_open_win`
  -- without one, so the float inherits `'winborder'` "rounded" (options.lua) like every other float.
  -- 6.1: inline blame on every line, always -- author, relative time, summary.
  current_line_blame = true,
  current_line_blame_formatter = " <author>, <author_time:%R> • <summary>",
  -- 6.1: a line git has never seen says so, in the spec's own words.
  current_line_blame_formatter_nc = " Not Commited Yet",
}
