-- The editor UI: `:help highlight-groups`.

local blend = require("elegy.util").blend

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    -- With `transparent`, the editor, floats and bars take the terminal's
    -- background. Menus and line highlights keep theirs, to stay readable.
    local base = o.transparent and c.none or c.bg_base
    local surface = o.transparent and c.none or c.bg_surface
    local float = o.transparent and c.none or c.bg_float
    local inactive = o.dim_inactive and not o.transparent and c.bg_dim or base

    return {
        -- Text area
        Normal = { fg = c.fg, bg = base },
        NormalNC = { fg = c.fg, bg = inactive },
        EndOfBuffer = { fg = o.transparent and c.border or c.bg_base },
        NonText = { fg = c.linenr },
        Whitespace = { fg = c.border },
        SpecialKey = { fg = c.linenr },
        Conceal = { fg = c.fg_muted },
        Dimmed = { fg = c.fg_muted },
        Directory = { fg = c.func },
        Title = { fg = c.keyword, bold = true },
        Bold = { bold = true },
        Italic = { italic = true },
        BoldItalic = { bold = true, italic = true },

        -- Cursor
        Cursor = { fg = c.bg_base, bg = c.fg },
        lCursor = "Cursor",
        CursorIM = "Cursor",
        TermCursor = "Cursor",
        MCursor = { fg = c.bg_base, bg = c.fg_muted },
        MCursorVisual = "Visual",
        CursorLine = { bg = c.bg_cursorline },
        CursorColumn = { bg = c.bg_cursorline },
        ColorColumn = { bg = c.bg_surface },
        MatchParen = { fg = c.func, bg = c.bg_selection, bold = true },

        -- Gutter. No background of its own: it takes the window's, so it also
        -- sits right inside a float (a picker's preview, say).
        LineNr = { fg = c.linenr },
        LineNrAbove = "LineNr",
        LineNrBelow = "LineNr",
        CursorLineNr = { fg = c.fg },
        SignColumn = { fg = c.linenr },
        CursorLineSign = "SignColumn",
        FoldColumn = { fg = c.linenr },
        CursorLineFold = "FoldColumn",
        Folded = { fg = c.fg_muted, bg = c.bg_surface },

        -- Selection and search
        -- A selection sets its own ink: a comment would be 3.6:1 on it otherwise.
        Visual = { fg = c.fg, bg = c.bg_selection },
        VisualNOS = "Visual",
        Search = { fg = c.fg, bg = blend(c.warn, c.bg_base, 0.3) },
        CurSearch = { fg = c.bg_base, bg = c.warn },
        IncSearch = "CurSearch",
        Substitute = { fg = c.bg_base, bg = c.error },
        QuickFixLine = { fg = c.fg, bg = c.bg_selection, bold = true },
        -- Adjacent tabstops can all sit on the cursor line.
        SnippetTabstop = { bg = c.bg_cursorline, sp = c.type, underdotted = true },
        SnippetTabstopActive = { fg = c.fg, bg = c.bg_selection, bold = true },

        -- Windows, bars and separators
        WinSeparator = { fg = c.border },
        VertSplit = "WinSeparator",
        StatusLine = { fg = c.fg_dim, bg = surface },
        StatusLineNC = { fg = c.fg_muted, bg = surface },
        StatusLineTerm = "StatusLine",
        StatusLineTermNC = "StatusLineNC",
        StatusLineRemote = { fg = c.info, bg = surface },
        TabLine = { fg = c.fg_muted, bg = surface },
        TabLineFill = { bg = surface },
        TabLineSel = { fg = c.fg, bg = base, bold = true },
        WinBar = { fg = c.fg_dim, bg = base, bold = true },
        WinBarNC = { fg = c.fg_muted, bg = inactive },

        -- Floating windows
        NormalFloat = { fg = c.fg, bg = float },
        FloatBorder = { fg = c.border, bg = float },
        FloatTitle = { fg = c.keyword, bg = float, bold = true },
        FloatFooter = { fg = c.fg_muted, bg = float },
        FloatShadow = { bg = c.bg_dim, blend = 80 },
        FloatShadowThrough = { bg = c.bg_dim, blend = 100 },

        -- Popup menu and completion
        Pmenu = { fg = c.fg_dim, bg = c.bg_float },
        PmenuSel = { fg = c.fg, bg = c.bg_selection },
        PmenuKind = { fg = c.fg_muted, bg = c.bg_float },
        PmenuKindSel = { fg = c.fg_dim, bg = c.bg_selection },
        PmenuExtra = { fg = c.fg_muted, bg = c.bg_float },
        PmenuExtraSel = { fg = c.fg_dim, bg = c.bg_selection },
        PmenuMatch = { fg = c.func, bold = true },
        PmenuMatchSel = { fg = c.func, bold = true },
        PmenuSbar = { bg = c.bg_float },
        PmenuThumb = { bg = c.linenr },
        PmenuBorder = { fg = c.border, bg = c.bg_float },
        PmenuShadow = "FloatShadow",
        PmenuShadowThrough = "FloatShadowThrough",
        WildMenu = "PmenuSel",
        ComplMatchIns = {},
        ComplHint = { fg = c.comment },
        ComplHintMore = { fg = c.fg_muted },
        PreInsert = { fg = c.comment },

        -- Messages
        MsgArea = { fg = c.fg },
        MsgSeparator = { fg = c.border, bg = surface },
        ModeMsg = { fg = c.fg_dim, bold = true },
        MoreMsg = { fg = c.info },
        Question = { fg = c.info },
        ErrorMsg = { fg = c.error },
        WarningMsg = { fg = c.warn },
        OkMsg = { fg = c.git_add },
        StderrMsg = { fg = c.error },
        StdoutMsg = {},

        -- Spelling
        SpellBad = { sp = c.error, undercurl = true },
        SpellCap = { sp = c.warn, undercurl = true },
        SpellLocal = { sp = c.info, undercurl = true },
        SpellRare = { sp = c.hint, undercurl = true },

        -- Diff. The rows are tinted and keep their syntax colours; only the changed
        -- fragment sets its own ink. DiffDelete has none either: diffview draws
        -- the old side's lines with it.
        DiffAdd = { bg = c.diff_add_bg },
        DiffChange = { bg = c.diff_change_bg },
        DiffDelete = { bg = c.diff_delete_bg },
        DiffText = { fg = c.fg, bg = c.diff_text_bg, bold = true },
        DiffTextAdd = { fg = c.fg, bg = blend(c.git_add, c.diff_add_bg, 0.3), bold = true },
        Added = { fg = c.git_add },
        Changed = { fg = c.git_change },
        Removed = { fg = c.git_delete },

        -- Legacy syntax groups other plugins link to (diff, git and health buffers)
        diffAdded = "Added",
        diffChanged = "Changed",
        diffRemoved = "Removed",
        diffFile = { fg = c.func },
        diffOldFile = { fg = c.git_delete },
        diffNewFile = { fg = c.git_add },
        diffLine = { fg = c.fg_muted },
        diffIndexLine = { fg = c.fg_muted },
        diffSubname = { fg = c.fg_dim },
        healthError = { fg = c.error },
        healthWarning = { fg = c.warn },
        healthSuccess = { fg = c.git_add },

        -- Debugging (`:help termdebug`)
        debugPC = { bg = c.bg_selection },
        debugBreakpoint = { fg = c.error },
    }
end
