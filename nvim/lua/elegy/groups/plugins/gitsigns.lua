-- lewis6991/gitsigns.nvim
-- Topdelete, Changedelete and Untracked, and the Nr, Cul and Ln variants of
-- the unstaged signs, link to the groups below by default.

local blend = require("elegy.util").blend

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    local hl = {
        GitSignsAdd = { fg = c.git_add },
        GitSignsChange = { fg = c.git_change },
        GitSignsDelete = { fg = c.git_delete },

        GitSignsAddLn = "DiffAdd",
        GitSignsChangeLn = "DiffChange",
        GitSignsAddPreview = "DiffAdd",
        -- Deleted lines are shown as plain text: full ink keeps them readable.
        GitSignsDeletePreview = { fg = c.fg, bg = c.diff_delete_bg },
        GitSignsDeleteVirtLn = { fg = c.fg, bg = c.diff_delete_bg },
        GitSignsNoEOLPreview = { fg = c.fg_muted },
        GitSignsDiffStaged = { fg = c.fg_muted },

        -- Word diff inside a changed line
        GitSignsAddInline = "DiffTextAdd",
        GitSignsChangeInline = "DiffText",
        GitSignsDeleteInline = { fg = c.fg, bg = blend(c.git_delete, c.diff_delete_bg, 0.3) },

        GitSignsCurrentLineBlame = { fg = c.comment, italic = o.italics.comments },
    }

    -- Staged hunks: the same colours, receded towards the background.
    local staged = {
        Add = { c.git_add, "GitSignsAddLn" },
        Change = { c.git_change, "GitSignsChangeLn" },
        Changedelete = { c.git_change, "GitSignsChangeLn" },
        Untracked = { c.git_add, "GitSignsAddLn" },
        Delete = { c.git_delete },
        Topdelete = { c.git_delete },
    }
    for kind, spec in pairs(staged) do
        local color, line = spec[1], spec[2]
        local receded = { fg = blend(color, c.bg_base, 0.5) }
        hl["GitSignsStaged" .. kind] = receded
        hl["GitSignsStaged" .. kind .. "Nr"] = receded
        hl["GitSignsStaged" .. kind .. "Cul"] = receded
        if line then
            hl["GitSignsStaged" .. kind .. "Ln"] = line
        end
    end

    return hl
end
