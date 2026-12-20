--- Open a project-wide find and replace.

---@return nil
local function setup_grug_far()
  require("grug-far").setup({
    keymaps = { close = { n = "q" }, replace = { n = "R" } },
  })
end

---@return nil
local function open_for_current_word()
  require("grug-far").open({ prefills = { search = vim.fn.expand "<cword>" } })
end

return {
  {
    "MagicDuck/grug-far.nvim",
    cmd = { "GrugFar" },
    keys = {
      {
        "<leader>fr",
        function()
          require("grug-far").open()
        end,
        desc = "Find and replace",
      },
      { "<leader>fw", open_for_current_word, mode = "v", desc = "Find and replace the current word" },
    },
    config = setup_grug_far,
  },
}
