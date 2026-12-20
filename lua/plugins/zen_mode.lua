local kitty = require "util.kitty"

--- Hide the scrollbar and the git signs while zen mode is open, and restore them after.
---@return nil
local function setup_zen_mode()
  local kitty_font = vim.api.nvim_create_augroup("KittyFontReset", { clear = true })

  require("zen-mode").setup({
    window = {
      backdrop = 1,
      width = 120,
      height = 30,
    },
    plugins = {
      gitsigns = { enabled = false },
      kitty = {
        enabled = false,
        font = "+4",
      },
    },
    on_open = function()
      vim.cmd "ScrollbarHide"

      local gitsigns = require "gitsigns"
      gitsigns.toggle_signs(false)

      kitty.remote({ "set-font-size", "+2" })

      vim.keymap.set("n", "q", "<cmd>close<CR>", { desc = "Close zen mode" })
      vim.api.nvim_create_autocmd("VimLeavePre", {
        group = kitty_font,
        desc = "Reset the Kitty font size when Neovim exits",
        callback = function()
          kitty.remote({ "set-font-size", "0" })
        end,
      })
    end,
    on_close = function()
      vim.cmd "ScrollbarShow"

      local gitsigns = require "gitsigns"
      gitsigns.toggle_signs(true)

      kitty.remote({ "set-font-size", "0" })

      vim.keymap.set("n", "q", "<Nop>", { desc = "Disable recording" })
      vim.api.nvim_clear_autocmds({ group = kitty_font })
    end,
  })
end

return {
  {
    "folke/zen-mode.nvim",
    cmd = { "ZenMode" },
    keys = {
      { "<leader>Z", "<cmd>noautocmd ZenMode<CR>", desc = "Toggle zen mode" },
    },
    config = setup_zen_mode,
  },
}
