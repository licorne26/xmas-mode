"""Checks xmas-mode.js under a strict Content-Security-Policy.

Run with python3 tests/csp.py after installing Playwright and Chromium.
Pages are served from memory with real CSP headers, so no server is needed.
"""
from pathlib import Path
from playwright.sync_api import sync_playwright

web = Path(__file__).resolve().parents[1] / "skills/xmas-mode/references/web"
FILES = {
    "/xmas-mode.js": ((web / "xmas-mode.js").read_bytes(), "text/javascript"),
    "/xmas-mode.css": ((web / "xmas-mode.css").read_bytes(), "text/css"),
    "/page.css": (b"body{margin:0;font:16px system-ui}#logo{width:40px;height:40px;background:#36f}"
                  b"#card{margin:120px 40px;width:300px;height:120px;background:#eee}#under{margin:0 40px}",
                  "text/css"),
}
STRICT = "default-src 'self'; script-src 'self'; style-src 'self'"
NONCE = "default-src 'self'; script-src 'self' 'nonce-r4nd0m'; style-src 'self' 'nonce-r4nd0m'"

BODY = """
<header><div id="logo" data-xmas-hat></div></header>
<main><section id="card" data-xmas-cap>Card</section>
<button id="under">Click me</button></main>
"""
CASES = {
    # name: (csp, head, expect styled, expect warning)
    "strict + xmas-mode.css": (STRICT, '<link rel="stylesheet" href="/xmas-mode.css">'
                               '<script src="/xmas-mode.js" data-xmas-auto></script>', True, False),
    "strict, no stylesheet": (STRICT, '<script src="/xmas-mode.js" data-xmas-auto></script>', False, True),
    "strict, styles external": (STRICT, '<link rel="stylesheet" href="/xmas-mode.css">'
                                '<script src="/xmas-mode.js" data-xmas-auto data-styles="external"></script>', True, False),
    "nonce": (NONCE, '<script nonce="r4nd0m" src="/xmas-mode.js" data-xmas-auto></script>', True, False),
    "no CSP": (None, '<script src="/xmas-mode.js" data-xmas-auto></script>', True, False),
}

STYLE = '<link rel="stylesheet" href="/page.css">'

with sync_playwright() as pw:
    browser = pw.chromium.launch()
    for name, (csp, head, styled, warn) in CASES.items():
        page = browser.new_page(viewport={"width": 800, "height": 600})
        errors, warnings, violations = [], [], []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("console", lambda m: m.type == "warning" and "[xmas-mode]" in m.text and warnings.append(m.text))
        html = f"<!doctype html><html><head><meta charset=utf-8>{STYLE}{head}</head><body>{BODY}</body></html>"

        def make_handler(html, csp):
          def handle(route):
              path = route.request.url.split("xmas.test", 1)[1].split("?")[0]
              headers = {"content-security-policy": csp} if csp else {}
              if path in FILES:
                  body, ctype = FILES[path]
                  route.fulfill(body=body, content_type=ctype, headers=headers)
              else:
                  route.fulfill(body=html, content_type="text/html", headers=headers)

          return handle

        page.route("**/*", make_handler(html, csp))
        page.add_init_script("""document.addEventListener('securitypolicyviolation',
            e => (window.__violations = window.__violations || []).push(e.violatedDirective + ' ' + e.blockedURI))""")
        page.goto("http://xmas.test/?xmas=on")
        page.wait_for_selector(".xm-layer", state="attached")
        page.wait_for_timeout(300)
        state = page.evaluate("""() => {
            const cap = document.querySelector('.xm-cap'), card = document.querySelector('#card');
            const c = cap.getBoundingClientRect(), r = card.getBoundingClientRect();
            return {
              fixed: getComputedStyle(document.querySelector('.xm-layer')).position === 'fixed',
              inlineStyleTag: !!document.getElementById('xmas-mode-style'),
              capOnCard: Math.abs(c.bottom - r.top) < 12 && c.left >= r.left - 2 && c.right <= r.right + 2,
              violations: window.__violations || [],
            };
        }""")
        assert not errors, (name, errors)
        assert state["fixed"] == styled, (name, state)
        assert bool(warnings) == warn, (name, warnings)
        if styled:
            assert state["capOnCard"], (name, "cap not placed on the card", state)
            page.click("#under")  # decorations must not intercept clicks
        style_violations = [v for v in state["violations"] if v.startswith("style-src")]
        if name.startswith("strict + ") or name.startswith("strict, styles"):
            assert not state["inlineStyleTag"] and not style_violations, (name, state)
        print(f"ok  {name}")
        page.close()
    browser.close()
print("CSP checks passed")
