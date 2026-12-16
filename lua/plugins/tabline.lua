return {
  {
    "nanozuki/tabby.nvim",
    event = "VimEnter",
    opts = function()
      local string_util = require "util.string"

      local theme = {
        fill = "TabLineFill",
        current_tab = "TabLineSel",
        tab = "TabLine",
        win = "TabLine",
        logo = "TabLineLogo",
        header_neo = "TabLineHeaderNeo",
        header_vim = "TabLineHeaderVim",
      }
      local logo = { "   ", hl = theme.logo }
      local tree_separator = "   "
      local function tree_width()
        local ok, api = pcall(require, "nvim-tree.api")
        if not ok then
          return 0
        end

        local window = api.tree.winid()
        if not window or not vim.api.nvim_win_is_valid(window) then
          return 0
        end

        return vim.api.nvim_win_get_width(window)
      end

      local function buffer_padding(tab_count, width)
        if width == 0 then
          return " "
        end

        local header_width = vim.fn.strdisplaywidth "   Neo vim"
        local separator_width = vim.fn.strdisplaywidth(tree_separator)
        local tab_width = tab_count > 1 and tab_count * vim.fn.strdisplaywidth " ¹" or 0
        local marker_width = vim.fn.strdisplaywidth "  "
        local padding = width
          + vim.fn.strdisplaywidth(tree_separator)
          - header_width
          - separator_width
          - tab_width
          - marker_width

        return string.rep(" ", math.max(0, padding))
      end

      ---@return string
      local function folder_name()
        local cwd = vim.fn.getcwd()
        local name = vim.fn.fnamemodify(cwd, ":t")
        return name ~= "" and name or cwd
      end

      return {
        line = function(line)
          local width = tree_width()

          local header = width > 0
              and {
                logo,
                { "Neo", hl = theme.header_neo },
                { "vim", hl = theme.header_vim },
              }
            or { logo }

          local bufs = line.bufs().filter(function(buf)
            return not buf.name():match "NvimTree"
          end)

          return {
            header,
            line.sep(width > 0 and tree_separator or " ", theme.tab, theme.fill),
            (#line.tabs().tabs > 1) and line.tabs().foreach(function(tab)
              return {
                line.sep(" ", theme.tab, theme.fill),
                tab.is_current() and "" or "",
                string_util.digits_to_superscript(tab.number()),
                line.sep("", theme.win, theme.fill),
                hl = theme.fill,
                margin = "",
              }
            end) or "",
            #bufs.bufs > 0 and buffer_padding(#line.tabs().tabs, width) or "",
            line.truncate_point(),
            bufs.foreach(function(buf)
              local highlight = buf.is_current() and theme.current_tab or theme.tab

              return {
                line.sep("", highlight, theme.fill),
                { "▉ ", hl = highlight },
                buf.name(),
                buf.is_changed() and "˖" or "",
                " ",
                line.sep(" ", highlight, theme.fill),
                hl = highlight,
                margin = "",
              }
            end),
            line.spacer(),
            { " 󰉋 ", hl = theme.logo },
            { folder_name() .. " ", hl = theme.tab },
            hl = theme.fill,
          }
        end,
      }
    end,
  },
}
