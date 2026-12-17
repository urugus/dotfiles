local highlight = {
  "CursorColumn",
  "Whitespace",
}

require("ibl").setup({
  indent = {
    highlight = highlight,
    char = "",
  },
  whitespace = {
    highlight = highlight,
    remove_blankline_trail = false,
  },
  exclude = {
    filetypes = {
      "help",
      "dashboard",
      "log",
      "lspinfo",
      "snacks_picker_list",
      "toggleterm",
    },
  },
  scope = { enabled = false },
})
