# Contributing to xmas-mode

Keep each implementation usable as a single file. Keep product assets in the examples
and use [the demos](docs/examples.md) for visual checks.

## Web checks

From the repository root, run the browser tests with Python and Playwright installed.

```sh
python3 -m venv /tmp/xmas-mode-tests
source /tmp/xmas-mode-tests/bin/activate
python -m pip install playwright
python -m playwright install chromium
python tests/web.py
python tests/csp.py
python tests/options.py
node scripts/build-css.js --check
```

`xmas-mode.css` is generated from the CSS inside `xmas-mode.js`. After changing styles in
the script, run `node scripts/build-css.js` and commit both files.

## SwiftUI checks

On macOS with Xcode and XcodeGen, build the iOS demo.

```sh
cd examples/swiftui-demo
xcodegen generate
xcodebuild -scheme XmasDemo -destination 'generic/platform=iOS Simulator' build
```

## Review a change

- Test on a small screen and check both light and dark backgrounds.
- Turn on Reduce Motion. Check that the snow stops and the lights stay still.
- Switch decorations off, relaunch and confirm the choice persists.
- Check the normal date window without the demo's forced preview. Include December 1,
  January 6 and the first day outside the season.
- For visual changes, include a screenshot or short clip and list the platforms tested.
