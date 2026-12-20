local M = {}

---@class elegy.Italics
---@field comments? boolean
---@field parameters? boolean
---@field keywords? boolean
---@field async? boolean

---@alias elegy.Variant "night"|"day"

---@class elegy.Config
--- Drop the editor, float and statusline backgrounds so the terminal shows
--- through. "auto" follows transparent.nvim (`vim.g.transparent_enabled`).
---@field transparent? boolean|"auto"
--- `false` removes italics everywhere. A table picks them per syntax category.
---@field italics? boolean|elegy.Italics
--- Give windows that aren't the current one the darker `bg_dim` background.
---@field dim_inactive? boolean
--- Set `vim.g.terminal_color_0` .. `vim.g.terminal_color_15`.
---@field terminal_colors? boolean
--- Change palette colours before any highlight group is built. It is called
--- with the palette in use and its name: "night", or "day" while 'background'
--- is light.
---@field on_colors? fun(palette: elegy.Palette, variant: elegy.Variant)
--- Change, add or remove highlight groups after they are built. `hl` maps a
--- group name to an `nvim_set_hl()` definition, or to a group name to link to.
---@field on_highlights? fun(hl: table<string, vim.api.keyset.highlight|string>, palette: elegy.Palette, variant: elegy.Variant)

---@type elegy.Config
M.defaults = {
    transparent = "auto",
    italics = {
        comments = true,
        parameters = true,
        keywords = false,
        async = true,
    },
    dim_inactive = false,
    terminal_colors = true,
    on_colors = nil,
    on_highlights = nil,
}

---@type elegy.Config
M.options = vim.deepcopy(M.defaults)

---@param opts? elegy.Config
function M.setup(opts)
    vim.validate("opts", opts, "table", true)
    opts = opts or {}
    vim.validate("transparent", opts.transparent, function(v)
        return v == nil or type(v) == "boolean" or v == "auto"
    end, 'boolean or "auto"')
    vim.validate("italics", opts.italics, { "boolean", "table" }, true)
    if type(opts.italics) == "table" then
        for category, value in pairs(opts.italics) do
            if M.defaults.italics[category] == nil then
                error(("elegy: unknown italics category %q"):format(tostring(category)), 2)
            end
            vim.validate("italics." .. category, value, "boolean")
        end
    end
    vim.validate("dim_inactive", opts.dim_inactive, "boolean", true)
    vim.validate("terminal_colors", opts.terminal_colors, "boolean", true)
    vim.validate("on_colors", opts.on_colors, "function", true)
    vim.validate("on_highlights", opts.on_highlights, "function", true)
    for key in pairs(opts) do
        if M.defaults[key] == nil and key ~= "on_colors" and key ~= "on_highlights" then
            error(("elegy: unknown option %q"):format(key), 2)
        end
    end
    M.options = vim.tbl_deep_extend("force", vim.deepcopy(M.defaults), opts)
end

--- The options as the highlight groups use them, every choice settled.
---@class elegy.Resolved
---@field transparent boolean
---@field dim_inactive boolean
---@field italics elegy.Italics every category present
---@field no_italics boolean strip italics from every group

---@return elegy.Resolved
function M.resolve()
    local o = M.options

    local transparent = o.transparent
    if transparent == "auto" then
        transparent = vim.g.transparent_enabled == true
    end

    local italics = vim.deepcopy(M.defaults.italics)
    if type(o.italics) == "table" then
        italics = vim.tbl_extend("force", italics, o.italics)
    elseif o.italics == false then
        for category in pairs(italics) do
            italics[category] = false
        end
    end

    return {
        transparent = transparent == true,
        dim_inactive = o.dim_inactive == true,
        italics = italics,
        no_italics = o.italics == false,
    }
end

return M
