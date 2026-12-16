vim.cmd([[hi TabLineSel guibg=#ddc7a1]])

require("bufferline").setup({
  options = {
    numbers = function(opts)
      return tostring(opts.ordinal)
    end,
    custom_filter = function(bufnr)
      local bo = vim.bo[bufnr]
      if bo.filetype == "qf" or bo.buftype == "terminal" then
        return false
      end
      local name = vim.fn.bufname(bufnr)
      return name ~= "" and name ~= "[No Name]" and name ~= "[dap-repl]"
    end,
    show_buffer_close_icons = false,
    show_close_icon = false,
    enforce_regular_tabs = true,
  },
})
