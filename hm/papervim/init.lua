local group = vim.api.nvim_create_augroup("papervim.lazy", { clear = true })

---@param event vim.api.keyset.events|vim.api.keyset.events[]
---@param callback fun()
---@param pattern? string | string[]
---@diagnostic disable-next-line: unused-function, unused-local
local function lazy(event, callback, pattern)
  vim.api.nvim_create_autocmd(event, {
    group = group,
    pattern = pattern,
    callback = callback,
    once = true,
    desc = "lazy load"
  })
end
