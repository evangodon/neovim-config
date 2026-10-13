---@return boolean
local function hide_in_width()
  return vim.fn.winwidth(0) > 80
end

---@return string
local function spaces()
  return "󱁐" .. require("util.string").digits_to_superscript(vim.bo.shiftwidth)
end

---@return string
local function lsp_status()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if vim.tbl_isempty(clients) then
    return ""
  end

  return "" .. require("util.string").digits_to_superscript(vim.tbl_count(clients))
end

---@return string
local function format_filename(value)
  return value:gsub("/", " › ")
end

local filename = {
  "filename",
  path = 1,
  symbols = {
    modified = "[+]",
    readonly = "[-]",
    unnamed = "[No Name]",
    newfile = "[New]",
  },
  color = "WinBar",
  fmt = format_filename,
}

local M = {
  "nvim-lualine/lualine.nvim",
  lazy = false,
}

---@return nil
function M.config()
  local lualine = require "lualine"
  lualine.setup({
    options = {
      icons_enabled = true,
      theme = "auto",
      component_separators = { left = "", right = "" },
      section_separators = { left = "", right = "" },
      disabled_filetypes = { statusline = { "dashboard", "NvimTree", "Outline" }, winbar = { "NvimTree", "alpha" } },
      always_divide_middle = true,
    },
    extensions = { "symbols-outline", "toggleterm" },
    sections = {
      lualine_a = { { "mode", icons_enabled = true } },
      lualine_b = {
        {
          "branch",
          icon = "",
          fmt = function(value)
            return require("util.string").truncate(value, 20)
          end,
        },
      },
      lualine_c = {
        {
          "diff",
          symbols = { added = "", modified = "", removed = "" },
          fmt = function(value)
            return value:gsub("%d", "")
          end,
          cond = hide_in_width,
          colored = true,
          diff_color = { added = "DiffAdd", modified = "DiffChange", removed = "DiffDelete" },
        },
      },
      lualine_x = {
        spaces,
        {
          lsp_status,
          on_click = function(_, button)
            if button == "l" then
              vim.cmd "LspStatus"
            end
          end,
        },
      },
      lualine_y = { { "filetype", icons_enabled = true, icon = nil, colored = false } },
    },
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = {},
      lualine_x = { "location" },
      lualine_y = {},
      lualine_z = {},
    },
    tabline = {},
    winbar = {
      lualine_a = {},
      lualine_b = { filename },
      lualine_c = {},
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    },
    inactive_winbar = {
      lualine_a = {},
      lualine_b = { vim.tbl_extend("force", filename, { color = "NormalNC" }) },
      lualine_c = {},
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    },
  })
end

return M
