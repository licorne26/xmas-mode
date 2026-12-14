# Integration guide

[Back to xmas-mode](../README.md) · [Web](#web) · [Strict CSP](#strict-content-security-policy) · [SwiftUI](#swiftui) · [Troubleshooting](#troubleshooting)

## Web

Copy [xmas-mode.js](../skills/xmas-mode/references/web/xmas-mode.js) to your public directory.
Add attributes to existing elements and load the script once before the closing body tag.

```html
<img src="/logo.svg" data-xmas-hat alt="Home">
<div class="card" data-xmas-cap>…</div>
<script src="/xmas-mode.js" data-xmas-auto data-intensity="light"></script>
```

For custom options, remove the auto-init tag above and use this version instead.

```html
<script src="/xmas-mode.js"></script>
<script>
  const decorations = XmasMode.init({
    start: '12-15',
    end: '01-02',
    intensity: 'light',
    lights: 'header',
    togglePosition: 'bottom-left'
  });
</script>
```

| Goal | Option |
| --- | --- |
| Hang lights across the window | `lights: true` |
| Hang lights below a specific element | `lights: '.site-header'` |
| Keep lights and static decorations only | `snow: false` |
| Show only falling snow | `lights: false, caps: false, hat: false` |
| Adjust snowfall | `intensity: 'light'`, `'medium'` or `'heavy'` |
| Use an existing settings button | `toggle: false` and call `decorations.toggle()` |
| Put the switch in the header | `toggleIn: '.site-header'` or `toggleIn: { before: '.site-header .cta' }` |
| Decorate only the hero section | `scope: '.hero'` |
| Keep caps off a sticky header | `avoid: '.site-header'` |

Each option also works as an auto-init attribute: `data-toggle-in`, `data-toggle-before`,
`data-scope` and `data-avoid`. For example, a landing page with a sticky header:

```html
<script src="/xmas-mode.js" data-xmas-auto data-intensity="light" data-lights=".top"
        data-toggle-before=".top .button" data-scope=".hero" data-avoid=".top"></script>
```

Use one active instance per page. For single-page apps, call `decorations.destroy()` when
leaving the decorated route. [Framework examples](../skills/xmas-mode/references/web/frameworks.md)
cover React, Next.js, Vue, Nuxt, SvelteKit and Astro.

### Strict Content-Security-Policy

By default the script adds one `<style>` element. If your policy has `style-src` without
`'unsafe-inline'`, serve [xmas-mode.css](../skills/xmas-mode/references/web/xmas-mode.css) too
and link it before the script. The script sees the rules and skips its own `<style>`. Nothing
else needs relaxing: positions are set through the CSSOM, which `style-src` allows.

```html
<link rel="stylesheet" href="/xmas-mode.css">
<script src="/xmas-mode.js" data-xmas-auto data-intensity="light"></script>
```

| Policy | What to do |
| --- | --- |
| `style-src 'self'` | Link `xmas-mode.css` (optionally add `data-styles="external"`) |
| `style-src 'nonce-…'` | Put the nonce on the script tag, or pass `styles: { nonce }` |
| No policy or `'unsafe-inline'` | Nothing: the script injects its styles |

If the styles are blocked, the console shows a warning that starts with `[xmas-mode]`.

## SwiftUI

Add [XmasMode.swift](../skills/xmas-mode/references/swiftui/XmasMode.swift) to your target.
Apply the root modifier once. Add the other lines to the corresponding views.

```swift
WindowGroup { ContentView().xmasMode(intensity: .light) }
Image("logo").xmasHat()
CardView().xmasSnowCap(cornerRadius: 16)
Form { XmasModeToggle() }
```

For lights alone, use `.xmasMode(snow: false)`. For snowfall alone, use
`.xmasMode(lights: false)`. Hats and snow caps also work without a root modifier.
Apply them after clipping the underlying shape.

For custom dates, pass the same season to each modifier and the settings switch.

```swift
let holiday = XmasSeason(startMonth: 12, startDay: 15, endMonth: 1, endDay: 2)
```

Use `.xmasMode(season: holiday)`, `.xmasHat(season: holiday)`,
`.xmasSnowCap(season: holiday)` and `XmasModeToggle(season: holiday)`.

## Troubleshooting

- **Nothing appears.** Open the web page with `?xmas=on` or add `-xmasMode on` as a launch
  argument in Xcode. Check the switch too. A saved opt-out takes precedence over preview.
- **Lights appear but snow is missing.** Check the system's Reduce Motion setting.
  Static decorations stay visible when motion is reduced.
- **Snow caps moved after navigation.** Check the target's size and visibility. On the web,
  call `decorations.refresh()` after the layout settles.
- **Decorations are unstyled or the console warns `[xmas-mode] Styles are missing`.** A strict
  Content-Security-Policy blocked the inline `<style>`. Link `xmas-mode.css`, see
  [Strict Content-Security-Policy](#strict-content-security-policy).
- **The tree covers another control.** Move it to the opposite bottom corner or place the
  switch in the app's settings. Keep the switch keyboard accessible.

To remove the integration, delete the mount, marks and settings switch, then remove the copied
file. In a running web app, call `decorations.destroy()` first.
