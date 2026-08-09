# Boundless Write Brand Assets

The Boundless mark: a Möbius-style infinity — a lemniscate drawn as one
continuous ribbon that turns over on itself around the left tip (twisting
edge-on at two fold cusps and showing its shadowed back face, like a page
mid-turn) and weaves under-then-over itself at the center crossing.
Front face: violet → blue gradient. Back face: deep indigo `#1A1440` shading.

| File | Use |
|------|-----|
| `boundless_mark.svg` | The mark alone, transparent background. Scales anywhere. |
| `boundless_write_lockup.svg` | Mark + "BOUNDLESS WRITE" + tagline on the dark brand field. |
| `../icons/icon-*.png` | App icons (squircle, dark field, glowing mark) — 1024/512/192. |

## Palette

- Violet `#A78BFA` → Blue `#6EA8FF` (front-face gradient, left to right)
- Back deep `#1A1440` (back-face shading target)
- Field `#0D0A24` → `#050308` (dark background)
- Text `#EEF0F5`, muted text `#9BA3BC`, tagline violet at 85%

## Rules of thumb

- Keep the mark on the dark field or a transparent background; on light
  surfaces it still works, but never place it on mid-tone backgrounds.
- Don't outline, recolor, or flip the mark — the over-under weave has a
  deliberate direction.
- Minimum clear space around the mark: half the mark's height.
- In-app, prefer the `BoundlessLogo` widget (`lib/widgets/boundless_logo.dart`)
  over rasterized assets — it paints the same geometry at any size.

Wordmark font: JetBrains Mono (OFL, bundled in `../fonts/`).
