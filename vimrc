"Vim RC file"
"Maintained by : Sahil Bhola"

syntax on 

" General settings{{{
let mapleader=" "
set noerrorbells
set nu
set relativenumber
set smartcase
set nobackup
set incsearch
set hlsearch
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
highlight ColorColumn ctermbg=0 guibg=lightgrey
"}}}


" Color schemes{{{
colorscheme molokai
"}}}


" Airline{{{
let g:airline#extensions#tabline#enabled = 1
let g:airline_section_y = ''
let g:airline_section_z = '%3p%% %3l/%L :%3v'
"}}}


" Indentation settings {{{
set nowrap
set autoindent
set copyindent
set shiftround
set tabstop=4 softtabstop=4
set shiftwidth=4
set expandtab
"}}}


" Fuzzy finder {{{
set path+=**
set wildmenu
" }}}


" Undo files {{{
set undodir=./undodir
set undofile
" }}}


" Move vertically by visual line {{{
nnoremap j gj
nnoremap k gk
" }}}


" Set path for completions {{{
set path+=**
set wildignore+=*/node_modules/*
set wildignore+=*/__pycache__/*,*.pyc
set wildignore+=*/docs/*
set wildignore+=tmp/**
set wildignore+=Session.vim
set wildignore+=node_modules/**
set wildignore+=*.jpg,*.jpeg,*.gif,*.png,*.gif,*.psd,*.o,*.obj,*.min.js
set wildignore+=*/bower_components/*,*/node_modules/*
set wildignore+=*/env/*
set wildignore+=env/**
set wildignore+=*/smarty/*,*/vendor/*,*/.hg/*,*/.svn/*,*/.sass-cache/*
set wildignore+=*/log/*,*/tmp/*,*/build/*,*/ckeditor/*,*/doc/*,*/source_maps/*,*/dist/*
" }}}


" Fold settings {{{
set foldmethod=indent
set foldlevel=99
augroup remember_folds
  autocmd!
  autocmd BufWinLeave * mkview
  autocmd BufWinEnter * silent! loadview
augroup END
" }}}


" Better navigation for vim splits and tabs {{{
nnoremap <C-J> <C-W><C-J>
nnoremap <C-K> <C-W><C-K>
nnoremap <C-L> <C-W><C-L>
nnoremap <C-H> <C-W><C-H>
" }}}


" " Easy align config {{{
" xmap ga <Plug>(EasyAlign)
" nmap ga <Plug>(EasyAlign)
" " }}}


" Visual Indentation{{{
let g:indentLine_char_list = ['|', '¦', '┆', '┊']
"}}}


" Pair bracketting{{{
let g:AutoPairsShortcutFastWrap = '<C-E>'
"}}}


" Additional maps{{{
nnoremap <silent> <F2> :TagbarToggle<CR>
nmap <silent> <C-p> :FZF<CR>
nnoremap <silent> nh :noh<CR>
"}}}


" Behave vim{{{
nnoremap V v$
"}}}


" Keep it centered{{{
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap J mzJ`z
"}}}


" Undo breakpoints{{{
inoremap , ,<C-g>u
inoremap . .<C-g>u
inoremap ! !<C-g>u
inoremap ? ?<C-g>u
"}}}
 
" Pomodoro{{{
let g:pomodoro_do_log = 1
"}}}

" Diabling Indent line for tex file(Formatting purposes){{{
au BufRead,BufWritePre *tex :IndentLinesDisable 
"}}}
