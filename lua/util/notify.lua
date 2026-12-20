--- Notifications, via snacks when loaded and `vim.notify` otherwise.

local M = {}

---@alias UtilNotifyLevel "trace"|"debug"|"info"|"warn"|"error"

local logger = vim.log.new({ name = "nvim-2027", level = vim.log.levels.TRACE })

--- The handler in place before any notifier plugin replaced it, so recording never recurses.
local builtin_notify = vim.notify

---@type table<UtilNotifyLevel, integer>
local levels = {
  trace = vim.log.levels.TRACE,
  debug = vim.log.levels.DEBUG,
  info = vim.log.levels.INFO,
  warn = vim.log.levels.WARN,
  error = vim.log.levels.ERROR,
}

---@type table<integer, UtilNotifyLevel>
local methods = {
  [vim.log.levels.TRACE] = "trace",
  [vim.log.levels.DEBUG] = "debug",
  [vim.log.levels.INFO] = "info",
  [vim.log.levels.WARN] = "warn",
  [vim.log.levels.ERROR] = "error",
}

--- Return the snacks notifier, checked as both a global and a module.
---@return table|nil
local function resolve_snacks()
  local global = rawget(_G, "Snacks")
  if type(global) == "table" and type(global.notifier) == "table" then
    return global.notifier
  end

  local ok, module = pcall(require, "snacks")
  if ok and type(module) == "table" and type(module.notifier) == "table" then
    return module.notifier
  end

  return nil
end

--- Hand a message to the display path without routing it back through `vim.notify`.
---@param message string
---@param level integer
---@param opts? table
---@return nil
local function display(message, level, opts)
  local snacks = resolve_snacks()
  if snacks and type(snacks.notify) == "function" then
    snacks.notify(message, level, opts)
    return
  end

  builtin_notify(message, level, opts)
end

--- Send a notification at the given level.
---@param level UtilNotifyLevel
---@param message string
---@param opts? table
---@return nil
function M.notify(level, message, opts)
  if vim.in_fast_event() then
    vim.schedule(function()
      M.notify(level, message, opts)
    end)
    return
  end

  logger[level](message)
  display(message, levels[level], opts)
end

---@param message string
---@param level? integer
---@param opts? table
---@return nil
local function record(message, level, opts)
  M.notify(methods[level or vim.log.levels.INFO] or "info", message, opts)
end

--- Take over `vim.notify`, so plugin and language server notifications are recorded too.
---@return nil
function M.install()
  vim.notify = record
end

---@param message string
---@param opts? table
---@return nil
function M.debug(message, opts)
  M.notify("debug", message, opts)
end

---@param message string
---@param opts? table
---@return nil
function M.info(message, opts)
  M.notify("info", message, opts)
end

---@param message string
---@param opts? table
---@return nil
function M.warn(message, opts)
  M.notify("warn", message, opts)
end

---@param message string
---@param opts? table
---@return nil
function M.error(message, opts)
  M.notify("error", message, opts)
end

--- Pretty-print any value at info level.
---@param value any
---@return nil
function M.inspect(value)
  M.info(vim.inspect(value))
end

return M
