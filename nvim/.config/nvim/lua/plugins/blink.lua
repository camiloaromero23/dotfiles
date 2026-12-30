-- SPEC.md 5.4: blink.cmp is the completion engine. 2.0 splits it in two: blink.lib carries the shared
-- config/native runtime and blink.cmp the engine, so both are added. vim.pack records the revision
-- (1.1); the pin is the moving "main" branch (2.0-dev), so a rebuild resolves it to whatever main is
-- then and the lockfile is what records the revision this tree was built at.
vim.pack.add {
  { src = "https://github.com/Saghen/blink.lib", version = "main" },
  { src = "https://github.com/Saghen/blink.cmp", version = "main" },
}

-- SPEC.md 5.4: the Rust fuzzy matcher is a native library keyed to the checkout revision. This is
-- blink's documented vim.pack build path; when the matching library already exists, it returns
-- without running cargo.
local cmp = require "blink.cmp"

local built, build_err = cmp.build():pwait(120000)
if not built then
  vim.notify("blink.cmp native library build failed: " .. tostring(build_err), vim.log.levels.ERROR)
end

-- SPEC.md 5.4: the kind icons are codicons. 2.2's app-wide vocabulary already holds them, so the menu
-- reads that table instead of a Nerd Font set of its own: `appearance.kind_icons` is the option, one
-- glyph per LSP completion kind, and a kind the table leaves out falls back to the plugin's own glyph.
local icons = require "config.user.icons"

cmp.setup {
  appearance = { kind_icons = icons.kind },

  completion = {
    -- SPEC.md 5.4: no item preselected and the first match inserted, so typing never gets stuck on an
    -- unwanted first candidate. The command line keeps the plugin's own cmdline override of both.
    list = { selection = { preselect = false, auto_insert = true } },
    -- SPEC.md 5.4: the menu labels are Treesitter-highlighted; the sources whose items get that
    -- treatment are named, the LSP being the one this config's menu most shows. The menu's border is
    -- not set here: left unset it inherits 'winborder' `rounded` (2.5), like every other float.
    menu = { draw = { treesitter = { "lsp" } } },
    -- SPEC.md 5.4: the documentation window opens with no delay, in a rounded float (2.5).
    documentation = { auto_show = true, auto_show_delay_ms = 0 },
  },

  -- SPEC.md 5.4: exactly these keys, so the preset is off and none of its own keys arrive beside them.
  -- Enter accepts; <C-space> shows the menu and toggles the documentation; <C-j> / <C-k> move the
  -- selection; Tab / S-Tab walk snippet placeholders first and only then move the selection.
  keymap = {
    preset = "none",
    ["<CR>"] = { "accept", "fallback" },
    ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-j>"] = { "select_next", "fallback" },
    ["<C-k>"] = { "select_prev", "fallback" },
    ["<Tab>"] = { "snippet_forward", "select_next", "fallback" },
    ["<S-Tab>"] = { "snippet_backward", "select_prev", "fallback" },
  },

  -- SPEC.md 5.4: command-line completion is on with ghost text, and <C-j> / <C-k> cycle its entries.
  -- 2.0 draws that ghost text into the command line itself, the built-in ui2 (2.5), not a wrapper,
  -- which is what the pin to "main" buys: v1.10.2 could only draw it into noice's cmdline buffer.
  -- The cmdline preset is off for the same reason as above: those two keys are the ones this step
  -- names, and the menu is shown on the first press instead of on every keystroke.
  cmdline = {
    enabled = true,
    keymap = {
      preset = "none",
      ["<C-j>"] = { "show", "select_next", "fallback" },
      ["<C-k>"] = { "show", "select_prev", "fallback" },
    },
    completion = { ghost_text = { enabled = true } },
  },
}
