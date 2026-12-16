-- folke/todo-comments.nvim
-- It builds these from the Diagnostic groups; setting them here keeps the
-- colours the theme's own.

---@param c elegy.Palette
return function(c)
    local hl = {}
    local keywords = {
        FIX = c.error,
        TODO = c.info,
        HACK = c.warn,
        WARN = c.warn,
        PERF = c.type,
        NOTE = c.hint,
        TEST = c.type,
    }
    for keyword, color in pairs(keywords) do
        hl["TodoBg" .. keyword] = { fg = c.bg_base, bg = color, bold = true }
        hl["TodoFg" .. keyword] = { fg = color }
        hl["TodoSign" .. keyword] = { fg = color }
    end
    return hl
end
