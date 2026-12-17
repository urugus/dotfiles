local conf = require("rc.plugins.shared").conf

return {
  -- Yank / registers
  {
    "gbprod/yanky.nvim",
    event = "VeryLazy",
    config = conf("rc.pluginconfig.yanky"),
  },

  -- Search / filer
  {
    "kevinhwang91/nvim-hlslens",
    event = "VeryLazy",
    opts = { calm_down = true, nearest_only = true },
  },

  -- Treesitter & text objects
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = conf("rc.pluginconfig.nvim-treesitter"),
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    opts = {
      select = { lookahead = true },
      move = { set_jumps = true },
    },
  },
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = "VeryLazy",
    config = function()
      -- 最初の FileType は発火済み。ファイルを読み直さずに色を付ける。
      if vim.bo.buftype == "" and vim.bo.filetype ~= "" then
        require("rainbow-delimiters").enable(0)
      end
    end,
  },
  {
    "m-demare/hlargs.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    cmd = { "TSContextEnable" },
    opts = { enable = true, mode = "cursor" },
  },

  -- Text objects / surround
  {
    "andymass/vim-matchup",
    init = function()
      -- 標準 matchparen を無効にしていても、matchup はこのグループをクリアする。
      vim.api.nvim_create_augroup("matchparen", { clear = false })
    end,
    -- 最初のファイルでも after/ftplugin と FileType を有効にする。
    event = { "BufReadPre", "BufNewFile", "VeryLazy" },
    config = conf("rc.pluginconfig.vim-matchup"),
  },
  {
    "windwp/nvim-autopairs",
    event = "VeryLazy",
    opts = { map_cr = false },
  },
  {
    "kylechui/nvim-surround",
    event = "VeryLazy",
    opts = {},
  },
}
