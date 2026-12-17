-- JSONL の表示とバッファローカルなキー操作を実際の Snacks と jq で確認する。
local api = vim.api
vim.opt.runtimepath:prepend(vim.fn.stdpath("data") .. "/lazy/snacks.nvim")
vim.o.columns, vim.o.lines = 120, 36
vim.cmd("filetype on")
vim.cmd("syntax on")
require("rc.pluginconfig.snacks")
require("rc.keymaps.ft").setup()

local function keys(input)
  api.nvim_feedkeys(vim.keycode(input), "xt", false)
  assert(vim.v.errmsg == "", vim.v.errmsg)
end

local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
vim.cmd.cd(vim.fn.fnameescape(dir))
local lines = { '{"skip":1}', '{"name":"日本語"}', "", "{invalid" }
vim.fn.writefile(lines, "data.jsonl")
vim.cmd.edit("data.jsonl")
assert(not vim.wo.wrap and vim.b.current_syntax, "JSONL を色付きで折り返さずに表示")
local main = api.nvim_get_current_win()
keys("2G<CR>")
assert(api.nvim_win_get_config(0).relative ~= "" and vim.wo.wrap, "フロート内では折り返す")
local preview = api.nvim_buf_get_lines(0, 0, -1, false)
assert(vim.deep_equal(preview, { "{", '  "name": "日本語"', "}" }), "カーソル行だけを整形")
keys("q")
assert(api.nvim_get_current_win() == main and not vim.bo.modified, "元のファイルに戻る")
keys("3G<CR>")
assert(api.nvim_get_current_win() == main, "空行は開かない")
local error_level
vim.notify = function(_, level)
  error_level = level
end
keys("4G<CR>")
assert(
  error_level == vim.log.levels.ERROR and api.nvim_get_current_win() == main,
  "不正な JSON はエラーを通知"
)
vim.cmd.edit("new.jsonl")
assert(not vim.wo.wrap and vim.fn.maparg("<CR>", "n") ~= "", "新規ファイルもプレビュー可能")
vim.cmd.edit("other.txt")
assert(vim.fn.maparg("<CR>", "n") == "", "他のファイルには設定しない")
