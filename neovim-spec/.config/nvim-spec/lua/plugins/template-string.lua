-- SPEC.md 4.5: template-string converts between quotes and template strings in TS/JS files.
-- vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/axelvc/template-string.nvim" } }

-- SPEC.md 4.5: the filetypes are the base config's (0.4) four TS/JS ones, narrowed from the plugin's
-- default nine that also bring html, vue, svelte, python and C#, because the plugin is inert until it
-- is told where to run; tsx and jsx are the same TypeScript and JavaScript files with JSX. The two
-- options are the base config's too: `jsx_brackets` wraps a JSX attribute that becomes a template
-- string, and `remove_template_string` drops the backticks again once no interpolation is left, so the
-- conversion runs both ways. The plugin maps no key of its own and the base config adds none (1.3), so
-- no key here: it acts on the string under the cursor.
require("template-string").setup {
  filetypes = { "typescript", "javascript", "typescriptreact", "javascriptreact" },
  jsx_brackets = true,
  remove_template_string = true,
}
