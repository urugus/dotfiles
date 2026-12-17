local snacks = require("snacks")

-- 式マッピングだと直前の入力がバッファに反映される前に確定してしまう。
local function input(opts, callback)
  opts.win = { keys = { i_cr = { "<CR>", "confirm", expr = false, mode = { "i", "n" } } } }
  snacks.input(opts, callback)
end

local function refresh(picker, path)
  if picker.opts.source == "explorer" then
    picker:action("explorer_update")
    snacks.explorer.reveal({ file = path })
  else
    picker:refresh()
  end
end

local function add(directory)
  return function(picker)
    local base = picker:dir()
    input({ prompt = directory and "New directory" or "New file or directory" }, function(name)
      if not name or vim.trim(name) == "" then
        return
      end
      local path = vim.fs.normalize(base .. "/" .. name, { expand_env = false })
      if directory or name:sub(-1) == "/" then
        vim.fn.mkdir(path, "p")
        refresh(picker, path)
        return
      end

      -- 既存ファイルを上書きせず、新規ファイルだけを元のウィンドウで開く。
      vim.fn.mkdir(vim.fs.dirname(path), "p")
      local fd, err = vim.uv.fs_open(path, "wx", tonumber("666", 8))
      if not fd then
        return snacks.notify.warn(err)
      end
      vim.uv.fs_close(fd)
      picker:close()
      vim.cmd.edit(vim.fn.fnameescape(path))
    end)
  end
end

-- c/y と x はファイル操作専用。通常のヤンクや OS のクリップボードを変更しない。
local clipboard = {}
local function mark(action)
  return function(picker)
    if vim.fn.mode():match("^[vV]") then
      picker.list:select()
    end
    for _, item in ipairs(picker:selected({ fallback = true })) do
      local path = snacks.picker.util.path(item)
      if path and vim.uv.fs_lstat(path) then
        if clipboard[path] == action then
          clipboard[path] = nil
        else
          clipboard[path] = action
        end
      end
    end
    picker:refresh()
  end
end

local function paste(picker)
  local dir = picker:dir()
  local function put(from, name)
    if not name or name == "" or name:find("/") then
      return
    end
    local to = vim.fs.joinpath(dir, name)
    if vim.uv.fs_lstat(to) or vim.fs.relpath(vim.fn.resolve(from), vim.fn.resolve(dir)) then
      return snacks.notify.warn("Cannot paste into " .. to)
    end
    if clipboard[from] == "cut" then
      local buf = vim.fn.bufnr(from)
      if buf > 0 and vim.bo[buf].modified then
        return snacks.notify.warn("Save changes before moving " .. from)
      end
      snacks.rename.rename_file({ from = from, to = to })
    else
      snacks.picker.util.copy_path(from, to)
    end
    clipboard[from] = nil
    refresh(picker, to)
  end
  local paths = vim.tbl_keys(clipboard)
  local function paste_next()
    while #paths > 0 do
      local from = table.remove(paths)
      local name = vim.fs.basename(from)
      if vim.uv.fs_lstat(vim.fs.joinpath(dir, name)) then
        return input({ prompt = "File exists. New name", default = name }, function(value)
          put(from, value)
          paste_next()
        end)
      end
      put(from, name)
    end
  end
  paste_next()
end

local function clear_filter(picker)
  picker.input:stopinsert()
  picker.input:set("", "")
  picker:focus("list")
  picker:find()
end

local sidebar = { preset = "sidebar", preview = false, layout = { position = "left", width = 30 } }
local sources = { "explorer", "buffers", "git_status" }
local views = {}

local function focus(source, switching)
  local picker = snacks.picker.get({ source = source })[1]
  if picker then
    return picker:focus("list")
  end
  local opts = vim.deepcopy(views[source])
  -- Git は直接開くとフロート、一覧を巡回するときはサイドバーのまま。
  if switching and source == "git_status" then
    opts.layout, opts.auto_close = sidebar, false
  end
  snacks.picker.pick(source, opts)
end

