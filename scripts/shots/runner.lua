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

-- Only these captures go in the README and the offline preview.
M.previews = { blink = "blink", lua = "lua", solidity = "solidity" }
for _, prefix in ipairs({ "", "day-" }) do
    M.previews[prefix .. "rust-context"] = prefix .. "rust"
    for _, name in ipairs({ "editing", "diff", "quickfix", "gitcommit" }) do
        M.previews[prefix .. name] = prefix .. name
    end
end

--- Validate the complete set from this run before updating any documentation.
function M.publish(staging, destination)
    local files = require("files")
    local images = {}
    for name, target in vim.spairs(M.previews) do
        local path = vim.fs.joinpath(staging, name .. ".png")
        local image = assert(files.read(path))
        assert(image:sub(1, 8) == "\137PNG\r\n\26\n" and image:sub(-8, -5) == "IEND", "invalid PNG: " .. path)
        images[target] = image
    end
    for name, image in vim.spairs(images) do
        files.write(vim.fs.joinpath(destination, name .. ".png"), image)
    end
end

return M
