local set = require("rc.keymaps.util").set
local lsp_location = require("rc.lsp.locate").location

-- nvim-treesitter-textobjects の select / move は組み合わせが多いので表から生成する
local ts_select = {
  ["af"] = "@function.outer",
  ["if"] = "@function.inner",
  ["ac"] = "@class.outer",
  ["ic"] = "@class.inner",
  ["iB"] = "@block.inner",
  ["aB"] = "@block.outer",
  ["ii"] = "@conditional.inner",
  ["ai"] = "@conditional.outer",
  ["il"] = "@loop.inner",
  ["al"] = "@loop.outer",
  ["ip"] = "@parameter.inner",
  ["ap"] = "@parameter.outer",
}

local ts_move = {
  { "]m", "goto_next_start", "@function.outer" },
  { "]M", "goto_next_end", "@function.outer" },
  { "]]", "goto_next_start", "@class.outer" },
  { "][", "goto_next_end", "@class.outer" },
  { "[m", "goto_previous_start", "@function.outer" },
  { "[M", "goto_previous_end", "@function.outer" },
  { "[[", "goto_previous_start", "@class.outer" },
  { "[]", "goto_previous_end", "@class.outer" },
}

local function treesitter_textobject_maps()
  local maps = {}

  for lhs, capture in pairs(ts_select) do
    table.insert(maps, {
      { "x", "o" },
      lhs,
      function()
        require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
      end,
      { desc = "TS " .. capture },
    })
  end

  for _, m in ipairs(ts_move) do
    local lhs, fn, capture = m[1], m[2], m[3]
    table.insert(maps, {
      { "n", "x", "o" },
      lhs,
      function()
        require("nvim-treesitter-textobjects.move")[fn](capture, "textobjects")
      end,
      { desc = "TS move " .. capture },
    })
  end

  return maps
end

-- キーを押すまで picker / ufo のモジュールを読み込まない。
local function picker(name, opts)
  return function()
    -- Snacks が引数に source などを書き込むため、呼び出しごとにコピーする。
    require("snacks").picker[name](vim.deepcopy(opts))
  end
end

local function map_search(key, desc)
  vim.keymap.set({ "n", "v" }, key, function()
    require("rc.myplugins.asterisk")(key)
    -- 検索コマンドラインを経由しないので、件数表示を明示的に更新する。
    if package.loaded.hlslens then
      require("hlslens").start()
    end
  end, { silent = true, desc = desc })
  -- 検索をモーションとして扱わず、保留中の編集をキャンセルしてから検索する。
  vim.keymap.set("o", key, "<Esc>" .. key, { remap = true, silent = true })
end

local function fold(action)
  return function()
    require("ufo")[action]()
  end
end

