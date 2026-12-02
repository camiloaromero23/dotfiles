-- SPEC.md 1.3 core keymaps. Add nothing here without a step that names the key.

-- Escape from insert without leaving the home row.
vim.keymap.set('i', 'jk', '<Esc>', { desc = 'Escape to normal mode' })
vim.keymap.set('i', 'kj', '<Esc>', { desc = 'Escape to normal mode' })
vim.keymap.set('i', 'jj', '<Esc>', { desc = 'Escape to normal mode' })

-- Saving and quitting. <leader>q refuses to lose unsaved changes; <leader>Q discards them.
vim.keymap.set('n', '<leader>w', '<Cmd>write<CR>', { desc = 'Save the buffer' })
vim.keymap.set('n', '<leader>q', '<Cmd>quit<CR>', { desc = 'Quit, refusing to discard changes' })
vim.keymap.set('n', '<leader>Q', '<Cmd>quit!<CR>', { desc = 'Quit, discarding changes' })

-- Window resizing, 2 cells per press.
vim.keymap.set('n', '<M-Up>', '<Cmd>resize +2<CR>', { desc = 'Make the window 2 rows taller' })
vim.keymap.set('n', '<M-Down>', '<Cmd>resize -2<CR>', { desc = 'Make the window 2 rows shorter' })
vim.keymap.set('n', '<M-Right>', '<Cmd>vertical resize +2<CR>', { desc = 'Make the window 2 columns wider' })
vim.keymap.set('n', '<M-Left>', '<Cmd>vertical resize -2<CR>', { desc = 'Make the window 2 columns narrower' })

-- Quickfix: close the window when it is open, open it otherwise. An empty list opens an empty window.
vim.keymap.set('n', '<C-q>', function()
  if vim.fn.getqflist { winid = 0 }.winid ~= 0 then
    vim.cmd 'cclose'
  else
    vim.cmd 'copen'
  end
end, { desc = 'Toggle the quickfix window' })

-- Scrolling and searching keep the cursor centered. The rhs is unmapped, so the built-in key runs.
vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Scroll down and center the cursor' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Scroll up and center the cursor' })
vim.keymap.set('n', 'n', 'nzz', { desc = 'Next match, centered' })
vim.keymap.set('n', 'N', 'Nzz', { desc = 'Previous match, centered' })

-- Joining keeps the cursor in place: mark z restores it after the join moved it.
vim.keymap.set('n', 'J', function()
  vim.cmd('normal! mz' .. vim.v.count1 .. 'J`z')
end, { desc = 'Join lines, keeping the cursor' })

-- SPEC.md scopes dh/dl to diff mode: take the version from the closest diff window on one side, and do
-- nothing when that side has none. Outside diff mode the built-in delete-left/right motion stays.
local function diff_neighbour(side)
  local current = vim.api.nvim_get_current_win()
  local col = vim.fn.win_screenpos(current)[2]
  local found, found_col = nil, nil
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local win_col = vim.fn.win_screenpos(win)[2]
    local on_side = side == 'left' and win_col < col or side == 'right' and win_col > col
    local closer = found_col == nil
      or side == 'left' and win_col > found_col
      or side == 'right' and win_col < found_col
    if win ~= current and vim.wo[win].diff and on_side and closer then
      found, found_col = win, win_col
    end
  end
  return found
end

vim.keymap.set('n', 'dh', function()
  if vim.wo.diff then
    local win = diff_neighbour 'left'
    if win then
      vim.cmd('diffget ' .. vim.api.nvim_win_get_buf(win))
    end
  else
    vim.cmd('normal! ' .. vim.v.count1 .. 'dh')
  end
end, { desc = 'Diff mode: take the left version' })
vim.keymap.set('n', 'dl', function()
  if vim.wo.diff then
    local win = diff_neighbour 'right'
    if win then
      vim.cmd('diffget ' .. vim.api.nvim_win_get_buf(win))
    end
  else
    vim.cmd('normal! ' .. vim.v.count1 .. 'dl')
  end
end, { desc = 'Diff mode: take the right version' })

