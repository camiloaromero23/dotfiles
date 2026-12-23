-- SPEC.md 1.1: LSP helpers. 5.6's linter runner has to know whether the buffer's project configures
-- ESLint itself before it lets `eslint_d` run, and that is a fact about the filesystem rather than
-- about the runner, so it is answered once here instead of inside a plugin file.

local M = {}

-- SPEC.md 5.6: the markers are the ones ESLint reads — the flat configurations
-- `eslint.config.{js,mjs,cjs,ts}`, the legacy `.eslintrc` family, and an `eslintConfig` key in
-- `package.json`, which the function below reads — looked for in the buffer's own directory first and
-- then in every directory above it, which is how far ESLint's own lookup walks. Nothing stops the walk
-- at the repository root, because ESLint's flat configuration has no `root` flag that would stop its
-- search there.
local markers = {
  ".eslintrc",
  ".eslintrc.cjs",
  ".eslintrc.js",
  ".eslintrc.json",
  ".eslintrc.yaml",
  ".eslintrc.yml",
  "eslint.config.cjs",
  "eslint.config.js",
  "eslint.config.mjs",
  "eslint.config.ts",
}

-- SPEC.md 5.6: `package.json`'s `eslintConfig` key is an ESLint configuration too, and it is not a
-- file name, so the marker list above cannot see it.
---@param dir string
---@return boolean
local function package_json_configures_eslint(dir)
  local file = io.open(vim.fs.joinpath(dir, "package.json"), "r")
  if not file then
    return false
  end
  local contents = file:read "*a"
  file:close()
  local ok, decoded = pcall(vim.json.decode, contents)
  return ok and type(decoded) == "table" and decoded.eslintConfig ~= nil
end

-- SPEC.md 5.6: the whole question for one buffer — the marker walk above, with the `package.json` key
-- checked at every step. A buffer with no name of its own is answered from the working directory,
-- which is where ESLint's own lookup starts in that case.
---@param bufnr integer
---@return boolean
function M.project_configures_eslint(bufnr)
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
  if dir == "" or dir == "." then
    dir = vim.fn.getcwd()
  end
  while dir ~= "" do
    for _, marker in ipairs(markers) do
      if vim.uv.fs_stat(vim.fs.joinpath(dir, marker)) then
        return true
      end
    end
    if package_json_configures_eslint(dir) then
      return true
    end
    local parent = vim.fs.dirname(dir)
    if parent == dir or parent == "" then
      break
    end
    dir = parent
  end
  return false
end

return M
