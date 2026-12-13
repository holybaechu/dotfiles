-- Modus: "modus" picks Operandi or Vivendi from 'background', which Neovim
-- detects from the terminal (and updates when Ghostty switches theme).
vim.pack.add({ "https://github.com/miikanissi/modus-themes.nvim" }, { confirm = false })
require("modus-themes").setup({})
vim.cmd.colorscheme("modus")
