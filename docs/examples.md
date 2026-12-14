# CoachKova demos

[Back to xmas-mode](../README.md) · [Website](#website) · [SwiftUI](#swiftui)

Both demos use [CoachKova](https://coachkova.com/) to show how the same decorations fit
two interfaces. They bypass the calendar so you can test year-round. The installed skill
does not include the brand assets.

## Website

[![CoachKova home page with animated snow](web-demo.gif)](web-demo.gif)

From a local checkout, open `examples/web-demo/index.html` in a browser.
Use **Light mode** to compare contrast and the tree to switch decorations on or off.
The product links lead to the real website. The light theme is specific to the demo.

[Source](../examples/web-demo/index.html) · [Dark screenshot](web-dark.png) · [Light screenshot](web-light.png)

## SwiftUI

<p align="center"><img src="ios-demo.gif" width="300" alt="Camera coach preview with animated SwiftUI snow"></p>

The camera view is a screenshot from CoachKova. The surrounding controls and decorations
are native SwiftUI. No camera permission is needed.

On macOS with Xcode and XcodeGen installed, run these commands from the repository root.

```sh
cd examples/swiftui-demo
xcodegen generate
open XmasDemo.xcodeproj
```

Choose an iPhone simulator and press Run. Tap the sliders to open settings.
Toggle decorations, relaunch and check that your choice persists.

[Source](../examples/swiftui-demo/Sources/DemoApp.swift) · [Dark screenshot](ios-dark.png) · [Light screenshot](ios-light.png)

## Interactive playground

[Open the live playground](https://licorne26.github.io/xmas-mode/) to compare effects, switch themes and copy a prompt.
The App tab uses a browser mockup with a CoachKova screenshot. Use the SwiftUI project above
to check native rendering. For local development, run `python3 -m http.server 8000` from the
repository root and open `http://localhost:8000/`. The preview frames need a shared origin.
