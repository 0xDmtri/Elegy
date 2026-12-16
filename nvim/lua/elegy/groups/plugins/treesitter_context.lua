-- nvim-treesitter/nvim-treesitter-context

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    return {
        TreesitterContext = { bg = c.bg_surface },
        TreesitterContextLineNumber = { fg = c.linenr, bg = c.bg_surface },
        -- With a transparent editor, a rule under the context marks where it ends.
        TreesitterContextBottom = o.transparent and { underline = true, sp = c.border } or {},
        TreesitterContextLineNumberBottom = "TreesitterContextBottom",
        TreesitterContextSeparator = { fg = c.border },
    }
end
