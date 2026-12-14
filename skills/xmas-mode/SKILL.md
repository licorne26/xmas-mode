---
name: xmas-mode
description: Add optional, seasonal Christmas decorations to a website or app (圣诞主题、圣诞装饰、节日飘雪). Use for Christmas mode, festive lights, Santa hats or holiday snowfall in a UI. Includes Web and SwiftUI implementations and porting notes for Compose, Flutter and React Native.
---

# xmas-mode

Decorate the existing interface with a small, reversible change. Keep the product's typography,
colors and layout. Follow the requested scope, including requests for just one effect.
For an unspecified Christmas theme, use Dec 1 through Jan 6 inclusive in local time,
light snowfall on dense or bright screens, medium on spacious dark screens, and a remembered
off switch. Use these defaults without a questionnaire. Clarify only consequential ambiguity,
such as which app to modify in a monorepo.

## Choose the integration

Inspect the actual entry point, assets, target membership and any existing holiday layer.
For a page-specific request, mount on that route and clean up on exit.
Update an existing installation in place. Copy only the matching implementation.
Select one logo with space above it and one or two prominent surfaces. Leave text, navigation,
payments, camera guides and important controls clear. Skip clipped or obscured targets.

### Web

Copy [xmas-mode.js](references/web/xmas-mode.js) to a public asset path (plus
[xmas-mode.css](references/web/xmas-mode.css) under a strict CSP, see below). For plain HTML
load it once before the closing body tag, adjusting the path for subdirectory deployments.

```html
<script src="/xmas-mode.js" data-xmas-auto data-intensity="light"></script>
```

- For React, Next, Vue, Nuxt, Svelte or Astro use [frameworks.md](references/web/frameworks.md).
  Use either auto-init or a single client mount with cleanup.
- Mark the logo with `data-xmas-hat` and wide cards or buttons with `data-xmas-cap`.
  Hang lights below a header with `data-lights=".site-header"`. Use a unique selector.
- For more control, load the script without auto-init and call `XmasMode.init(options)`.
  Options include `start` / `end` (MM-DD), `intensity` (light, medium, heavy), `snow` (boolean),
  `lights` (boolean or selector), `caps` and `hat` (selector or false), `snowColor` and `zIndex`.
  Disable unrequested effects. Use `refresh()` after layout shifts if needed.
- If the floating tree covers another control, put the switch in the header with
  `toggleIn: '.site-header'` (appends) or `toggleIn: { before: '.site-header .cta' }`
  (`data-toggle-in` / `data-toggle-before`), set `togglePosition: 'bottom-left'`, or use
  `toggle: false` with an accessible settings control wired to the handle's `toggle()`.
- On landing pages, keep forms, video and interactive demos clear with `scope: '.hero'`
  (`data-scope`): decorations show only while that section is on screen. With a sticky or
  fixed header, pass `avoid: '.site-header'` (`data-avoid`) so caps never draw over it.
  Use these options instead of editing `xmas-mode.js`.
- Before mounting, read the site's Content-Security-Policy (`_headers`, `vercel.json`,
  `netlify.toml`, server or meta tag). If `style-src` lacks `'unsafe-inline'`, also copy
  [xmas-mode.css](references/web/xmas-mode.css) and link it in the head, before the script:
  `<link rel="stylesheet" href="/xmas-mode.css">`. The script detects it and injects nothing.
  If the site uses nonces, pass `styles: { nonce }` instead (auto-init picks up the script
  tag's `nonce`). Never loosen the policy, and never fork `xmas-mode.js` for it.
  A console warning starting with `[xmas-mode]` means the styles were blocked.

### SwiftUI

Add [XmasMode.swift](references/swiftui/XmasMode.swift) to the app target (iOS 16+, macOS 13+,
visionOS). Apply `.xmasMode(intensity: .light)` once per root. Use `.xmasMode(snow: false)` for lights alone
or `.xmasMode(lights: false)` for snow alone. For hats or caps alone, omit the root modifier. Apply `.xmasHat()` or
`.xmasSnowCap(cornerRadius: 16)` after clipping the host view. Match its radius.
Place `XmasModeToggle()` in Settings. Pass the same custom `season:` to each modifier and
the toggle. They share the preference but evaluate the calendar independently.

### Other apps

For Jetpack Compose, Flutter or React Native see [porting.md](references/porting.md).
These require a native implementation. Reuse existing drawing and storage libraries.

## Verify and hand off

- Preview with `?xmas=on` or the launch argument `-xmasMode on`. These open the date window
  but respect a saved opt-out. Re-enable with the switch. Test `off` as well. Keep forced
  dates out of production.
- Check bright and dark backgrounds, small screens and scrolling. Tap through decorations,
  test keyboard focus, and verify only the switch is exposed to assistive technology.
  Reduced Motion should leave static accents with no snowfall or blinking.
- Toggle off, reload or relaunch and confirm the preference sticks. Check repeated navigation
  for duplicate layers. If the target cannot run here, run available checks and say what remains.
- Report changed files, dates, preview, switch location and how to remove the mount, marks and
  copied file. Include a preview when possible using sample data.
