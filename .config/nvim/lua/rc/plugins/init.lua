local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"
  local commit = vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))["lazy.nvim"].commit
  assert(#commit == 40 and commit:match("^%x+$"), "Invalid lazy.nvim commit")

  -- A failed checkout must never leave an unpinned bootstrap on the runtime path.
  vim.fn.mkdir(vim.fs.dirname(lazypath), "p")
  local tmp = assert(vim.uv.fs_mkdtemp(lazypath .. ".XXXXXX"))
  local repo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--no-checkout", repo, tmp })
  if vim.v.shell_error == 0 then
    out = vim.fn.system({ "git", "-C", tmp, "checkout", "--detach", commit })
  end
  if vim.v.shell_error ~= 0 then
    vim.fn.delete(tmp, "rf")
    error("Failed to install lazy.nvim: " .. out)
  end
  assert(vim.uv.fs_rename(tmp, lazypath))
end
vim.opt.rtp:prepend(lazypath)

local lazy_opts = {
  local_spec = false, -- プロジェクト内の .lazy.lua は読み込まない。
  pkg = { enabled = false }, -- 依存はこの設定の spec と lockfile で管理する。
  rocks = { enabled = false },
  defaults = { lazy = true },
  install = { missing = not vim.env.CI },
  checker = { enabled = false },
  performance = {
    cache = { enabled = true },
    rtp = {
      disabled_plugins = {
        "gzip",
        "man",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
}

local specs = {}
for _, mod in ipairs({
  "rc.plugins.ui",
  "rc.plugins.editing",
  "rc.plugins.lsp",
  "rc.plugins.tools",
}) do
  vim.list_extend(specs, require(mod))
end

local M = {}

function M.setup()
  require("lazy").setup(specs, lazy_opts)
end

return M
