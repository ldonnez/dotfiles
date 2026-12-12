local g = vim.g
local keymap = vim.keymap

g.mapleader = ","

keymap.set("i", "jj", "<esc>", { silent = true, desc = "Remap escape" })
keymap.set("n", "j", "gj", { silent = true, desc = "Move down by display line" })
keymap.set("n", "k", "gk", { silent = true, desc = "Move up by display line" })

keymap.set("n", "<S-l>", ":bnext<CR>", { silent = true, desc = "Next buffer" })
keymap.set("n", "<S-h>", ":bprevious<CR>", { silent = true, desc = "Previous buffer" })

keymap.set("n", "<leader>y", function()
  local path = vim.fn.expand("%")
  ---@cast path string
  local relative_path = vim.fn.fnamemodify(path, ":~:.")

  vim.fn.setreg("+", relative_path)

  print("Copied to clipboard: " .. relative_path)
end, { silent = true, desc = "Copy current file path to clipboard" })

keymap.set("n", "<leader><space>", function()
  local view = vim.fn.winsaveview() -- Wrap to save cursor position

  vim.cmd([[%s/\s\+$//e]]) -- remove trailing whitespace
  vim.cmd([[%s/\r//ge]]) -- remove ^M characters

  vim.fn.winrestview(view)
end, { silent = true, desc = "Remove whitespace and ^M" })

keymap.set(
  "v",
  "*",
  [[y/\V<C-R>=escape(@",'/\')<CR><CR>]],
  { silent = true, desc = "Find other occurrences of visually selected text" }
)
