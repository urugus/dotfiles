local group = vim.api.nvim_create_augroup("vimrc_vimrc", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "WinEnter" }, {
  group = group,
  callback = function()
    if vim.o.number and vim.fn.mode() ~= "i" then
      vim.o.relativenumber = true
    end
  end,
})

vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "WinLeave" }, {
  group = group,
  callback = function()
    if vim.o.number then
      vim.o.relativenumber = false
    end
  end,
})

vim.api.nvim_create_autocmd("QuickfixCmdPost", {
  group = group,
  pattern = { "make", "grep", "grepadd", "vimgrep", "vimgrepadd" },
  command = "cwin",
})

vim.api.nvim_create_autocmd("QuickfixCmdPost", {
  group = group,
  pattern = { "lmake", "lgrep", "lgrepadd", "lvimgrep", "lvimgrepadd" },
  command = "lwin",
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "qf",
  callback = function()
    vim.wo.wrap = true
  end,
})

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile", "BufFilePost", "BufWritePre" }, {
  group = group,
  pattern = vim.opt.backupskip:get(),
  callback = function(args)
    vim.bo[args.buf].undofile = false
    vim.b[args.buf].sensitive = true
  end,
})

vim.api.nvim_create_autocmd("BufWritePost", {
  group = group,
  callback = function(args)
    if vim.fn.getline(1):match("^#!.*/bin/.+") then
      local result = vim.system({ "chmod", "u+x", args.match }, { text = true }):wait()
      if result.code ~= 0 then
        vim.notify(result.stderr, vim.log.levels.ERROR)
      end
    end
  end,
})

vim.api.nvim_create_autocmd("CmdwinEnter", {
  group = group,
  command = "startinsert",
})

-- autoread 用にフォーカス復帰時にも更新を確認する。
vim.api.nvim_create_autocmd({ "WinEnter", "FocusGained" }, {
  group = group,
  callback = function()
    -- Rubyファイルではchecktimeを実行しない（Solargraphの無限リロードを防ぐ）
    if vim.fn.bufexists("[Command Line]") == 0 and vim.bo.filetype ~= "ruby" then
      vim.cmd([[checktime]])
    end
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    -- レジスタはバッファ間で共有される。以降、このセッションでは保存しない。
    if vim.b.sensitive then
      vim.o.shada = vim.o.shada:gsub("<%d+", "<0")
    end
    vim.hl.on_yank({
      higroup = (vim.fn.hlexists("HighlightedyankRegion") > 0 and "HighlightedyankRegion" or "Visual"),
      timeout = 200,
    })
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function()
    local dir = vim.fn.expand("<afile>:p:h")
    -- URI と suda: をローカルのディレクトリとして作成しない。
    if dir == "" or dir:match("^%a[%w+.-]*://") or dir:match("^suda:") or vim.fn.isdirectory(dir) == 1 then
      return
    end

    vim.fn.mkdir(dir, "p")
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "gitcommit",
  command = "startinsert",
})

-- 選択モードでの貼り付けがレジスタを上書きしないようにする。
-- https://github.com/vim/vim/pull/9531
vim.api.nvim_create_autocmd("ModeChanged", {
  group = group,
  pattern = "*:s",
  callback = function()
    vim.api.nvim_feedkeys(vim.keycode("<C-r>_"), "s", false)
    vim.o.clipboard = ""
  end,
})

vim.api.nvim_create_autocmd("ModeChanged", {
  group = group,
  pattern = "s:*",
  callback = function()
    if vim.fn.has("clipboard") == 1 then
      vim.o.clipboard = "unnamedplus,unnamed"
    end
  end,
})
