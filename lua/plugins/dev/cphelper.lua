-- ┌───────────────────────────────────────────────────────────────────────────────────┐
-- │ █▓▒░ p00f/cphelper.nvim                                                           │
-- └───────────────────────────────────────────────────────────────────────────────────┘
return {
    'p00f/cphelper.nvim',
    cmd = { 'Cph', 'CphReceive', 'CphStop', 'CphTest', 'CphRetest', 'CphEdit', 'CphDelete' },
    init = function()
        vim.g['cph#dir'] = vim.fn.expand('~/contests')
        vim.g['cph#lang'] = 'cpp'
        vim.g['cph#timeout'] = 2000
        vim.g['cph#border'] = 'rounded'
    end,
}
