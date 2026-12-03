-- SPEC.md 5.1: one tool installer owns installation for every tool this spec names — the servers of
-- 5.1, the formatters of 5.5 and the linters of 5.6 — through a single `ensure_installed` list.
-- mason-tool-installer is that installer; Mason is the registry and package manager behind it.
-- nvim-lspconfig ships the per-server configs (`lsp/<name>.lua` on the runtimepath) that Neovim's own
-- `vim.lsp.enable` reads, so no server needs an `lspconfig.setup` call; mason-lspconfig is only the
-- bridge now, translating its server names to Mason package names and enabling each installed one.
-- vim.pack records one revision per plugin (1.1).
vim.pack.add {
  { src = "https://github.com/mason-org/mason.nvim" },
  { src = "https://github.com/mason-org/mason-lspconfig.nvim" },
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim" },
}

-- SPEC.md 5.1: every attached server is told the client supports file renames, so it can answer
-- `workspace/willRenameFiles` when a file moves. The capability deep-merges over Neovim's own
-- `make_client_capabilities` defaults. It is the boolean `true`, not the `{ filters = ... }` object
-- LSP documents for `willRename`: taplo reads the field as a boolean and refuses to initialize with
-- `InvalidParams` when it is a table.
vim.lsp.config("*", {
  capabilities = {
    workspace = {
      fileOperations = { willRename = true },
    },
  },
})

-- SPEC.md 5.1: git's own filetypes have no dedicated server in the Mason registry; the language
-- servers that do claim them are prose checkers, and harper-ls is the one of those that is a single
-- binary with no runtime. Its filetypes are cut back to git's three so the checker stays off the
-- other thirteen languages, where it would be a second server on every buffer.
vim.lsp.config("harper_ls", {
  filetypes = { "gitcommit", "gitrebase", "gitconfig" },
})

-- SPEC.md 5.3: inlay hints are on for every client and every buffer, and one key toggles them.
-- `vim.lsp.inlay_hint.enable(true)` with no buffer filter sets the global switch the capability
-- framework reads, so it also covers a client that attaches later; <leader>th flips that switch by
-- asking it for its inverse, which is the documented toggle.
vim.lsp.inlay_hint.enable(true)

vim.keymap.set("n", "<leader>th", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })

-- SPEC.md 5.3: code lenses stay off globally, and 1.5's autocmd is the only path that turns them on,
-- buffer by buffer, in markdown. Nothing is written here on purpose, and that absence is the
-- mechanism: Neovim's per-buffer switch defaults to off, so `vim.lsp.codelens.is_enabled()` reads
-- `false` for every buffer and only 1.5's `codelens.enable(true, { bufnr })` flips one. The two
-- levers that look like they belong here are both wrong. A global `vim.lsp.codelens.enable(false)`
-- is an AND-gate over that per-buffer switch, not a default, so it leaves `is_enabled` `false` on
-- the very markdown buffer 1.5 enabled; and `textDocument.codeLens = false` is not a valid LSP
-- shape — markdown-oxide answers `InvalidParams: invalid type: boolean `false`, expected struct
-- DynamicRegistrationClientCapabilities` and refuses to initialize — so no capability is written
-- either. 1.5 keeps its `server_capabilities.codeLensProvider` check because a client that does not
-- advertise lenses has nothing to show.

require("mason").setup()

-- SPEC.md 5.1: starting a server stays in the bridge: it calls `vim.lsp.enable` for every installed
-- package whose Mason entry names an lspconfig config, including one the installer below adds later
-- in the same start. Only a language server may be started, so `stylua` and `oxfmt` are excluded:
-- nvim-lspconfig ships `lsp/stylua.lua` and `lsp/oxfmt.lua`, and left enabled those two formatters of
-- 5.5 would attach a formatting client of their own to every Lua, TypeScript, TOML, JSON, YAML and
-- Markdown buffer, where 5.5 and 5.6 already own formatting. `tsc` is deliberately not among them: it
-- is the TypeScript server of 5.1, and its Mason entry names the lspconfig config `tsc`. Neither is
-- `oxlint`: `lsp/oxlint.lua` is the oxc project's own editor recommendation for the JavaScript family
-- — `oxlint --lsp`, with the `oxc.fixAll` code action and in-memory diagnostics a CLI run cannot
-- offer — so it is the server 5.6's linting runs on, and the exclusions end here.
require("mason-lspconfig").setup {
  automatic_enable = { exclude = { "stylua", "oxfmt" } },
}

-- SPEC.md 5.1: the one installation list, by Mason package name, covering what 5.1, 5.5 and 5.6
-- name. A name the registry does not have raises (`Cannot find package ...`) instead of being
-- skipped, so a typo cannot leave a tool silently missing. Mason has no `eslint` package, so 5.6's
-- ESLint CLI arrives through `eslint_d`, the package that carries it, and its Markdown rule switch
-- through `markdownlint`, the package whose binary takes one on the command line (5.6).
require("mason-tool-installer").setup {
  ensure_installed = {
    -- 5.1: one server per language, each with the package that provides it. `tsc` is both: 5.1's
    -- TypeScript server (`tsc --lsp`) and the compiler binary 5.6 runs.
    "astro-language-server",
    "dockerfile-language-server",
    "gopls",
    "harper-ls",
    "json-lsp",
    "lua-language-server",
    "markdown-oxide",
    "rust-analyzer",
    "sqls",
    "svelte-language-server",
    "tailwindcss-language-server",
    "taplo",
    "tsc",
    "yaml-language-server",
    -- 5.5: the formatters, stylua included; rustfmt is deliberately absent, rustup owns it.
    "black",
    "oxfmt",
    "prettier",
    "stylua",
    -- 5.6: the linters. `oxlint` is the JavaScript-family linter, and its Mason package is the binary
    -- the bridge above starts as `oxlint --lsp` (5.6); `eslint_d` is the runner's linter, the npm
    -- package that bundles the ESLint CLI, and it runs only where the project has an ESLint
    -- configuration of its own. Mason has no `eslint` package, and its other ESLint entry,
    -- `eslint-lsp`, is a language server rather than that CLI. `markdownlint` (npm markdownlint-cli) is
    -- the package whose binary takes `--disable MD013` on the command line, which is how 5.6 switches
    -- that rule off; `markdownlint-cli2` takes its rules only from a config file, so 5.6 does not run
    -- it — removing it from this list is a change no step has made.
    "eslint_d",
    "markdownlint",
    "markdownlint-cli2",
    "oxlint",
  },
  -- SPEC.md 5.1: no auto-update. A tool's version only changes when a step changes it, so the start
  -- check installs what is missing and leaves every installed tool where it is.
  run_on_start = true,
  auto_update = false,
}
