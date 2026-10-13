# Native Statusline and Winbar Plan

## Objective

Replace `nvim-lualine/lualine.nvim` with configuration-owned native `statusline` and `winbar`
components while preserving the useful information from the stable configuration and avoiding a new
UI framework dependency.

The implementation belongs in `lua/features/statusline.lua` and must expose an explicit:

```lua
require("features.statusline").setup()
```

No statusline or winbar behavior should be created merely by requiring the module.

## Decisions

- Keep `nanozuki/tabby.nvim` as the tabline provider; the native implementation owns only the
  statusline and winbar.
- Use Neovim's native `statusline` and `winbar` expressions rather than adding Heirline, another
  statusline framework, or a replacement UI plugin.
- Preserve the existing global statusline and active/inactive window distinction.
- Keep the implementation configuration-owned and dependency-light.
- Use existing configuration integrations where available instead of duplicating Git or workspace
  state providers.
- Do not display diagnostics unless the final design explicitly adds them; the old Lualine diagnostics
  component was configured but never placed in an active section.

## Information to preserve

### Active statusline

Preserve the stable statusline's visible information:

- Current editing mode.
- Git branch, when available.
- Git diff counts for added, changed, and removed lines, when available.
- Grapple tag or index, when the current buffer is tagged.
- Buffer indentation width using the existing superscript number style.
- Number of attached LSP clients.
- Filetype.

Use graceful fallbacks for missing Git, Grapple, LSP clients, unnamed buffers, and special buffers.
Never block startup or redraws while querying external state.

### Inactive statusline

Keep inactive windows minimal and show the current location as `line:column`, equivalent to the old
Lualine location component.

### Active winbar

Preserve the stable filename presentation:

- Relative path.
- Replace path separators with ` › `.
- Modified marker `[+]`.
- Read-only marker `[-]`.
- `[No Name]` for unnamed buffers.
- `[New]` for new files where appropriate.
- `WinBar` highlighting.

### Inactive winbar

Use the same filename representation with inactive-window styling equivalent to the old `NormalNC`
color. Do not duplicate the filename formatting logic.

## Architecture

Start with one module:

```text
lua/features/statusline.lua
```

Keep these responsibilities separate inside the module:

1. Pure formatting helpers that receive data and return strings.
2. State readers for Git, Grapple, LSP, diagnostics if later enabled, and buffer metadata.
3. Native statusline and winbar expression assembly.
4. Autocommands and redraw management.
5. Explicit `setup()` registration and idempotence.

If the module becomes difficult to navigate or exceeds roughly 200 to 250 lines, move pure reusable
formatting into:

```text
lua/util/statusline.lua
```

The feature module should retain setup, autocmds, expressions, and integration wiring.

## Native implementation requirements

- Set `vim.o.laststatus = 3` through the existing options layer or preserve its current value.
- Set the global statusline once and avoid repeatedly assigning it on every redraw.
- Use a window-aware expression so active and inactive windows render independently.
- Set `winbar` through a window-local autocmd or a conditional expression that can distinguish the
  current window.
- Use `vim.api.nvim_create_autocmd` with a dedicated augroup and make repeated setup safe.
- Trigger redraws only for relevant events, such as mode changes, buffer changes, diagnostics changes,
  LSP attach/detach, GitSigns updates, window changes, and option changes affecting the display.
- Avoid timers, shell commands, synchronous Git calls, and redraw loops in statusline evaluation.
- Protect optional integrations with `pcall` or capability checks.
- Keep all functions annotated for LuaLS according to the project requirements.
- Add no prose comments unless they explain a non-obvious reason.

## Integration strategy

### Git

Prefer existing `gitsigns.nvim` state if it exposes stable buffer-local data usable by the current
configuration. If branch or diff data cannot be read safely without private plugin internals, use a
small asynchronous or cached provider rather than synchronous shell calls during statusline rendering.
Missing Git must render an empty segment.

### Grapple

Use the public Grapple API already used by the old configuration, such as the current tag/index and
existence check. Keep the segment hidden when the current buffer is not tagged.

### LSP

Use native `vim.lsp.get_clients({ bufnr = buffer })` to count attached clients. Refresh after
`LspAttach` and `LspDetach`. The count should be zero-cost and empty when no client is attached.

### Indentation

Use the current buffer's effective `shiftwidth`, preserving the existing superscript formatting. Avoid
assuming a global indentation width.

### Filetype and filename

Use native buffer options and filename functions. Handle URI-like names, terminal buffers, prompts,
unnamed buffers, and paths containing spaces without errors.

## Visibility and special buffers

Decide explicitly how the statusline and winbar behave for:

- NvimTree.
- Floating windows.
- Terminal buffers.
- Prompt and picker buffers.
- Quickfix and help buffers.
- Empty startup buffers.

The default should be graceful native rendering rather than errors or hidden information. Special-case
hiding should be added only when it improves the UI and can be tested reliably.

## Hide/show behavior

Review the old `:HideUI` behavior. If it is still useful, replace its Lualine-specific calls with a
configuration-owned command that controls native `laststatus`, `showtabline`, and window-local winbars
without interfering with Tabby or requiring a plugin API.

## Verification plan

Before implementation is considered complete:

- Verify startup with all optional integrations unavailable.
- Verify active and inactive statuslines across splits.
- Verify winbar rendering for normal, modified, read-only, new, unnamed, terminal, and special buffers.
- Verify branch and diff segments inside and outside Git repositories.
- Verify Grapple segment for tagged and untagged buffers.
- Verify LSP count before attach, after attach, and after detach.
- Verify mode changes, buffer changes, window changes, and Git/LSP updates redraw the display.
- Verify no synchronous external process runs during statusline or winbar evaluation.
- Run Lua syntax, formatting, LuaLS, headless startup, restricted-PATH startup, and feature smoke tests.
- Compare the result against the old Lualine behavior before deleting its migration record.

## Migration completion criteria

- `nvim-lualine/lualine.nvim` is no longer required by the WIP configuration.
- The old Lualine plugin record is marked migrated or deleted in `current_state.md`.
- The statusline feature has an explicit phase log entry with preserved behavior and intentional
  differences.
- No references to Lualine APIs remain in active WIP code.
- The final display remains readable with and without a Nerd Font and with optional tools missing.
