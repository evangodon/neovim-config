# Phase 6: UI Enhancements

## Status

In progress. Native statusline and winbar are implemented; LSP progress feedback and broader UI review remain.

## Decisions

- Do not migrate `goolord/alpha-nvim`.
- Remove `j-hui/fidget.nvim` from the rebuild.
- Provide a lightweight way to see when an LSP server is starting, initializing, reporting progress,
  or finishing, without bringing Fidget back automatically.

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
- Investigate the apparent leading space in nvim-tree. The likely cause is its reserved
  `view.signcolumn = "yes"`; compare `signcolumn`, renderer icon padding, and indentation before deciding
  whether to disable the column or move diagnostic/bookmark indicators into the text area.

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
- Add a small progress/status mechanism for LSP startup and progress events.
- Avoid duplicate notification and message-history systems when evaluating Noice, Snacks, or another UI.

### Startup and messaging

- Open directly into the requested buffer or directory; no dashboard plugin.
- Review whether command-line, input, notification, and message UI plugins are still needed separately.
- Remove redundant UI dependencies rather than migrating them automatically.

## Native statusline and winbar

- Replaced Lualine with `lua/features/statusline.lua`, loaded explicitly from `init.lua`.
- Preserved mode, branch, cached Git diff counts, Grapple tags, effective indentation, LSP client count,
  filetype, inactive location, and active/inactive filename winbars.
- Git state is refreshed asynchronously and missing Git or optional Grapple state renders empty.
- Added native `HideUI` behavior for statusline, Tabby, and window-local winbars.
- Full validation passes, including restricted-PATH startup and LuaLS.

## Next session

- Add lightweight LSP progress feedback without restoring Fidget.
- Verify nvim-tree resize redraw behavior and investigate its signcolumn spacing.
- Review remaining Phase 6 messaging and diagnostics UI.

## Deferred candidates

- `alpha-nvim`: explicitly deleted.
- `fidget.nvim`: explicitly deleted; replacement LSP progress behavior is required before Phase 6 completes.
- `FylerOrg/fyler.nvim`: promising future file-tree alternative; revisit after its integrations mature or
  if the desired buffer-oriented workflow becomes more important than nvim-tree compatibility.
- Scrollbar, focus mode, dashboard alternatives, and broader notification polish remain undecided.

## Verification requirements

- Start without optional UI executables and confirm no startup errors.
- Confirm the selected file manager opens, navigates, and edits safely.
- Confirm statusline/tabline content remains readable in light and dark themes.
- Confirm LSP startup and progress feedback is visible without duplicate or noisy notifications.
- Run the standard validation script and feature-specific smoke tests.
