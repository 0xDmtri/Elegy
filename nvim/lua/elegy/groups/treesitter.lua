-- Treesitter captures: `:help treesitter-highlight-groups`, plus the captures
-- nvim-treesitter's queries use. A capture without a group here falls back to
-- its parent: `@keyword.import.rust` -> `@keyword.import` -> `@keyword`.

local blend = require("elegy.util").blend

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    local it = o.italics

    return {
        -- Identifiers
        ["@variable"] = { fg = c.fg },
        ["@variable.builtin"] = { fg = c.keyword, italic = it.keywords }, -- self, this
        ["@variable.parameter"] = { fg = c.param, italic = it.parameters },
        ["@variable.parameter.builtin"] = "@variable.parameter",
        ["@variable.member"] = { fg = c.field },
        ["@property"] = { fg = c.field },
        ["@constant"] = "Constant",
        ["@constant.builtin"] = "Constant",
        ["@constant.enum"] = { fg = c.constant, bold = true },
        ["@constant.macro"] = "Macro",
        ["@module"] = { fg = c.namespace },
        ["@module.builtin"] = { fg = c.namespace },
        ["@label"] = "Label",

        -- Literals
        ["@string"] = "String",
        ["@string.documentation"] = { fg = c.comment, italic = it.comments },
        ["@string.regexp"] = { fg = c.escape },
        ["@string.escape"] = { fg = c.escape },
        ["@string.special"] = { fg = c.escape },
        ["@string.special.symbol"] = { fg = c.constant },
        ["@string.special.path"] = { fg = c.string },
        ["@string.special.url"] = { fg = c.info, underline = true },
        ["@character"] = "Character",
        ["@character.special"] = "SpecialChar",
        ["@boolean"] = "Boolean",
        ["@number"] = "Number",
        ["@number.float"] = "Number",

        -- Types
        ["@type"] = "Type",
        ["@type.builtin"] = { fg = c.type, bold = true },
        ["@type.definition"] = "Type",
        ["@attribute"] = { fg = c.macro },
        ["@attribute.builtin"] = { fg = c.macro },

        -- Functions
        ["@function"] = "Function",
        ["@function.builtin"] = "Function",
        ["@function.call"] = "Function",
        ["@function.macro"] = "Macro",
        ["@function.method"] = "Function",
        ["@function.method.call"] = "Function",
        ["@constructor"] = { fg = c.type },
        ["@operator"] = "Operator",

        -- Keywords
        ["@keyword"] = "Keyword",
        ["@keyword.coroutine"] = "Keyword",
        ["@keyword.function"] = "Keyword",
        ["@keyword.operator"] = "Keyword",
        ["@keyword.import"] = "Keyword",
        ["@keyword.type"] = "Keyword",
        ["@keyword.modifier"] = "Keyword",
        ["@keyword.repeat"] = "Keyword",
        ["@keyword.return"] = "Keyword",
        ["@keyword.debug"] = "Keyword",
        ["@keyword.exception"] = "Keyword",
        ["@keyword.conditional"] = "Keyword",
        ["@keyword.conditional.ternary"] = "Operator",
        ["@keyword.directive"] = "PreProc",
        ["@keyword.directive.define"] = "PreProc",

        -- Punctuation
        ["@punctuation"] = "Delimiter",
        ["@punctuation.delimiter"] = "Delimiter",
        ["@punctuation.bracket"] = "Delimiter",
        ["@punctuation.special"] = { fg = c.escape }, -- interpolation: `${`, `{}`

        -- Comments
        ["@comment"] = "Comment",
        ["@comment.documentation"] = "Comment",
        ["@comment.error"] = { fg = c.error, bold = true },
        ["@comment.warning"] = { fg = c.warn, bold = true },
        ["@comment.todo"] = { fg = c.info, bold = true },
        ["@comment.note"] = { fg = c.hint, bold = true },

        -- Markup
        ["@markup"] = { fg = c.fg },
        ["@markup.strong"] = { bold = true },
        ["@markup.italic"] = { italic = true },
        ["@markup.strikethrough"] = { strikethrough = true },
        ["@markup.underline"] = { underline = true },
        ["@markup.heading"] = "Title",
        ["@markup.heading.1"] = { fg = c.keyword, bold = true },
        ["@markup.heading.2"] = { fg = c.func, bold = true },
        ["@markup.heading.3"] = { fg = c.type, bold = true },
        ["@markup.heading.4"] = { fg = c.string, bold = true },
        ["@markup.heading.5"] = { fg = c.number, bold = true },
        ["@markup.heading.6"] = { fg = c.constant, bold = true },
        ["@markup.quote"] = { fg = c.fg_dim, italic = it.comments },
        ["@markup.math"] = { fg = c.number },
        ["@markup.link"] = { fg = c.func },
        ["@markup.link.label"] = { fg = c.func },
        ["@markup.link.url"] = { fg = c.info, underline = true },
        ["@markup.raw"] = { fg = c.string },
        ["@markup.raw.block"] = { fg = c.fg },
        ["@markup.list"] = { fg = c.operator },
        ["@markup.list.checked"] = { fg = c.git_add },
        ["@markup.list.unchecked"] = { fg = c.fg_muted },

        -- Diff
        ["@diff.plus"] = "Added",
        ["@diff.minus"] = "Removed",
        ["@diff.delta"] = "Changed",

        -- Tags (HTML, JSX, XML)
        ["@tag"] = "Tag",
        ["@tag.builtin"] = "Tag",
        ["@tag.attribute"] = { fg = c.field },
        ["@tag.delimiter"] = "Delimiter",

        -- Language specifics
        ["@constructor.lua"] = "Delimiter", -- the braces of a table
        ["@constant.builtin.rust"] = "@constant.enum", -- Some, None, Ok, Err
        ["@type.trait.rust"] = { fg = blend(c.func, c.type, 0.28) },
        ["@lifetime.rust"] = "@label",
        ["@variable.parameter.typed.rust"] = { nocombine = true },
        ["@punctuation.special.rust"] = "@punctuation.bracket", -- `#` and `#!` on attributes
        ["@markup.heading.1.delimiter.vimdoc"] = { fg = c.border },
        ["@markup.heading.2.delimiter.vimdoc"] = { fg = c.border },
    }
end
