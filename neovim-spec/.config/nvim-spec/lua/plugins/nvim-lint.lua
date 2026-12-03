-- SPEC.md 5.6: nvim-lint spawns the linters a filetype names and reports their output through
-- `vim.diagnostic`; it carries no server and no formatter of its own, so it sits beside 5.2's
-- diagnostics rather than replacing them. vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/mfussenegger/nvim-lint" } }

local lint = require "lint"

-- SPEC.md 5.6: markdownlint with MD013 (line-length) off. A linter's command line is its own
-- `args` field (`lint.Linter` in this revision), so a rule is switched off the way the binary takes
-- it: the `markdownlint` executable of 5.1's list is npm markdownlint-cli, whose `--disable <rules…>`
-- turns a rule off from the command line. `--disable` also overrides a configuration file, so a
-- project that enables MD013 in its own `.markdownlint.json` still gets it off here — the setting is
-- this config's. The stdin switch stays: nvim-lint pipes the buffer in, so no file is read from disk.
-- The other Markdown linter in that list, `markdownlint-cli2`, has no such flag: its rules come only
-- from a config file, and this config ships none.
lint.linters.markdownlint.args = { "--stdin", "--disable", "MD013" }

-- SPEC.md 5.6: whether the JavaScript family's one linter here runs is the project's own fact, so it
-- is read from the buffer's path before any linter starts: `eslint_d` where the project configures
-- ESLint itself, and nothing from this runner elsewhere — oxlint is the LSP server (5.1), not a
-- linter of this one. That read is the marker walk of `lua/config/lsp.lua` (1.1), kept there as one
-- implementation rather than repeated here: it looks for the files ESLint reads from the buffer's own
-- directory upwards, which is how far ESLint's own lookup walks.
local lsp_helpers = require "config.lsp"

-- SPEC.md 5.6: this revision of nvim-lint has no per-linter `condition` field. A linter table carries
-- `cmd`, `args`, `stdin`, `append_fname`, `stream`, `ignore_exitcode`, `env`, `cwd` and `parser`
-- (`lint.Linter` in `lua/lint.lua`), and the only gate before a linter starts is `try_lint`'s
-- `filter`: a function called once per linter that keeps it when it returns true. That function is
-- where the choice above is applied to the one linter it concerns: `eslint_d` is kept only in a
-- project that configures ESLint, and dropped everywhere else, where oxlint's server (5.1) is already
-- reporting those buffers and a project-less ESLint would only repeat it.
local function keep_linter(linter, bufnr)
  if linter.name == "eslint_d" then
    return lsp_helpers.project_configures_eslint(bufnr)
  end
  return true
end

-- SPEC.md 5.6: ESLint's arguments carry no rule of their own any more. `--no-config-lookup` and
-- `--rule` existed to give it rules with no configuration file in sight — they are gone because the
-- linter now runs only where the project has a configuration, and that configuration's rules are the
-- reason to run it. `eslint_d` is still the executable: the npm package Mason installs, which carries
-- the ESLint CLI it wraps (10.16.0 in this tree); Mason has no `eslint` package at all, and its other
-- ESLint entry, `eslint-lsp`, is a language server, not the CLI nvim-lint runs. `--stdin-filename` is
-- the buffer's real path: ESLint drops a file whose name is not inside its base path (the working
-- directory) with `File ignored because outside of base path`, and a working directory reached
-- through a symlink — macOS' `/var` temp directory is one — makes the buffer name and the resolved
-- base path disagree, so the name is resolved before it is handed over. `--no-warn-ignored` is the
-- third thing that keeps a real diagnostic from being buried: ESLint's default file matching is its
-- configuration's, so a `.ts` or `.tsx` buffer in a project whose config covers only JavaScript is
-- ignored, and the run then answers `File ignored because no matching configuration was supplied.`
-- as a warning on every save. Measured on such a buffer: without the flag one warning entry, with it
-- `[]`.
local function buffer_path()
  local name = vim.api.nvim_buf_get_name(0)
  return vim.uv.fs_realpath(name) or name
end

lint.linters.eslint_d.args = {
  "--format",
  "json",
  "--stdin",
  "--stdin-filename",
  buffer_path,
  "--no-warn-ignored",
}

-- SPEC.md 5.6: the linters 5.6's runner runs, by filetype. Markdown is `markdownlint` above. The
-- JavaScript family names only `eslint_d`, and `keep_linter` decides whether it runs. oxlint is not a
-- linter of this runner at all: it is 5.1's server for these four filetypes, started as `oxlint --lsp`
-- — the oxc project's own editor recommendation — which is the only path that carries its `oxc.fixAll`
-- code action and its diagnostics for a buffer that has unsaved changes. Running the CLI beside that
-- server reported every issue twice, so the runner keeps the one thing the server cannot be: the
-- project's own ESLint rules.
lint.linters_by_ft = {
  javascript = { "eslint_d" },
  javascriptreact = { "eslint_d" },
  markdown = { "markdownlint" },
  typescript = { "eslint_d" },
  typescriptreact = { "eslint_d" },
}

-- SPEC.md 5.6: the trigger. nvim-lint is pull-based — nothing lints until it is asked — so the
-- config asks on save, the point where a file is whole and a linter that has no stdin support could
-- still read it. This is a fifth autocmd group, named here and in 1.5; no debounce is added because
-- nvim-lint cancels and replaces a linter still running for the buffer instead of queueing it. The
-- call hands `try_lint` the `filter` from `keep_linter`, which is the one point where the buffer's
-- ESLint is chosen or left out.
local group = vim.api.nvim_create_augroup("Lint", { clear = true })

vim.api.nvim_create_autocmd("BufWritePost", {
  group = group,
  desc = "Lint the buffer with its filetype's linters",
  callback = function(args)
    lint.try_lint(nil, {
      filter = function(linter)
        return keep_linter(linter, args.buf)
      end,
    })
  end,
})
