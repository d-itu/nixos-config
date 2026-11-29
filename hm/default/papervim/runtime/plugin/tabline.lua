local mini_icon = require "mini.icons"
local terminal = require "papervim.terminal"

function _G.buffer_add()
  local buf = vim.api.nvim_create_buf(true, false)
  local win = vim.api.nvim_get_current_win()
  if win == terminal.terminal_win() then
    terminal.new_terminal_buf(buf)
  end
  vim.api.nvim_set_current_buf(buf)
end

---@param buf integer
---@param button 'l' | 'm' | 'r'
function _G.buffer_click(buf, _, button)
  if button == 'l' then
    pcall(vim.api.nvim_win_set_buf, 0, buf)
  elseif button == 'r' then
    if buf == vim.api.nvim_get_current_buf() then
      return require "papervim.close_buf" ()
    end
    local ok = pcall(vim.api.nvim_buf_delete, buf, {})
    if not ok then
      vim.api.nvim_echo({ { vim.v.errmsg } }, true, { err = true })
      return
    end
  end
end

---@param tab integer
function _G.tabpage_click(tab)
  vim.api.nvim_set_current_tabpage(tab)
end

---@alias diag_count table<vim.diagnostic.Severity, integer>

---@param count diag_count
---@return integer?
local function diag_severity_most(count)
  for i = 1, 4 do
    if count[i] then return i end
  end
end

---@param count diag_count
---@return integer
local function diag_sum(count)
  return vim.iter(count):fold(0, function(x, y) return x + y end)
end

local diag_hl = require 'papervim.diagnostic_hl'

local group = require 'papervim.augroup'
vim.api.nvim_create_autocmd('DiagnosticChanged', {
  group = group,
  callback = function()
    vim.api.nvim__redraw {
      tabline = true,
    }
  end,
})

---@param buffers integer[]
---@return table<integer, string>
local function buffer_filenames(buffers)
  local filenames = {}
  local groups = {}
  for _, buf in ipairs(buffers) do
    local name = vim.api.nvim_buf_get_name(buf)
    local filename = name == '' and "[No Name]" or vim.fs.basename(name)
    filenames[buf] = filename
    if name ~= '' then
      groups[filename] = groups[filename] or {}
      table.insert(groups[filename], { buf = buf, dir = vim.fs.dirname(name) })
    end
  end

  for filename, group in pairs(groups) do
    if #group > 1 then
      local prefixes = {}
      for _, item in ipairs(group) do
        local parts = vim.split(item.dir, '/', { trimempty = true })
        local depth = 1
        while depth <= #parts do
          local suffix = table.concat(vim.list_slice(parts, #parts - depth + 1), '/')
          local unique = true
          for _, other in ipairs(group) do
            if other ~= item then
              local other_parts = vim.split(other.dir, '/', { trimempty = true })
              local other_suffix = table.concat(
                vim.list_slice(other_parts, math.max(1, #other_parts - depth + 1)),
                '/'
              )
              if suffix == other_suffix then
                unique = false
                break
              end
            end
          end
          if unique then break end
          depth = depth + 1
        end
        prefixes[item.buf] = vim.list_slice(parts, math.max(1, #parts - depth + 1))
      end

      for _, item in ipairs(group) do
        local parts = prefixes[item.buf]
        if #parts > 1 then
          local shortened = { parts[1], '…' }
          parts = shortened
        end
        local prefix = table.concat(parts, '/')
        if prefix ~= '' then filenames[item.buf] = prefix .. '/' .. filename end
      end
    end
  end
  return filenames
end

---@param buf integer
---@param filename string
---@return string
local function render_buffer(buf, filename)
  local hl = vim.api.nvim_get_current_buf() == buf and "TabLineSel" or "TabLine"
  local icon, icon_hl, is_default = mini_icon.get("filetype", vim.bo[buf].filetype)
  local icon = is_default and "" or "%$" .. icon_hl .. "$" .. icon .. " "
  local diag_count = vim.diagnostic.count(buf)
  local diag_severity = diag_severity_most(diag_count)
  local diag_sum = diag_sum(diag_count)
  local diag = diag_severity and "%$" .. diag_hl[diag_severity] .. "$" .. diag_sum .. " " or ""
  local modified = vim.bo[buf].modified and "%$Changed$ " or ""
  return "%" .. buf ..
      "@v:lua.buffer_click@%#" .. hl .. "# " .. icon .. "%#" .. hl .. "#" .. filename .. " " .. diag .. modified .. "%T"
end

---@param tab integer
---@return string
local function render_tabpage(tab)
  local hl = vim.api.nvim_get_current_tabpage() == tab and "TabLineSel" or "TabLine"
  return "%" .. tab .. "@v:lua.tabpage_click@%#" .. hl .. "# " .. tab % 10 .. "%T"
end

local buf_to_delete
vim.api.nvim_create_autocmd("BufDelete", {
  callback = function(arg)
    buf_to_delete = arg.buf
    vim.api.nvim__redraw { tabline = true }
  end
})

function _G.tabline()
  local is_terminal = vim.bo.buftype == "terminal" and vim.bo.filetype == ""
  local listed_buffers = vim.iter(vim.api.nvim_list_bufs())
      :filter(function(buf)
        return buf ~= buf_to_delete
            and vim.fn.buflisted(buf) == 1
            and is_terminal == (vim.bo[buf].buftype == "terminal")
      end)
      :totable()
  local filenames = buffer_filenames(listed_buffers)
  local buffers = vim.iter(listed_buffers)
      :map(function(buf) return render_buffer(buf, filenames[buf]) end)
      :join('')
      .. (is_terminal and "%#TabLine#%0@v:lua.buffer_add@ 󰐕 %T" or "")
      .. "%#TabLineFill#"
  buf_to_delete = nil
  local tabpages = vim.api.nvim_list_tabpages()
  local tabpages = #tabpages > 1
      and vim.iter(vim.api.nvim_list_tabpages()):map(render_tabpage):join('')
      or ""
  return buffers .. '%=' .. tabpages
end

vim.o.tabline = "%{%v:lua.tabline()%}"
