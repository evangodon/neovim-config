--- Opens a markdown scratch buffer that survives closing its window.

local M = {}

--- Buffer name of the scratch buffer.
local name = "scratch.md"

--- Return the scratch buffer, creating it the first time.
---@return integer
local function scratch_buffer()
  local existing = vim.fn.bufnr(name)
  if existing ~= -1 and vim.api.nvim_buf_is_valid(existing) then
    return existing
  end

  local buf = vim.api.nvim_create_buf(true, true)
  vim.api.nvim_buf_set_name(buf, name)
  vim.bo[buf].filetype = "markdown"
  return buf
end

--- Open the scratch buffer in the current window.
---@return nil
local function open()
  vim.api.nvim_win_set_buf(0, scratch_buffer())
end

--- Register the scratch buffer command.
---@return nil
function M.setup()
  vim.api.nvim_create_user_command("Scratch", open, {
    desc = "Open the markdown scratch buffer",
  })
end

return M
