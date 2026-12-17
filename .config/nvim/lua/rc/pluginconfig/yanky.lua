local clipboard = vim.o.clipboard
vim.o.clipboard = ""

require("yanky").setup({
  ring = {
    filter = function(_, context)
      -- 遅延ロード時に直前のレジスタを履歴へ取り込まない。
      return context.source ~= "init" and not vim.b.sensitive
    end,
    sync_with_numbered_registers = false,
  },
  system_clipboard = {
    sync_with_ring = false,
  },
})

vim.o.clipboard = clipboard

-- キーマップ (p / P / gp / gP / y) は rc/keymaps/plugins.lua にある