-- Whole-file replace pre-filled for the word under the cursor: the cursor lands on the replacement
-- text and nothing runs until Enter. No word under the cursor, no command line.
vim.keymap.set('n', '<leader>8', function()
  local word = vim.fn.expand '<cword>'
  if word == '' then
    return
  end
  local replacement = vim.fn.escape(word, '\\/&~')
  local cmd = string.format('%%s/\\<%s\\>/%s/g', vim.fn.escape(word, '\\/.*$^~[]'), replacement)
  local lefts = string.rep(vim.keycode '<Left>', vim.fn.strchars(replacement) + 2)
  vim.api.nvim_feedkeys(vim.keycode(':' .. cmd) .. lefts, 'n', false)
end, { desc = 'Pre-fill a whole-file replace for the word under the cursor' })

-- Paste over a selection without clobbering the yank register.
vim.keymap.set('x', '<leader>p', '"_dP', { desc = 'Paste over the selection, keeping the yank register' })

-- Comments go through Neovim's built-in gcc / gc operator, which stays free for operators.
vim.keymap.set('n', '<leader>/', 'gcc', { desc = 'Toggle comment on the line', remap = true })
vim.keymap.set('x', '<leader>/', 'gc', { desc = 'Toggle comment on the selection', remap = true })

-- Up and down move by display line with no count and by real line with one: the count guard keeps `3j`
-- and `dj` on real lines while a wrapped line still steps one screen row per press.
vim.keymap.set({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = 'Down' })
vim.keymap.set({ 'n', 'x' }, '<Down>', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = 'Down' })
vim.keymap.set({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = 'Up' })
vim.keymap.set({ 'n', 'x' }, '<Up>', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = 'Up' })

-- Window navigation with <C-hjkl>, also in terminal mode so the same keys work inside a terminal buffer.
vim.keymap.set({ 'n', 't' }, '<C-h>', '<Cmd>wincmd h<CR>', { desc = 'Go to the window on the left' })
vim.keymap.set({ 'n', 't' }, '<C-j>', '<Cmd>wincmd j<CR>', { desc = 'Go to the window below' })
vim.keymap.set({ 'n', 't' }, '<C-k>', '<Cmd>wincmd k<CR>', { desc = 'Go to the window above' })
vim.keymap.set({ 'n', 't' }, '<C-l>', '<Cmd>wincmd l<CR>', { desc = 'Go to the window on the right' })

-- SPEC.md 1.4: H and L walk the tabs in the order the tabline draws them, offsets and pinned tabs included.
vim.keymap.set('n', 'H', '<Cmd>BufferLineCyclePrev<CR>', { desc = 'Go to the previous tab' })
vim.keymap.set('n', 'L', '<Cmd>BufferLineCycleNext<CR>', { desc = 'Go to the next tab' })

-- Deleting is never forced: a buffer with unsaved changes refuses instead of losing work.
vim.keymap.set('n', '<leader>c', '<Cmd>bdelete<CR>', { desc = 'Close the active tab' })

-- Delete the other buffers one by one and report the ones that refused, so one unsaved buffer stops nothing.
vim.keymap.set('n', '<leader>bw', function()
  local current = vim.api.nvim_get_current_buf()
  local kept = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= current and vim.bo[buf].buflisted and not pcall(vim.api.nvim_buf_delete, buf, { force = false }) then
      table.insert(kept, vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ':t'))
    end
  end
  if #kept > 0 then
    vim.notify(string.format('Kept %d unsaved buffer(s): %s', #kept, table.concat(kept, ', ')), vim.log.levels.WARN)
  end
end, { desc = 'Close every other tab' })

-- vim.ui.select is built in, so a later picker step upgrades this by overriding that function, no plugin here.
vim.keymap.set('n', '<leader>bf', function()
  local items = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      local name = vim.api.nvim_buf_get_name(buf)
      local label = name == '' and '[No Name]' or vim.fn.fnamemodify(name, ':~:.')
      table.insert(items, { buf = buf, label = vim.bo[buf].modified and label .. ' [+]' or label })
    end
  end
  vim.ui.select(items, {
    prompt = 'Pick a buffer',
    format_item = function(item)
      return item.label
    end,
  }, function(item)
    if item then
      vim.api.nvim_set_current_buf(item.buf)
    end
  end)
end, { desc = 'Pick a tab' })
