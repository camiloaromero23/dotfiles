-- SPEC.md 7.1: Supermaven is the one ghost-text source (7.2). vim.pack records the revision (1.1): no
-- version pin, so the add resolves to the default branch tip and the lockfile records the revision this
-- tree was built at, which is what a rebuild reproduces.
vim.pack.add { { src = "https://github.com/supermaven-inc/supermaven-nvim" } }

require("supermaven-nvim").setup {
  keymaps = {
    -- 7.1: `kk` accepts the suggestion. It is not one of the escape keys (1.3), so `jk`, `kj` and `jj`
    -- keep their own mappings in lua/config/keymaps.lua, and no other key of the plugin's is touched.
    accept_suggestion = "kk",
  },
  -- 7.1: logging off, so the plugin writes no log.
  log_level = "off",
  -- 7.1 / 2.1: the suggestion highlight is `Comment` there, so the plugin's own `color` option stays
  -- unset. At this revision the inlay already draws with `Comment`, and `color.suggestion_color` plus
  -- `color.cterm` is what would switch it to `SupermavenSuggestion` and write that group itself on
  -- `VimEnter` and on every `ColorScheme` -- after the colorscheme, which is where it would beat 2.1.
  -- Unset, 2.1's `link = "Comment"` is the group's one definition, and the ghost text stays quiet.
}
