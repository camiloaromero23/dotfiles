-- SPEC.md 5.3: one server's settings per file. Neovim merges every `after/lsp/<name>.lua` found on
-- 'runtimepath' over the plugin's own `lsp/<name>.lua` (`:help lsp-config-merge`), so this file adds
-- lua_ls' settings without repeating the `cmd`, `filetypes` or `root_markers` nvim-lspconfig ships.
-- It is a plain config table: the returned `settings` table deep-merges over the shipped one, which
-- keeps the plugin's own `codeLens` and `hint` entries in place.

return {
  settings = {
    Lua = {
      -- This Neovim embeds LuaJIT rather than a stock Lua 5.x, so the server parses and checks the
      -- config's own Lua as LuaJIT: `goto`, the `bit` library and its integer semantics included.
      -- That is a choice about the Lua this config runs, and `runtime.version` is the workspace's
      -- Lua as a whole, not a per-library one: it therefore does not describe the Lua that
      -- `types/rex.lua` documents. Rex runs Lua 5.1 with the full standard library, which LuaJIT
      -- accepts as a subset, so one setting covers both dialects here. A workspace that ever needs
      -- genuine 5.1-only strictness has to say so itself — a `.luarc.json` beside it, which is what
      -- Rex's `~/.config/rex` would need — because this file's settings reach every Lua file the
      -- client opens.
      runtime = {
        version = "LuaJIT",
      },
      workspace = {
        -- Two libraries, both built from the running editor instead of a hardcoded path.
        --
        -- Neovim ships its own Lua annotations in `$VIMRUNTIME/lua/vim/_meta`: `---@meta` files
        -- that declare `vim`, `vim.api`, `vim.keymap`, `vim.fn` and the rest. Pointing the server's
        -- library at that directory is what turns `vim` into a known global inside this config,
        -- with signatures; `vim.env.VIMRUNTIME` moves with a mise upgrade.
        --
        -- `types/` holds the hand-written stub of Rex's Lua API (`types/rex.lua`), because Rex
        -- ships no annotations of its own: neither `/Applications/Rex.app` nor its
        -- application-support directory holds a single `.lua` file, so there is no directory of
        -- Rex's to point at. The stub declares the `rex` table and its namespaces as types, so the
        -- name needs no entry in `diagnostics.globals` — a whitelisted global would only silence
        -- the diagnostic while leaving every member unchecked. `vim.fn.stdpath "config"` is this
        -- config's own root, so the path follows the checkout.
        library = {
          vim.env.VIMRUNTIME .. "/lua",
          vim.fn.stdpath "config" .. "/types",
        },
      },
    },
  },
}
