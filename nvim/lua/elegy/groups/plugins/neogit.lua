-- NeogitOrg/neogit
-- Neogit derives its colours from the colorscheme when a group isn't set, so
-- everything it would compute is set here. Groups it links to one of these
-- (NeogitChangeMstaged, NeogitUnstagedchanges, ...) follow by themselves.

local blend = require("elegy.util").blend

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    local base = o.transparent and c.none or c.bg_base
    local float = o.transparent and c.none or c.bg_float

    local hl = {
        NeogitNormal = "Normal",
        NeogitNormalFloat = "NormalFloat",
        NeogitFloatBorder = "FloatBorder",
        NeogitCursorLine = "CursorLine",
        NeogitCursorLineNr = "CursorLineNr",
        NeogitWinSeparator = "WinSeparator",
        NeogitSubtleText = { fg = c.fg_muted },

        -- Status buffer
        NeogitSectionHeader = { fg = c.keyword, bold = true },
        NeogitSectionHeaderCount = { fg = c.fg_muted },
        NeogitBranch = { fg = c.func, bold = true },
        NeogitBranchHead = { fg = c.func, bold = true, underline = true },
        NeogitRemote = { fg = c.string, bold = true },
        NeogitUnmergedInto = { fg = c.type, bold = true },
        NeogitUnpushedTo = { fg = c.type, bold = true },
        NeogitUnpulledFrom = { fg = c.type, bold = true },
        NeogitStatusHEAD = { fg = c.fg },
        NeogitObjectId = { fg = c.fg_muted },
        NeogitStash = { fg = c.fg_muted },
        NeogitRebaseDone = { fg = c.fg_muted },
        NeogitTagName = { fg = c.warn },
        NeogitTagDistance = { fg = c.fg_muted },
        NeogitFilePath = { fg = c.func },
        NeogitActiveItem = { fg = c.bg_base, bg = c.keyword, bold = true },

        NeogitChangeModified = { fg = c.git_change, bold = true },
        NeogitChangeAdded = { fg = c.git_add, bold = true },
        NeogitChangeNewFile = { fg = c.git_add, bold = true },
        NeogitChangeDeleted = { fg = c.git_delete, bold = true },
        NeogitChangeRenamed = { fg = c.type, bold = true },
        NeogitChangeCopied = { fg = c.func, bold = true },
        NeogitChangeUpdated = { fg = c.number, bold = true },
        NeogitChangeUnmerged = { fg = c.warn, bold = true },

        -- Hunks. Plain is a hunk the cursor is outside of, Highlight the hunk it
        -- is in, Cursor the line it is on. Diff lines are plain text, so they take
        -- full ink over the tint; the hunk in focus is the brighter one.
        NeogitHunkHeader = { fg = c.fg_muted, bg = c.bg_surface, bold = true },
        NeogitHunkHeaderHighlight = { fg = c.fg, bg = c.bg_selection, bold = true },
        NeogitHunkHeaderCursor = { fg = c.fg, bg = c.bg_selection, bold = true },
        NeogitHunkMergeHeader = { fg = c.fg_muted, bg = c.bg_surface, bold = true },
        NeogitHunkMergeHeaderHighlight = { fg = c.warn, bg = c.bg_selection, bold = true },
        NeogitHunkMergeHeaderCursor = { fg = c.warn, bg = c.bg_selection, bold = true },
        NeogitDiffHeader = { fg = c.func, bg = c.bg_surface, bold = true },
        NeogitDiffHeaderHighlight = { fg = c.func, bg = c.bg_surface, bold = true },
        NeogitDiffContext = { fg = c.fg_muted, bg = base },
        NeogitDiffContextHighlight = { fg = c.fg_dim, bg = c.bg_surface },
        NeogitDiffContextCursor = { fg = c.fg, bg = c.bg_cursorline },
        NeogitDiffAdditions = { fg = c.git_add },
        NeogitDiffAdd = { fg = c.fg_dim, bg = c.diff_add_bg },
        NeogitDiffAddHighlight = { fg = c.fg, bg = c.diff_add_bg },
        NeogitDiffAddCursor = { fg = c.fg, bg = blend(c.git_add, c.diff_add_bg, 0.15) },
        NeogitDiffAddInline = "DiffTextAdd",
        NeogitDiffDeletions = { fg = c.git_delete },
        NeogitDiffDelete = { fg = c.fg_dim, bg = c.diff_delete_bg },
        NeogitDiffDeleteHighlight = { fg = c.fg, bg = c.diff_delete_bg },
        NeogitDiffDeleteCursor = { fg = c.fg, bg = blend(c.git_delete, c.diff_delete_bg, 0.15) },
        NeogitDiffDeleteInline = { fg = c.fg, bg = blend(c.git_delete, c.diff_delete_bg, 0.3) },

        -- Commit view and floats
        NeogitCommitViewHeader = { fg = c.fg, bg = c.bg_selection, bold = true },
        NeogitCommitViewDescription = { fg = c.fg },
        NeogitFloatHeader = { bg = float, bold = true },
        NeogitFloatHeaderHighlight = { fg = c.keyword, bg = float, bold = true },

        -- Popups
        NeogitPopupSectionTitle = { fg = c.keyword, bold = true },
        NeogitPopupBranchName = { fg = c.func },
        NeogitPopupBold = { bold = true },
        NeogitPopupSwitchKey = { fg = c.func },
        NeogitPopupSwitchEnabled = { fg = c.escape },
        NeogitPopupSwitchDisabled = { fg = c.fg_muted },
        NeogitPopupOptionKey = { fg = c.func },
        NeogitPopupOptionEnabled = { fg = c.escape },
        NeogitPopupOptionDisabled = { fg = c.fg_muted },
        NeogitPopupConfigKey = { fg = c.func },
        NeogitPopupConfigEnabled = { fg = c.escape },
        NeogitPopupConfigDisabled = { fg = c.fg_muted },
        NeogitPopupActionKey = { fg = c.func },
        NeogitPopupActionDisabled = { fg = c.fg_muted },

        -- Command history
        NeogitCommandText = { fg = c.fg_dim },
        NeogitCommandTime = { fg = c.fg_muted },
        NeogitCommandCodeNormal = { fg = c.git_add },
        NeogitCommandCodeError = { fg = c.error },

        -- Signatures
        NeogitSignatureGood = { fg = c.git_add },
        NeogitSignatureBad = { fg = c.error, bold = true },
        NeogitSignatureMissing = { fg = c.type },
        NeogitSignatureNone = { fg = c.fg_muted },
        NeogitSignatureGoodUnknown = { fg = c.info },
        NeogitSignatureGoodExpired = { fg = c.number },
        NeogitSignatureGoodExpiredKey = { fg = c.warn },
        NeogitSignatureGoodRevokedKey = { fg = c.error },
    }

    -- Log graph: one palette colour per lane colour, plain and bold.
    local graph = {
        Red = c.error,
        Green = c.git_add,
        Yellow = c.warn,
        Blue = c.git_change,
        Purple = c.type,
        Cyan = c.func,
        Orange = c.number,
        White = c.fg,
        Gray = c.fg_muted,
    }
    for name, color in pairs(graph) do
        hl["NeogitGraph" .. name] = { fg = color }
        hl["NeogitGraphBold" .. name] = { fg = color, bold = true }
    end
    hl.NeogitGraphAuthor = { fg = c.number }

    return hl
end
