" ~/.vimrc — plugin-free defaults

" Start from Vim's own sane defaults (a vimrc disables them otherwise):
" syntax on, filetype plugin indent on, incsearch, scrolloff=5, showcmd,
" wildmenu, mouse in the terminal, jump to last position when reopening.
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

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

" Files: keep swap/undo/backup out of the working directory
let s:state = expand('~/.vim/state')
for s:d in ['swap', 'undo', 'backup']
  if !isdirectory(s:state . '/' . s:d)
    call mkdir(s:state . '/' . s:d, 'p', 0700)
  endif
endfor
let &directory = s:state . '/swap//'
let &undodir   = s:state . '/undo//'
let &backupdir = s:state . '/backup//'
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

" LSP: yegappan/lsp, a git submodule of ~/dotfiles (see its README to update)
" Python: pyright (npm install -g pyright) + ruff (uv tool install ruff)
" :LspShowAllServers shows what's running
let s:lsp_opts = #{
      \ autoHighlightDiags: v:true,
      \ showDiagWithVirtualText: v:true,
      \ diagVirtualTextAlign: 'after',
      \ completionMatcher: 'fuzzy',
      \ showSignature: v:true,
      \ popupBorder: v:true,
      \ ignoreMissingServer: v:true,
      \ }
" Python interpreter for pyright: an activated venv, else the nearest .venv
" above the first file argument (or the cwd), else python3 on PATH
function! s:PythonPath() abort
  if !empty($VIRTUAL_ENV)
    return $VIRTUAL_ENV . '/bin/python'
  endif
  let l:start = argc() ? fnamemodify(argv(0), ':p:h') : getcwd()
  let l:venv = finddir('.venv', fnameescape(l:start) . ';')
  if !empty(l:venv) && executable(fnamemodify(l:venv, ':p') . 'bin/python')
    return fnamemodify(l:venv, ':p') . 'bin/python'
  endif
  return exepath('python3')
endfunction

let s:lsp_servers = [
      \ #{name: 'pyright', filetype: ['python'],
      \   path: 'pyright-langserver', args: ['--stdio'],
      \   rootSearch: ['pyproject.toml', 'pyrightconfig.json', 'setup.py', '.git/'],
      \   workspaceConfig: #{python: #{analysis: #{autoSearchPaths: v:true,
      \     useLibraryCodeForTypes: v:true, diagnosticMode: 'openFilesOnly'}}}},
      \ #{name: 'ruff', filetype: ['python'],
      \   path: 'ruff', args: ['server'],
      \   features: #{documentFormatting: v:true}},
      \ ]

augroup vimrc
  autocmd!
  autocmd User LspSetup call LspOptionsSet(s:lsp_opts)
  autocmd User LspSetup let s:lsp_servers[0].workspaceConfig.python.pythonPath = s:PythonPath()
  autocmd User LspSetup call LspAddServer(s:lsp_servers)
  autocmd User LspAttached call s:LspMaps()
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

function! s:LspMaps() abort
  nnoremap <buffer> <silent> gd <Cmd>LspGotoDefinition<CR>
  nnoremap <buffer> <silent> gD <Cmd>LspPeekDefinition<CR>
  nnoremap <buffer> <silent> gr <Cmd>LspShowReferences<CR>
  nnoremap <buffer> <silent> K  <Cmd>LspHover<CR>
  nnoremap <buffer> <silent> [d <Cmd>LspDiag prev<CR>
  nnoremap <buffer> <silent> ]d <Cmd>LspDiag next<CR>
  nnoremap <buffer> <silent> <leader>d  <Cmd>LspDiag current<CR>
  nnoremap <buffer> <silent> <leader>D  <Cmd>LspDiag show<CR>
  nnoremap <buffer> <silent> <leader>rn <Cmd>LspRename<CR>
  nnoremap <buffer> <silent> <leader>ca <Cmd>LspCodeAction<CR>
  nnoremap <buffer> <silent> <leader>o  <Cmd>LspOutline<CR>
  nnoremap <buffer> <silent> <leader>= <Cmd>LspFormat<CR>
  xnoremap <buffer> <silent> <leader>= :LspFormat<CR>
endfunction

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
  let l:opts = #{term_finish: 'close', term_name: 'leaf: ' . expand('%:t')}
  if &columns >= 100
    let l:term = term_start(l:cmd, extend(l:opts, #{vertical: 1, term_cols: &columns / 2}))
    wincmd p
  else
    tabnew
    let l:term = term_start(l:cmd, extend(l:opts, #{curwin: 1}))
    tabprevious
  endif
  call setbufvar(l:src, 'leaf_buf', l:term)
endfunction
