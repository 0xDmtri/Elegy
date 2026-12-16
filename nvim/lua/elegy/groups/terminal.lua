--- The 16 terminal colours, in order: terminal_color_0 .. terminal_color_15.
--- They reuse the palette: the normal row takes the signal colours, the bright
--- row their syntax counterparts.
---@param c elegy.Palette
---@return string[]
return function(c)
    return {
        c.bg_surface, -- black
        c.error, -- red
        c.git_add, -- green
        c.warn, -- yellow
        c.git_change, -- blue
        c.keyword, -- magenta
        c.func, -- cyan
        c.fg_dim, -- white
        c.comment, -- bright black: shells print suggestions and comments in it
        c.macro, -- bright red
        c.string, -- bright green
        c.number, -- bright yellow
        c.info, -- bright blue
        c.bright_magenta, -- bright magenta
        c.escape, -- bright cyan
        c.fg, -- bright white
    }
end
