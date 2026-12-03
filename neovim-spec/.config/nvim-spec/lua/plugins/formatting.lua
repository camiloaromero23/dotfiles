-- SPEC.md 5.5: conform.nvim is the formatting runner, on demand only. Format-on-save is off, so neither
-- `format_on_save` nor `format_after_save` is set and no BufWritePre autocmd is registered; `<leader>lf`
-- is the one way a buffer gets formatted. vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/stevearc/conform.nvim" } }

require("conform").setup {
  -- SPEC.md 5.5 / 1.1: the filetypes this config formats. The web five and markdown name `oxfmt` first
  -- and `prettier` behind it as the fallback; Python is `black` and the config's own Lua is `stylua`
  -- (1.1). Rust is absent on purpose: `rustfmt` is rustup's, so conform has no formatter to run for a
  -- Rust buffer and never selects one.
  formatters_by_ft = {
    javascript = { "oxfmt", "prettier" },
    javascriptreact = { "oxfmt", "prettier" },
    markdown = { "oxfmt", "prettier" },
    typescript = { "oxfmt", "prettier" },
    typescriptreact = { "oxfmt", "prettier" },
    python = { "black" },
    lua = { "stylua" },
    -- SPEC.md 5.5: `_` is conform's key for "filetypes with no formatter of their own" — conform
    -- consults it after every real filetype lookup misses, so this entry is what makes `<leader>lf`
    -- format a buffer nothing above matches, the forced path. `trim_whitespace` is conform's own Lua
    -- formatter: it needs no executable and no project, so it works on any buffer.
    ["_"] = { "trim_whitespace" },
  },
  formatters = {
    -- SPEC.md 5.5: prettier runs only when the project configures it. Prettier's own `cwd` walks up
    -- from the file for a prettier config file (.prettierrc*, prettier.config.*) or a `package.json`
    -- carrying a `prettier` key; `require_cwd` is the generic formatter option that turns "found no
    -- such root" into "this formatter is unavailable", so outside such a project prettier is skipped
    -- rather than running with its defaults.
    prettier = { require_cwd = true },
  },
  default_format_opts = {
    -- SPEC.md 5.5: `oxfmt` first. Without this conform runs every formatter in the list in order, so
    -- prettier would run behind oxfmt wherever a project configures it; with it conform stops at the
    -- first *available* entry, which is what makes prettier only the fallback for the oxfmt miss.
    stop_after_first = true,
    -- SPEC.md 5.5: conform never routes formatting through a language server. It is conform's own
    -- default, stated here because it is what keeps `rust_analyzer` — and the `rustfmt` it would run
    -- — out of `<leader>lf` on a Rust buffer.
    lsp_format = "never",
    -- SPEC.md 5.5: `black`'s first run in a session compiles its own bytecode, and measured 0.99s
    -- against conform's 1000ms default — the buffer would come back unformatted with
    -- `Formatter 'black' timeout`. 5s covers the cold run and still bounds a hung formatter.
    timeout_ms = 5000,
  },
}

-- SPEC.md 5.5: `<leader>lf` formats the buffer on demand, in normal and visual mode alike. It leaves
-- the visual selection first, because conform reads the selection as a format range in visual mode and
-- stylua would then format only the selected lines, while 5.5 names the buffer; `:normal!` runs
-- synchronously, so the mapping is back in normal mode before conform looks. In normal mode the
-- `<Esc>` is a no-op.
vim.keymap.set({ "n", "v" }, "<leader>lf", function()
  vim.cmd("normal! " .. vim.api.nvim_replace_termcodes("<Esc>", true, false, true))
  require("conform").format()
end, { desc = "Format the buffer" })
