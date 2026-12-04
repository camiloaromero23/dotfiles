-- SPEC.md 8.2: package-info writes the latest version of every dependency as inline virtual text in a
-- package.json buffer, so a dependency line reads its version in the buffer itself. vim.pack records
-- the revision (1.1). nui.nvim is the dependency its install, delete and change-version commands ask
-- through, and nothing else of it is used here.
vim.pack.add {
  { src = "https://github.com/MunifTanjim/nui.nvim" },
  { src = "https://github.com/vuki656/package-info.nvim" },
}

require("package-info").setup {
  -- SPEC.md 8.2: the versions arrive by themselves when a package.json buffer is entered, which is what
  -- keeping them in package.json buffers means; `<leader>Dt` is what hides and shows them again.
  autostart = true,
  -- SPEC.md 2.1 names the two version groups the palette colours and leaves them set for the day this
  -- plugin arrives. The plugin re-registers all three from its own options on every ColorScheme, after
  -- the colorscheme has set them, so its options are where 2.1's peach and green have to be given:
  -- measured, without them the text drew the plugin's defaults `#d19a66` / `#3C4048` instead.
  highlights = {
    outdated = { fg = "#fab387", italic = true },
    up_to_date = { fg = "#a6e3a1", italic = true },
  },
}

local group = vim.api.nvim_create_augroup("package_info", { clear = true })

-- SPEC.md 8.2: the five keys belong to package.json buffers only, so each is a buffer-local map set on
-- the buffer's own entry -- no other buffer and no other filetype carries one. The letters are the
-- plugin's own recommended set (toggle, update, delete, install, change version) under 8.2's `D`.
local KEYS = {
  { "<leader>Dt", "<cmd>PackageInfoToggle<CR>", "Toggle the dependency versions" },
  { "<leader>Du", "<cmd>PackageInfoUpdate<CR>", "Update the dependency on this line" },
  { "<leader>Dd", "<cmd>PackageInfoDelete<CR>", "Delete the dependency on this line" },
  { "<leader>Di", "<cmd>PackageInfoInstall<CR>", "Install a new dependency" },
  { "<leader>Dp", "<cmd>PackageInfoChangeVersion<CR>", "Change the version of the dependency on this line" },
}

vim.api.nvim_create_autocmd("BufEnter", {
  group = group,
  pattern = "package.json",
  callback = function(args)
    for _, key in ipairs(KEYS) do
      vim.keymap.set("n", key[1], key[2], { buffer = args.buf, desc = key[3] })
    end
  end,
})

-- SPEC.md 8.2: the file the key opens is the one the project would load -- `<cwd>/package.json` when
-- cwd holds it, otherwise the package.json at the git root, so the key also works from a subdirectory.
local function package_json()
  local cwd = vim.fn.getcwd()
  if vim.uv.fs_stat(cwd .. "/package.json") then
    return cwd .. "/package.json"
  end
  local git = vim.system({ "git", "-C", cwd, "rev-parse", "--show-toplevel" }, { text = true }):wait()
  if git.code ~= 0 then
    return nil
  end
  local path = vim.trim(git.stdout) .. "/package.json"
  if vim.uv.fs_stat(path) then
    return path
  end
  return nil
end

-- SPEC.md 8.2: package.json opens in a float of this step's own -- a built-in window, not the plugin's:
-- 80% of `columns` by 80% of `lines`, centered in the editor, and no `border` field, so the rounded
-- 'winborder' every float inherits (2.5) is the one it draws. `q` and `<Esc>` close the window and
-- nothing else, and both maps are removed when it closes, so the file buffer keeps its own `q` (1.5).
local function open_package_json()
  local path = package_json()
  if not path then
    return vim.notify(
      "package.json float: no package.json in " .. vim.fn.getcwd() .. " or the git root",
      vim.log.levels.WARN
    )
  end
  local buf = vim.fn.bufadd(path)
  vim.fn.bufload(buf)
  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor(vim.o.lines * 0.8)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    width = width,
    height = height,
  })
  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end
  local keys = { "q", "<Esc>" }
  for _, key in ipairs(keys) do
    vim.keymap.set("n", key, close, { buffer = buf, desc = "Close the package.json float" })
  end
  vim.api.nvim_create_autocmd("WinClosed", {
    group = group,
    pattern = tostring(win),
    once = true,
    callback = function()
      for _, key in ipairs(keys) do
        pcall(vim.keymap.del, "n", key, { buffer = buf })
      end
    end,
  })
end

vim.keymap.set("n", "<leader>Dv", open_package_json, { desc = "Open package.json in a float" })
