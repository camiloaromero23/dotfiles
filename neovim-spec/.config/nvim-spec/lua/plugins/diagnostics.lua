-- SPEC.md 5.2: diagnostics are on screen without a keypress. The underline marks the offending range, the
-- virtual text sits at the end of its line, the signs keep the gutter, and `numhl` colours the line number by
-- the worst diagnostic on it — what keeps that gutter readable without widening the sign column.
-- `numhl` is a field of the same `signs` table that draws the sign, not a substitute for it
-- (`vim.diagnostic.Opts.Signs`): the handler places one sign extmark per diagnostic carrying both the severity
-- letter and its `number_hl_group`, and with `severity_sort` the worse severity's sign gets the higher
-- priority, so on a line with several the worst one owns the column and the number colour.
-- `update_in_insert` keeps the annotations live while typing: without it the handler defers the display of a
-- diagnostic set in Insert mode to InsertLeave.
-- The float's border is not set here: `'winborder'` is `rounded`, so every float inherits it (2.5). The message
-- code is the float's own `suffix` default, appended as `message [code]`; a `format` appending it too would
-- print the code twice.
vim.diagnostic.config {
  underline = true,
  virtual_text = true,
  severity_sort = true,
  update_in_insert = true,
  signs = {
    numhl = {
      [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
      [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
      [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
      [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
    },
  },
  float = { focusable = true },
}

-- SPEC.md 5.2: <leader>lj and <leader>lk jump to the next and the previous diagnostic, with its float beside
-- the cursor. `on_jump` is where the float belongs since `vim.diagnostic.jump` deprecated its own `float`
-- option, and it only fires when a diagnostic was found. `focus = false` keeps the cursor in the buffer: a
-- repeated jump replaces the float instead of entering the one already open.
local function jump(count)
  vim.diagnostic.jump {
    count = count,
    on_jump = function()
      vim.diagnostic.open_float { scope = "cursor", focus = false }
    end,
  }
end

vim.keymap.set("n", "<leader>lj", function()
  jump(1)
end, { desc = "Next diagnostic, with its float" })
vim.keymap.set("n", "<leader>lk", function()
  jump(-1)
end, { desc = "Previous diagnostic, with its float" })

-- SPEC.md 5.2: <leader>lq fills the quickfix list with this buffer's diagnostics, naming, reusing and opening
-- the list exactly as the built-in does. `vim.diagnostic.setqflist` reads every buffer and filters by namespace
-- and severity only, so the buffer scoping rides on `format`: it drops the diagnostics of other buffers by
-- returning nil, and returns the message the item text holds anyway.
vim.keymap.set("n", "<leader>lq", function()
  local bufnr = vim.api.nvim_get_current_buf()
  vim.diagnostic.setqflist {
    format = function(diagnostic)
      if diagnostic.bufnr == bufnr then
        return diagnostic.message
      end
    end,
  }
end, { desc = "Buffer diagnostics to quickfix" })
