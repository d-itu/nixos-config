vim.lsp.config("*", {
  reuse_client = function(client, conf)
    return client.name == conf.name
  end,
})

local hl_map = require 'papervim.diagnostic_hl'

---@param count table<integer, integer>
---@return integer?
local function max_severity(count)
  for severity = 1, 4 do
    if count[severity] and count[severity] ~= 0 then
      return severity
    end
  end
end

---@param range lsp.Range
---@param row integer
---@param col integer
---@return boolean
local function range_contains(range, row, col)
  if range.start.line ~= range["end"].line then
    return row == range.start.line and col >= range.start.character
  end
  return row == range.start.line and col >= range.start.character and col < range["end"].character
end

---@param client vim.lsp.Client
---@param cb fun(references: lsp.DocumentHighlight[]?)
local function document_highlight(client, cb)
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:request('textDocument/documentHighlight', params, function(_, result) cb(result) end)
end

local group = require "papervim.augroup"

---@param dir integer
local function jump(dir)
  vim.diagnostic.jump {
    severity = max_severity(vim.diagnostic.count(0)),
    count = dir * vim.v.count1,
  }
end

vim.keymap.set('n', ']d', function() jump(1) end, { desc = "Next Diagnostic" })
vim.keymap.set('n', '[d', function() jump(-1) end, { desc = "Previous Diagnostic" })
vim.keymap.set('n', '<space>e', vim.diagnostic.open_float, { desc = "Show diagnostics under the cursor" })

vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, { desc = "Rename" })
vim.keymap.set('n', '<space>ca', vim.lsp.buf.code_action, { desc = "Code Action" })

vim.api.nvim_create_autocmd('LspAttach', {
  group = group,
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    if client:supports_method('textDocument/foldingRange') then
      vim.o.foldmethod = "expr"
      vim.wo.foldexpr = 'v:lua.vim.lsp.foldexpr()'
    end

    if client:supports_method('textDocument/rangeFormatting') then
      vim.bo[args.buf].formatexpr = 'v:lua.vim.lsp.formatexpr(#{timeout_ms:250})'
    end
    if client:supports_method('textDocument/formatting') then
      vim.keymap.set("n", " f", function() vim.lsp.buf.format { async = true } end, {
        desc = "Format",
        buf = args.buf,
      })
    end

    if client:supports_method('textDocument/documentHighlight') then
      local current_word_range

      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        group = vim.api.nvim_create_augroup("doc_hl" .. args.buf, { clear = true }),
        buffer = args.buf,
        callback = function()
          local cursor = vim.api.nvim_win_get_cursor(0)
          local row, col = cursor[1] - 1, cursor[2]
          if current_word_range then
            if range_contains(current_word_range, row, col) then return end
            vim.lsp.buf.clear_references()
            current_word_range = nil
          end
          document_highlight(client, function(references)
            local word_range = nil
            if references then
              local cursor = vim.api.nvim_win_get_cursor(0)
              local row, col = cursor[1] - 1, cursor[2]
              for _, reference in ipairs(references) do
                if range_contains(reference.range, row, col) then
                  word_range = reference.range
                  break
                end
              end
              if word_range then
                current_word_range = word_range
                vim.lsp.util.buf_highlight_references(args.buf, references, client.offset_encoding)
              end
            end
          end)
        end,
        desc = "unset document highlight",
      })
    end
  end
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function()
    vim.lsp.log.set_level 'OFF'
    vim.lsp.inlay_hint.enable(true)
    vim.lsp.inline_completion.enable(true);

    local diagnostic_signs = require "papervim.diagnostic_signs"
    vim.diagnostic.config {
      signs = {
        text = { '', '', '', '' },
      },
      virtual_text = {
        prefix = '',
      },
      severity_sort = true,
      status = {
        format = function(counts)
          if #vim.lsp.get_clients { bufnr = 0 } == 0 then return "" end
          if #counts < 2 then
            if counts[1] == nil then counts[1] = 0 end
            if counts[2] == nil then counts[2] = 0 end
          end
          return vim
              .iter(pairs(counts))
              :map(function(severity, count)
                local hl = count ~= 0 and hl_map[severity] or "StatusLine"
                local sign = diagnostic_signs[severity]
                return " %#" .. hl .. "#" .. sign .. " " .. count
              end)
              :join('')
        end,
      },
    }
  end,
  once = true,
})
