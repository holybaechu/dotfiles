-- Modus: "modus" picks Operandi or Vivendi from 'background', which Neovim
-- detects from the terminal (and updates when Ghostty switches theme).
vim.pack.add({ "https://github.com/miikanissi/modus-themes.nvim" }, { confirm = false })
require("modus-themes").setup({})
vim.cmd.colorscheme("modus")

local o = vim.o
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.cursorlineopt = "number"
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = false
o.laststatus = 3
o.showmode = false
o.winborder = "rounded"
o.list = true
o.listchars = "tab:» ,trail:·,nbsp:␣"
o.fillchars = "eob: "

o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true

o.ignorecase = true
o.smartcase = true
o.splitright = true
o.splitbelow = true
o.undofile = true
o.updatetime = 250
o.confirm = true
o.mouse = "a"
o.clipboard = "unnamedplus"

vim.g.mapleader = " "
vim.keymap.set("n", "<Esc>", "<Cmd>nohlsearch<CR>")
vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function() vim.hl.on_yank() end,
})
