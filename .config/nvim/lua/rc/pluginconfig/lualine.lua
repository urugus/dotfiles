local lualine = require("lualine")

local git_sections = {
  lualine_a = { "mode" },
  lualine_b = { { "filetype", icon_only = true }, { "filename", path = 1 } },
  lualine_c = {},
  lualine_x = { "diagnostics" },
  lualine_y = { "branch", "diff" },
  lualine_z = { "location" },
}

local file_sections = {
  lualine_a = { "mode" },
  lualine_b = { "" },
  lualine_c = { { "filetype", icon_only = true }, { "filename", path = 1 } },
  lualine_x = { "encoding", "fileformat", "filetype" },
  lualine_y = { "filesize", "progress" },
  lualine_z = { "location" },
}

-- キーマップ (<Leader>ul) は rc/keymaps/plugins.lua にある
vim.api.nvim_create_user_command("LualineToggle", function()
  local config = lualine.get_config()
  config.sections = vim.deep_equal(config.sections, git_sections) and file_sections or git_sections
  lualine.setup(config)
end, { desc = "Toggle lualine sections" })

-- nordfox
local terminal_status_colors = {
  Running = "#ebcb8b",
  Finished = "#b48ead",
  Success = "#81a1c1",
  Error = "#bf616a",
  Command = "#a3be8c",
}

local function get_exit_status()
  local ln = vim.api.nvim_buf_line_count(0)
  while ln >= 1 do
    local l = vim.api.nvim_buf_get_lines(0, ln - 1, ln, true)[1]
    ln = ln - 1
    local exit_code = string.match(l, "^%[Process exited ([0-9]+)%]$")
    if exit_code ~= nil then
      return tonumber(exit_code)
    end
  end
end

-- :ls! のフラグ (F = 終了した端末ジョブ, R = 実行中) で現在のバッファを絞り込む。
-- vim.cmd("echo ...") は出力をメッセージ領域へ出すだけで戻り値が常に "" になるため、
-- 出力を受け取れる vim.fn.execute を使う。
local function terminal_buffer_matches(flag)
  local name = vim.fn.escape(vim.api.nvim_buf_get_name(0), "~/")
  local ok, out = pcall(vim.fn.execute, "filter /" .. name .. "/ ls! ua" .. flag)
  return ok and vim.trim(out) ~= ""
end

local function terminal_status()
  if terminal_buffer_matches("F") then
    local result = get_exit_status()
    if result == 0 then
      return "Success"
    elseif result ~= nil and result >= 1 then
      return "Error"
    end
    return "Finished"
  end
  if terminal_buffer_matches("R") then
    return "Running"
  end
  return "Command"
end

local function get_terminal_status()
  if vim.bo.buftype ~= "terminal" then
    return ""
  end
  local status = terminal_status()
  vim.api.nvim_set_hl(0, "LualineToggleTermStatus", {
    fg = "#2e3440",
    bg = terminal_status_colors[status],
  })
  return status
end

local function toggleterm_statusline()
  return "ToggleTerm #" .. tostring(vim.b.toggle_number)
end

local my_toggleterm = {
  sections = {
    lualine_a = { toggleterm_statusline },
    lualine_z = { { get_terminal_status, color = "LualineToggleTermStatus" } },
  },
  filetypes = { "toggleterm" },
}

lualine.setup({
  options = {
    icons_enabled = true,
    theme = "vscode",
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    disabled_filetypes = {},
    always_divide_middle = true,
    globalstatus = true,
  },
  sections = git_sections,
  inactive_sections = {
    lualine_a = { "mode" },
    lualine_b = {},
    lualine_c = { "filename" },
    lualine_x = { "location" },
    lualine_y = {},
    lualine_z = {},
  },
  tabline = {},
  extensions = { "quickfix", my_toggleterm },
})
