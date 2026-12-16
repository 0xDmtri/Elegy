-- sindrets/diffview.nvim
-- Its other groups link to standard ones (DiffAdd, DiffChange, DiffText, ...).

---@param c elegy.Palette
return function(c)
    return {
        DiffviewNormal = "Normal",
        DiffviewCursorLine = "CursorLine",
        DiffviewDim1 = { fg = c.fg_muted },
        DiffviewPrimary = { fg = c.keyword },
        DiffviewSecondary = { fg = c.func },

        -- File panel
        DiffviewFilePanelTitle = { fg = c.keyword, bold = true },
        DiffviewFilePanelCounter = { fg = c.fg_muted, bold = true },
        DiffviewFilePanelFileName = { fg = c.fg },
        DiffviewFilePanelPath = { fg = c.fg_muted },
        DiffviewFilePanelSelected = { fg = c.func },
        DiffviewFilePanelInsertions = { fg = c.git_add },
        DiffviewFilePanelDeletions = { fg = c.git_delete },
        DiffviewFilePanelConflicts = { fg = c.warn },
        DiffviewFolderName = "Directory",
        DiffviewFolderSign = { fg = c.func },
        DiffviewHash = { fg = c.number },
        DiffviewReference = { fg = c.func },
        DiffviewReflogSelector = { fg = c.escape },

        -- File status
        DiffviewStatusAdded = { fg = c.git_add },
        DiffviewStatusUntracked = { fg = c.git_add },
        DiffviewStatusModified = { fg = c.git_change },
        DiffviewStatusRenamed = { fg = c.git_change },
        DiffviewStatusCopied = { fg = c.git_change },
        DiffviewStatusTypeChange = { fg = c.git_change },
        DiffviewStatusUnmerged = { fg = c.warn },
        DiffviewStatusUnknown = { fg = c.git_delete },
        DiffviewStatusDeleted = { fg = c.git_delete },
        DiffviewStatusBroken = { fg = c.git_delete },
        DiffviewStatusIgnored = { fg = c.fg_muted },

        -- Diff, with enhanced_diff_hl: an added line shown on the old side reads
        -- as a deletion, and the filler of deleted lines recedes.
        DiffviewDiffAddAsDelete = { bg = c.diff_delete_bg },
        DiffviewDiffDelete = { fg = c.border },
        DiffviewDiffDeleteDim = { fg = c.border },
    }
end
