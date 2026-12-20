-- Start Neovim with the theme and sample plugins, attach a UI and render
-- each scene to shots/<name>.png.
--
--   make shots                  every scene
--   make shots SHOTS="rust git" the named sessions only (see scripts/shots/scenes.lua)
--   make shots BACKGROUND=light the same in Day, as shots/day-<name>.png
--
-- Needs: the plugins and treesitter parsers (read from $ELEGY_PLUGINS and
-- $ELEGY_SITE), uv for the renderer, and rust-analyzer for the Rust session.

local root = vim.env.ELEGY_ROOT
local files = require("files")
local Client = require("shots.rpc")
local runner = require("shots.runner")
local Screen = require("shots.screen")

local sandbox = assert(os.getenv("ELEGY_SANDBOX"), "run this with scripts/run.sh")
local docs = arg[1] == "--docs"
local out_dir = docs and vim.fs.joinpath(sandbox, "shots") or vim.env.ELEGY_SHOTS_DIR or vim.fs.joinpath(root, "shots")

local function say(fmt, ...)
    io.stdout:write(fmt:format(...) .. "\n")
    io.stdout:flush()
end

local function run(cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd, text = true }):wait()
    if result.code ~= 0 then
        error(("%s failed:\n%s%s"):format(table.concat(cmd, " "), result.stdout or "", result.stderr or ""), 0)
    end
    return result.stdout
end

--- Keep plain scenes free of Git signs and branch names even when rendered
--- alongside the scenes that need a working tree.
local function prepare_work(plain)
    local work = vim.fs.joinpath(sandbox, plain and "samples" or "work")
    if vim.uv.fs_stat(work) then
        return work
    end
    vim.fn.mkdir(work, "p")
    run({ "cp", "-R", vim.fs.joinpath(root, "samples") .. "/.", work })
    if plain then
        return work
    end
    run({ "git", "init", "-q", "-b", "main" }, work)

    local main_rs = vim.fs.joinpath(work, "rust/src/main.rs")
    local now = assert(files.read(main_rs))
    -- The committed version supplies sample changes for the Git gutter.
    local before = now
    local function edit(pattern, replacement)
        local count
        before, count = before:gsub(pattern, replacement, 1)
        assert(count == 1, "the Rust sample has no " .. pattern)
    end
    edit("const REDLINE: u32 = 7_500;", "const REDLINE: u32 = 7_000;")
    edit("    name: &'a str,\n", "    name: &'a str,\n    turbo: bool,\n")
    edit("    tags: HashMap<String, Vec<u8>>,\n", "")
    edit("        self%.rpm >= REDLINE %- margin && self%.boost > 0%.5\n", "        self.rpm >= REDLINE - margin\n")
    edit('    car%.tags%.insert%("plate"%.to_owned%(%), b"VC\\x2d86"%.to_vec%(%)%);\n', "")
    files.write(main_rs, before)
    run({ "git", "add", "-A" }, work)
    run({ "git", "commit", "-q", "-m", "Add the telemetry samples" }, work)
    files.write(main_rs, now)
    files.write(vim.fs.joinpath(work, "SETUP.md"), "# Setup\n\nLift, shift, repeat.\n")
    return work
end

---@class shots.Session
---@field client shots.Client
---@field screen shots.Screen
---@field prefix string
local Session = {}
Session.__index = Session

--- Run Lua in the Neovim under test. `...` arrive as its `...`.
function Session:lua(code, ...)
    return self.client:request("nvim_exec_lua", code, { ... })
end

function Session:cmd(command)
    self.client:request("nvim_command", command)
end

--- Type keys, as a user would: "<Esc>", "<C-w>v", "ihello".
function Session:keys(keys)
    self.client:request("nvim_input", keys)
end

--- Wait until the screen has stopped changing for `quiet` ms.
function Session:settle(quiet, limit)
    quiet = quiet or 300
    -- Whatever is pending gets drawn now; what plugins and parsers add
    -- asynchronously follows, and is what the quiet spell waits out.
    self.client:request("nvim_command", "redraw")
    local start = vim.uv.hrtime()
    runner.wait_for("the screen to settle", limit or 8000, 20, function()
        return (vim.uv.hrtime() - start) / 1e6 >= quiet and self.screen:quiet_for() >= quiet
    end)
end

function Session:sleep(ms)
    vim.wait(ms, function()
        return false
    end, 20)
end

--- Wait until `code` (Lua, run in the Neovim under test) returns true.
function Session:wait(what, code, timeout)
    runner.wait_for(what, timeout or 10000, 100, function()
        return self:lua(code) == true
    end)
