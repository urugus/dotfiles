local api = vim.api
local colors = {
  Copy = 0xf5c359,
  Delete = 0xc75c6a,
  Format = 0xc79585,
  Insert = 0x78ccc5,
  Replace = 0x245361,
  Visual = 0x49a5fc,
}

local function define()
  local function hl(name)
    return api.nvim_get_hl(0, { name = name, link = false })
  end
  local bg = hl("Normal").bg or 0
  local function blend(color)
    local result = 0
    for _, unit in ipairs({ 1, 256, 65536 }) do
      local fg_channel = math.floor(color / unit) % 256
      local bg_channel = math.floor(bg / unit) % 256
      result = result + unit * math.floor(0.15 * fg_channel + 0.85 * bg_channel + 0.5)
    end
    return result
  end

  local nr = hl("CursorLineNr")
  nr.bg = hl("CursorLine").bg
  api.nvim_set_hl(0, "CursorLineNr", nr)
  api.nvim_set_hl(0, "CursorLineSign", { bg = nr.bg })
  api.nvim_set_hl(0, "ModeNormalCursor", { bg = hl("lCursor").bg or 0x90ee90 })
  for name, color in pairs(colors) do
    local prefix = "Mode" .. name
    local line = {}
    if name ~= "Visual" then
      line.bg = blend(color)
    end
    api.nvim_set_hl(0, prefix .. "Line", line)
    api.nvim_set_hl(0, prefix .. "Number", { fg = color, bg = line.bg, bold = nr.bold })
    api.nvim_set_hl(0, prefix .. "Cursor", { bg = color })
  end
  api.nvim_set_hl(0, "ModeSelection", { bg = blend(colors.Visual) })
  api.nvim_set_hl(0, "ModeReplacement", { bg = blend(colors.Replace) })
  api.nvim_set_hl(0, "ModeReplaceVisualNumber", { fg = colors.Replace, bold = nr.bold })
end

local function current(mode)
  if mode:match("^no") then
    local op = vim.v.operator
    if op:match("[=!><g]") then
      return "Format"
    end
    return ({ y = "Copy", d = "Delete", c = "Delete" })[op]
  elseif mode:match("^i") then
    return "Insert"
  elseif mode:match("^R") then
    return "Replace"
  elseif mode:match("^[vV\22sS\19]") then
    return "Visual"
  end
end

local function update(replacing)
  local active = vim.bo.buftype == "" and vim.bo.buflisted and vim.bo.filetype ~= "neo-tree"
  vim.wo.cursorline = active
  local scene = active and current(api.nvim_get_mode().mode)
  local visual = scene == "Visual"
  local name = active and replacing and "Replace" or scene
  api.nvim_set_hl(0, "Cursor", { link = "Mode" .. (name or "Normal") .. "Cursor" })
  if not active then
    return
  end

  local line = name and "Mode" .. name .. "Line"
  local number = name and "Mode" .. name .. "Number"
  if visual and replacing then
    number = "ModeReplaceVisualNumber"
  end
  vim.opt_local.winhighlight:append({
    CursorLine = line or "CursorLine",
    CursorLineNr = number or "CursorLineNr",
    CursorLineSign = line or "CursorLineSign",
    CursorLineFold = line or "CursorLineFold",
    Visual = name == "Replace" and "ModeReplacement" or visual and "ModeSelection" or "Visual",
  })
end

local group = api.nvim_create_augroup("vimrc_modes", { clear = true })
api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = function()
    define()
    update()
  end,
})
api.nvim_create_autocmd({ "ModeChanged", "WinEnter", "BufWinEnter" }, {
  group = group,
  callback = function()
    update()
  end,
})
api.nvim_create_autocmd("WinLeave", {
  group = group,
  callback = function()
    vim.wo.cursorline = false
  end,
})

-- 1 文字の置換 (r) は Replace モードに移行しない。
vim.on_key(function(key)
  if key == "r" and vim.fn.mode():match("^[nvV\22]") then
    update(true)
    vim.schedule(update)
  end
end, api.nvim_create_namespace("vimrc_modes"))

define()
update()
