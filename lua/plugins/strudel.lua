-- Strudel live coding: the browser engine (strudel.cc) plays the audio while
-- Neovim stays the editor. strudel.nvim keeps one *.str buffer in two-way sync
-- with Strudel's own code editor and exposes :StrudelToggle / :StrudelUpdate.
-- It sits next to supercollider.lua as another live-coding engine.
--
-- Lazy on *.str/*.std reads and :Strudel* commands. Loading on BufReadPre
-- (before BufRead) keeps setup()'s filetype and mapping autocmds in time, so
-- lazy loading does not hit the upstream filetype breakage (gruvw/strudel.nvim#5).
--
-- The build installs puppeteer into the plugin dir. Its bundled Chromium
-- download is skipped — the Nix store browser cannot be patched by npm — and
-- puppeteer drives the system Vivaldi instead (Chromium-based, on demand in the
-- profile). node/npm come from hosts/trantor/default.nix.
return {
  'gruvw/strudel.nvim',
  event = { 'BufReadPre *.str', 'BufNewFile *.str', 'BufReadPre *.std', 'BufNewFile *.std' },
  cmd = { 'StrudelExecute', 'StrudelLaunch', 'StrudelQuit', 'StrudelSetBuffer', 'StrudelStop', 'StrudelToggle', 'StrudelUpdate' },
  build = 'PUPPETEER_SKIP_DOWNLOAD=1 npm ci',
  config = function()
    local strudel = require('strudel')
    local vivaldi = vim.fn.exepath('vivaldi')
    strudel.setup({
      -- Omitted when Vivaldi is not on PATH: the option defaults to nil and
      -- puppeteer would then look for its own (never downloaded) browser.
      browser_exec_path = vivaldi ~= '' and vivaldi or nil,
    })

    -- Buffer-local live-coding maps: <leader>s* is the engine prefix,
    -- and <M-CR> evaluates the current buffer.
    vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
      pattern = { '*.str', '*.std' },
      callback = function(ev)
        local set = function(lhs, rhs, desc)
          vim.keymap.set('n', lhs, rhs, { buffer = ev.buf, desc = desc })
        end
        set('<M-CR>', strudel.update, 'Strudel: update (evaluate)')
        set('<leader>sl', strudel.launch, 'Strudel: launch')
        set('<leader>sq', strudel.quit, 'Strudel: quit')
        set('<leader>st', strudel.toggle, 'Strudel: toggle play/stop')
        set('<leader>su', strudel.update, 'Strudel: update (evaluate)')
        set('<leader>sS', strudel.stop, 'Strudel: stop playback')
      end,
    })
  end,
}
