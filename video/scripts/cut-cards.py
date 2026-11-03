"""
Cuts one animated clip per card out of the full-page captures that
`capture-flows.mjs anim:pages` writes (public/anim/<route>/NNNN.jpg plus
<route>.json card boxes). Each card becomes public/anim/clips/<route>-<n>.mp4
(60fps, its draw-in animation) and <route>-<n>.png (its settled last frame).

  python3 scripts/cut-cards.py        # needs Pillow
"""
import glob
import json
import os
import shutil
import subprocess
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANIM = os.path.join(ROOT, "public", "anim")
CLIPS = os.path.join(ANIM, "clips")
FF = os.path.join(ROOT, "node_modules", "@remotion", "compositor-darwin-arm64")
SCALE = 2  # the capture's deviceScaleFactor

os.makedirs(CLIPS, exist_ok=True)
for meta in sorted(glob.glob(os.path.join(ANIM, "*.json"))):
    route = os.path.basename(meta)[:-5]
    data = json.load(open(meta))
    frames = sorted(glob.glob(os.path.join(ANIM, route, "*.jpg")))
    if not frames:
        continue
    first = Image.open(frames[0])
    W, H = first.size
    n = 0
    for b in data["boxes"]:
        x, y, w, h = (round(v * SCALE) for v in (b["x"], b["y"], b["w"], b["h"]))
        if w < 400 or h < 180 or y + h > H or x + w > W:
            continue
        w -= w % 2
        h -= h % 2
        name = f"{route}-{n}"
        n += 1
        tmp = os.path.join(CLIPS, "_" + name)
        os.makedirs(tmp, exist_ok=True)
        last = None
        for i, f in enumerate(frames):
            last = Image.open(f).crop((x, y, x + w, y + h))
            last.save(os.path.join(tmp, f"{i:04d}.jpg"), quality=95)
        subprocess.run(
            [os.path.join(FF, "ffmpeg"), "-y", "-loglevel", "error", "-framerate", "60", "-i", os.path.join(tmp, "%04d.jpg"),
             "-c:v", "libx264", "-crf", "12", "-pix_fmt", "yuv420p", os.path.join(CLIPS, name + ".mp4")],
            check=True, env={**os.environ, "DYLD_LIBRARY_PATH": FF})
        shutil.rmtree(tmp)
        last.save(os.path.join(CLIPS, name + ".png"))
    print(f"  {route}: {n} clips", file=sys.stderr)
