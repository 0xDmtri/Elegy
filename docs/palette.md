# Elegy Night · graphite after dark

[Day palette](day.md) · [Compare Day and Night](preview.html)

Use the [GTA Base car](references.md) as the color reference. Keep the exact pearl roof for identifiers. Put the door magenta on control flow, the cyan lamps on calls and the lime bumper marks on strings. Warm, near-black intake trim and a little blue from the shadow under the splitter replace the studio background. A–D are supporting views; E–H are the [matching wrap in different light](references.md#same-wrap-in-different-light).

## Editor

| Key | Hex | Use | Source |
| --- | --- | --- | --- |
| `bg_base` | `#171620` | Normal, signs, gutter | Intake darkened toward splitter shadow |
| `bg_dim` | `#111119` | Inactive pane or recessed sidebar | Deepest shadow inside wheel |
| `bg_surface` | `#1e1d28` | Statusline, tabs, context | Lower intake with front wheel violet |
| `bg_float` | `#23222e` | Completion menu, docs, floats | Front wheel in shade |
| `bg_cursorline` | `#252432` | Current row | Front wheel with a little side glass |
| `bg_selection` | `#3f3755` | Visual and selected menu row | Violet valance over graphite |
| `border` | `#524d66` | Float outlines and splits, not text | Side glass with a violet cast |
| `fg` | `#eae6eb` | Normal text, local variables, selected labels | Pearl roof, exact sample |
| `fg_dim` | `#c5c3cf` | Secondary labels, inactive text | Silver wing |
| `fg_muted` | `#a0a0b4` | Metadata, inlay hints | Seat gray lifted toward wing silver |
| `linenr` | `#706e84` | Inactive gutter numbers and completion scrollbar | Bucket seat in shadow |
| `comment` | `#8e91a6` | Comments and documentation, italic | Bucket seat lifted toward pearl |

## Code

| Key | Hex | Use | Source |
| --- | --- | --- | --- |
| `keyword` | `#f181e6` | Declarations, control flow, imports, modifiers | Door magenta softened with pearl |
| `func` | `#76d5e6` | Function and method names, declarations and calls | Cyan lens and fender, lifted |
| `type` | `#bca6fc` | Types, traits, primitives, type parameters | Violet decal below CSI, lightened |
| `string` | `#95e990` | Strings, characters, paths | Bumper green, softened toward the cooler green in G and H |
| `number` | `#f7a77a` | Numbers, floats, numeric suffixes | E orange behind the wheel spokes mixed with H peach illustration |
| `constant` | `#f6bbdc` | Constants, booleans, enum variants including `Some` and `None` | Hood pink in pearl light |
| `macro` | `#ff91b8` | Macros, attributes, decorators | Red decal mixed with door pink |
| `lifetime` | `#64c7a1` | Lifetimes and labels | Deep mint inspired by the cyan fender and green bumper, darker than escapes |
| `param` | `#d1b7e4` | Parameters | 40% pearl roof, 30% wing, 30% mirror stripe |
| `field` | `#dcd5e3` | Fields and properties | Pearl with a trace of door violet |
| `namespace` | `#b4b5c9` | Modules and qualifiers | Silver wing shaded by side glass |
| `escape` | `#8ee8cb` | Escapes and format specifiers | Fender cyan mixed with lime |
| `operator` | `#bab6d1` | Operators, arrows and references | Wing reflecting mirror stripe |
| `punct` | `#9995ad` | Delimiters, brackets and separators | Seat gray in silver light |

Neovim uses italics for comments and parameters by default. Keywords stay upright. Primitive types and enum variants use bold. Semantic tokens should preserve the colors of calls, variants and macros. Avoid recoloring every mutable binding.

For a small mode badge, cursor or current search match use `bg_base` ink on `keyword`, `fg` or `warn` respectively. Keep bright accents off full-width bars.

## Signals and diffs

| Key | Hex | Use | Source |
| --- | --- | --- | --- |
| `error` | `#ff6472` | Error | Red side decal and D tail rings |
| `warn` | `#f4d568` | Warning | C and G yellow lamps warmed by D road light |
| `info` | `#71aeff` | Information | D underglow lifted toward the lens cyan |
| `hint` | `#9ec1ad` | Hint | Hood green cooled with seat gray |
| `bright_magenta` | `#d78ffb` | ANSI 13 and Markview accent 7 | Violet stripe near mirror |
| `git_add` | `#8bd77c` | Added line sign | Bumper green |
| `git_change` | `#758dff` | Changed line sign | Blue outer edge of E underglow, lifted toward the center |
| `git_delete` | `#f66475` | Deleted line sign | Red side decal and D rear lamp |
| `diff_add_bg` | `#192822` | Added row | Bumper green on intake black |
| `diff_change_bg` | `#20243c` | Changed row | D underglow on intake black |
| `diff_delete_bg` | `#331d29` | Removed row | D rear lamp on intake black |
| `diff_text_bg` | `#2f3359` | Changed fragment only | Brighter center of D underglow |

Pair severity color with a sign or label and underline, not a recolored token. Keep diff text readable over the tint. Use `fg` on selections and changed fragments where possible, particularly for comments. Reuse these colors for plugin UI and terminal slots rather than introducing another palette.

## Terminal and multiplexer

Ghostty and Neovim’s `:terminal` use the same 16 ANSI slots. The two rows are alternatives for the same color families, not a brightness scale. Slot 0 is dark ink for light backgrounds; slot 8 is the readable gray for suggestions.

| ANSI | Black | Red | Green | Yellow | Blue | Magenta | Cyan | White |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0–7 | `bg_surface` | `error` | `git_add` | `warn` | `git_change` | `keyword` | `func` | `fg_dim` |
| 8–15 | `comment` | `macro` | `string` | `number` | `info` | `bright_magenta` | `escape` | `fg` |

Ghostty uses `fg` on `bg_base`, reverses that pair for the cursor and uses `fg` on `bg_selection` for selections. Like Neovim, it shows regular search hits on a 30% `warn` tint over `bg_base` and the focused hit in `bg_base` on `warn`. A `border` divider and a `bg_dim` overlay distinguish splits without changing the configured opacity.

In tmux the magenta session badge and cyan active window echo the editor’s mode badge and calls. A yellow prefix indicator means the next key goes to tmux. Pane contents inherit the terminal background, including transparency. Both themes stand alone: the Lua palette is a development reference, not a runtime dependency.

## Contrast

WCAG relative luminance in linear sRGB, `(lighter + 0.05) / (darker + 0.05)`, rounded to two decimals. Ratios refer to the opaque theme; with transparency, the terminal determines contrast.

| Ink | Base | Float | Cursor line | Selection |
| --- | ---: | ---: | ---: | ---: |
| Normal | 14.52 | 12.70 | 12.36 | 9.01 |
| Secondary | 10.31 | 9.02 | 8.77 | 6.40 |
| Comment | 5.76 | 5.04 | 4.90 | 3.57 |
| Punctuation | 6.19 | 5.42 | 5.27 | 3.84 |
| Error (lowest diagnostic) | 6.24 | 5.46 | 5.31 | 3.87 |

ANSI slots 1–15 reach at least 5.76:1 on the opaque terminal background. Ghostty search text reaches 6.55:1 on regular matches and 12.43:1 on the current match.

Normal text exceeds AA (4.5:1) on every editor and diff surface. Comments clear AA on the base, cursor line and floats. Inactive gutter numbers are deliberately quieter at 3.63:1 on the base; don’t reuse them for prose.
