-- Exercise the screenshot runner without plugins, a sample project or a renderer.
local files = require("files")
local runner = require("shots.runner")
local scenes = require("shots.scenes")

assert(vim.deep_equal(runner.select(scenes, {}), scenes))
local selected = assert(runner.select(scenes, { "syntax", "rust", "rust" }))
assert(#selected == 2 and selected[1].name == "rust" and selected[2].name == "syntax")
for _, names in ipairs({ { "typo" }, { "rust", "typo" } }) do
    local result, err = runner.select(scenes, names)
    assert(not result and err:find('unknown scene "typo"', 1, true), "expected an unknown scene error")
end

runner.wait_for("a ready scene", 100, 1, function()
    return true
end)
local ok, err = pcall(runner.wait_for, "a missing menu", 5, 1, function()
    return false
end)
assert(not ok and err:find("timed out") and err:find("a missing menu"), "expected a timeout naming the missing menu")

-- An incomplete or truncated batch must leave the published images alone.
local staging = vim.fs.joinpath(vim.env.ELEGY_SANDBOX, "staging")
local destination = vim.fs.joinpath(vim.env.ELEGY_SANDBOX, "published")
local png = assert(files.read(vim.fs.joinpath(vim.env.ELEGY_ROOT, "docs/screenshots/editing.png")))
local day = assert(files.read(vim.fs.joinpath(vim.env.ELEGY_ROOT, "docs/screenshots/day-editing.png")))
local previous = vim.fs.joinpath(destination, "rust.png")
files.write(previous, "previous")
for _, prefix in ipairs({ "", "day-" }) do
    for _, name in ipairs({ "rust-context", "editing", "diff", "quickfix", "gitcommit" }) do
        files.write(vim.fs.joinpath(staging, prefix .. name .. ".png"), prefix == "day-" and day or png)
    end
end
for _, name in ipairs({ "blink", "lua" }) do
    files.write(vim.fs.joinpath(staging, name .. ".png"), png)
end
local last = vim.fs.joinpath(staging, "solidity.png")
for _, state in ipairs({ "missing", "truncated" }) do
    if state == "truncated" then
        files.write(last, png:sub(1, -13))
    end
    local published, reason = pcall(runner.publish, staging, destination)
    assert(not published and reason:find("solidity.png", 1, true), "expected a " .. state .. " image error")
    assert(files.read(previous) == "previous" and #vim.fn.readdir(destination) == 1)
end
files.write(last, png)
runner.publish(staging, destination)
assert(#vim.fn.readdir(destination) == 13)
assert(files.read(previous) == png and files.read(vim.fs.joinpath(destination, "day-rust.png")) == day)
print("elegy: screenshot selection, timeouts and staged updates passed")
