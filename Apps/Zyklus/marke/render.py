"""Rendert die Symbol-Entwürfe (1024 px und 60 px) und zwei Startbildschirm-Attrappen.
Aufruf: python3 icons.py && python3 render.py  (braucht Playwright für Python mit Chromium)."""
import base64
import os
from playwright.sync_api import sync_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
LABELS = {1: "Calendula", 2: "Prevista", 3: "Ciclara"}  # nur Längenprobe der Beschriftung


def uri(path):
    return "data:image/svg+xml;base64," + base64.b64encode(open(path, "rb").read()).decode()


def page_html(body, bg):
    return (f"<!doctype html><html><head><meta charset=utf-8><style>html,body{{margin:0;padding:0;background:{bg}}}"
            f"img{{display:block}}</style></head><body>{body}</body></html>")


def homescreen(dark):
    sfx = "-dunkel" if dark else ""
    wall = ("linear-gradient(160deg,#2B323C 0%,#15181D 60%,#0B0C0E 100%)" if dark
            else "linear-gradient(160deg,#B9C6D3 0%,#D9D4CB 55%,#E9E1D3 100%)")
    ph = ["#8E8E93", "#A2A2A7", "#7C7C82", "#B0B0B5"] if not dark else ["#3A3A3C", "#48484A", "#2C2C2E", "#545456"]

    def cell(inner, label):
        return (f'<div class=c><div class=i>{inner}</div><div class=l>{label}</div></div>')

    cells = []
    order = ["p", 1, "p", "p", "p", "p", 2, "p", 3, "p", "p", "p", "p", "p", "p", "p"]
    k = 0
    for o in order:
        if o == "p":
            cells.append(cell(f'<div style="width:60px;height:60px;background:{ph[k % 4]}"></div>', "App"))
            k += 1
        else:
            cells.append(cell(f'<img src="{uri(os.path.join(HERE, f'logo-{o}{sfx}.svg'))}" width=60 height=60>', LABELS[o]))
    dock = "".join(f'<div class=i><div style="width:60px;height:60px;background:{ph[j]}"></div></div>' for j in range(4))
    css = f"""
    body{{width:390px;height:844px;background:{wall};font-family:-apple-system,'Helvetica Neue',Arial,sans-serif;
      position:relative;overflow:hidden}}
    .t{{position:absolute;top:14px;left:32px;right:28px;display:flex;justify-content:space-between;color:#fff;font-weight:600;font-size:16px}}
    .g{{position:absolute;top:76px;left:27px;right:27px;display:grid;grid-template-columns:repeat(4,60px);
      justify-content:space-between;row-gap:28px}}
    .c{{width:60px;display:flex;flex-direction:column;align-items:center}}
    .i{{width:60px;height:60px;border-radius:13.5px;overflow:hidden}}
    .l{{margin-top:5px;font-size:11.5px;color:#fff;white-space:nowrap;text-shadow:0 0 3px rgba(0,0,0,.35)}}
    .d{{position:absolute;bottom:20px;left:14px;right:14px;height:92px;border-radius:32px;
      background:{'rgba(60,60,64,.55)' if dark else 'rgba(255,255,255,.35)'};display:flex;justify-content:space-around;align-items:center}}
    .s{{position:absolute;bottom:126px;left:0;right:0;text-align:center;color:#fff;font-size:12px;opacity:.8}}
    """
    return (f"<!doctype html><html><head><meta charset=utf-8><style>html,body{{margin:0}}{css}</style></head><body>"
            f"<div class=t><span>9:41</span><span>●●● ▮</span></div><div class=g>{''.join(cells)}</div>"
            f"<div class=s>Suchen</div><div class=d>{dock}</div></body></html>")


with sync_playwright() as p:
    b = p.chromium.launch()
    for n in (1, 2, 3):
        for sfx in ("", "-dunkel"):
            svgp = os.path.join(HERE, f"logo-{n}{sfx}.svg")
            for size, name in ((1024, f"logo-{n}{sfx}.png"), (60, f"logo-{n}{sfx}-60.png")):
                pg = b.new_page(viewport={"width": size, "height": size})
                pg.set_content(page_html(f'<img src="{uri(svgp)}" width={size} height={size}>', "#000"))
                pg.wait_for_timeout(100)
                pg.screenshot(path=os.path.join(HERE, name))
                pg.close()
    for dark, name in ((False, "homescreen-hell.png"), (True, "homescreen-dunkel.png")):
        pg = b.new_page(viewport={"width": 390, "height": 844}, device_scale_factor=3)
        pg.set_content(homescreen(dark))
        pg.wait_for_timeout(200)
        pg.screenshot(path=os.path.join(HERE, name))
        pg.close()
    b.close()
print("ok")
