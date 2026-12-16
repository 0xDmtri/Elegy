-- saghen/blink.cmp

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    local hl = {
        BlinkCmpMenu = "Pmenu",
        BlinkCmpMenuBorder = "PmenuBorder",
        BlinkCmpMenuSelection = "PmenuSel",
        BlinkCmpScrollBarThumb = "PmenuThumb",
        BlinkCmpScrollBarGutter = "PmenuSbar",

        BlinkCmpLabel = { fg = c.fg_dim },
        BlinkCmpLabelMatch = { fg = c.func, bold = true },
        BlinkCmpLabelDeprecated = { fg = c.fg_muted, strikethrough = true },
        BlinkCmpLabelDetail = { fg = c.fg_muted },
        BlinkCmpLabelDescription = { fg = c.fg_muted },
        BlinkCmpSource = { fg = c.fg_muted },
        BlinkCmpGhostText = { fg = c.comment, italic = o.italics.comments },

        BlinkCmpDoc = "NormalFloat",
        BlinkCmpDocBorder = "FloatBorder",
        BlinkCmpDocSeparator = "FloatBorder",
        BlinkCmpDocCursorLine = "CursorLine",

        BlinkCmpSignatureHelp = "NormalFloat",
        BlinkCmpSignatureHelpBorder = "FloatBorder",
        BlinkCmpSignatureHelpActiveParameter = "LspSignatureActiveParameter",

        BlinkCmpKind = { fg = c.fg_muted },
    }

    -- The icon of each completion kind takes the colour its syntax has.
    local kinds = {
        Text = c.fg_muted,
        Method = c.func,
        Function = c.func,
        Constructor = c.type,
        Field = c.field,
        Variable = c.fg,
        Class = c.type,
        Interface = c.type,
        Module = c.namespace,
        Property = c.field,
        Unit = c.number,
        Value = c.number,
        Enum = c.type,
        Keyword = c.keyword,
        Snippet = c.escape,
        Color = c.escape,
        File = c.fg_dim,
        Reference = c.operator,
        Folder = c.func,
        EnumMember = c.constant,
        Constant = c.constant,
        Struct = c.type,
        Event = c.type,
        Operator = c.operator,
        TypeParameter = c.type,
    }
    for kind, color in pairs(kinds) do
        hl["BlinkCmpKind" .. kind] = { fg = color }
    end

    return hl
end
