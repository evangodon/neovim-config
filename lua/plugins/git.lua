local function launch_lazygit()
  if vim.fn.executable "lazygit" == 0 then
    vim.notify("lazygit is not installed", vim.log.levels.WARN)
    return
  end

  vim.cmd "botright split | terminal lazygit"
  vim.cmd "startinsert"
end

local function diff_against_parent()
  require("gitsigns").diffthis "~"
end

local function setup_gitsigns()
  local gitsigns = require "gitsigns"

  gitsigns.setup({
    signs = {
      add = { text = "│" },
      change = { text = "│" },
      delete = { text = "-" },
      topdelete = { text = "‾" },
      changedelete = { text = "│" },
      untracked = { text = "┆" },
    },
    signs_staged = {
      add = { text = "│" },
      change = { text = "│" },
      delete = { text = "-" },
      topdelete = { text = "‾" },
      changedelete = { text = "│" },
      untracked = { text = "┆" },
    },
    signcolumn = true,
    numhl = false,
    linehl = false,
    word_diff = false,
    watch_gitdir = {
      interval = 1000,
      follow_files = true,
    },
    attach_to_untracked = true,
    current_line_blame = false,
    current_line_blame_opts = {
      virt_text = true,
      virt_text_pos = "eol",
      delay = 1000,
      ignore_whitespace = false,
    },
    sign_priority = 6,
    update_debounce = 100,
    max_file_length = 40000,
    preview_config = {
      border = "single",
      style = "minimal",
      relative = "cursor",
      row = 0,
      col = 1,
    },
    on_attach = function(buffer)
      local function map(lhs, rhs, description)
        vim.keymap.set("n", lhs, rhs, { buffer = buffer, desc = description })
      end

      map("]c", function()
        if vim.wo.diff then
          vim.cmd.normal({ "]c", bang = true })
        else
          gitsigns.nav_hunk "next"
        end
      end, "Next git hunk")
      map("[c", function()
        if vim.wo.diff then
          vim.cmd.normal({ "[c", bang = true })
        else
          gitsigns.nav_hunk "prev"
        end
      end, "Previous git hunk")
      map("<leader>gp", gitsigns.preview_hunk, "Preview git hunk")
      map("<leader>gb", gitsigns.toggle_current_line_blame, "Toggle git blame")
      map("<leader>gr", gitsigns.reset_hunk, "Reset git hunk")
      map("<leader>gd", gitsigns.diffthis, "Show git diff")
      map("<leader>gD", diff_against_parent, "Diff against parent")
      map("<leader>gl", launch_lazygit, "Open lazygit")
    end,
  })
end

return {
  {
    "lewis6991/gitsigns.nvim",
    event = "BufReadPre",
    config = setup_gitsigns,
  },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<CR>", desc = "Open git diff view" },
      { "<leader>gh", "<cmd>DiffviewFileHistory<CR>", desc = "Open git history" },
    },
  },
  {
    "almo7aya/openingh.nvim",
    init = function()
      -- The commands only accept a register argument when this is set before they are created.
      vim.g.openingh_copy_to_register = true
    end,
    cmd = { "OpenInGHFile", "OpenInGHFileLines" },
    keys = {
      { "<leader>gO", "<cmd>OpenInGHFile<CR>", desc = "Open file in GitHub" },
      { "<leader>gO", "<cmd>OpenInGHFileLines<CR>", desc = "Open lines in GitHub", mode = "x" },
      { "<leader>go", "<cmd>OpenInGHFile+<CR>", desc = "Copy GitHub file link" },
      { "<leader>go", "<cmd>OpenInGHFileLines+<CR>", desc = "Copy GitHub lines link", mode = "x" },
    },
  },
}
