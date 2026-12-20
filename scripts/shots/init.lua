-- Isolated screenshot configuration. Load the theme from this repository
-- and the plugins from ELEGY_PLUGINS.

local root = assert(vim.env.ELEGY_ROOT, "ELEGY_ROOT isn't set")
local plugins = assert(vim.env.ELEGY_PLUGINS, "ELEGY_PLUGINS isn't set")
local opts = vim.json.decode(vim.env.ELEGY_SHOT)

vim.opt.rtp:prepend(vim.fs.joinpath(root, "nvim"))
vim.opt.rtp:append(vim.env.ELEGY_SITE) -- treesitter parsers and queries

-- Editor defaults shared by all screenshot scenes.
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.o.wrap = false
vim.o.hlsearch = false
vim.o.expandtab = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.splitbelow = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.updatetime = 150
vim.o.timeout = true
vim.o.timeoutlen = 300
vim.o.completeopt = "menuone,noselect"
vim.o.swapfile = false
vim.o.shadafile = "NONE"
vim.o.showmode = false
vim.o.laststatus = 3
vim.o.cursorline = opts.cursorline == true
vim.diagnostic.config({ virtual_text = false, severity_sort = true })

require("elegy").setup(opts.elegy or {})
-- Night or Day: the theme follows 'background'.
vim.o.background = opts.background or "dark"
vim.cmd.colorscheme("elegy")
-- A wrong runtime path would leave Neovim's own colours, and still draw.
assert(vim.g.colors_name == "elegy", "the Elegy colorscheme didn't load")

if opts.scene == "terminal" then
    return
end

-- Only load plugins used by this scene. In particular, the UI scene owns
-- progress notifications so live indexing never covers the Rust examples.
local names = { "nvim-web-devicons", "lualine.nvim", "snacks.nvim", "nvim-treesitter-context" }
if opts.git then
    vim.list_extend(names, { "plenary.nvim", "gitsigns.nvim", "todo-comments.nvim" })
end
local extra = {
    rust = { "blink.cmp", "friendly-snippets" },
    ui = { "blink.cmp", "friendly-snippets", "which-key.nvim", "fidget.nvim", "harpoon" },
    git = { "neogit", "diffview.nvim" },
    markdown = { "markview.nvim" },
}
vim.list_extend(names, extra[opts.scene] or {})
local enabled, missing = {}, {}
for _, name in ipairs(names) do
    local dir = vim.fs.joinpath(plugins, name)
    if vim.uv.fs_stat(dir) then
        vim.opt.rtp:append(dir)
        enabled[name] = true
    else
        missing[#missing + 1] = name
    end
end
if #missing > 0 then
    vim.g.elegy_shot_missing = missing
    return
end

local function setup(name, fn)
    if not enabled[name] then
        return
    end
    local ok, err = pcall(fn)
    if not ok then
        vim.g.elegy_shot_errors = vim.list_extend(vim.g.elegy_shot_errors or {}, { name .. ": " .. tostring(err) })
    end
end

-- Enable treesitter highlighting for every installed parser.
vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].syntax = ""
        end
    end,
})

setup("lualine.nvim", function()
    require("lualine").setup({
        options = {
            theme = "auto",
            icons_enabled = true,
            component_separators = "|",
            section_separators = "",
            disabled_filetypes = { "lazy", "snacks_picker_list" },
        },
    })
end)

setup("snacks.nvim", function()
    require("snacks").setup({
        picker = { enabled = true },
        indent = { enabled = true },
        input = { enabled = true },
        notifier = { enabled = true, timeout = 60000 },
        words = { enabled = true },
    })
end)

setup("blink.cmp", function()
    require("blink.cmp").setup({
        keymap = {
            preset = "none",
            ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
            ["<CR>"] = { "accept", "fallback" },
            ["<C-k>"] = { "select_prev", "fallback_to_mappings" },
            ["<C-j>"] = { "select_next", "fallback_to_mappings" },
        },
        sources = { default = { "lsp", "path", "snippets", "buffer" } },
        signature = { enabled = false },
        cmdline = { keymap = { preset = "inherit" } },
        completion = {
            menu = { border = "rounded" },
            documentation = { window = { border = "rounded" } },
        },
    })
end)

setup("gitsigns.nvim", function()
    require("gitsigns").setup({
        signs = {
            add = { text = "+" },
            change = { text = "~" },
            delete = { text = "_" },
            topdelete = { text = "‾" },
            changedelete = { text = "~" },
        },
    })
end)

setup("which-key.nvim", function()
    require("which-key").setup({})
    require("which-key").add({
        { "<leader>g", group = "+Git" },
        { "<leader>s", group = "+Search" },
        { "<leader>sf", function() end, desc = "Files" },
        { "<leader>sg", function() end, desc = "Grep" },
        { "<leader>sh", function() end, desc = "Help Tags" },
        { "<leader>gg", "<cmd>Neogit<cr>", desc = "Neogit" },
        { "<leader>gs", function() end, desc = "Stage hunk" },
        { "<leader>gB", function() end, desc = "Git browse" },
        { "<leader>?", function() end, desc = "Find recently opened files" },
        { "<leader>/", function() end, desc = "Fuzzily search in current buffer" },
        { "<leader>mp", function() end, desc = "Toggle document preview" },
    })
end)

setup("neogit", function()
    require("neogit").setup({
        integrations = { diffview = true, snacks = true },
        diff_viewer = "diffview",
    })
end)

setup("diffview.nvim", function()
    require("diffview").setup({ enhanced_diff_hl = true })
end)

setup("markview.nvim", function()
    require("markview").setup({
        experimental = { prefer_nvim = true },
        preview = {
            icon_provider = "devicons",
            filetypes = { "markdown" },
            modes = { "n", "no", "c", "i" },
            hybrid_modes = { "i" },
        },
    })
end)

setup("todo-comments.nvim", function()
    require("todo-comments").setup({
        signs = true,
        highlight = { comments_only = true, keyword = "wide", after = "fg" },
    })
end)

setup("fidget.nvim", function()
    require("fidget").setup({ notification = { poll_rate = 1 } })
end)

setup("harpoon", function()
    vim.fn.mkdir(vim.fn.stdpath("data"), "p") -- where it keeps its list
    require("harpoon"):setup({})
end)

setup("nvim-treesitter-context", function()
    require("treesitter-context").setup({ max_lines = 5 })
end)

if opts.lsp then
    local capabilities = require("blink.cmp").get_lsp_capabilities()
    vim.lsp.config("rust_analyzer", {
        cmd = { "rust-analyzer" },
        filetypes = { "rust" },
        root_markers = { "Cargo.toml" },
        capabilities = capabilities,
        settings = {
            ["rust-analyzer"] = {
                semanticHighlighting = { strings = { enable = true } },
                lens = { enable = true },
            },
        },
    })
    vim.lsp.enable("rust_analyzer")
end
