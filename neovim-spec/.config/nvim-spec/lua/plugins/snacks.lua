-- SPEC.md 2.6: indent guides come from snacks with a thin guide glyph, animation and scope highlight
-- off; SPEC.md 3.3 adds the picker surface here. The terminal, lazygit, explorer chrome, dashboard and
-- animate modules belong to later steps. vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/folke/snacks.nvim" } }

-- The guide glyph is the app-wide LineLeft (2.2), the same one the reference config renders: ▏.
local icons = require "config.user.icons"

-- SPEC.md 3.3: one layout for every picker, carrying telescope's shape — results above, input below,
-- preview right — in a float 85% wide × 80% tall. The option tree is the reference config's (0.4),
-- adopted as it stands: `solid` is Neovim's pressed-in border, a one-cell frame of background with no
-- glyph, where `true` would let 'winborder' hand every picker rounded corners (2.5); the preview takes
-- 61.25% of the width, the fraction 3.1 gives the file finder's preview; the input keeps its one row.
-- reverse renders the list bottom-up, so the selected result keeps the row nearest the input.
local picker_layouts = {
  telescope_custom = {
    reverse = true,
    layout = {
      box = "horizontal",
      backdrop = false,
      width = 0.85,
      height = 0.8,
      border = "none",
      {
        box = "vertical",
        { win = "list", title = " Results ", title_pos = "center", border = "solid" },
        { win = "input", height = 1, border = "solid", title = "{title}", title_pos = "center" },
      },
      { win = "preview", title = "{preview:Preview}", width = 0.6125, border = "solid", title_pos = "center" },
    },
  },
}

require("snacks").setup {
  indent = {
    indent = {
      char = icons.ui.LineLeft,
    },
    animate = {
      enabled = false,
    },
    scope = {
      enabled = false,
    },
  },
  picker = {
    -- The prompt glyph is the vocabulary's Telescope (2.2), the one the reference config shows.
    prompt = icons.ui.Telescope .. "  ",
    -- Rank what was opened last first, as the reference config does.
    matcher = {
      frecency = true,
    },
    -- Diffs open in a terminal pane; git previews go through delta, the renderer 0.2 names for them.
    previewers = {
      diff = {
        style = "terminal",
      },
      git = {
        native = true,
        args = {
          "-c",
          "delta.side-by-side=false",
          "-c",
          "delta.line-numbers=false",
          "-c",
          "delta.navigate=false",
          "-c",
          "delta.file-style=omit",
          "-c",
          "delta.hunk-header-style=omit",
        },
      },
    },
    layout = {
      preset = "telescope_custom",
    },
    layouts = picker_layouts,
    formatters = {
      selected = {
        show_always = true,
        unselected = false,
      },
    },
    -- Keys inside the picker: input history, preview scrolling, and Tab following the reversed list.
    win = {
      input = {
        keys = {
          ["<C-n>"] = { "history_forward", mode = { "i" } },
          ["<C-p>"] = { "history_back", mode = { "i" } },
          ["<c-u>"] = { "preview_scroll_up", mode = { "i", "n" } },
          ["<c-d>"] = { "preview_scroll_down", mode = { "i", "n" } },
          ["<S-Tab>"] = { "select_and_next", mode = { "i", "n" } },
          ["<Tab>"] = { "select_and_prev", mode = { "i", "n" } },
        },
      },
      -- 1.2 turns numbers and the sign column on everywhere; the preview states its own settings here.
      preview = {
        wo = {
          number = false,
          relativenumber = false,
          signcolumn = "no",
        },
      },
    },
  },
}

-- SPEC.md 3.3: the three inventory sources snacks does not ship. A source is a config entry on
-- picker.sources, the table snacks resolves `opts.source` from; the __newindex hook that config module's
-- setup installs on it wraps each new key into a picker function, so the inventory loop below calls them
-- like a built-in one.
local picker_sources = require("snacks").picker.sources

