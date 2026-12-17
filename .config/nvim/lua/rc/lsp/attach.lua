local M = {}

local function progress(event)
  local client = vim.lsp.get_client_by_id(event.data.client_id)
  local params = event.data.params
  local value = params.value
  if not client or type(value) ~= "table" then
    return
  end

  local snacks = require("snacks")
  local done = value.kind == "end"
  local parts = { client.name }
  -- Neovim が begin のタイトルを report / end に引き継ぐ。
  for _, field in ipairs({ "title", "message" }) do
    if type(value[field]) == "string" and value[field] ~= "" then
      table.insert(parts, value[field])
    end
  end
  if type(value.percentage) == "number" then
    table.insert(parts, ("%.0f%%"):format(value.percentage))
  end

  -- 通常通知を優先し、各タスクは同じ行で更新する。数値と文字列のトークンは別物。
  snacks.notifier.notify(table.concat(parts, "  ") .. "  ", "debug", {
    id = ("lsp:%d:%s:%s"):format(client.id, type(params.token), params.token),
    style = "minimal",
    history = false,
    -- 進行中は keep で維持し、サーバー停止時は次の描画で消す。
    timeout = done and 3000 or 1,
    keep = function()
      return not done and not client:is_stopped() and (not client.initialized or next(client.attached_buffers) ~= nil)
    end,
    icon = "✔",
    opts = not done and function(notif)
      notif.icon = snacks.util.spinner()
    end or nil,
  })
end

function M.setup_autocmd()
  local group_name = "vimrc_lsp_attach"
  vim.api.nvim_create_augroup(group_name, { clear = true })

  vim.api.nvim_create_autocmd("LspProgress", {
    group = group_name,
    pattern = { "begin", "report", "end" },
    callback = progress,
  })

  vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
      local bufnr = args.buf
      local client = vim.lsp.get_client_by_id(args.data.client_id)

      require("rc.keymaps.lsp").apply(client, bufnr)
    end,
    group = group_name,
  })
end

return M
