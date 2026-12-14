# 🎄 xmas-mode

Add a Christmas theme to a website or SwiftUI app with one agent skill.
Snow falls, lights twinkle and a tiny Santa hat lands on your logo.
Visitors can switch it off. The season ends automatically after January 6.

<p align="center">
  <a href="https://coachkova.com/"><img src="docs/web-demo.gif" width="70%" alt="CoachKova website with snow on the phone and early access button"></a>
  <a href="https://coachkova.com/"><img src="docs/ios-demo.gif" width="20%" alt="CoachKova camera coach preview with a Santa hat and lights in SwiftUI"></a>
</p>

**Featured demo · [CoachKova](https://coachkova.com/)** plans home workouts and uses your
iPhone camera to count reps and check form. The web demo adapts its homepage. The SwiftUI
demo frames a real app screenshot with native controls. Neither demo needs camera access.
The installable skill contains no CoachKova assets or links.

## Install

```bash
npx skills@latest add licorne26/xmas-mode -g
```

Or copy [skills/xmas-mode](skills/xmas-mode) into `~/.agents/skills/` or `~/.claude/skills/`.
In your project, invoke `$xmas-mode` in Codex or `/xmas-mode` in Claude Code. Try asking for
“Light snow, a hat on the logo and lights under the header” or “给首页加一点圣诞装饰，保留原来的配色”。

## Run the examples

From the repository root, open [the web demo](examples/web-demo/index.html) directly in a
browser. Use **Light mode** to change the background and the tree to switch decorations on
or off. For iOS, run the following with XcodeGen and Xcode installed, then select an iPhone
simulator and press Run. Tap the sliders to open settings.

```bash
cd examples/swiftui-demo
xcodegen generate
open XmasDemo.xcodeproj
```

Both examples bypass the calendar for year-round preview. The light variants demonstrate
contrast on a bright surface. CoachKova's original site uses a dark background.

| | Dark | Light |
|---|---|---|
| Web | [![Dark website](docs/web-dark.png)](docs/web-dark.png) | [![Light website](docs/web-light.png)](docs/web-light.png) |
| SwiftUI | <img src="docs/ios-dark.png" width="195" alt="Dark iOS preview"> | <img src="docs/ios-light.png" width="195" alt="Light iOS preview"> |

## Integrate by hand

### Web

Copy [xmas-mode.js](skills/xmas-mode/references/web/xmas-mode.js) into your public directory.
Add attributes to existing elements and load the script once.

```html
<img src="/logo.svg" data-xmas-hat alt="Home">
<div class="card" data-xmas-cap>…</div>
<script src="/xmas-mode.js" data-xmas-auto data-intensity="light"></script>
```

For manual mounting, omit `data-xmas-auto` and call
`const xmas = XmasMode.init({ lights: 'header', intensity: 'light' })`.
Call `xmas.destroy()` on unmount. See [framework examples](skills/xmas-mode/references/web/frameworks.md)
for React, Next.js, Vue, Nuxt, SvelteKit and Astro.

### SwiftUI

Add [XmasMode.swift](skills/xmas-mode/references/swiftui/XmasMode.swift) to your target
(iOS 16+, macOS 13+, visionOS). Apply the pieces where they belong.

```swift
WindowGroup { ContentView().xmasMode() }
Image("logo").xmasHat()
CardView().xmasSnowCap(cornerRadius: 16)
Form { XmasModeToggle() }
```

For custom dates, pass the same `season:` to all four. For Jetpack Compose, Flutter and
React Native, start with the [porting notes](skills/xmas-mode/references/porting.md).

## Behavior

- **Calendar** · December 1 through January 6 inclusive, local time. Preview outside the
  season with `?xmas=on` or the launch argument `-xmasMode on`. Use `off` to hide everything.
  A saved opt-out still applies during previews.
- **Accessibility** · Decoration layers ignore input and stay hidden from screen readers.
  Reduce Motion leaves static lights, caps and hats. Keep the switch clear of other controls.
- **Performance** · One dependency-free file per platform. Web snow pauses in hidden tabs.
  SwiftUI draws snow in one Canvas at up to 30 fps.
- **Removal** · Remove the script or root modifier, element marks, settings switch and copied file.

For the web regression checks, install Python Playwright and its Chromium browser, then run
`python3 tests/web.py`.

## License

[MIT](LICENSE) for the code. CoachKova branding and product imagery are demo materials.