-- .env* files anywhere under the project root: ripgrep, the tool 0.2 names for this picker, driven by
-- the files finder. hidden is required — every .env is a dotfile — and ignored is required because the
-- usual .env is gitignored; the glob holds the walk to those names. live also mutes the finder's failure
-- notice, so a project with no .env* file opens empty instead of reporting ripgrep's exit 1. show_empty
-- states the same guarantee dir_files and obsidian_notes state for their own empty results: a repo with
-- no .env* file still shows the empty list under its title, live or not, instead of a window that flashes
-- past.
picker_sources.env_files = {
  finder = "files",
  format = "file",
  cmd = "rg",
  hidden = true,
  ignored = true,
  live = true,
  show_empty = true,
  args = { "-g", ".env*" },
}

-- Other files beside the current one: one directory read, no recursion, the buffer's own name excluded.
-- show_empty keeps the picker on screen when the directory holds nothing else, and the title names the
-- list — derived from the source key it would read "Dir Files".
picker_sources.dir_files = {
  finder = function()
    local path = vim.api.nvim_buf_get_name(0)
    local dir = path ~= "" and vim.fs.dirname(path) or vim.fn.getcwd()
    local own = vim.fs.basename(path)
    local items = {}
    for name, kind in vim.fs.dir(dir) do
      if kind == "file" and name ~= own then
        items[#items + 1] = { text = name, file = name, cwd = dir }
      end
    end
    return items
  end,
  format = "file",
  show_empty = true,
  title = "Same Directory",
}

-- Notes in the Obsidian vault: markdown under vim.g.obsidian_vault_path, the path :DailyNote reads (1.5).
-- A missing vault yields no items instead of a failing command; live mutes the finder's failure notice for
-- a vault with no note, and show_empty keeps the empty picker up.
picker_sources.obsidian_notes = {
  finder = function(_, ctx)
    local vault = vim.g.obsidian_vault_path
    if not vault or vault == "" or not vim.uv.fs_stat(vault) then
      return {}
    end
    local files = require("snacks.picker.source.files")
    return files.files(ctx:opts { cmd = "rg", ft = "md", dirs = { vault }, live = true }, ctx)
  end,
  format = "file",
  show_empty = true,
}

-- SPEC.md 3.3 inventory: one normal-mode entry point per picker, on the shared layout resolved above.
-- <leader>sf, <leader>st, <leader>sz and <leader>* stay with the file finder (3.1, 3.2), <leader>r with
-- grug-far (3.2), <leader>bf with the buffer picker (1.4) and <leader>- with mini.files (3.4), so no key
-- here shares theirs. The explorer is the secondary one 3.4 keeps beside mini.files, and it and the .env*
-- picker sit on the pair the base config uses: <leader>sF for the explorer, <leader>se for .env*.
local inventory = {
  { key = "sh", source = "help", desc = "Help pages" },
  { key = "sH", source = "highlights", desc = "Highlights" },
  { key = "sM", source = "man", desc = "Man pages" },
  { key = "sk", source = "keymaps", desc = "Keymaps" },
  { key = "sC", source = "commands", desc = "Commands" },
  { key = "sc", source = "command_history", desc = "Command history" },
  { key = 's"', source = "registers", desc = "Registers" },
  { key = "sd", source = "diagnostics", desc = "Workspace diagnostics" },
  { key = "sD", source = "diagnostics_buffer", desc = "Buffer diagnostics" },
  { key = "ss", source = "lsp_symbols", desc = "Document symbols" },
  { key = "sS", source = "lsp_workspace_symbols", desc = "Workspace symbols" },
  { key = "sq", source = "qflist", desc = "Quickfix list" },
  { key = "se", source = "env_files", desc = ".env* files" },
  { key = "sF", source = "explorer", desc = "File explorer (secondary)" },
  { key = "fr", source = "recent", desc = "Recent files" },
  { key = "uC", source = "colorschemes", desc = "Colorschemes" },
  { key = "s.", source = "dir_files", desc = "Other files in this directory" },
  { key = "sn", source = "obsidian_notes", desc = "Obsidian notes" },
}

for _, picker in ipairs(inventory) do
  vim.keymap.set("n", "<leader>" .. picker.key, function()
    require("snacks").picker[picker.source]()
  end, { desc = picker.desc })
end
