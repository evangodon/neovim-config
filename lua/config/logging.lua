--- Where errors and notifications are recorded.

local M = {}

local log_dir = vim.fn.stdpath "log"

---@type table<string, integer>
local log_levels = {
  trace = vim.log.levels.TRACE,
  debug = vim.log.levels.DEBUG,
  info = vim.log.levels.INFO,
  warn = vim.log.levels.WARN,
  error = vim.log.levels.ERROR,
}

--- Resolve the log level from `NVIM_LOG_LEVEL`, defaulting to `INFO`.
---@return integer
local function resolve_level()
  local configured = os.getenv "NVIM_LOG_LEVEL"
  if not configured or configured == "" then
    return vim.log.levels.INFO
  end

  return log_levels[configured:lower()] or vim.log.levels.INFO
end

---@type vim.Log?
local shared_logger = nil

--- Return the shared `nvim-2027` file logger, creating it once on demand.
---@return vim.Log
function M.get_logger()
  if not shared_logger then
    shared_logger = vim.log.new({ name = "nvim-2027", level = resolve_level() })
  end

  return shared_logger
end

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