return function()
  set({
    ------------------------------------------------------------
    -- プレフィックス
    { "n", "[_Lsp]", "<Nop>" },
    { "n", "<Leader>l", "[_Lsp]", { remap = true, desc = "LSP prefix" } },

    { "n", "[git]", "<Nop>" },
    { "n", "<Leader>g", "[git]", { remap = true, desc = "Git prefix" } },

    { "n", "[Octo]", "<Nop>" },
    { "n", "<Leader>o", "[Octo]", { remap = true, desc = "Octo prefix" } },

    { "n", "[FuzzyFinder]", "<Nop>" },
    { "n", "<Leader>f", "[FuzzyFinder]", { remap = true, desc = "Finder prefix" } },

    { "n", "[ufo]", "<Nop>" },
    { "n", "<Leader>z", "[ufo]", { remap = true, desc = "Fold prefix" } },

    ------------------------------------------------------------
    -- which-key (プレフィックスの一覧表示)
    { "n", "<LocalLeader><CR>", "<Cmd>WhichKey <LocalLeader><CR>" },
    { "n", "[_Lsp]<CR>", "<Cmd>WhichKey [_Lsp]<CR>" },
    { "n", "[git]<CR>", "<Cmd>WhichKey [git]<CR>" },
    { "n", "[Octo]<CR>", "<Cmd>WhichKey [Octo]<CR>" },
    { "n", "[FuzzyFinder]<CR>", "<Cmd>WhichKey [FuzzyFinder]<CR>" },
    { "n", "[ufo]<CR>", "<Cmd>WhichKey [ufo]<CR>" },
    { "n", "g<CR>", "<Cmd>WhichKey g<CR>" },
    { "n", "[<CR>", "<Cmd>WhichKey [<CR>" },
    { "n", "]<CR>", "<Cmd>WhichKey ]<CR>" },

    ------------------------------------------------------------
    -- bufferline
    { "n", "<Leader>b", "<Cmd>BufferLinePick<CR>" },
    { "n", "<C-h>", "<Cmd>BufferLineCyclePrev<CR>" },
    { "n", "<C-l>", "<Cmd>BufferLineCycleNext<CR>" },
    { "n", "<<", "<Cmd>BufferLineMovePrev<CR>" },
    { "n", ">>", "<Cmd>BufferLineMoveNext<CR>" },
    { "n", "<C-S-F2>", "<Cmd>BufferLineMovePrev<CR>" },
    { "n", "<C-S-F3>", "<Cmd>BufferLineMoveNext<CR>" },

    ------------------------------------------------------------
    -- bufdelete / no-neck-pain / explorer / lualine
    {
      "n",
      "<C-q>",
      function()
        require("snacks").bufdelete({ force = true })
      end,
      { desc = "Delete buffer" },
    },
    { "n", "<C-s>", "<Cmd>Neotree focus<CR>", { desc = "Focus file explorer" } },
    { "n", "<Leader>wc", "<Cmd>NoNeckPain<CR>" },
    { "n", "<Leader>ul", "<Cmd>LualineToggle<CR>", { desc = "Toggle lualine" } },

    ------------------------------------------------------------
    -- yanky (p / P / gp / gP / y を占有する。<Plug> なので remap 必須)
    { { "n", "x" }, "p", "<Plug>(YankyPutAfter)", { remap = true } },
    { { "n", "x" }, "P", "<Plug>(YankyPutBefore)", { remap = true } },
    { { "n", "x" }, "gp", "<Plug>(YankyGPutAfter)", { remap = true } },
    { { "n", "x" }, "gP", "<Plug>(YankyGPutBefore)", { remap = true } },
    { { "n", "x" }, "y", "<Plug>(YankyYank)", { remap = true } },

    ------------------------------------------------------------
    -- コメント (Neovim 組み込みの gc)
    { "n", "<C-_>", "gcc", { remap = true } },
    { "v", "<C-_>", "gc", { remap = true } },

    ------------------------------------------------------------
    -- Git
    {
      "n",
      "<C-\\>",
      function()
        require("snacks").lazygit()
      end,
      { desc = "LazyGit" },
    },
    {
      "n",
      "[git]o",
      function()
        require("snacks").gitbrowse({ notify = true })
      end,
      { desc = "Git browse" },
    },
    { "n", "[git]s", "<Cmd>Neogit<CR>", { desc = "Neogit" } },
    { "n", "[git]d", "<Cmd>DiffviewOpen<CR>", { desc = "Diffview" } },

    ------------------------------------------------------------
    -- Octo
    { "n", "[Octo]l", "<Cmd>Octo pr list<CR>" },
    { "n", "[Octo]is", "<Cmd>Octo issue search<CR>" },
    { "n", "[Octo]ib", "<Cmd>Octo issue browser<CR>" },
    { "n", "[Octo]ps", "<Cmd>Octo pr search<CR>" },
    { "n", "[Octo]pn", "<Cmd>Octo pr create<CR>" },
    { "n", "[Octo]pp", "<Cmd>Octo pr draft<CR>" },
    { "n", "[Octo]pb", "<Cmd>Octo pr browser<CR>" },
    { "n", "[Octo]rva", "<Cmd>Octo reviewer add<CR>" },
    { "n", "[Octo]rs", "<Cmd>Octo review start<CR>" },
    { "n", "[Octo]re", "<Cmd>Octo review submit<CR>" },
    { "n", "[Octo]rc", "<Cmd>Octo review comments<CR>" },

    ------------------------------------------------------------
    -- LSP (rc.lsp.locate 経由のジャンプ)
    { "n", "gd", lsp_location("textDocument/definition") },
    { "n", "gD", lsp_location("textDocument/declaration") },
    -- 参照は一覧で選ぶ (カーソル位置自身は除外。1 件だけなら直接ジャンプする)
    { "n", "gr", picker("lsp_references"), { desc = "LSP references" } },
    { "n", "gI", lsp_location("textDocument/implementation") },
    { "n", "gy", lsp_location("textDocument/typeDefinition") },

    ------------------------------------------------------------
    -- Lspsaga (? と [_Lsp]f はバッファローカルの LSP マップが持つ。keymaps/lsp.lua を参照)
    { "n", "[_Lsp]r", "<Cmd>Lspsaga rename<CR>" },
    { { "n", "x" }, "M", "<Cmd>Lspsaga code_action<CR>" },
    { "n", "[_Lsp]j", "<Cmd>Lspsaga diagnostic_jump_next<CR>" },
    { "n", "[_Lsp]k", "<Cmd>Lspsaga diagnostic_jump_prev<CR>" },
    { "n", "[_Lsp]F", "<Cmd>Lspsaga finder<CR>" },
    { "n", "[_Lsp]d", "<Cmd>Lspsaga peek_definition<CR>" },
    { "n", "[_Lsp]o", "<Cmd>Lspsaga outline<CR>" },

    ------------------------------------------------------------
    -- FuzzyFinder (snacks picker)
    { "n", "<Leader><Leader>", picker("smart", { ignored = true, hidden = true }) },
    { "n", "[FuzzyFinder].", picker("files", { ignored = true, hidden = true }) },
    {
      "n",
      "[FuzzyFinder],",
      picker("buffers", {
        unloaded = true,
        current = true,
        sort_lastused = true,
        win = { list = { keys = { ["dd"] = "bufdelete" } } },
      }),
    },
    { "n", "[FuzzyFinder]h", picker("search_history") },
    { "n", "[FuzzyFinder]r", picker("registers") },
    { "n", "[FuzzyFinder]k", picker("keymaps") },
    { "n", "[FuzzyFinder]/", picker("grep", { cmd = "rg", regex = true, live = true }) },
    { "n", "[FuzzyFinder]sw", picker("grep_word", { cmd = "rg", live = true }) },
    { "n", "[FuzzyFinder]ss", picker("lsp_symbols", { live = true }) },
    { "n", "[FuzzyFinder]gl", picker("git_log", { live = true }) },
    { "n", "[FuzzyFinder]n", picker("notifications") },
    { "n", "[FuzzyFinder]m", picker("marks") },
    { "n", "[FuzzyFinder]p", picker("projects") },
    { "n", "[FuzzyFinder]sp", picker("spelling") },

    ------------------------------------------------------------
    -- vim-matchup
    { "o", "%", "]%", { remap = true } },

    ------------------------------------------------------------
    -- nvim-ufo
    { "n", "[ufo]R", fold("openAllFolds"), { desc = "Open all folds" } },
    { "n", "[ufo]M", fold("closeAllFolds"), { desc = "Close all folds" } },
    { "n", "[ufo]r", fold("openFoldsExceptKinds"), { desc = "Open folds except kinds" } },
    { "n", "[ufo]m", fold("closeFoldsWith"), { desc = "Close folds with level" } },

    ------------------------------------------------------------
    -- skkeleton (<Plug> なので remap 必須)
    { { "i", "c", "t" }, "<C-j>", "<Plug>(skkeleton-toggle)", { remap = true } },

    ------------------------------------------------------------
    -- live-preview
    { "n", "<Leader>p", "<Cmd>LivePreview start<CR>", { desc = "Start live preview" } },

    ------------------------------------------------------------
    -- markdown
    { "n", "<Leader>mt", "<Cmd>RenderMarkdown buf_toggle<CR>" },

    ------------------------------------------------------------
    -- toggleterm
    { "n", "tt", '<Cmd>execute v:count1 . "ToggleTerm direction=horizontal"<CR>' },
    { "n", "tv", '<Cmd>execute v:count1 . "ToggleTerm direction=vertical"<CR>' },
    { "n", "tf", '<Cmd>execute v:count1 . "ToggleTerm direction=float"<CR>' },
    { "n", "tb", '<Cmd>execute v:count1 . "ToggleTerm direction=tab"<CR>' },
  })

  map_search("*", "Search forward")
  map_search("g*", "Search word forward")
  map_search("g#", "Search word backward")

  for i = 1, 9 do
    vim.keymap.set("n", "<Space>" .. i, "<Cmd>BufferLineGoToBuffer " .. i .. "<CR>", { silent = true })
  end

  set(treesitter_textobject_maps())
end
