-- Markdown 用の nvim-cmp ソース。変換と学習は skkeleton に任せる。
local source = {}

function source:is_available()
  return vim.fn["skkeleton#is_enabled"]()
end

function source:get_keyword_pattern()
  return [[\%([ぁ-ゖ]\+\)]]
end

function source:complete(request, callback)
  local denops = vim.fn["denops#request"]
  local results = denops("skkeleton", "getCompletionResult", {})
  if #results == 0 then
    return callback()
  end

  -- 読みだけでなく未確定の入力全体 (▽ を含む) を置き換える。
  local cursor = request.context.cursor
  local length = denops("skkeleton", "getPreEditLength", {})
  local items = {}
  for _, result in ipairs(results) do
    local kana, candidates = unpack(result)
    for _, candidate in ipairs(candidates) do
      local word, note = candidate:match("^([^;]*);?(.*)$")
      table.insert(items, {
        label = word,
        filterText = kana,
        documentation = note == "" and kana or kana .. "\n" .. note,
        textEdit = {
          newText = word,
          range = {
            start = { line = cursor.line, character = cursor.character - length },
            ["end"] = { line = cursor.line, character = cursor.character },
          },
        },
      })
    end
  end
  callback({ items = items, isIncomplete = true })
end

function source:execute(item, callback)
  vim.fn["denops#request"]("skkeleton", "registerHenkanResult", { item.filterText, item.label })
  callback(item)
end

return source
