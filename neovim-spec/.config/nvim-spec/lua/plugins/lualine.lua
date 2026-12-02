-- SPEC.md 2.3: one global lualine bar over `laststatus` 3, hidden on the starter page.
-- Section layout, component choices and colours reproduce the reference config in ~/.config/nvim,
-- rebuilt on plain lualine and built-in Neovim: no LazyVim helpers, no Snacks utilities, no noice.
-- vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/nvim-lualine/lualine.nvim" } }

local icons = require "config.user.icons"
local utils = require "lualine.utils.utils"

-- An existing highlight's foreground: the built-in stand-in for Snacks.util.color in the reference.
---@param name string
---@return string|nil
local function hl(name)
  local fg = vim.api.nvim_get_hl(0, { name = name, link = false }).fg
  return fg and string.format("#%06x", fg) or nil
end

-- Catppuccin mocha for the coloured block (2.3). plugins/ui.lua loads the colorscheme after this
-- file and lualine draws before that, so the palette is read on the first draw that has the
-- colorscheme applied; the hex pair is the reference's own fallback when it never is.
local mocha
local function palette()
  if mocha == nil and (vim.g.colors_name or ""):find("catppuccin", 1, true) then
    local palettes_ok, palettes = pcall(require, "catppuccin.palettes")
    local palette_ok, mocha_palette = false, nil
    if palettes_ok then
      palette_ok, mocha_palette = pcall(palettes.get_palette, "mocha")
    end
    mocha = palette_ok and mocha_palette or nil
  end
  return mocha
end

--- One piece of statusline text, drawn with an existing highlight group.
---@param component table
---@param text string
---@param hl_group string|nil
---@return string
local function format_hl(component, text, hl_group)
  text = text:gsub("%%", "%%%%")
  if not hl_group or hl_group == "" then
    return text
  end
  component.hl_cache = component.hl_cache or {}
  if not component.hl_cache[hl_group] then
    local bold = utils.extract_highlight_colors(hl_group, "bold") and "bold" or nil
    local color = { fg = utils.extract_highlight_colors(hl_group, "fg"), gui = bold }
    component.hl_cache[hl_group] = component:create_hl(color, "SPEC_" .. hl_group)
  end
  return component:format_hl(component.hl_cache[hl_group]) .. text .. component:get_default_hl()
end

-- Paths enter the reference already realpathed and normalized (LazyVim.root.realpath, util/root.lua:77-82).
---@param path string|nil
---@return string|nil
local function realpath(path)
  if path == nil or path == "" then
    return nil
  end
  return vim.fs.normalize(vim.uv.fs_realpath(path) or path)
end

-- The reference's project root, LazyVim.root.get(): the nearest ancestor of the buffer holding one of
-- LazyVim's default markers `{ ".git", "lua" }` (util/root.lua:18), else the working directory. It tries
-- its `lsp` spec before those markers; that one is not ported, since it reads the workspaces and
-- root_dirs of attached clients.
---@return string
local function project_root()
  local path = realpath(vim.api.nvim_buf_get_name(0))
  local marker = path
    and vim.fs.find(function(name)
      return name == ".git" or name == "lua"
    end, { path = path, upward = true, limit = 1 })[1]
  local dir = marker and vim.fs.dirname(marker) or vim.uv.cwd()
  return realpath(dir) or vim.fs.normalize(dir)
end

