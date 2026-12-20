--- Formatting via conform.nvim with an LSP fallback and a format-on-save toggle.

local notify = require "util.notify"

---@type boolean
local format_on_save_enabled = true

---@return nil
local function toggle_format_on_save()
  format_on_save_enabled = not format_on_save_enabled
  notify.info("Format on save: " .. (format_on_save_enabled and "enabled" or "disabled"))
end

---@return table
local function build_opts()
  return {
    formatters_by_ft = {
      css = { "prettierd", "prettier", stop_after_first = true },
      go = { "gofmt" },
      html = { "prettierd", "prettier", stop_after_first = true },
      javascript = { "prettierd", "prettier", stop_after_first = true },
      javascriptreact = { "prettierd", "prettier", stop_after_first = true },
      json = { "prettierd", "prettier", stop_after_first = true },
      jsonc = { "prettierd", "prettier", stop_after_first = true },
      lua = { "stylua" },
      markdown = { "prettierd", "prettier", stop_after_first = true },
      ruby = { "rubocop" },
      sh = { "shfmt" },
      typescript = { "prettierd", "prettier", stop_after_first = true },
      typescriptreact = { "prettierd", "prettier", stop_after_first = true },
      yaml = { "prettierd", "prettier", stop_after_first = true },
    },
    format_on_save = function()
      if not format_on_save_enabled then
        return nil
      end

      return {
        timeout_ms = 500,
        lsp_format = "fallback",
      }
    end,
  }
end

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo", "FormatToggle" },
    init = function()
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
      vim.api.nvim_create_user_command("FormatToggle", toggle_format_on_save, {
        desc = "Toggle format on save",
      })
    end,
    opts = build_opts,
  },
}
