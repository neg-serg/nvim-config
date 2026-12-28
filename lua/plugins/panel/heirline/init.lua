return {
  'rebelot/heirline.nvim',
  -- VeryLazy fallback: deferred bare-TUI lazy.setup runs after UIEnter has already fired.
  event = { 'UIEnter', 'VeryLazy' },
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    require('plugins.panel.heirline.config')()
  end,
}
