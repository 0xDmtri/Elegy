# Elegy Drive · door print

The CSI blocks, magenta curls and portrait from the door fill the window, without the car. Ghostty draws the background. Transparent Neovim shows it through the editor, including inside tmux. The standard Elegy themes never load an image.

## Generate locally

From the repository root, with [uv](https://docs.astral.sh/uv/) and curl:

```sh
uv run wallpaper/render.py --download
```

The script prints a single `theme` line and creates or replaces these files under the ignored `wallpaper/out/` directory:

- `print.png` — the full-color halftone print, without the terminal tint.
- `night.png` and `day.png` — quieter versions for reading code.
- `Elegy Drive` and `Elegy Day Drive` — local Ghostty themes pointing at the matching PNGs.

The script leaves your settings unchanged. Regenerate the files after moving the repository or updating the themes because the image paths are absolute.

### Source and resolution

`--download` fetches the [1920×1080 dusk shot](https://img.gtaboss.gg/articles/gta-6-yagos-elegy-hero.webp) from [GTA Boss](https://www.gtaboss.gg/gta-6/guides/gta-6-yagos-elegy) ([reference E](../docs/references.md#same-wrap-in-different-light)) in memory and checks its SHA-256. With a saved copy, use `uv run wallpaper/render.py --local /path/to/dusk.webp` instead. Use the same framing: the crop coordinates are specific to that shot. Neither the shot nor generated images are bundled.

This is a **vector-traced adaptation**, not a high-resolution original game texture. The script straightens four areas of vinyl, traces the light and color boundaries with VTracer and renders those curves with resvg. It adds a halftone screen at the output size. This gives sharp ink edges without recovering missing source detail.

Each PNG is **3440×2236**. Ghostty’s centered `cover` fit fills the window without stretching or tiling. The 3024×1964 view shows almost the entire print. The 3440×1440 view crops the top and bottom, keeping the portrait’s eyes and CSI blocks in frame. Narrow panes crop the sides. Each native Ghostty split draws its own image.

## Use in Ghostty and Neovim

Replace Ghostty’s existing `theme` line with the **one line printed by the script** and reload. It selects the matching colors and image for light and dark appearances. To use a single variant, set `theme = ` followed by the absolute path to `Elegy Drive` (Night) or `Elegy Day Drive` (Day). Avoid separate `background-image` overrides.

For predictable contrast, use `background-opacity = 1`; a translucent window mixes in the desktop. With an opaque background, the two display crops above measured at least 10.5:1 for normal text and 4.6:1 for comments. For a subtler print, add `background-image-opacity = 0.45`.

With [Elegy loaded in Neovim](../README.md#neovim), try `:TransparentEnable` if you use transparent.nvim. Otherwise set `transparent = true` in Elegy’s setup options. No Neovim image plugin is needed. Menus and selected text keep their own fills. Match Day with `:set background=light` and Night with `:set background=dark` if automatic detection is unavailable.

To revert, restore the original Ghostty `theme` line and your previous transparency settings.
