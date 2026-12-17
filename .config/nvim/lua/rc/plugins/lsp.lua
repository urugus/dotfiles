local conf = require("rc.plugins.shared").conf

return {
  -- Base
  {
    "mason-org/mason.nvim",
    event = "VeryLazy",
    cmd = "Mason",
    config = conf("rc.pluginconfig.mason"),
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = conf("rc.pluginconfig.which-key"),
  },

  -- Completion (markdown のみ)
  {
    "hrsh7th/nvim-cmp",
    ft = "markdown",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    },
    config = conf("rc.pluginconfig.nvim-cmp"),
  },

  -- SKK (Japanese input)
  {
    "vim-denops/denops.vim",
    lazy = false,
  },
  {
    "vim-skk/skkeleton",
    dependencies = {
      "vim-denops/denops.vim",
      "delphinus/skkeleton_indicator.nvim",
    },
    event = { "InsertEnter", "CmdlineEnter", "TermEnter" },
    config = conf("rc.pluginconfig.skkeleton"),
  },
  {
    "delphinus/skkeleton_indicator.nvim",
    lazy = true,
    opts = { fadeOutMs = 600 },
  },

  -- LSP core
  {
    "neovim/nvim-lspconfig",
    dependencies = { "mason-org/mason.nvim" },
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("rc.lsp").setup()
    end,
  },

  -- LSP UI
  {
    "nvimdev/lspsaga.nvim",
    cmd = "Lspsaga",
    opts = {},
  },
}
