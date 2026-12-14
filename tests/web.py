"""Run with python3 tests/web.py after installing Playwright and Chromium."""
from pathlib import Path
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
demo = (root / "examples/web-demo/index.html").as_uri()
script = (root / "skills/xmas-mode/references/web/xmas-mode.js").read_text()
with sync_playwright() as pw:
    browser = pw.chromium.launch()
    page = browser.new_page(viewport={"width": 375, "height": 812}, timezone_id="UTC")
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.goto((root / "skills/xmas-mode/references/web/example.html").as_uri())
    page.wait_for_url(demo)
    assert page.locator(".xm-cap").count() == 2
    assert page.locator(".xm-layer").get_attribute("aria-hidden") == "true"
    page.click("#theme")
    assert page.locator("#theme").get_attribute("aria-pressed") == "true"
    page.emulate_media(reduced_motion="reduce")
    page.wait_for_selector(".xm-snow", state="detached")
    assert page.locator(".xm-bulb").first.evaluate("n => getComputedStyle(n).animationName") == "none"
    page.emulate_media(reduced_motion="no-preference")
    page.wait_for_selector(".xm-snow")
    page.evaluate("window.scrollTo({top:300, behavior:'instant'})")
    page.wait_for_function("""() => Math.abs(document.querySelector('.xm-cap').getBoundingClientRect().top
        - document.querySelector('[data-xmas-cap]').getBoundingClientRect().top + 14) < 1""")
    page.click(".xm-toggle")
    page.reload()
    assert not page.locator(".xm-layer").count()
    page.click(".xm-toggle")
    page.goto(demo + "?xmas=off")
    assert not page.locator(".xm-toggle,.xm-layer").count()
    # A query-string opt-out wins over the demo's forced preview.
    assert not page.evaluate("XmasMode.init({force:true}).enabled")
    page.goto(demo)
    page.evaluate("""() => {
        let old = XmasMode.init({force:true});
        window.current = XmasMode.init({force:true});
        old.enable();
    }""")
    assert page.locator(".xm-layer").count() == 1
    page.evaluate("current.destroy()")
    assert not page.locator(".xm-toggle,.xm-layer").count()
    # Date checks use the device timezone and include both endpoints.
    assert page.evaluate("""() => [[11,30], [12,1], [1,6], [1,7]].map(
        ([m,d]) => XmasMode.isInSeason({}, new Date(2026, m-1, d))
    )""") == [False, True, True, False]
    page.evaluate("""() => {
        window.current = XmasMode.init({force:true, snow:false, caps:false, hat:false});
    }""")
    assert page.locator(".xm-lights").count() == 1
    assert not page.locator(".xm-snow,.xm-hat,.xm-cap").count()
    page.evaluate("current.destroy()")
    page.clock.install(time="2027-01-06T23:59:50Z")
    page.clock.pause_at("2027-01-06T23:59:59Z")
    page.evaluate("XmasMode.init(); void 0")
    assert page.locator(".xm-layer").count() == 1
    page.clock.fast_forward(2000)
    assert not page.locator(".xm-toggle,.xm-layer").count()
    page.set_content("<head><script>" + script.replace("</script>", "<\\/script>") + "</script><script>const a=XmasMode.init({force:true});a.destroy()</script></head><body></body>")
    assert not page.locator(".xm-toggle,.xm-layer").count()
    assert not errors, errors
    browser.close()
    print("Web checks passed")
