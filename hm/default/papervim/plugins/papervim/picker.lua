local picker = require "papervim.picker"
local icons = require "mini.icons"
local padded = function(...)
  local glyph, hl, is_default = icons.get(...)
  return (glyph .. " "), hl, is_default
end
local types = {
  fifo = { "󰟥 ", "MiniIconsRed" },
  socket = { "󰐧 ", "MiniIconsRed" },
  char = { "󰌓 ", "MiniIconsYellow" },
  block = { "󰋊 ", "MiniIconsYellow" },
}
picker.setup {
  icon = {
    file = function(arg) return padded("file", arg) end,
    filetype = function(arg) return padded("filetype", arg) end,
    directory = function(arg) return padded("directory", arg) end,
    unix = function(arg)
      local glyph, hl = unpack(types[arg] or { "? ", 0 });
      return glyph, hl, true
    end,
  },
}

vim.ui.select = require "papervim.picker.ui_select"

---@class picer.provider
---@field key string
---@field desc string

---@type table<string, picer.provider>
local providers = {
  buffers = { key = 'b', desc = 'Pick buffers' },
  colorscheme = { key = 'c', desc = 'Pick colorscheme' },
  ripgrep = { key = 'w', desc = 'Live grep' },
  fd = { key = 'f', desc = 'Finder' },
}

for name, info in pairs(providers) do
  vim.keymap.set('n', '\\f' .. info.key, function()
    require("papervim.picker.providers." .. name) {}
  end, { desc = info.desc })
end
