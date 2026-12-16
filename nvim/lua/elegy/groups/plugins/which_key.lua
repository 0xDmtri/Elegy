-- folke/which-key.nvim

---@param c elegy.Palette
return function(c)
    return {
        WhichKey = { fg = c.func },
        WhichKeyGroup = { fg = c.keyword },
        WhichKeyDesc = { fg = c.fg },
        -- Also the footer's labels (close, back, scroll), so it has to read as text.
        WhichKeySeparator = { fg = c.comment },
        WhichKeyValue = { fg = c.fg_muted },
        WhichKeyNormal = "NormalFloat",
        WhichKeyBorder = "FloatBorder",
        WhichKeyTitle = "FloatTitle",
        WhichKeyIcon = { fg = c.func },
        WhichKeyIconAzure = { fg = c.func },
        WhichKeyIconBlue = { fg = c.info },
        WhichKeyIconCyan = { fg = c.escape },
        WhichKeyIconGreen = { fg = c.string },
        WhichKeyIconGrey = { fg = c.fg_muted },
        WhichKeyIconOrange = { fg = c.number },
        WhichKeyIconPurple = { fg = c.type },
        WhichKeyIconRed = { fg = c.error },
        WhichKeyIconYellow = { fg = c.warn },
    }
end
