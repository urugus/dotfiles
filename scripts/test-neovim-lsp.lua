-- Run with the Nix profile's Neovim, before Mason or any plugins are loaded.
for _, cmd in ipairs({
  "astro-ls",
  "lua-language-server",
  "pyright-langserver",
  "rust-analyzer",
  "terraform-ls",
  "typescript-language-server",
}) do
  assert(vim.fn.exepath(cmd):match("^/nix/store/"), cmd)
end
