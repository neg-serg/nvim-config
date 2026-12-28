if vim.fn.has("nvim-0.11") ~= 1 then
    vim.notify("This config requires Neovim 0.11+", vim.log.levels.ERROR)
end
vim.loader.enable()
vim.g.mapleader = ','
vim.g.maplocalleader = ','
vim.g.startup_logo = true
require'00-settings'

-- For bare interactive TUI launches, paint cached neg colors immediately and run
-- lazy.setup on the next loop tick (after the window is up). File args, -c/+ commands
-- and headless runs keep eager setup so startup events see all lazy handlers.
local defer_bare_tui = (#vim.api.nvim_list_uis() > 0) and (vim.fn.argc(-1) == 0)
if defer_bare_tui then
  for _, arg in ipairs(vim.v.argv) do
    if arg == '-c' or arg:sub(1, 1) == '+' then
      defer_bare_tui = false
      break
    end
  end
end
if defer_bare_tui then
  for name, spec in pairs(require'neg_boot_hl') do vim.api.nvim_set_hl(0, name, spec) end
  vim.g.colors_name = 'neg'
  -- lazy's own UIEnter stats hook is only registered by lazy.setup (next tick), so
  -- record real process CPU time for first-frame readiness here via its own API.
  local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
  local old_pp = package.path
  package.path = lazypath .. '/lua/?.lua;' .. lazypath .. '/lua/?/init.lua;' .. old_pp
  require('lazy.stats').on_ui_enter()
  package.path = old_pp
  vim.schedule(function() require'01-plugins' end)
else
  require'01-plugins'
end

-- Project-local settings: a repository can ship .nvim.lua next to its .git.
-- vim.secure.read() asks before trusting a file and remembers the answer by
-- content hash, so a freshly cloned tree cannot execute code silently.
do
    local local_cfg = vim.fn.findfile('.nvim.lua', '.;')
    if local_cfg ~= '' then
        local path = vim.fs.normalize(vim.fn.fnamemodify(local_cfg, ':p'))
        local contents = vim.secure.read(path)
        if contents then
            vim.g.project_dir = vim.fs.dirname(path)
            local chunk, err = loadstring(contents, path)
            if chunk then
                local ok, run_err = pcall(chunk)
                if not ok then
                    vim.notify('project settings failed: ' .. tostring(run_err), vim.log.levels.ERROR)
                end
            else
                vim.notify('project settings do not parse: ' .. tostring(err), vim.log.levels.ERROR)
            end
        end
    end
end

-- Defer all non-critical modules to after first screen render
vim.api.nvim_create_autocmd('User', {
  pattern = 'VeryLazy', once = true,
  callback = function()
    require'02-bindings'
    require'04-aucmds'
    require'08-cmds'
    require'14-abbr'
    require'62-sort-operator'
    require'lusty'
  end,
})

