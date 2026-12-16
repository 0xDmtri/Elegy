-- OXY2DEV/markview.nvim
-- Markview computes a palette from the colorscheme for any group left unset.
-- Its headings use Palette1..6, so those follow the theme's heading colours.

local blend = require("elegy.util").blend

---@param c elegy.Palette
return function(c)
    local hl = {
        -- Code
        MarkviewCode = { bg = c.bg_surface },
        MarkviewCodeInfo = { fg = c.fg_muted, bg = c.bg_surface },
        MarkviewCodeFg = { fg = c.bg_surface },
        MarkviewInlineCode = { fg = c.string, bg = c.bg_surface },

        -- Block quotes and callouts
        MarkviewBlockQuoteDefault = { fg = c.fg_muted },
        MarkviewBlockQuoteError = { fg = c.error },
        MarkviewBlockQuoteWarn = { fg = c.warn },
        MarkviewBlockQuoteNote = { fg = c.info },
        MarkviewBlockQuoteOk = { fg = c.git_add },
        MarkviewBlockQuoteSpecial = { fg = c.type },

        -- Checkboxes
        MarkviewCheckboxChecked = { fg = c.git_add },
        MarkviewCheckboxUnchecked = { fg = c.fg_muted },
        MarkviewCheckboxPending = { fg = c.warn },
        MarkviewCheckboxProgress = { fg = c.info },
        MarkviewCheckboxCancelled = { fg = c.fg_muted },
        MarkviewCheckboxStriked = { fg = c.fg_muted, strikethrough = true },

        -- Links
        MarkviewHyperlink = "@markup.link.label",
        MarkviewImage = "@markup.link.label",
        MarkviewEmail = "@markup.link.url",

        -- Lists
        MarkviewListItemMinus = { fg = c.operator },
        MarkviewListItemPlus = { fg = c.operator },
        MarkviewListItemStar = { fg = c.operator },

        -- Tables
        MarkviewTableHeader = { fg = c.fg, bold = true },
        MarkviewTableBorder = { fg = c.border },
        MarkviewTableAlignLeft = { fg = c.punct },
        MarkviewTableAlignCenter = { fg = c.punct },
        MarkviewTableAlignRight = { fg = c.punct },

        MarkviewSubscript = { fg = c.number },
        MarkviewSuperscript = { fg = c.number },
    }

    -- Palette 0 is the neutral one, 1..6 are the six heading levels (the same
    -- colours as @markup.heading.1..6), 7 is spare.
    local colors = {
        [0] = c.fg_muted,
        c.keyword,
        c.func,
        c.type,
        c.string,
        c.number,
        c.constant,
        c.bright_magenta,
    }
    for n = 0, 7 do
        local color = colors[n]
        local tint = blend(color, c.bg_base, 0.12)
        hl["MarkviewPalette" .. n] = { fg = color, bg = tint }
        hl["MarkviewPalette" .. n .. "Fg"] = { fg = color }
        hl["MarkviewPalette" .. n .. "Bg"] = { bg = tint }
        hl["MarkviewPalette" .. n .. "Sign"] = { fg = color }
        if n <= 6 then
            -- The icon in a code block's label.
            hl["MarkviewIcon" .. n] = { fg = color, bg = c.bg_surface }
        end
    end
    for n = 1, 6 do
        hl["MarkviewHeading" .. n] = { fg = colors[n], bg = blend(colors[n], c.bg_base, 0.12), bold = true }
        hl["MarkviewHeading" .. n .. "Sign"] = { fg = colors[n] }
    end

    -- Horizontal rules fade from the background up to the border colour.
    for n = 0, 9 do
        hl["MarkviewGradient" .. n] = { fg = blend(c.border, c.bg_base, n / 9) }
    end

    return hl
end
