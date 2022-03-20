-- LSP stuff (Install servers with LspInstall and not LSPInstall)
local lsp_installer = require("nvim-lsp-installer")
lsp_installer.on_server_ready(function(server)
  local opts = {}
  server:setup(opts)
end)

local keymap = vim.api.nvim_set_keymap
keymap('n', 'gd', ':lua vim.lsp.buf.definition()<cr>', {noremap = true, silent = true})
keymap('n', 'gD', ':lua vim.lsp.buf.declaration()<cr>', {noremap = true, silent = true})
keymap('n', 'gi', ':lua vim.lsp.buf.implementation()<cr>', {noremap = true, silent = true})
keymap('n', 'gt', ':lua vim.lsp.buf.type_definition()<cr>', {noremap = true, silent = true})
keymap('n', '<c-k>', ':lua vim.lsp.buf.signature_help()<cr>', {noremap = true, silent = true})
keymap('n', 'K', ':lua vim.lsp.buf.hover()<cr>', {noremap = true, silent = true})
keymap('n', '<space>e', ':lua vim.diagnostic.open_float()<CR>', {noremap = true, silent = true})
keymap('n', '[d', ':lua vim.diagnostic.goto_prev()<CR>', {noremap = true, silent = true})
keymap('n', ']d', ':lua vim.diagnostic.goto_next()<CR>', {noremap = true, silent = true})
keymap('n', '<space>f', ':lua vim.lsp.buf.formatting()<CR>', {noremap = true, silent = true})

local cmp = require'cmp'

cmp.setup({
    snippet = {
      -- REQUIRED - you must specify a snippet engine
      expand = function(args)
        vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users.
        -- require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
        -- require('snippy').expand_snippet(args.body) -- For `snippy` users.
        -- vim.fn["UltiSnips#Anon"](args.body) -- For `ultisnips` users.
      end,
    },
    mapping = {
        ['<C-b>'] = cmp.mapping(cmp.mapping.scroll_docs(-4), { 'i', 'c' }),
        ['<C-f>'] = cmp.mapping(cmp.mapping.scroll_docs(4), { 'i', 'c' }),
        ['<C-Space>'] = cmp.mapping(cmp.mapping.complete(), { 'i', 'c' }),
        ['<C-y>'] = cmp.config.disable, -- Specify `cmp.config.disable` if you want to remove the default `<C-y>` mapping.
        ['<C-e>'] = cmp.mapping({
            i = cmp.mapping.abort(),
            c = cmp.mapping.close(),
        }),
        ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
    },
    sources = cmp.config.sources({
        { name = 'nvim_lsp' },
        { name = 'vsnip' },
    }, {
        { name = 'buffer' },
    })
})

-- Set configuration for specific filetype.
cmp.setup.filetype('gitcommit', {
    sources = cmp.config.sources({
        { name = 'cmp_git' }, -- You can specify the `cmp_git` source if you were installed it.
    }, {
        { name = 'buffer' },
    })
})

-- Use buffer source for `/` (if you enabled `native_menu`, this won't work anymore).
cmp.setup.cmdline('/', {
    sources = {
        { name = 'buffer' }
    }
})

-- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
cmp.setup.cmdline(':', {
    sources = cmp.config.sources({
        { name = 'path' }
    }, {
        { name = 'cmdline' }
    })
})

-- Setup lspconfig.
local capabilities = require('cmp_nvim_lsp').update_capabilities(vim.lsp.protocol.make_client_capabilities())
-- -- Replace <YOUR_LSP_SERVER> with each lsp server you've enabled.
-- require('lspconfig')['clangd'].setup {
--     capabilities = capabilities
-- }
-- require('lspconfig')['pyright'].setup {
--     capabilities = capabilities
-- }
-- require('lspconfig')['texlab'].setup {
--     capabilities = capabilities
-- }
-- require('lspconfig')['pylsp'].setup {
--     capabilities = capabilities
-- }

local servers = { 'pyright', 'pylsp', 'clangd', 'texlab' }
for _, lsp in pairs(servers) do
  require('lspconfig')[lsp].setup {
    capabilities = capabilities,
    flags = {
      -- This will be the default in neovim 0.7+
      debounce_text_changes = 150,
    }
  }
end
