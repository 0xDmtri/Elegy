-- mason-org/mason.nvim

---@param c elegy.Palette
return function(c)
    return {
        MasonNormal = "NormalFloat",
        MasonBackdrop = { bg = c.bg_dim },
        MasonHeader = { fg = c.bg_base, bg = c.keyword, bold = true },
        MasonHeaderSecondary = { fg = c.bg_base, bg = c.func, bold = true },
        MasonHeading = { bold = true },
        MasonHighlight = { fg = c.func },
        MasonHighlightBlock = { fg = c.bg_base, bg = c.func },
        MasonHighlightBlockBold = { fg = c.bg_base, bg = c.func, bold = true },
        MasonHighlightSecondary = { fg = c.keyword },
        MasonHighlightBlockSecondary = { fg = c.bg_base, bg = c.keyword },
        MasonHighlightBlockBoldSecondary = { fg = c.bg_base, bg = c.keyword, bold = true },
        MasonLink = { fg = c.info, underline = true },
        MasonMuted = { fg = c.fg_muted },
        MasonMutedBlock = { fg = c.fg, bg = c.bg_selection },
        MasonMutedBlockBold = { fg = c.fg, bg = c.bg_selection, bold = true },
        MasonError = { fg = c.error },
        MasonWarning = { fg = c.warn },
    }
end