local function switch(offset)
  return function(picker)
    local index = vim.fn.index(sources, picker.opts.source)
    picker:close()
    -- Snacks が前のレイアウトを破棄してから次の一覧を開く。
    vim.schedule(function()
      focus(sources[(index + offset) % #sources + 1], true)
    end)
  end
end

local function list(keys)
  return {
    keys = vim.tbl_extend("force", {
      ["<"] = "previous_source",
      [">"] = "next_source",
      ["<c-x>"] = "clear_filter",
      ["<c-r>"] = "clear_clipboard",
      a = "new_file",
      A = "new_directory",
      c = { "mark_copy", mode = { "n", "x" } },
      y = { "mark_copy", mode = { "n", "x" } },
      x = { "mark_cut", mode = { "n", "x" } },
      p = "paste_files",
      s = "edit_vsplit",
      S = "edit_split",
      t = "edit_tab",
      P = "toggle_preview",
      l = "focus_preview",
      d = "delete_file",
    }, keys),
  }
end

local function stage(command)
  return function(picker, item)
    if not item then
      return
    end
    local args = command == "all" and { "git", "add", "-A" } or { "git", command, "--", item.file }
    snacks.picker.util.cmd(args, function()
      if not picker.closed then
        picker:refresh()
      end
    end, { cwd = item.cwd })
  end
end

local actions = {
  previous_source = switch(-1),
  next_source = switch(1),
  clear_filter = clear_filter,
  filter_on_submit = function(picker)
    input({ prompt = "Filter", default = picker.input.filter.pattern }, function(pattern)
      if pattern then
        picker.input:set(pattern, "")
        picker:find()
      end
    end)
  end,
  open_item = function(picker, item)
    picker:action(item and not item.dir and "jump" or "confirm")
  end,
  delete_file = function(picker)
    for _, item in ipairs(picker:selected({ fallback = true })) do
      local path = snacks.picker.util.path(item)
      if not path or path == picker:cwd() or (item.buf and item.name == "") then
        return
      end
      local buf = item.buf or vim.fn.bufnr(path)
      if buf > 0 and vim.bo[buf].modified then
        return snacks.notify.warn("Save changes before deleting " .. path)
      end
    end
    picker:action("explorer_del")
  end,
  -- 旧設定の I と H はどちらもドットファイルと Git 除外ファイルをまとめて切り替える。
  toggle_filtered = function(picker)
    local show = not picker.opts.hidden
    picker.opts.hidden, picker.opts.ignored = show, show
    picker.opts.exclude = show and { ".DS_Store" } or { ".DS_Store", "thumbs.db" }
    picker:refresh()
  end,
  mark_copy = mark("copy"),
  mark_cut = mark("cut"),
  clear_clipboard = function(picker)
    clipboard = {}
    picker:refresh()
  end,
  paste_files = paste,
  new_file = add(false),
  new_directory = add(true),
  stage_file = stage("add"),
  unstage_file = stage("reset"),
  stage_all = stage("all"),
}

views.buffers = {
  layout = sidebar,
  focus = "list",
  auto_close = false,
  unloaded = true,
  actions = actions,
  win = { list = list({ dd = false, bd = "bufdelete" }) },
}
views.git_status = {
  focus = "list",
  show_empty = true,
  actions = actions,
  win = {
    list = list({ ga = "stage_file", gu = "unstage_file", A = "stage_all", gt = "git_stage", gr = "git_restore" }),
  },
}

-- 既存のコマンドと <C-s> は開いているサイドバーを閉じずにフォーカスする。
vim.api.nvim_create_user_command("Neotree", function(cmd)
  local source = cmd.args
  if source == "" or source == "filesystem" or source == "focus" then
    source = "explorer"
  end
  assert(vim.tbl_contains(sources, source), "Unknown explorer source: " .. source)
  focus(source)
end, {
  nargs = "?",
  complete = function()
    return { "focus", "filesystem", "buffers", "git_status" }
  end,
})

return {
  layout = sidebar,
  watch = false,
  hidden = true,
  ignored = true,
  exclude = { ".DS_Store" },
  jump = { close = true },
  format = function(item, picker)
    item.label = clipboard[item.file]
    return snacks.picker.format.file(item, picker)
  end,
  icons = { files = { dir = " ", dir_open = " ", file = "* " }, tree = { middle = "│ ", last = "└ " } },
  actions = actions,
  win = {
    input = {
      keys = {
        ["<c-x>"] = { "clear_filter", mode = { "i", "n" } },
        ["<Esc>"] = { "clear_filter", mode = { "i", "n" } },
      },
    },
    list = list({
      H = "toggle_filtered",
      I = "toggle_filtered",
      ["<CR>"] = "open_item",
      ["<Space>"] = "open_item",
      C = "explorer_close",
      z = "explorer_close_all",
      R = "explorer_update",
      f = "filter_on_submit",
      o = false,
    }),
  },
}
