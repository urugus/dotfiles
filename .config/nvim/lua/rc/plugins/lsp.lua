local conf = require("rc.plugins.shared").conf

return {
  -- Base
  {
    "mason-org/mason.nvim",
    event = "VeryLazy",
    build = ":MasonUpdate",
    config = conf("rc/pluginconfig/mason"),
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = conf("rc/pluginconfig/which-key"),
  },

  -- Completion (markdown のみ)
  {
    "hrsh7th/nvim-cmp",
    ft = "markdown",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "rinx/cmp-skkeleton",
    },
    config = conf("rc/pluginconfig/nvim-cmp"),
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
      "urugus/skkeleton-snacks",
      "delphinus/skkeleton_indicator.nvim",
    },
    event = { "InsertEnter", "CmdlineEnter", "TermEnter" },
    config = conf("rc/pluginconfig/skkeleton"),
  },
  { "urugus/skkeleton-snacks", lazy = true },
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
    config = conf("rc/lsp"),
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "neovim/nvim-lspconfig" },
    cmd = { "LspInstall", "LspUninstall" },
    opts = function()
      return {
        ensure_installed = require("rc.lsp.servers").ensure_installed,
        automatic_enable = false,
      }
    end,
  },

  -- LSP UI
  {
    "nvimdev/lspsaga.nvim",
    cmd = "Lspsaga",
    config = conf("rc/pluginconfig/lspsaga"),
  },
  {
    "j-hui/fidget.nvim",
    event = "LspAttach",
    config = conf("rc/pluginconfig/fidget"),
  },
}
