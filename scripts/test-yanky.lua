-- Keep the test independent of the user's ShaDa file, registers and clipboard.
vim.opt.runtimepath:prepend(vim.fn.stdpath("data") .. "/lazy/yanky.nvim")
vim.env.XDG_DATA_HOME = vim.fn.tempname()
vim.fn.mkdir(vim.env.XDG_DATA_HOME, "p")
vim.cmd.cd(vim.fn.fnameescape(vim.env.XDG_DATA_HOME))
require("rc.option")
vim.o.clipboard = ""
vim.o.shadafile = vim.fn.tempname()
require("rc.autocmd")
require("rc.pluginconfig.yanky")

local function edit(name, text)
  vim.cmd("edit! " .. name)
  vim.api.nvim_set_current_line(text)
end

local function restore()
  vim.cmd("wshada!")
  vim.g.YANKY_HISTORY = {}
  for _, reg in ipairs({ "a", "0", "1" }) do
    vim.fn.setreg(reg, "")
  end
  vim.cmd("rshada!")
end

edit("normal.txt", "ordinary")
vim.cmd('normal! "ayy')
restore()
assert(vim.fn.getreg("a") == "ordinary\n", "通常ファイルのレジスタを復元")
assert(vim.inspect(vim.g.YANKY_HISTORY):find("ordinary"), "通常ファイルの履歴を復元")

edit(".env.local", "private-copy")
assert(not vim.bo.undofile, "永続 Undo を停止")
vim.cmd('normal! "ayy')
vim.cmd('normal! "ap')
assert(
  vim.fn.line("$") == 2 and vim.api.nvim_get_current_line() == "private-copy",
  "編集中のコピーと貼り付けを維持"
)
vim.cmd("normal! yy")
edit("server.pem", "private-delete")
vim.cmd("normal! dd")
assert(vim.fn.getreg("1") == "private-delete\n", "削除した行は編集中だけ保持")
edit("normal.txt", "afterwards")
vim.cmd("normal! yy")
restore()
local history = vim.inspect(vim.g.YANKY_HISTORY)
assert(history:find("afterwards") and not history:find("private"), "通常ファイルの履歴だけを保存")
for _, reg in ipairs({ "a", "0", "1" }) do
  assert(vim.fn.getreg(reg) == "", "register persisted: " .. reg)
end
