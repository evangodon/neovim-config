--- Opens a help topic in a single window.

local M = {}

---@param args { args: string }
---@return nil
local function open(args)
  vim.cmd.help(args.args)
  vim.cmd.only()
end

--- Register the help command.
---@return nil
function M.setup()
  vim.api.nvim_create_user_command("Help", open, {
    nargs = 1,
    complete = "help",
    desc = "Open a help topic in a single window",
  })
end

return M