-- The reference's pretty_path (util/lualine.lua:82-148): relative to the working directory when the
-- buffer is under it, else to the project root; over three segments it keeps the first, an ellipsis and
-- the last two; the filename is bold, or MatchParen while the buffer is modified, and a lock follows a
-- read-only buffer.
local function pretty_path()
  return function(component)
    local path = realpath(vim.fn.expand "%:p")
    if not path then
      return ""
    end

    local cwd = realpath(vim.uv.cwd())
    local root = project_root()
    if cwd and path:find(cwd, 1, true) == 1 then
      path = path:sub(#cwd + 2)
    elseif path:find(root, 1, true) == 1 then
      path = path:sub(#root + 2)
    end

    local sep = package.config:sub(1, 1)
    local parts = vim.split(path, "[/\\]")
    if #parts > 3 then
      parts = { parts[1], icons.ui.Ellipsis, parts[#parts - 1], parts[#parts] }
    end

    local filename = table.remove(parts)
    local dir = ""
    if #parts > 0 then
      dir = table.concat(parts, sep) .. sep
    end
    -- util/lualine.lua:89: pretty_path's own readonly icon, not icons.ui.Lock.
    local readonly = vim.bo.readonly and (" \u{F033E} ") or ""
    return format_hl(component, dir, "")
      .. format_hl(component, filename, vim.bo.modified and "MatchParen" or "Bold")
      .. (readonly ~= "" and format_hl(component, readonly, "MatchParen") or "")
  end
end

-- The reference's command-state slot is noice's status.command, which shows Neovim's own
-- pending-command text: a count plus keys, "12j" or "3dd". Neovim keeps that text to itself (no Lua
-- API, 'showcmd' never holds a bare count, and %S reads empty for one), so it is rebuilt from the keys:
-- a count, an operator or a prefix key leaves the command pending, the finished command stays in the
-- bar for `action_ttl`, and <Esc> drops it at once. Every decision is made inside the key callback, so
-- a burst of keys that arrives in one read is still parsed key by key.
local action_ttl = 2000
-- Keys that wait for the rest of the command.
local prefix_keys = {
  g = true,
  z = true,
  Z = true,
  q = true,
  m = true,
  ["["] = true,
  ["]"] = true,
  ['"'] = true,
  ["'"] = true,
  ["`"] = true,
}
-- Keys that take a motion or an object after them.
local operator_keys = { d = true, y = true, c = true, ["<"] = true, [">"] = true, ["="] = true, ["!"] = true }
-- Keys a g or z prefix turns into an operator; any other key after a prefix completes its command.
local prefixed_operators = { ["~"] = true, u = true, U = true, q = true, w = true, ["@"] = true, f = true, F = true }
local cmdline_keys = { [":"] = true, ["/"] = true, ["?"] = true }

-- `expect` is what the next key completes: "count" digits, "operator" its motion, "prefix" its
-- second key, "operator_count" a count for a pending operator.
local action = { live = "", shown = "", expect = nil }
local action_timer = vim.uv.new_timer()

local function show_action()
  require("lualine").refresh { scope = "window", place = { "statusline" } }
end

local function reset_action()
  action.live = ""
  action.expect = nil
end

local function clear_action()
  action.shown = ""
  show_action()
end

local function finish_action()
  action.shown = action.live
  reset_action()
  show_action()
  action_timer:stop()
  action_timer:start(action_ttl, 0, vim.schedule_wrap(clear_action))
end

--- Whether the key keeps the command it was typed into pending, and what the next key completes.
---@param key string
---@return boolean, string|nil
local function command_state(key)
  local expect = action.expect
  if key:match "^%d$" then
    -- A count starts at 1-9; a lone 0 is the line-start motion.
    if expect == nil and key == "0" then
      return false, nil
    end
    return true, expect == "operator" and "operator_count" or "count"
  end
  if expect == "operator" then
    -- The motion, object or second operator completes the command.
    return false, nil
  end
  if expect == "prefix" then
    return prefixed_operators[key] == true, prefixed_operators[key] and "operator" or nil
  end
  if expect == "count" or expect == "operator_count" then
    if operator_keys[key] then
      return true, "operator"
    end
    return prefix_keys[key] == true, prefix_keys[key] and "prefix" or nil
  end
  if operator_keys[key] then
    return true, "operator"
  end
  return prefix_keys[key] == true, prefix_keys[key] and "prefix" or nil
end

---@param key string
---@param from string mode the key was read in
local function track_action(key, from)
  if key == "\27" then
    reset_action()
    clear_action()
    return
  end
  if from:sub(1, 1) ~= "n" then
    return
  end
  if cmdline_keys[key] then
    -- A cmdline owns the keys that follow it; the bar shows no normal-mode command for it.
    reset_action()
    clear_action()
    return
  end
  action.live = action.live .. key
  local pending, expect = command_state(key)
  action.expect = expect
  if not pending then
    finish_action()
    return
  end
  action.shown = action.live
  show_action()
end

-- The segment reports the command as Neovim runs it, so a remap shows the mapped keys.
vim.on_key(function(key)
  track_action(key, vim.api.nvim_get_mode().mode)
end)

-- The project root as LazyVim.lualine.root_dir renders it: the glyph and a trailing space
-- (util/lualine.lua:158) behind another space (util/lualine.lua:186), and hidden while the root is the
-- working directory, which is that component's default `cwd = false` (util/lualine.lua:154,171).
local function root_dir()
  return {
    function()
      return "\u{F126D}" .. "  " .. vim.fs.basename(project_root())
    end,
    cond = function()
      return project_root() ~= realpath(vim.uv.cwd())
    end,
    color = function()
      return { fg = hl "Special" }
    end,
  }
end

require("lualine").setup {
  options = {
    -- 2.3: one global bar, which is what `laststatus` 3 (1.2) shows.
    globalstatus = vim.o.laststatus == 3,
    icons_enabled = true,
    -- auto resolves from the active colorscheme: catppuccin mocha once ui.lua applies it, and
    -- whatever is active when the plugin is absent.
    theme = "auto",
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    -- SPEC 2.3, hidden on the starter page: that page is snacks' dashboard, which lands in its own
    -- step, and `snacks_dashboard` is the filetype only that module sets. Until it exists no buffer
    -- matches, so the bar shows on all of them. lualine takes filetypes here; a live module check
    -- would need a FileType autocmd, and 1.5 keeps the config to its single autocmd group.
    -- The flat list is the reference's form: lualine copies it into both statusline and winbar.
    disabled_filetypes = { "alpha", "neo-tree", "NvimTree", "Outline", "snacks_dashboard" },
    always_divide_middle = true,
  },
  sections = {
    -- The reference spends lualine_a on a blank mode block: one space, no padding, no colour.
    lualine_a = {
      {
        function() return " " end,
        padding = { left = 0, right = 0 },
        color = {},
      },
    },
    lualine_b = {},
    lualine_c = {
      { "branch", icon = " " .. icons.git.Branch, color = { gui = "bold" } },
      root_dir(),
      {
        "diagnostics",
        sources = { "nvim_diagnostic" },
        symbols = {
          -- error/warn are the reference's glyphs, byte for byte; the vocabulary names them.
          error = icons.diagnostics.BoldError .. " ",
          warn = icons.diagnostics.BoldWarning .. " ",
          -- The reference's info glyph has no name in the icon vocabulary (BoldInformation is a
          -- different glyph), so the reference's own glyph is used here.
          info = "\u{F06A}" .. " ",
          hint = icons.diagnostics.Hint .. " ",
        },
      },
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      { pretty_path(), separator = icons.ui.ChevronRight },
    },
    lualine_x = {
      -- Recording state: the register being recorded, nothing while idle.
      {
        function()
          local register = vim.fn.reg_recording()
          return register ~= "" and (icons.ui.Circle .. " @" .. register) or ""
        end,
        cond = function() return vim.fn.reg_recording() ~= "" end,
        color = function() return { fg = hl "DiagnosticError" } end,
      },
      -- The last normal-mode command, count and keys, in the reference's command-state slot.
      {
        function() return utils.stl_escape(action.shown) end,
        cond = function() return action.shown ~= "" end,
        color = function() return { fg = hl "Statement" } end,
      },
      -- dap session status (5.8 adds dap): nothing when dap is absent or no session exists.
      {
        function()
          local dap_ok, dap = pcall(require, "dap")
          if not dap_ok then
            return ""
          end
          local status = dap.status()
          return status ~= "" and (icons.diagnostics.Debug .. " " .. status) or ""
        end,
        cond = function()
          local dap_ok, dap = pcall(require, "dap")
          return dap_ok and dap.status() ~= ""
        end,
        color = function() return { fg = hl "Debug" } end,
      },
      { "location", padding = { left = 0, right = 1 } },
    },
    lualine_y = {},
    lualine_z = {
      -- percent/lines on a coloured block, on the catppuccin palette when it is there.
      {
        "progress",
        fmt = function() return "%P/%L" end,
        color = function()
          local mocha_palette = palette()
          return {
            bg = mocha_palette and mocha_palette.blue or "#ADD8E6",
            fg = mocha_palette and mocha_palette.surface0 or "#505050",
            gui = "bold",
          }
        end,
      },
    },
  },
}
