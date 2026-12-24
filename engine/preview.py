"""Stills from a toon3d story without rendering it: python3 engine/preview.py work/<dir> 2,7.5,11 [render width]
Prints seconds per frame, page errors and off-frame subjects; writes work/<dir>/prev_<t>.jpg and prev_sheet.jpg."""
import json, os, pathlib, subprocess, sys, time
from playwright.sync_api import sync_playwright
R = pathlib.Path(__file__).resolve().parent
d = pathlib.Path(sys.argv[1]).resolve(); ts = sys.argv[2].split(","); q = sys.argv[3] if len(sys.argv) > 3 else None
TL = json.load(open(d / "timeline.json"))
sys.path.insert(0, str(R)); import build
page = build.toon_page(d, TL)
with sync_playwright() as p:
    b = p.chromium.launch(args=["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"]); pg = b.new_page(viewport={"width": 1080, "height": 1920})
    pg.set_default_timeout(100000)
    pg.on("pageerror", lambda e: print("PAGE ERROR:", e, flush=True)); pg.on("console", lambda m: m.type == "error" and print("CONSOLE:", m.text[:1500], flush=True))
    if q: pg.add_init_script(f"window.W3Q={q}")
    pg.goto(page.as_uri()); pg.evaluate("tl=>{window.TL=tl}", TL); pg.wait_for_function("window.READY===true"); a = time.time(); pg.evaluate("renderAt(0)"); pg.wait_for_function("!W3.ready||W3.ready()"); pg.evaluate("renderAt(0)"); pg.screenshot(type="jpeg"); print("first frame", round(time.time() - a, 1), flush=True)
    for t in ts:
        a = time.time(); pg.evaluate(f"renderAt({t})"); pg.screenshot(path=str(d / f"prev_{t}.jpg"), type="jpeg", quality=92); a1 = time.time()
        pg.evaluate(f"renderAt({float(t) + .034})"); pg.screenshot(type="jpeg"); print(t, "first", round(a1 - a, 2), "next", round(time.time() - a1, 2), flush=True)
    print("OFF-FRAME at", pg.evaluate("JSON.stringify(window.W3MISS||[])")); b.close()
fs = [str(d / f"prev_{t}.jpg") for t in ts]
subprocess.run(["montage", *fs, "-tile", f"{min(4, len(fs))}x", "-geometry", "540x960+6+6", str(d / "prev_sheet.jpg")])
