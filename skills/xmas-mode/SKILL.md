---
name: xmas-mode
description: Add Christmas decorations to an app or website - falling snow, a string of lights, snow resting on cards and buttons, a Santa hat on the logo and an on/off switch - that turn themselves off after the season and never block taps or clicks. Works for websites (plain HTML, React, Next.js, Vue, Svelte, Astro, any framework) and native SwiftUI apps (iOS, macOS, visionOS), with porting notes for Jetpack Compose, Flutter and React Native. Use when the user says "make it festive", "add Christmas mode", "add snow to my app", "holiday theme", "圣诞主题", "加点圣诞装饰", "xmas-mode", or asks for seasonal decorations, even when Christmas is not named.
---

# xmas-mode

Add a tasteful, temporary Christmas look to the user's project. The decorations are
ready-made reference files; your job is to put them in the right place for this
project, mark a few elements, and check the result.

## Rules that always apply

- **Never block input.** Every decoration must ignore taps, clicks and the pointer
  (`pointer-events: none`, `.allowsHitTesting(false)`). Check this before finishing.
- **Temporary by default.** Decorations show from Dec 1 to Jan 6 (inclusive) unless the
  user picks other dates. After that they disappear without a redeploy.
- **The user's users can turn it off.** Keep the on/off switch (floating button on the
  web, `XmasModeToggle` in a settings screen on SwiftUI). Their choice is remembered.
- **Respect reduced motion.** Falling snow and twinkling stop when the OS asks for less
  motion. Static decorations (lights, caps, hat) stay.
- **Hidden from assistive tech.** All decorations are `aria-hidden` / `accessibilityHidden`.
- **Small, removable change.** Copy one file, add a few lines. Do not restyle the app,
  add dependencies, or touch unrelated code. Tell the user exactly which lines to delete
  to remove it.

## Step 1: Look at the project

Find out, without asking when the code makes it clear:

1. **Stack.** `package.json` (React / Next / Vue / Svelte / Astro / plain), `*.xcodeproj` or
   `Package.swift` with SwiftUI, `build.gradle(.kts)` with Compose, `pubspec.yaml` (Flutter),
   `react-native` in `package.json`. Plain `.html` files mean a static site.
2. **Where the app's root is**: the root layout / `App` component / `index.html` /
   `@main App` / `setContent`.
3. **Candidates to decorate**: the logo (Santa hat), 2–6 prominent cards, panels or
   primary buttons (snow caps), the header or nav bar (lights can hang under it).
4. **Light or dark UI**, so you can check the snow is visible in both.

Then ask the user only what you can't infer, in one short message, with defaults:
dates (default Dec 1 – Jan 6), intensity (light / medium / heavy, default medium for
dark UIs and light for light UIs), and whether to show the on/off button (default yes).
If the user said "just do it", use the defaults.

## Step 2: Add it

### Web (any framework)

Reference: `references/web/xmas-mode.js` (zero dependencies, 23 KB, 8 KB gzipped, UMD).
Demo: `references/web/example.html`.

1. Copy `xmas-mode.js` into the project's static/public folder (e.g. `public/xmas-mode.js`)
   or next to the source (e.g. `src/lib/xmas-mode.js`) if the project bundles everything.
2. Mount it once, client-side only:
   - **Static HTML**: before `</body>`:
     `<script src="/xmas-mode.js" data-xmas-auto data-intensity="light"></script>`
   - **React / Next.js (App Router)**: a small client component in the root layout. See
     `references/web/frameworks.md` for React, Next.js, Vue, Svelte, Astro and Nuxt snippets.
     Always `destroy()` on unmount so hot reload doesn't stack layers.
3. Mark elements with attributes (no CSS changes needed):
   - `data-xmas-hat` on the logo (an `<img>`, `<svg>` or wrapper with a fixed size).
   - `data-xmas-cap` on 2–6 cards / panels / primary buttons near the top of key pages.
     Don't cap every element: it looks cluttered. Skip tiny elements (< 60px wide).
   - Lights hang along the top of the window by default. If the app has a sticky header,
     pass `lights: 'header'` (any selector) so they hang under it instead of over it.
4. Options for `XmasMode.init({...})`: `start`, `end` (`'MM-DD'`), `intensity`,
   `snow`, `lights`, `caps`, `hat` (selectors or `false`), `toggle`, `togglePosition`
   (`'bottom-right'` / `'bottom-left'`), `snowColor`, `zIndex`, `force`.
   It returns `{ enable, disable, toggle, refresh, destroy, isInSeason, enabled }`.
   Call `refresh()` after a client-side route change if caps don't appear on the new page
   (a MutationObserver usually catches it on its own).
5. If the floating button would cover something important (a chat widget, a FAB), move it
   with `togglePosition: 'bottom-left'`, or set `toggle: false` and wire `xmas.toggle()`
   to an existing settings menu item.

### SwiftUI (iOS 16+, macOS 13+, visionOS)

Reference: `references/swiftui/XmasMode.swift` (one file, no assets). Builds clean in
Swift 6 language mode.

1. Copy `XmasMode.swift` into the app target (add it to the Xcode project / target
   membership, or into the package's sources).
2. On the root view in the `App`: `ContentView().xmasMode()`
   (`intensity: .light | .medium | .heavy`, `lights: Bool`, `season: XmasSeason`).
3. `.xmasHat()` on the logo or avatar view; `.xmasSnowCap(cornerRadius:)` on 2–4 cards or
   prominent buttons. Match `cornerRadius` to the view's own corner radius.
4. Put `XmasModeToggle()` in the settings screen's `Form` (it hides itself out of season).
5. To preview on any date: add the launch argument `-xmasMode on` to the scheme, or use
   `.xmasMode(force: true)` / `.xmasHat(force: true)` inside a `#Preview` only. Never ship
   `force: true`.

### Jetpack Compose, Flutter, React Native

No ready-made file yet. Port the SwiftUI version, which is built to be portable: snow
positions are a pure function of time (no per-frame state), drawn in one canvas. See
`references/porting.md` for the mapping (Canvas, frame clock, hit-testing, reduced motion,
storage) on each platform. Keep the same rules, dates and defaults.

## Step 3: Check it

Do not finish without checking in the real app:

- **Web**: open the app with `?xmas=on` (forces the decorations on any date) in a browser.
  Check: snow falls and is visible on the actual background; caps sit on the marked
  elements and follow them on scroll and resize; the hat sits on the logo corner; a
  button under the snow is still clickable; the 🎄 button turns everything off and the
  choice survives a reload; no console errors. Check `?xmas=off` shows nothing.
- **SwiftUI**: build and run in the simulator. Check: snow and lights over the UI in light
  and dark mode, caps and hat placed right, a button under the snow still responds,
  the settings toggle fades decorations out and in.
- Out of season (default dates) nothing renders and nothing runs: the web script returns
  before touching the DOM; the SwiftUI modifiers render only the content.

Take a screenshot for the user. It's also the image they'll want to share.

## Step 4: Tell the user

Say in a few lines: what was added and where (file paths), the dates it shows, how their
users turn it off, how to preview it (`?xmas=on` / `-xmasMode on`), and how to remove it
(the copied file plus the lines you added).
