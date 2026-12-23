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
- Dot grid: one dot of `scale x scale` pixels (1pt) at every 32pt crossing,
  anchored to the cross (`x0 + k * 32pt`, `y0 + k * 32pt`, any integer `k`) and
  covering the whole frame; the cross is drawn on top, so no dot sits inside it.
- Dot color `#2f251d`: OKLCH at the accent hue (56.5 degrees), chroma 0.02,
  1.40:1 contrast against black, so the dots are the only texture and stay quiet.
- Integer rectangles, no anti-aliasing: exactly three colors, black, `#2f251d`,
  and `#ff8800`.
- sRGB tagged, no timestamps; reruns are byte-identical.

The built-in display also gets its native-panel mode (the mode macOS flags
native, 1280x832 pt at 2x on this laptop), but only when it differs from the
current one, so switching back to Default has an exact file. Its top inset is a
prediction: the current top in backing pixels, scaled by native over current
backing width, converted to points and rounded up (here 32 pt becomes 28 pt).
A live run while in that mode re-renders the file with the measured top. With
no top inset to scale, the current one is kept.

## Safety

- A render that would change an existing file (a different top inset, such as
  an auto-hidden menu bar) is refused with the old and new line position;
  `--force` overwrites.
- Two modes of one size with different top insets abort the run.
- `--apply` sets the wallpaper of the current Space only, with the Fill
  Screen setting (the image has the screen's exact aspect ratio, so fill maps
  it 1:1 onto backing pixels whatever dpi the PNG is read as), and fails if any display is unmatched or a set fails.

## Scaled-mode caveat

The built-in panel is 2560x1664 pixels. In the "More Space" mode (1470x956 pt)
macOS draws 2940x1912 and then resamples it to the panel, so even an exact
2940x1912 file gets softened. Only Default (1280x832 pt at 2x) maps 1:1 to the
panel and is truly crisp. External displays at their native mode are crisp.
