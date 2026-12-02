-- SPEC.md 3.1: files are found through fff; vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/dmtrKovalenko/fff.nvim" } }

-- fff searches through a Rust library built beside the plugin, so the install is not a checkout alone.
-- vim.pack has no build hook: download the prebuilt library (cargo builds it only if that fails) when
-- the plugin arrives or moves, so a fresh machine works once the pending install is confirmed (1.1).
-- The named group clears on reload, so :restart never stacks a second copy of this hook.
local group = vim.api.nvim_create_augroup("NvimSpecPackBuild", { clear = true })

vim.api.nvim_create_autocmd("PackChanged", {
  group = group,
  desc = "Build the file finder's native library on install and update",
  callback = function(ev)
    local kind = ev.data.kind
    if ev.data.spec.name ~= "fff.nvim" or (kind ~= "install" and kind ~= "update") then
      return
    end
    if not ev.data.active then
      vim.cmd.packadd "fff.nvim"
    end
    require("fff.download").download_or_build_binary()
  end,
})

-- SPEC.md 3.1: an 85% × 80% window, the preview on the right, the prompt at the bottom.
-- The picker's chrome and internal keys reproduce the reference config in ~/.config/nvim; the prompt
-- glyph is the app-wide Telescope icon (2.2), which is that reference's own glyph (U+F46B).
local icons = require "config.user.icons"

require("fff").setup {
  prompt = icons.ui.Telescope .. "  ",
  title = "Find Files",
  layout = {
    width = 0.85,
    height = 0.8,
    preview_position = "right",
    prompt_position = "bottom",
    preview_size = 0.6125,
    show_scrollbar = false,
  },
  -- The preview never draws line numbers and never wraps, so it reads as file content, not as an editor.
  preview = {
    enabled = true,
    line_numbers = false,
    wrap_lines = false,
  },
  -- The picker binds these inside its prompt; the normal-mode keys below are the entry points.
  -- <C-q> here is the picker's quickfix send, separate from the global quickfix toggle (1.3).
  keymaps = {
    close = "<Esc>",
    select = "<CR>",
    select_split = "<C-s>",
    select_vsplit = "<C-v>",
    select_tab = "<C-t>",
    move_up = { "<Up>", "<C-k>" },
    move_down = { "<Down>", "<C-j>", "<C-n>" },
    preview_scroll_up = "<C-u>",
    preview_scroll_down = "<C-d>",
    toggle_select = "<Tab>",
    send_to_quickfix = "<C-q>",
    cycle_previous_query = "<C-p>",
    toggle_grep_regex = "<S-Tab>",
  },
  -- The reference's thirteen groups: picker chrome from the theme's floats, matches from IncSearch.
  hl = {
    border = "FloatBorder",
    normal = "NormalFloat",
    cursor = "CursorLine",
    matched = "IncSearch",
    title = "Title",
    prompt = "Question",
    scrollbar = "Comment",
    directory_path = "Comment",
    grep_match = "IncSearch",
    grep_line_number = "LineNr",
    grep_regex_active = "DiagnosticInfo",
    grep_plain_active = "Comment",
    grep_fuzzy_active = "DiagnosticHint",
  },
  -- Debug shows each result's score: the reference keeps it on, so ranking stays inspectable.
  debug = {
    enabled = true,
    show_scores = true,
  },
}

-- SPEC.md 3.1 / 3.2: one normal-mode entry point per search. The picker binds its own keys inside the
-- prompt, so nothing here shares a key with the global <C-q> quickfix toggle (1.3), and the picker's
-- <C-q> is bound in the keymap table above.
vim.keymap.set("n", "<leader>sf", function()
  require("fff").find_files()
end, { desc = "FFFind files" })

vim.keymap.set("n", "<leader>st", function()
  require("fff").live_grep()
end, { desc = "Find Word" })

vim.keymap.set("n", "<leader>sz", function()
  require("fff").live_grep {
    grep = {
      modes = { "fuzzy", "plain" },
    },
  }
end, { desc = "Live fffuzy grep" })

vim.keymap.set("n", "<leader>*", function()
  require("fff").live_grep { query = vim.fn.expand "<cword>" }
end, { desc = "Search Current Word" })
