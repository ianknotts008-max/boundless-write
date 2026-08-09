# BoundlessWrite Splash Screen & Brand Mark

**Status**: ✅ Implemented and integrated
**Framework**: Flutter with Canvas animations (no image assets needed at runtime)

---

## The Boundless Mark

The logo is a **Möbius-style infinity: a lemniscate drawn as one continuous
ribbon that turns over on itself**. Through the right loop the band shows its
front face — a violet → blue gradient. Rounding the far-left tip it twists
edge-on at two fold cusps and shows its **shadowed back face** between them,
like a page caught mid-turn, then closes *over* its own line at the center
crossing (the under-strand visibly passes beneath). Boundless pages, one
endless sheet.

On the splash screen the mark **writes itself**: an ink stroke traces the
infinity from the center outward, dives *underneath* its own earlier stroke at
the crossing, turns over live as it rounds the left tip, and closes the loop
over the top.

### Brand palette

| Token | Hex | Use |
|-------|-----|-----|
| Violet | `#A78BFA` | Gradient start, accents |
| Blue | `#6EA8FF` | Gradient end |
| Back deep | `#1A1440` | Shading target for the band's back face |
| Ink highlight | `#F5F3FF` | Pen-tip glow |
| Field top | `#0D0A24` | Background gradient center |
| Field bottom | `#050308` | Background gradient edge |
| Text | `#EEF0F5` | "BOUNDLESS" |
| Text muted | `#9BA3BC` | "WRITE" |
| Text faint | `#C6CCDE` | Status line, tap hint (via alpha-tinted literals) |

All tokens live in `BoundlessBrand` (`bwe_ui/lib/widgets/boundless_logo.dart`).

### Assets

```
bwe_ui/assets/branding/
├── boundless_mark.svg           # The mark alone, transparent background
├── boundless_write_lockup.svg   # Mark + wordmark + tagline on dark card
└── README.md                    # Brand usage notes

bwe_ui/assets/icons/
├── icon-1024.png                # App icons (squircle, dark field, glowing mark)
├── icon-512.png
└── icon-192.png
```

The Flutter widget `BoundlessLogo` paints the identical geometry at any size —
the SVGs/PNGs exist for external use (desktop launcher, stores, README).

---

## Splash Sequence (6 seconds, tap to skip)

| Progress | What happens |
|----------|--------------|
| 0–3% | Ink dot appears at the center |
| 3–62% | The pen traces the infinity; glowing tip leads the stroke; it dives under itself at the crossing, turns over around the left tip, and closes the loop over the top |
| 56–76% | "BOUNDLESS WRITE" wordmark fades in and slides up |
| 66–86% | "UNIVERSAL DOCUMENT ENGINE" tagline fades in |
| 62–100% | The finished mark breathes with a soft halo pulse |
| 100% | `onComplete` fires; `main.dart` crossfades to the editor |

Boot status line under the progress bar:

| Progress | Status |
|----------|--------|
| 0% | INITIALIZING ENGINE |
| 22% | CALIBRATING CORE |
| 46% | LOADING DOCUMENT MATRIX |
| 72% | COMPOSING WORKSPACE |
| 97% | READY |

Ambient layer: 44 drifting, twinkling ink motes (deterministic seed, seamless
8-second loop, whole-cycle frequencies so the loop never jumps).

---

## Implementation

```
bwe_ui/lib/widgets/boundless_logo.dart
├── BoundlessBrand          # palette constants
├── BoundlessLogo           # widget: width, progress (0-1), tipGlow, halo
├── BoundlessWordmark       # "BOUNDLESS WRITE" row
└── BoundlessLogoPainter    # CustomPainter, cached sampled geometry

bwe_ui/lib/screens/splash_screen.dart
├── SplashScreen            # onComplete callback, configurable duration
├── _BootProgress           # status text + gradient progress bar
└── _ParticleFieldPainter   # ambient ink motes

bwe_ui/lib/main.dart        # AnimatedSwitcher crossfade splash → HomeScreen
```

### Geometry (mirrored in `assets/branding` generator)

- Curve: lemniscate of Bernoulli, `x = cos t/(1+sin²t)`, `y = 1.3·sin t·cos t/(1+sin²t)`
- Möbius turn: band rotation `φ(u) = 2π·smoothstep((u−0.60)/0.30)` — the ribbon
  turns fully over across the left tip; visible width is the projection
  `0.13 + 0.87·|cos φ|^1.5`, times a mild 45° broad-nib modulation
- Fold cusps: the centerline sways `−0.075·sin φ` perpendicular to travel
  while turning, so each edge-on pinch forms a switchback cusp
- Back face: samples where `cos φ < 0` blend toward `#1A1440`, darkest in the
  fold creases and lighter at the apex over the tip
- Weave: the first/last 0.42 rad of the trace form the *over* strand at the
  crossing; under-strand samples inside that band (+0.05 clearance) are
  omitted, so the gap is pure geometry — no masks, no blend modes
- 360 samples, computed once and cached

### Using the logo elsewhere

```dart
// Static mark, e.g. in an About dialog:
const BoundlessLogo(width: 120)

// Wordmark row:
const BoundlessWordmark(size: 20)
```

### Customization

- **Duration**: `SplashScreen(onComplete: ..., duration: Duration(seconds: 8))`
- **Status copy**: edit `_statusSteps` in `splash_screen.dart`
- **Palette**: edit `BoundlessBrand` for the mark gradient, back face,
  background, wordmark, and progress-bar fill; the tagline, status/hint text,
  and glow shadows use fixed alpha-tinted literals in `splash_screen.dart`
  and `boundless_logo.dart`
- **Skip**: any tap fast-forwards the animation to completion
- **Reduced motion**: when the platform requests reduced animations, the whole
  sequence compresses to ~0.9 s automatically

---

## Testing

`bwe_ui/test/widget_test.dart` covers:

1. Branding renders during boot (logo, wordmark, tagline, skip hint)
2. Status sequence advances (`LOADING DOCUMENT MATRIX` at 3 s)
3. `onComplete` fires after the full duration
4. Tap-to-skip completes early

Run with `flutter test`.

---

**Last Updated**: 2026-08-09
