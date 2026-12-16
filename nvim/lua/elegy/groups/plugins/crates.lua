-- saecki/crates.nvim
-- The virtual text beside a dependency links to DiagnosticVirtualText*; these
-- are the popup colours it hard-codes.

---@param c elegy.Palette
return function(c)
    return {
        CratesNvimPopupTitle = { fg = c.keyword, bold = true },
        CratesNvimPopupPillText = { fg = c.fg, bg = c.bg_selection },
        CratesNvimPopupPillBorder = { fg = c.bg_selection },
        CratesNvimPopupEnabled = { fg = c.git_add },
        CratesNvimPopupTransitive = { fg = c.info },
        CratesNvimPopupDescription = { fg = c.fg_dim },
        CratesNvimPopupLabel = { fg = c.field },
        CratesNvimPopupValue = { fg = c.string },
        CratesNvimPopupUrl = { fg = c.info, underline = true },
        CratesNvimPopupLoading = { fg = c.fg_muted },
    }
end
