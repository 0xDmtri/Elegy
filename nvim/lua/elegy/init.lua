local config = require("elegy.config")

local M = {}

---@param opts? elegy.Config
function M.setup(opts)
    config.setup(opts)
end

--- Which of the two palettes is in use: Day while 'background' is light,
--- Night otherwise.
---@return elegy.Variant
function M.variant()
    return vim.o.background == "light" and "day" or "night"
end

--- The palette as the theme uses it: a fresh copy with `on_colors` applied.
---@param variant? elegy.Variant the one in use when left out
---@return elegy.Palette
function M.palette(variant)
    variant = variant or M.variant()
    local palette = vim.deepcopy(require(variant == "day" and "elegy.day" or "elegy.palette"))
    if config.options.on_colors then
        config.options.on_colors(palette, variant)
    end
    return palette
end

--- Every highlight group of the theme, without applying it.
---@return table<string, vim.api.keyset.highlight> highlights, elegy.Palette palette, elegy.Resolved options
function M.highlights()
    local variant = M.variant()
    local palette = M.palette(variant)
    local resolved = config.resolve()
    local hl = require("elegy.groups").build(palette, resolved)

    if config.options.on_highlights then
        config.options.on_highlights(hl, palette, variant)
    end

    for name, spec in pairs(hl) do
        if type(spec) == "string" then
            spec = { link = spec }
            hl[name] = spec
        end
        if resolved.no_italics and spec.italic then
            spec.italic = false
        end
    end

    return hl, palette, resolved
end

-- transparent.nvim can restore its flag after an early colorscheme load.
-- Wait for its first clear without forcing the plugin to load. Reapply outside
-- the current event so ColorScheme listeners (including lualine) run too.
local function watch_transparency()
    local group = vim.api.nvim_create_augroup("ElegyTransparency", { clear = true })
    if config.options.transparent ~= "auto" or vim.g.transparent_enabled ~= nil then
        return
    end
    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "TransparentClear",
        once = true,
        callback = vim.schedule_wrap(function()
            if
                vim.g.colors_name == "elegy"
                and config.options.transparent == "auto"
                and vim.g.transparent_enabled == true
            then
                vim.cmd.colorscheme("elegy")
            end
        end),
    })
end

--- Apply the colorscheme. `:colorscheme elegy` calls this.
---
--- 'background' picks the palette and is left as it is. Neovim runs the
--- colorscheme again whenever that option changes, so `:set background=light`
--- and `:set background=dark` switch between Day and Night, as does a terminal
--- that reports its appearance.
function M.load()
    if vim.g.colors_name then
        vim.cmd("highlight clear")
    end
    vim.o.termguicolors = true
    vim.g.colors_name = "elegy"
    watch_transparency()

    local hl, palette = M.highlights()
    for name, spec in pairs(hl) do
        vim.api.nvim_set_hl(0, name, spec)
    end

    if config.options.terminal_colors then
        for index, color in ipairs(require("elegy.groups.terminal")(palette)) do
            vim.g["terminal_color_" .. (index - 1)] = color
        end
    end
end

return M
