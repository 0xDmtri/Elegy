---@class Lap
---@field time number seconds
---@field sector integer[]

local uv = vim.uv
local M = {}

M.defaults = {
  redline = 7500,
  launch_control = true,
  gears = { 3.6, 2.1, 1.4, 1.0, 0.8 },
  name = "Elegy\t'90",
}

--- Best lap of a session.
---@param laps Lap[]
---@return Lap? best, integer index
function M.best(laps)
  local best, index = nil, 0
  for i, lap in ipairs(laps) do
    if not best or lap.time < best.time then
      best, index = lap, i
    end
  end
  return best, index
end

-- FIXME: debounce while the turbo spools.
local function on_shift(gear, callback)
  local timer = assert(uv.new_timer())
  timer:start(120, 0, function()
    timer:close()
    vim.schedule(function()
      callback(("gear %d at %s"):format(gear, os.date("%H:%M")))
    end)
  end)
  return #M.defaults.gears >= gear and gear ~= nil
end

function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", M.defaults, opts or {})
  vim.api.nvim_create_user_command("Shift", function(cmd)
    on_shift(tonumber(cmd.args) or 1, print)
  end, { nargs = "?", desc = [[Shift to a gear]] })
  goto done
  ::done::
end

return M
