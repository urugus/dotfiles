require("mason").setup({
  PATH = "append", -- Nix の LSP を優先し、手動導入したツールも使えるようにする。
  ui = {
    icons = {
      package_installed = "✓",
      package_pending = "➜",
      package_uninstalled = "✗",
    },
  },
})
