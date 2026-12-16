-- The screen of an attached Neovim, kept up to date from its "redraw" events
-- (`:help ui-linegrid`). Floats and the popup menu arrive already composited.

---@class shots.Screen
local Screen = {}
Screen.__index = Screen

---@param width integer
---@param height integer
function Screen.new(width, height)
    local self = setmetatable({}, Screen)
    self.hls = {}
    self.default = { fg = 0xffffff, bg = 0x000000, sp = 0xff0000 }
    self.cursor = { row = 0, col = 0 }
    self.mode = "normal"
    self.modes = {}
    self.busy = false
    self.flushes = 0
    self.last_flush = vim.uv.hrtime()
    self:resize(width, height)
    return self
end

function Screen:resize(width, height)
    self.width, self.height = width, height
    self.rows = {}
    for r = 1, height do
        self.rows[r] = self:blank_row()
    end
end

function Screen:blank_row()
    local row = {}
    for c = 1, self.width do
        row[c] = { " ", 0 }
    end
    return row
end

local handlers = {}

function handlers:grid_resize(_, width, height)
    self:resize(width, height)
end

function handlers:grid_clear()
    self:resize(self.width, self.height)
end

function handlers:default_colors_set(fg, bg, sp)
    self.default = { fg = fg, bg = bg, sp = sp }
end

function handlers:hl_attr_define(id, rgb)
    self.hls[id] = rgb
end

function handlers:grid_line(_, row, col, cells)
    local line = self.rows[row + 1]
    local hl = 0
    for _, cell in ipairs(cells) do
        hl = cell[2] or hl
        for _ = 1, cell[3] or 1 do
            col = col + 1
            if line and col <= self.width then
                line[col] = { cell[1], hl }
            end
        end
    end
end

function handlers:grid_scroll(_, top, bot, left, right, rows)
    local first, last, step = top + 1, bot - rows, 1
    if rows < 0 then
        first, last, step = bot, top + 1 - rows, -1
    end
    for r = first, last, step do
        local to, from = self.rows[r], self.rows[r + rows]
        for c = left + 1, right do
            to[c] = from[c]
        end
    end
end

function handlers:grid_cursor_goto(_, row, col)
    self.cursor = { row = row, col = col }
end

function handlers:mode_info_set(_, modes)
    self.modes = modes
end

function handlers:mode_change(name, index)
    self.mode = name
    self.mode_index = index
end

function handlers:busy_start()
    self.busy = true
end

function handlers:busy_stop()
    self.busy = false
end

function handlers:flush()
    self.flushes = self.flushes + 1
    self.last_flush = vim.uv.hrtime()
end

--- Apply one "redraw" notification: a list of { name, args, args, ... }.
function Screen:redraw(events)
    for _, event in ipairs(events) do
        local handler = handlers[event[1]]
        if handler then
            for i = 2, #event do
                handler(self, unpack(event[i]))
            end
        end
    end
end

--- Milliseconds since the screen last finished drawing.
function Screen:quiet_for()
    return (vim.uv.hrtime() - self.last_flush) / 1e6
end

--- The screen as plain data, for the renderer.
function Screen:export()
    local hls = {}
    for id, attrs in pairs(self.hls) do
        hls[tostring(id)] = next(attrs) and attrs or vim.empty_dict()
    end
    local mode = self.modes[(self.mode_index or 0) + 1] or {}
    return {
        width = self.width,
        height = self.height,
        default = self.default,
        hls = hls,
        rows = self.rows,
        cursor = {
            row = self.cursor.row,
            col = self.cursor.col,
            shape = mode.cursor_shape or "block",
            hl = mode.attr_id or 0,
            visible = not self.busy,
        },
    }
end

--- The text of the screen, for looking for something on it.
function Screen:text()
    local lines = {}
    for r, row in ipairs(self.rows) do
        local cells = {}
        for c, cell in ipairs(row) do
            cells[c] = cell[1]
        end
        lines[r] = table.concat(cells)
    end
    return table.concat(lines, "\n")
end

return Screen
