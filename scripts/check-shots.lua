-- Exercise the screenshot runner without plugins, a sample project or a renderer.
local scripts = vim.fs.dirname(vim.fs.abspath(debug.getinfo(1, "S").source:sub(2)))
package.path = vim.fs.joinpath(scripts, "?.lua;") .. package.path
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
print("elegy: screenshot scene selection and timeouts passed")
