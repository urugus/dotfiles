-- A failed assertion leaves the trailing :cquit in check-neovim.sh in charge.
local function check_errors()
  assert(vim.v.errmsg == "", vim.v.errmsg)
  local messages = vim.api.nvim_exec2("messages", { output = true }).output
  assert(not messages:match("E%d+:") and not messages:find("Error detected", 1, true), messages)
end

check_errors()
assert(vim.fn.exists(":Lazy") == 2, "lazy.nvim was not initialized")
-- Headless Neovim has no UIEnter to trigger VeryLazy.
vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })
require("lazy").load({ plugins = { "nvim-lspconfig" } })
vim.cmd("checkhealth vim.deprecated")
vim.wait(100) -- Allow scheduled notifications from plugin configs to reach Snacks.
for _, notification in ipairs(require("snacks").notifier.get_history()) do
  assert(notification.level ~= "error", notification.msg)
end
check_errors()
local report = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
assert(vim.bo.filetype == "checkhealth" and report:find("vim.deprecated", 1, true), "Missing health report")
print(report)
assert(not report:match("%f[%a]ERROR%f[%A]"), "Neovim checkhealth reported errors")
vim.cmd("qa!")
