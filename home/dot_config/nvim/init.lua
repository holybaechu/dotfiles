vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Plugins -------------------------------------------------------------------
-- vim.pack installs these on first start and pins them in
-- nvim-pack-lock.json. :lua vim.pack.update() upgrades them.

-- Rebuild parsers whenever nvim-treesitter itself changes. Must exist
-- before vim.pack.add so it also fires on the first install.
vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
        if ev.data.spec.name == "nvim-treesitter" and ev.data.kind ~= "delete" then
            if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
            vim.cmd("TSUpdate")
        end
    end,
})

local gh = function(repo) return "https://github.com/" .. repo end
vim.pack.add({
    gh("miikanissi/modus-themes.nvim"),
    gh("nvim-mini/mini.nvim"),
    { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
    -- A release tag lets blink download its prebuilt Rust fuzzy matcher.
    { src = gh("saghen/blink.cmp"), version = vim.version.range("1") },
    gh("rafamadriz/friendly-snippets"),
    gh("mason-org/mason.nvim"),
    gh("neovim/nvim-lspconfig"),
    gh("mason-org/mason-lspconfig.nvim"),
    gh("stevearc/conform.nvim"),
    gh("nvim-lua/plenary.nvim"),
    gh("mikavilpas/yazi.nvim"),
}, { confirm = false })

-- Look ----------------------------------------------------------------------
-- "modus" picks Operandi or Vivendi from 'background', which Neovim detects
-- from the terminal (and updates when Ghostty switches theme).
require("modus-themes").setup({})
vim.cmd.colorscheme("modus")

-- Options -------------------------------------------------------------------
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
o.pumheight = 12

o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true

o.ignorecase = true
o.smartcase = true
o.inccommand = "split"
o.splitright = true
o.splitbelow = true
o.undofile = true
o.updatetime = 250
o.timeoutlen = 400
o.confirm = true
o.mouse = "a"
o.clipboard = "unnamedplus"

vim.diagnostic.config({
    severity_sort = true,
    virtual_text = { spacing = 2, source = "if_many" },
    float = { source = "if_many" },
})

-- mini.nvim: one plugin, many small modules ---------------------------------
require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()
require("mini.statusline").setup()
require("mini.git").setup()
require("mini.diff").setup({ view = { style = "sign" } })
require("mini.pairs").setup()
require("mini.surround").setup()
require("mini.ai").setup()
require("mini.extra").setup()
require("mini.pick").setup({ window = { config = { border = "rounded" } } })
vim.ui.select = MiniPick.ui_select
-- Yazi also opens for `nvim <dir>`, so netrw never loads.
vim.g.loaded_netrwPlugin = 1
require("yazi").setup({ open_for_directories = true })

local clue = require("mini.clue")
clue.setup({
    triggers = {
        { mode = "n", keys = "<Leader>" },
        { mode = "x", keys = "<Leader>" },
        { mode = "n", keys = "g" },
        { mode = "x", keys = "g" },
        { mode = "n", keys = "[" },
        { mode = "n", keys = "]" },
        { mode = "n", keys = "z" },
        { mode = "x", keys = "z" },
        { mode = "n", keys = "'" },
        { mode = "n", keys = "`" },
        { mode = "n", keys = '"' },
        { mode = "x", keys = '"' },
        { mode = "i", keys = "<C-r>" },
        { mode = "i", keys = "<C-x>" },
        { mode = "n", keys = "<C-w>" },
    },
    clues = {
        { mode = "n", keys = "<Leader>g", desc = "+git" },
        { mode = "n", keys = "<Leader>l", desc = "+lsp" },
        clue.gen_clues.builtin_completion(),
        clue.gen_clues.g(),
        clue.gen_clues.marks(),
        clue.gen_clues.registers(),
        clue.gen_clues.windows({ submode_resize = true }),
        clue.gen_clues.z(),
        clue.gen_clues.square_brackets(),
    },
    window = { delay = 300, config = { width = "auto" } },
})

-- Treesitter ----------------------------------------------------------------
-- Parsers for the languages this repo itself uses are installed up front;
-- any other filetype installs its parser the first time it is opened.
local ts = require("nvim-treesitter")
ts.install({
    "bash", "css", "diff", "fish", "gitcommit", "json", "kdl", "lua",
    "markdown", "markdown_inline", "qmljs", "query", "regex", "toml",
    "vim", "vimdoc", "yaml",
})
local ts_available = {}
for _, lang in ipairs(ts.get_available()) do ts_available[lang] = true end

local function ts_start(buf, lang)
    if not pcall(vim.treesitter.start, buf, lang) then return end
    -- Without indent queries (qmljs, diff) the indentexpr flattens lines.
    if vim.treesitter.query.get(lang, "indents") then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
end

vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not lang then return end
        if vim.treesitter.language.add(lang) then
            ts_start(ev.buf, lang)
        elseif ts_available[lang] and vim.fn.executable("tree-sitter") == 1 then
            -- Only try once per session, so a failed build doesn't repeat
            -- on every buffer.
            ts_available[lang] = nil
            ts.install(lang):await(function()
                if vim.api.nvim_buf_is_valid(ev.buf) then ts_start(ev.buf, lang) end
            end)
        end
    end,
})

