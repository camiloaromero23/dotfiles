-- SPEC.md 4.4: markdown is rendered in place by render-markdown.nvim. vim.pack records the revision
-- (1.1).
vim.pack.add { { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" } }

-- SPEC.md 4.4: the second filetype is codecompanion, which this config does not install: the list
-- below is the plugin's own `file_types` option, so when a chat buffer carries that filetype the
-- renderer attaches to it like it does to markdown. Nothing else about codecompanion is configured
-- here; without the plugin no buffer of that filetype appears, and the entry costs nothing.

-- SPEC.md 4.4: the look matches the human's config, where LazyVim's markdown extra supplies these
-- values; they are written out so a rebuild does not have to guess them. Each one below is a value
-- where the plugin's own default differs, so leaving it out would change the rendering: heading
-- signs and icons, block-width code without a sign, and unrendered checkboxes. `sign.enabled`, the
-- bullet icons and the table borders are not listed because the plugin already defaults to them.
require("render-markdown").setup {
  file_types = { "markdown", "codecompanion" },
  code = { sign = false, width = "block", right_pad = 1 },
  heading = { sign = false, icons = {} },
  checkbox = { enabled = false },
}
