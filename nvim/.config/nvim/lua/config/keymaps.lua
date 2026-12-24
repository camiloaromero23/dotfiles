-- SPEC.md 1.3 core keymaps. Add nothing here without a step that names the key.

-- Escape from insert without leaving the home row.
vim.keymap.set('i', 'jk', '<Esc>', { desc = 'Escape to normal mode' })
vim.keymap.set('i', 'kj', '<Esc>', { desc = 'Escape to normal mode' })
vim.keymap.set('i', 'jj', '<Esc>', { desc = 'Escape to normal mode' })

-- Saving and quitting. <leader>q asks before it discards unsaved changes; <leader>Q discards every window
-- without asking.
vim.keymap.set('n', '<leader>w', '<Cmd>write!<CR>', { desc = 'Save the buffer, forcing a read-only one' })
vim.keymap.set('n', '<leader>q', function()
  local buf = vim.api.nvim_get_current_buf()
  if not vim.api.nvim_get_option_value('modified', { buf = buf }) then
    vim.cmd 'quit!'
    return
  end
  vim.ui.input({ prompt = 'You have unsaved changes. Quit anyway? (y/n) ' }, function(input)
    if input == 'y' then
      vim.cmd 'quit!'
    end
  end)
end, { desc = 'Quit, asking before discarding changes' })
vim.keymap.set('n', '<leader>Q', '<Cmd>quitall!<CR>', { desc = 'Quit every window, discarding changes' })

-- Window resizing, 2 cells per press.
vim.keymap.set('n', '<M-Up>', '<Cmd>resize +2<CR>', { desc = 'Make the window 2 rows taller' })
vim.keymap.set('n', '<M-Down>', '<Cmd>resize -2<CR>', { desc = 'Make the window 2 rows shorter' })
vim.keymap.set('n', '<M-Right>', '<Cmd>vertical resize +2<CR>', { desc = 'Make the window 2 columns wider' })
vim.keymap.set('n', '<M-Left>', '<Cmd>vertical resize -2<CR>', { desc = 'Make the window 2 columns narrower' })

-- Moving the current line, or the selection, with Alt+j/Alt+k. Normal and visual mode keep the cursor on the
-- moved text; insert mode leaves and re-enters insert at the same column. A count moves that many lines.
-- :move raises E16 past either end of the buffer, so the target is clamped to it: the first line pushed up,
-- the last line pushed down and a count with less room left than it asks for stop at the edge. A closed fold
-- is one line on screen and :move moves it whole, so down is measured from the fold's last line -- a target
-- inside the fold is E134. The indentation is left alone: == rewrote the moved line's leading whitespace (a
-- markdown continuation lost its indent, a lua table entry moved to the wrong depth) and, on a closed fold,
-- reindented every line of the fold.
vim.keymap.set(
  'n',
  '<M-j>',
  '<Cmd>execute "move " . min([line("$"), max([line("."), foldclosedend(line("."))]) + v:count1])<CR>',
  { desc = 'Move the line or selection down' }
)
vim.keymap.set('n', '<M-k>', '<Cmd>execute "move " . max([0, line(".") - v:count1 - 1])<CR>', {
  desc = 'Move the line or selection up',
})
vim.keymap.set(
  'i',
  '<M-j>',
  '<Esc><Cmd>execute "move " . min([line("$"), max([line("."), foldclosedend(line("."))]) + 1])<CR>gi',
  { desc = 'Move the line or selection down' }
)
vim.keymap.set('i', '<M-k>', '<Esc><Cmd>execute "move " . max([0, line(".") - 2])<CR>gi', {
  desc = 'Move the line or selection up',
})
vim.keymap.set('v', '<M-j>', [[:<C-u>execute "'<,'>move " . min([line('$'), line("'>") + v:count1])<CR>gv]], {
  desc = 'Move the line or selection down',
})
vim.keymap.set('v', '<M-k>', [[:<C-u>execute "'<,'>move " . max([0, line("'<") - v:count1 - 1])<CR>gv]], {
  desc = 'Move the line or selection up',
})

-- Quickfix: close the window when it is open, open it otherwise. An empty list opens an empty window.
vim.keymap.set('n', '<C-q>', function()
  if vim.fn.getqflist { winid = 0 }.winid ~= 0 then
    vim.cmd 'cclose'
  else
    vim.cmd 'copen'
  end
end, { desc = 'Toggle the quickfix window' })

-- Scrolling and searching keep the cursor centered. The rhs is unmapped, so the built-in key runs.
-- A search also lands on the match with its folds open: without zv a match inside a closed fold stays
-- folded and the cursor only reaches the fold's first line.
vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Scroll down and center the cursor' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Scroll up and center the cursor' })
vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next match, centered, folds opened' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Previous match, centered, folds opened' })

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

