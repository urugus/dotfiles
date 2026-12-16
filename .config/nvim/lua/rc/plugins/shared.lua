local M = {}

-- 設定ファイルはプラグインのロード時に実行する。エラーの報告は lazy.nvim に任せる。
function M.conf(module_name)
  return function()
    require(module_name)
  end
end

return M
