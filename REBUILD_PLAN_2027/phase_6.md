# Phase 6: UI Enhancements

## Status

In progress. Lualine is retained for statusline and winbar behavior; Fidget now provides LSP progress feedback; GitSigns, Diffview, and Openingh are migrated; broader UI review remains.

## Decisions

- Do not migrate `goolord/alpha-nvim`.
- Keep `j-hui/fidget.nvim` at v2.0.0 for LSP progress feedback.
- Keep Fidget focused on LSP progress while Snacks remains the notification backend.

## Scope to decide

### File navigation

- Continue with the current `nvim-tree/nvim-tree.lua` project as the primary file tree.
- Migrate the useful existing directory-opening, file-operation, diagnostics, Git-state, and
  graceful missing-dependency behavior using the current upstream API.
- Keep `FylerOrg/fyler.nvim` recorded as a future alternative. Its tree and buffer-oriented design is
  appealing, but it remains a deliberate evaluation candidate rather than the Phase 6 default.

### File tree implementation

- Use the current `nvim-tree/nvim-tree.lua` v1.18 line.
- Keep the tree dependency-light with optional current web-devicons support.
- Preserve Git and diagnostic indicators, directory hijacking, dotfile filtering, and the existing
  file-operation workflow.
- Use current `on_attach` and API mappings, retaining only the custom `h`, `l`, and `v` behavior.
- Disable netrw before the tree loads.

### Tabline

- Keep `nanozuki/tabby.nvim` for the existing custom tabline and bufferline presentation.
- Use Tabby's current `line` renderer API rather than legacy `tabline`, `components`, or `opt` APIs.
- Preserve the NeoVim header, tab indicators, listed-buffer display, current buffer highlight, modified
  marker, and NvimTree exclusion. Omit the working-directory label because the file tree already shows
  the project location.
- Remove the unused Grapple dependency and unused path, padding, and theme helpers.
- Keep `vim.o.showtabline = 2` as the explicit always-visible tabline setting.

### Statusline and tabline

- Decide whether `nvim-lualine/lualine.nvim` remains necessary or whether native statusline components
  are sufficient.
- Decide whether `nanozuki/tabby.nvim` is needed in addition to a statusline.
- Define the information that must remain visible: mode, branch, filename, diagnostics, LSP state,
  modified state, and workspace or tab context.

### Icons and visual consistency

- Consolidate icon ownership and avoid loading duplicate devicons repositories.
- Keep the existing shared icon module as the source for configuration-owned symbols.
- Ensure all selected UI plugins support the current target Neovim version and current upstream APIs.

### Diagnostics and LSP progress

- Decide whether diagnostics should use native virtual text, inline diagnostics, signs, or a combination.
- Use Fidget v2.0.0 for LSP startup and progress events.
- Avoid duplicate notification and message-history systems when evaluating Noice, Snacks, or another UI.

### Startup and messaging

- Open directly into the requested buffer or directory; no dashboard plugin.
- Review whether command-line, input, notification, and message UI plugins are still needed separately.
- Remove redundant UI dependencies rather than migrating them automatically.

## Statusline and winbar

- Retained Lualine instead of proceeding with the native replacement experiment.
- Updated the restored configuration for current Neovim APIs and the migrated utility modules.
- Kept Tabby as the independent tabline provider.

## Git integration

- `openingh.nvim` was registered with `OpenInGHFile+` and `OpenInGHFileLines+` as command names, so lazy
  failed to set up its handlers on every start. The `+` forms are register arguments, not commands.
- Set `vim.g.openingh_copy_to_register` in `init`, because the plugin only accepts a register argument
  when that global exists before the commands are created. Without it both copy mappings opened the URL
  in the browser instead of copying it.

## Error logging

- Added `config/logging.lua`. `setup()` sets `'verbosefile'` first, because Lua errors, Ex errors, and
  their tracebacks are written to no other log. `setup_notify()` takes over `vim.notify`.
- `util.notify` now records every notification and renders through the snacks notifier directly. Going
  back through `vim.notify` recursed, because `Snacks.notify` delegates to it.
- The `vim.notify` override is installed from the snacks specification, after `Snacks.setup` claims
  `vim.notify`. Installing earlier loses the override to snacks, and installing later misses the errors
  that lazy raises while loading the remaining plugins.
- The captured `messages.log` already exposes a silenced `E216: No such group or event: FileExplorer *`
  raised while a plugin configures the `FileExplorer` augroup that snacks and nvim-tree both use.

## ZK daily notes

- Added `features/zk.lua`, which registers `:ZKDaily`. It resolves today's note by running
  `zk new --no-input --working-dir="$WORK_NOTES_DIR" --group "daily" ./Log/daily --print-path`, then
  edits the reported path, unless the current buffer is already that file.
- `zk new` is idempotent: it returns the existing path and leaves the note untouched, so one command
  covers both creating the day's note and returning to it.
- The resolved path is deliberately not cached. The editor stays open across midnight, and a cached
  path would reopen the previous day's note.
- Resolution and the edit are asynchronous. `vim.system` calls back in a fast event context, so the
  buffer switch is scheduled before it runs.
