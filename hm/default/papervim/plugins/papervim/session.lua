vim.o.sessionoptions = "buffers,curdir,folds,help,tabpages,winsize"

local session = require "papervim.session"

---@return string[]?
local function expanded_nodes()
  local fyler_finder = require "fyler.finder"
  local instance = fyler_finder.instance_get()
  local result = {}
  for k, v in pairs(instance.state.meta) do
    if v then table.insert(result, k) end
  end
  return result
end

---@param expanded_nodes? string[]
local function restore_expanded_nodes(expanded_nodes)
  if not expanded_nodes then return end
  local fyler_finder = require "fyler.finder"
  local instance = fyler_finder.instance_get()
  for _, node in ipairs(expanded_nodes) do
    instance.state.meta[node] = true
  end
end

session.setup {
  hooks = {
    read = {
      post = function(item)
        session.clean_bufs_and_set_ft()

        local f = io.open(vim.fs.joinpath(session.session_file_dir(item), "expanded_nodes"))
        if not f then return end
        local nodes = vim.fn.split(f:read "*a", "\n")
        f:close()
        restore_expanded_nodes(nodes)
      end,
    },
    write = {
      pre = function(item)
        local nodes = expanded_nodes() or {}
        local f = io.open(vim.fs.joinpath(session.session_file_dir(item), "expanded_nodes"), "w")
        if not f then return end
        f:write(table.concat(nodes, "\n"))
        f:flush()
        f:close()
      end,
    },
  },
  preview = function(item)
    local preview = require("papervim.picker.previewers.file")
    return { buf = preview(session.session_file(item)) }
  end
}

vim.api.nvim_create_autocmd("DirChanged", {
  pattern = "global",
  group = require "papervim.augroup",
  callback = function(arg)
    session.on_dir_changed(arg.file)
  end,
  desc = "load project",
})
