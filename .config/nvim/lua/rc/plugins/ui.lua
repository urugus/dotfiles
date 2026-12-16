local shared = require("rc.plugins.shared")
local conf = shared.conf

return {
  -- Color scheme, fonts, animation
  {
    "Mofiqul/vscode.nvim",
    lazy = false,
    priority = 1000,
    config = conf("rc/pluginconfig/vscode"),
  },
  {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
    enabled = function()
      return not os.getenv("DISABLE_DEVICONS") or os.getenv("DISABLE_DEVICONS") == "false"
    end,
  },
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    config = conf("rc/pluginconfig/snacks"),
  },

  -- Layout / visual aids
  {
    "lukas-reineke/indent-blankline.nvim",
    event = "VeryLazy",
    config = conf("rc/pluginconfig/indent-blankline"),
  },
  {
    "RRethy/vim-illuminate",
    event = "VeryLazy",
    init = function()
      vim.g.Illuminate_delay = 300
    end,
  },
  {
    -- norcalli/nvim-colorizer.lua は未メンテで、0.13 の vim.tbl_flatten 削除で壊れる
    "catgoose/nvim-colorizer.lua",
    event = "VeryLazy",
    -- filetypes は既定で { "*" }。既定のパーサは hex と名前付き色だけなので、
    -- rgb()/hsl() などの CSS 関数と Tailwind のクラス名も拾うようにする。
    -- tailwind は boolean を渡すとエラーになるのでテーブルで指定する。
    opts = {
      parsers = {
        css = true,
        tailwind = { enable = true, lsp = { enable = true } },
      },
    },
    config = function(_, opts)
      local colorizer = require("colorizer")
      colorizer.setup(opts)
      if vim.bo.buftype == "" and vim.bo.filetype ~= "" then
        colorizer.attach_to_buffer()
      end
    end,
  },
  {
    "folke/todo-comments.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "mvllow/modes.nvim",
    event = "VeryLazy",
    config = conf("rc/pluginconfig/modes"),
  },
  { "slim-template/vim-slim", ft = "slim" },

  -- Sidebar / scroll
  {
    -- v1 / v2 (2026-11-16 に main が v2 へ切り替わる) の両方で通るよう、オプションなしで使う
    "petertriho/nvim-scrollbar",
    event = "VeryLazy",
    opts = {},
  },
  {
    "kevinhwang91/nvim-ufo",
    dependencies = {
      "kevinhwang91/promise-async",
    },
    event = { "BufReadPost", "BufNewFile" },
    config = conf("rc/pluginconfig/nvim-ufo"),
  },

  -- Window / buffers
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = conf("rc/pluginconfig/bufferline"),
  },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = conf("rc/pluginconfig/lualine"),
  },
  {
    "shortcuts/no-neck-pain.nvim",
    cmd = "NoNeckPain",
    config = conf("rc/pluginconfig/no-neck-pain"),
  },
}
