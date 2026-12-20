--- Kitty terminal integration, which is a no-op anywhere else.

local notify = require "util.notify"

local M = {}

--- Whether Kitty's remote control can be reached from this Neovim.
---@return boolean
function M.available()
  return vim.env.KITTY_WINDOW_ID ~= nil and vim.fn.executable "kitty" == 1
end

--- Run a `kitty @` remote control subcommand.
---@param args string[] Arguments passed after `kitty @`
---@return nil
function M.remote(args)
  if not M.available() then
    return
  end

  vim.system({ "kitty", "@", table.unpack(args) }, { text = true }, function(result)
    if result.code == 0 then
      return
    end

    local reason = vim.trim(result.stderr or "")
    notify.warn(reason ~= "" and reason or "kitty remote control failed")
  end)
end

return M
