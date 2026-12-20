# Elegy Day · pearl in daylight

[Night palette](palette.md) · [Compare Day and Night](preview.html)

Day uses [the same car](references.md) as [Night](palette.md). The canvas is the bright pearl roof from view A, not the white studio backdrop. The cooler roof sample from the primary image sits under the status bars; the front wheel is the ink. The door, lights and bumper keep their jobs, but on pearl they need deeper colors, not brighter ones. The photo samples are anchors; only the rows marked **exact** are unmodified samples.

## Surfaces and ink

| Key | Hex | Use | Source |
| --- | --- | --- | --- |
| `bg_base` | `#f6f3f5` | Paper, gutter and terminal | A · pearl roof, **exact** |
| `bg_dim` | `#e5e3ed` | Recessed panels | Wing silver on pearl |
| `bg_surface` | `#eae6eb` | Tabs, status and context | Primary · pearl roof, **exact** |
| `bg_float` | `#fcf9fb` | Menu and float | Lifted roof highlight |
| `bg_cursorline` | `#ece8f5` | Active line and current tmux window | Lilac vinyl reflected on pearl |
| `bg_selection` | `#e0d4f6` | Selected text and completion | Darker wash of mirror violet |
| `border` | `#a69cb3` | Splits, outlines, whitespace | Wing in violet shade |
| `fg` | `#312f3a` | Normal text, names, selected text | Primary · front wheel, **exact** |
| `fg_dim` | `#454755` | Secondary text, ANSI white | Primary · side glass, **exact** |
| `fg_muted` | `#5d5b6f` | Inlays, metadata, inactive windows | Seat in glass shadow |
| `linenr` | `#817e91` | Inactive gutter numbers and completion scrollbar | Seat lifted toward wing silver |
| `comment` | `#666476` | Italic comments, suggestions, tmux menu and popup titles | Seat with a little wheel violet |

## Code

| Key | Hex | Use | Source |
| --- | --- | --- | --- |
| `keyword` | `#a31388` | Control flow, declarations and badges | Door magenta shaded toward B tentacle |
| `func` | `#006278` | Calls and methods | Cyan grille and lens in deep shade |
| `type` | `#6240ad` | Traits and types | Violet below CSI with A lilac vinyl |
| `string` | `#256620` | Strings, characters and paths | Lime bumper in F shade, warmed by H hood |
| `number` | `#9d4518` | Numbers and suffixes | E orange behind spokes with H peach |
| `constant` | `#84365e` | Constants, booleans and variants | Hood pink in D rear lamp shade |
| `macro` | `#ac2857` | Macros and decorators | Red decal mixed with B tentacle |
| `lifetime` | `#004935` | Lifetimes and labels | Night’s deep mint darkened for the pearl background |
| `param` | `#704e93` | Parameters | 40% side glass, 30% lower valance, 30% mirror stripe |
| `field` | `#403748` | Fields | Wheel with a trace of hood pink |
| `namespace` | `#545570` | Modules | Seat with splitter shadow |
| `escape` | `#00685b` | Escapes and formatting | Fender cyan with F green |
| `operator` | `#514b68` | Operators and references | Side glass with valance purple |
| `punct` | `#68637c` | Delimiters | Bucket seat and valance |

## Signals and diffs

| Key | Hex | Use | Source |
| --- | --- | --- | --- |
| `error` | `#bb1831` | Errors and bell | Red decal deepened with tail red |
| `warn` | `#7d5700` | Warnings, prefix and active search | C and G yellow lamps in bronze shade |
| `info` | `#165ca0` | Information | Blue underglow mixed with lens cyan |
| `hint` | `#42645d` | Hints | Hood green cooled with glass gray |
| `bright_magenta` | `#853b99` | ANSI 13 and Markview accent 7 | Mirror stripe in violet shade |
| `git_add` | `#146735` | Added lines | F bumper shadow with fender cyan |
| `git_change` | `#394eb0` | Changed lines | D and E underglow on graphite |
| `git_delete` | `#b3283c` | Deleted lines | Side decal in wheel shade |
| `diff_add_bg` | `#e0f1e1` | Added row | Bumper tint on pearl |
| `diff_change_bg` | `#e5e9fc` | Changed row | Underglow tint on pearl |
| `diff_delete_bg` | `#f9e5e9` | Removed row | Rear light tint on pearl |
| `diff_text_bg` | `#c9d3fa` | Changed fragment | Stronger blue from E outer spill |

## Contrast

Ratios use WCAG relative luminance, rounded to two decimals, at full opacity. Even the quietest syntax ink, punctuation, reaches 4.64:1 on the status surface and 4.75:1 or better on the three diff row tints. Gutter numbers are deliberately quieter at 3.58:1 on the base. Use an opaque editor or a light terminal behind transparent Day.

| Ink | Base | Surface | Float | Cursor line | Selection |
| --- | ---: | ---: | ---: | ---: | ---: |
| Normal | 11.92 | 10.65 | 12.56 | 10.90 | 9.33 |
| Secondary | 8.34 | 7.45 | 8.79 | 7.63 | 6.53 |
| Comment | 5.22 | 4.66 | 5.50 | 4.78 | 4.09 |
| Warning | 5.89 | 5.26 | 6.21 | 5.39 | 4.61 |

## Across apps

Keep [Night’s ANSI role order](palette.md#terminal-and-multiplexer) in Ghostty and Neovim. In Day, slot 0 is pale ink for dark swatches, slots 7 and 15 are dark text and slot 8 is the suggestion gray. Use `fg` on `bg_selection`, reverse `fg` and `bg_base` for the cursor, and use pearl ink on `warn` for the active search hit. Keep tmux panes unpainted. Only the session badge and small mode labels get solid accent fills. Pair diagnostics with labeled signs and use dark `fg` on visual selections and changed fragments.
