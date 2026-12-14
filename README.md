<h1 align="center">xmas-mode</h1>
<p align="center">An agent skill for adding Christmas decorations to websites and SwiftUI apps.</p>
<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="docs/examples.md">Demos</a> ·
  <a href="docs/integration.md">Integration guide</a> ·
  <a href="README.zh-CN.md">简体中文</a>
</p>

[![Snowfall, lights and Santa hats on the CoachKova website and SwiftUI demo](docs/showcase.gif)](docs/examples.md)

<p align="center"><sub>Featuring <a href="https://coachkova.com/">CoachKova</a>, an iPhone workout coach that counts reps and checks form.</sub></p>

## Quick start

Install with the [skills CLI](https://github.com/vercel-labs/skills) from your project directory.

```sh
npx skills add licorne26/xmas-mode
```

Open your project in **Codex** or **Claude Code** and try one of these prompts.

**Codex**

```text
$xmas-mode Add light snow and a Santa hat to the logo.
Keep the navigation clear and put the switch in Settings.
```

**Claude Code**

```text
/xmas-mode Hang lights below the header and add snow to the
pricing cards. Leave the checkout page unchanged.
```

For a global install, append `-g`. To install manually, copy [the skill folder](skills/xmas-mode)
into `~/.agents/skills/` or `~/.claude/skills/`.

## What changes in your project

Your agent copies one dependency-free file, mounts the selected effects and marks the
elements you want to decorate. You keep your existing layout, colors and typography.

| Platform | Implementation | Preview any day |
| --- | --- | --- |
| Web | [JavaScript](skills/xmas-mode/references/web/xmas-mode.js) · [Frameworks](skills/xmas-mode/references/web/frameworks.md) | `?xmas=on` |
| SwiftUI | [Swift](skills/xmas-mode/references/swiftui/XmasMode.swift) · iOS 16+, macOS 13+, visionOS | `-xmasMode on` |

- **Seasonal by default.** Decorations appear December 1 through January 6, local time.
- **Visitor control.** The switch remembers an opt-out, even during preview.
- **Reduced motion.** Snowfall and twinkling stop. Static lights, hats and snow caps remain.
- **Input stays accessible.** Decorative layers ignore taps and stay out of the accessibility tree.

For Compose, Flutter and React Native, see the [porting notes](skills/xmas-mode/references/porting.md).
These platforms require a custom implementation.

## Development

[Run the demos](docs/examples.md) · [Configure or remove effects](docs/integration.md) · [Run checks](CONTRIBUTING.md)

[MIT](LICENSE) covers the code. CoachKova branding and product imagery are demo materials.
