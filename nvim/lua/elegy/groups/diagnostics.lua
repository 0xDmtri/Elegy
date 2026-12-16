-- Diagnostics: `:help diagnostic-highlights`. Severity shows as a sign, a
-- label and an underline; the code under it keeps its own colours.

local blend = require("elegy.util").blend

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    local hl = {
        DiagnosticDeprecated = { strikethrough = true, sp = c.fg_muted },
        DiagnosticUnnecessary = { fg = c.fg_muted },
    }

    local severities = {
        Error = c.error,
        Warn = c.warn,
        Info = c.info,
        Hint = c.hint,
        Ok = c.git_add,
    }

    for name, color in pairs(severities) do
        hl["Diagnostic" .. name] = { fg = color }
        hl["DiagnosticSign" .. name] = { fg = color }
        hl["DiagnosticFloating" .. name] = { fg = color }
        hl["DiagnosticUnderline" .. name] = { sp = color, undercurl = true }
        -- A faint tint of the severity behind the label sets it apart from code.
        hl["DiagnosticVirtualText" .. name] = {
            fg = color,
            bg = o.transparent and c.none or blend(color, c.bg_base, 0.1),
        }
        hl["DiagnosticVirtualLines" .. name] = { fg = color }
    end

    return hl
end
