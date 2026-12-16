local M = {}

--- Group modules, applied in order. A later module wins on a name clash.
--- fidget.nvim and harpoon define no groups of their own: fidget draws with
--- Title, Question, Constant, WarningMsg, ErrorMsg, Special and Comment, and
--- harpoon's menu with NormalFloat, FloatBorder, FloatTitle and CursorLineNr.
M.modules = {
    "editor",
    "syntax",
    "treesitter",
    "lsp",
    "diagnostics",
    "plugins.blink",
    "plugins.gitsigns",
    "plugins.snacks",
    "plugins.which_key",
    "plugins.neogit",
    "plugins.diffview",
    "plugins.markview",
    "plugins.todo_comments",
    "plugins.treesitter_context",
    "plugins.lazy",
    "plugins.mason",
    "plugins.crates",
}

--- Each module returns `function(c, o)`: `c` is the palette, `o` the resolved
--- options. It returns a table of group name to either an `nvim_set_hl()`
--- definition or the name of a group to link to.
---@param c elegy.Palette
---@param o elegy.Resolved
---@return table<string, vim.api.keyset.highlight|string>
function M.build(c, o)
    local hl = {}
    for _, name in ipairs(M.modules) do
        for group, spec in pairs(require("elegy.groups." .. name)(c, o)) do
            hl[group] = spec
        end
    end
    return hl
end

return M
