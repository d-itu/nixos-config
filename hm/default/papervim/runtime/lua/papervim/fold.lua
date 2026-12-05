local function get_hl(row, col)
  local inspect = vim.inspect_pos(0, row, col)
  return vim.iter {
    inspect.extmarks,
    inspect.semantic_tokens,
    inspect.treesitter,
    inspect.syntax,
  }:flatten(1):map(function(x) return x.hl_group end):totable()
end

return function()
  local text = vim.api.nvim_buf_get_lines(0, vim.v.foldstart - 1, vim.v.foldstart, false)[1]
  local chunks = {}
  for i = 1, #text do
    chunks[i] = { text:sub(i, i), get_hl(vim.v.foldstart - 1, i - 1) }
  end
  table.insert(chunks, {
    " ⋯ ", { "@comment", "LspInlayHint" }
  })
  return chunks
end
