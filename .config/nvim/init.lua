-- Share editing settings and ftplugins without loading Vim's Vim9 LSP plugin.
vim.cmd.runtime('common.vim')
vim.opt.scrolloff = 5
vim.opt.backupdir:remove('.')
vim.opt.completeopt:append('fuzzy')
vim.opt.winborder = 'rounded'

vim.api.nvim_create_autocmd('BufReadPost', {
  callback = function(ev)
    local pos = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local ft = vim.bo[ev.buf].filetype
    if pos[1] > 0 and pos[1] <= vim.api.nvim_buf_line_count(ev.buf)
        and not vim.wo.diff and not ft:match('commit') and ft ~= 'gitrebase' then
      vim.api.nvim_win_set_cursor(0, pos)
    end
  end,
})

require('critic').setup()

-- Use the active virtualenv, then the project's .venv, then python3 on PATH.
local function python_path(root)
  if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= '' then
    return vim.env.VIRTUAL_ENV .. '/bin/python'
  end
  local dir = vim.fs.root(root or 0, '.venv')
  if dir and vim.fn.executable(dir .. '/.venv/bin/python') == 1 then
    return dir .. '/.venv/bin/python'
  end
  return vim.fn.exepath('python3')
end

if vim.fn.executable('pyright-langserver') == 1 then
  vim.lsp.config('pyright', {
    cmd = { 'pyright-langserver', '--stdio' },
    filetypes = { 'python' },
    root_markers = { { 'pyproject.toml', 'pyrightconfig.json', 'setup.py', '.venv', '.git' } },
    settings = {
      python = {
        analysis = {
          autoSearchPaths = true,
          useLibraryCodeForTypes = true,
          diagnosticMode = 'openFilesOnly',
        },
      },
    },
    before_init = function(_, config)
      config.settings.python.pythonPath = python_path(config.root_dir)
    end,
  })
  vim.lsp.enable('pyright')
end

if vim.fn.executable('ruff') == 1 then
  vim.lsp.config('ruff', {
    cmd = { 'ruff', 'server' },
    filetypes = { 'python' },
    root_markers = { { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' } },
  })
  vim.lsp.enable('ruff')
end

local function peek_definition()
  vim.lsp.buf_request(0, 'textDocument/definition', function(client)
    return vim.lsp.util.make_position_params(0, client.offset_encoding)
  end, function(err, result)
    if err then
      vim.notify(err.message, vim.log.levels.ERROR)
    elseif result and not vim.tbl_isempty(result) then
      vim.lsp.util.preview_location(result[1] or result)
    end
  end)
end

vim.diagnostic.config({ virtual_text = true })
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    -- K, [d and ]d already have the Vim configuration's behavior.
    local opts = { buffer = ev.buf }
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', 'gD', peek_definition, opts)
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
    vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, opts)
    vim.keymap.set('n', '<leader>D', vim.diagnostic.setloclist, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', '<leader>o', vim.lsp.buf.document_symbol, opts)
    vim.keymap.set({ 'n', 'x' }, '<leader>=', vim.lsp.buf.format, opts)
  end,
})
