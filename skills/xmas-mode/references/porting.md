# Porting xmas-mode to Compose, Flutter and React Native

Port `references/swiftui/XmasMode.swift`. Keep its structure:

- **Season check**: `MMDD` integer compare that wraps over New Year (Dec 1 – Jan 6 inclusive).
- **Snow**: a fixed list of flakes made once from a seeded generator. Each frame, position
  is a pure function of time: `y = (y0 * travelY + speed * t) % travelY - 10`, `x` adds a
  cosine sway, a slow drift and a shared wind `sin(t / 7) * 14`. One canvas, no per-flake state.
  Light UI → flakes `#C3D3E6` with a thin darker edge; dark UI → white.
- **Lights**: quadratic sag spans every ~90 px (narrow) / 130 px (wide), 2–3 bulbs per span on
  the curve, colours `#FF3B3B #FFC934 #2FD16A #3AA0FF #FF6FD0 #FF8A2A`, glow opacity
  `0.65 + 0.35 * sin(t * 2.6 + i * 0.9)`, redrawn at ~20 fps.
- **Snow cap**: bumpy path from the SwiftUI `SnowCapShape`, overlapping the top edge by ~3 pt,
  white → `#D3E0EE` gradient, faint outline and shadow.
- **Hat**: the 100 × 92 path in `SantaHatView`, rotated −16°, offset (−30 %, −58 %) of its size.
- **Preference**: one stored boolean `xmasModeEnabled`, default true.

| | Jetpack Compose | Flutter | React Native |
|---|---|---|---|
| Canvas | `Canvas(Modifier.fillMaxSize())` | `CustomPaint` + `CustomPainter` | `@shopify/react-native-skia` `<Canvas>` (or SVG + Reanimated) |
| Time | `withFrameNanos` loop in `LaunchedEffect` into a `State<Long>` | `Ticker` / `AnimationController.unbounded` | `useFrameCallback` (Reanimated) or Skia `useClock` |
| Ignore input | don't add `pointerInput`; overlay in a `Box` above content | `IgnorePointer` | `pointerEvents="none"` |
| Reduced motion | `Settings.Global.ANIMATOR_DURATION_SCALE == 0` | `MediaQuery.of(context).disableAnimations` | `AccessibilityInfo.isReduceMotionEnabled()` |
| Hide from a11y | `Modifier.clearAndSetSemantics {}` | `ExcludeSemantics` | `accessibilityElementsHidden` + `importantForAccessibility="no-hide-descendants"` |
| Storage | DataStore / SharedPreferences | `shared_preferences` | `AsyncStorage` / MMKV |
| Hat / cap placement | `Modifier.drawWithContent` or a `Box` overlay with `offset` | `Stack` + `Positioned` | absolutely positioned overlay |

Root placement: Compose — wrap the content of `setContent { }` in a `Box` with the overlay last;
Flutter — `MaterialApp(builder: (context, child) => Stack(children: [child!, XmasOverlay()]))`;
React Native — absolutely fill an overlay `View` after the navigator in `App`.

Before finishing, run the app and check the same list as the SwiftUI section of SKILL.md.
