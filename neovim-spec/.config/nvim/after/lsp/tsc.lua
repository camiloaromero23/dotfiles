-- SPEC.md 5.3: the official TypeScript 7 server, the Go-native one (`tsc --lsp --stdio`). This file
-- merges over the config nvim-lspconfig ships in `lsp/tsc.lua` (`:help lsp-config-merge`), so `cmd`
-- (which binary, resolved per project root), `filetypes`, `root_dir` and the `js/ts` inlay-hint
-- settings stay the plugin's, and everything below is what 5.3 adds.
--
-- Read off the running server rather than assumed, because its settings are its own and were measured
-- here, not inherited from the server this step replaced. From its `initialize` result —
-- typescript-go 7.0.2, with `customSourceDefinitionProvider` and `inlayHintProvider` in
-- `capabilities`:
--   * No `executeCommandProvider` at all: every `typescript.*` command the old server answered —
--     `goToSourceDefinition`, `findAllFileReferences`, `organizeImports`, `selectTypeScriptVersion` —
--     is `InvalidRequest` here.
--   * No workspace-SDK mechanism: no `tsdk`/`autoUseWorkspaceTsdk` option, no
--     `selectTypeScriptVersion` command. The compiler is the binary the server was started from.
--   * No file-level reference feature: no `findAllFileReferences`, no `fileReferences` string in the
--     binary, and nothing in `capabilities` that returns references for a file rather than a symbol.
--   * No inlay-hint length setting: `js/ts.inlayHints` carries the six kind switches and their
--     `suppressWhenArgumentMatchesName`, and nothing that caps a hint's length, so 5.3's
--     30-character cap has no server setting to hold it.
--   * No move-to-file and no server-side fuzzy completion: neither `enableMoveToFileCodeAction` nor
--     `enableServerSideFuzzyMatch` exists, and `codeActionProvider.codeActionKinds` lists only
--     `quickfix`, `source.organizeImports`, `source.removeUnusedImports`, `source.sortImports` and
--     `source.fixAll` — no `refactor.move` among them.

--- Run one request and return its result, or nil after reporting the error.
---@param client vim.lsp.Client
---@param method string
---@param params table
---@return lsp.Location[]|lsp.Location|nil
local function request(client, method, params)
  local response = client:request_sync(method, params, 5000)
  if not response then
    vim.notify(("tsc did not answer %s"):format(method), vim.log.levels.WARN)
    return nil
  end
  if response.err then
    vim.notify(("tsc %s failed: %s"):format(method, response.err.message), vim.log.levels.ERROR)
    return nil
  end
  return response.result
end

--- Jump to the only location, or keep several in the quickfix list and open it.
---@param result lsp.Location[]|lsp.Location|nil
---@param client vim.lsp.Client
local function goto_locations(result, client)
  local locations = vim.islist(result) and result or (result and { result }) or {}
  if #locations == 0 then
    vim.notify("tsc returned no location", vim.log.levels.INFO)
    return
  end
  local items = vim.lsp.util.locations_to_items(locations, client.offset_encoding)
  vim.fn.setqflist({}, " ", { title = "tsc", items = items })
  if #items == 1 then
    vim.lsp.util.show_document(locations[1], client.offset_encoding, { focus = true })
  else
    vim.cmd.copen()
  end
end

return {
  -- SPEC.md 5.3: the two of the four keys this server can answer, buffer-local where it attached,
  -- not in `lua/plugins/lsp.lua`: both ask this client for something, so a global map would be dead
  -- on a buffer it does not serve. The other two are left unmapped rather than pointed at something
  -- that only looks similar: `gR` would have to fall back to symbol references (`gr` already) and
  -- `<leader>lv` has no version to pick from.
  on_attach = function(client, bufnr)
    -- Source definition: the server's own entry point, `custom/textDocument/sourceDefinition` — the
    -- request behind its `experimental.customSourceDefinitionProvider` capability. It takes the
    -- same `TextDocumentPositionParams` as `textDocument/definition` and answers the same
    -- `Location[]` / `LocationLink[]`, so it reads like the plain definition and only differs where
    -- a re-export is in the way.
    vim.keymap.set("n", "gD", function()
      local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
      goto_locations(request(client, "custom/textDocument/sourceDefinition", params), client)
    end, { buffer = bufnr, desc = "Go to source definition" })

    -- Organize imports: no `typescript.organizeImports` command exists here, but the same work is
    -- the `source.organizeImports` code action, which is the request a client makes by kind. It
    -- answers a `WorkspaceEdit` Neovim applies; `apply = true` takes the single matching action
    -- without a picker, and an already-sorted file answers no action, which reports itself.
    vim.keymap.set("n", "<leader>lo", function()
      vim.lsp.buf.code_action {
        apply = true,
        context = { only = { "source.organizeImports" }, diagnostics = {} },
      }
    end, { buffer = bufnr, desc = "Organize imports" })
  end,
}
