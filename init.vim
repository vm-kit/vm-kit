set signcolumn=yes
set whichwrap+=<,>,h,l,[,]
set ruler
set number
set shiftwidth=2
set expandtab
set tabstop=2
set clipboard^=unnamedplus
set completeopt=menuone,longest,noselect,noinsert
set hlsearch
set incsearch
set showmatch
set splitbelow
set splitright
set wildmode=list:longest,longest:full
set wildignore+=*/.git/*,*/bin/*,*/out/*,*/target/*
set noswapfile
set noerrorbells
set grepprg=rg\ --vimgrep\ --smart-case\ --follow

let mapleader = ','

let data_dir = stdpath('data') . '/site'
if empty(glob(data_dir . '/autoload/plug.vim'))
  silent execute '!curl -fLo ' . data_dir . '/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
    autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin()
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'junegunn/seoul256.vim'
Plug 'sindrets/diffview.nvim'
Plug 'neovim/nvim-lspconfig'
Plug 'airblade/vim-gitgutter'
call plug#end()

autocmd VimEnter * if len(filter(values(g:plugs), '!isdirectory(v:val.dir)')) | PlugInstall --sync | source $MYVIMRC | endif

colo seoul256-light

lua << EOF
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    pcall(vim.api.nvim_del_user_command, "EditQuery")
  end,
})

vim.diagnostic.config({
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded' },
  signs = {
    severity = { min = vim.diagnostic.severity.WARN },
  },
})

vim.lsp.config('rust_analyzer', {
  settings = {
    ['rust-analyzer'] = {
      cargo = {
        features = { 'hs-mode' },
      },
      check = {
        overrideCommand = {
          'cargo',
          'check',
          '--tests',
          '--message-format=json',
        },
      },
    },
  },
})
vim.lsp.enable({ 'rust_analyzer', 'zls' })

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local bufnr = args.buf
    local map = function(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
    end

    map('<leader>ce', function() vim.diagnostic.open_float(nil, { focus = false }) end, 'Show line diagnostics')
    map('<leader>cd', vim.lsp.buf.definition, 'LSP go to definition')
    map('<leader>ci', vim.lsp.buf.implementation, 'LSP go to implementation')
    map('<leader>c/', vim.lsp.buf.references, 'LSP find references')
    map('<leader>ch', vim.lsp.buf.hover, 'LSP hover')
    map('<leader>c.', vim.lsp.buf.code_action, 'LSP code action')
    map('<leader>cr', vim.lsp.buf.rename, 'LSP rename')

    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, bufnr, { autotrigger = true })
    end
  end,
})

vim.keymap.set('n', '<leader>cp', function()
  vim.diagnostic.jump({ count = -1, wrap = true, float=true })
end, { silent = true, desc = 'Previous diagnostic (wrap)' })

vim.keymap.set('n', '<leader>cn', function()
  vim.diagnostic.jump({ count = 1, wrap = true, float=true })
end, { silent = true, desc = 'Next diagnostic (wrap)' })
EOF

inoremap <silent><expr> <TAB> pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <silent><expr> <CR> pumvisible() ? "\<C-y>" : "\<CR>"

nnoremap <C-L> :noh<CR><C-L>
nnoremap <leader>p :GFiles<CR>
nnoremap <leader>b :Buffers<CR>
nnoremap <silent><leader>h :pclose<CR>

nnoremap <leader>ev :e $MYVIMRC<CR>
nnoremap <leader>ed :colorscheme seoul256<CR>
nnoremap <leader>el :colorscheme seoul256-light<CR>

nnoremap <leader>gn :GitGutterNextHunk<CR>
nnoremap <leader>gp :GitGutterPrevHunk<CR>
nnoremap <leader>gs :GitGutterPreviewHunk<CR>
nnoremap <leader>gg :GitGutterQuickFix<BAR> copen<CR>
nnoremap <leader>gu :GitGutterUndoHunk<CR>
nnoremap <leader>gd :GitGutterDiffOrig<CR>

nnoremap <leader>dv :DiffviewOpen<CR>
nnoremap <leader>dn ]c
nnoremap <leader>dr :diffget RE<CR>
nnoremap <leader>dl :diffget LO<CR>
nnoremap <leader>db :diffget BASE<CR>
