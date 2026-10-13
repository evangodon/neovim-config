local M = {}

local git_cache = {}
local setup_done = false
local hidden = false

local superscript = {
  ["0"] = "⁰",
  ["1"] = "¹",
  ["2"] = "²",
  ["3"] = "³",
  ["4"] = "⁴",
  ["5"] = "⁵",
  ["6"] = "⁶",
  ["7"] = "⁷",
  ["8"] = "⁸",
  ["9"] = "⁹",
}

---@param value string
---@return string
local function to_superscript(value)
  return (value:gsub("%d", superscript))
end

---@param value string
---@param limit integer
---@return string
local function truncate(value, limit)
  if vim.fn.strdisplaywidth(value) <= limit then
    return value
  end

  return vim.fn.strcharpart(value, 0, limit - 1) .. "…"
end

---@param buffer integer
---@return string
local function buffer_name(buffer)
  local name = vim.api.nvim_buf_get_name(buffer)
  if name == "" then
    return "[No Name]"
  end

  return name
end

---@param buffer integer
---@return string
local function relative_name(buffer)
  local name = buffer_name(buffer)
  if name == "[No Name]" then
    return name
  end

  local relative = vim.fn.fnamemodify(name, ":~:.")
  local formatted = relative:gsub("/", " › ")
  return formatted
end

---@param buffer integer
---@return string
local function file_markers(buffer)
  local markers = ""
  if vim.bo[buffer].modified then
    markers = markers .. " [+]"
  end
  if vim.bo[buffer].readonly then
    markers = markers .. " [-]"
  end
  local name = vim.api.nvim_buf_get_name(buffer)
  if name ~= "" and vim.fn.filereadable(name) == 0 then
    markers = markers .. " [New]"
  end

  return markers
end

---@param buffer integer
---@return string
local function filename(buffer)
  return relative_name(buffer) .. file_markers(buffer)
end

---@param buffer integer
---@return string
local function lsp_count(buffer)
  local clients = vim.lsp.get_clients({ bufnr = buffer })
  local count = vim.tbl_count(clients)
  if count == 0 then
    return ""
  end

  return "" .. to_superscript(tostring(count))
end

---@param buffer integer
---@return string
local function grapple_tag(buffer)
  local ok, grapple = pcall(require, "grapple")
  if not ok or type(grapple.exists) ~= "function" or not grapple.exists(buffer) then
    return ""
  end

  local tag = grapple.name_or_index(buffer)
  if tag == nil then
    return ""
  end

  return " " .. to_superscript(tostring(tag))
end

---@param buffer integer
---@return string
local function git_segment(buffer)
  local state = git_cache[buffer]
  if not state or state.branch == "" then
    return ""
  end

  local diff = ""
  if state.added > 0 then
    diff = diff .. " " .. to_superscript(tostring(state.added))
  end
  if state.changed > 0 then
    diff = diff .. " " .. to_superscript(tostring(state.changed))
  end
  if state.removed > 0 then
    diff = diff .. " " .. to_superscript(tostring(state.removed))
  end

  return " " .. truncate(state.branch, 20) .. diff
end

---@return string
local function mode()
  return vim.fn.mode(1):sub(1, 1):upper()
end

---@return integer
local function statusline_window()
  local ok, window = pcall(vim.api.nvim_eval, "v:statusline_winid")
  if ok and type(window) == "number" and window > 0 and vim.api.nvim_win_is_valid(window) then
    return window
  end

  return vim.api.nvim_get_current_win()
end

---@param buffer integer
---@return string
local function statusline(buffer)
  local window = statusline_window()
  local active = window == vim.api.nvim_get_current_win()
  if not active then
    local cursor = vim.api.nvim_win_get_cursor(window)
    return string.format("%d:%d", cursor[1], cursor[2])
  end

  local parts = {
    mode(),
    git_segment(buffer),
    grapple_tag(buffer),
    "󱁐" .. to_superscript(tostring(vim.bo[buffer].shiftwidth)),
    lsp_count(buffer),
  }
  local visible = {}
  for _, part in ipairs(parts) do
    if part ~= "" then
      table.insert(visible, part)
    end
  end

  return table.concat(visible, "  ") .. "%=" .. vim.bo[buffer].filetype
end

---@return string
local function winbar()
  local window = statusline_window()
  local buffer = vim.api.nvim_win_get_buf(window)
  local inactive = window ~= vim.api.nvim_get_current_win()
  local highlight = inactive and "%#NormalNC#" or "%#WinBar#"
  return highlight .. filename(buffer) .. "%*"
end

---@param buffer integer
---@return string
local function git_root(buffer)
  local name = vim.api.nvim_buf_get_name(buffer)
  if name == "" then
    return ""
  end

  return vim.fn.fnamemodify(name, ":p:h")
end

---@param buffer integer
local function refresh_git(buffer)
  local root = git_root(buffer)
  if root == "" then
    git_cache[buffer] = nil
    return
  end

  vim.system({ "git", "-C", root, "rev-parse", "--show-toplevel" }, { text = true }, function(result)
    if result.code ~= 0 then
      git_cache[buffer] = nil
      vim.schedule(vim.cmd.redrawstatus)
      return
    end

    vim.system({ "git", "-C", root, "symbolic-ref", "--short", "HEAD" }, { text = true }, function(branch)
      vim.system({ "git", "-C", root, "diff", "--numstat" }, { text = true }, function(diff)
        local state = { branch = vim.trim(branch.stdout), added = 0, changed = 0, removed = 0 }
        for line in diff.stdout:gmatch "[^\n]+" do
          local added, removed = line:match "^(%d+)%s+(%d+)"
          if added and removed then
            state.added = state.added + tonumber(added)
            state.removed = state.removed + tonumber(removed)
          end
        end
        git_cache[buffer] = state
        vim.schedule(vim.cmd.redrawstatus)
      end)
    end)
  end)
end

local function redraw()
  vim.cmd.redrawstatus()
end

local function hide_ui()
  hidden = not hidden
  vim.o.laststatus = hidden and 0 or 3
  vim.o.showtabline = hidden and 0 or 2
  for _, window in ipairs(vim.api.nvim_list_wins()) do
    vim.wo[window].winbar = hidden and "" or "%{%v:lua.require('features.statusline')._winbar()%}"
  end
end

---@return string
function M._statusline()
  local window = statusline_window()
  return statusline(vim.api.nvim_win_get_buf(window))
end

---@return string
function M._winbar()
  return winbar()
end

function M.setup()
  if setup_done then
    return
  end
  setup_done = true

  vim.o.statusline = "%{%v:lua.require('features.statusline')._statusline()%}"
  vim.o.winbar = "%{%v:lua.require('features.statusline')._winbar()%}"
  vim.api.nvim_create_user_command("HideUI", hide_ui, { nargs = 0 })

  local group = vim.api.nvim_create_augroup("config_statusline", { clear = true })
  vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "FocusGained" }, {
    group = group,
    callback = function(args)
      refresh_git(args.buf)
      redraw()
    end,
  })
  vim.api.nvim_create_autocmd({ "ModeChanged", "WinEnter", "WinLeave", "DiagnosticChanged", "OptionSet" }, {
    group = group,
    pattern = "*",
    callback = redraw,
  })
  vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
    group = group,
    callback = redraw,
  })
end

return M
