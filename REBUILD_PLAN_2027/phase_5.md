# Phase 5: Autocompletion and Snippets

## Status

Implemented. The current blink.cmp main/v2 line is configured with native Neovim snippets,
LSP, path, buffer, friendly-snippets, and LazyDev sources.

## Current upstream decisions

- Use the current `main` line rather than the legacy v1 line.
- Require `saghen/blink.lib`.
- Build through `require("blink.cmp").build():pwait()` when Cargo is available.
- Use `prefer_rust_with_warning` so completion remains available if the native fuzzy implementation
  cannot be built.
- Use Neovim's default `vim.snippet` integration; LuaSnip is removed from the rebuild.

## Verification

- Headless startup succeeds.
- Blink loads and exposes `get_lsp_capabilities()`.
- Restricted-PATH startup succeeds.
- Lua syntax, formatting, and LuaLS validation pass.

## Verification notes

- Verified Lua completion and `vim.uv` completion interactively.
- Verified Blink loading and native LSP capability generation headlessly.
- Verified completion keymaps and fallback behavior interactively.
- Confirmed the current upstream Blink migration requirements before implementation.
