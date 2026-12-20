--- Highlight group helpers.

local M = {}

--- Return a hex color attribute for a highlight group, resolving links.
---@param group string Highlight group name.
---@param attr string Attribute name starting with `"fg"` or `"bg"` (for example `"fg#"` or `"bg#"`).
---@return string
function M.get(group, attr)
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  local key = attr:sub(1, 2)
  local value = hl[key]
  if type(value) == "number" then
    return string.format("#%06x", value)
  end

  return "NONE"
end

return M