-- Completion ----------------------------------------------------------------
-- <C-Space> opens, <C-n>/<C-p> move, <C-y> accepts, <Tab> jumps in snippets.
require("blink.cmp").setup({
    keymap = { preset = "default" },
    completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        menu = { draw = { treesitter = { "lsp" } } },
    },
    signature = { enabled = true },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
})

-- LSP and formatting ----------------------------------------------------------
-- No language is set up yet. Install a server with :Mason and
-- mason-lspconfig enables it; nvim-lspconfig supplies its defaults.
-- Formatters go in formatters_by_ft; without one, the LSP formats.
require("mason").setup({ ui = { border = "rounded" } })
require("mason-lspconfig").setup()
require("conform").setup({
    formatters_by_ft = {},
    format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
        end
        -- Neovim already maps K, grn (rename), gra (action), grr
        -- (references), gri (implementation) and gO (symbols).
        map("gd", vim.lsp.buf.definition, "Go to definition")
        map("<Leader>ls", function() MiniExtra.pickers.lsp({ scope = "document_symbol" }) end, "Symbols")
        map("<Leader>lS", function() MiniExtra.pickers.lsp({ scope = "workspace_symbol" }) end, "Workspace symbols")
        map("<Leader>lh", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
        end, "Toggle inlay hints")
    end,
})

-- Keymaps -------------------------------------------------------------------
local map = function(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { desc = desc }) end
local pick = function(name, opts) return function() MiniPick.builtin[name](opts) end end
local extra = function(name, opts) return function() MiniExtra.pickers[name](opts) end end

map("n", "<Esc>", "<Cmd>nohlsearch<CR>")
map({ "n", "i", "x" }, "<C-s>", "<Cmd>write<CR><Esc>", "Save")
map("n", "<C-h>", "<C-w>h", "Window left")
map("n", "<C-j>", "<C-w>j", "Window down")
map("n", "<C-k>", "<C-w>k", "Window up")
map("n", "<C-l>", "<C-w>l", "Window right")
map("x", "<", "<gv")
map("x", ">", ">gv")

map("n", "<Leader><Leader>", pick("files"), "Find file")
map("n", "<Leader>f", pick("files"), "Find file")
map("n", "<Leader>/", pick("grep_live"), "Grep")
map("n", "<Leader>*", function() MiniPick.builtin.grep({ pattern = vim.fn.expand("<cword>") }) end, "Grep word")
map("n", "<Leader>b", pick("buffers"), "Buffers")
map("n", "<Leader>r", pick("resume"), "Resume picker")
map("n", "<Leader>h", pick("help"), "Help")
map("n", "<Leader>o", extra("oldfiles"), "Recent files")
map("n", "<Leader>d", extra("diagnostic"), "Diagnostics")
map("n", "<Leader>k", extra("keymaps"), "Keymaps")
map("n", "<Leader>e", "<Cmd>Yazi<CR>", "Explorer")
map("n", "<Leader>E", "<Cmd>Yazi cwd<CR>", "Explorer (cwd)")
map({ "n", "x" }, "<Leader>=", function() require("conform").format({ async = true }) end, "Format")
map("n", "<Leader>q", "<Cmd>bdelete<CR>", "Close buffer")

map("n", "<Leader>gg", function()
    vim.cmd("tabnew | terminal lazygit")
    vim.cmd.startinsert()
end, "Lazygit")
map("n", "<Leader>gh", extra("git_hunks"), "Hunks")
map("n", "<Leader>gc", function()
    MiniExtra.pickers.git_commits({ path = vim.api.nvim_buf_get_name(0) })
end, "File commits")
map("n", "<Leader>gd", function() MiniDiff.toggle_overlay(0) end, "Diff overlay")
map("n", "<Leader>gb", "<Cmd>vertical Git blame -- %<CR>", "Blame")

-- Autocommands ----------------------------------------------------------------
vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function() vim.hl.on_yank() end,
})
vim.api.nvim_create_autocmd("TermClose", {
    pattern = "term://*lazygit",
    callback = function(ev) vim.api.nvim_buf_delete(ev.buf, { force = true }) end,
})
-- Reopen files at the last cursor position.
vim.api.nvim_create_autocmd("BufReadPost", {
    callback = function(ev)
        local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
        if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})
