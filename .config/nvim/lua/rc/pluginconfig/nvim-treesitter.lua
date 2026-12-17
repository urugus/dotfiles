local ts = require("nvim-treesitter")
ts.setup({})

-- Install parsers (async, no-op if already installed)
local parsers = {
  "astro",
  "bash",
  "css",
  "html",
  "lua",
  "markdown",
  "python",
  "ruby",
  "tsx",
  "typescript",
}

local installed = ts.get_installed("parsers")
local missing = vim.tbl_filter(function(p)
  return not vim.tbl_contains(installed, p)
end, parsers)

if #missing > 0 and not vim.env.CI then
  -- install() は queries だけ残った言語も導入済みと判定する。
  ts.install(missing, { force = true })
end

-- Enable treesitter highlighting via Neovim built-in API
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter-highlight", { clear = true }),
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      -- Disable legacy regex highlighting when treesitter is active
      vim.bo[args.buf].syntax = ""
    end
  end,
})
