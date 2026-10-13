require "config.options"
require "config.keymaps"
require "config.autocmds"
require "config.lsp"

require("features.chezmoi").setup()
require("features.marks").setup()
require("features.scope_buffers").setup()
require("features.statusline").setup()

require "config.lazy"
