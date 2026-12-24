-- SPEC.md 6.5: <leader>gy copies a GitHub URL for the current line, or for the visual selection as a
-- ranged link. It installs no plugin -- the URL is the repository's own remote plus the commit HEAD
-- points at -- so this file holds the helper and the key, and 1.1 lists `utils` for exactly that.

-- One synchronous git call at `dir`. Returns the trimmed stdout, or nil when git exits non-zero, so
-- every caller below reads a refusal as nil instead of parsing a message.
local function git(dir, args)
  local cmd = vim.list_extend({ "git", "-C", dir }, args)
  local out = vim.system(cmd, { text = true }):wait()
  if out.code ~= 0 then
    return nil
  end
  return vim.trim(out.stdout or "")
end

-- The https address GitHub serves for `remote`, or nil when it is not a GitHub remote. All three
-- spellings a clone produces are accepted: `https://github.com/owner/name.git`,
-- `git@github.com:owner/name.git` and `ssh://git@github.com/owner/name.git`.
local function github_base(remote)
  local host, path = remote:match "^%a[%w+.-]*://([^/]+)/(.+)$"
  if not host then
    host, path = remote:match "^[^@/]+@([^:/]+):(.+)$"
  end
  if not host then
    return nil
  end
  host = (host:gsub("^.*@", "")):lower()
  if host ~= "github.com" then
    return nil
  end
  path = path:gsub("%.git$", ""):gsub("/+$", "")
  if path == "" then
    return nil
  end
  return "https://github.com/" .. path
end

-- The line the link points at, and the last line of the range when there is one. A visual-mode
-- callback runs while the selection is still active, so `v` and `.` are its two ends, in either
-- direction; a selection of a single line is the same link as that line, so it carries no range.
local function line_range(visual)
  if not visual then
    return vim.fn.line ".", nil
  end
  local first = math.min(vim.fn.line "v", vim.fn.line ".")
  local last = math.max(vim.fn.line "v", vim.fn.line ".")
  if last > first then
    return first, last
  end
  return first, nil
end

local function refuse(reason)
  vim.notify("GitHub URL: " .. reason, vim.log.levels.WARN)
end

-- SPEC.md 6.5: owner and repository come from the remote, never from this file; the commit is the one
-- HEAD names, so the link keeps pointing at the code it was copied from. Each refusal copies nothing:
-- a URL built from a missing remote, commit or path would be a broken one.
local function copy_github_url(visual)
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return refuse "this buffer has no file"
  end
  local path = vim.fn.fnamemodify(file, ":p")
  local dir = vim.fn.fnamemodify(path, ":h")
  local root = git(dir, { "rev-parse", "--show-toplevel" })
  local prefix = root and git(dir, { "rev-parse", "--show-prefix" })
  if not prefix then
    return refuse(vim.fn.fnamemodify(path, ":~:.") .. " is not inside a git repository")
  end
  local rel = prefix .. vim.fn.fnamemodify(path, ":t")
  local remote = git(root, { "remote", "get-url", "origin" })
  if not remote then
    return refuse "the repository has no origin remote"
  end
  local base = github_base(remote)
  if not base then
    return refuse("origin is not a GitHub remote: " .. remote)
  end
  if not git(root, { "ls-files", "--error-unmatch", "--", rel }) then
    return refuse(rel .. " is untracked, so it has no commit to link to")
  end
  local sha = git(root, { "rev-parse", "--verify", "HEAD" })
  if not sha then
    return refuse "the repository has no commit to link to"
  end
  local first, last = line_range(visual)
  local url = base .. "/blob/" .. sha .. "/" .. rel .. "#L" .. first
  if last then
    url = url .. "-L" .. last
  end
  vim.fn.setreg("+", url)
  vim.notify("Copied GitHub URL to clipboard: " .. url, vim.log.levels.INFO)
end

vim.keymap.set("n", "<leader>gy", function()
  copy_github_url(false)
end, { desc = "Copy a GitHub URL for the line" })

vim.keymap.set("x", "<leader>gy", function()
  copy_github_url(true)
end, { desc = "Copy a GitHub URL for the selection" })