- The notebook comes from `$WORK_NOTES_DIR` and the binary is checked with `vim.fn.executable`, so a
  missing `zk` produces a notification instead of an error.
- Verified: opening from an empty buffer, from a previous day's note, twice in a row, with a modified
  buffer, and with `zk` absent from `PATH`.

## HideUI

- The stable configuration defined `HideUI` in `functions/commands.lua`, which the rebuild deferred as a
  whole, so the command did not exist in this tree. It is now `features/hide_ui.lua`.
- The original hid lualine, toggled gitsigns signs off, ran `ScrollbarHide`, and set `laststatus`,
  `showtabline`, and `relativenumber` to zero with no way back. The port makes it a toggle: the second
  call restores the saved option values and the hidden lualine places.
- The `ScrollbarHide` step is dropped, because `nvim-scrollbar` is not part of this configuration.
- lualine is loaded eagerly (`lazy = false`), so the command can rely on `require("lualine").hide`.
- Verified: `laststatus`, `showtabline`, `relativenumber`, the lualine winbar, and all 21 gitsigns sign
  extmarks return to their starting values after a second invocation.

## Restored commands

Every command the stable configuration defined is available again, except the ones listed as skipped.

- `Scratch`, `Help`, `OpenSlides`, `PrintEnvValues`, and `OpenAiTab` are our own behaviour, so each has
  its own module in `lua/features/`. The deferred `functions/commands.lua` was split this way because
  `plan.md` records that each command belongs with its feature.
- `Scratch` reuses the `scratch.md` buffer instead of creating a second one. `:file scratch.md` failed
  with `E95` on every repeat in the stable configuration.
- `OpenSlides` needs `presenterm` and Kitty remote control, and reports either as missing instead of
  failing. The Kitty integration lives in `util/kitty.lua` and does nothing outside Kitty.
- `PrintEnvValues` reads `.env` from `stdpath("config")`. The file itself stays shared with the stable
  configuration through a symlink, since it is ignored by both `.gitignore` files.
- `OpenAiTab` streams `mods` output into the reply buffer. `vim.system` hands the stream callbacks
  `(err, data)`, so the handlers take both arguments; taking only the first one silently read `err`.
  These callbacks run in a fast event, where `vim.gsplit` is unusable because it validates arguments,
  so the split uses plain Lua patterns.
- Restored plugins: `folke/zen-mode.nvim` (`ZenMode`), `petertriho/nvim-scrollbar` (`ScrollbarHide`,
  `ScrollbarShow`), `MagicDuck/grug-far.nvim` (`GrugFar`), `ojroques/vim-oscyank`
  (`OSCYankRegister`), and `folke/todo-comments.nvim` (`TodoTelescope`).
- The scrollbar configuration was migrated to the current line, which replaced `handlers` with
  `providers`, `handle` with the thumb block, `show_in_active_only` with `scrollbar.visibility`, and
  `excluded_filetypes` with the `exclude` table.
- `TodoTelescope` is not listed under `cmd`. The plugin defers its setup until after `VimEnter`, so a
  lazy command trigger runs the picker before the options exist. `BufReadPost` and `<leader>tt` load it
  after startup, where setup runs at once.
- `vim-oscyank` names its command `OSCYankRegister`, which accepts the register as an argument. The
  stable configuration passed `OSCYankReg`, which only resolves as an abbreviation once the plugin is
  loaded.
- `Alpha` is skipped: it was deleted deliberately and its only caller was the excluded `CloseBuffer`.
- `LspInfo`, `LspInstall`, and `LspStart` are skipped: `nvim-lspconfig` and `mason.nvim` were deleted in
  favour of native LSP, and `LspStatus` plus `:checkhealth vim.lsp` cover the same ground.
- `TodoTrouble` is skipped: it needs `trouble.nvim`, which the stable configuration never had, so the
  command failed there too.
- Verified: `Scratch` twice, `Help`, `PrintEnvValues`, the AI tab with a streamed reply, the Kitty
  guard for slides, `ZenMode` open and close, `GrugFar` through `<leader>fr`, `OSCYankRegister` and the
  visual `Y` mapping through to the OSC52 sequence, and `TodoTelescope` after a file read.

## Next session

- Review remaining Phase 6 messaging and diagnostics UI.
- Decide whether snacks' explorer should stay enabled next to nvim-tree, which shares its `FileExplorer`
  augroup and produces the silenced `E216` above.

## Deferred candidates

- `alpha-nvim`: explicitly deleted.
- `fidget.nvim`: retained at v2.0.0 for LSP progress feedback.
- `FylerOrg/fyler.nvim`: promising future file-tree alternative; revisit after its integrations mature or
  if the desired buffer-oriented workflow becomes more important than nvim-tree compatibility.
- Scrollbar, focus mode, dashboard alternatives, and broader notification polish remain undecided.

## Verification requirements

- Start without optional UI executables and confirm no startup errors.
- Confirm the selected file manager opens, navigates, and edits safely.
- Confirm statusline/tabline content remains readable in light and dark themes.
- Confirm LSP startup and progress feedback is visible without duplicate or noisy notifications.
- Run the standard validation script and feature-specific smoke tests.
