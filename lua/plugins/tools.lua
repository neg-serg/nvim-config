-- Tool plugins: log-highlight, neopyter
return {
  -- │ █▓▒░ fei6409/log-highlight.nvim                                               │
  {
    "fei6409/log-highlight.nvim",
    event = "BufRead *.log",
    opts = {},
  },

  -- │ █▓▒░ SUSTech-data/neopyter                                                   │
  {
    "SUSTech-data/neopyter",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "AbaoFromCUG/websocket.nvim",
    },
    ft = { "python", "markdown" },
    -- neopyter's async layer calls the private `vim._async` module removed in
    -- 0.13 (SUSTech-data/neopyter#62). Register a lazy preload instead of
    -- requiring `vim.async` and probing `vim._async` at startup, which scans
    -- all lazy plugin paths on every launch. Inert on 0.12.
    init = function()
      if vim.fn.has("nvim-0.13") == 1 then
        package.preload["vim._async"] = function()
          local async = require("vim.async")
          return {
            -- `vim._async.run(fn, on_finish)`: completion moved to the task.
            run = function(func, on_finish)
              local task = async.run(func)
              if on_finish then
                task:on_complete(on_finish)
              end
            end,
            -- Same `(argc, func, ...)` call shape and unchanged callback results.
            await = async.await,
          }
        end
      end
    end,
    opts = {
      mode = "direct",
      remote_address = "127.0.0.1:9001",
      file_pattern = { "*.ju.*", "*.ipynb" },
      on_attach = function(bufnr)
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { desc = desc, buffer = bufnr })
        end
        map("n", "<C-Enter>", "<cmd>Neopyter execute notebook:run-cell<cr>", "Run cell")
        map("n", "<S-Enter>", "<cmd>Neopyter execute notebook:run-cell-and-select-next<cr>", "Run cell and select next")
        map("n", "<space>X", "<cmd>Neopyter execute notebook:run-all-above<cr>", "Run all above")
      end,
    },
  },
}
