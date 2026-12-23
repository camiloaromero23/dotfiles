-- SPEC.md 5.6: tsc.nvim runs one project-wide type check and reports it in the quickfix list — a
-- full `tsc` pass catches what per-file diagnostics cannot, cross-module type regressions. vim.pack
-- records the revision (1.1).
vim.pack.add { { src = "https://github.com/dmmulroy/tsc.nvim" } }

require("tsc").setup {
  -- SPEC.md 5.6: the results land in the quickfix list the plugin owns and keeps: opened when there
  -- are errors, left unfocused so the cursor stays in the buffer, and closed only by `:TSCClose` or
  -- the `<C-q>` toggle (1.3). They are not copied into diagnostics — 5.2's diagnostics belong to the
  -- servers, and a second set of the same errors on the same lines would double every message.
  auto_open_qflist = true,
  auto_focus_qflist = false,
  use_diagnostics = false,
  -- SPEC.md 5.6: `:TSC` is the only run. `auto_start_watch_mode` would fire it whenever a TypeScript
  -- file is entered and watch mode would re-run it on every save, which is a second type checker
  -- running behind 5.2's live server diagnostics — and this step names the key, not a save hook.
  auto_start_watch_mode = false,
}

-- SPEC.md 5.6: <leader>lt type-checks the project with :TSC. The compiler, the flags and the
-- tsconfig search are the plugin's own defaults: `tsc --noEmit --project <nearest tsconfig>`, the
-- binary resolved from the project's `node_modules/.bin` first and `$PATH` second, which is where
-- 5.1's list puts Mason's 7.0.2 — the same package whose binary 5.1 starts as the TypeScript server,
-- when the project does not carry a `tsc` of its own.
vim.keymap.set("n", "<leader>lt", "<cmd>TSC<CR>", { desc = "Type-check the project with tsc" })
