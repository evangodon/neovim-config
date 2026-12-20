return {
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    init = function()
      vim.api.nvim_create_user_command("ShowNotifications", function()
        Snacks.notifier.show_history()
      end, {})
    end,
    config = function(_, opts)
      require("snacks").setup(opts)
      -- Snacks claims `vim.notify` in its own setup, so the logging override goes on afterwards.
      require("config.logging").setup_notify()
    end,
    opts = {
      explorer = { enabled = false },
      notifier = {
        enabled = true,
        level = vim.log.levels.TRACE,
        timeout = 3000,
        style = "compact",
      },
    },
  },
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
    },
    opts = {
      cmdline = {
        enabled = true,
        view = "cmdline_popup",
        opts = {
          position = {
            row = "50%",
            col = "50%",
          },
          size = {
            width = 60,
            height = "auto",
          },
        },
      },
      popupmenu = {
        enabled = true,
        backend = "nui",
      },
      messages = {
        enabled = false,
      },
      notify = {
        enabled = false,
      },
      presets = {
        command_palette = true,
      },
    },
  },
}
