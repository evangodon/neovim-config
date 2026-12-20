--- Copy a visual selection through OSC 52, which also works over SSH.

local M = {}

---@return nil
local function copy_selection()
  vim.cmd 'noautocmd normal! "oy'
  local text = vim.fn.getreg "o"
  if text == "" then
    return
  end

  local lines = vim.split(text, "\n", { plain = true })
  require("vim.ui.clipboard.osc52").copy "+"(lines)
end

--- Register the OSC 52 visual copy mappings.
---@return nil
function M.setup()
  vim.keymap.set("x", "Y", copy_selection, { desc = "Copy the selection to the system clipboard" })
  vim.keymap.set("x", "<C-c>", copy_selection, { desc = "Copy the selection to the system clipboard" })
end

return M
