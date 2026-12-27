"""Full-quality render of one reel on all cores, resumable: python3 engine/render2.py work/<dir> (repeat until it prints 'wrote'). The audio + timeline must exist (PREVIEW run of build.py)."""
import json, os, pathlib, subprocess, sys, time, shutil
R = pathlib.Path(__file__).resolve().parent; sys.path.insert(0, str(R)); import build
d = pathlib.Path(sys.argv[1]).resolve(); TL = json.load(open(d / "timeline.json")); N = int(TL["duration"] * build.FPS); F = d / "frames"; F.mkdir(exist_ok=True); n = os.cpu_count(); t0 = time.time(); LIM = 555
if len(sys.argv) > 2:
    k = int(sys.argv[2]); from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b = p.chromium.launch(args=["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--allow-file-access-from-files"]); pg = b.new_page(viewport={"width": 1080, "height": 1920}); pg.set_default_timeout(100000); pg.on("pageerror", lambda e: print("PAGE ERROR:", e, flush=True))
        pg.goto((R / f"_reel_{d.name}.html").as_uri()); pg.evaluate("tl=>{window.TL=tl}", TL); pg.wait_for_function("window.READY===true"); pg.evaluate("renderAt(0)"); pg.wait_for_timeout(800); pg.wait_for_function("!W3.ready||W3.ready()"); pg.evaluate("renderAt(0)")
        for i in range(k, N, n):
            f = F / f"{i:05d}.jpg"
            if f.exists(): continue
            if time.time() - t0 > LIM: break
            pg.evaluate(f"renderAt({i / build.FPS})"); q = F / f"{i:05d}.tmp"; q.write_bytes(pg.screenshot(type="jpeg", quality=92)); q.rename(f)
        b.close()
    sys.exit()
build.toon_page(d, TL); ps = [subprocess.Popen([sys.executable, __file__, str(d), str(k)]) for k in range(n)]; [p.wait() for p in ps]; done = len(list(F.glob("*.jpg"))); print(done, "of", N, "frames")
if done >= N:
    out = d / f"{d.name}.mp4"; subprocess.run(["ffmpeg", "-nostdin", "-y", "-v", "error", "-framerate", str(build.FPS), "-i", str(F / "%05d.jpg"), "-i", str(d / "vo.wav"), "-c:v", "libx264", "-preset", "fast", "-crf", "21", "-maxrate", "9M", "-bufsize", "18M", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(out)], check=True); shutil.rmtree(F); print("wrote", out)
