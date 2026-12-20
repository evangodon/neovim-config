--- Buffer helpers.

local M = {}

--- Return every valid, listed buffer handle.
---@return integer[]
function M.listed()
  return vim.tbl_filter(function(buf)
    if not buf or buf < 1 then
      return false
    end

    return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted
  end, vim.api.nvim_list_bufs())
end

--- Delete every listed buffer except the current one, keeping modified ones.
---@return nil
function M.close_all_but_current()
  local current = vim.api.nvim_get_current_buf()
  ---@type string[]
  local skipped = {}

  for _, buf in ipairs(M.listed()) do
    if buf ~= current and vim.api.nvim_buf_is_valid(buf) then
      if vim.bo[buf].modified then
        table.insert(skipped, vim.fn.bufname(buf))
      else
        vim.api.nvim_buf_delete(buf, {})
      end
    end
  end

  if #skipped > 0 then
    require("util.notify").warn("Kept modified buffers: " .. table.concat(skipped, ", "))
  end
end

--- Close the current buffer, moving to the previous one first when others remain.
---@return nil
function M.close_buffer()
  local shown = M.listed()
  if #shown == 0 then
    return
  end

  local target = vim.api.nvim_get_current_buf()
  if #shown > 1 then
    vim.cmd "bprevious"
  end

  if vim.bo[target].modified then
    local name = vim.api.nvim_buf_get_name(target)
    local choice = vim.fn.confirm("Delete modified buffer " .. name .. "?", "&Yes\n&No", 2)
    if choice ~= 1 then
      return
    end
  end

  vim.api.nvim_buf_delete(target, { force = true })
end

return M
