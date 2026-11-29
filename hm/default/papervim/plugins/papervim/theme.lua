require "papervim.theme".setup {
  override = function(template)
    return {
      PVModeNormal = { bg = template.member, fg = template.bg },
      MinuetVirtualText = { fg = template.comment },
    }
  end
}

vim.cmd.colorscheme "fruitparade"
