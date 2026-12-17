local conf = require("rc.plugins.shared").conf

return {
  -- Data display / utilities
  {
    "hat0uma/csvview.nvim",
    ft = { "csv" },
    opts = {},
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    cmd = { "RenderMarkdown" },
    opts = {
      file_types = { "markdown" },
      completions = {
        lsp = { enabled = true },
      },
    },
    ft = { "markdown" },
  },
  {
    "HakonHarnes/img-clip.nvim",
    event = "VeryLazy",
    config = conf("rc.pluginconfig.img-clip"),
  },

  -- Git / VCS
  {
    "NeogitOrg/neogit",
    cmd = { "Neogit", "NeogitCommit", "NeogitLogCurrent", "NeogitResetState" },
    event = "SessionLoadPre", -- Neogit の SessionLoadPost を復元前に登録する
    config = conf("rc.pluginconfig.neogit"),
  },
  {
    "sindrets/diffview.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewFileHistory",
      "DiffviewClose",
      "DiffviewFocusFiles",
      "DiffviewToggleFiles",
      "DiffviewRefresh",
      "DiffviewLog",
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = "VeryLazy",
    config = conf("rc.pluginconfig.gitsigns"),
  },

  -- Lua library (lazy loaded by dependents)
  { "nvim-lua/plenary.nvim", lazy = true },

  -- Terminal
  {
    "akinsho/toggleterm.nvim",
    cmd = "ToggleTerm",
    config = conf("rc.pluginconfig.toggleterm"),
  },

  -- GitHub / collaboration
  {
    "pwntester/octo.nvim",
    dependencies = { "folke/snacks.nvim" },
    cmd = "Octo",
    opts = { picker = "snacks" },
  },

  -- GUI / media
  {
    "3rd/image.nvim",
    build = false,
    ft = { "markdown", "norg", "org", "text" },
    opts = {
      processor = "magick_cli",
      -- 信頼できない Markdown を開いただけで外部 URL へ取りに行かないようにする
      integrations = {
        markdown = { download_remote_images = false },
        neorg = { download_remote_images = false },
      },
    },
  },
  {
    "brianhuster/live-preview.nvim",
    cmd = "LivePreview",
    dependencies = { "folke/snacks.nvim" },
  },
}
