# Elegy

Two palettes for **[Ghostty](#ghostty), [tmux](#tmux), [Codex](#codex),
[Obsidian](#obsidian), [Slack](#slack) and [Neovim](#neovim)**,
inspired by [Yago’s ’90 Elegy](docs/references.md) in GTA VI. Night puts
pearl lettering on graphite. Day uses the pearl roof as paper and the front
wheel as ink. The door magenta, lamp cyan and bumper green keep their roles.

| [Day](docs/day.md) | [Night](docs/palette.md) |
| --- | --- |
| ![Day terminal and tmux](docs/screenshots/day-terminal.png) | ![Night terminal and tmux](docs/screenshots/terminal.png) |

Each theme works independently. [lazy.nvim](#install) can install Elegy
directly from GitHub. [Codex desktop](#desktop-app) and [Slack](#slack) each
have one-line imports for Day and Night.
For Ghostty, tmux, the Codex CLI, Obsidian or the [offline preview](docs/preview.html),
clone the repository and run the shell commands from its root.

```sh
git clone https://github.com/0xDmtri/Elegy.git
cd Elegy
```

## Ghostty

Copy [Day](ghostty/Elegy%20Day) and [Night](ghostty/Elegy) from the repo root:

```sh
themes="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/themes"
mkdir -p "$themes"
cp 'ghostty/Elegy Day' ghostty/Elegy "$themes/"
```

To follow the system appearance, set this in the Ghostty config and reload:

```ini
theme = light:Elegy Day,dark:Elegy
```

For one fixed palette, use `theme = Elegy Day` or `theme = Elegy` instead.
Ghostty also accepts absolute paths in place of theme names if you prefer
to follow the checkout without copying files.

The theme sets colors for the 16 ANSI slots, cursor, selection, search and
splits. On GTK with `window-theme = ghostty`, the title bar matches the
status line. Your font, opacity, blur, keybindings and `palette-generate`
setting stay yours. Explicit colors in the main config override the theme.
Tested with Ghostty 1.4.1.

## tmux

![tmux status line with prefix active and with a zoomed pane](docs/screenshots/tmux.png)

The session badge turns gold after the prefix key. The current window is
cyan and `Z` marks a zoomed pane. A red `SYNC` warns when typing goes to
multiple panes. A cyan `COPY` marks copy mode. Both stay visible when zoomed.
The hostname takes up to 20 columns and hides below 80 columns.
Borders, copy mode, messages, menus and popups use the same palette without
painting over the terminal background in panes.

Copy both themes into the tmux configuration directory.

```sh
mkdir -p "$HOME/.config/tmux/themes"
cp tmux/elegy.conf tmux/elegy-day.conf "$HOME/.config/tmux/themes/"
```

In `tmux.conf`, load [Day](tmux/elegy-day.conf) or [Night](tmux/elegy.conf)
after other status or plugin settings.

```tmux
source-file ~/.config/tmux/themes/elegy-day.conf
```

For Night, use `elegy.conf` instead. To switch in a running session, use
`source-file` at the tmux command prompt (prefix then `:`).

To preview Day before installing, run this from the repository root outside tmux.

```sh
tmux -L "elegy-preview-$$" -f "$PWD/tmux/elegy-day.conf" new-session -s preview
```

Exit the preview shell to close it. Neither file installs hooks or binds keys.
For automatic switching on tmux 3.8a, keep a starting theme above and add
these optional hooks **in place of** any other theme loaders:

```tmux
set-hook -g client-light-theme 'source-file ~/.config/tmux/themes/elegy-day.conf'
set-hook -g client-dark-theme  'source-file ~/.config/tmux/themes/elegy.conf'
```

These need a terminal that reports appearance changes. Styles are global to
the server, so if clients disagree the last event wins.

## Codex

### Desktop app

1. Copy the full line from **[Day](codex/elegy-day.txt)** for light mode or
   **[Night](codex/elegy-night.txt)** for dark mode.
2. In [Settings → Appearance](https://learn.chatgpt.com/docs/reference/settings#appearance),
   select the matching mode. Click **Import** beside **Theme** and paste the line.
3. To follow your device, import both modes separately and choose **System**.

Elegy sets the interface and diff colors. Both imports select Codex’s built-in
syntax highlighting (`"codeThemeId":"codex"`), default fonts and opaque windows.
The [CLI themes](#cli) include Elegy’s own syntax colors.

<details>
<summary>Set the colors manually to keep your current fonts and syntax theme</summary>

| Interface color | Day | Night |
| --- | --- | --- |
| Accent | `#a31388` | `#f181e6` |
| Background | `#f6f3f5` | `#171620` |
| Foreground | `#312f3a` | `#eae6eb` |
| Added lines | `#146735` | `#8bd77c` |
| Removed lines | `#b3283c` | `#f66475` |
| Skill | `#006278` | `#76d5e6` |

</details>

### CLI

| Codex CLI · Day | Codex CLI · Night |
| --- | --- |
| ![Day diff in the Codex theme picker](docs/screenshots/day-codex.png) | ![Night diff in the Codex theme picker](docs/screenshots/codex.png) |

Copy both TextMate themes from the repository root.

```sh
themes="${CODEX_HOME:-$HOME/.codex}/themes"
mkdir -p "$themes"
cp codex/elegy-day.tmTheme codex/elegy-night.tmTheme "$themes/"
```

In [Codex CLI](https://learn.chatgpt.com/docs/cli-customization#syntax-highlighting-and-themes),
run `/theme`, type `elegy` and select `elegy-day` or `elegy-night` to match
your terminal background. The CLI themes cover Markdown, code blocks and
file diffs, including deep mint for Rust lifetimes and labels. The previews
show the picker’s sample diff in Codex CLI 0.178.0 with Elegy terminal colors.

## Obsidian

| Day | Night |
| --- | --- |
| ![Shift points note in Day](docs/screenshots/day-obsidian.png) | ![Shift points note in Night](docs/screenshots/obsidian.png) |

*Reading view mockups of [Shift points](samples/Shift%20points.md), rendered
with Obsidian 1.15.1’s stylesheet and Elegy.*

One theme covers both appearances in Obsidian 1.13 or newer. Note links
use lamp cyan, tags use deep mint, and headings follow the same colors as
Markdown in Neovim. The theme keeps your fonts and accent color setting.

1. Create `.obsidian/themes/Elegy/` inside your vault. If you changed the
   vault’s configuration folder, use that folder in place of `.obsidian`.
2. Copy [manifest.json](obsidian/manifest.json) and [theme.css](obsidian/theme.css)
   directly into that folder.
3. Restart Obsidian and select **Elegy** under **Settings → Appearance → Themes**.
   Set **Base color scheme** to **Light** for Day, **Dark** for Night or
   **Adapt to system** to follow your device.

## Slack

| [Day](slack/elegy-day.txt) | [Night](slack/elegy-night.txt) |
| --- | --- |
| ![Elegy Day Slack sidebar mockup](slack/elegy-day.svg) | ![Elegy Night Slack sidebar mockup](slack/elegy-night.svg) |

Lamp cyan marks the selected channel, bumper green shows who’s online and
door magenta marks mentions. Slack derives the sidebar and text shades
from your settings, so they may differ from these mockups.

**Day** · Light mode

```text
#f6f3f5,#006278,#256620,#a31388
```

**Night** · Dark mode

```text
#171620,#76d5e6,#95e990,#f181e6
```

1. Click your profile picture and open [Preferences → Appearance](https://slack.com/help/articles/205166337-Change-your-Slack-theme).
   Start with a light sidebar for Day or a dark one for Night.
2. Under **Custom theme → Import**, paste one line and click **Apply**.
3. Turn off **Window gradient** for flat colors. For Day, leave **Darker sidebars**
   off. Close Preferences and click **Save changes**.

Slack can keep the previous theme’s text brightness. If the top bar is
hard to read, pick a theme with matching brightness first, then import again.

## Neovim

| Rust · Day | Rust · Night |
| --- | --- |
| ![Rust with rust-analyzer in Day](docs/screenshots/day-rust.png) | ![Rust with rust-analyzer in Night](docs/screenshots/rust.png) |

Parameters use italic lavender. Primitive types such as `u64` and enum variants
such as `Ok` and `Err` use bold. With rust-analyzer, the parameter style follows
each name into the function body.

Rust trait names and derives use a cooler violet than structs and enums.
Compare `Drive` with `Car` in the first line of the previews. Semantic tokens
give trait methods a violet tint, italicize async function and method names,
and give `readonly` variables a soft pink tint.
Use `:Inspect` on a symbol to see its modifiers.

One colorscheme, two backgrounds. Use `:set background=light` for Day or
`:set background=dark` for Night. Neovim reloads Elegy when the option changes.
Neovim 0.13 can also follow a terminal that reports its appearance. For that
behavior, leave `background` unset in your config. Open a new `:terminal`
to pick up the new ANSI colors after a switch.

| Completion with blink.cmp | Lua | Solidity |
| --- | --- | --- |
| ![Completion with blink.cmp](docs/screenshots/blink.png) | ![Lua](docs/screenshots/lua.png) | ![Solidity](docs/screenshots/solidity.png) |

### Requirements

- Neovim 0.13, which it is built and tested on. It uses nothing newer than
  the 0.11 API, but hasn't been run on anything older than 0.13.
- A terminal with true colour, and undercurl for diagnostics

### Install

Add this to your [lazy.nvim](https://github.com/folke/lazy.nvim) plugins.
The Neovim runtime lives in [nvim/](nvim/), so the config adds that directory
to `runtimepath` before loading Elegy.

```lua
{
    "0xDmtri/Elegy",
    name = "elegy",
    lazy = false,
    priority = 1000,
    opts = {},
    config = function(plugin, opts)
        vim.opt.runtimepath:prepend(plugin.dir .. "/nvim")
        require("elegy").setup(opts)
        vim.cmd.colorscheme("elegy")
    end,
}
```

To start in Day, set `vim.o.background = "light"` before loading the colorscheme.
To try Elegy without a plugin manager, run this from the repository root.

```sh
nvim --clean --cmd 'lua vim.opt.runtimepath:prepend(vim.fn.getcwd() .. "/nvim")' -c 'colorscheme elegy'
```

`setup()` is only needed to change an option.

### Options

These are the defaults.

```lua
require("elegy").setup({
    -- Drop the editor, float and statusline backgrounds so the terminal shows
    -- through. true, false, or "auto" to follow transparent.nvim.
    transparent = "auto",

    -- false removes italics everywhere; a table picks them per category.
    italics = {
        comments = true,
        parameters = true,
        keywords = false,
        async = true, -- async function and method names
    },

    -- Give windows that aren't the current one a darker background.
    dim_inactive = false,

    -- Set the 16 colours of :terminal.
    terminal_colors = true,

    -- Change palette colours before the highlight groups are built.
    on_colors = nil, -- function(palette, variant) end

    -- Change, add or remove highlight groups after they are built.
    on_highlights = nil, -- function(hl, palette, variant) end
})
```

#### Overrides

`on_colors` gets the palette, a table of role names to `#rrggbb`. `on_highlights`
gets every group the theme is about to set and the same palette. A group is an
`nvim_set_hl()` definition, or the name of a group to link to; `nil` leaves a
group to Neovim. Both callbacks receive the current variant (`"day"` or
`"night"`) as their last argument. You can also query it with
`require("elegy").variant()`.

```lua
require("elegy").setup({
    on_colors = function(palette, variant)
        if variant == "day" then
            palette.comment = palette.fg_muted
        end
    end,
    on_highlights = function(hl, palette)
        hl.CursorLineNr = { fg = palette.keyword, bold = true }
        hl["@lsp.mod.mutable"] = { underline = true }
        hl.FloatTitle = "Title"
    end,
})
```

#### Transparency

With `transparent = true`, Normal, floats, the statusline and the tabline have
no background. The popup menu, the cursor line, selections, diffs and the
treesitter context keep theirs. Use a light terminal background for Day and
a dark one for Night. Terminal opacity affects contrast.

With [transparent.nvim](https://github.com/xiyaowong/transparent.nvim) nothing
needs configuring: `"auto"` follows `vim.g.transparent_enabled`, and
`:TransparentEnable`, `:TransparentDisable` and `:TransparentToggle` re-apply
the theme in the right mode.

#### lualine

The theme ships `lualine.themes.elegy`. `theme = "auto"` picks it up; so does
`theme = "elegy"`.

### Neovim coverage

- The editor UI, the classic syntax groups, every treesitter capture, and LSP
  semantic tokens, including the ones rust-analyzer adds
- LSP document highlights with cyan for reads and bold text on magenta for
  writes when the language server distinguishes them
- Snippets with a bold active field and dotted underlines for the other fields
- Diagnostics in signs, underlines, virtual text, virtual lines, floats,
  quickfix and location lists
- Git commit subjects, overflow and file status. In word diffs
  (`:set diffopt+=inline:word`), green marks additions and blue marks replacements
- The 16 terminal colours
- Plugins: blink.cmp, gitsigns, lualine, snacks.nvim (picker, explorer,
  dashboard, notifier, indent, input), which-key, neogit, diffview, markview,
  todo-comments, nvim-treesitter-context, crates.nvim, lazy.nvim, mason.nvim.
  fidget.nvim and harpoon draw with standard groups, which are themed.

## Development

```sh
make test         # palette parity, Neovim checks and lazy.nvim smoke tests
make test-ports   # native checks with Ghostty and tmux installed
make ghostty      # regenerate both Ghostty themes after a palette change
make codex        # regenerate Codex desktop imports and CLI themes
make obsidian     # regenerate the Obsidian stylesheet for both appearances
make slack        # regenerate the Slack imports and sidebar previews
make check        # static palette checks and Neovim tests without plugins
make smoke        # lazy.nvim with lualine and transparent.nvim
make shots        # render Night in shots/
make shots SHOTS="rust syntax"  # render these two scenes, including blink in rust
make shots SHOTS="editing review diff"  # snippets, quickfix, Git commit and word diff
make shots BACKGROUND=light  # render Day in shots/day-*.png
make screenshots  # refresh the Neovim images in docs/screenshots
make snapshot     # re-read plugin groups after updating plugins
make fmt          # format Lua with stylua
```

The Neovim tests ignore your config and keep data in a temporary directory.
Set `NVIM_BIN` to test a specific Neovim executable.
`make test-ghostty` resolves both names and the pair in a temporary config (set
`GHOSTTY` to the executable if needed). `make test-tmux` checks styles and
rendered output on isolated servers with tmux 3.8.

The scripts look for plugins in `lazy/` and Treesitter parsers and queries
in `site/` under your Neovim data directory. They respect `XDG_DATA_HOME`
and `NVIM_APPNAME`. Set `ELEGY_PLUGINS` or `ELEGY_SITE` to override either path.

`make shots` uses [uv](https://docs.astral.sh/uv/) for rendering. Install
Hack Nerd Font Mono for the same icons as the previews. Pick
[scenes](scripts/shots/scenes.lua) with `SHOTS` and set `BACKGROUND` to
`dark` or `light`. The `terminal` scene needs no plugins. The `rust` scene
requires rust-analyzer. Missing plugins and timeouts fail the scene.
`make screenshots` renders both variants in a temporary directory and checks
the complete set before updating the README and preview images.

[Day](nvim/lua/elegy/day.lua) and [Night](nvim/lua/elegy/palette.lua) define
the shared colors. `make check` compares them with the palette guides and
offline preview, validates the standalone tmux colors and checks the generated
Ghostty, Codex, Obsidian and Slack themes against the shared palettes.
