--- Show a scrollbar with cursor, git, and change marks.

---@return nil
local function setup_scrollbar()
  require("scrollbar").setup({
    providers = { gitsigns = true },
    marks = {
      Cursor = { text = { "•" } },
      GitAdd = { text = { "│" } },
      GitChange = { text = { "│" } },
      GitDelete = { text = { "▁" } },
    },
    exclude = {
      filetypes = { NvimTree = true },
    },
    scrollbar = {
      visibility = "active",
    },
  })
end

return {
  {
    "petertriho/nvim-scrollbar",
    event = "BufReadPre",
    cmd = { "ScrollbarHide", "ScrollbarShow" },
    config = setup_scrollbar,
  },
}
