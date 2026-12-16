-- folke/snacks.nvim: picker (and explorer), dashboard, notifier, indent, input.
-- A snacks window looks its groups up from the specific to the general, e.g.
-- SnacksPickerInputBorder -> SnacksPickerBorder -> FloatBorder, so only the
-- ones that differ from the float defaults are set here.

local blend = require("elegy.util").blend

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    local float = o.transparent and c.none or c.bg_float

    local hl = {
        -- Windows
        SnacksNormal = "NormalFloat",
        SnacksNormalNC = "NormalFloat",
        SnacksWinBar = "Title",
        SnacksWinBarNC = { fg = c.fg_muted, bold = true },
        SnacksBackdrop = { bg = c.bg_dim },
        SnacksTitle = "FloatTitle",
        SnacksFooter = "FloatFooter",
        SnacksFooterKey = { fg = c.func },
        SnacksFooterDesc = { fg = c.fg_muted },
        SnacksWinKey = { fg = c.func },
        SnacksWinKeySep = { fg = c.linenr },
        SnacksWinKeyDesc = { fg = c.fg_dim },
        SnacksWinSeparator = "WinSeparator",
        SnacksDim = { fg = c.linenr },
        SnacksScratchTitle = "FloatTitle",
        SnacksZenIcon = { fg = c.keyword },

        -- Picker
        SnacksPicker = "NormalFloat",
        SnacksPickerBorder = "FloatBorder",
        SnacksPickerTitle = "FloatTitle",
        SnacksPickerInputBorder = "FloatBorder",
        SnacksPickerInputTitle = "FloatTitle",
        SnacksPickerInputSearch = { fg = c.keyword },
        SnacksPickerPrompt = { fg = c.keyword },
        SnacksPickerMatch = { fg = c.func, bold = true },
        SnacksPickerSearch = "Search",
        SnacksPickerSpecial = { fg = c.escape },
        SnacksPickerLabel = { fg = c.escape },
        SnacksPickerListCursorLine = { bg = c.bg_selection },
        SnacksPickerPreviewCursorLine = "CursorLine",
        SnacksPickerSelected = { fg = c.keyword },
        SnacksPickerUnselected = { fg = c.linenr },
        SnacksPickerToggle = { fg = c.info },
        SnacksPickerTotals = { fg = c.fg_muted },
        SnacksPickerSpinner = { fg = c.func },
        SnacksPickerPickWin = "Search",
        SnacksPickerPickWinCurrent = "CurSearch",

        -- Picker: items
        SnacksPickerFile = { fg = c.fg },
        SnacksPickerDir = { fg = c.fg_muted },
        SnacksPickerDirectory = "Directory",
        SnacksPickerPathHidden = { fg = c.fg_muted },
        SnacksPickerPathIgnored = { fg = c.linenr },
        SnacksPickerLink = { fg = c.escape },
        SnacksPickerLinkBroken = { fg = c.error },
        SnacksPickerDimmed = { fg = c.fg_muted },
        SnacksPickerComment = "Comment",
        SnacksPickerDesc = { fg = c.fg_muted },
        SnacksPickerDelim = "Delimiter",
        SnacksPickerRow = { fg = c.fg_muted },
        SnacksPickerCol = { fg = c.linenr },
        SnacksPickerIdx = { fg = c.linenr },
        SnacksPickerTree = { fg = c.border },
        SnacksPickerCmd = "Function",
        SnacksPickerCode = "@markup.raw",
        SnacksPickerRule = { fg = c.border },
        SnacksPickerTime = { fg = c.fg_muted },
        SnacksPickerRegister = { fg = c.number },
        SnacksPickerKeymapMode = { fg = c.number },
        SnacksPickerKeymapLhs = { fg = c.func },
        SnacksPickerKeymapRhs = { fg = c.fg_muted },
        SnacksPickerBufNr = { fg = c.number },
        SnacksPickerBufFlags = { fg = c.fg_muted },
        SnacksPickerBufType = { fg = c.type },
        SnacksPickerFileType = { fg = c.type },

        -- Picker: git
        SnacksPickerGitStatus = { fg = c.fg_muted },
        SnacksPickerGitStatusAdded = { fg = c.git_add },
        SnacksPickerGitStatusModified = { fg = c.git_change },
        SnacksPickerGitStatusDeleted = { fg = c.git_delete },
        SnacksPickerGitStatusRenamed = { fg = c.git_change },
        SnacksPickerGitStatusCopied = { fg = c.git_change },
        SnacksPickerGitStatusUntracked = { fg = c.fg_muted },
        SnacksPickerGitStatusIgnored = { fg = c.linenr },
        SnacksPickerGitStatusUnmerged = { fg = c.warn },
        SnacksPickerGitStatusStaged = { fg = c.git_add },
        SnacksPickerGitCommit = { fg = c.number },
        SnacksPickerGitBranch = { fg = c.func },
        SnacksPickerGitBranchCurrent = { fg = c.func, bold = true },
        SnacksPickerGitDate = { fg = c.fg_muted },
        SnacksPickerGitAuthor = { fg = c.fg_dim },
        SnacksPickerGitIssue = { fg = c.number },
        SnacksPickerGitType = { fg = c.keyword },
        SnacksPickerGitScope = { fg = c.namespace },
        SnacksPickerGitBreaking = { fg = c.error, bold = true },
        SnacksPickerGitDetached = { fg = c.warn },

        -- Dashboard
        SnacksDashboardNormal = "Normal",
        SnacksDashboardHeader = { fg = c.keyword },
        SnacksDashboardTitle = { fg = c.keyword, bold = true },
        SnacksDashboardIcon = { fg = c.func },
        SnacksDashboardKey = { fg = c.func },
        SnacksDashboardDesc = { fg = c.fg },
        SnacksDashboardFile = { fg = c.fg },
        SnacksDashboardDir = { fg = c.fg_muted },
        SnacksDashboardSpecial = { fg = c.type },
        SnacksDashboardFooter = { fg = c.fg_muted },

        -- Indent guides are drawn lines, not text: they sit under the border
        -- colour, and the current scope's guide takes it.
        SnacksIndent = { fg = blend(c.border, c.bg_base, 0.5), nocombine = true },
        SnacksIndentBlank = "SnacksIndent",
        SnacksIndentScope = { fg = c.border, nocombine = true },
        SnacksIndentChunk = "SnacksIndentScope",

        -- Input
        SnacksInputNormal = "NormalFloat",
        SnacksInputBorder = "FloatBorder",
        SnacksInputTitle = "FloatTitle",
        SnacksInputIcon = { fg = c.func },

        -- Notifier history
        SnacksNotifierHistory = "NormalFloat",
        SnacksNotifierHistoryTitle = "FloatTitle",
        SnacksNotifierHistoryDateTime = { fg = c.fg_muted },
        SnacksNotifierMinimal = "NormalFloat",
    }

    -- Notifier: one set per level. The border, icon and title carry the level.
    local levels = {
        Error = c.error,
        Warn = c.warn,
        Info = c.info,
        Debug = c.fg_muted,
        Trace = c.fg_muted,
    }
    for level, color in pairs(levels) do
        hl["SnacksNotifier" .. level] = { fg = c.fg, bg = float }
        hl["SnacksNotifierBorder" .. level] = { fg = color, bg = float }
        hl["SnacksNotifierIcon" .. level] = { fg = color }
        hl["SnacksNotifierTitle" .. level] = { fg = color, bold = true }
        hl["SnacksNotifierFooter" .. level] = { fg = c.fg_muted }
    end

    return hl
end
