return {
  {
    "saghen/blink.cmp",
    branch = "main",
    lazy = false,
    dependencies = {
      {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
          library = {
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          },
        },
      },
      "saghen/blink.lib",
      "rafamadriz/friendly-snippets",
    },
    build = function()
      if vim.fn.executable "cargo" == 1 then
        require("blink.cmp").build():pwait()
      end
    end,
    opts = function()
      return {
        enabled = function()
          return not vim.list_contains({ "DressingInput" }, vim.bo.filetype) and vim.bo.buftype ~= "prompt"
        end,
        keymap = {
          preset = "default",
          ["<C-k>"] = { "select_prev", "fallback" },
          ["<C-j>"] = { "select_next", "fallback" },
          ["<Tab>"] = { "select_next", "fallback" },
          ["<S-Tab>"] = { "select_prev", "fallback" },
          ["<CR>"] = { "accept", "fallback" },
        },
        completion = {
          documentation = {
            auto_show = true,
            auto_show_delay_ms = 300,
          },
          menu = {
            border = "rounded",
          },
        },
        fuzzy = {
          implementation = "prefer_rust_with_warning",
        },
        snippets = {
          preset = "default",
        },
        sources = {
          default = {
            "lsp",
            "path",
            "snippets",
            "buffer",
          },
          providers = {
            snippets = {
              max_items = 5,
              min_keyword_length = 2,
            },
            lazydev = {
              module = "lazydev.integrations.blink",
              score_offset = 100,
            },
          },
          per_filetype = {
            lua = {
              inherit_defaults = true,
              "lazydev",
            },
          },
        },
      }
    end,
    config = function(_, opts)
      local blink = require "blink.cmp"

      vim.lsp.config("*", {
        capabilities = blink.get_lsp_capabilities(),
      })
      blink.setup(opts)
    end,
  },
}
