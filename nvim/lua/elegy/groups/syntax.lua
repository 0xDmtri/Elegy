-- The classic syntax groups: `:help group-name`. Treesitter captures and
-- semantic tokens mostly link to these.

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    local it = o.italics

    return {
        Comment = { fg = c.comment, italic = it.comments },

        Constant = { fg = c.constant },
        String = { fg = c.string },
        Character = { fg = c.string },
        Regexp = { fg = c.escape },
        Number = { fg = c.number },
        Float = "Number",
        Boolean = { fg = c.constant },

        Identifier = { fg = c.fg },
        Function = { fg = c.func },

        Statement = { fg = c.keyword, italic = it.keywords },
        Keyword = { fg = c.keyword, italic = it.keywords },
        Conditional = "Keyword",
        Repeat = "Keyword",
        Exception = "Keyword",
        Label = { fg = c.lifetime },
        rustLifetime = "Label",
        rustLabel = "Label",
        Operator = { fg = c.operator },

        PreProc = { fg = c.macro },
        Include = "Keyword",
        Define = "PreProc",
        Macro = "PreProc",
        PreCondit = "PreProc",

        Type = { fg = c.type },
        -- In the classic syntax files these are the words `static`, `struct` and
        -- `typedef` themselves, not the names that follow them.
        StorageClass = "Keyword",
        Structure = "Keyword",
        Typedef = "Keyword",

        Special = { fg = c.escape },
        SpecialChar = { fg = c.escape },
        Tag = { fg = c.keyword },
        Delimiter = { fg = c.punct },
        SpecialComment = { fg = c.fg_muted, italic = it.comments },
        Debug = { fg = c.warn },

        Underlined = { underline = true },
        Ignore = { fg = c.linenr },
        Error = { fg = c.error },
        Todo = { fg = c.warn, bold = true },

        -- Quickfix and location lists. A source position is part of the
        -- result, so give it more contrast than a gutter number.
        qfFileName = "Directory",
        qfLineNr = { fg = c.fg_dim },
        qfSeparator1 = "Delimiter",
        qfSeparator2 = "Delimiter",
        qfText = { fg = c.fg },
        qfError = "DiagnosticError",
        qfWarning = "DiagnosticWarn",
        qfInfo = "DiagnosticInfo",
        qfNote = "DiagnosticHint",

        -- Git's commit buffer. The syntax file owns the summary length and
        -- identifies which section each path belongs to.
        gitcommitSummary = { fg = c.fg, bold = true },
        gitcommitOverflow = "WarningMsg",
        gitcommitBranch = { fg = c.func, bold = true },
        gitcommitHeader = { fg = c.fg_dim, bold = true },
        gitcommitHash = "Number",
        gitcommitSelectedType = { fg = c.git_add, bold = true },
        gitcommitSelectedFile = "Added",
        gitcommitDiscardedType = "WarningMsg",
        gitcommitDiscardedFile = { fg = c.fg_dim },
        gitcommitUntrackedFile = { fg = c.fg_muted },
        gitcommitUnmergedType = { fg = c.error, bold = true },
        gitcommitUnmergedFile = "ErrorMsg",
    }
end
