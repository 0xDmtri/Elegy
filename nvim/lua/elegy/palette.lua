-- The Elegy palette, Night: every colour of the theme, as specified in
-- docs/palette.md. day.lua holds the same roles for a light 'background'.
--
-- Highlight groups (lua/elegy/groups/**) refer only to these names, never to
-- raw hex, so a change here re-colours the whole theme. scripts/check.lua
-- fails when this table and docs/palette.md disagree.

---@class elegy.Palette
local palette = {
    none = "NONE",

    -- Editor
    bg_base = "#171620", -- Normal, signs, gutter
    bg_dim = "#111119", -- inactive pane, backdrops, shadows
    bg_surface = "#1e1d28", -- statusline, tabs, context
    bg_float = "#23222e", -- completion menu, docs, floats
    bg_cursorline = "#252432", -- current row
    bg_selection = "#3f3755", -- Visual and selected menu row
    border = "#524d66", -- float outlines and splits, not text
    fg = "#eae6eb", -- Normal text, local variables, selected labels
    fg_dim = "#c5c3cf", -- secondary labels, inactive text
    fg_muted = "#a0a0b4", -- metadata, inlay hints
    linenr = "#706e84", -- inactive gutter numbers and completion scrollbar
    comment = "#8e91a6", -- comments and documentation

    -- Code
    keyword = "#f181e6", -- declarations, control flow, imports, modifiers
    func = "#76d5e6", -- function and method names, declarations and calls
    type = "#bca6fc", -- types, traits, primitives, type parameters
    string = "#95e990", -- strings, characters, paths
    number = "#f7a77a", -- numbers, floats, numeric suffixes
    constant = "#f6bbdc", -- constants, booleans, enum variants
    macro = "#ff91b8", -- macros, attributes, decorators
    lifetime = "#64c7a1", -- deep mint for lifetimes and labels
    param = "#d1b7e4", -- parameters
    field = "#dcd5e3", -- fields and properties
    namespace = "#b4b5c9", -- modules and qualifiers
    escape = "#8ee8cb", -- escapes and format specifiers
    operator = "#bab6d1", -- operators, arrows and references
    punct = "#9995ad", -- delimiters, brackets and separators

    -- Signals and diffs
    error = "#ff6472",
    warn = "#f4d568",
    info = "#71aeff",
    hint = "#9ec1ad",
    bright_magenta = "#d78ffb", -- ANSI 13 and Markview's seventh accent
    git_add = "#8bd77c", -- added line sign
    git_change = "#758dff", -- changed line sign
    git_delete = "#f66475", -- deleted line sign
    diff_add_bg = "#192822", -- added row
    diff_change_bg = "#20243c", -- changed row
    diff_delete_bg = "#331d29", -- removed row
    diff_text_bg = "#2f3359", -- changed fragment only
}

return palette
