local pack = require("pack_wrapper")

local servers = {
  cssls = {},
  eslint = {},
  html = {},
  jsonls = {},
  ansiblels = {},
  graphql = {},
  hls = { filetypes = { "haskell", "lhaskell", "cabal" } },
  yamlls = {
    settings = {
      yaml = { schemas = { ["https://json.schemastore.org/github-workflow.json"] = "/.github/workflows/*" } },
    },
  },
  emmylua_ls = {},
  tailwindcss = {},
  prismals = {},
  terraformls = {},
  tsc = {},
  oxlint = {},
  bashls = {},
  gopls = {},
  kulala_ls = {},
  golangci_lint_ls = {},
}

pack.load({
  { "https://github.com/neovim/nvim-lspconfig" },
  events = { "BufReadPost" },
  setup = function()
    for server, config in pairs(servers) do
      vim.lsp.config(server, config)
    end

    vim.lsp.enable(vim.tbl_keys(servers))
  end,
})

local group = vim.api.nvim_create_augroup("LspConfig", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    local bufnr = event.buf

    if not client then
      return
    end

    ---@param lhs string
    ---@param rhs string|fun()
    ---@param desc string
    local function nmap(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
    end

    nmap("<C-k>", vim.lsp.buf.signature_help, "Show signature")
    nmap("gd", vim.lsp.buf.definition, "Go to definition")
    nmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    nmap("gi", vim.lsp.buf.implementation, "Go to implementation")
    nmap("gr", vim.lsp.buf.references, "Find references")
    nmap("<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
    nmap("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    nmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
    nmap("<leader>e", vim.diagnostic.open_float, "Show diagnostic")

    if client.name == "eslint" then
      client.server_capabilities.documentFormattingProvider = true
    elseif client.name == "terraformls" then
      -- Temporarily disable semantic tokens due to high CPU usage and crashes.
      -- https://github.com/neovim/neovim/issues/36257
      -- https://github.com/hashicorp/terraform-ls/issues/2094
      client.server_capabilities.semanticTokensProvider = nil
    end
  end,
})
