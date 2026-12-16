-- .gitconfig-work や gitconfig.local など、用途別に分けた設定も対象にする。
vim.filetype.add({
  pattern = { ["%.?gitconfig.*"] = "gitconfig" },
})
