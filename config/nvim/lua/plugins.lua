-- Package management (via Vundle)
vim.cmd([[
set nocompatible               
filetype off                   
set rtp+=~/.vim/bundle/Vundle.vim
call vundle#begin("~/.config/nvim/bundle")
source ~/.vim/.plugins
call vundle#end()               
filetype plugin indent on       
]])
