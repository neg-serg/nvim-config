-- Minimal reader for the Lusty theme TOML (lua/lusty/theme.toml).
-- The file uses only simple `key = value` lines under [lusty.profile] and
-- [lusty.colors], so a plain line parser is enough (no TOML dependency).
--
-- The Rust front-end reads the same two sections (src/tui.rs) and dumps the
-- resolved values through `lusty --theme-map`. A new key must be added to both
-- readers and to the defaults below, which mirror theme.toml so a missing file
-- still renders with the same neg.nvim-derived palette.

local M = {}

local DEFAULTS = {
  profile = {
    prompt = '❯  ',
    pointer = '▶',
    marker = '✓',
    footer_underline = true,
  },
  colors = {
    bg = '#000000',
    fg = '#6c7e96',
    fg_current = '#d1e5ff',
    hl = '#7095b0',
    hl_current = '#a5c1e6',
    border = '#233b58',
    separator = '#1c334e',
    info = '#607794',
    input = '#d1e5ff',
    prompt = '#367cb0',
    pointer = '#4779b3',
    marker = '#007a66',
    footer = '#7387a1',
    preview_fg = '#6e879f',
  },
}

local function parse()
  local out = { profile = {}, colors = {} }
  -- LUSTY_THEME overrides the file in both readers, so diagnostics and tests
  -- can point the Neovim and Rust front-ends at one fixture.
  local path = os.getenv('LUSTY_THEME')
  if not path or path == '' then
    path = vim.fn.stdpath('config') .. '/lua/lusty/theme.toml'
  end
  local ok, data = pcall(vim.fn.readfile, path)
  if not ok or not data then
    return out
  end
  local sec = nil
  for _, raw in ipairs(data) do
    local line = raw:gsub('%s+$', '')
    if line:match('^%[') then
      sec = line:match('^%[([^]]+)%]')
    elseif sec == 'lusty.profile' or sec == 'lusty.colors' then
      -- %w does not cover '_': the colour roles (fg_current, hl_current,
      -- preview_fg) and footer_underline all carry one.
      local key, val = line:match('^%s*([%w_]+)%s*=%s*(.+)$')
      if key then
        local target = out[sec == 'lusty.profile' and 'profile' or 'colors']
        local quoted = val:match('^%s*"(.*)"%s*$')
        if quoted ~= nil then
          target[key] = quoted
        elseif val:gsub('%s', '') == 'true' then
          target[key] = true
        elseif val:gsub('%s', '') == 'false' then
          target[key] = false
        end
      end
    end
  end
  return out
end

local cache = nil

--- Resolved theme: the parsed sections merged over the built-in defaults.
function M.get()
  if cache then
    return cache
  end
  local parsed = parse()
  cache = { profile = {}, colors = {} }
  for sec, defaults in pairs(DEFAULTS) do
    for key, fallback in pairs(defaults) do
      local value = parsed[sec][key]
      -- `and/or` would turn a parsed `false` back into the fallback: test
      -- for nil explicitly.
      if value ~= nil then
        cache[sec][key] = value
      else
        cache[sec][key] = fallback
      end
    end
  end
  return cache
end

function M.profile()
  return M.get().profile
end

function M.colors()
  return M.get().colors
end

return M
