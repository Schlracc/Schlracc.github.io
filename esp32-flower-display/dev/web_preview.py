# -*- coding: utf-8 -*-
"""
web_preview.py  -  play the ESP32 flower scenes in your web browser.

Renders every scene with flower_preview.py (the Python copy of the firmware's
drawing code) into animated GIFs, writes a small viewer page, then serves it
on http://localhost:8765 and opens your browser.

    python web_preview.py            # render, serve and open the browser
    python web_preview.py --no-serve # only render into dev/web/

Needs numpy, matplotlib and pillow, e.g.
    uv run --with numpy --with matplotlib --with pillow web_preview.py
"""
import argparse
import http.server
import json
import os
import socketserver
import sys
import webbrowser

import matplotlib
matplotlib.use("Agg")          # no pop-up windows while rendering
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import flower_preview as fp  # noqa: E402

FRAME_MS = 80                  # same as FRAME_MS in config.h
SCALE = 2                      # GIF pixels per screen pixel

PAGE = r"""<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Flower display preview</title>
<style>
 :root{--bg:#1d1f24;--case:#e8e4dc;--ink:#f2f2f2;--dim:#9aa0aa}
 body{margin:0;min-height:100vh;display:flex;flex-direction:column;align-items:center;
      justify-content:center;background:var(--bg);color:var(--ink);font:15px system-ui,sans-serif;gap:18px}
 .case{background:var(--case);padding:22px 26px;border-radius:14px;box-shadow:0 10px 40px #0008;position:relative}
 .screen{display:block;width:640px;max-width:calc(100vw - 100px);aspect-ratio:4/3;image-rendering:pixelated;
         background:#000;border-radius:3px}
 .btn{position:absolute;top:-12px;right:70px;width:26px;height:12px;border-radius:4px 4px 0 0;
      background:#222;border:none;cursor:pointer}
 .btn:active{top:-9px;height:9px}
 h1{font-size:20px;margin:0}
 .row{display:flex;gap:10px;align-items:center;flex-wrap:wrap;justify-content:center}
 button.ctl{background:#2d3139;color:var(--ink);border:1px solid #444a55;border-radius:8px;padding:8px 14px;cursor:pointer;font:inherit}
 button.ctl:hover{background:#383d47}
 .hint{color:var(--dim);font-size:13px}
 .thumbs{display:grid;grid-template-columns:repeat(6,1fr);gap:8px;max-width:760px;padding:0 16px}
 .thumbs img{width:100%;border-radius:4px;cursor:pointer;opacity:.6;image-rendering:pixelated}
 .thumbs img.on{opacity:1;outline:2px solid #d97757}
</style></head><body>
<h1 id="name"></h1>
<div class="case"><button class="btn" id="hw" title="The case button: click = next, hold = slideshow"></button>
 <img class="screen" id="screen" alt="display"></div>
<div class="row">
 <button class="ctl" id="prev">&larr; Prev</button>
 <button class="ctl" id="next">Next &rarr;</button>
 <button class="ctl" id="slide">Slideshow: off</button>
</div>
<div class="hint">Space / arrow keys or the little black button on the case. Hold it for 0.7 s to toggle the slideshow, as on the real thing.</div>
<div class="thumbs" id="thumbs"></div>
<script>
const SCENES = __SCENES__;
let i = 0, slide = false, timer = null;
const $ = id => document.getElementById(id);
SCENES.forEach((s, k) => { const t = document.createElement('img'); t.src = s.still; t.title = s.name;
  t.onclick = () => show(k); $('thumbs').appendChild(t); });
function show(k){ i = (k + SCENES.length) % SCENES.length; $('screen').src = SCENES[i].gif;
  $('name').textContent = (i+1) + '/' + SCENES.length + '  ' + SCENES[i].name;
  [...$('thumbs').children].forEach((t, n) => t.classList.toggle('on', n === i));
  if (slide) { clearInterval(timer); timer = setInterval(() => show(i+1), 20000); } }
function toggleSlide(){ slide = !slide; $('slide').textContent = 'Slideshow: ' + (slide ? 'on' : 'off');
  clearInterval(timer); if (slide) timer = setInterval(() => show(i+1), 20000); }
$('prev').onclick = () => show(i-1); $('next').onclick = () => show(i+1); $('slide').onclick = toggleSlide;
let down = 0, longDone = false, lt = null;
$('hw').onpointerdown = () => { down = Date.now(); longDone = false; lt = setTimeout(() => { longDone = true; toggleSlide(); }, 700); };
$('hw').onpointerup = () => { clearTimeout(lt); if (!longDone) show(i+1); };
addEventListener('keydown', e => { if (e.key === ' ' || e.key === 'ArrowRight') { e.preventDefault(); show(i+1); }
  if (e.key === 'ArrowLeft') show(i-1); });
show(0);
</script></body></html>
"""


def to_pil(img):
    a = np.asarray(img)
    if a.dtype != np.uint8:
        a = (np.clip(a, 0, 1) * 255).astype(np.uint8) if a.max() <= 1.0 else a.astype(np.uint8)
    im = Image.fromarray(a[..., :3])
    return im.resize((im.width * SCALE, im.height * SCALE), Image.NEAREST)


def build(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    scenes = []
    for k, (name, _) in enumerate(fp.SCENES):
        frames = [to_pil(fp.render(k, f)) for f in range(fp.LOOP)]
        gif = f"scene_{k+1:02d}.gif"
        still = f"scene_{k+1:02d}.png"
        frames[0].save(os.path.join(out_dir, gif), save_all=True, append_images=frames[1:],
                       duration=FRAME_MS, loop=0, optimize=False, disposal=1)
        frames[30].save(os.path.join(out_dir, still))
        scenes.append({"name": name, "gif": gif, "still": still})
        print(f"  rendered {k+1:2d}/{len(fp.SCENES)}  {name}")
    with open(os.path.join(out_dir, "index.html"), "w", encoding="utf-8") as fh:
        fh.write(PAGE.replace("__SCENES__", json.dumps(scenes)))
    return out_dir


def serve(out_dir, port, open_browser):
    os.chdir(out_dir)
    handler = http.server.SimpleHTTPRequestHandler
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer(("127.0.0.1", port), handler) as httpd:
        url = f"http://localhost:{port}/"
        print(f"Serving {url}  (Ctrl+C to stop)")
        if open_browser:
            webbrowser.open(url)
        httpd.serve_forever()


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(HERE, "web"))
    ap.add_argument("--port", type=int, default=8765)
    ap.add_argument("--no-serve", action="store_true")
    ap.add_argument("--no-browser", action="store_true")
    a = ap.parse_args()
    print("Rendering scenes...")
    build(a.out)
    if not a.no_serve:
        serve(a.out, a.port, not a.no_browser)
