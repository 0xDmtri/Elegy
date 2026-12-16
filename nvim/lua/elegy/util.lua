local M = {}

---@param hex string "#rrggbb"
---@return integer r, integer g, integer b
local function rgb(hex)
    local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
    if not r then
        error(("elegy: expected a #rrggbb colour, got %q"):format(tostring(hex)), 3)
    end
    return tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
end

--- Mix `fg` over `bg`. `alpha` is how much of `fg` shows: 0 gives `bg`, 1 gives `fg`.
---@param fg string "#rrggbb"
---@param bg string "#rrggbb"
---@param alpha number 0..1
---@return string "#rrggbb"
function M.blend(fg, bg, alpha)
    local fr, fg_, fb = rgb(fg)
    local br, bg_, bb = rgb(bg)
    local function mix(f, b)
        return math.floor(alpha * f + (1 - alpha) * b + 0.5)
    end
    return ("#%02x%02x%02x"):format(mix(fr, br), mix(fg_, bg_), mix(fb, bb))
end

return M
