"""Run from the repo root with a local server, or pass a deployed URL."""
import sys
from playwright.sync_api import sync_playwright

url = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000/"
with sync_playwright() as pw:
    browser = pw.chromium.launch()
    for width in (1440, 390):
        page = browser.new_page(viewport={"width": width, "height": 920},
                                permissions=["clipboard-write", "clipboard-read"])
        errors = []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.goto(url)
        frame = page.frame_locator("iframe")
        assert frame.locator(".xm-cap").count() == 2
        for key, layer in (("hat","hat"), ("caps","cap"), ("lights","lights"), ("snow","snow")):
            page.click("#" + key)
            assert not frame.locator(".xm-" + layer).count()
            page.click("#" + key)
            assert frame.locator(".xm-" + layer).count()
        page.click("#enabled")
        assert not frame.locator(".xm-layer").count()
        page.click("#enabled")
        page.click("#app")
        frame.locator("nav").wait_for()
        page.click("#theme")
        page.click("text=Heavy")
        page.click("#copy")
        page.get_by_text("Copied ✓").wait_for()
        assert "heavy snowfall" in page.evaluate("navigator.clipboard.readText()")
        page.click("#reset")
        frame.locator(".top").wait_for()
        page.emulate_media(reduced_motion="reduce")
        page.locator("#motion").wait_for()
        assert not frame.locator(".xm-snow").count()
        page.click("#install")
        assert "npx skills add" in page.inner_text("pre")
        page.keyboard.press("Escape")
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        assert not errors, errors
        page.close()
        print(width, "passed")
