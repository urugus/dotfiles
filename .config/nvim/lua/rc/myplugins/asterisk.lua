local fn = vim.fn

-- 日本語の選択に余計な単語境界を付けない。文字のバイト数が変わる箇所は区切る。
local function boundary(inner, outer)
  if fn.match(inner, [[\k]]) < 0 then
    return false
  end
  if #inner == 1 then
    return #outer ~= 1 or fn.match(outer, [[\k]]) < 0
  end
  return outer ~= "" and #inner ~= #outer
end

local function selection(mode, whole, delimiter)
  local first, last = fn.getpos("v"), fn.getpos(".")
  local opts = { type = mode, exclusive = vim.o.selection == "exclusive" }
  local text = table.concat(fn.getregion(first, last, opts), "\n")
  if mode == "V" then
    text = text .. "\n"
  end
  local pattern = fn.escape(text, "\\" .. delimiter):gsub("\n", "\\n"):gsub("\r", "\\r")
  if whole then
    -- 単語の途中まで選んだ場合は、その側に境界を付けない。
    local regions = fn.getregionpos(first, last, opts)
    local start, finish = regions[1][1], regions[#regions][2]
    local before = fn.getline(start[2]):sub(1, start[3] - 1)
    -- getregionpos の終端は選択した最後のバイトの列（例「日」だけなら 3）。
    local after = fn.getline(finish[2]):sub(finish[3] + 1)
    if boundary(fn.matchstr(text, "^."), fn.matchstr(before, ".$")) then
      pattern = [[\<]] .. pattern
    end
    if boundary(fn.matchstr(text, ".$"), fn.matchstr(after, "^.")) then
      pattern = pattern .. [[\>]]
    end
  end
  return [[\V]] .. pattern, 0
end

local function word(whole)
  local text = fn.expand("<cword>")
  local pattern = fn.escape(text, [[~"\.^$[]*]])
  local offset = 0
  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  if fn.match(fn.getline(line):sub(col + 1), [[^\k]]) == 0 then
    local start = fn.searchpos([[\<]], "bcn", line)[2]
    offset = fn.strchars(fn.getline(line):sub(start, col))
  end
  if whole and fn.match(text, [[\k]]) >= 0 then
    pattern = [[\<]] .. pattern .. [[\>]]
  end
  return pattern, offset
end

return function(key)
  local mode = fn.mode(1)
  local delimiter = key == "g#" and "?" or "/"
  local pattern, offset
  if mode:match("^[vV\22]") then
    pattern, offset = selection(mode, key ~= "*", delimiter)
    vim.cmd.normal({ args = { vim.keycode("<Esc>") }, bang = true })
  else
    pattern, offset = word(key ~= "*")
  end
  if pattern == "" or pattern == [[\V]] then
    return
  end

  if offset > 0 then
    -- n/N でも単語内の位置を維持するため、検索オフセットを Neovim に記憶させる。
    local view = fn.winsaveview()
    local search = delimiter .. fn.escape(pattern, delimiter) .. delimiter .. "s+" .. offset
    vim.cmd.normal({
      args = { search .. "\r" },
      bang = true,
      mods = { keepjumps = true, silent = true, noautocmd = true },
    })
    fn.winrestview(view)
    pattern = search:sub(2)
  else
    fn.setreg("/", pattern)
    fn.histadd("/", pattern)
  end
  vim.v.searchforward = delimiter == "/" and 1 or 0
  vim.v.hlsearch = 1
  vim.api.nvim_echo({ { pattern } }, false, {})
end
