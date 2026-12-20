-- Neovim config

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.pack.add({
    "https://github.com/nvim-mini/mini.nvim",
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/MeanderingProgrammer/render-markdown.nvim",
    "https://github.com/shortcuts/no-neck-pain.nvim",
})

-- markdown rendering
vim.api.nvim_create_autocmd("FileType", {
    pattern = "markdown",
    callback = function()
        vim.opt_local.conceallevel = 2
        vim.opt_local.wrap = true
        vim.opt_local.linebreak = true
    end,
})

vim.opt.termguicolors = true
vim.opt.background = "dark"

vim.cmd.colorscheme("minischeme")

-- General options
vim.opt.number = true
vim.opt.signcolumn = "yes"
vim.opt.completeopt = "menu,menuone,noinsert,popup"
vim.opt.ignorecase = true
vim.opt.infercase = true

-- Folds
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
--vim.opt.foldexpr = "v:lua.vim.lsp.foldexpr()"
vim.opt.foldlevel = 99
vim.opt.foldcolumn = "1"

-- LSP completion
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)

        if client and client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, {
                autotrigger = true,
            })
        end
    end,
})

-- TypeScript / JavaScript LSP
vim.lsp.config("ts_ls", {
    cmd = { "typescript-language-server", "--stdio" },

    filetypes = {
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
    },

    root_markers = {
        "package.json",
        "tsconfig.json",
        "jsconfig.json",
        ".git",
    },
})

vim.lsp.enable("ts_ls")

-- JSON LSP
vim.lsp.config("jsonls", {
    cmd = { "vscode-json-language-server", "--stdio" },
    filetypes = { "json", "jsonc" },

    init_options = {
        provideFormatter = true,
    },

    settings = {
        json = {
            validate = {
                enable = true,
            },
        },
    },
})

vim.lsp.enable("jsonls")

-- Go LSP
vim.lsp.config("gopls", {
    cmd = { "/opt/homebrew/bin/gopls" },
    filetypes = { "go", "gomod", "gowork", "gotmpl" },
    settings = {
        gopls = {
            staticcheck = true,
            gofumpt = true,
            analyses = {
                unusedparams = true,
                nilness = true,
                shadow = true,
            },
        },
    },
})

vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
})

vim.lsp.enable("gopls")

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "json", "jsonc" },
    callback = function()
        vim.bo.shiftwidth = 2
        vim.bo.tabstop = 2
        vim.bo.expandtab = true
    end,
})

-- Treesitter
vim.api.nvim_create_autocmd("FileType", {
    pattern = {
        "go",
        "gomod",
        "gosum",
        "gowork",

        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",

	"json",
	"jsonc",
    },
    callback = function()
        vim.treesitter.start()
    end,
})

-- Format Go files on save
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = {
        "*.go",
        "*.js",
        "*.jsx",
        "*.ts",
        "*.tsx",
	"*.json",
    },
    callback = function()
        vim.lsp.buf.format({ async = false })
    end,
})

-- Completion trigger
vim.keymap.set("i", "<C-n>", function()
    vim.lsp.completion.get()
end)

-- Keymaps
local map = vim.keymap.set

map("n", "gd", vim.lsp.buf.definition)
map("n", "gr", vim.lsp.buf.references)
map("n", "K", vim.lsp.buf.hover)

map("n", "<leader>rn", vim.lsp.buf.rename)
map("n", "<leader>ca", vim.lsp.buf.code_action)

map("n", "[d", vim.diagnostic.goto_prev)
map("n", "]d", vim.diagnostic.goto_next)
map("n", "<leader>d", vim.diagnostic.open_float)
map("n", "<leader>q", vim.diagnostic.setloclist)

-- Copy to system clipboard
-- In normal mode: copy from cursor to end of line
vim.keymap.set({'n'}, '<leader>y', '"+y$')
-- In visual mode: copy the selection
vim.keymap.set({'v'}, '<leader>y', '"+y')

-- Paste from system clipboard
-- In normal mode: paste after cursor
vim.keymap.set({'n'}, '<leader>p', '"+p')
-- In visual mode: replace selection with clipboard content
vim.keymap.set({'v'}, '<leader>p', '"+p')

-- No neck pain setup
require("no-neck-pain").setup({
    width = 120,
    mappings = { enabled = true },
    autocmds = { enableOnVimEnter = true, skipEnteringNoNeckPainBuffer = true, },
})

-- Mini.nvim modules
require("mini.statusline").setup()
require("mini.pick").setup()
require("mini.files").setup()
require("mini.diff").setup({
    view = {
        style = "sign",
    },
})
require("mini.icons").setup()
require("mini.surround").setup()

map("n", "<leader>ff", function()
    MiniPick.builtin.files()
end)

map("n", "<leader>fg", function()
    MiniPick.builtin.grep_live()
end)

map("n", "<leader>fb", function()
    MiniPick.builtin.buffers()
end)

map("n", "<leader>fh", function()
    MiniPick.builtin.help()
end)

map("n", "<leader>fr", function()
    MiniPick.builtin.resume()
end)

map("n", "<leader>e", function()
    MiniFiles.open(vim.api.nvim_buf_get_name(0))
end, { desc = "Explore current file directory" })

require("mini.misc").setup()

-- Toggle fullscreen floating zoom on the current split
vim.keymap.set("n", "<leader>z", function()
  MiniMisc.zoom()
end, { desc = "Toggle split zoom" })

-- Optional: Allow toggling zoom directly from inside a terminal split
vim.keymap.set("t", "<leader>z", [[<C-\><C-n><Cmd>lua MiniMisc.zoom()<CR>]], { desc = "Toggle split zoom" })


-- terminal mode
-- Jump out of terminal splits directly with Ctrl + h/j/k/l
vim.keymap.set("t", "<C-h>", [[<C-\><C-n><C-w>h]], { desc = "Move to left split" })
vim.keymap.set("t", "<C-j>", [[<C-\><C-n><C-w>j]], { desc = "Move to lower split" })
vim.keymap.set("t", "<C-k>", [[<C-\><C-n><C-w>k]], { desc = "Move to upper split" })
vim.keymap.set("t", "<C-l>", [[<C-\><C-n><C-w>l]], { desc = "Move to right split" })

-- Optional: Press Esc twice to easily exit Terminal mode
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
