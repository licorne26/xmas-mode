# 🎄 xmas-mode

**Christmas mode for your app *and* your website: one agent skill.**
Type `/xmas-mode` in Claude Code (or ask Codex / any agent that reads `SKILL.md`), and it
adds falling snow, a string of lights, snow resting on your cards and a Santa hat on your
logo. It works on **websites and native SwiftUI apps**, never blocks a tap, and turns itself
off after Jan 6.

<p align="center">
  <img src="docs/ios-demo.gif" width="250" alt="SwiftUI app with snow falling, lights along the top, snow caps on cards and a Santa hat on the logo">
  &nbsp;
  <img src="docs/web-demo.gif" width="520" alt="Web dashboard with falling snow, lights, snow caps on cards and buttons, and a Santa hat on the logo">
</p>

## Install

```bash
npx skills@latest add licorne26/xmas-mode -g
```

Or copy `skills/xmas-mode` into `~/.claude/skills/` (Claude Code) or `~/.agents/skills/`.

Then, in your project:

```text
/xmas-mode
```

or just *"make my app festive"*. The agent works out your stack, copies one file, marks your
logo and a few cards, then runs the app to check it.

## What your users get

| | Web | SwiftUI |
|---|---|---|
| ❄️ Falling snow with depth, wind and sway | ✅ canvas | ✅ `Canvas` + `TimelineView` |
| 💡 Twinkling string of lights | ✅ top of window or under your header | ✅ under the status bar |
| 🏔️ Snow resting on cards and buttons | ✅ `data-xmas-cap`, follows scroll | ✅ `.xmasSnowCap()` |
| 🎅 Santa hat on the logo | ✅ `data-xmas-hat` | ✅ `.xmasHat()` |
| 🔘 On/off switch, remembered | ✅ floating 🎄 button | ✅ `XmasModeToggle()` for Settings |

## Why it's safe to ship

- **Turns itself off.** Shows Dec 1 to Jan 6 by default, checked on the device. No redeploy in January.
- **Never in the way.** Decorations ignore taps and clicks, and are hidden from screen readers.
- **Respects Reduce Motion.** No falling snow or twinkling when the OS asks for less motion.
- **Light and dark aware.** Snow switches to a soft blue-grey on light backgrounds so you can see it.
- **Tiny and dependency-free.** Web: one 8 KB (gzipped) file, pauses in background tabs and thins
  itself out on slow devices. SwiftUI: one Swift file, no assets, Swift 6 clean. Snow is a pure
  function of time, so there is no per-frame state.
- **Easy to remove.** One file and a couple of lines.

## Use without an agent

**Web:**

```html
<script src="xmas-mode.js" data-xmas-auto data-intensity="light"></script>
<img src="logo.svg" data-xmas-hat>
<div class="card" data-xmas-cap>…</div>
```

```js
const xmas = XmasMode.init({ intensity: 'medium', lights: 'header', start: '12-01', end: '01-06' });
xmas.destroy();
```

Preview on any date with `?xmas=on`. React, Next.js, Vue, Svelte and Astro snippets are in
[`frameworks.md`](skills/xmas-mode/references/web/frameworks.md).

**SwiftUI** (iOS 16+, macOS 13+, visionOS): add [`XmasMode.swift`](skills/xmas-mode/references/swiftui/XmasMode.swift) to your target.

```swift
WindowGroup { ContentView().xmasMode() }   // snow + lights
Image("logo").xmasHat()
CardView().xmasSnowCap(cornerRadius: 16)
Form { XmasModeToggle() }
```

Preview on any date with the launch argument `-xmasMode on`.

**Jetpack Compose, Flutter, React Native:** the agent ports the SwiftUI version using
[`porting.md`](skills/xmas-mode/references/porting.md). Ready-made files are welcome as PRs!

## Try the demos

```bash
cd skills/xmas-mode/references/web && python3 -m http.server   # open /example.html
cd examples/swiftui-demo && xcodegen && open XmasDemo.xcodeproj
```

| Light | Dark |
|---|---|
| ![](docs/ios-light.png) | ![](docs/ios-dark.png) |
| ![](docs/web-light.png) | ![](docs/web-dark.png) |

## License

MIT. Merry Christmas! 🎁
