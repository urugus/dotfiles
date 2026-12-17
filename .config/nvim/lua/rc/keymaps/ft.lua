local M = {}

-- カーソル行の JSON を jq で整形してフロートに出す (q で閉じる)
local function preview_jsonl_line()
  local line = vim.api.nvim_get_current_line()
  if line:match("^%s*$") then
    return
  end
  local result = vim.system({ "jq", "-M", "." }, { stdin = line, text = true }):wait()
  if result.code ~= 0 then
    vim.notify(result.stderr, vim.log.levels.ERROR)
    return
  end
  require("snacks").win({
    text = vim.trim(result.stdout),
    ft = "json",
    width = 0.8,
    height = 0.8,
    border = "rounded",
    title = (" %s:%d "):format(vim.fn.expand("%:t"), vim.fn.line(".")),
    wo = { wrap = true },
  })
end

function M.setup()
  local group = vim.api.nvim_create_augroup("vimrc_keymaps_ft", { clear = true })

  vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
    group = group,
    pattern = "*",
    callback = function()
      if vim.bo.buftype ~= "prompt" then
        return
      end
      local opts = { noremap = true, silent = true, buffer = true }
      vim.keymap.set("i", "<C-j>", "<Esc><C-w>j", opts)
      vim.keymap.set("i", "<C-k>", "<Esc><C-w>k", opts)
      vim.keymap.set("i", "<C-h>", "<Esc><C-w>h", opts)
      vim.keymap.set("i", "<C-l>", "<Esc><C-w>l", opts)
    end,
  })

  -- 行が長い jsonl は snacks の bigfile 扱いで filetype が変わるので、ファイル名で引っかける
  vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    group = group,
    pattern = "*.jsonl",
    callback = function(args)
      vim.opt_local.wrap = false -- 1 レコード 1 行で流し見し、中身は <CR> で開く
      vim.keymap.set("n", "<CR>", preview_jsonl_line, { buffer = args.buf, desc = "JSONL: 現在行を整形表示" })
    end,
  })
end

return M
