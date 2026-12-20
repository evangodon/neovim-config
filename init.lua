require("config.logging").setup()

require "config.options"

require "config.keymaps"
require "config.autocmds"
require "config.lsp"

require("features.ai").setup()
require("features.chezmoi").setup()
require("features.env").setup()
require("features.help").setup()
require("features.hide_ui").setup()
require("features.marks").setup()
require("features.osc52").setup()
require("features.scratch").setup()
require("features.scope_buffers").setup()
require("features.slides").setup()
require("features.zk").setup()

require "config.lazy"
