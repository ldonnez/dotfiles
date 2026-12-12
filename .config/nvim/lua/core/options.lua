-- Enable the experimental UI2 message and command-line UI.
require("vim._core.ui2").enable()

local o = vim.o
local opt = vim.opt
local g = vim.g
local state_dir = vim.fn.stdpath("state")

g.loaded_perl_provider = 0
g.loaded_python3_provider = 0
g.loaded_ruby_provider = 0
g.loaded_node_provider = 0

o.number = true
opt.path:append("**")
o.expandtab = true
o.tabstop = 2
o.shiftwidth = 2
o.splitbelow = true
o.splitright = true
o.list = true
o.winwidth = 79
o.diffopt = "hiddenoff"
o.showmatch = true
o.showmode = false
o.updatetime = 300
o.shortmess = "aT"
o.cursorline = true
o.conceallevel = 2
o.foldmethod = "expr"
o.foldexpr = vim.treesitter.foldexpr
o.foldlevelstart = 20
o.foldtext = ""
o.foldcolumn = "auto:1"
o.undofile = true
o.backup = true
o.writebackup = true
o.backupdir = state_dir .. "/backup//"
o.directory = state_dir .. "/swap//"
o.undodir = state_dir .. "/undo//"
o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
o.timeoutlen = 300
o.winborder = "rounded"

-- nvim options that accept a table. We have to disable type check on these lines until neovim upstream updates to the correct typings.
---@diagnostic disable-next-line: assign-type-mismatch, missing-fields
opt.listchars = { tab = ">.", trail = "~", extends = ">", precedes = "<", nbsp = "␣" }
---@diagnostic disable-next-line: assign-type-mismatch, missing-fields
opt.fillchars = {
  fold = " ",
  foldinner = " ",
  foldsep = " ",
}
---@diagnostic disable-next-line: assign-type-mismatch, missing-fields
opt.completeopt = { "menu", "menuone", "noselect", "preview" }
---@diagnostic disable-next-line: assign-type-mismatch, missing-fields
opt.wildignore = { "*/tmp/*", "*.so", "*.swp", "*.zip", "*.jpg", "*.png", ".git/*", "node_modules/*" }
---@diagnostic disable-next-line: assign-type-mismatch, missing-fields
opt.clipboard = { "unnamed", "unnamedplus" }
