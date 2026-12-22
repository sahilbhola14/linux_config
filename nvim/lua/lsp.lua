-- LSP + completion.
-- Language servers are NOT installed by install.sh: put them on PATH yourself
-- (e.g. `npm i -g pyright`, clangd from LLVM, `cargo install texlab` / brew).
-- Servers that are not found are simply not started.
local servers = { "pyright", "clangd", "texlab" }

-- Diagnostics mappings
local opts = { noremap = true, silent = true }
vim.keymap.set("n", "<space>e", vim.diagnostic.open_float, opts)
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
vim.keymap.set("n", "<space>q", vim.diagnostic.setloclist, opts)

-- Buffer-local mappings once a server attaches
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  callback = function(args)
    local o = { noremap = true, silent = true, buffer = args.buf }
    local buf = vim.lsp.buf
    vim.keymap.set("n", "gD", buf.declaration, o)
    vim.keymap.set("n", "gd", buf.definition, o)
    vim.keymap.set("n", "K", buf.hover, o)
    vim.keymap.set("n", "gi", buf.implementation, o)
    vim.keymap.set("n", "<C-k>", buf.signature_help, o)
    vim.keymap.set("n", "<space>wa", buf.add_workspace_folder, o)
    vim.keymap.set("n", "<space>wr", buf.remove_workspace_folder, o)
    vim.keymap.set("n", "<space>wl", function()
      print(vim.inspect(buf.list_workspace_folders()))
    end, o)
    vim.keymap.set("n", "<space>D", buf.type_definition, o)
    vim.keymap.set("n", "<space>rn", buf.rename, o)
    vim.keymap.set("n", "<space>ca", buf.code_action, o)
    vim.keymap.set("n", "gr", buf.references, o)
    vim.keymap.set("n", "<space>f", function() buf.format({ async = true }) end, o)
  end,
})

-- Completion (nvim-cmp). Skipped quietly until plugins are installed.
local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_cmp, cmp = pcall(require, "cmp")
if ok_cmp then
  cmp.setup({
    snippet = {
      expand = function(args)
        vim.fn["vsnip#anonymous"](args.body)
      end,
    },
    mapping = {
      ["<C-b>"] = cmp.mapping(cmp.mapping.scroll_docs(-4), { "i", "c" }),
      ["<C-f>"] = cmp.mapping(cmp.mapping.scroll_docs(4), { "i", "c" }),
      ["<C-Space>"] = cmp.mapping(cmp.mapping.complete(), { "i", "c" }),
      ["<C-y>"] = cmp.config.disable,
      ["<C-e>"] = cmp.mapping({ i = cmp.mapping.abort(), c = cmp.mapping.close() }),
      ["<CR>"] = cmp.mapping.confirm({ select = true }),
    },
    sources = cmp.config.sources(
      { { name = "nvim_lsp" }, { name = "vsnip" } },
      { { name = "buffer" } }
    ),
  })
  cmp.setup.cmdline("/", {
    mapping = cmp.mapping.preset.cmdline(),
    sources = { { name = "buffer" } },
  })
  cmp.setup.cmdline(":", {
    mapping = cmp.mapping.preset.cmdline(),
    sources = cmp.config.sources({ { name = "path" } }, { { name = "cmdline" } }),
  })

  local ok_caps, cmp_lsp = pcall(require, "cmp_nvim_lsp")
  if ok_caps then
    capabilities = cmp_lsp.default_capabilities()
  end
end

-- Servers. nvim-lspconfig supplies the per-server defaults.
if vim.fn.has("nvim-0.11") == 1 then
  vim.lsp.config("*", { capabilities = capabilities })
  vim.lsp.enable(servers)
else
  local ok_lsp, lspconfig = pcall(require, "lspconfig")
  if ok_lsp then
    for _, name in ipairs(servers) do
      lspconfig[name].setup({ capabilities = capabilities })
    end
  end
end
