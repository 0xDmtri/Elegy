-- Record the supported plugins' highlight groups and defaults in
-- scripts/data/plugin_groups.txt for the coverage checks in scripts/check.lua.
--
-- Run it with `make snapshot` (which keeps Neovim's data, state and cache in a
-- temporary directory) after plugins are updated. It needs the plugins
-- themselves, in $ELEGY_PLUGINS (default ~/.local/share/nvim/lazy); it only
-- reads them.

local root = vim.fs.dirname(vim.fs.dirname(vim.fs.abspath(debug.getinfo(1, "S").source:sub(2))))
local plugins = os.getenv("ELEGY_PLUGINS") or vim.fs.joinpath(vim.env.HOME, ".local/share/nvim/lazy")

local names = {
    "plenary.nvim",
    "nvim-web-devicons",
    "blink.cmp",
    "gitsigns.nvim",
    "snacks.nvim",
    "which-key.nvim",
    "neogit",
    "diffview.nvim",
    "markview.nvim",
    "todo-comments.nvim",
    "fidget.nvim",
    "harpoon",
    "nvim-treesitter-context",
    "lazy.nvim",
    "mason.nvim",
    "crates",
}
for _, name in ipairs(names) do
    local dir = vim.fs.joinpath(plugins, name)
    if not vim.uv.fs_stat(dir) then
        io.stderr:write(("snapshot: %s isn't in %s\n"):format(name, plugins))
        os.exit(1)
    end
    vim.opt.rtp:append(dir)
end

local before = {}
for _, name in ipairs(vim.fn.getcompletion("", "highlight")) do
    before[name] = true
end

local failed = false
local function try(name, fn)
    local ok, err = pcall(fn)
    if not ok then
        failed = true
        io.stderr:write(("snapshot: %s: %s\n"):format(name, tostring(err)))
    end
end

-- The default colorscheme, so that a colour a plugin computes or hard-codes
-- shows up as one.
vim.cmd.colorscheme("default")
vim.cmd("runtime! plugin/**/*.lua plugin/**/*.vim")

try("snacks", function()
    require("snacks").setup({
        picker = { enabled = true },
        indent = { enabled = true },
        input = { enabled = true },
        notifier = { enabled = true },
        words = { enabled = true },
        dashboard = { enabled = true },
    })
    for _, mod in ipairs({
        "picker.config.highlights",
        "dashboard",
        "notifier",
        "indent",
        "input",
        "win",
        "scratch",
        "dim",
        "zen",
    }) do
        require("snacks." .. mod)
    end
end)
try("blink.cmp", function()
    require("blink.cmp").setup({})
end)
try("gitsigns", function()
    require("gitsigns").setup({})
end)
try("which-key", function()
    require("which-key").setup({})
    require("which-key.colors").setup()
end)
try("neogit", function()
    require("neogit").setup({})
end)
try("diffview", function()
    require("diffview").setup({})
    require("diffview.hl").setup()
end)
try("markview", function()
    require("markview").setup({})
    require("markview.highlights").setup()
end)
try("todo-comments", function()
    require("todo-comments").setup({})
end)
try("fidget", function()
    require("fidget").setup({})
end)
try("harpoon", function()
    require("harpoon"):setup({})
end)
try("treesitter-context", function()
    require("treesitter-context").setup({})
end)
try("mason", function()
    require("mason").setup({})
    require("mason.ui.colors")
end)
try("lazy", function()
    require("lazy.view.colors").setup()
end)
try("crates", function()
    require("crates").setup({})
end)
vim.wait(500)

local lines = {
    "# Highlight groups defined by the plugins, with their defaults under the default colorscheme.",
    "# Written by scripts/snapshot.lua (make snapshot). Don't edit by hand.",
    "#   Name -> Target   links to Target",
    "#   Name = attrs     has colours of its own (hard-coded, or computed from the colorscheme)",
    "#   Name = -         is defined, with nothing set",
}
local groups = {}
for _, name in ipairs(vim.fn.getcompletion("", "highlight")) do
    if not before[name] then
        local hl = vim.api.nvim_get_hl(0, { name = name, link = true })
        if hl.link then
            groups[#groups + 1] = ("%s -> %s"):format(name, hl.link)
        else
            local attrs = {}
            for key, value in pairs(hl) do
                if key ~= "default" and not key:match("^cterm") then
                    attrs[#attrs + 1] = key .. (type(value) == "number" and ("=#%06x"):format(value) or "")
                end
            end
            table.sort(attrs)
            groups[#groups + 1] = ("%s = %s"):format(name, #attrs > 0 and table.concat(attrs, " ") or "-")
        end
    end
end
table.sort(groups)
vim.list_extend(lines, groups)

local out = vim.fs.joinpath(root, "scripts/data/plugin_groups.txt")
vim.fn.writefile(lines, out)
io.stdout:write(("snapshot: %d groups written to %s\n"):format(#groups, out))
os.exit(failed and 1 or 0)
