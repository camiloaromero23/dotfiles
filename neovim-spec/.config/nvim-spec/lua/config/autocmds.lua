-- SPEC.md 1.5: the first custom autocmd group refreshes code lenses for markdown buffers only.
local group = vim.api.nvim_create_augroup('MarkdownCodeLens', { clear = true })

-- 5.3 turns code lenses off globally, so only a client that advertises them counts here.
local function codelens_supported(bufnr)
  for _, client in ipairs(vim.lsp.get_clients { bufnr = bufnr }) do
    if client.server_capabilities and client.server_capabilities.codeLensProvider then
      return true
    end
  end
  return false
end

local function refresh_markdown_codelens(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end
  if vim.bo[bufnr].buftype ~= '' then
    return
  end
  if vim.bo[bufnr].filetype ~= 'markdown' then
    return
  end
  if not codelens_supported(bufnr) then
    return
  end
  vim.lsp.codelens.enable(true, { bufnr = bufnr })
end

vim.api.nvim_create_autocmd({ 'BufEnter', 'CursorHold', 'InsertLeave', 'TextChanged' }, {
  group = group,
  desc = 'Refresh code lenses in markdown buffers only',
  callback = function(args)
    refresh_markdown_codelens(args.buf)
  end,
})

-- SPEC.md 1.5: the third custom autocmd group makes `q` quit these panels, buffer-locally,
-- so the key keeps its normal-mode meaning (macro recording) in every real buffer.
local close_with_q = vim.api.nvim_create_augroup('CloseWithQ', { clear = true })

vim.api.nvim_create_autocmd('FileType', {
  group = close_with_q,
  desc = 'Close these special buffers with q',
  -- Only the filetypes this config can show: help, checkhealth, quickfix and startuptime are
  -- built in, grug-far is 3.2, and the dap, neotest and gitsigns blame panels arrive in 5.8
  -- and 6.1. `man` stays out because its own ftplugin already closes it, and `lspinfo` stays
  -- out because this Neovim no longer ships `:LspInfo`, so nothing here opens that buffer.
  pattern = {
    'checkhealth',
    'dap-float',
    'gitsigns-blame',
    'grug-far',
    'help',
    'neotest-output',
    'neotest-output-panel',
    'neotest-summary',
    'qf',
    'startuptime',
  },
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    -- Deferred as the reference does: the buffer's own filetype plugin has not returned yet.
    -- Re-checked because the buffer can be gone by then, and mapping a dead buffer raises.
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(args.buf) then
        return
      end
      vim.keymap.set('n', 'q', function()
        -- Both steps are guarded: on a second press the window and the buffer are already gone, and
        -- closing either again would raise instead of being a no-op.
        pcall(vim.cmd.close)
        pcall(vim.api.nvim_buf_delete, args.buf, { force = true })
      end, { buffer = args.buf, silent = true, desc = 'Quit buffer' })
    end)
  end,
})

-- SPEC.md 1.5: one user command, :DailyNote [offset], over one vault-path source.
-- The picker (3.3) and the daily-note shortcuts (3.5) read the same value.
vim.g.obsidian_vault_path = vim.fn.expand '$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/notes'

vim.api.nvim_create_user_command('DailyNote', function(args)
  local vault = vim.g.obsidian_vault_path
  if not vault or vault == '' then
    vim.notify('Obsidian vault path is not configured', vim.log.levels.ERROR)
    return
  end

  local offset = 0
  if args.args ~= '' then
    offset = tonumber(args.args)
    if not offset or offset % 1 ~= 0 then
      vim.notify('DailyNote expects an optional day offset like -1 or 1', vim.log.levels.ERROR)
      return
    end
  end

  -- Midday keeps the offset safe; os.time normalizes month and year edges.
  local now = os.date '*t'
  local target = os.time { year = now.year, month = now.month, day = now.day + offset, hour = 12 }
  local date = os.date('%Y-%m-%d-%A', target)

  local dir = vim.fs.joinpath(vault, '01-daily')
  local note = vim.fs.joinpath(dir, date .. '.md')
  local template = vim.fs.joinpath(vault, 'Templates', 'Daily Note.md')

  vim.fn.mkdir(dir, 'p')

  -- An existing note is never overwritten; a missing one comes from the template.
  if vim.fn.filereadable(note) == 0 and vim.fn.filereadable(template) == 1 then
    local lines = vim.fn.readfile(template)
    for i, line in ipairs(lines) do
      lines[i] = line:gsub('{{date:YY%-MM%-DD%-dddd}}', date)
    end
    vim.fn.writefile(lines, note)
  end

  vim.cmd.edit(vim.fn.fnameescape(note))
end, { nargs = '?', desc = 'Open or create an Obsidian daily note' })
