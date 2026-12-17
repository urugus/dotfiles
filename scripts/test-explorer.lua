-- nvim -l scripts/test-explorer.lua (Lazy で導入済みの Snacks だけを使う)
local api = vim.api
local root = vim.fn.fnamemodify(arg[0], ":p:h:h")
vim.opt.runtimepath:prepend(root .. "/.config/nvim")
vim.opt.runtimepath:prepend(vim.fn.stdpath("data") .. "/lazy/snacks.nvim")
vim.o.columns, vim.o.lines = 120, 36
vim.o.showmode = false
local dir = vim.fn.tempname()
vim.fn.mkdir(dir .. "/dest", "p")
vim.cmd.cd(vim.fn.fnameescape(dir))
vim.fn.writefile({ "original" }, "file.txt")
vim.fn.writefile({}, ".hidden")
vim.fn.writefile({}, ".DS_Store")

require("rc.pluginconfig.snacks")
require("rc.keymaps.plugins")()
local snacks = require("snacks")
local function keys(input)
  api.nvim_feedkeys(vim.keycode(input), "xt", false)
  assert(vim.v.errmsg == "", vim.v.errmsg)
end

local function wait(check, message)
  assert(vim.wait(3000, check, 10), message)
end

local function explorer()
  return snacks.picker.get({ source = "explorer" })[1]
end

vim.cmd.edit("file.txt")
local main = api.nvim_get_current_win()
keys("<C-s>")
wait(function()
  return vim.bo.filetype == "snacks_picker_list"
    and explorer():current()
    and vim.fs.basename(explorer():current().file) == "file.txt"
end, "編集中のファイルに追従")
local picker = explorer()
assert(api.nvim_win_get_width(0) == 30, "サイドバーの幅")
api.nvim_set_current_win(main)
keys("<C-s>")
assert(explorer() == picker and vim.bo.filetype == "snacks_picker_list", "開いている一覧に再フォーカス")

keys(">")
wait(function()
  return snacks.picker.get({ source = "buffers" })[1] and vim.bo.filetype == "snacks_picker_list"
end, "バッファ一覧へ切り替え")
keys("<")
wait(function()
  picker = explorer()
  return picker and not picker:is_active() and picker:current() and vim.bo.filetype == "snacks_picker_list"
end, "ファイル一覧に戻る")

local function find(name)
  for i, item in ipairs(picker:items()) do
    if vim.fs.basename(item.file) == name then
      return i
    end
  end
end
local function select_file(name)
  wait(function()
    return not picker:is_active() and find(name) ~= nil
  end, name)
  picker.list:render()
  picker.list:move(find(name), true, true)
  assert(vim.fs.basename(picker:current().file) == name, name)
end

assert(find(".hidden") and not find(".DS_Store"), "初期表示")
keys("I")
wait(function()
  return find("file.txt") and not find(".hidden")
end, "隠しファイルを非表示")
keys("H")
select_file(".hidden")
assert(not find(".DS_Store"), ".DS_Store は常に非表示")

for key, name in pairs({ c = "file.txt", x = ".hidden" }) do
  select_file(name)
  keys(key)
  select_file("dest")
  keys("p")
  wait(function()
    return vim.fn.filereadable("dest/" .. name) == 1
  end, key .. " で選択して貼り付け")
end
assert(
  vim.fn.filereadable(".hidden") == 0 and vim.fn.filereadable("file.txt") == 1,
  "切り取りとコピーの区別"
)

select_file("dest")
keys("a")
keys("ifile.txt<CR>")
wait(function()
  return vim.bo.filetype == "snacks_picker_list"
end, "同名ファイルの作成を拒否")
assert(vim.fn.readfile("dest/file.txt")[1] == "original", "既存ファイルを上書きしない")
keys("a")
keys("inew file.txt<CR>")
wait(function()
  return vim.fn.filereadable("dest/new file.txt") == 1
end, "空白を含むファイル名で作成")
assert(not explorer() and api.nvim_get_current_win() == main, "元のウィンドウに戻る")
assert(vim.fn.expand("%:t") == "new file.txt", "作成したファイルを開く")
