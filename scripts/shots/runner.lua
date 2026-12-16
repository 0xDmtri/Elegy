local M = {}

--- Validate every requested scene before preparing the sample project.
--- Keep the order in scenes.lua, even if a name was requested twice.
---@param scenes shots.Scene[]
---@param names string[]
---@return shots.Scene[]? selected, string? error
function M.select(scenes, names)
    local available, selected = {}, {}
    for _, scene in ipairs(scenes) do
        available[#available + 1] = scene.name
        if #names == 0 or vim.list_contains(names, scene.name) then
            selected[#selected + 1] = scene
        end
    end
    for _, name in ipairs(names) do
        if not vim.list_contains(available, name) then
            return nil, ("unknown scene %q (choose from %s)"):format(name, table.concat(available, ", "))
        end
    end
    return selected
end

--- A missing prerequisite invalidates the scene, even after earlier shots.
function M.wait_for(what, timeout, interval, ready)
    local ok, reason = vim.wait(timeout, ready, interval)
    if not ok then
        if reason == -2 then
            error("interrupted waiting for " .. what, 2)
        end
        error(("timed out after %d ms waiting for %s"):format(timeout, what), 2)
    end
end

return M
