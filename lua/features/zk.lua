--- Daily notes in the work zk notebook.

local notify = require "util.notify"

local M = {}

--- Directory of daily notes, relative to the notebook root.
local daily_dir = "./Log/daily"

--- Notebook group that generates the daily notes.
local daily_group = "daily"

--- Resolve today's daily note, creating it from the zk template when it is missing.
---@param on_path fun(path: string)
---@return nil
local function resolve_daily(on_path)
  local notebook = vim.env.WORK_NOTES_DIR
  if not notebook or notebook == "" then
    notify.error "WORK_NOTES_DIR is not set, so the daily notes cannot be located"
    return
  end

  local cmd = {
    "zk",
    "new",
    "--no-input",
    "--working-dir=" .. notebook,
    "--group",
    daily_group,
    daily_dir,
    "--print-path",
  }

  vim.system(cmd, { text = true }, function(result)
    vim.schedule(function()
      if result.code ~= 0 then
        local reason = vim.trim(result.stderr or "")
        notify.error(reason ~= "" and reason or "zk failed to create today's note")
        return
      end

      local path = vim.trim(result.stdout or "")
      if path == "" then
        notify.error "zk did not report a path for today's note"
        return
      end

      on_path(path)
    end)
  end)
end

--- Open today's daily note in the current window, unless it is already the current buffer.
---@return nil
local function open_daily()
  if vim.fn.executable "zk" == 0 then
    notify.error "zk is not installed, so the daily note cannot be created"
    return
  end

  resolve_daily(function(path)
    local current = vim.api.nvim_buf_get_name(0)
    if current ~= "" and vim.fs.normalize(current) == vim.fs.normalize(path) then
      notify.info "Already on today's daily note"
      return
    end

    if vim.bo.modified then
      notify.warn "Write the current buffer before switching to today's daily note"
      return
    end

    vim.cmd("edit " .. vim.fn.fnameescape(path))
  end)
end

--- Register the daily note command.
---@return nil
function M.setup()
  vim.api.nvim_create_user_command("ZKDaily", open_daily, {
    desc = "Open today's zk daily note",
  })
end

return M
