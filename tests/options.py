"""Checks the toggleIn, scope and avoid options of xmas-mode.js.

Run with python3 tests/options.py after installing Playwright and Chromium.
"""
from pathlib import Path
from playwright.sync_api import sync_playwright

web = Path(__file__).resolve().parents[1] / "skills/xmas-mode/references/web"
JS = (web / "xmas-mode.js").read_text()

PAGE = """<!doctype html><html><head><meta charset=utf-8><style>
body{margin:0;font:16px system-ui;background:#111;color:#eee}
.top{position:sticky;top:12px;z-index:5;display:flex;align-items:center;gap:8px;height:56px;
     margin:12px;padding:0 12px;background:#222;border-radius:28px}
.brand{margin-inline-end:auto}.logo{width:32px;height:32px;background:#f60;border-radius:8px}
.hero{height:900px;padding:80px 24px}.cta{display:block;width:240px;height:48px;margin-top:200px;background:#f60}
.rest{height:2000px}
</style></head><body>
<header class="top"><div class="brand"><div class="logo" data-xmas-hat></div></div>
  <a class="join" href="#">Join</a></header>
<section class="hero"><h1>Hero</h1><a class="cta" href="#" data-xmas-cap>Get access</a></section>
<section class="rest">More</section>
<script>%s</script>
<script>window.h = XmasMode.init({ force: true, lights: '.top', toggleIn: { before: '.top .join' },
  scope: '.hero', avoid: '.top' });</script>
</body></html>""" % JS


def wait(page, ms=250):
    page.wait_for_timeout(ms)


with sync_playwright() as pw:
    browser = pw.chromium.launch()
    page = browser.new_page(viewport={"width": 800, "height": 700})
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.set_content(PAGE)
    wait(page)

    # toggleIn: the switch sits in the header, right before the Join link, and does not float.
    t = page.evaluate("""() => { const b = document.querySelector('.xm-toggle');
        return { inHeader: b.parentElement.matches('.top'), next: b.nextElementSibling.className,
                 inline: b.classList.contains('xm-inline'), position: getComputedStyle(b).position }; }""")
    assert t == {"inHeader": True, "next": "join", "inline": True, "position": "static"}, t

    def caps_visible():
        return page.evaluate("[...document.querySelectorAll('.xm-cap')].map(n => n.style.display !== 'none')")

    def hat_visible():
        return page.evaluate("[...document.querySelectorAll('.xm-hat')].map(n => n.style.display !== 'none')")

    assert page.locator(".xm-layer").count() == 1
    assert caps_visible() == [True] and hat_visible() == [True]

    # avoid: scroll until the button's top passes under the sticky header -> its cap hides,
    # while the hat that lives inside the header stays.
    cta_top = page.evaluate("document.querySelector('.cta').getBoundingClientRect().top")
    page.evaluate(f"window.scrollTo(0, {cta_top - 60})")
    wait(page)
    assert caps_visible() == [False], "cap should hide under the sticky header"
    assert hat_visible() == [True], "hat inside the header should stay"

    # scope: once the hero has scrolled away, everything is removed; it comes back on return.
    page.evaluate("window.scrollTo(0, 1600)")
    wait(page, 400)
    assert page.locator(".xm-layer").count() == 0, "decorations should unmount outside the hero"
    assert page.evaluate("h.enabled") is True
    page.evaluate("window.scrollTo(0, 0)")
    wait(page, 400)
    assert page.locator(".xm-layer").count() == 1, "decorations should return with the hero"
    assert caps_visible() == [True]

    # The header switch still works and remembers the choice.
    page.click(".xm-toggle")
    assert page.locator(".xm-layer").count() == 0
    page.click(".xm-toggle")
    assert page.locator(".xm-layer").count() == 1

    # Without these options the defaults are unchanged: floating switch, no scope.
    page.evaluate("h.destroy(); window.h = XmasMode.init({ force: true });")
    wait(page)
    pos = page.evaluate("getComputedStyle(document.querySelector('.xm-toggle')).position")
    assert pos == "fixed", pos
    page.evaluate("window.scrollTo(0, 1600)")
    wait(page, 300)
    assert page.locator(".xm-layer").count() == 1

    # Caps follow elements that move without scrolling (an entrance animation).
    page2 = browser.new_page(viewport={"width": 600, "height": 600})
    page2.set_content("""<!doctype html><style>
      @keyframes arrive { from { transform: translateY(160px); opacity: 0 } to { transform: none } }
      body{margin:0} .b{display:block;width:240px;height:48px;margin:200px 40px;background:#f60;
      animation: arrive .6s ease-out .1s both}</style>
      <a class="b" data-xmas-cap href="#">Go</a><script>%s</script>
      <script>XmasMode.init({ force: true, snow: false, lights: false, toggle: false });</script>""" % JS)
    page2.wait_for_timeout(60)  # still invisible: the cap must not show yet
    early = page2.evaluate("document.querySelector('.xm-cap').style.display")
    assert early == "none", f"cap showed before its element faded in ({early!r})"
    page2.wait_for_timeout(1200)
    gap = page2.evaluate("""() => document.querySelector('.xm-cap').getBoundingClientRect().bottom
        - document.querySelector('.b').getBoundingClientRect().top""")
    assert 0 <= gap <= 14, f"cap should end on the button's top edge, gap={gap}"
    assert page2.evaluate("document.querySelector('.xm-cap').style.opacity") == ""
    page2.close()

    assert not errors, errors
    browser.close()
print("Option checks passed")
