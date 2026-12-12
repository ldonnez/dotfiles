local user_command = vim.api.nvim_create_user_command

-- Restores all plugins from lockfile
user_command("PackRestore", function()
  return vim.pack.update(nil, { target = "lockfile" })
end, {
  desc = "Restores all plugins from lockfile",
})

-- Shows info about active LSP's.
user_command("LspInfo", function()
  vim.cmd("checkhealth vim.lsp")
end, {
  desc = "Shows info about active LSP's",
})
