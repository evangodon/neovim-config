# Keymap Fixes Backlog

All keymap-related issues from the Neovim 0.13 audit report and discovered during the audit fix pass. None of these were modified on `fix/neovim-013-audit`.

## 1. `lua/plugins/grug_far.lua` — Visual `<leader>fw` uses `<cword>` instead of visual selection

- **Location:** `lua/plugins/grug_far.lua:27`
- **Issue:** `{ "<leader>fw", open_for_current_word, mode = "v", desc = "Find and replace the current word" }` runs `vim.fn.expand "<cword>"` in Visual/Select mode (`mode = "v"`), which grabs the word under the cursor instead of the highlighted selection and also triggers in Select mode.
- **Suggested fix:** Change `mode = "x"` and call `require("grug-far").with_visual_selection()`.

## 2. `lua/config/lsp.lua` — `gr` conflicts with Neovim 0.11–0.13 built-in `gr*` LSP defaults

- **Location:** `lua/config/lsp.lua:63-104`
- **Issue:** Buffer-local `gr` (Telescope references) shares a prefix with buffer-local `gra`/`grt` and Neovim's global defaults `gri`, `grn`, `grr`, `grx`. Pressing `gr` in Normal mode stalls for `timeoutlen` (500ms) waiting for a third key.
- **Suggested fix:** Either move Telescope references to `grr` and remove `gr`, or explicitly `vim.keymap.del` the unused global `gr*` defaults.

## 3. `lua/config/lsp.lua` — `LspAttach` keymaps lack capability guards

- **Location:** `lua/config/lsp.lua:23-120`
- **Issue:** Every LSP keymap (`gD`, `gd`, `gh`, `gI`, `gi`, `grt`, `gO`, `gra`, `K`, `gr`, `R`) is bound unconditionally on `LspAttach` instead of checking `client:supports_method(...)` as required by `phase_4.md`.
- **Suggested fix:** Guard each mapping with `client:supports_method(vim.lsp.protocol.Methods.<method>)`.

## 4. `lua/config/lsp.lua` — `[d`, `]d`, `gl`, `gh`, and `K` pass manual border/float overrides

- **Location:** `lua/config/lsp.lua:44-46`, `lua/config/lsp.lua:87-96`, `lua/config/lsp.lua:106-118`
- **Issue:**
  - `[d` and `]d` manually call `if vim.diagnostic.jump({ count = ... }) then vim.diagnostic.open_float({ border = "single" }) end`, duplicating the `jump.on_jump` float now configured in `vim.diagnostic.config()` and overriding global `winborder = "rounded"` with `"single"`.
  - `gl` passes `{ border = "single" }` instead of inheriting `winborder = "rounded"`.
  - `gh` (`vim.lsp.buf.hover`) and `K` (`vim.lsp.buf.signature_help`) pass `{ border = "rounded" }` explicitly, which is now redundant with `winborder = "rounded"`.
- **Suggested fix:** Simplify `[d`/`]d` to `vim.diagnostic.jump({ count = -1 })` / `vim.diagnostic.jump({ count = 1 })`, and drop explicit `border` tables from `gl`, `gh`, and `K`.

## 5. `lua/plugins/filetree.lua` — `<leader>e` cannot close NvimTree when focused inside it

- **Location:** `lua/plugins/filetree.lua:16-25`
- **Issue:** The `<leader>e` toggle returns early when `vim.api.nvim_buf_get_name(0):match "NvimTree"`, so pressing `<leader>e` while focused inside NvimTree refuses to close the tree.
- **Suggested fix:** Remove the `NvimTree` early-return guard so `require("nvim-tree.api").tree.toggle({ focus = false })` toggles from anywhere.

## 6. `lua/plugins/formatting.lua` — Add `<leader>Tf` format-on-save toggle keymap

- **Location:** `lua/plugins/formatting.lua`
- **Issue:** `FormatToggle` user command is registered in `lua/plugins/formatting.lua`, but the `<leader>Tf` keymap (matching `<leader>Tc`/`<leader>Tr`/`<leader>Tt`) was intentionally deferred to avoid changing keymaps.
- **Suggested fix:** Add `{ "<leader>Tf", "<cmd>FormatToggle<CR>", desc = "Toggle format on save" }` to the `conform.nvim` `keys` table (and optionally a manual format keymap).

## 7. `lua/plugins/zen_mode.lua` — Global `q` keymap clobbering on open/close

- **Location:** `lua/plugins/zen_mode.lua:29`, `lua/plugins/zen_mode.lua:46`
- **Issue:** `on_open` sets a global Normal-mode `q` mapping to `<cmd>close<CR>` instead of a buffer-local mapping, and `on_close` unconditionally overwrites global `q` with `<Nop>`.
- **Suggested fix:** Bind `q` buffer-locally on the ZenMode window buffer (`{ buffer = win_buf, desc = "Close zen mode" }`) or restore the prior mapping rather than mutating global `q`.
