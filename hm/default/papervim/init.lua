vim.filetype.add {
  extension = {
    nisba = 'nisba',
    ll = 'llvm',
  },
}

lazy("UIEnter", function()
  require "papervim.statusline"
  require "papervim.tabline"
end)

require "papervim.ui"
require "papervim.options"
require "papervim.mapping"
require "papervim.autocmd"
require "papervim.lsp"
require "papervim.picker"
require "papervim.session"
