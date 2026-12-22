-- Neovim entry point (~/.config/nvim -> <repo>/nvim).
-- General settings and plugins are shared with Vim: source <repo>/vim/vimrc.
local config_dir = vim.fn.resolve(vim.fn.stdpath("config"))
local vimrc = vim.fn.fnamemodify(config_dir, ":h") .. "/vim/vimrc"
vim.cmd("source " .. vim.fn.fnameescape(vimrc))

require("lsp")
