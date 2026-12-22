-- Leader must be set before plugins and keymaps load.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")

-- Reload a lua module from the command line: :lua R("config.options")
function R(name)
    require("plenary.reload").reload_module(name)
end
