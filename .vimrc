" ~/.vimrc

" Start from Vim's own sane defaults (a vimrc disables them otherwise):
" syntax on, filetype plugin indent on, incsearch, scrolloff=5, showcmd,
" wildmenu, mouse in the terminal, jump to last position when reopening.
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

source ~/.vim/common.vim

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
