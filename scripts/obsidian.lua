-- One installable theme. Obsidian changes the class on the document when
-- switching appearance. All of the Markdown and UI rules are shared.
local files = require("files")
local runtime = vim.env.ELEGY_ROOT .. "/nvim/lua/elegy/"
local blend = dofile(runtime .. "util.lua").blend

-- Obsidian's accent picker overrides these three channels. Keep the default
-- tied to door magenta without hard-coding the colour of every control.
local function accent(hex)
    local function channel(i)
        return tonumber(hex:sub(i, i + 1), 16) / 255
    end
    local r, g, b = channel(2), channel(4), channel(6)
    local hi, lo = math.max(r, g, b), math.min(r, g, b)
    local span, lightness = hi - lo, (hi + lo) / 2
    local hue, saturation = 0, 0
    if span > 0 then
        saturation = span / (1 - math.abs(2 * lightness - 1))
        if hi == r then
            hue = ((g - b) / span) % 6
        elseif hi == g then
            hue = (b - r) / span + 2
        else
            hue = (r - g) / span + 4
        end
    end
    return ("  --accent-h: %.2f;\n  --accent-s: %.2f%%;\n  --accent-l: %.2f%%;"):format(
        hue * 60,
        saturation * 100,
        lightness * 100
    )
end

local function palette(mode, c)
    return table.concat({
        ".theme-" .. mode .. " {",
        accent(c.keyword),
        "",
        "  --color-base-00: " .. c.bg_base .. ";",
        "  --color-base-05: " .. blend(c.bg_surface, c.bg_base, 0.5) .. ";",
        "  --color-base-10: " .. c.bg_surface .. ";",
        "  --color-base-20: " .. (mode == "dark" and c.bg_float or c.bg_dim) .. ";",
        "  --color-base-25: " .. blend(c.border, c.bg_base, 0.35) .. ";",
        "  --color-base-30: " .. blend(c.border, c.bg_base, 0.55) .. ";",
        "  --color-base-35: " .. blend(c.border, c.bg_base, 0.8) .. ";",
        "  --color-base-40: " .. c.border .. ";",
        "  --color-base-50: " .. c.linenr .. ";",
        "  --color-base-60: " .. c.fg_muted .. ";",
        "  --color-base-70: " .. c.fg_dim .. ";",
        "  --color-base-100: " .. c.fg .. ";",
        "",
        "  --color-red: " .. c.error .. ";",
        "  --color-orange: " .. c.number .. ";",
        "  --color-yellow: " .. c.warn .. ";",
        "  --color-green: " .. c.string .. ";",
        "  --color-cyan: " .. c.func .. ";",
        "  --color-blue: " .. c.info .. ";",
        "  --color-purple: " .. c.type .. ";",
        "  --color-pink: " .. c.keyword .. ";",
        "",
        "  --background-secondary: " .. c.bg_dim .. ";",
        "  --background-secondary-alt: " .. c.bg_surface .. ";",
        "  --elegy-float: " .. c.bg_float .. ";",
        "  --elegy-selection: " .. c.bg_selection .. ";",
        "  --elegy-mint: " .. c.lifetime .. ";",
        "  --elegy-constant: " .. c.constant .. ";",
        "  --elegy-parameter: " .. c.param .. ";",
        "  --list-marker-color: " .. c.operator .. ";",
        "  --checkbox-color: " .. c.git_add .. ";",
        "  --code-comment: " .. c.comment .. ";",
        "  --code-punctuation: " .. c.punct .. ";",
        "  --code-operator: " .. c.operator .. ";",
        "  --code-property: " .. c.field .. ";",
        "}",
    }, "\n")
end

