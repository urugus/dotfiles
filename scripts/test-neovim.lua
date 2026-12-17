-- nvim -l scripts/test-neovim.lua (外部プラグインやユーザー辞書は使わない)
local api = vim.api
local root = vim.fn.fnamemodify(arg[0], ":p:h:h")
vim.opt.runtimepath:prepend(root .. "/.config/nvim")
require("rc.keymaps.plugins")()
require("rc.myplugins.modes")

local function keys(input)
  api.nvim_feedkeys(vim.keycode(input), "xt", false)
  assert(vim.v.errmsg == "", vim.v.errmsg)
end

-- 部分一致・単語一致・逆方向のいずれも、次の一致で単語内の位置を保つ。
api.nvim_buf_set_lines(0, 0, -1, false, { "foo foobar foo", "日本語 日本語", "a.*", "b", "a.*", "b" })
for key, expected in pairs({ ["*"] = 6, ["g*"] = 13, ["g#"] = 13 }) do
  api.nvim_win_set_cursor(0, { 1, 1 })
  keys(key)
  assert(vim.fn.col(".") == 2 and vim.v.hlsearch == 1, "カーソル位置と検索ハイライト")
  assert(vim.v.searchforward == (key == "g#" and 0 or 1), "検索方向")
  keys("n")
  assert(vim.fn.col(".") == expected, key)
end
keys("gg0gU*")
assert(api.nvim_get_current_line() == "foo foobar foo", "保留中の編集をキャンセル")
keys("2G0l*n")
assert(vim.fn.col(".") == 14, "日本語の単語内位置")
keys("2G0vg*n")
assert(vim.fn.col(".") == 11, "「日本語」の「日」だけを選択して次の一致に移動")
keys("3G0Vj*n")
assert(vim.fn.line(".") == 5, "複数行をリテラル検索")

-- 選択を解除したら通常色に戻り、非アクティブな窓は強調しない。
local function cursor()
  return api.nvim_get_hl(0, { name = "Cursor", link = false }).bg
end
local normal = cursor()
keys("v")
assert(cursor() == 0x49a5fc, "Visual モードの色")
keys("<Esc>")
assert(cursor() == normal, "通常色の復元")
local original = api.nvim_get_current_win()
vim.cmd.vsplit()
assert(vim.wo.cursorline and not vim.wo[original].cursorline, "アクティブウィンドウの強調")

-- Denops との境界だけを置き換え、注釈・未確定範囲・確定時の学習を確認する。
local source = require("rc.myplugins.cmp_skkeleton")
local learned
vim.fn["denops#request"] = function(plugin, method, args)
  assert(plugin == "skkeleton", "Denops の呼び出し先")
  if method == "getCompletionResult" then
    return { { "かんじ", { "漢字;注釈", "感じ" } } }
  elseif method == "getPreEditLength" then
    return 4
  end
  assert(method == "registerHenkanResult", "確定処理")
  learned = args
end
source:complete({ context = { cursor = { line = 1, character = 6 } } }, function(result)
  local first = result.items[1]
  assert(first.documentation == "かんじ\n注釈" and first.textEdit.newText == "漢字", "候補と注釈の分離")
  assert(
    first.textEdit.range.start.character == 2 and first.textEdit.range["end"].character == 6,
    "未確定の入力範囲"
  )
  source:execute(result.items[2], function() end)
end)
assert(vim.deep_equal(learned, { "かんじ", "感じ" }), "確定した読みと候補の学習")

-- LSP の通知はクライアントとトークンの組ごとに更新する。
local notifications = {}
package.loaded.snacks = {
  notifier = {
    notify = function(message, _, opts)
      assert(opts.history == false, "進捗を通常の通知履歴に混ぜない")
      notifications[opts.id] = { message = message, opts = opts }
    end,
  },
}
local buffers = { [1] = true }
vim.lsp.get_client_by_id = function(id)
  return {
    id = id,
    name = "test",
    initialized = true,
    attached_buffers = buffers,
    is_stopped = function()
      return false
    end,
  }
end
require("rc.lsp.attach").setup_autocmd()
local function progress(id, token, kind, percentage)
  api.nvim_exec_autocmds("LspProgress", {
    pattern = kind,
    data = {
      client_id = id,
      params = { token = token, value = { kind = kind, title = "Index", percentage = percentage } },
    },
  })
end
progress(1, 1, "begin")
progress(1, "1", "begin")
progress(2, 1, "begin")
progress(1, 1, "report", 75)
assert(vim.tbl_count(notifications) == 3, "同時に実行される進捗を区別")
local updated
for id, notif in pairs(notifications) do
  if notif.message:find("75%", 1, true) then
    updated = id
  end
  assert(notif.opts.keep(), "進行中の通知を維持")
end
assert(updated, "進捗率を更新")
progress(1, 1, "end")
local done = notifications[updated].opts
assert(not done.keep() and done.timeout == 3000, "完了したタスクだけを3秒後に消す")
buffers[1] = nil
for _, notif in pairs(notifications) do
  assert(not notif.opts.keep(), "最後のバッファを切り離したら進捗を残さない")
end

-- queries だけ残った言語を含め、未導入のパーサーだけを修復する。
local ci = vim.env.CI
vim.env.CI = nil
local requested
package.loaded["nvim-treesitter"] = {
  setup = function() end,
  get_installed = function(kind)
    assert(kind == "parsers", "パーサーの有無を確認")
    return { "lua" }
  end,
  install = function(langs, opts)
    assert(opts.force, "queries だけ残る場合もインストール")
    requested = langs
  end,
}
require("rc.pluginconfig.nvim-treesitter")
assert(
  vim.list_contains(requested, "ruby") and not vim.list_contains(requested, "lua"),
  "インストール済みのパーサーを除外"
)
vim.env.CI = ci
