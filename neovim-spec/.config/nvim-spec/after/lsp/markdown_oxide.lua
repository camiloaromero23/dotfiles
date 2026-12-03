-- SPEC.md 5.3: markdown_oxide creates a note for a link that points at nothing, and it can only do
-- that for notes that appear behind the editor's back — a note created in Obsidian, a vault that
-- gains a file from outside. So the client has to advertise dynamic registration for
-- `workspace/didChangeWatchedFiles`, which is what makes the server register its own watchers on
-- `initialize`; without it the server warns that file watching will not work.
--
-- Neovim's defaults already say `true` on macOS and Windows and `false` on Linux and BSD, so this
-- entry is what makes the capability hold everywhere. Nothing else is added here: the completion
-- capabilities 5.4's blink supplies reach this config through the `*` merge
-- (`:help lsp-config-merge`), and repeating them would be a second copy of the same table.
return {
  capabilities = {
    workspace = {
      didChangeWatchedFiles = { dynamicRegistration = true },
    },
  },
}
