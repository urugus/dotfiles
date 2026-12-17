local diagnostic = require("rc.lsp.diagnostic")
local attach = require("rc.lsp.attach")
local servers = require("rc.lsp.servers")

local M = {}

local function truncate_large_lsp_log()
  local max_size = 10 * 1024 * 1024
  local log_path = vim.lsp.log.get_filename()
  local stat = vim.uv.fs_stat(log_path)

  if stat and stat.size > max_size then
    vim.fn.writefile({}, log_path)
  end
end

function M.setup()
  vim.lsp.log.set_level(vim.lsp.log.levels.ERROR)
  truncate_large_lsp_log()
  diagnostic.setup()
  attach.setup_autocmd()
  servers.setup()
end

return M
