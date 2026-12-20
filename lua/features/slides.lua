--- Presents the current file in a Kitty overlay with presenterm.

local kitty = require "util.kitty"
local notify = require "util.notify"

local M = {}

--- Optional presenterm configuration, used when it is present.
local presenterm_config = vim.fn.expand "~/.config/presenterm/config.yaml"

--- Arguments for presenterm, including its configuration when one exists.
---@return string[]
local function presenterm_args()
  local args = { "presenterm" }

  if vim.fn.filereadable(presenterm_config) == 1 then
    vim.list_extend(args, { "--config-file", presenterm_config })
  end

  return args
end

---@return nil
local function open()
  if vim.fn.executable "presenterm" == 0 then
    notify.error "presenterm is not installed"
    return
  end

  if not kitty.available() then
    notify.error "Slides need Kitty with remote control enabled"
    return
  end

  local args = { "launch", "--cwd=current", "--type=overlay" }
  vim.list_extend(args, presenterm_args())
  table.insert(args, vim.fn.expand "%:p")
  kitty.remote(args)
end

--- Register the presentation command.
---@return nil
function M.setup()
  vim.api.nvim_create_user_command("OpenSlides", open, {
    desc = "Present the current file in a Kitty overlay",
  })
end

return M
