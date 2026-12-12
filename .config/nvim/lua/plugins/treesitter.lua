local pack = require("pack_wrapper")

local parsers = {
  "javascript",
  "typescript",
  "html",
  "css",
  "tsx",
  "vim",
  "vimdoc",
  "lua",
  "json",
  "yaml",
  "prisma",
  "graphql",
  "http",
  "markdown",
  "markdown_inline",
  "haskell",
  "sql",
  "terraform",
  "go",
  "bash",
  "xml",
  "make",
  "gitignore",
  "git_config",
  "git_rebase",
  "gitcommit",
}

pack.load({
  { "https://github.com/nvim-treesitter/nvim-treesitter" },
  setup = function()
    local ts = require("nvim-treesitter")
    ts.install(parsers):wait(300000) -- Wait max. 5 minutes.

    local group = vim.api.nvim_create_augroup("TreesitterSetup", { clear = true })
    local ignore_filetypes = { "checkhealth", "lazy", "json", "csv", "zsh", "diff", "http" }
    local available_parsers = ts.get_available()

    local function start(buf, lang)
      vim.treesitter.start(buf, lang)
      vim.bo[buf].indentexpr = ts.indentexpr
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      callback = function(event)
        if vim.tbl_contains(ignore_filetypes, event.match) then
          return
        end

        local lang = vim.treesitter.language.get_lang(event.match)
        if not lang then
          return
        end

        if vim.treesitter.language.add(lang) then
          start(event.buf, lang)
        elseif vim.list_contains(available_parsers, lang) then
          ts.install({ lang }):await(function(err)
            if not err and vim.api.nvim_buf_is_valid(event.buf) and vim.treesitter.language.add(lang) then
              start(event.buf, lang)
            end
          end)
        end
      end,
    })
  end,
})

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})
