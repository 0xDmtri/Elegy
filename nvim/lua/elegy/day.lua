-- Elegy Day: the same roles as palette.lua (Night), with the colours of
-- docs/day.md. The theme uses this table while 'background' is light. Same
-- shape as palette.lua, so either can be handed to the highlight groups and to
-- groups/terminal.lua. scripts/check.lua fails when this table and docs/day.md
-- disagree.

---@type elegy.Palette
local day = {
    none = "NONE",

    -- Surfaces and ink
    bg_base = "#f6f3f5", -- paper, gutter and terminal
    bg_dim = "#e5e3ed", -- recessed panels
    bg_surface = "#eae6eb", -- tabs, status and context
    bg_float = "#fcf9fb", -- menu and float
    bg_cursorline = "#ece8f5", -- active line and current tmux window
    bg_selection = "#e0d4f6", -- selected text and completion
    border = "#a69cb3", -- splits, outlines, whitespace
    fg = "#312f3a", -- normal text, names, selected text
    fg_dim = "#454755", -- secondary text, ANSI white
    fg_muted = "#5d5b6f", -- inlays, metadata, inactive windows
    linenr = "#817e91", -- inactive gutter numbers and completion scrollbar
    comment = "#666476", -- italic comments, suggestions, tmux menu and popup titles

    -- Code
    keyword = "#a31388", -- control flow, declarations and badges
    func = "#006278", -- calls and methods
    type = "#6240ad", -- traits and types
    string = "#256620", -- strings, characters and paths
    number = "#9d4518", -- numbers and suffixes
    constant = "#84365e", -- constants, booleans and variants
    macro = "#ac2857", -- macros and decorators
    lifetime = "#004935", -- deep mint for lifetimes and labels
    param = "#704e93", -- parameters
    field = "#403748", -- fields
    namespace = "#545570", -- modules
    escape = "#00685b", -- escapes and formatting
    operator = "#514b68", -- operators and references
    punct = "#68637c", -- delimiters

    -- Signals and diffs
    error = "#bb1831", -- errors and bell
    warn = "#7d5700", -- warnings, prefix and active search
    info = "#165ca0", -- information
    hint = "#42645d", -- hints
    bright_magenta = "#853b99", -- ANSI 13 and Markview's seventh accent
    git_add = "#146735", -- added lines
    git_change = "#394eb0", -- changed lines
    git_delete = "#b3283c", -- deleted lines
    diff_add_bg = "#e0f1e1", -- added row
    diff_change_bg = "#e5e9fc", -- changed row
    diff_delete_bg = "#f9e5e9", -- removed row
    diff_text_bg = "#c9d3fa", -- changed fragment
}

return day