-- One whole-word pattern, shared by the replace pre-fill and the 3.6 word jumps: `\<` / `\>` keep `foo`
-- from matching `foobar`, and every character the pattern syntax reads is escaped.
local function whole_word_pattern(word)
  return '\\<' .. vim.fn.escape(word, '\\/.*$^~[]') .. '\\>'
end

-- Whole-file replace pre-filled for the word under the cursor: the cursor lands at the end of the
-- replacement text and nothing runs until Enter. No word under the cursor, no command line. The three
-- <Left>s are the base config's, which put the cursor after the replacement. The `I` flag is the base
-- config's too: it replaces case-sensitively even with 'ignorecase' set.
vim.keymap.set('n', '<leader>8', function()
  local word = vim.fn.expand '<cword>'
  if word == '' then
    return
  end
  local replacement = vim.fn.escape(word, '\\/&~')
  local cmd = string.format('%%s/%s/%s/gI', whole_word_pattern(word), replacement)
  local lefts = string.rep(vim.keycode '<Left>', 3)
  vim.api.nvim_feedkeys(vim.keycode(':' .. cmd) .. lefts, 'n', false)
end, { desc = 'Pre-fill a whole-file replace for the word under the cursor' })

-- Paste over a selection without clobbering the yank register.
vim.keymap.set('x', '<leader>p', '"_dP', { desc = 'Paste over the selection, keeping the yank register' })

-- Comments go through Neovim's built-in gc operator, which stays free for operators: gcl covers the
-- line in normal mode, the selection in visual mode.
vim.keymap.set('n', '<leader>/', 'gcl', { desc = 'Toggle comment on the line', remap = true })
vim.keymap.set('x', '<leader>/', 'gc', { desc = 'Toggle comment on the selection', remap = true })

-- Up and down move by display line with no count and by real line with one: the count guard keeps `3j`
-- and `dj` on real lines while a wrapped line still steps one screen row per press.
vim.keymap.set({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = 'Down' })
vim.keymap.set({ 'n', 'x' }, '<Down>', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = 'Down' })
vim.keymap.set({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = 'Up' })
vim.keymap.set({ 'n', 'x' }, '<Up>', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = 'Up' })

-- Window navigation with <C-hjkl>. In a terminal buffer the key leaves terminal-insert mode first, so
-- the window it lands in takes normal commands instead of sending them to its shell.
vim.keymap.set('n', '<C-h>', '<Cmd>wincmd h<CR>', { desc = 'Go to the window on the left' })
vim.keymap.set('n', '<C-j>', '<Cmd>wincmd j<CR>', { desc = 'Go to the window below' })
vim.keymap.set('n', '<C-k>', '<Cmd>wincmd k<CR>', { desc = 'Go to the window above' })
vim.keymap.set('n', '<C-l>', '<Cmd>wincmd l<CR>', { desc = 'Go to the window on the right' })
vim.keymap.set('t', '<C-h>', '<C-\\><C-N><C-w>h', { desc = 'Leave terminal mode and go to the window on the left' })
vim.keymap.set('t', '<C-j>', '<C-\\><C-N><C-w>j', { desc = 'Leave terminal mode and go to the window below' })
vim.keymap.set('t', '<C-k>', '<C-\\><C-N><C-w>k', { desc = 'Leave terminal mode and go to the window above' })
vim.keymap.set('t', '<C-l>', '<C-\\><C-N><C-w>l', { desc = 'Leave terminal mode and go to the window on the right' })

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

-- SPEC.md 3.4: the primary explorer, anchored on the current file rather than on the cwd, so it opens
-- at that file's directory with the file revealed. An unnamed buffer has no path to anchor on, so the
-- explorer falls back to the cwd. `false` keeps that anchor's previous session out of the way.
vim.keymap.set('n', '<leader>-', function()
  local path = vim.api.nvim_buf_get_name(0)
  require('mini.files').open(path ~= '' and path or nil, false)
end, { desc = 'Open the file explorer at the current file' })

-- SPEC.md 3.6: ]] and [[ jump to the next and previous occurrence of the word under the cursor. Visual
-- mode is mapped so a selection extends from one occurrence to the next. `W` keeps the search from
-- wrapping past the buffer, the count reaches the nth occurrence, and no word under the cursor or no
-- other occurrence leaves the cursor where it is. Normal and visual only: `d]]` and `y]]` keep the
-- built-in section motions, which operator-pending mode still resolves.
local function jump_to_word(direction)
  local word = vim.fn.expand '<cword>'
  if word == '' then
    return
  end
  for _ = 1, vim.v.count1 do
    if vim.fn.search(whole_word_pattern(word), direction == 'previous' and 'bW' or 'W') == 0 then
      return
    end
  end
end

vim.keymap.set({ 'n', 'x' }, ']]', function()
  jump_to_word 'next'
end, { desc = 'Jump to the next occurrence of the word under the cursor' })
vim.keymap.set({ 'n', 'x' }, '[[', function()
  jump_to_word 'previous'
end, { desc = 'Jump to the previous occurrence of the word under the cursor' })
