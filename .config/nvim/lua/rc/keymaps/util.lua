local M = {}

-- 一括でキーマップを定義するヘルパー
-- maps = { {mode, lhs, rhs, opts?}, ... }
-- silent は既定で有効。プレフィックスなど再マップが必要な場合は remap = true を渡す。
function M.set(maps, bufnr)
  for _, map in ipairs(maps) do
    local mode, lhs, rhs, opts = map[1], map[2], map[3], map[4] or {}
    opts.silent = opts.silent ~= false
    if bufnr then
      opts.buffer = bufnr
    end
    vim.keymap.set(mode, lhs, rhs, opts)
  end
end

return M
