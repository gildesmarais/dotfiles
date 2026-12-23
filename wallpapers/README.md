# Wallpapers

A black wallpaper with a 2 pt cross in the brand color `#ff8800`, rendered
pixel-exact for each live display mode. For my personal macOS use.

## Regenerate

```sh
make wallpaper                    # render + set every display
scripts/wallpaper --render-only   # render only (the default without --apply)
```

Files land in `wallpapers/macos-<major>/<W>x<H>.png`. The macOS major is part
of the path because the menu bar height can change between releases; after an
upgrade, rerun the command and commit the new folder.

## Geometry

Measured live per display with NSScreen: size in points, backing scale, and
the top inset (menu bar or notch, `frame.maxY - visibleFrame.maxY`). Pixels:
`W = pt * scale`, line thickness `t = 2 * scale`, top inset `T = inset * scale`.

- Vertical line: full height (under the menu bar too), `x0 = floor((W - t) / 2)`.
- Horizontal line: full width, centered in the usable area below the menu bar,
  `y0 = T + floor((H - T - t) / 2)`.
- Floor moves an odd remainder one pixel toward the top/left.
- Integer rectangles, no anti-aliasing: exactly two colors, black and `#ff8800`.
- sRGB tagged, no timestamps; reruns are byte-identical.

The built-in display also gets its native-panel mode (1280x832 pt at 2x, a
fixed entry in the script because the API cannot name the panel's native
mode), so switching back to Default has an exact file.

## Scaled-mode caveat

The built-in panel is 2560x1664 pixels. In the "More Space" mode (1470x956 pt)
macOS draws 2940x1912 and then resamples it to the panel, so even an exact
2940x1912 file gets softened. Only Default (1280x832 pt at 2x) maps 1:1 to the
panel and is truly crisp. External displays at their native mode are crisp.
