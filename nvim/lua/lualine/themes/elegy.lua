-- lualine theme. lualine loads it for `theme = "elegy"`, and for
-- `theme = "auto"` while the colorscheme is elegy.
--
-- Only the mode badge is lit; the rest of the bar stays on the surface.

local c = require("elegy").palette()
local o = require("elegy.config").resolve()

local surface = o.transparent and c.none or c.bg_surface

---@param color string the mode's colour
local function mode(color)
    return {
        a = { fg = c.bg_base, bg = color, gui = "bold" },
        b = { fg = c.fg_dim, bg = c.bg_cursorline },
        c = { fg = c.fg_dim, bg = surface },
    }
end

return {
    normal = mode(c.keyword),
    insert = mode(c.func),
    visual = mode(c.type),
    replace = mode(c.error),
    command = mode(c.warn),
    terminal = mode(c.string),
    inactive = {
        a = { fg = c.fg_muted, bg = surface },
        b = { fg = c.fg_muted, bg = surface },
        c = { fg = c.fg_muted, bg = surface },
    },
}