local shared = [[
.theme-light,
.theme-dark {
  /* Workspace */
  --text-faint: var(--color-base-60);
  --text-warning: var(--color-yellow);
  --text-on-accent: var(--background-primary);
  --text-accent: var(--color-accent);
  --color-accent-1: color-mix(in srgb, var(--color-accent) 90%, var(--text-normal));
  --color-accent-2: color-mix(in srgb, var(--color-accent) 80%, var(--text-normal));
  --interactive-accent: var(--color-accent);
  --interactive-accent-hover: var(--color-accent-1);
  --text-selection: color-mix(in srgb, var(--color-purple) 22%, transparent);
  --background-modifier-border-focus: var(--interactive-accent);
  --background-modifier-hover: color-mix(in srgb, var(--color-purple) 9%, transparent);
  --suggestion-background: var(--elegy-float);
  --nav-item-background-active: var(--elegy-selection);
  --nav-item-color-active: var(--text-normal);
  --tab-text-color-focused-active-current: var(--text-accent);
  --indentation-guide-color: var(--background-modifier-border);
  --indentation-guide-color-active: var(--color-base-40);

  /* Markdown */
  --h1-color: var(--color-pink);
  --h2-color: var(--color-cyan);
  --h3-color: var(--color-purple);
  --h4-color: var(--color-green);
  --h5-color: var(--color-orange);
  --h6-color: var(--elegy-constant);
  --link-color: var(--color-cyan);
  --link-external-color: var(--color-blue);
  --link-color-hover: var(--color-purple);
  --link-external-color-hover: var(--color-purple);
  --link-decoration: none;
  --link-decoration-hover: none;
  --link-external-decoration: none;
  --link-external-decoration-hover: none;
  --link-weight: 500;
  --link-unresolved-color: var(--text-faint);
  --link-unresolved-opacity: 1;
  --tag-color: var(--elegy-mint);
  --tag-color-hover: var(--elegy-mint);
  --tag-background: color-mix(in srgb, var(--elegy-mint) 9%, transparent);
  --tag-background-hover: color-mix(in srgb, var(--elegy-mint) 16%, transparent);
  --blockquote-color: var(--text-muted);
  --blockquote-border-color: var(--color-purple);
  --checkbox-color-hover: var(--elegy-mint);
  --highlight-opacity: 22%;

  /* Callouts, properties and tables */
  --callout-tip: var(--elegy-mint);
  --callout-important: var(--color-pink);
  --callout-warning: var(--color-yellow);
  --callout-quote: var(--text-muted);
  --metadata-label-text-color: var(--elegy-parameter);
  --table-header-background: var(--background-primary-alt);
  --table-header-color: var(--text-normal);
  --table-row-background-hover: var(--background-modifier-hover);
  --bases-table-header-background: var(--table-header-background);
  --bases-table-header-color: var(--table-header-color);

  /* Graph and Canvas */
  --graph-node: var(--color-cyan);
  --graph-node-tag: var(--elegy-mint);
  --graph-node-attachment: var(--color-purple);
  --graph-node-focused: var(--text-accent);
  --graph-line: var(--color-base-40);
  --canvas-dot-pattern: var(--color-base-35);

  /* Fenced code in the editor and Reading view */
  --code-function: var(--color-cyan);
  --code-keyword: var(--color-pink);
  --code-string: var(--color-green);
  --code-value: var(--color-orange);
  --code-tag: var(--elegy-constant);
  --code-important: var(--color-yellow);
}

.markdown-rendered :not(pre) > code,
.cm-s-obsidian span.cm-inline-code {
  --code-normal: var(--color-green);
}

.markdown-rendered pre :is(.token.class-name, .token.builtin),
.cm-s-obsidian .HyperMD-codeblock .cm-type {
  color: var(--color-purple);
}

.markdown-rendered pre .token.parameter {
  color: var(--elegy-parameter);
  font-style: italic;
}

.markdown-rendered pre .token.boolean,
.cm-s-obsidian .HyperMD-codeblock .cm-atom {
  color: var(--elegy-constant);
}
]]

local theme = table.concat({
    "/* Elegy · Generated by make obsidian from the Day and Night palettes. */",
    palette("light", dofile(runtime .. "day.lua")),
    palette("dark", dofile(runtime .. "palette.lua")),
    shared,
}, "\n\n")

local json = assert(files.read(vim.env.ELEGY_ROOT .. "/obsidian/manifest.json"))
local manifest = vim.json.decode(json)
assert(manifest.name == "Elegy", "Obsidian theme name must match the installation folder")
assert(type(manifest.author) == "string" and manifest.author:find("%S"), "missing Obsidian theme author")
for _, key in ipairs({ "version", "minAppVersion" }) do
    assert(type(manifest[key]) == "string" and manifest[key]:match("^%d+%.%d+%.%d+$"), "invalid Obsidian " .. key)
end

files.generate("obsidian", { ["theme.css"] = theme })
print("elegy: Obsidian manifest and both palettes checked")
