--- Reads the local `.env` file that other features take paths from.

local notify = require "util.notify"

local M = {}

--- File holding the values, next to this configuration.
local env_file = vim.fn.stdpath "config" .. "/.env"

--- Values read from the file, cached because the file changes rarely.
---@type table<string, string>
local values = {}

--- Track whether a load has already been attempted so missing files are not reported repeatedly.
---@type boolean
local loaded = false

--- Read and parse every `KEY="value"` line.
---@return table<string, string>
local function read()
  local file = io.open(env_file, "r")
  if not file then
    notify.error("Cannot read " .. env_file)
    return {}
  end

  local parsed = {}
  for line in file:lines() do
    local key, value = line:match '^%s*([%a_][%w_]*)%s*=%s*"(.-)"%s*$'
    if key then
      parsed[key] = value
    end
  end

  file:close()
  return parsed
end

---@return nil
local function load()
  if loaded then
    return
  end

  loaded = true
  values = read()
end

--- Return the value of a key, or an empty string when it is missing.
---@param key string
---@return string
function M.get(key)
  load()

  local value = values[key]
  if value == nil then
    notify.error(key .. " is not set in " .. env_file)
    return ""
  end

  return value
end

--- Show every value, for diagnosing a missing one.
---@return nil
function M.print()
  load()
  notify.inspect(values)
end

--- Register the environment command.
---@return nil
function M.setup()
  vim.api.nvim_create_user_command("PrintEnvValues", M.print, {
    desc = "Show the values read from .env",
  })
end

return M
