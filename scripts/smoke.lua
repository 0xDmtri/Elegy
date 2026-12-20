-- Loads the theme through lazy.nvim, the way the README says to, next to
-- lualine and transparent.nvim.
--
--   make smoke          (scripts/run.sh scripts/smoke.lua, then again with "lazy")
--
-- With "lazy" as its argument the theme is a lazy plugin that lazy.nvim loads
-- on `:colorscheme elegy`. Either way it then switches to Day and back through
-- 'background'. Exits 1 when something is off.

local root = vim.env.ELEGY_ROOT
local script = vim.fs.joinpath(root, "scripts/smoke.lua")
local plugins = assert(os.getenv("ELEGY_PLUGINS"), "run this with scripts/run.sh")
local sandbox = assert(os.getenv("ELEGY_SANDBOX"), "run this with scripts/run.sh")
local on_demand = arg[1] == "lazy"
local restored = arg[1] == "restored"
assert(#arg == 0 or (#arg == 1 and (on_demand or restored)), "expected no arguments, lazy or restored")

local problems = {}
local function expect(ok, fmt, ...)
    if not ok then
        problems[#problems + 1] = fmt:format(...)
    end
end

local notified = {}
vim.notify = function(msg, level)
    if (level or vim.log.levels.INFO) >= vim.log.levels.WARN then
        notified[#notified + 1] = tostring(msg)
    end
end

local function plugin(name)
    local dir = vim.fs.joinpath(plugins, name)
    assert(vim.uv.fs_stat(dir), name .. " isn't in " .. plugins)
    return dir
end

vim.opt.rtp:prepend(plugin("lazy.nvim"))
-- transparent.nvim remembers its state in the data directory: the sandbox's.
vim.fn.mkdir(vim.fn.stdpath("data"), "p")

local runtime = vim.fs.joinpath(root, "nvim")
local theme = {
    dir = root,
    name = "elegy",
    lazy = false,
    priority = 1000,
    opts = { italics = { keywords = true } },
    config = function(plugin, opts)
        vim.opt.runtimepath:prepend(plugin.dir .. "/nvim")
        require("elegy").setup(opts)
        vim.cmd.colorscheme("elegy")
    end,
}
if on_demand then
    theme.dir = runtime -- lazy.nvim discovers colorschemes at the plugin root
    theme.lazy = true
    theme.config = nil -- lazy.nvim calls require("elegy").setup(opts) itself
end

require("lazy").setup({
    spec = {
        theme,
        { dir = plugin("lualine.nvim"), opts = { options = { theme = "auto", icons_enabled = false } } },
        { dir = plugin("transparent.nvim"), lazy = false },
    },
    root = vim.fs.joinpath(sandbox, "lazy"),
    lockfile = vim.fs.joinpath(sandbox, "lazy-lock.json"),
    install = { missing = false },
    checker = { enabled = false },
    change_detection = { enabled = false },
    rocks = { enabled = false },
})

local function hl(name)
    return vim.api.nvim_get_hl(0, { name = name, link = false })
end
local palette = dofile(vim.fs.joinpath(runtime, "lua/elegy/palette.lua"))
local function hex(value)
    return value and ("#%06x"):format(value) or "none"
end

local lazy_plugins = require("lazy.core.config").plugins
if on_demand then
    expect(not lazy_plugins["elegy"]._.loaded, "the theme was loaded before it was asked for")
    vim.cmd.colorscheme("elegy")
end

expect(lazy_plugins["elegy"]._.loaded ~= nil, "lazy.nvim didn't load the theme")
expect(vim.g.colors_name == "elegy", "g:colors_name is %s", vim.inspect(vim.g.colors_name))
if restored then
    -- -l skips VimEnter, where transparent.nvim restores its saved setting.
    vim.api.nvim_exec_autocmds("VimEnter", {})
    local ready = vim.wait(1000, function()
        return hl("NormalFloat").bg == nil and hl("lualine_c_normal").bg == nil
    end)
    expect(ready, "timed out waiting for the restored backgrounds")
    expect(hex(hl("lualine_c_normal").fg) == palette.fg_dim, "lualine lost its text color after restart")
    expect(vim.g.transparent_enabled == true, "transparent.nvim didn't restore its saved setting")
    for _, name in ipairs({ "Normal", "NormalFloat", "TabLine", "StatusLine", "lualine_c_normal" }) do
        expect(hl(name).bg == nil, "%s stayed opaque after restart", name)
    end
    expect(hex(hl("Pmenu").bg) == palette.bg_float, "the popup menu lost its background after restart")
    vim.cmd("TransparentDisable")
end
expect(hex(hl("Normal").bg) == palette.bg_base, "Normal's background is %s", hex(hl("Normal").bg))
expect(hl("Keyword").italic == true, "the opts of the plugin spec didn't reach setup()")

-- lualine, with theme = "auto", picks lua/lualine/themes/elegy.lua.
vim.o.laststatus = 2
require("lualine").refresh()
vim.cmd.redrawstatus()
expect(hex(hl("lualine_a_normal").bg) == palette.keyword, "lualine's mode badge is %s", hex(hl("lualine_a_normal").bg))
expect(hex(hl("lualine_c_normal").bg) == palette.bg_surface, "lualine's bar is %s", hex(hl("lualine_c_normal").bg))

-- transparent.nvim toggles by re-running the colorscheme.
vim.cmd("TransparentEnable")
expect(vim.g.transparent_enabled == true, "transparent.nvim didn't switch on")
expect(hl("Normal").bg == nil, "Normal keeps its background with transparent.nvim on")
expect(hl("NormalFloat").bg == nil, "NormalFloat keeps its background with transparent.nvim on")
expect(hl("StatusLine").bg == nil, "StatusLine keeps its background with transparent.nvim on")
expect(hex(hl("Pmenu").bg) == palette.bg_float, "the popup menu lost its background")
expect(hex(hl("Normal").fg) == palette.fg, "Normal lost its ink")
require("lualine").refresh()
vim.cmd.redrawstatus()
expect(hl("lualine_c_normal").bg == nil, "lualine's bar keeps its background with transparent.nvim on")

if not on_demand and not restored then
    -- A fresh process shares only the sandbox, including the plugin's saved state.
    local result = vim.system({ vim.v.progpath, "--clean", "--headless", "-l", script, "restored" }, { text = true })
        :wait(15000)
    expect(result.code == 0, "restart failed\n%s%s", result.stdout or "", result.stderr or "")
end

vim.cmd("TransparentDisable")
expect(hex(hl("Normal").bg) == palette.bg_base, "Normal's background didn't come back")
expect(hex(hl("NormalFloat").bg) == palette.bg_float, "NormalFloat's background didn't come back")

-- Day: 'background' alone switches the theme, and lualine and transparent.nvim
-- follow it, as they do when a terminal reports that it turned light.
local day = dofile(vim.fs.joinpath(runtime, "lua/elegy/day.lua"))
vim.cmd("set background=light")
expect(vim.g.colors_name == "elegy", "g:colors_name is %s in Day", vim.inspect(vim.g.colors_name))
expect(vim.o.background == "light", "'background' went back to %s", vim.o.background)
expect(hex(hl("Normal").bg) == day.bg_base, "Day's Normal background is %s", hex(hl("Normal").bg))
expect(hex(hl("Normal").fg) == day.fg, "Day's ink is %s", hex(hl("Normal").fg))
expect(hl("Keyword").italic == true, "the opts of the plugin spec were lost in Day")
require("lualine").refresh()
vim.cmd.redrawstatus()
expect(hex(hl("lualine_a_normal").bg) == day.keyword, "Day's mode badge is %s", hex(hl("lualine_a_normal").bg))
expect(hex(hl("lualine_a_normal").fg) == day.bg_base, "Day's mode badge ink is %s", hex(hl("lualine_a_normal").fg))
expect(hex(hl("lualine_c_normal").bg) == day.bg_surface, "Day's bar is %s", hex(hl("lualine_c_normal").bg))

vim.cmd("TransparentEnable")
expect(hl("Normal").bg == nil, "Day's Normal keeps its background with transparent.nvim on")
expect(hex(hl("Normal").fg) == day.fg, "Day's Normal lost its ink with transparent.nvim on")
expect(hex(hl("Pmenu").bg) == day.bg_float, "Day's popup menu lost its background")
require("lualine").refresh()
vim.cmd.redrawstatus()
expect(hl("lualine_c_normal").bg == nil, "Day's bar keeps its background with transparent.nvim on")

-- Back to Night with transparency still on, then off.
vim.cmd("set background=dark")
expect(hl("Normal").bg == nil, "Normal got a background back on the way to Night")
expect(hex(hl("Normal").fg) == palette.fg, "Night's ink didn't come back: %s", hex(hl("Normal").fg))
vim.cmd("TransparentDisable")
expect(hex(hl("Normal").bg) == palette.bg_base, "Night's background didn't come back: %s", hex(hl("Normal").bg))
require("lualine").refresh()
vim.cmd.redrawstatus()
expect(hex(hl("lualine_a_normal").bg) == palette.keyword, "Night's mode badge didn't come back")
expect(hex(hl("lualine_c_normal").bg) == palette.bg_surface, "Night's bar didn't come back")

expect(vim.v.errmsg == "", "v:errmsg: %s", vim.v.errmsg)
for _, message in ipairs(notified) do
    expect(false, "a warning or error was shown: %s", message)
end

local mode = on_demand and "loaded on :colorscheme" or "loaded at startup with restart"
if #problems == 0 then
    io.stdout:write(("elegy: lazy.nvim smoke test passed (%s)\n"):format(mode))
    os.exit(0)
end
io.stdout:write(("FAIL  lazy.nvim smoke test (%s)\n        %s\n"):format(mode, table.concat(problems, "\n        ")))
os.exit(1)
