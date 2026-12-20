local layout = require "util.layout"

return {
  {
    "nvim-tree/nvim-tree.lua",
    version = "v1.18",
    lazy = false,
    init = function()
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
    end,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      {
        "<leader>e",
        function()
          if vim.api.nvim_buf_get_name(0):match "NvimTree" then
            return
          end

          require("nvim-tree.api").tree.toggle({ focus = false })
        end,
        desc = "Toggle file tree",
      },
    },
    config = function()
      local api = require "nvim-tree.api"

      local function on_attach(buffer)
        api.map.on_attach.default(buffer)
        vim.keymap.del("n", "<C-t>", { buffer = buffer })

        local function opts(description)
          return {
            buffer = buffer,
            desc = "nvim-tree: " .. description,
            noremap = true,
            nowait = true,
            silent = true,
          }
        end

        vim.keymap.set("n", "h", api.node.navigate.parent_close, opts "Close directory")
        vim.keymap.set("n", "l", api.node.open.edit, opts "Open")
        vim.keymap.set("n", "v", api.node.open.vertical, opts "Open: vertical split")
      end

      require("nvim-tree").setup({
        on_attach = on_attach,
        disable_netrw = true,
        hijack_netrw = true,
        hijack_directories = {
          enable = true,
          auto_open = true,
        },
        diagnostics = {
          enable = true,
          icons = {
            hint = "•",
            info = "•",
            warning = "•",
            error = "•",
          },
        },
        filters = {
          dotfiles = false,
          custom = { ".git" },
          exclude = { ".gitattributes", ".github", ".gitignore", "lazygit" },
        },
        git = {
          enable = true,
          timeout = 500,
        },
        renderer = {
          root_folder_label = false,
          group_empty = true,
          icons = {
            git_placement = "before",
            glyphs = {
              default = "",
              symlink = "",
              git = {
                unstaged = "u",
                staged = "S",
                unmerged = "",
                renamed = "➜",
                deleted = "",
                untracked = "U",
                ignored = "◌",
              },
              folder = {
                default = "󰉋 ",
                open = "  ",
                empty = " ",
                empty_open = "  ",
                symlink = "",
              },
            },
          },
        },
        update_focused_file = {
          enable = true,
          update_root = {
            enable = false,
          },
        },
        view = {
          side = "left",
          width = layout.filetree_width,
        },
      })
    end,
  },
}
