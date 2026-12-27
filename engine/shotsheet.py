"""QA by eye, every shot: python3 engine/shotsheet.py work/<dir>          stills from the engine before rendering (2 per shot, 540 px)
                          python3 engine/shotsheet.py work/<dir> final    frames from the finished MP4 at 400 px, 15 per page
Writes sheet*.jpg in the reel folder. LOOK at every page at full size and list the bugs before fixing."""
import json, subprocess, sys, pathlib, math
R = pathlib.Path(__file__).resolve().parent; d = pathlib.Path(sys.argv[1]).resolve(); fin = len(sys.argv) > 2; b = json.load(open(d / "timeline.json"))["bg"]; ts = []
for i, x in enumerate(b[:-1]):
    L = b[i + 1]["start"] - x["start"]; ts += [(x["scene"], round(x["start"] + L * k, 2)) for k in ((.2, .5, .85) if L > 2.4 or fin else (.25, .8))]
if not fin: subprocess.run([sys.executable, str(R / "preview.py"), str(d), ",".join(str(t) for _, t in ts), "540"], check=True)
for i, (s, t) in enumerate(ts):
    src = ["-ss", str(t), "-i", str(d / f"{d.name}.mp4")] if fin else ["-i", str(d / f"prev_{t}.jpg")]
    subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", *src, "-frames:v", "1", "-vf", f"scale=400:-1,drawtext=text='{s} {t}':x=6:y=690:fontsize=20:fontcolor=yellow:box=1:boxcolor=black", str(d / f"q_{i:03d}.jpg")], check=True)
for f in d.glob("sheet*.jpg"): f.unlink()
for p in range(math.ceil(len(ts) / 15)): subprocess.run(["montage", *[str(d / f"q_{i:03d}.jpg") for i in range(p * 15, min(len(ts), p * 15 + 15))], "-tile", "5x3", "-geometry", "+2+2", str(d / f"sheet{p}.jpg")], check=True); print(d / f"sheet{p}.jpg")
for f in d.glob("q_*.jpg"): f.unlink()
