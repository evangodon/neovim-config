--- Where errors are recorded.

local M = {}

local log_dir = vim.fn.stdpath "log"

--- Record every message, because Lua errors and tracebacks are written nowhere else.
---@return nil
function M.setup()
  vim.fn.mkdir(log_dir, "p")
  vim.o.verbosefile = log_dir .. "/messages.log"
end

--- Record notifications too, which bypass the message system once a notifier claims `vim.notify`.
---@return nil
function M.setup_notify()
  require("util.notify").install()
end

return M