end

--- Wait until `text` is on the screen.
function Session:see(text, timeout)
    runner.wait_for(("%q on screen"):format(text), timeout or 10000, 50, function()
        return self.screen:text():find(text, 1, true) ~= nil
    end)
end

--- Draw the screen to shots/<name>.png.
function Session:shot(name)
    self:settle()
    name = self.prefix .. name
    if docs and not runner.previews[name] then
        return
    end
    local json = vim.fs.joinpath(sandbox, name .. ".json")
    local png = vim.fs.joinpath(out_dir, name .. ".png")
    files.write(json, vim.json.encode(self.screen:export()))
    local cmd = { "uv", "run", "--quiet", vim.fs.joinpath(root, "scripts/shots/render.py"), json, png }
    if self.terminal_bg then
        cmd = vim.list_extend({ "env", "ELEGY_TERMINAL_BG=" .. self.terminal_bg }, cmd)
    end
    run(cmd)
    self.shots[#self.shots + 1] = png
    if not docs then
        say("  %s", vim.fs.relpath(root, png) or png)
    end
end

---@class shots.Scene
---@field name string
---@field cols? integer
---@field rows? integer
---@field plain? boolean use the sample files without Git
---@field cwd? string relative to the sample project
---@field opts? table given to scripts/shots/init.lua (elegy, lsp, cursorline, ...)
---@field terminal_bg? string what a transparent screen is drawn over
---@field terminal_bg_day? string the same, in Day
---@field run fun(n: shots.Session)

---@param scene shots.Scene
local function play(scene, background)
    say("%s (%s)", scene.name, background)
    local work = prepare_work(scene.plain)
    local cols, rows = scene.cols or 118, scene.rows or 40
    local opts = vim.deepcopy(scene.opts or {})
    opts.background = background
    opts.scene = scene.name
    opts.git = not scene.plain
    vim.uv.os_setenv("ELEGY_SHOT", vim.json.encode(opts))

    local nvim = vim.v.progpath
    local init = vim.fs.joinpath(root, "scripts/shots/init.lua")
    local client = Client.spawn(nvim, { "--embed", "--clean", "-u", init }, vim.fs.joinpath(work, scene.cwd or "."))
    local screen = Screen.new(cols, rows)
    client.on_notification = function(method, args)
        if method == "redraw" then
            screen:redraw(args)
        end
    end

    local session = setmetatable({
        client = client,
        screen = screen,
        shots = {},
        prefix = background == "light" and "day-" or "",
        terminal_bg = background == "light" and scene.terminal_bg_day or scene.terminal_bg,
    }, Session)
    local ok, err = xpcall(function()
        client:request("nvim_ui_attach", cols, rows, { rgb = true, ext_linegrid = true })
        session:settle()
        local problems = session:lua([[
      local out = vim.deepcopy(vim.g.elegy_shot_errors or {})
      for _, name in ipairs(vim.g.elegy_shot_missing or {}) do
        out[#out + 1] = name .. " isn't installed"
      end
      if vim.v.errmsg ~= "" then
        out[#out + 1] = vim.v.errmsg
      end
      return out
    ]])
        if #problems > 0 then
            error("screenshot setup failed:\n  " .. table.concat(problems, "\n  "), 0)
        end
        scene.run(session)
    end, debug.traceback)
    client:close()
    if not ok then
        say("  ! %s", err)
    end
    return ok and #session.shots > 0
end

local function render(background, names)
    local selected, err = runner.select(require("shots.scenes"), names)
    if not selected then
        io.stderr:write("elegy shots: " .. err .. "\n")
        os.exit(1)
    end
    vim.fn.mkdir(out_dir, "p")
    local failed = false
    for _, scene in ipairs(selected) do
        if not play(scene, background) then
            failed = true
        end
    end
    if failed then
        os.exit(1)
    end
end

if docs then
    assert(#arg == 1, "--docs takes no scene names")
    render("dark", { "rust", "syntax", "editing", "review", "diff" })
    render("light", { "rust", "editing", "review", "diff" })
    runner.publish(out_dir, vim.fs.joinpath(root, "docs/screenshots"))
    say("elegy: refreshed the Neovim previews in docs/screenshots")
else
    local background = vim.env.ELEGY_BACKGROUND or ""
    assert(background == "" or background == "light" or background == "dark", "BACKGROUND must be dark or light")
    render(background == "" and "dark" or background, arg)
end