-- SPEC.md 8.1: the path relative to cwd. The rule is plenary's `Path:make_relative`, reimplemented on
-- built-ins because this config carries plenary only as a snacks dependency: a literal prefix strip,
-- so an absolute path that starts with cwd plus a separator loses that prefix, a file in a
-- subdirectory keeps its directory components, a file whose directory is cwd is its bare name, and a
-- file outside cwd has no prefix to lose -- its absolute path is copied, because no relative spelling
-- reaches it without walking upwards. Neovim stores the buffer name resolved the way the cwd is, so a
-- file reached through a symlink still strips.
local function relative_to_cwd(file)
  local cwd = vim.fn.getcwd()
  if file == cwd then
    return "."
  end
  local prefix = cwd:sub(-1) == "/" and cwd or cwd .. "/"
  if file:sub(1, #prefix) == prefix then
    return file:sub(#prefix + 1)
  end
  return file
end

-- SPEC.md 8.1 and 8.2: every key of the two steps copies the buffer's own file, so they share these
-- two pieces. An unnamed buffer has no path to copy, so a key notifies and copies nothing instead of
-- wiping the clipboard with an empty string; a key that does copy sets `+` and notifies what it
-- copied, the shape 6.5 uses.
local function buffer_path(label)
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    vim.notify(label .. ": this buffer has no file", vim.log.levels.WARN)
    return nil
  end
  return vim.fn.fnamemodify(file, ":p")
end

local function copy_to_clipboard(message, value)
  vim.fn.setreg("+", value)
  vim.notify(message, vim.log.levels.INFO)
end

vim.keymap.set("n", "<leader>yf", function()
  local path = buffer_path "Relative path"
  if not path then
    return
  end
  local rel = relative_to_cwd(path)
  copy_to_clipboard("Copied relative path to clipboard: " .. rel, rel)
end, { desc = "Copy relative file path to clipboard" })

-- SPEC.md 8.2: <leader>yl and <leader>yL are 8.1's path with the `#L<line>` suffix 6.5's links use --
-- the relative spelling and the absolute one, each pointing at the cursor's line, so the prompt names
-- one line of the file instead of the whole file. `y` is 8.1's copy key, `l` is the line, and the case
-- of that `l` is which of the two spellings it carries: lowercase relative, uppercase absolute.
vim.keymap.set("n", "<leader>yl", function()
  local path = buffer_path "Relative path with line"
  if not path then
    return
  end
  local value = relative_to_cwd(path) .. "#L" .. vim.fn.line "."
  copy_to_clipboard("Copied relative path with line to clipboard: " .. value, value)
end, { desc = "Copy relative file path with line to clipboard" })

vim.keymap.set("n", "<leader>yL", function()
  local path = buffer_path "Absolute path with line"
  if not path then
    return
  end
  local value = path .. "#L" .. vim.fn.line "."
  copy_to_clipboard("Copied absolute path with line to clipboard: " .. value, value)
end, { desc = "Copy absolute file path with line to clipboard" })

-- SPEC.md 8.2: the visual key copies the selection as one Markdown block an agent reads as a file
-- excerpt -- a `path:line` header, then a fence opened with the buffer's own filetype and the selected
-- lines verbatim. The header is 6.5's rule for a range: one line is `<line>`, more is `<first>-<last>`.
-- The body is whole lines, so a blockwise selection copies the lines it touches, not the rectangle.
vim.keymap.set("x", "<leader>yv", function()
  local path = buffer_path "Markdown block"
  if not path then
    return
  end
  local first, last = line_range(true)
  local header = relative_to_cwd(path) .. ":" .. first .. (last and ("-" .. last) or "")
  local block = { header, "```" .. vim.bo.filetype }
  vim.list_extend(block, vim.api.nvim_buf_get_lines(0, first - 1, last or first, false))
  block[#block + 1] = "```"
  local value = table.concat(block, "\n")
  copy_to_clipboard("Copied Markdown code block to clipboard: " .. header, value)
end, { desc = "Copy the selection as a Markdown code block" })
