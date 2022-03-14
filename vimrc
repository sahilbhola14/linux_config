"Vim RC file"
"Maintained by : Sahil Bhola"

"Global settings {{{
syntax on 
set noerrorbells
set nu
set relativenumber
set smartcase
set nobackup
set incsearch
set autowrite
set autowriteall
set title
set background=dark
set noswapfile
set splitbelow
set splitright

set undolevels=100
set colorcolumn=90
set termguicolors
set scrolloff=10
set foldmethod=indent

highlight ColorColumn ctermbg=0 guibg=lightgrey

let mapleader=" "
"}}}

"Color schemes{{{
colorscheme molokai
"}}}

"Plugins{{{
set nocompatible               " be improved, required
filetype off                   " required
" set the runtime path to include Vundle and initialize
set rtp+=~/.vim/bundle/Vundle.vim
call vundle#begin("~/.config/nvim/bundle")            " required
Plugin 'VundleVim/Vundle.vim'
source ~/.vim_packages
source ~/.nvim_packages
call vundle#end()
filetype plugin indent on 	



"""Power line{{{
au InsertEnter * hi statusline guibg=black guifg=#d7afff ctermfg=black ctermbg=magenta
au InsertLeave * hi statusline guibg=black guifg=#8fbfdc ctermfg=black ctermbg=cyan
hi statusline                  guibg=black guifg=#8fbfdc ctermfg=black ctermbg=cyan
" Use double quotes for keys in dictionary below to find ctrl key commands accurately
let g:currentmode={
    \ "n"      : 'Normal'   , "no"     : 'Normal·Operator Pending',
    \ "v"      : 'Visual'   , "V"      : 'V·Line'                 ,
    \ "\<C-V>" : 'V·Block'  , "s"      : 'Select'                 ,
    \ "S"      : 'S·Line'   , "\<C-S>" : 'S·Block'                ,
    \ "i"      : 'Insert'   , "R"      : 'Replace'                ,
    \ "Rv"     : 'V·Replace', "c"      : 'Command'                ,
    \ "cv"     : 'Vim Ex'   , "ce"     : 'Ex'                     ,
    \ "r"      : 'Prompt'   , "rm"     : 'More'                   ,
    \ "r?"     : 'Confirm'  , "!"      : 'Shell'                  ,
    \ "t"      : 'Terminal'
    \}
set laststatus=2
set statusline=
set statusline+=%0*\ %{toupper(g:currentmode[mode()])}\  " The current mode
" set statusline+=%1*│                                     " Separator
" set statusline+=%0*\ %n\                                 " Buffer number
set statusline+=%1*\ %<%f%m%r%h%w\                       " File path, modified, readonly, helpfile, preview
set statusline+=%3*│                                     " Separator
set statusline+=%2*\ %Y\                                 " FileType
set statusline+=%3*│                                     " Separator
" set statusline+=%2*\ %{''.(&fenc!=''?&fenc:&enc).''}     " Encoding
set statusline+=\ (%{&ff})                               " FileFormat (dos/unix..)
set statusline+=%=                                       " Right Side
set statusline+=%2*\ col:\ %02v\                         " Colomn number
set statusline+=%3*│                                     " Separator
set statusline+=%1*\ ln:\ %02l/%L\ (%3p%%)\              " Line number / total lines, percentage of document
hi User1 ctermbg=007 ctermfg=239 guibg=#4e4e4e guifg=#adadad
hi User2 ctermbg=007 ctermfg=236 guibg=#303030 guifg=#adadad
hi User3 ctermbg=236 ctermfg=236 guibg=#303030 guifg=#303030
hi User4 ctermbg=239 ctermfg=239 guibg=#4e4e4e guifg=#4e4e4e
"""}}}
