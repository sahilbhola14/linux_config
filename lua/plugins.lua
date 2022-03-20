-- Package management (via Vundle)
vim.cmd([[
"Vundle setup

set nocompatible               
filetype off                   
set rtp+=~/.vim/bundle/Vundle.vim
call vundle#begin("~/.config/nvim/bundle")

source ~/.vim/.vim_plugins

call vundle#end()               
filetype plugin indent on       

]])

