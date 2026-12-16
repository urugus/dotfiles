local conf = require("rc.plugins.shared").conf

return {
  -- Yank / registers
  {
    "gbprod/yanky.nvim",
    event = "VeryLazy",
    config = conf("rc/pluginconfig/yanky"),
  },

  -- Search / filer
  {
    "haya14busa/vim-asterisk",
    event = "VeryLazy",
    config = conf("rc/pluginconfig/vim-asterisk"),
  },
  {
    "kevinhwang91/nvim-hlslens",
    event = "VeryLazy",
    config = conf("rc/pluginconfig/nvim-hlslens"),
  },

  -- Treesitter & text objects
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = conf("rc/pluginconfig/nvim-treesitter"),
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    config = conf("rc/pluginconfig/nvim-treesitter-textobjects"),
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
    config = conf("rc/pluginconfig/treesitter-context"),
  },

  -- Text objects / surround
  {
    "andymass/vim-matchup",
    -- 最初のファイルでも after/ftplugin と FileType を有効にする。
    event = { "BufReadPre", "BufNewFile", "VeryLazy" },
    config = conf("rc/pluginconfig/vim-matchup"),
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
