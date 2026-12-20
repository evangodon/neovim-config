--- Copy a visual selection through the terminal, which also works over ssh.

local notify = require "util.notify"

---@return nil
local function copy_selection()
  vim.cmd 'noautocmd normal! "oy'
  vim.cmd "OSCYankRegister o"
  notify.info(vim.fn.getreg "o")
end

return {
  {
    "ojroques/vim-oscyank",
    branch = "main",
    event = "VeryLazy",
    cmd = { "OSCYankRegister" },
    keys = {
      { "Y", copy_selection, mode = "x", desc = "Copy the selection to the system clipboard" },
      { "<C-c>", copy_selection, mode = "x", desc = "Copy the selection to the system clipboard" },
    },
  },
}
