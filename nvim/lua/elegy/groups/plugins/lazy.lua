-- folke/lazy.nvim
-- Most of its groups link to standard ones; these are the ones worth owning.

---@param c elegy.Palette
return function(c)
    return {
        LazyNormal = "NormalFloat",
        LazyH1 = { fg = c.bg_base, bg = c.keyword, bold = true },
        LazyH2 = { fg = c.keyword, bold = true },
        LazyButton = { fg = c.fg_dim, bg = c.bg_surface },
        LazyButtonActive = { fg = c.fg, bg = c.bg_selection, bold = true },
        LazySpecial = { fg = c.func },
        LazyDimmed = { fg = c.fg_muted },
        LazyProp = { fg = c.fg_muted },
        LazyProgressDone = { fg = c.keyword },
        LazyProgressTodo = { fg = c.border },
        LazyReasonRuntime = { fg = c.macro }, -- links to an undefined @macro by default
    }
end
