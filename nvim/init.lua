require("config.options")
require("config.lazy")
require("config.keymaps")
require("config.autocmds")
require("config.statusline").setup()

-- Built-in Neovim 0.12 undotree (:Undotree)
vim.cmd.packadd("nvim.undotree")
