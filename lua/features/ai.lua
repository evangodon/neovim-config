--- A tab with a prompt buffer whose reply streams into an output buffer.

local notify = require "util.notify"

local M = {}

--- Buffer name of the prompt.
local prompt_name = "[AI Prompt]"

--- Buffer name of the reply.
local output_name = "[AI Output]"

---@type integer?
local prompt_buf = nil

---@type integer?
local output_buf = nil

--- Whether a conversation is running, which makes mods continue the last one.
local conversation_started = false

--- Output received but not yet ended by a newline.
local pending = ""

--- Create an unlisted scratch buffer.
---@param name string
---@param filetype? string
---@return integer
local function create_buffer(name, filetype)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(buf, name)

  if filetype then
    vim.bo[buf].filetype = filetype
  end

  return buf
end

--- Append finished lines to the output buffer.
---@param lines string[]
---@return nil
local function insert_lines(lines)
  if #lines == 0 then
    return
  end

  vim.schedule(function()
    if output_buf and vim.api.nvim_buf_is_valid(output_buf) then
      vim.api.nvim_buf_set_lines(output_buf, -1, -1, false, lines)
    end
  end)
end

--- Append streamed reply text, holding back the last partial line.
--- Only Lua string functions run here, because this is a fast event callback.
---@param err? string Read error, which ends the stream.
---@param data? string Text received.
---@return nil
local function append_output(err, data)
  if err or not data or data == "" then
    return
  end

  pending = pending .. data

  local lines = {}
  for line in pending:gmatch "([^\n]*)\n" do
    table.insert(lines, (line:gsub("([%.?!])%s%s+", "%1 ")))
  end

  local cut = pending:match ".*()\n"
  pending = cut and pending:sub(cut + 1) or ""

  insert_lines(lines)
end

--- Append error text, tagging every line.
---@param err? string Read error, which ends the stream.
---@param data? string Text received.
---@return nil
local function append_error(err, data)
  if err or not data or data == "" then
    return
  end

  local lines = {}
  for line in data:gmatch "[^\n]+" do
    table.insert(lines, "[stderr] " .. line)
  end

  insert_lines(lines)
end

--- Empty the prompt buffer and return to insert mode.
---@return nil
local function clear_prompt()
  if not prompt_buf or not vim.api.nvim_buf_is_valid(prompt_buf) then
    return
  end

  vim.api.nvim_buf_set_lines(prompt_buf, 0, -1, false, {})
  vim.cmd.startinsert()
end

--- Send the prompt to mods and stream the reply into the output buffer.
---@return nil
local function send_prompt()
  if not prompt_buf or not output_buf then
    notify.error "Open the AI tab before sending a prompt"
    return
  end

  if not vim.api.nvim_buf_is_valid(prompt_buf) or not vim.api.nvim_buf_is_valid(output_buf) then
    notify.error "The AI buffers are no longer open"
    return
  end

  local prompt = vim.trim(table.concat(vim.api.nvim_buf_get_lines(prompt_buf, 0, -1, false), "\n"))
  if prompt == "" then
    notify.error "The prompt is empty"
    return
  end

  if vim.fn.executable "mods" == 0 then
    notify.error "mods is not installed"
    return
  end

  local cmd = { "mods", "--quiet", "--raw" }
  if conversation_started then
    table.insert(cmd, "--continue-last")
  end

  pending = ""
  vim.bo[output_buf].modifiable = true
  vim.api.nvim_buf_set_lines(output_buf, 0, -1, false, {})

  vim.system(cmd, {
    text = true,
    stdin = prompt,
    stdout = append_output,
    stderr = append_error,
  }, function()
    vim.schedule(function()
      if pending ~= "" then
        insert_lines({ pending })
        pending = ""
      end

      if output_buf and vim.api.nvim_buf_is_valid(output_buf) then
        vim.bo[output_buf].modifiable = false
      end

      conversation_started = true
    end)
  end)
end

--- Open the prompt and reply buffers in a new tab.
---@return nil
local function open_interface()
  vim.cmd.tabnew()

  -- The new tab starts on an unnamed buffer that is only in the way.
  local initial = vim.api.nvim_get_current_buf()

  vim.wo.number = false
  vim.wo.relativenumber = false
  vim.wo.wrap = true
  vim.wo.linebreak = true

  prompt_buf = create_buffer(prompt_name)
  vim.api.nvim_win_set_buf(0, prompt_buf)

  vim.cmd.vsplit()
  output_buf = create_buffer(output_name, "markdown")
  vim.api.nvim_win_set_buf(0, output_buf)
  vim.bo[output_buf].modifiable = false

  vim.cmd.wincmd "h"
  vim.cmd.startinsert()

  vim.keymap.set("n", "<Tab>", "<Nop>", { buffer = prompt_buf })
  vim.keymap.set("n", "<Tab>", "<Nop>", { buffer = output_buf })
  vim.keymap.set("n", "<CR>", send_prompt, { buffer = prompt_buf, desc = "Send the prompt" })
  vim.keymap.set("n", "<BS>", clear_prompt, { buffer = prompt_buf, desc = "Clear the prompt" })

  if
    vim.api.nvim_buf_is_valid(initial)
    and vim.api.nvim_buf_get_name(initial) == ""
    and not vim.bo[initial].modified
  then
    vim.api.nvim_buf_delete(initial, {})
  end
end

--- Register the AI command and its mapping.
---@return nil
function M.setup()
  vim.api.nvim_create_user_command("OpenAiTab", open_interface, {
    desc = "Open the AI prompt and reply buffers",
  })

  vim.keymap.set("n", "<leader>ao", open_interface, { desc = "Open the AI tab" })
end

return M
