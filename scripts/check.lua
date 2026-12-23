-- Check loading, options, contrast and coverage of Neovim and plugin
-- highlight groups without requiring any plugins.
--
--   make check          (or: scripts/run.sh scripts/check.lua [day])
--
-- It checks one of the two palettes: Night, or Day when its argument is "day".
-- `make check` runs it for both. Exits 1 when a check fails.

local read = require("files").read
local root = vim.env.ELEGY_ROOT
local runtime = vim.fs.joinpath(root, "nvim")
vim.opt.rtp:prepend(runtime)

--- The palette under test, and where each app keeps it.
assert(#arg == 0 or (#arg == 1 and arg[1] == "day"), "usage: scripts/run.sh scripts/check.lua [day]")
local variant = arg[1] == "day" and "day" or "night"
local day = variant == "day"
local background = day and "light" or "dark"
local palette_file = vim.fs.joinpath(runtime, day and "lua/elegy/day.lua" or "lua/elegy/palette.lua")
local palette_doc = day and "docs/day.md" or "docs/palette.md"
local tmux_theme = day and "tmux/elegy-day.conf" or "tmux/elegy.conf"
local ghostty_theme = day and "ghostty/Elegy Day" or "ghostty/Elegy"
--- The other one, for the checks that switch.
local other = {
    variant = day and "night" or "day",
    background = day and "dark" or "light",
    palette_file = vim.fs.joinpath(runtime, day and "lua/elegy/palette.lua" or "lua/elegy/day.lua"),
}

-- What Neovim itself defines, before the theme touches anything.
local builtin = vim.fn.getcompletion("", "highlight")

local results = { passed = 0, failed = {}, skipped = {} }

--- Problems found by the running check. A check fails when it leaves any.
local problems

---@param fmt string
local function problem(fmt, ...)
    problems[#problems + 1] = select("#", ...) > 0 and fmt:format(...) or fmt
end

---@param name string
---@param fn fun(): string? returns a reason to report the check as skipped
local function check(name, fn)
    problems = {}
    local ok, ret = xpcall(fn, debug.traceback)
    if not ok then
        problem("%s", ret)
    end
    if #problems > 0 then
        results.failed[#results.failed + 1] = { name = name, problems = problems }
    elseif type(ret) == "string" then
        results.skipped[#results.skipped + 1] = { name = name, reason = ret }
    else
        results.passed = results.passed + 1
    end
end

local function is_hex(value)
    return type(value) == "string" and value:match("^#%x%x%x%x%x%x$") ~= nil
end

local function lua_files(dir)
    local found = vim.fs.find(function(name)
        return name:match("%.lua$") ~= nil
    end, { path = vim.fs.joinpath(runtime, dir), type = "file", limit = math.huge })
    return found
end

--- Put 'background' at the value of the palette under test, without running a
--- colorscheme: Neovim runs the current one again when the option changes.
local function set_background()
    if vim.o.background ~= background then
        vim.g.colors_name = nil
        vim.o.background = background
    end
end

--- Load the theme afresh with `opts`, and return what it defines.
---@param opts? elegy.Config
local function load(opts)
    for name in pairs(package.loaded) do
        if name == "elegy" or name:match("^elegy%.") then
            package.loaded[name] = nil
        end
    end
    for i = 0, 15 do
        vim.g["terminal_color_" .. i] = nil
    end
    require("elegy").setup(opts)
    set_background()
    vim.cmd.colorscheme("elegy")
    return require("elegy").highlights()
end

--- The attributes a group ends up with, following links through the theme's
--- own definitions.
---@param hl table<string, vim.api.keyset.highlight>
---@param name string
---@return vim.api.keyset.highlight? spec nil when the chain leaves the theme
local function resolve(hl, name)
    local seen = {}
    local spec = hl[name]
    while spec and spec.link do
        if seen[spec.link] then
            return nil
        end
        seen[spec.link] = true
        spec = hl[spec.link]
    end
    return spec
end

--- WCAG contrast ratio of two "#rrggbb" colours.
local function contrast(a, b)
    local function luminance(hex)
        local sum = 0
        for i, weight in ipairs({ 0.2126, 0.7152, 0.0722 }) do
            local channel = tonumber(hex:sub(2 * i, 2 * i + 1), 16) / 255
            channel = channel <= 0.04045 and channel / 12.92 or ((channel + 0.055) / 1.055) ^ 2.4
            sum = sum + weight * channel
        end
        return sum
    end
    local la, lb = luminance(a), luminance(b)
    if la < lb then
        la, lb = lb, la
    end
    return (la + 0.05) / (lb + 0.05)
end

--------------------------------------------------------------------------------
-- Loading

local messages = {}
local notify = vim.notify
vim.notify = function(msg, level)
    messages[#messages + 1] = ("vim.notify(%s): %s"):format(tostring(level), tostring(msg))
end

local hl, palette

check("`:colorscheme elegy` loads without an error or a message", function()
    vim.v.errmsg = ""
    vim.cmd("messages clear")
    hl, palette = load()
    if vim.v.errmsg ~= "" then
        problem("v:errmsg: %s", vim.v.errmsg)
    end
    local output = vim.trim(vim.fn.execute("messages"))
    if output ~= "" then
        problem(":messages: %s", output)
    end
    for _, message in ipairs(messages) do
        problem("%s", message)
    end
    if vim.g.colors_name ~= "elegy" then
        problem("g:colors_name is %s", vim.inspect(vim.g.colors_name))
    end
    if vim.o.background ~= background then
        problem("'background' is %s", vim.o.background)
    end
    if require("elegy").variant() ~= variant then
        problem("the theme says it is %s", require("elegy").variant())
    end
end)

if not hl then
    -- Nothing else can run.
    hl, palette = {}, {}
end

check("loading it again, and after another colorscheme, gives the same groups", function()
    local function snapshot()
        local out = {}
        for name in pairs(hl) do
            out[name] = vim.api.nvim_get_hl(0, { name = name, link = true })
        end
        return out
    end
    local first = snapshot()
    vim.cmd.colorscheme("elegy")
    if not vim.deep_equal(first, snapshot()) then
        problem("a second :colorscheme elegy changed some groups")
    end
    vim.cmd.colorscheme("default")
    vim.o.background = other.background
    vim.o.background = background
    vim.cmd.colorscheme("elegy")
    if not vim.deep_equal(first, snapshot()) then
        problem(":colorscheme elegy after a reset differs from a fresh load")
    end
end)

--------------------------------------------------------------------------------
-- Palette

-- The roles of docs/palette.md, in its order.
-- stylua: ignore
local roles = {
  "bg_base", "bg_dim", "bg_surface", "bg_float", "bg_cursorline", "bg_selection", "border",
  "fg", "fg_dim", "fg_muted", "linenr", "comment",
  "keyword", "func", "type", "string", "number", "constant", "macro", "lifetime", "param",
  "field", "namespace", "escape", "operator", "punct",
  "error", "warn", "info", "hint", "bright_magenta", "git_add", "git_change", "git_delete",
  "diff_add_bg", "diff_change_bg", "diff_delete_bg", "diff_text_bg",
}

check("the palette has exactly the documented roles, each a #rrggbb colour", function()
    local raw = dofile(palette_file)
    local known = { none = true }
    for _, role in ipairs(roles) do
        known[role] = true
        if not is_hex(raw[role]) then
            problem("%s is %s", role, vim.inspect(raw[role]))
        end
    end
    for key in pairs(raw) do
        if not known[key] then
            problem("%s isn't a role of %s", key, palette_doc)
        end
    end
    if raw.none ~= "NONE" then
        problem("none is %s", vim.inspect(raw.none))
    end
end)

check("the palette matches " .. palette_doc, function()
    local path = os.getenv("ELEGY_PALETTE_DOC") or vim.fs.joinpath(root, palette_doc)
    local doc = assert(read(path))
    local raw = dofile(palette_file)
    local seen = {}
    for role, hex in doc:gmatch("|%s*`([%w_]+)`%s*|%s*`(#%x%x%x%x%x%x)`%s*|") do
        if seen[role] then
            problem("%s lists %s twice", palette_doc, role)
        end
        seen[role] = true
        if not is_hex(raw[role]) then
            problem("%s is not a palette colour in %s", role, variant)
        elseif raw[role]:lower() ~= hex:lower() then
            problem("%s is %s in %s, %s in %s", role, raw[role], variant, hex, palette_doc)
        end
    end
    for _, role in ipairs(roles) do
        if not seen[role] then
            problem("%s is missing a valid colour for %s", palette_doc, role)
        end
    end
end)

check("the offline preview uses the same colours as the theme", function()
    local html = assert(read(vim.fs.joinpath(root, "docs/preview.html")))
    local css =
        assert(html:match("color%-scheme:%s*" .. background .. "%s*;([^}]+)"), "missing " .. background .. " CSS")
    local css_roles = {
        base = "bg_base",
        dim = "bg_dim",
        surface = "bg_surface",
        cursorline = "bg_cursorline",
        secondary = "fg_dim",
        muted = "fg_muted",
        line = "linenr",
    }
    local colors = {}
    for key, hex in css:gmatch("%-%-([%w_]+):%s*(#%x+)") do
        colors[key] = hex
        local expected = palette[css_roles[key] or key]
        if hex ~= expected then
            problem("preview --%s is %s, expected %s", key, hex, tostring(expected))
        end
    end
    for key in html:gmatch("var%(%-%-([%w_]+)%)") do
        if not colors[key] then
            problem("preview --%s has no %s value", key, variant)
        end
    end
end)

check("Slack imports and both guides use the four palette colours in Slack's order", function()
    local path = vim.fs.joinpath(root, "slack", "elegy-" .. variant .. ".txt")
    local line = table.concat({ palette.bg_base, palette.func, palette.string, palette.keyword }, ",")
    if read(path) ~= line .. "\n" then
        problem("expected one Slack import line: %s", line)
    end
    local readme = assert(read(vim.fs.joinpath(root, "README.md")))
    local html = assert(read(vim.fs.joinpath(root, "docs/preview.html")))
    local slack = assert(readme:match("\n## Slack\n(.-)\n## "), "missing Slack section")
    local label = day and "Day" or "Night"
    if slack:match("%*%*" .. label .. "%*%*[^\n]*\n%s*```text\n([^\n]+)\n```") ~= line then
        problem("README: incorrect Slack %s import", variant)
    end
    if not html:find('<code class="' .. variant .. '">' .. line .. "</code>", 1, true) then
        problem("preview: missing Slack %s import", variant)
    end
end)

check("Slack selection, presence and notifications stand out on the navigation and sidebar", function()
    for _, bg in ipairs({ "bg_base", day and "bg_float" or "bg_dim" }) do
        for _, role in ipairs({ "func", "string", "keyword" }) do
            local ratio = contrast(palette[role], palette[bg])
            if ratio < 4.5 then
                problem("Slack %s on %s is %.2f:1", role, bg, ratio)
            end
        end
    end
end)

check("Obsidian text stays readable on notes, sidebars, selections and code blocks", function()
    local css = assert(read(vim.fs.joinpath(root, "obsidian/theme.css")))
    local block = assert(css:match("%.theme%-" .. background .. "%s*{([^}]+)}"))
    local colors = {}
    for name, hex in block:gmatch("%-%-([%w%-]+):%s*(#%x+)") do
        colors[name] = hex
    end
    local function readable(bg, inks)
        for _, ink in ipairs(inks) do
            local ratio = contrast(assert(colors[ink], ink), assert(colors[bg], bg))
            if ratio < 4.5 then
                problem("--%s on --%s is %.2f:1", ink, bg, ratio)
            end
        end
    end
    readable("color-base-00", {
        "color-base-100",
        "color-cyan",
        "color-blue",
        "color-pink",
        "color-purple",
        "color-green",
        "color-orange",
        "elegy-constant",
        "elegy-mint",
    })
    readable("background-secondary", { "color-base-70", "color-base-60" })
    readable("elegy-selection", { "color-base-100" })
    readable("color-base-10", {
        "code-comment",
        "code-punctuation",
        "code-operator",
        "code-property",
        "elegy-parameter",
        "color-green",
        "color-pink",
        "color-cyan",
        "color-orange",
        "color-purple",
    })
end)

check("Day and Night have the same roles, and no colour in common where it matters", function()
    local mine, theirs = dofile(palette_file), dofile(other.palette_file)
    for role in pairs(mine) do
        if theirs[role] == nil then
            problem("%s is missing from the %s palette", role, other.variant)
        end
    end
    for role in pairs(theirs) do
        if mine[role] == nil then
            problem("%s is missing from the %s palette", role, variant)
        end
    end
    -- A copied row would pass every other check of the palette it sits in.
    for _, role in ipairs(roles) do
        if mine[role] == theirs[role] and role ~= "bg_surface" and role ~= "fg" then
            problem("%s is %s in both", role, tostring(mine[role]))
        end
    end
    -- The two are a pair: each one's paper is the other's ink, or near it.
    if contrast(mine.bg_base, theirs.bg_base) < 7 then
        problem("the two backgrounds are only %.2f:1 apart", contrast(mine.bg_base, theirs.bg_base))
    end
end)

check("the Codex desktop import contains one appearance and the expected settings", function()
    local path = vim.fs.joinpath(root, "codex", "elegy-" .. variant .. ".txt")
    local line = assert(read(path))
    local json = assert(line:match("^codex%-theme%-v1:([^\r\n]+)\n$"), "expected one desktop theme line")
    local import = vim.json.decode(json)
    if import.variant ~= background or import.codeThemeId ~= "codex" then
        problem("expected %s appearance and native Codex syntax", background)
    end
    local expected = {
        accent = palette.keyword,
        accentSource = "custom",
        contrast = day and 45 or 60,
        fonts = { code = vim.NIL, ui = vim.NIL },
        ink = palette.fg,
        opaqueWindows = true,
        semanticColors = { diffAdded = palette.git_add, diffRemoved = palette.git_delete, skill = palette.func },
        surface = palette.bg_base,
    }
    for key, value in vim.spairs(expected) do
        if not vim.deep_equal(import.theme[key], value) then
            problem("Codex %s: expected %s, got %s", key, vim.inspect(value), vim.inspect(import.theme[key]))
        end
    end
end)

check("the Codex desktop colour guide and swatches match the palette", function()
    local readme = assert(read(vim.fs.joinpath(root, "README.md")))
    local html = assert(read(vim.fs.joinpath(root, "docs/preview.html")))
    local interface = {
        Accent = "keyword",
        Background = "bg_base",
        Foreground = "fg",
        ["Added lines"] = "git_add",
        ["Removed lines"] = "git_delete",
        Skill = "func",
    }
    for label, role in pairs(interface) do
        local light, dark = readme:match("| " .. label .. " | `(#%x+)` | `(#%x+)` |")
        if (day and light or dark) ~= palette[role] then
            problem("README: Codex %s should be %s", label, palette[role])
        end
        local swatch, codes = html:match('var%(%-%-([%w_]+)%)"></i>' .. label .. "%s*(.-)</span>")
        local hex = codes and codes:match('<code class="' .. variant .. '">(#%x+)</code>')
        if swatch ~= (role == "bg_base" and "base" or role) or hex ~= palette[role] then
            problem("preview: Codex %s should be %s", label, palette[role])
        end
    end
end)

check("Codex CLI uses only colours from its Elegy palette", function()
    local text = assert(read(vim.fs.joinpath(root, "codex", "elegy-" .. variant .. ".tmTheme")))
    local used = {}
    for hex in text:gmatch("#%x+") do
        if not vim.tbl_contains(palette, hex) then
            problem("unexpected Codex CLI colour %s", hex)
        end
        used[hex] = true
    end
    for _, role in ipairs({ "bg_base", "fg", "keyword", "func", "type", "string", "param", "lifetime" }) do
        if not used[palette[role]] then
            problem("Codex CLI is missing %s", role)
        end
    end
end)

check("the standalone tmux theme uses the shared palette roles", function()
    local theme = assert(read(vim.fs.joinpath(root, tmux_theme)), "no " .. tmux_theme)
    local colors = {}
    for line in theme:gmatch("[^\n]+") do
        local role, hex = line:match('^%%hidden elegy_([%w_]+)="(#%x%x%x%x%x%x)"$')
        if role then
            if palette[role] ~= hex then
                problem("%s: %s is %s, expected %s", tmux_theme, role, hex, palette[role])
            end
            colors[role] = hex
        elseif line:find("#%x%x%x%x%x%x") then
            problem("%s: use a palette role instead of a literal color: %s", tmux_theme, line)
        end
    end
    assert(next(colors), tmux_theme .. " has no palette colors")
    for role in theme:gmatch("%${elegy_([%w_]+)}") do
        if not colors[role] then
            problem("%s: undefined role %s", tmux_theme, role)
        end
    end
end)

check("groups name palette roles, never a colour of their own", function()
    local files = lua_files("lua/elegy/groups")
    assert(#files > 0, "no highlight modules found in nvim/lua/elegy/groups")
    vim.list_extend(files, lua_files("lua/lualine"))
    for _, path in ipairs(files) do
        for n, line in ipairs(vim.split(assert(read(path)), "\n")) do
            local code = line:gsub("%-%-.*$", "")
            if code:match("#%x%x%x") then
                problem("%s:%d has a raw colour: %s", vim.fs.relpath(root, path), n, vim.trim(line))
            end
        end
    end
    -- A misspelt role reads as nil and silently drops the colour.
    local strict = setmetatable({}, {
        __index = function(_, key)
            if palette[key] == nil then
                problem("a group uses palette.%s, which doesn't exist", tostring(key))
                return "#ff00ff"
            end
            return palette[key]
        end,
    })
    local config = require("elegy.config")
    for _, transparent in ipairs({ false, true }) do
        local resolved = config.resolve()
        resolved.transparent = transparent
        require("elegy.groups").build(strict, resolved)
        require("elegy.groups.terminal")(strict)
    end
end)

--------------------------------------------------------------------------------
-- Definitions

-- stylua: ignore
local attributes = {
  fg = "color", bg = "color", sp = "color", blend = "number", link = "string",
  bold = "boolean", italic = "boolean", underline = "boolean", undercurl = "boolean",
  underdouble = "boolean", underdotted = "boolean", underdashed = "boolean",
  strikethrough = "boolean", reverse = "boolean", nocombine = "boolean",
}

check("every definition is well formed", function()
    for name, spec in pairs(hl) do
        for key, value in pairs(spec) do
            local kind = attributes[key]
            if not kind then
                problem("%s has an unknown attribute %s", name, key)
            elseif kind == "color" then
                if not (is_hex(value) or value == "NONE") then
                    problem("%s.%s is %s", name, key, vim.inspect(value))
                end
            elseif type(value) ~= kind then
                problem("%s.%s is %s, expected a %s", name, key, vim.inspect(value), kind)
            end
        end
        if spec.link and vim.tbl_count(spec) > 1 then
            problem("%s links to %s and sets attributes too, which Neovim ignores", name, spec.link)
        end
    end
end)

check("no group links to a missing group or in a circle", function()
    for name, spec in pairs(hl) do
        local seen = { [name] = true }
        local current = spec
        while current.link do
            local target = current.link
            if seen[target] then
                problem("%s links in a circle through %s", name, target)
                break
            end
            seen[target] = true
            current = hl[target]
            if not current then
                problem("%s links to %s, which the theme doesn't define", name, target)
                break
            end
        end
    end
end)

check("Neovim holds every group as defined", function()
    local function number(value)
        if value == nil or value == "NONE" then
            return nil
        end
        return tonumber(value:sub(2), 16)
    end
    for name, spec in pairs(hl) do
        local got = vim.api.nvim_get_hl(0, { name = name, link = true })
        if spec.link then
            if got.link ~= spec.link then
                problem("%s should link to %s, links to %s", name, spec.link, tostring(got.link))
            end
        else
            if got.link then
                problem("%s should have its own colours, links to %s", name, got.link)
            end
            for _, key in ipairs({ "fg", "bg", "sp" }) do
                if got[key] ~= number(spec[key]) then
                    problem("%s.%s is %s, expected %s", name, key, tostring(got[key]), tostring(spec[key]))
                end
            end
            for key, kind in pairs(attributes) do
                if kind == "boolean" and (got[key] or false) ~= (spec[key] or false) then
                    problem("%s.%s is %s, expected %s", name, key, tostring(got[key]), tostring(spec[key]))
                end
            end
        end
    end
end)

--------------------------------------------------------------------------------
-- Coverage

check("every group Neovim defines is themed", function()
    -- Left to Neovim on purpose: its own debugging aids, and the pieces of the
    -- `:help expr-highlight` command-line colouring, which follow the syntax
    -- groups they link to.
    local left = { "^RedrawDebug", "^Nvim" }
    for _, name in ipairs(builtin) do
        local skip = false
        for _, pattern in ipairs(left) do
            skip = skip or name:match(pattern) ~= nil
        end
        if not skip and not hl[name] then
            problem("%s", name)
        end
    end
end)

check("the standard treesitter captures are all defined", function()
  -- stylua: ignore
  local captures = {
    "@variable", "@variable.builtin", "@variable.parameter", "@variable.parameter.builtin",
    "@variable.member", "@constant", "@constant.builtin", "@constant.macro", "@module",
    "@module.builtin", "@label", "@string", "@string.documentation", "@string.regexp",
    "@string.escape", "@string.special", "@string.special.symbol", "@string.special.path",
    "@string.special.url", "@character", "@character.special", "@boolean", "@number",
    "@number.float", "@type", "@type.builtin", "@type.definition", "@attribute",
    "@attribute.builtin", "@property", "@function", "@function.builtin", "@function.call",
    "@function.macro", "@function.method", "@function.method.call", "@constructor", "@operator",
    "@keyword", "@keyword.coroutine", "@keyword.function", "@keyword.operator", "@keyword.import",
    "@keyword.type", "@keyword.modifier", "@keyword.repeat", "@keyword.return", "@keyword.debug",
    "@keyword.exception", "@keyword.conditional", "@keyword.conditional.ternary",
    "@keyword.directive", "@keyword.directive.define", "@punctuation.delimiter",
    "@punctuation.bracket", "@punctuation.special", "@comment", "@comment.documentation",
    "@comment.error", "@comment.warning", "@comment.todo", "@comment.note", "@markup.strong",
    "@markup.italic", "@markup.strikethrough", "@markup.underline", "@markup.heading",
    "@markup.heading.1", "@markup.heading.2", "@markup.heading.3", "@markup.heading.4",
    "@markup.heading.5", "@markup.heading.6", "@markup.quote", "@markup.math", "@markup.link",
    "@markup.link.label", "@markup.link.url", "@markup.raw", "@markup.raw.block", "@markup.list",
    "@markup.list.checked", "@markup.list.unchecked", "@diff.plus", "@diff.minus", "@diff.delta",
    "@tag", "@tag.builtin", "@tag.attribute", "@tag.delimiter",
  }
    for _, capture in ipairs(captures) do
        if not hl[capture] then
            problem("%s", capture)
        end
    end
end)

check("every capture of the installed treesitter queries resolves to a themed group", function()
    local site = vim.env.ELEGY_SITE
    local files = vim.fn.glob(vim.fs.joinpath(site, "queries/*/highlights.scm"), true, true)
    if #files == 0 then
        return ("no queries in %s"):format(site)
    end
    -- Captures that aren't for highlighting, or that Neovim gives no colour by design.
    local plain = { spell = true, nospell = true, none = true, conceal = true }
    local missing = {}
    for _, path in ipairs(files) do
        local lang = vim.fs.basename(vim.fs.dirname(path))
        -- Comments and string literals (CSS's "@media") aren't captures.
        local query = assert(read(path)):gsub(";[^\n]*", ""):gsub('"[^"\n]*"', '""')
        for capture in query:gmatch("@([%a][%w_.]*)") do
            local head = capture:match("^[^.]+")
            if not plain[head] and not capture:match("^_") then
                -- Neovim looks up @a.b.c.lang, then @a.b.c, @a.b, @a.
                local name = "@" .. capture .. "." .. lang
                local found = false
                while name do
                    if hl[name] then
                        found = true
                        break
                    end
                    name = name:match("^(.+)%.[^.]+$")
                end
                if not found then
                    missing["@" .. capture] = lang
                end
            end
        end
    end
    for capture, lang in pairs(missing) do
        problem("%s (%s)", capture, lang)
    end
end)

check("LSP semantic token types are all defined, rust-analyzer's included", function()
  -- stylua: ignore
  local types = {
    -- The LSP specification
    "namespace", "type", "class", "enum", "interface", "struct", "typeParameter", "parameter",
    "variable", "property", "enumMember", "event", "function", "method", "macro", "keyword",
    "modifier", "comment", "string", "number", "regexp", "operator", "decorator",
    -- rust-analyzer
    "angle", "arithmetic", "attribute", "attributeBracket", "bitwise", "boolean", "brace",
    "bracket", "builtinAttribute", "builtinType", "character", "colon", "comma", "comparison",
    "constParameter", "const", "derive", "deriveHelper", "dot", "escapeSequence",
    "formatSpecifier", "generic", "invalidEscapeSequence", "label", "lifetime", "logical",
    "macroBang", "negation", "parenthesis", "procMacro", "punctuation", "selfKeyword",
    "selfTypeKeyword", "semicolon", "static", "toolModule", "typeAlias", "union",
    "unresolvedReference",
  }
    for _, name in ipairs(types) do
        if not hl["@lsp.type." .. name] then
            problem("@lsp.type.%s", name)
        end
    end
    if not hl["@lsp.mod.deprecated"] then
        problem("@lsp.mod.deprecated")
    end
end)

check("parameters, primitives, enum variants and Rust derives match across highlighters", function()
    local function expect(groups, style)
        for _, name in ipairs(groups) do
            if not vim.deep_equal(resolve(hl, name), style) then
                problem("%s should use %s", name, vim.inspect(style))
            end
        end
    end
    expect({ "@variable.parameter", "@variable.parameter.builtin", "@lsp.type.parameter" }, {
        fg = palette.param,
        italic = true,
    })
    expect({ "@type.builtin", "@lsp.type.builtinType" }, { fg = palette.type, bold = true })
    expect({ "@constant.enum", "@constant.builtin.rust", "@lsp.type.enumMember" }, {
        fg = palette.constant,
        bold = true,
    })
    expect({ "@variable" }, { fg = palette.fg })
    expect({ "@type", "@lsp.type.enum", "@lsp.type.struct", "@lsp.type.interface", "@lsp.type.selfTypeKeyword" }, {
        fg = palette.type,
    })
    expect({ "@function.macro", "@lsp.type.decorator", "@lsp.type.builtinAttribute" }, { fg = palette.macro })
    expect({ "@punctuation.special.rust", "@lsp.type.attributeBracket", "@lsp.type.parenthesis", "@lsp.type.comma" }, {
        fg = palette.punct,
    })
    expect({ "@constant", "@constant.builtin", "@boolean" }, { fg = palette.constant })
end)

check("Rust traits and derives share a tint distinct from types and trait calls", function()
    local trait = resolve(hl, "@type.trait.rust")
    if not trait.fg or vim.tbl_count(trait) ~= 1 then
        problem("trait names should only change foreground")
    end
    for _, name in ipairs({ "@lsp.type.interface.rust", "@lsp.type.derive" }) do
        if not vim.deep_equal(resolve(hl, name), trait) then
            problem("%s should match Rust trait names", name)
        end
    end
    for _, name in ipairs({ "@type", "@function", "@lsp.typemod.method.trait.rust" }) do
        if resolve(hl, name).fg == trait.fg then
            problem("Rust trait names share a colour with %s", name)
        end
    end
end)

check("Rust treesitter tints trait names without tinting paths or type arguments", function()
    local parser = vim.fn.globpath(vim.env.ELEGY_SITE, "parser/rust.*", true, true)[1]
    if not parser then
        return "Rust parser not installed"
    end
    vim.treesitter.language.add("rust", { path = parser })
    local source = [[
        #[derive(Debug /* local */, serde::Serialize)]
        #[cfg_attr(feature = "serde", derive(serde::Deserialize))]
        #[serde(transparent)]
        struct Car<T>(T);
        trait Drive<T: Clone + ?Sized> {}
        impl<T: std::fmt::Display> Drive<Gear> for Car<T> where T: for<'a> Borrow<&'a Gear> {}
        type Output = <Car<Gear> as lib::Drive<Gear>>::Output;
    ]]
    local tree = vim.treesitter.get_string_parser(source, "rust"):parse()[1]
    local path = vim.fs.joinpath(runtime, "queries/rust/highlights.scm")
    local query = vim.treesitter.query.parse("rust", assert(read(path)))
    local names = {}
    for id, node in query:iter_captures(tree:root(), source) do
        if query.captures[id] == "type.trait" then
            names[#names + 1] = vim.treesitter.get_node_text(node, source)
        end
    end
    local expected =
        { "Debug", "Serialize", "Deserialize", "Drive", "Clone", "Sized", "Display", "Drive", "Borrow", "Drive" }
    if not vim.deep_equal(names, expected) then
        problem("unexpected Rust trait captures: %s", vim.inspect(names))
    end
end)

check("async names, trait calls and readonly variables keep distinct semantic styles", function()
    for _, kind in ipairs({ "function", "method" }) do
        local prefix = "@lsp.typemod." .. kind
        local async = resolve(hl, prefix .. ".async")
        local trait = resolve(hl, prefix .. ".trait.rust")
        if not vim.deep_equal(async, { italic = true }) then
            problem("async %s should only add italics", kind)
        end
        if not trait.fg or trait.fg == palette.func or vim.tbl_count(trait) ~= 1 then
            problem("trait %s should only tint the function colour", kind)
        end
    end
    local readonly = resolve(hl, "@lsp.typemod.variable.readonly")
    if
        not readonly.fg
        or readonly.fg == palette.fg
        or readonly.fg == palette.constant
        or vim.tbl_count(readonly) ~= 1
    then
        problem("readonly variables should only tint the variable colour")
    end
end)

check("Rust moves and unsafe operations keep their ordinary syntax", function()
    for name in pairs(hl) do
        if name:match("^@lsp%.") and (name:match("%.consuming%.rust$") or name:match("%.unsafe%.rust$")) then
            problem("%s adds a style to an otherwise ordinary token", name)
        end
    end
end)

check("Rust lifetimes and labels share their own colour across highlighters", function()
    for _, name in ipairs({
        "rustLifetime",
        "rustLabel",
        "@lifetime.rust",
        "@label",
        "@lsp.type.lifetime",
        "@lsp.type.label",
    }) do
        if resolve(hl, name).fg ~= palette.lifetime then
            problem("%s should use lifetime", name)
        end
    end
    if palette.lifetime == palette.keyword then
        problem("lifetimes share a colour with keywords")
    end
    -- Keep deep mint distinct from the other greens and warning gold in both themes.
    for _, role in ipairs({ "string", "escape", "warn" }) do
        if contrast(palette.lifetime, palette[role]) < 1.3 then
            problem("lifetimes are too close in brightness to %s", role)
        end
    end
    if vim.g.terminal_color_13 ~= palette.bright_magenta or palette.bright_magenta == palette.lifetime then
        problem("ANSI bright magenta should be independent of lifetimes")
    end
end)

check("diagnostics are defined for every severity and form", function()
    for _, severity in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
        for _, form in ipairs({ "", "Sign", "Floating", "VirtualText", "VirtualLines", "Underline" }) do
            local name = "Diagnostic" .. form .. severity
            local spec = resolve(hl, name)
            if not spec then
                problem("%s", name)
            elseif form == "Underline" and not (spec.undercurl or spec.underline) then
                problem("%s doesn't underline", name)
            elseif form ~= "Underline" and not spec.fg then
                problem("%s has no colour", name)
            end
        end
    end
end)

check("no plugin group is left to a hard-coded or computed default", function()
    local path = vim.fs.joinpath(root, "scripts/data/plugin_groups.txt")
    local text = assert(read(path), "missing " .. path)
    local defaults = {}
    for line in text:gmatch("[^\n]+") do
        if not line:match("^#") then
            local name, link = line:match("^(%S+) %-> (%S+)$")
            if name then
                defaults[name] = { link = link }
            else
                local own, attrs = line:match("^(%S+) = (.+)$")
                assert(own, "can't read: " .. line)
                defaults[own] = { attrs = attrs }
            end
        end
    end

    -- Not part of the setup this theme is for.
    local ignored = {
        "^CmpItemKind", -- crates.nvim's optional nvim-cmp source
    }

    ---@return string? why the group isn't themed
    local function unthemed(name, seen)
        if hl[name] then
            return nil
        end
        local default = defaults[name]
        if not default then
            -- Not a plugin's group: a standard one the theme should have.
            return ("%s isn't defined"):format(name)
        end
        if default.link then
            if default.link == "NONE" then
                return nil
            end
            if seen[default.link] then
                return ("%s links in a circle"):format(name)
            end
            seen[default.link] = true
            local why = unthemed(default.link, seen)
            return why and ("%s -> %s"):format(name, why) or nil
        end
        if default.attrs == "-" then
            return nil
        end
        -- Style alone (bold, italic) carries no colour to clash with the theme.
        if not default.attrs:match("#") then
            return nil
        end
        return ("%s keeps its own %s"):format(name, default.attrs)
    end

    local count = 0
    for name in pairs(defaults) do
        local skip = false
        for _, pattern in ipairs(ignored) do
            skip = skip or name:match(pattern) ~= nil
        end
        if not skip then
            count = count + 1
            local why = unthemed(name, {})
            if why then
                problem("%s", why)
            end
        end
    end
    if count < 600 then
        problem("only %d plugin groups in the snapshot; run `make snapshot`", count)
    end
    table.sort(problems)
end)

check("the standard groups fidget and harpoon draw with are themed", function()
  -- stylua: ignore
  local used = {
    -- fidget.nvim
    "Title", "Question", "Constant", "WarningMsg", "ErrorMsg", "Special", "Comment",
    -- harpoon
    "NormalFloat", "FloatBorder", "FloatTitle", "CursorLineNr",
  }
    for _, name in ipairs(used) do
        local spec = resolve(hl, name)
        if not (spec and spec.fg) then
            problem("%s", name)
        end
    end
end)

check("the 16 terminal colours are set", function()
    local seen = {}
    for i = 0, 15 do
        local color = vim.g["terminal_color_" .. i]
        if not is_hex(color) then
            problem("terminal_color_%d is %s", i, vim.inspect(color))
        elseif seen[color] then
            problem("terminal_color_%d repeats terminal_color_%d (%s)", i, seen[color], color)
        else
            seen[color] = i
        end
    end
end)

check("Ghostty and :terminal agree on all 16 slots and keep text readable", function()
    local theme = assert(read(vim.fs.joinpath(root, ghostty_theme)), "no " .. ghostty_theme)
    for i = 0, 15 do
        local color = vim.g["terminal_color_" .. i]
        if not theme:find(("palette = %d=%s\n"):format(i, color), 1, true) then
            problem("Ghostty slot %d does not match :terminal (%s)", i, color)
        end
        -- Black is ink for light backgrounds, not body text on graphite.
        local bg = i == 0 and palette.fg or palette.bg_base
        if contrast(color, bg) < 4.5 then
            problem("ANSI %d on %s is %.2f:1", i, bg, contrast(color, bg))
        end
    end
end)

check("Ghostty keeps cursor, selection, search and titlebar text readable", function()
    local theme = assert(read(vim.fs.joinpath(root, ghostty_theme)))
    local colors = {}
    for key, value in theme:gmatch("([%a-]+) = (#%x+)") do
        colors[key] = value
    end
    for _, pair in ipairs({
        { "cursor-text", "cursor-color" },
        { "selection-foreground", "selection-background" },
        { "search-foreground", "search-background" },
        { "search-selected-foreground", "search-selected-background" },
        { "window-titlebar-foreground", "window-titlebar-background" },
    }) do
        local ink, bg = colors[pair[1]], colors[pair[2]]
        if not ink or not bg or contrast(ink, bg) < 4.5 then
            problem("%s on %s is missing or below 4.5:1", pair[1], pair[2])
        end
    end
end)

check("the lualine theme has every mode and section", function()
    local theme = dofile(vim.fs.joinpath(runtime, "lua/lualine/themes/elegy.lua"))
    for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "terminal", "inactive" }) do
        for _, section in ipairs({ "a", "b", "c" }) do
            local spec = theme[mode] and theme[mode][section]
            if not spec then
                problem("%s.%s is missing", mode, section)
            else
                if not is_hex(spec.fg) then
                    problem("%s.%s.fg is %s", mode, section, vim.inspect(spec.fg))
                end
                if not is_hex(spec.bg) then
                    problem("%s.%s.bg is %s", mode, section, vim.inspect(spec.bg))
                elseif is_hex(spec.fg) and contrast(spec.fg, spec.bg) < 4.5 then
                    problem("%s.%s contrast is %.2f", mode, section, contrast(spec.fg, spec.bg))
                end
            end
        end
    end
end)

--------------------------------------------------------------------------------
-- Contrast

check("text is readable: WCAG AA (4.5:1) on the surface it is drawn on", function()
  -- Groups that are deliberately quieter than body text, with the least
  -- contrast each may have. Everything else that sets a colour is text.
  -- stylua: ignore
  local quiet = {
    -- Gutter numbers and the marks beside text: docs/palette.md keeps these low.
    { "^LineNr", 3 }, { "^SignColumn$", 3 }, { "^FoldColumn$", 3 }, { "^NonText$", 3 },
    { "^CursorLineSign$", 3 }, { "^CursorLineFold$", 3 },
    { "^SpecialKey$", 3 }, { "^Ignore$", 3 }, { "^TreesitterContextLineNumber$", 3 }, { "^SnacksDim$", 3 },
    { "^SnacksWinKeySep$", 3 }, { "^SnacksPickerUnselected$", 3 }, { "^SnacksPickerCol$", 3 },
    { "^SnacksPickerIdx$", 3 }, { "^SnacksPickerPathIgnored$", 3 },
    { "^SnacksPickerGitStatusIgnored$", 3 },
    -- Staged signs recede on purpose; they are marks in the gutter, not text.
    { "^GitSignsStaged", 2 },
    -- which-key writes its footer's labels with this one, so it is text.
    { "^WhichKeySeparator$", 4.5 },
    -- Lines and fills, not text.
    { "Separator$", 1 }, { "^VertSplit$", 1 }, { "Border$", 1 }, { "^Whitespace$", 1 }, { "^EndOfBuffer$", 1 },
    { "^SnacksIndent", 1 }, { "^SnacksPickerTree$", 1 }, { "^SnacksPickerRule$", 1 },
    { "^MarkviewGradient", 1 }, { "^MarkviewCodeFg$", 1 }, { "^MarkviewTableBorder$", 1 },
    { "^LazyProgressTodo$", 1 }, { "^DiffviewDiffDelete", 1 }, { "^CratesNvimPopupPillBorder$", 1 },
    { "^@markup%.heading%.%d%.delimiter%.vimdoc$", 1 },
  }
    local function floor(name)
        for _, entry in ipairs(quiet) do
            if name:match(entry[1]) then
                return entry[2]
            end
        end
        return 4.5
    end

    local worst = {}
    for name in pairs(hl) do
        local spec = resolve(hl, name)
        if spec and is_hex(spec.fg) then
            -- A group with no background is drawn over the editor's, or, for the
            -- parts of a float or menu, over the float's, which is the harder case.
            local surfaces = is_hex(spec.bg) and { spec.bg } or { palette.bg_base, palette.bg_float }
            for _, bg in ipairs(surfaces) do
                local ratio = contrast(spec.fg, bg)
                if ratio < floor(name) then
                    worst[#worst + 1] = ("%s: %s on %s is %.2f:1, needs %.1f"):format(
                        name,
                        spec.fg,
                        bg,
                        ratio,
                        floor(name)
                    )
                end
            end
        end
    end
    table.sort(worst)
    for _, line in ipairs(worst) do
        problem("%s", line)
    end
end)

check("syntax colours stay readable on the cursor line, and legible on a selection", function()
  -- stylua: ignore
  local syntax = {
    "fg", "fg_dim", "fg_muted", "comment", "keyword", "func", "type", "string", "number",
    "constant", "macro", "lifetime", "param", "field", "namespace", "escape", "operator", "punct",
  }
    for _, role in ipairs(syntax) do
        local on_line = contrast(palette[role], palette.bg_cursorline)
        if on_line < 4.5 then
            problem("%s on bg_cursorline is %.2f:1", role, on_line)
        end
        -- A selection is transient; 3:1 is the bar there (docs/palette.md: comments 3.57).
        local on_selection = contrast(palette[role], palette.bg_selection)
        if on_selection < 3 then
            problem("%s on bg_selection is %.2f:1", role, on_selection)
        end
        for _, tint in ipairs({ "diff_add_bg", "diff_change_bg", "diff_delete_bg" }) do
            local on_tint = contrast(palette[role], palette[tint])
            if on_tint < 4.5 then
                problem("%s on %s is %.2f:1", role, tint, on_tint)
            end
        end
        local on_fragment = contrast(palette[role], palette.diff_text_bg)
        if on_fragment < 3 then
            problem("%s on diff_text_bg is %.2f:1", role, on_fragment)
        end
    end
end)

check("active controls and inline additions stand out from their neighbours", function()
    for _, name in ipairs({ "PmenuThumb", "BlinkCmpScrollBarThumb" }) do
        local thumb = resolve(hl, name)
        if contrast(thumb.bg, hl.PmenuSbar.bg) < 3 then
            problem("%s is below 3:1 on the scrollbar", name)
        end
    end
    if not hl.SnippetTabstopActive.bold or hl.SnippetTabstopActive.bg == hl.SnippetTabstop.bg then
        problem("the active snippet field is indistinct")
    end
    if hl.SnippetTabstop.bg == hl.CursorLine.bg and not hl.SnippetTabstop.underdotted then
        problem("inactive snippet fields disappear on the cursor line")
    end
    local added = resolve(hl, "DiffTextAdd")
    if added.bg == hl.DiffText.bg or not added.bold then
        problem("inline additions should be bold with their own tint")
    end
    for _, name in ipairs({ "GitSignsAddInline", "NeogitDiffAddInline" }) do
        if not vim.deep_equal(resolve(hl, name), added) then
            problem("%s is out of sync with DiffTextAdd", name)
        end
    end
end)

check("LSP writes differ from reads by both colour and weight", function()
    local r, w = hl.LspReferenceRead, hl.LspReferenceWrite
    if r.bg == w.bg or r.bold or not w.bold then
        problem("writes need a different tint and bold text")
    end
    for _, ref in ipairs({ r, w, hl.LspReferenceText }) do
        for _, role in ipairs({ "fg", "param", "field", "namespace", "func", "type", "constant", "keyword" }) do
            if contrast(palette[role], ref.bg) < 4.5 then
                problem("%s on reference tint %s is below 4.5:1", role, ref.bg)
            end
        end
    end
end)

check("quickfix and gitcommit match the corresponding diagnostic and Git states", function()
    local roles = {
        qfError = "error",
        qfWarning = "warn",
        qfInfo = "info",
        qfNote = "hint",
        gitcommitSelectedType = "git_add",
        gitcommitDiscardedType = "warn",
        gitcommitUnmergedType = "error",
        gitcommitOverflow = "warn",
    }
    for name, role in pairs(roles) do
        if resolve(hl, name).fg ~= palette[role] then
            problem("%s should use %s", name, role)
        end
    end
end)

check("selections and changed fragments set their own ink; quiet labels are still text", function()
    local hl = require("elegy").highlights()
    -- Whatever is selected or changed is drawn in `fg`, so that no syntax colour
    -- (a comment least of all) has to be legible on these backgrounds.
    -- stylua: ignore
    local inked = {
        "Visual", "VisualNOS", "DiffText", "DiffTextAdd", "SnippetTabstopActive", "QuickFixLine",
        "GitSignsAddInline", "GitSignsChangeInline", "GitSignsDeleteInline",
        "NeogitDiffAddInline", "NeogitDiffDeleteInline", "DiffviewDiffText",
    }
    for _, name in ipairs(inked) do
        local spec = resolve(hl, name)
        if not spec then
            -- Left to the plugin, whose default links to one of the others.
            if not name:match("^Diffview") then
                problem("%s isn't defined", name)
            end
        elseif spec.fg ~= palette.fg then
            problem("%s has fg %s, not the palette's fg", name, vim.inspect(spec.fg))
        elseif not is_hex(spec.bg) then
            problem("%s has no background", name)
        elseif contrast(spec.fg, spec.bg) < 4.5 then
            problem("%s is %.2f:1", name, contrast(spec.fg, spec.bg))
        end
    end
    -- One changed digit has to stand out from the row around it.
    for _, name in ipairs({ "DiffText", "GitSignsChangeInline" }) do
        local spec = resolve(hl, name)
        if not (spec and spec.bold) then
            problem("%s isn't bold", name)
        end
    end
    -- Whole diff rows and LSP references keep the syntax colours.
    -- stylua: ignore
    local tinted = {
        "DiffAdd", "DiffChange", "DiffDelete", "LspReferenceText", "LspReferenceRead", "LspReferenceWrite",
    }
    for _, name in ipairs(tinted) do
        local spec = resolve(hl, name)
        if spec and spec.fg then
            problem("%s sets fg %s and would flatten the syntax colours", name, spec.fg)
        end
    end
    -- Labels someone reads, however quiet: never the gutter's colour.
    -- stylua: ignore
    local labels = {
        "WhichKeySeparator", "GitSignsCurrentLineBlame", "BlinkCmpGhostText", "ComplHint", "PreInsert", "qfLineNr",
    }
    for _, name in ipairs(labels) do
        local spec = resolve(hl, name)
        if not (spec and is_hex(spec.fg)) then
            problem("%s has no colour", name)
        else
            for _, surface in ipairs({ "bg_base", "bg_float" }) do
                local ratio = contrast(spec.fg, palette[surface])
                if ratio < 4.5 then
                    problem("%s on %s is %.2f:1", name, surface, ratio)
                end
            end
        end
    end
end)

--------------------------------------------------------------------------------
-- Options

local function bg_of(name)
    return vim.api.nvim_get_hl(0, { name = name, link = false }).bg
end

-- What `transparent` must clear, and what it must leave readable.
-- stylua: ignore
local cleared = { "Normal", "NormalNC", "NormalFloat", "FloatBorder", "SignColumn", "FoldColumn", "StatusLine", "StatusLineNC", "TabLineFill" }
local kept = { "Pmenu", "PmenuSel", "CursorLine", "Visual", "Search", "DiffAdd", "TreesitterContext" }

check("transparent = true clears the backgrounds and keeps menus readable", function()
    load({ transparent = true })
    for _, name in ipairs(cleared) do
        if bg_of(name) then
            problem("%s still has a background", name)
        end
    end
    for _, name in ipairs(kept) do
        if not bg_of(name) then
            problem("%s lost its background", name)
        end
    end
    local theme = dofile(vim.fs.joinpath(runtime, "lua/lualine/themes/elegy.lua"))
    if theme.normal.c.bg ~= "NONE" then
        problem("lualine's middle section is %s", tostring(theme.normal.c.bg))
    end
end)

check('transparent = "auto" follows transparent.nvim', function()
    vim.g.transparent_enabled = true
    load()
    if bg_of("Normal") then
        problem("Normal has a background while g:transparent_enabled is true")
    end
    vim.g.transparent_enabled = false
    vim.cmd.colorscheme("elegy") -- what :TransparentDisable does
    if not bg_of("Normal") then
        problem("Normal has no background after g:transparent_enabled went false")
    end
    vim.g.transparent_enabled = true
    load({ transparent = false })
    if not bg_of("Normal") then
        problem("transparent = false was overruled by g:transparent_enabled")
    end
    vim.g.transparent_enabled = nil
end)

check("late transparency follows the active colorscheme only once", function()
    local function clear()
        vim.g.transparent_enabled = true
        vim.api.nvim_exec_autocmds("User", { pattern = "TransparentClear" })
    end
    local function flush()
        local done = false
        vim.schedule(function()
            done = true
        end)
        assert(vim.wait(1000, function()
            return done
        end))
    end

    vim.g.transparent_enabled = nil
    load()
    clear()
    flush()
    if bg_of("NormalFloat") or bg_of("TabLine") then
        problem("a late TransparentClear left opaque backgrounds")
    end
    vim.api.nvim_set_hl(0, "TabLine", { bg = palette.bg_surface })
    clear()
    flush()
    if not bg_of("TabLine") then
        problem("a repeated TransparentClear overwrote a later highlight")
    end

    vim.g.transparent_enabled = nil
    load()
    clear()
    vim.cmd.colorscheme("default")
    flush()
    if vim.g.colors_name == "elegy" then
        problem("a pending TransparentClear switched back to Elegy")
    end
    vim.g.transparent_enabled = nil
end)

check("transparent.nvim's own clearing leaves nothing unreadable", function()
    -- Simulate clearing the default groups, floats and Git signs after
    -- loading an opaque theme.
    load({ transparent = false })
  -- stylua: ignore
  local groups = {
    "Normal", "NormalNC", "Comment", "Constant", "Special", "Identifier", "Statement", "PreProc",
    "Type", "Underlined", "Todo", "String", "Function", "Conditional", "Repeat", "Operator",
    "Structure", "LineNr", "NonText", "SignColumn", "CursorLine", "CursorLineNr", "StatusLine",
    "StatusLineNC", "EndOfBuffer", "NormalFloat", "FloatBorder", "GitSignsAdd", "GitSignsChange",
    "GitSignsDelete",
  }
    for _, name in ipairs(groups) do
        local spec = vim.api.nvim_get_hl(0, { name = name, link = false })
        -- With its background gone, a group must not rely on it for contrast:
        -- dark ink on a light fill would turn into dark ink on a dark terminal.
        if spec.bg and spec.fg and contrast(("#%06x"):format(spec.fg), palette.bg_base) < 2 then
            problem("%s would be unreadable without its background", name)
        end
    end
end)

check("italics = false removes every italic", function()
    local with = load()
    if not with.Comment.italic then
        problem("comments aren't italic by default")
    end
    if with.Keyword.italic then
        problem("keywords are italic by default")
    end
    for name, spec in pairs(load({ italics = false })) do
        if spec.italic then
            problem("%s is still italic", name)
        end
    end
    for _, name in ipairs({ "Comment", "Italic", "@markup.italic" }) do
        if vim.api.nvim_get_hl(0, { name = name, link = false }).italic then
            problem("Neovim still has %s italic", name)
        end
    end
end)

check("italics picks categories", function()
    local plain = load({ italics = { parameters = false } })
    for _, name in ipairs({ "@variable.parameter", "@variable.parameter.builtin", "@lsp.type.parameter" }) do
        local param = resolve(plain, name)
        if param.italic or param.fg ~= palette.param then
            problem("parameters = false should keep %s upright in the parameter colour", name)
        end
    end
    if not plain.Comment.italic or not resolve(plain, "@lsp.typemod.function.async").italic then
        problem("parameters = false should leave comment and async italics alone")
    end
    local upright = load({ italics = { async = false } })
    if resolve(upright, "@lsp.typemod.method.async").italic or not upright.Comment.italic then
        problem("async = false should leave comments italic and async names upright")
    end
    local picked = load({ italics = { comments = false, keywords = true } })
    if picked.Comment.italic then
        problem("comments = false left comments italic")
    end
    if not picked.Keyword.italic then
        problem("keywords = true left keywords upright")
    end
    if not picked["@markup.italic"].italic then
        problem("markup italics went with the comment italics")
    end
    if not load({ italics = { keywords = true } }).Comment.italic then
        problem("naming one category dropped the default of another")
    end
end)

check("dim_inactive darkens the windows that aren't current", function()
    load({ dim_inactive = true })
    if bg_of("NormalNC") ~= tonumber(palette.bg_dim:sub(2), 16) then
        problem("NormalNC isn't bg_dim")
    end
    load()
    if bg_of("NormalNC") ~= bg_of("Normal") then
        problem("NormalNC differs from Normal by default")
    end
end)

check("on_colors changes the palette the groups are built from", function()
    local told
    load({
        on_colors = function(colors, which)
            told = which
            colors.bg_base = "#000000"
            colors.keyword = "#ff00ff"
        end,
    })
    if told ~= variant then
        problem("on_colors was told the palette is %s", vim.inspect(told))
    end
    if bg_of("Normal") ~= 0 then
        problem("Normal's background didn't follow bg_base")
    end
    if vim.api.nvim_get_hl(0, { name = "Keyword", link = false }).fg ~= 0xff00ff then
        problem("Keyword didn't follow keyword")
    end
    if dofile(vim.fs.joinpath(runtime, "lua/lualine/themes/elegy.lua")).normal.a.bg ~= "#ff00ff" then
        problem("lualine's mode badge didn't follow keyword")
    end
    if require("elegy.palette").bg_base == "#000000" or require("elegy.day").bg_base == "#000000" then
        problem("on_colors changed the palette module itself")
    end
end)

check("on_highlights changes, adds and removes groups", function()
    local given, told
    load({
        on_highlights = function(groups, colors, which)
            given, told = colors, which
            groups.Comment = { fg = colors.string, italic = false }
            groups.ElegyCheckCustom = { fg = colors.error, bold = true }
            groups.ElegyCheckLink = "Comment"
            groups.MatchParen = nil
        end,
    })
    if not (given and given.keyword == palette.keyword) then
        problem("on_highlights wasn't given the palette")
    end
    if told ~= variant then
        problem("on_highlights was told the palette is %s", vim.inspect(told))
    end
    if vim.api.nvim_get_hl(0, { name = "Comment" }).fg ~= tonumber(palette.string:sub(2), 16) then
        problem("the Comment override didn't apply")
    end
    local custom = vim.api.nvim_get_hl(0, { name = "ElegyCheckCustom" })
    if not (custom.bold and custom.fg == tonumber(palette.error:sub(2), 16)) then
        problem("the added group didn't apply")
    end
    if vim.api.nvim_get_hl(0, { name = "ElegyCheckLink", link = true }).link ~= "Comment" then
        problem("a group given as a name didn't become a link")
    end
    if vim.api.nvim_get_hl(0, { name = "MatchParen", link = true }).bg == tonumber(palette.bg_selection:sub(2), 16) then
        problem("the removed group is still the theme's")
    end
end)

--------------------------------------------------------------------------------
-- Day and Night

--- What Neovim holds for every group of the theme, and around them.
local function applied()
    local out = { colors_name = vim.g.colors_name, background = vim.o.background }
    for name in pairs(hl) do
        out[name] = vim.api.nvim_get_hl(0, { name = name, link = true })
    end
    for i = 0, 15 do
        out["terminal_color_" .. i] = vim.g["terminal_color_" .. i]
    end
    out.lualine = dofile(vim.fs.joinpath(runtime, "lua/lualine/themes/elegy.lua"))
    return out
end

local function number(hex)
    return tonumber(hex:sub(2), 16)
end

check("'background' switches the palette, and switching back restores every group", function()
    load()
    local before = applied()
    local theirs = dofile(other.palette_file)
    local runs = 0
    local id = vim.api.nvim_create_autocmd("ColorScheme", {
        callback = function()
            runs = runs + 1
        end,
    })

    -- As a person or a terminal's report does it: the option alone.
    vim.cmd("set background=" .. other.background)
    if runs ~= 1 then
        problem("the colorscheme ran %d times for one change of 'background'", runs)
    end
    if vim.g.colors_name ~= "elegy" then
        problem("g:colors_name is %s after the switch", vim.inspect(vim.g.colors_name))
    end
    if vim.o.background ~= other.background then
        problem("'background' was put back to %s", vim.o.background)
    end
    if require("elegy").variant() ~= other.variant then
        problem("the theme says it is %s", require("elegy").variant())
    end
    if bg_of("Normal") ~= number(theirs.bg_base) then
        problem("Normal's background is not the %s one", other.variant)
    end
    if vim.api.nvim_get_hl(0, { name = "Keyword", link = false }).fg ~= number(theirs.keyword) then
        problem("Keyword is not the %s one", other.variant)
    end
    local there = applied()
    if there.terminal_color_0 ~= theirs.bg_surface or there.terminal_color_15 ~= theirs.fg then
        problem("the terminal colours didn't follow")
    end
    if there.lualine.normal.a.bg ~= theirs.keyword or there.lualine.normal.c.bg ~= theirs.bg_surface then
        problem("the lualine theme didn't follow")
    end
    -- The same groups, with the same shape: only colours differ.
    local theirs_hl = require("elegy").highlights()
    if vim.tbl_count(theirs_hl) ~= vim.tbl_count(hl) then
        problem("%s has %d groups, %s has %d", other.variant, vim.tbl_count(theirs_hl), variant, vim.tbl_count(hl))
    end
    for name, spec in pairs(hl) do
        local twin = theirs_hl[name]
        if not twin then
            problem("%s is missing from %s", name, other.variant)
        else
            for key, value in pairs(spec) do
                local same = twin[key] == value
                if key == "fg" or key == "bg" or key == "sp" then
                    same = (twin[key] ~= nil) and (is_hex(twin[key]) == is_hex(value))
                end
                if not same then
                    problem(
                        "%s.%s is %s here and %s in %s",
                        name,
                        key,
                        tostring(value),
                        tostring(twin[key]),
                        other.variant
                    )
                end
            end
            for key in pairs(twin) do
                if spec[key] == nil then
                    problem("%s.%s is only set in %s", name, key, other.variant)
                end
            end
        end
    end

    vim.cmd("set background=" .. background)
    vim.api.nvim_del_autocmd(id)
    if runs ~= 2 then
        problem("the colorscheme ran %d times for two changes of 'background'", runs)
    end
    if not vim.deep_equal(before, applied()) then
        problem("switching away and back left something changed")
    end
end)

check("a switch keeps the options: transparent stays transparent", function()
    load({ transparent = true, italics = false })
    vim.cmd("set background=" .. other.background)
    for _, name in ipairs(cleared) do
        if bg_of(name) then
            problem("%s has a background after the switch", name)
        end
    end
    local theirs = dofile(other.palette_file)
    if bg_of("PmenuSel") ~= number(theirs.bg_selection) then
        problem("PmenuSel isn't on the %s selection colour", other.variant)
    end
    if vim.api.nvim_get_hl(0, { name = "Comment", link = false }).italic then
        problem("italics came back")
    end
    vim.cmd("set background=" .. background)
    for _, name in ipairs(cleared) do
        if bg_of(name) then
            problem("%s has a background after switching back", name)
        end
    end
end)

check("terminal_colors = false leaves the terminal colours alone", function()
    load({ terminal_colors = false })
    for i = 0, 15 do
        if vim.g["terminal_color_" .. i] ~= nil then
            problem("terminal_color_%d was set", i)
        end
    end
end)

check("setup() rejects options it doesn't know", function()
    local bad = {
        { transparent = "yes" },
        { italics = "no" },
        { italics = { comments = "false" } },
        { italics = { keywords = 1 } },
        { italics = { keyword = true } },
        { italics = { false } },
        { on_highlights = true },
        { transparency = true },
        false,
        "elegy",
    }
    local config = require("elegy.config")
    for _, opts in ipairs(bad) do
        local original = config.options
        if pcall(require("elegy").setup, opts) then
            problem("setup(%s) was accepted", vim.inspect(opts, { newline = " ", indent = "" }))
        elseif config.options ~= original then
            problem("a rejected setup() replaced the previous options")
        end
    end
    if not pcall(require("elegy").setup) then
        problem("setup() without options failed")
    end
end)

vim.notify = notify

--------------------------------------------------------------------------------

local out = {}
for _, failure in ipairs(results.failed) do
    out[#out + 1] = ("FAIL  %s"):format(failure.name)
    for i, line in ipairs(failure.problems) do
        if i > 40 then
            out[#out + 1] = ("        ... and %d more"):format(#failure.problems - 40)
            break
        end
        out[#out + 1] = "        " .. line:gsub("\n", "\n        ")
    end
end
for _, skipped in ipairs(results.skipped) do
    out[#out + 1] = ("skip  %s (%s)"):format(skipped.name, skipped.reason)
end
out[#out + 1] = ("elegy %s: %d checks passed, %d failed, %d skipped; %d groups"):format(
    variant,
    results.passed,
    #results.failed,
    #results.skipped,
    vim.tbl_count(hl)
)
io.stdout:write(table.concat(out, "\n") .. "\n")
os.exit(#results.failed == 0 and 0 or 1)
