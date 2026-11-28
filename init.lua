if vim.fn.has("nvim-0.11") ~= 1 then
    vim.notify("This config requires Neovim 0.11+", vim.log.levels.ERROR)
end
vim.loader.enable()
vim.g.mapleader = ','
vim.g.maplocalleader = ','
vim.g.startup_logo = true
require'00-settings'
require'01-plugins'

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

