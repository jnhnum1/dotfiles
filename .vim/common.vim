" Editing defaults shared by Vim and Neovim
set encoding=utf-8
set hidden                      " switch buffers without saving
set autoread                    " pick up files changed outside vim
set belloff=all

" UI
set number
set relativenumber
set cursorline
set signcolumn=auto
set laststatus=2                " always show the status line
set showmatch
set splitright splitbelow
set nowrap
set sidescrolloff=5
set list listchars=tab:»\ ,trail:·,nbsp:␣,extends:›,precedes:‹
if has('termguicolors') && $COLORTERM =~# 'truecolor\|24bit'
  set termguicolors
endif
set background=dark
silent! colorscheme habamax

" Search
set hlsearch
set ignorecase smartcase

" Indentation: 4 spaces by default; filetype plugins may override
set expandtab
set shiftwidth=4
set softtabstop=4
set tabstop=8
set autoindent
set shiftround

set undofile
set updatetime=300

" Completion
set wildmode=longest:full,full
set wildignore+=*.o,*.pyc,*/.git/*,*/node_modules/*,.DS_Store
set completeopt=menuone,noselect
set path+=**                    " :find searches recursively

" System clipboard for yank/paste
if has('clipboard')
  set clipboard=unnamed
endif

" Keys
let mapleader = ' '
nnoremap <silent> <C-l> :nohlsearch<CR><C-l>
nnoremap Y y$
" move by display line when lines wrap
nnoremap <expr> j v:count ? 'j' : 'gj'
nnoremap <expr> k v:count ? 'k' : 'gk'
" keep selection when indenting
vnoremap < <gv
vnoremap > >gv
nnoremap <leader>w :write<CR>
nnoremap <leader>e :Explore<CR>
nnoremap <leader>f :find<Space>
nnoremap <leader>b :ls<CR>:buffer<Space>

" netrw: tree view, no banner
let g:netrw_banner = 0
let g:netrw_liststyle = 3

augroup editing
  autocmd!
  " 2-space indent for languages that conventionally use it
  autocmd FileType html,css,javascript,typescript,json,yaml,ruby,lua,vim,sh,zsh
        \ setlocal shiftwidth=2 softtabstop=2
  autocmd FileType make setlocal noexpandtab
  autocmd FileType gitcommit,markdown,text setlocal wrap linebreak spell
  autocmd FileType markdown nnoremap <buffer> <silent> <leader>p <Cmd>call <SID>LeafToggle()<CR>
  " while a leaf preview is open, save on edits so it follows along
  autocmd TextChanged,InsertLeave *.md,*.markdown
        \ if exists('b:leaf_buf') && bufexists(b:leaf_buf) | silent! update | endif
  " re-check for outside changes when returning to vim
  autocmd FocusGained,BufEnter * silent! checktime
augroup END

" Markdown preview: leaf (brew install leaf-markdown-viewer) in a right split,
" reloading on save. <leader>p toggles it; Ctrl-w h/l moves between them.
" leaf 1.29 panics on reload in panes narrower than ~42 columns, so in a
" narrow window it gets its own tab (gt to flip) instead of a split.
function! s:LeafToggle() abort
  if exists('b:leaf_buf') && bufexists(b:leaf_buf)
    execute 'bwipeout!' b:leaf_buf
    unlet b:leaf_buf
    return
  endif
  if !executable('leaf')
    echoerr 'leaf not found: brew install leaf-markdown-viewer'
    return
  endif
  if empty(expand('%'))
    echo 'Save the file first'
    return
  endif
  update
  let l:src = bufnr()
  let l:cmd = ['leaf', '--watch', expand('%:p')]
  let l:wide = &columns >= 100
  if l:wide
    botright vnew
  else
    tabnew
  endif
  if has('nvim')
    setlocal bufhidden=wipe nonumber norelativenumber signcolumn=no
    let l:term = bufnr()
    " TermClose also fires when the toggle itself wipes the preview.
    autocmd TermClose <buffer> if v:event.status != -1 | execute 'bwipeout!' expand('<abuf>') | endif
    call jobstart(l:cmd, {'term': v:true})
  else
    let l:term = term_start(l:cmd, {'term_finish': 'close', 'curwin': 1,
          \ 'term_name': 'leaf: ' . fnamemodify(l:cmd[-1], ':t')})
  endif
  if l:wide
    wincmd p
  else
    tabprevious
  endif
  call setbufvar(l:src, 'leaf_buf', l:term)
endfunction
