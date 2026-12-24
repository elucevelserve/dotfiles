vim.g.mapleader = " "
vim.g.maplocalleader = "_"

-- vim.opt.clipboard = "unnamedplus"

vim.opt.number = true

vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

vim.opt.list = true
vim.opt.listchars = { tab = "⇥ ", trail = "·", nbsp = "·" }

vim.opt.expandtab = true
vim.opt.relativenumber = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.scrolloff = 5

-- literal tabs for languages that require them
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'make', 'gdscript' },
    callback = function(args)
        vim.bo[args.buf].expandtab = false
    end,
})

vim.pack.add {
    { src = 'https://github.com/neovim/nvim-lspconfig' },
    { src = 'https://github.com/mason-org/mason.nvim' },
    { src = 'https://github.com/mason-org/mason-lspconfig.nvim' },

    { src = 'https://github.com/saghen/blink.lib' },
    { src = 'https://github.com/saghen/blink.cmp' },
    { src = 'https://github.com/folke/snacks.nvim' },
    { src = 'https://github.com/neovim-treesitter/treesitter-parser-registry' },
    { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },

    { src = 'https://github.com/folke/which-key.nvim' },
    { src = 'https://github.com/lewis6991/gitsigns.nvim' },
    { src = 'https://github.com/nvim-lualine/lualine.nvim' },
    { src = 'https://github.com/rafamadriz/friendly-snippets' }
}

-- languages: treesitter parsers and lsp servers declared together
local languages = {
    { 'lua',        lsp = { 'lua_ls' } },
    { 'php',        lsp = { 'intelephense' } },
    { 'c_sharp',    lsp = { 'roslyn_ls' } },
    { 'rust',       lsp = { 'rust_analyzer' } },
    { 'python',     lsp = { 'pylsp' } },
    { 'c',          'cpp',                                    lsp = { 'clangd' } },
    { 'javascript', 'typescript',                             'tsx',               lsp = { 'ts_ls' } },
    { 'yaml',       lsp = { 'yamlls' } },
    { 'json',       lsp = { 'jsonls' } },
    { 'css',        lsp = { 'cssls' } },
    { 'html',       lsp = { 'html', 'emmet_language_server' } },
    { 'toml',       lsp = { 'taplo' } },
    { 'markdown',   'markdown_inline',                        lsp = { 'marksman' } },
    { 'bash',       lsp = { 'bashls' } },
    { 'dockerfile', lsp = { 'dockerls' } },
    { 'vim',        'vimdoc',                                 'query' },
}

local parsers, servers, seen = {}, {}, {}
for _, entry in ipairs(languages) do
    for _, parser in ipairs(entry) do parsers[#parsers + 1] = parser end
    for _, server in ipairs(entry.lsp or {}) do
        if not seen[server] then
            seen[server] = true
            servers[#servers + 1] = server
        end
    end
end

require('mason').setup()
require('mason-lspconfig').setup({
    automatic_enable = { exclude = {} },
    ensure_installed = servers,
})

vim.lsp.enable(servers)

-- format on save
vim.api.nvim_create_autocmd('BufWritePre', {
    group = vim.api.nvim_create_augroup('format_on_save', { clear = true }),
    callback = function(args)
        local clients = vim.lsp.get_clients({ bufnr = args.buf, method = 'textDocument/formatting' })
        if #clients > 0 then
            vim.lsp.buf.format({ bufnr = args.buf })
        end
    end,
})

-- completion
local cmp = require('blink.cmp')
cmp.build():pwait()
cmp.setup({
    keymap = { preset = 'super-tab' },
    signature = {
        enabled = true,
        trigger = { show_on_insert = true, show_on_keyword = true, show_on_accept = true },
    },
})

-- picker
require('snacks').setup({ picker = { enabled = true } })
vim.keymap.set('n', '<leader><space>', function() Snacks.picker.smart() end, { desc = 'Smart Find Files' })
vim.keymap.set('n', '<leader>/', function() Snacks.picker.grep() end, { desc = 'Grep' })
vim.keymap.set('n', '<leader>ff', function() Snacks.picker.files() end, { desc = 'Find Files' })
vim.keymap.set('n', '<leader>fb', function() Snacks.picker.buffers() end, { desc = 'Buffers' })
vim.keymap.set('n', '<leader>sh', function() Snacks.picker.help() end, { desc = 'Help Pages' })

-- syntax
require('nvim-treesitter').install(parsers)
vim.api.nvim_create_autocmd('FileType', {
    callback = function(args) pcall(vim.treesitter.start, args.buf) end,
})

-- git gutter
require('gitsigns').setup()

-- statusline
require('lualine').setup()
