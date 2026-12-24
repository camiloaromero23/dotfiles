-- SPEC.md 5.3: cssls' settings, merged over nvim-lspconfig's `lsp/cssls.lua`
-- (`:help lsp-config-merge`), which already turns validation on for the three dialects and keeps a
-- formatter off. Only the unknown at-rule check is added here: each dialect owns its own `lint`
-- table, so suppressing it takes one entry per dialect rather than one shared setting.
return {
  settings = {
    css = { lint = { unknownAtRules = "ignore" } },
    less = { lint = { unknownAtRules = "ignore" } },
    scss = { lint = { unknownAtRules = "ignore" } },
  },
}
