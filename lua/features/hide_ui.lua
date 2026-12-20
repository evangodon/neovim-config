--- Toggles the editor chrome off for distraction-free writing.

local notify = require "util.notify"

local M = {}

--- Everything lualine owns; tabby owns tabline separately.
local lualine_places = { "statusline", "winbar" }

--- Option values from before hiding, so the toggle can put them back.
---@type { laststatus: integer, showtabline: integer, relativenumber: boolean }?
local saved = nil

---@return nil
local function hide()
  saved = {
    laststatus = vim.o.laststatus,
    showtabline = vim.o.showtabline,
    relativenumber = vim.o.relativenumber,
  }

  local ok_lualine, lualine = pcall(require, "lualine")
  if ok_lualine then
    lualine.hide({ place = lualine_places, unhide = false })
  end

  local ok_gitsigns, gitsigns = pcall(require, "gitsigns")
  if ok_gitsigns then
    gitsigns.toggle_signs(false)
  end

  if vim.fn.exists ":ScrollbarHide" == 2 then
    vim.cmd "ScrollbarHide"
  end

  vim.o.laststatus = 0
  vim.o.showtabline = 0
  vim.o.relativenumber = false
end

---@return nil
local function restore()
  local ok_lualine, lualine = pcall(require, "lualine")
  if ok_lualine then
    lualine.hide({ place = lualine_places, unhide = true })
  end

  local ok_gitsigns, gitsigns = pcall(require, "gitsigns")
  if ok_gitsigns then
    gitsigns.toggle_signs(true)
  end

  if vim.fn.exists ":ScrollbarShow" == 2 then
    vim.cmd "ScrollbarShow"
  end

  if saved then
    vim.o.laststatus = saved.laststatus
    vim.o.showtabline = saved.showtabline
    vim.o.relativenumber = saved.relativenumber
    saved = nil
  end
end

--- Hide the chrome, or bring it back when it is already hidden.
---@return nil
local function toggle()
  if saved then
    restore()
    notify.info "UI restored"
    return
  end

  hide()
  notify.info "UI hidden"
end

--- Register the chrome toggle command.
---@return nil
function M.setup()
  vim.api.nvim_create_user_command("HideUI", toggle, {
    desc = "Toggle the editor chrome",
  })
end

return M
