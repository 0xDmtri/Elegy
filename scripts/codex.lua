local files = require("files")
local runtime = vim.env.ELEGY_ROOT .. "/nvim/lua/elegy/"

-- Desktop selects syntax by ID. Elegy supplies the six interface colours.
local function desktop(c, variant, contrast)
    -- Stable key order and a single line for the clipboard.
    local format = 'codex-theme-v1:{"codeThemeId":"codex","theme":{"accent":"%s","accentSource":"custom",'
        .. '"contrast":%d,"fonts":{"code":null,"ui":null},"ink":"%s","opaqueWindows":true,'
        .. '"semanticColors":{"diffAdded":"%s","diffRemoved":"%s","skill":"%s"},'
        .. '"surface":"%s"},"variant":"%s"}\n'
    return format:format(c.keyword, contrast, c.fg, c.git_add, c.git_delete, c.func, c.bg_base, variant)
end

-- Codex CLI reads Elegy's TextMate scopes from a plist per palette.
local function cli(c, name)
    local lines = {
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<plist version="1.0">',
        "<dict>",
        "  <key>name</key><string>Elegy " .. name .. "</string>",
        "  <key>settings</key>",
        "  <array>",
    }
    local function rule(scope, fg, bg, style)
        local function entry(key, value)
            return "<key>" .. key .. "</key><string>" .. value .. "</string>"
        end
        lines[#lines + 1] = "    <dict>"
        if scope then
            lines[#lines + 1] = "      " .. entry("scope", scope)
        end
        lines[#lines + 1] = "      <key>settings</key><dict>"
        lines[#lines + 1] = "        " .. entry("foreground", fg)
        if bg then
            lines[#lines + 1] = "        " .. entry("background", bg)
        end
        if style then
            lines[#lines + 1] = "        " .. entry("fontStyle", style)
        end
        lines[#lines + 1] = "      </dict>"
        lines[#lines + 1] = "    </dict>"
    end

    rule(nil, c.fg, c.bg_base)
    rule("codex.accent", c.keyword)

    -- Transcript headings follow Elegy's Markdown heading levels.
    rule("markup.heading", c.keyword)
    rule("markup.heading.2", c.func)
    rule("markup.heading.3", c.type)
    rule("markup.heading.4", c.string)
    rule("markup.heading.5", c.number)
    rule("markup.heading.6", c.constant)
    rule("markup.inline.raw.string.markdown, markup.raw.inline.markdown", c.string)
    rule("markup.underline.link", c.func)
    rule("markup.list", c.operator)
    rule("markup.quote", c.fg_dim)
    rule("markup.bold, markup.italic", c.fg)

    -- Codex also reads the backgrounds of these scopes for file diffs.
    rule("markup.inserted", c.git_add, c.diff_add_bg)
    rule("markup.deleted", c.git_delete, c.diff_delete_bg)
    rule("markup.changed", c.git_change, c.diff_change_bg)

    rule("comment, punctuation.definition.comment", c.comment, nil, "italic")
    rule("keyword, storage, variable.language, entity.name.tag", c.keyword)
    rule("keyword.operator", c.operator)
    rule("punctuation", c.punct)
    rule("entity.name.function, support.function, variable.function", c.func)
    rule("entity.name.type, entity.name.class, entity.name.struct, entity.name.enum, entity.name.trait", c.type)
    rule("entity.name.impl, support.type, support.class, storage.type.primitive", c.type)
    -- Rust's grammar uses storage.type.rust for both 'let' and primitive types.
    rule("meta.function.parameters storage.type.rust, meta.function.return-type storage.type.rust", c.type)
    rule("meta.generic storage.type.rust, meta.struct storage.type.rust", c.type)
    rule("entity.name.namespace, entity.name.module", c.namespace)
    rule("entity.name.function.macro, entity.name.macro, support.macro, support.function.macro", c.macro)
    rule("meta.annotation, meta.attribute, punctuation.definition.annotation", c.macro)
    rule("storage.modifier.lifetime.rust, entity.name.label", c.lifetime)
    rule("variable.parameter", c.param)
    rule("variable.other.member, variable.other.property, entity.other.attribute-name", c.field)
    rule("constant, variable.other.constant, entity.name.constant", c.constant)
    rule("constant.numeric, storage.type.numeric", c.number)
    rule("string, constant.character, punctuation.definition.string, punctuation.definition.character", c.string)
    rule("constant.character.escape, string.regexp, constant.other.placeholder", c.escape)
    rule("invalid.illegal", c.error)
    rule("invalid.deprecated", c.warn)

    lines[#lines + 1] = "  </array>\n</dict>\n</plist>"
    return table.concat(lines, "\n") .. "\n"
end

local day = dofile(runtime .. "day.lua")
local night = dofile(runtime .. "palette.lua")
local outputs = {
    ["elegy-day.txt"] = desktop(day, "light", 45),
    ["elegy-night.txt"] = desktop(night, "dark", 60),
    ["elegy-day.tmTheme"] = cli(day, "Day"),
    ["elegy-night.tmTheme"] = cli(night, "Night"),
}
files.generate("codex", outputs)

-- Check both formats even if a new file has a different name.
for name in vim.fs.dir(vim.fs.joinpath(vim.env.ELEGY_ROOT, "codex")) do
    if vim.endswith(name, ".txt") or vim.endswith(name, ".tmTheme") then
        assert(outputs[name], "codex/" .. name .. " is outside the palette generator")
    end
end
print("elegy: Codex desktop interface colours and CLI themes match both palettes")
