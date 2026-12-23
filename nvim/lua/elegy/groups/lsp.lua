-- LSP: document highlights, inlay hints, code lens and semantic tokens
-- (`:help lsp-semantic-highlight`). Semantic tokens draw over treesitter. They
-- refine it here and never replace it wholesale: a type left empty (`{}`)
-- hands that token back to treesitter.

local blend = require("elegy.util").blend

---@param c elegy.Palette
---@param o elegy.Resolved
return function(c, o)
    return {
        -- Keep the token's ink and diagnostic underline. A write also stands
        -- out by weight when a reader can't distinguish the two tints.
        LspReferenceText = { bg = blend(c.type, c.bg_base, 0.09) },
        LspReferenceRead = { bg = blend(c.func, c.bg_base, 0.15) },
        LspReferenceWrite = { bg = blend(c.keyword, c.bg_base, 0.15), bold = true },
        LspReferenceTarget = { bg = c.bg_selection },

        LspSignatureActiveParameter = { fg = c.fg, bg = c.bg_selection, bold = true },
        LspInlayHint = { fg = c.fg_muted, bg = c.bg_surface },
        LspCodeLens = { fg = c.fg_muted, italic = o.italics.comments },
        LspCodeLensSeparator = { fg = c.border },
        LspInfoBorder = "FloatBorder",

        -- Standard token types
        ["@lsp.type.namespace"] = "@module",
        ["@lsp.type.type"] = "@type",
        ["@lsp.type.class"] = "@type",
        ["@lsp.type.enum"] = "@type",
        ["@lsp.type.interface"] = "@type",
        ["@lsp.type.struct"] = "@type",
        ["@lsp.type.typeParameter"] = "@type",
        ["@lsp.type.parameter"] = "@variable.parameter",
        ["@lsp.type.variable"] = {}, -- treesitter tells variables apart better
        ["@lsp.type.property"] = "@property",
        ["@lsp.type.enumMember"] = "@constant.enum",
        ["@lsp.type.event"] = "@type",
        ["@lsp.type.function"] = "@function",
        ["@lsp.type.method"] = "@function.method",
        ["@lsp.type.macro"] = "@function.macro",
        ["@lsp.type.keyword"] = "@keyword",
        ["@lsp.type.modifier"] = "@keyword.modifier",
        ["@lsp.type.comment"] = {}, -- keep treesitter's doc comments and todo tags
        ["@lsp.type.string"] = "@string",
        ["@lsp.type.number"] = "@number",
        ["@lsp.type.regexp"] = "@string.regexp",
        ["@lsp.type.operator"] = "@operator",
        ["@lsp.type.decorator"] = "@attribute",

        -- rust-analyzer token types
        ["@lsp.type.boolean"] = "@boolean",
        ["@lsp.type.character"] = "@character",
        ["@lsp.type.builtinType"] = "@type.builtin",
        ["@lsp.type.typeAlias"] = "@type",
        ["@lsp.type.union"] = "@type",
        ["@lsp.type.selfKeyword"] = "@variable.builtin",
        ["@lsp.type.selfTypeKeyword"] = "@type",
        ["@lsp.type.lifetime"] = "@label",
        ["@lsp.type.label"] = "@label",
        ["@lsp.type.const"] = "@constant",
        ["@lsp.type.constParameter"] = "@constant",
        ["@lsp.type.static"] = "@constant",
        ["@lsp.type.escapeSequence"] = "@string.escape",
        ["@lsp.type.invalidEscapeSequence"] = { undercurl = true, sp = c.error },
        ["@lsp.type.formatSpecifier"] = "@string.escape",
        ["@lsp.type.attribute"] = "@attribute",
        ["@lsp.type.attributeBracket"] = "@punctuation.bracket",
        ["@lsp.type.builtinAttribute"] = "@attribute.builtin",
        ["@lsp.type.interface.rust"] = "@type.trait.rust",
        ["@lsp.type.derive"] = "@type.trait.rust",
        ["@lsp.type.deriveHelper"] = "@attribute",
        ["@lsp.type.procMacro"] = "@function.macro",
        ["@lsp.type.macroBang"] = "@function.macro",
        ["@lsp.type.toolModule"] = "@module",
        ["@lsp.type.generic"] = {},
        ["@lsp.type.unresolvedReference"] = { undercurl = true, sp = c.error },
        ["@lsp.type.punctuation"] = "@punctuation",
        ["@lsp.type.angle"] = "@punctuation.bracket",
        ["@lsp.type.brace"] = "@punctuation.bracket",
        ["@lsp.type.bracket"] = "@punctuation.bracket",
        ["@lsp.type.parenthesis"] = "@punctuation.bracket",
        ["@lsp.type.colon"] = "@punctuation.delimiter",
        ["@lsp.type.comma"] = "@punctuation.delimiter",
        ["@lsp.type.dot"] = "@punctuation.delimiter",
        ["@lsp.type.semicolon"] = "@punctuation.delimiter",
        ["@lsp.type.arithmetic"] = "@operator",
        ["@lsp.type.bitwise"] = "@operator",
        ["@lsp.type.comparison"] = "@operator",
        ["@lsp.type.logical"] = "@operator",
        ["@lsp.type.negation"] = "@operator",

        -- Modifiers, on any token type. Mutable bindings are deliberately left
        -- alone: marking every `mut` use is noise.
        ["@lsp.mod.deprecated"] = { strikethrough = true },

        -- Type and modifier together
        ["@lsp.typemod.variable.callable"] = "@function",
        ["@lsp.typemod.variable.constant"] = "@constant",
        ["@lsp.typemod.variable.static"] = "@constant",
        ["@lsp.typemod.variable.defaultLibrary"] = "@module.builtin", -- vim, string, console
        ["@lsp.typemod.variable.readonly"] = { fg = blend(c.constant, c.fg, 0.5) },
        ["@lsp.typemod.function.async"] = { italic = o.italics.async },
        ["@lsp.typemod.method.async"] = "@lsp.typemod.function.async",
        ["@lsp.typemod.operator.controlFlow"] = "@keyword", -- Rust's `?`

        -- Async trait methods keep both the tint and the italics.
        ["@lsp.typemod.method.trait.rust"] = { fg = blend(c.type, c.func, 0.28) },
        ["@lsp.typemod.function.trait.rust"] = "@lsp.typemod.method.trait.rust",
    }
end
