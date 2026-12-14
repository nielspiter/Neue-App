import math

P = "#0E8A7D"; B = "#2D6BE0"; G = "#E3A82B"; GT = "#8A5A00"; T = "#14201F"; N = "#55605F"; BG = "#F3F7F7"; BR = "#E2EAEA"
GRAD = "linear-gradient(135deg,#0E8A7D,#2D6BE0)"
SH = "0 6px 18px rgba(14,40,40,.10)"
CARD = f"background:#FFFFFF;border:1px solid {BR};border-radius:18px;box-shadow:{SH};box-sizing:border-box"
FONT = "Nunito, system-ui, sans-serif"

def ic(name, color=T, s=18, sw=2):
    d = {
        "home": '<path d="M4 11l8-7 8 7v9H4z"/>',
        "grid": '<rect x="4" y="4" width="6.5" height="6.5" rx="1.5"/><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.5"/><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.5"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.5"/>',
        "cam": '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>',
        "chart": '<path d="M5 19v-7M12 19V5M19 19v-10"/>',
        "user": '<circle cx="12" cy="8" r="4"/><path d="M4 20c1-4 4-6 8-6s7 2 8 6"/>',
        "chev": '<path d="M9 5l7 7-7 7"/>',
        "shield": '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/>',
        "globe": '<circle cx="12" cy="12" r="8"/><path d="M4 12h16M12 4c3 3 3 13 0 16M12 4c-3 3-3 13 0 16"/>',
        "euro": '<path d="M17 7a6 6 0 100 10M5 10h8M5 14h8"/>',
        "link": '<path d="M10 14a4 4 0 005.6 0l3-3a4 4 0 00-5.6-5.6l-1 1M14 10a4 4 0 00-5.6 0l-3 3a4 4 0 005.6 5.6l1-1"/>',
        "info": '<circle cx="12" cy="12" r="8"/><path d="M12 11v5M12 8v.5"/>',
        "bolt": '<path d="M13 3L5 14h6l-1 7 8-11h-6z"/>',
        "check": '<path d="M5 12l5 5 9-10"/>',
        "bag": '<path d="M5 8h14l-1 12H6zM9 8V6a3 3 0 016 0v2"/>',
        "plus": '<path d="M12 5v14M5 12h14"/>',
        "swap": '<path d="M7 7h11l-3-3M17 17H6l3 3"/>',
        "bell": '<path d="M6 17V11a6 6 0 0112 0v6l1.5 2h-15zM10 21h4"/>',
        "tag": '<path d="M4 4h8l8 8-8 8-8-8z"/><circle cx="8.5" cy="8.5" r="1.3"/>',
        "heart": '<path d="M12 20s-7-4.5-7-10a4 4 0 017-2.5A4 4 0 0119 10c0 5.5-7 10-7 10z"/>',
    }[name]
    return f'<svg aria-hidden="true" width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{color}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" style="flex:none">{d}</svg>'

def star(cx, cy, r, fill):
    pts = []
    for i in range(10):
        rr = r if i % 2 == 0 else r * 0.42
        a = -math.pi / 2 + i * math.pi / 5
        pts.append(f"{cx + rr * math.cos(a):.1f},{cy + rr * math.sin(a):.1f}")
    return f'<polygon points="{" ".join(pts)}" fill="{fill}"/>'

TINT = {"p": "#CFE9E6", "b": "#D6E2FA", "g": "#F7E4B3", "n": "#E4EAEA"}
DARK = {"p": P, "b": B, "g": "#C48A12", "n": "#8A9594"}

def card(w, hue="p", beam=False, holo=False):
    h = round(w * 1.4)
    t = TINT[hue]; d = DARK[hue]
    s = w / 60.0
    o = f'<svg aria-hidden="true" width="{w}" height="{h}" viewBox="0 0 60 84" style="flex:none;display:block">'
    o += f'<rect x="1" y="1" width="58" height="82" rx="5" fill="#FFFFFF" stroke="{d}" stroke-width="2"/>'
    o += f'<rect x="5" y="12" width="50" height="42" rx="3" fill="{t}"/>'
    o += f'<circle cx="21" cy="25" r="6" fill="{d}" opacity=".85"/><path d="M5 54L22 36l11 12 8-8 14 14z" fill="{d}" opacity=".55"/>'
    if holo:
        o += '<path d="M5 20L30 54M16 12L45 54M34 12L55 40" stroke="#FFFFFF" stroke-width="3" opacity=".45"/>'
    o += f'<rect x="5" y="5" width="30" height="4" rx="2" fill="{d}" opacity=".8"/>'
    o += f'<rect x="5" y="59" width="50" height="8" rx="4" fill="{d}"/>'
    o += f'<rect x="5" y="71" width="36" height="3" rx="1.5" fill="{d}" opacity=".35"/><rect x="5" y="76" width="24" height="3" rx="1.5" fill="{d}" opacity=".25"/>'
    o += '</svg>'
    return o

def coin(d, metal="n", txt="2", back=False):
    fill = {"n": "#C9D3D3", "k": "#D9A27A", "s": "#DDE4E8"}[metal]
    rim = {"n": "#8A9594", "k": "#A5693F", "s": "#8E9AA2"}[metal]
    c = d / 2
    o = f'<svg aria-hidden="true" width="{d}" height="{d}" viewBox="0 0 80 80" style="flex:none;display:block">'
    o += f'<circle cx="40" cy="40" r="38" fill="{fill}" stroke="{rim}" stroke-width="3"/><circle cx="40" cy="40" r="31" fill="none" stroke="{rim}" stroke-width="1.5" stroke-dasharray="2 3"/>'
    if back:
        o += star(40, 40, 15, rim) + f'<path d="M22 58q18 8 36 0" stroke="{rim}" stroke-width="2.5" fill="none"/>'
    else:
        o += f'<text x="40" y="49" text-anchor="middle" font-family="Nunito, system-ui, sans-serif" font-weight="900" font-size="28" fill="{rim}">{txt}</text>' + star(40, 20, 5, rim)
    o += '</svg>'
    return o

def verdict(kind, big=False):
    m = {"wert": (G, T, "Wertvoll"), "paar": (P, "#FFFFFF", "Ein paar Euro"), "klein": ("#DCE3E3", "#3F4B4A", "Kleinkram")}[kind]
    fs = 14 if big else 10
    pad = "6px 14px" if big else "2px 8px"
    return f'<span style="display:inline-block;background:{m[0]};color:{m[1]};border-radius:999px;padding:{pad};font-size:{fs}px;font-weight:900;line-height:1.25;white-space:nowrap">{m[2]}</span>'

def btn(text, primary=True, extra="", icon=None):
    if primary:
        st = f"background:{GRAD};color:#FFFFFF;border:0"
        icc = "#FFFFFF"
    else:
        st = f"background:#FFFFFF;color:{P};border:1.5px solid {P}"
        icc = P
    i = ic(icon, icc, 14) if icon else ""
    return f'<button style="display:flex;align-items:center;justify-content:center;gap:6px;border-radius:999px;font-family:{FONT};font-weight:800;font-size:11px;padding:0 14px;height:36px;box-sizing:border-box;{st};{extra}">{i}{text}</button>'

def sb(dark=False):
    c = "#FFFFFF" if dark else T
    return f'<div style="display:flex;justify-content:space-between;height:22px;padding:8px 18px 0;font-size:9px;font-weight:800;color:{c};box-sizing:border-box"><span>9:41</span><span>5G</span></div>'

def title(t, sub=None, left=None):
    s = f'<div style="text-align:center;font-weight:900;font-size:16px;color:{T};padding:4px 16px 0;line-height:1.2">{t}</div>'
    if sub:
        s += f'<div style="text-align:center;font-size:10px;color:{N};margin-top:2px">{sub}</div>'
    return s

def root(inner, h=563, bg=BG):
    return f'<div style="position:relative;width:260px;height:{h}px;overflow:hidden;background:{bg};font-family:{FONT};font-size:11px;color:{T};box-sizing:border-box">{inner}</div>'

def menu(active=None, style=1, bottom=10, badge=False):
    items = [("start", "home", "Start"), ("sammlung", "grid", "Sammlung"), None, ("wert", "chart", "Wert"), ("profil", "user", "Profil")]
    o = f'<div style="position:absolute;left:10px;right:10px;bottom:{bottom}px;height:54px;background:#FFFFFF;border:1px solid {BR};border-radius:999px;box-shadow:0 8px 22px rgba(14,40,40,.16);display:flex;align-items:center;padding:0 6px;box-sizing:border-box">'
    for it in items:
        if it is None:
            if style == 3:
                o += '<div style="flex:none;width:58px"></div>'
            elif style == 2:
                o += f'<div style="flex:none;width:44px;height:44px;border-radius:50%;background:{GRAD};display:flex;align-items:center;justify-content:center;margin:0 2px">{ic("cam", "#FFFFFF", 22)}</div>'
            else:
                o += f'<div style="flex:none;width:50px;height:50px;border-radius:50%;background:{GRAD};border:4px solid #FFFFFF;box-shadow:0 6px 14px rgba(14,138,125,.40);display:flex;align-items:center;justify-content:center;margin:0 2px;margin-top:-14px;box-sizing:border-box">{ic("cam", "#FFFFFF", 22)}</div>'
            continue
        k, i, lab = it
        on = (k == active)
        col = P if on else N
        if style == 2:
            if on:
                o += f'<div style="flex:1.7;display:flex;align-items:center;justify-content:center;gap:4px;background:{P};border-radius:999px;height:36px;color:#FFFFFF;font-size:9px;font-weight:800">{ic(i, "#FFFFFF", 16)}<span>{lab}</span></div>'
            else:
                o += f'<div style="flex:1;display:flex;align-items:center;justify-content:center">{ic(i, N, 18)}</div>'
        else:
            bd = ""
            if badge and k == "sammlung":
                bd = f'<span style="position:absolute;top:-2px;right:6px;min-width:12px;height:12px;border-radius:6px;background:{G};color:{T};font-size:9px;font-weight:900;line-height:12px;text-align:center;padding:0 2px;box-sizing:border-box">3</span>'
            bgc = "background:#E1F2F0;" if on else ""
            o += f'<div style="flex:1;position:relative;display:flex;flex-direction:column;align-items:center;gap:1px;padding:4px 0;border-radius:18px;{bgc}color:{col};font-size:9px;font-weight:{900 if on else 700}">{ic(i, col, 18)}<span>{lab}</span>{bd}</div>'
    o += '</div>'
    if style == 3:
        o += f'<div style="position:absolute;left:101px;bottom:{bottom + 4}px;width:58px;height:58px;border-radius:50%;background:{GRAD};border:5px solid {BG};box-shadow:0 6px 14px rgba(14,138,125,.40);display:flex;align-items:center;justify-content:center;box-sizing:border-box">{ic("cam", "#FFFFFF", 24)}</div>'
    return o

def page(inner, active, style=1, pad_top=0):
    return root(sb() + inner + menu(active, style))

def sparkline():
    return ('<svg aria-hidden="true" width="228" height="64" viewBox="0 0 228 64"><path d="M0 52L28 48 56 50 84 38 112 40 140 28 168 24 196 14 228 8" fill="none" stroke="#0E8A7D" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>'
            '<path d="M0 52L28 48 56 50 84 38 112 40 140 28 168 24 196 14 228 8V64H0z" fill="#0E8A7D" opacity=".10"/><circle cx="228" cy="8" r="4" fill="#E3A82B" stroke="#FFFFFF" stroke-width="2"/></svg>')

def rarity(pos=0.78, w=None):
    return (f'<div><div style="display:flex;justify-content:space-between;font-size:9px;font-weight:700;color:{N};margin-bottom:4px"><span>gewöhnlich</span><span>selten</span><span>sehr selten</span></div>'
            f'<div style="position:relative;height:8px;border-radius:4px;background:#E2EAEA"><div style="position:absolute;left:0;top:0;bottom:0;width:{int(pos*100)}%;border-radius:4px;background:{P}"></div>'
            f'<div style="position:absolute;top:-4px;left:calc({int(pos*100)}% - 8px);width:16px;height:16px;border-radius:50%;background:#FFFFFF;border:3px solid {P};box-sizing:border-box;box-shadow:0 2px 5px rgba(14,40,40,.25)"></div></div></div>')

def row(inner, extra=""):
    return f'<div style="display:flex;align-items:center;gap:8px;{extra}">{inner}</div>'

def tx(a, b, aw=11, bw=9.5, ac=T, bc=N):
    return f'<div style="flex:1;min-width:0"><div style="font-size:{aw}px;font-weight:800;color:{ac};line-height:1.2">{a}</div><div style="font-size:{bw}px;color:{bc};line-height:1.25;margin-top:1px">{b}</div></div>'

def seg(a, b, ia=True):
    sa = f"background:{P};color:#FFFFFF" if ia else f"background:transparent;color:{N}"
    sbb = f"background:transparent;color:{N}" if ia else f"background:{P};color:#FFFFFF"
    return (f'<div style="display:flex;background:#E4ECEC;border-radius:999px;padding:3px;box-sizing:border-box">'
            f'<div style="flex:1;text-align:center;border-radius:999px;padding:5px 0;font-size:10px;font-weight:800;{sa}">{a}</div>'
            f'<div style="flex:1;text-align:center;border-radius:999px;padding:5px 0;font-size:10px;font-weight:800;{sbb}">{b}</div></div>')

def hint():
    return f'<div style="display:flex;gap:5px;align-items:flex-start;font-size:9px;line-height:1.35;color:{N}">{ic("shield", N, 11)}<span>Fotos werden nur zur Auswertung gesendet und nicht gespeichert.</span></div>'

M = []
def add(s, i, name, inner, h=563):
    M.append(f'<div class="mock" data-screen="{s}" data-idx="{i}" data-name="{name}" data-h="{h}">{inner}</div>')

# ---------------- S1 Startseite ----------------
# 1.1 Zwei Wege oben, grosser Kamera-Kreis
c = title("Kartenwert")
c += f'<div style="padding:10px 16px 0;display:flex;flex-direction:column;gap:8px">{seg("Bestimmen", "Zustand schätzen")}'
c += f'<div style="display:flex;justify-content:center;gap:6px"><span style="background:{P};color:#FFFFFF;border-radius:999px;padding:4px 12px;font-size:10px;font-weight:800">Karte</span><span style="background:#FFFFFF;border:1px solid {BR};color:{N};border-radius:999px;padding:4px 12px;font-size:10px;font-weight:800">Münze</span></div></div>'
c += f'<div style="display:flex;flex-direction:column;align-items:center;margin-top:16px"><div style="width:132px;height:132px;border-radius:50%;background:{GRAD};box-shadow:0 12px 26px rgba(14,138,125,.35);display:flex;align-items:center;justify-content:center;border:8px solid #FFFFFF;box-sizing:border-box">{ic("cam", "#FFFFFF", 54, 1.8)}</div>'
c += f'<div style="font-weight:900;font-size:15px;margin-top:10px">Karte fotografieren</div><div style="font-size:10px;color:{N};margin-top:2px">Foto rein, Wert raus</div></div>'
c += f'<div style="margin:14px 16px 0;{CARD};padding:10px 12px"><div style="font-size:9px;font-weight:800;color:{N};letter-spacing:.05em">MEINE SAMMLUNG</div>'
c += row(f'<div><div style="font-size:20px;font-weight:900;line-height:1.1">1.240 €</div><div style="font-size:9.5px;color:{N}">214 Stücke in 3 Ordnern</div></div><div style="flex:1"></div>{card(24, "p")}{card(24, "b")}{coin(32, "k", "2")}', "margin-top:4px")
c += '</div>'
c += f'<div style="padding:10px 16px 0">{hint()}</div>'
add(1, 1, "Kamera-Kreis in der Mitte", page(c, "start"))

# 1.2 Sucher-Karte
c = title("Kartenwert")
c += f'<div style="padding:10px 16px 0;display:flex;gap:6px"><button style="flex:1;height:34px;border-radius:999px;border:0;background:{GRAD};color:#FFFFFF;font-family:{FONT};font-weight:800;font-size:11px">Bestimmen</button><button style="flex:1;height:34px;border-radius:999px;border:1.5px solid {P};background:#FFFFFF;color:{P};font-family:{FONT};font-weight:800;font-size:11px">Zustand schätzen</button></div>'
c += f'<div style="margin:12px 16px 0;{CARD};padding:12px;display:flex;flex-direction:column;align-items:center">'
c += f'<div style="width:100%;height:196px;border-radius:14px;background:#E6EEEE;position:relative;display:flex;align-items:center;justify-content:center">'
c += f'<div style="position:absolute;inset:10px;border:2px dashed {P};border-radius:12px"></div>{card(104, "p", holo=True)}</div>'
c += f'<div style="font-size:10px;color:{N};margin:8px 0 8px;text-align:center">Karte oder Münze in den Rahmen legen</div>'
c += btn("Foto aufnehmen", True, "width:100%;height:40px;font-size:12px", "cam") + '</div>'
c += f'<div style="padding:12px 16px 0"><div style="display:flex;justify-content:space-between;font-size:10px;font-weight:800"><span>Zuletzt gefunden</span><span style="color:{B}">Alle ansehen</span></div>'
c += row(f'{card(34, "p")}{card(34, "b")}{card(34, "g")}{coin(48, "k", "2")}', "margin-top:8px;align-items:flex-end;gap:10px")
c += '</div>'
add(1, 2, "Sucher mit Rahmen", page(c, "start"))

# 1.3 Wert zuerst
c = f'<div style="padding:6px 16px 0;display:flex;justify-content:space-between;align-items:center"><div><div style="font-size:10px;color:{N};font-weight:700">Guten Tag</div><div style="font-weight:900;font-size:16px">Kartenwert</div></div><span style="background:#E1F2F0;color:{P};border-radius:999px;padding:4px 9px;font-size:9px;font-weight:800">3 Gratis heute</span></div>'
c += f'<div style="margin:10px 16px 0;{CARD};padding:12px 14px"><div style="font-size:9px;font-weight:800;color:{N};letter-spacing:.05em">GESAMTWERT SAMMLUNG</div><div style="font-size:30px;font-weight:900;line-height:1.1;margin-top:2px">1.240 €</div><div style="font-size:9.5px;color:{N};margin-top:2px">ca. · 214 Stücke · Schätzung ohne Gewähr</div></div>'
c += f'<div style="margin:12px 16px 0;display:flex;gap:8px">'
for t, s, i in (("Bestimmen", "Was ist das, was ist es wert?", "cam"), ("Zustand schätzen", "Ecken, Kanten, Oberfläche", "check")):
    bgc = f"background:{GRAD};color:#FFFFFF;border:0" if t == "Bestimmen" else f"background:#FFFFFF;color:{T};border:1px solid {BR};box-shadow:{SH}"
    cc = "#FFFFFF" if t == "Bestimmen" else P
    sc = "#FFFFFF" if t == "Bestimmen" else N
    c += f'<button style="flex:1;border-radius:18px;{bgc};padding:12px 10px;text-align:left;font-family:{FONT};height:96px;box-sizing:border-box;display:flex;flex-direction:column;justify-content:space-between">{ic(i, cc, 22)}<span><span style="display:block;font-weight:900;font-size:12px">{t}</span><span style="display:block;font-size:9px;color:{sc};margin-top:2px;line-height:1.25">{s}</span></span></button>'
c += '</div>'
c += f'<div style="padding:12px 16px 0;font-size:10px;font-weight:800">Zuletzt gefunden</div>'
for n, s, k, v in (("Glutfuchs", "Nebelküste 024/198", "wert", "38–55 €"), ("Moosling", "Nebelküste 112/198", "klein", "0,10–0,30 €")):
    c += f'<div style="margin:6px 16px 0;{CARD};padding:7px 10px;display:flex;align-items:center;gap:8px">{card(26, "p" if k == "wert" else "n")}{tx(n, s)}<div style="text-align:right"><div style="font-size:10px;font-weight:800">{v}</div>{verdict(k)}</div></div>'
add(1, 3, "Gesamtwert zuerst", page(c, "start"))

# ---------------- S2 Kernablauf ----------------
def steps(active):
    o = f'<div style="display:flex;align-items:center;justify-content:center;gap:6px;padding:8px 16px 0">'
    for i, t in enumerate(("Vorderseite", "Rückseite", "Prüfung"), 1):
        on = i == active; done = i < active
        bg = P if (on or done) else "#FFFFFF"
        col = "#FFFFFF" if (on or done) else N
        o += f'<span style="display:flex;align-items:center;gap:3px;font-size:9px;font-weight:{800 if on else 700};color:{T if on else N}"><span style="width:15px;height:15px;border-radius:50%;background:{bg};border:1px solid {P if (on or done) else BR};color:{col};text-align:center;line-height:13px;font-size:9px;font-weight:900;box-sizing:border-box">{i}</span>{t}</span>'
        if i < 3:
            o += f'<span style="width:10px;height:1px;background:{BR}"></span>'
    return o + '</div>'

# 2.1 Münze Rückseite
c = title("Münze bestimmen") + steps(2)
c += f'<div style="margin:10px 16px 0;height:240px;border-radius:18px;background:#1C2B2A;position:relative;overflow:hidden;display:flex;align-items:center;justify-content:center">'
c += f'<div style="position:absolute;width:156px;height:156px;border-radius:50%;border:3px solid #FFFFFF;box-sizing:border-box"></div>{coin(130, "k", back=True)}'
c += f'<span style="position:absolute;top:10px;left:50%;transform:translateX(-50%);background:{G};color:{T};border-radius:999px;padding:3px 10px;font-size:9px;font-weight:900;white-space:nowrap">Rückseite · wichtig bei Münzen</span>'
c += f'<div style="position:absolute;left:10px;bottom:10px;border-radius:8px;background:#FFFFFF;padding:3px;display:flex;flex-direction:column;align-items:center;font-size:9px;font-weight:800;color:{T}">{coin(30, "k", "2")}<span>Vorne ok</span></div></div>'
c += f'<div style="text-align:center;font-size:10px;color:{N};margin-top:8px;padding:0 20px;line-height:1.35">Münze flach hinlegen, Licht von der Seite, nicht blenden.</div>'
c += f'<div style="display:flex;justify-content:center;margin-top:10px"><div style="width:58px;height:58px;border-radius:50%;border:4px solid {P};box-sizing:border-box;display:flex;align-items:center;justify-content:center"><div style="width:40px;height:40px;border-radius:50%;background:{GRAD}"></div></div></div>'
add(2, 1, "Münze: Rückseite Pflicht", page(c, None))

# 2.2 Scan-Strahl
c = title("Prüfung läuft") + steps(3)
c += f'<div style="margin:12px auto 0;width:150px;height:210px;position:relative;{CARD};border-radius:14px;display:flex;align-items:center;justify-content:center;overflow:hidden">{card(124, "p", holo=True)}'
c += f'<div style="position:absolute;left:0;right:0;top:92px;height:4px;background:{P};box-shadow:0 0 14px 6px rgba(14,138,125,.45)"></div>'
c += f'<div style="position:absolute;left:0;right:0;top:0;height:92px;background:rgba(14,138,125,.08)"></div></div>'
c += f'<div style="text-align:center;font-weight:900;font-size:14px;margin-top:12px">Wir sehen genau hin</div><div style="text-align:center;font-size:10px;color:{N};margin-top:2px">Das dauert etwa 10 Sekunden</div>'
c += '<div style="margin:10px 22px 0;display:flex;flex-direction:column;gap:5px">'
for t, st in (("Karte erkannt", 1), ("Ausgabe gesucht", 1), ("Zustand geschätzt", 0), ("Preise verglichen", 0)):
    dot = f'<span style="width:14px;height:14px;border-radius:50%;background:{P if st else "#FFFFFF"};border:1.5px solid {P if st else BR};display:flex;align-items:center;justify-content:center;box-sizing:border-box">{ic("check", "#FFFFFF", 9, 3) if st else ""}</span>'
    c += row(f'{dot}<span style="font-size:10.5px;font-weight:{800 if st else 600};color:{T if st else N}">{t}</span>')
c += '</div>'
add(2, 2, "Scan-Strahl über der Karte", page(c, None))

# 2.3 Welche Ausgabe
c = title("Welche Ausgabe ist es?", "Wir sind nicht sicher. Bitte tippen.")
c += '<div style="padding:10px 16px 0;display:flex;flex-direction:column;gap:7px">'
opts = (("Deutsch · Holo", "Nebelküste 024/198", "38–55 €", True, "p"), ("Englisch · Holo", "Nebelküste 024/198", "30–48 €", False, "b"), ("Deutsch · ohne Holo", "Nebelküste 024/198", "6–10 €", False, "g"))
for a, b, v, on, h in opts:
    bd = f"border:2px solid {P}" if on else f"border:1px solid {BR}"
    rad = f'<span style="width:16px;height:16px;border-radius:50%;border:2px solid #B8C6C6;background:#FFFFFF;box-sizing:border-box"></span>'
    if on:
        rad = f'<span style="width:16px;height:16px;border-radius:50%;background:{P};display:flex;align-items:center;justify-content:center">{ic("check", "#FFFFFF", 10, 3)}</span>'
    c += f'<div style="background:#FFFFFF;{bd};border-radius:18px;box-shadow:{SH};padding:8px 10px;display:flex;align-items:center;gap:10px;box-sizing:border-box">{card(44, h, holo=("Holo" in a and "ohne" not in a))}{tx(a, b + "<br>Preis ca. " + v, 11.5, 9.5)}{rad}</div>'
c += '</div>'
c += f'<div style="padding:8px 16px 0;font-size:9.5px;color:{N};text-align:center;line-height:1.35">Keine passt? <span style="color:{B};font-weight:800">Selbst eintragen</span></div>'
c += f'<div style="padding:8px 16px 0">{btn("Diese Ausgabe nehmen", True, "width:100%;height:38px;font-size:12px")}</div>'
add(2, 3, "Drei Bild-Kacheln zur Wahl", page(c, None))

# ---------------- S3 Menüleiste (h=230) ----------------
def ghost():
    return f'<div style="position:absolute;left:16px;right:16px;top:12px;{CARD};height:58px;padding:8px 10px;display:flex;align-items:center;gap:8px"><div style="width:30px;height:40px;border-radius:5px;background:#CFE9E6"></div>{tx("Glutfuchs", "Nebelküste 024/198")}<div style="font-size:11px;font-weight:900">38–55 €</div></div>' \
           f'<div style="position:absolute;left:16px;right:16px;top:80px;{CARD};height:58px;padding:8px 10px;display:flex;align-items:center;gap:8px"><div style="width:30px;height:40px;border-radius:5px;background:#E4EAEA"></div>{tx("Moosling", "Nebelküste 112/198")}<div style="font-size:11px;font-weight:900">0,10 €</div></div>'

add(3, 1, "Pille mit Rundkopf-Knopf", root(ghost() + menu("sammlung", 1, 12), 230))

c = f'<div style="position:absolute;left:16px;right:16px;top:14px;{CARD};padding:10px 12px"><div style="font-size:9px;font-weight:800;color:{N}">GESAMTWERT</div><div style="font-size:24px;font-weight:900;line-height:1.1">1.240 €</div></div>'
c += f'<div style="position:absolute;left:0;right:0;bottom:68px;text-align:center;font-size:9px;font-weight:800;color:{N}">Nur das Aktive trägt Wort und Farbe</div>'
add(3, 2, "Aktiver Platz als Kapsel", root(c + menu("wert", 2, 12), 230))

c = f'<div style="position:absolute;left:16px;right:16px;top:12px;background:{G};color:{T};border-radius:18px;padding:8px 12px;display:flex;align-items:center;gap:8px;box-shadow:{SH}">{ic("bell", T, 16)}<span style="font-size:10.5px;font-weight:900;line-height:1.25">3 neue Funde in der Sammlung</span></div>'
c += f'<div style="position:absolute;left:16px;right:16px;top:60px;{CARD};height:48px;padding:8px 10px;display:flex;align-items:center;gap:8px"><div style="width:24px;height:32px;border-radius:5px;background:#D6E2FA"></div>{tx("5 Mark 1958 J", "Silber")}<div style="font-size:11px;font-weight:900">180–320 €</div></div>'
add(3, 3, "Kamera ragt aus der Pille", root(c + menu("start", 3, 12, badge=True), 230))

# ---------------- S4 Sammlung ----------------
# 4.1 Ordner
c = title("Meine Sammlung")
c += f'<div style="margin:10px 16px 0;{CARD};padding:12px 14px;display:flex;justify-content:space-between;align-items:center"><div><div style="font-size:9px;font-weight:800;color:{N};letter-spacing:.05em">GESAMTWERT</div><div style="font-size:26px;font-weight:900;line-height:1.1">1.240 €</div></div><div style="text-align:right"><div style="font-size:16px;font-weight:900">214</div><div style="font-size:9.5px;color:{N}">Stücke</div></div></div>'
c += '<div style="padding:10px 16px 0;display:flex;flex-direction:column;gap:8px">'
for n, s, v, cnt, h, ty in (("Nebelküste", "Karten · Set 198", "410 €", "96 Stück", "p", "c"), ("Deutsche Mark", "Münzen · 1950–1990", "560 €", "58 Stück", "n", "m"), ("Sonstiges", "Karten und Münzen", "270 €", "60 Stück", "g", "c")):
    th = f'<div style="position:relative;width:44px;height:44px;flex:none"><div style="position:absolute;left:0;top:6px;transform:rotate(-8deg)">{card(26, "b")}</div><div style="position:absolute;left:14px;top:2px;transform:rotate(6deg)">{card(26, h)}</div></div>' if ty == "c" else f'<div style="position:relative;width:44px;height:44px;flex:none"><div style="position:absolute;left:0;top:10px">{coin(30, "s", "5")}</div><div style="position:absolute;left:14px;top:4px">{coin(30, "k", "2")}</div></div>'
    c += f'<div style="{CARD};padding:10px 12px;display:flex;align-items:center;gap:10px">{th}{tx(n, s + " · " + cnt, 12, 9.5)}<div style="text-align:right"><div style="font-size:13px;font-weight:900">{v}</div>{ic("chev", N, 12)}</div></div>'
c += '</div>'
add(4, 1, "Ordner mit Summen", page(c, "sammlung"))

# 4.2 Raster 3x3
c = f'<div style="padding:4px 16px 0;text-align:center"><div style="font-weight:900;font-size:15px">Nebelküste</div><div style="font-size:9.5px;color:{N}">96 Karten · 410 €</div></div>'
c += f'<div style="padding:10px 16px 0;display:flex;justify-content:center"><div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;width:100%">'
vals = ("38–55 €", "0,20 €", "2 €", "12 €", "0,10 €", "5 €", "0,30 €", "1 €", "")
hues = "pbgpnbgpn"
for i in range(9):
    if i == 8:
        c += f'<div style="border:1.5px dashed #B8C6C6;border-radius:12px;height:116px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;color:{N};font-size:9px;font-weight:700;box-sizing:border-box">{ic("plus", N, 18)}<span>Frei</span></div>'
    else:
        c += f'<div style="background:#FFFFFF;border:1px solid {BR};border-radius:12px;box-shadow:0 3px 8px rgba(14,40,40,.08);height:116px;padding:6px 0;display:flex;flex-direction:column;align-items:center;justify-content:space-between;box-sizing:border-box">{card(50, hues[i], holo=(i == 0))}<span style="font-size:9.5px;font-weight:800">{vals[i]}</span></div>'
c += '</div></div>'
c += f'<div style="display:flex;justify-content:center;align-items:center;gap:8px;margin-top:10px">'
for i in range(5):
    c += f'<span style="width:{16 if i == 0 else 6}px;height:6px;border-radius:3px;background:{P if i == 0 else "#B8C6C6"}"></span>'
c += f'<span style="font-size:9.5px;color:{N};font-weight:700">Seite 1 von 11</span></div>'
add(4, 2, "Ordnerseite zu je neun", page(c, "sammlung"))

# 4.3 Liste
c = title("Meine Sammlung", "214 Stücke · 1.240 €")
c += f'<div style="padding:8px 16px 0">{seg("Karten", "Münzen")}</div>'
c += f'<div style="padding:8px 16px 0;display:flex;gap:6px"><span style="background:#E1F2F0;color:{P};border-radius:999px;padding:3px 9px;font-size:9px;font-weight:800">Wertvollste zuerst</span><span style="background:#FFFFFF;border:1px solid {BR};border-radius:999px;padding:3px 9px;font-size:9px;font-weight:700;color:{N}">Nur Wertvoll</span></div>'
c += '<div style="padding:8px 16px 0;display:flex;flex-direction:column;gap:6px">'
for n, s, v, k, h in (("Glutfuchs", "Nebelküste 024/198 · Deutsch · Holo", "38–55 €", "wert", "p"), ("Tidenkrebs", "Nebelküste 077/198 · Deutsch", "6–9 €", "paar", "b"), ("Sandwisch", "Nebelküste 091/198 · Deutsch", "2–4 €", "paar", "g"), ("Moosling", "Nebelküste 112/198 · Deutsch", "0,10–0,30 €", "klein", "n"), ("Kieselkauz", "Nebelküste 130/198 · Deutsch", "0,10–0,20 €", "klein", "n")):
    c += f'<div style="{CARD};padding:6px 10px;display:flex;align-items:center;gap:8px;border-radius:14px">{card(24, h)}<div style="flex:1;min-width:0"><div style="font-size:11px;font-weight:800;line-height:1.2">{n}</div><div style="font-size:9px;color:{N};white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{s}</div></div><div style="text-align:right;display:flex;flex-direction:column;align-items:flex-end;gap:2px"><span style="font-size:10px;font-weight:900">{v}</span>{verdict(k)}</div></div>'
c += '</div>'
add(4, 3, "Liste mit Urteilen", page(c, "sammlung"))

# ---------------- S5 Ergebnis ----------------
def source(txt="Quelle: Marktdaten · abgerufen heute, 09:38"):
    return f'<div style="font-size:9px;color:{N};line-height:1.3">{txt}</div>'

# 5.1 Karte Glutfuchs
c = f'<div style="margin:2px 16px 0;background:{G};color:{T};border-radius:18px;padding:7px 12px;display:flex;align-items:center;justify-content:space-between;box-shadow:{SH}"><span style="font-weight:900;font-size:15px">Wertvoll</span><span style="font-size:9.5px;font-weight:800">Gut für einen Einzelverkauf</span></div>'
c += f'<div style="margin:8px 16px 0;{CARD};padding:10px;display:flex;gap:10px">{card(70, "p", holo=True)}<div style="flex:1;min-width:0"><div style="font-size:15px;font-weight:900;line-height:1.1">Glutfuchs</div><div style="font-size:9.5px;color:{N};margin-top:3px;line-height:1.4">Set Nebelküste<br>Nummer 024/198<br>Variante Holo</div><div style="margin-top:4px;font-size:9.5px;font-weight:800;color:{P}">Deutsch · ändern</div></div></div>'
c += f'<div style="margin:8px 16px 0;background:#FFF6DC;border:1px solid #F0D58A;border-radius:12px;padding:6px 10px;font-size:9px;line-height:1.35;color:{GT};font-weight:700">Für Deutsch gibt es wenige Verkäufe. Der Preis stammt teils von der englischen Fassung.</div>'
c += f'<div style="margin:8px 16px 0;{CARD};padding:9px 12px">{rarity(0.74)}</div>'
c += f'<div style="margin:8px 16px 0;{CARD};padding:9px 12px"><div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font-size:9px;font-weight:800;color:{N}">WERT NACH FOTO GESCHÄTZT</span></div><div style="font-size:24px;font-weight:900;line-height:1.15">38–55 €</div>'
for a, b, on in (("Sehr gut", "45–55 €", 0), ("Gut", "38–44 €", 1), ("Gespielt", "20–28 €", 0)):
    c += f'<div style="display:flex;justify-content:space-between;font-size:9.5px;padding:2px 6px;border-radius:6px;{"background:#E1F2F0;font-weight:900;" if on else "color:" + N + ";"}"><span>{a}{" · dein Foto" if on else ""}</span><span>{b}</span></div>'
c += f'<div style="margin-top:4px">{source("Quelle: Marktdaten · abgerufen heute, 09:38 · Schätzung ohne Gewähr")}</div></div>'
c += f'<div style="padding:8px 16px 0;display:flex;gap:6px">{btn("In die Sammlung", True, "flex:1;height:34px;font-size:10.5px;padding:0 6px")}{btn("Echte Verkäufe", False, "flex:1;height:34px;font-size:10.5px;padding:0 6px", "link")}</div>'
add(5, 1, "Karte: Urteil, Regler, Spanne", page(c, None))

# 5.2 Münze
c = f'<div style="margin:2px 16px 0;background:{P};color:#FFFFFF;border-radius:18px;padding:7px 12px;display:flex;align-items:center;justify-content:space-between;box-shadow:{SH}"><span style="font-weight:900;font-size:15px">Ein paar Euro</span><span style="font-size:9.5px;font-weight:800">Besser behalten</span></div>'
c += f'<div style="margin:8px 16px 0;{CARD};padding:10px;display:flex;flex-direction:column;align-items:center"><div style="display:flex;gap:12px">{coin(84, "k", "2")}{coin(84, "k", back=True)}</div><div style="font-size:15px;font-weight:900;margin-top:6px">2 Mark 1951 D</div><div style="font-size:9.5px;color:{N};text-align:center;line-height:1.4">Deutschland · Jahr 1951 · Prägezeichen D<br>Metall: Kupfer-Nickel</div></div>'
c += f'<div style="margin:8px 16px 0;{CARD};padding:9px 12px"><div style="font-size:9px;font-weight:800;color:{N};margin-bottom:5px">ZUSTAND IN WORTEN · NACH FOTO GESCHÄTZT</div>'
for a, b, w in (("Abnutzung", "leicht, Ränder rund", 66), ("Kratzer", "wenige feine", 78), ("Glanz", "matt, etwas Belag", 40)):
    c += f'<div style="display:flex;align-items:center;gap:6px;margin-top:3px"><span style="width:56px;font-size:9.5px;font-weight:800">{a}</span><span style="flex:1;font-size:9.5px;color:{N}">{b}</span><span style="width:34px;height:5px;border-radius:3px;background:#E2EAEA;position:relative"><span style="position:absolute;left:0;top:0;bottom:0;width:{w}%;background:{P};border-radius:3px"></span></span></div>'
c += '</div>'
c += f'<div style="margin:8px 16px 0;{CARD};padding:9px 12px;display:flex;justify-content:space-between;align-items:center"><div><div style="font-size:9px;font-weight:800;color:{N}">WERT</div><div style="font-size:22px;font-weight:900;line-height:1.1">4–9 €</div></div><div style="text-align:right;font-size:9px;color:{N};line-height:1.35">Marktdaten<br>heute, 09:41<br>ohne Gewähr</div></div>'
c += f'<div style="margin:8px 16px 0;display:flex;gap:4px">'
for t, on in (("Einzeln verkaufen", 0), ("Als Paket", 0), ("Behalten", 1)):
    c += f'<span style="flex:1;text-align:center;border-radius:999px;padding:5px 0;font-size:9px;font-weight:800;{"background:" + P + ";color:#FFFFFF" if on else "background:#FFFFFF;border:1px solid " + BR + ";color:" + N}">{t}</span>'
c += '</div>'
c += f'<div style="padding:8px 16px 0">{btn("In die Sammlung", True, "width:100%;height:34px")}</div>'
add(5, 2, "Münze: Zustand in Worten", page(c, None))

# 5.3 Wert-Reiter
c = title("Wert")
c += f'<div style="margin:8px 16px 0;{CARD};padding:10px 14px"><div style="font-size:9px;font-weight:800;color:{N};letter-spacing:.05em">GESAMTWERT</div><div style="display:flex;align-items:baseline;gap:6px"><span style="font-size:28px;font-weight:900;line-height:1.1">1.240 €</span><span style="font-size:10px;font-weight:800;color:{P}">+85 € in 30 Tagen</span></div><div style="margin-top:4px">{sparkline()}</div><div style="font-size:9px;color:{N};margin-top:2px">Schätzung ohne Gewähr · Stand heute</div></div>'
c += f'<div style="padding:10px 16px 0;font-size:10px;font-weight:900">Top-Stücke</div><div style="padding:4px 16px 0;display:flex;flex-direction:column;gap:5px">'
for th, n, v, k in ((coin(26, "s", "5"), "5 Mark 1958 J", "180–320 €", "wert"), (card(20, "p", holo=True), "Glutfuchs", "38–55 €", "wert"), (coin(26, "k", "2"), "2 Mark 1951 D", "4–9 €", "paar")):
    c += f'<div style="{CARD};padding:5px 10px;display:flex;align-items:center;gap:8px;border-radius:14px;height:36px"><div style="width:26px;display:flex;justify-content:center">{th}</div><span style="flex:1;font-size:10.5px;font-weight:800">{n}</span><span style="font-size:10px;font-weight:900">{v}</span>{verdict(k)}</div>'
c += '</div>'
c += f'<div style="margin:8px 16px 0;background:#E1F2F0;border-radius:14px;padding:8px 12px;display:flex;gap:8px;align-items:center">{ic("bag", P, 18)}<div style="font-size:9.5px;line-height:1.35"><b style="font-weight:900">Rat: Als Paket verkaufen.</b> 140 Karten Kleinkram zusammen etwa 28 €.</div></div>'
add(5, 3, "Wert-Reiter mit Verlauf", page(c, "wert"))

# ---------------- S6 Profil ----------------
def setrow(i, a, b, last=False):
    bd = "" if last else f"border-bottom:1px solid {BR};"
    return f'<div style="display:flex;align-items:center;gap:8px;padding:7px 0;{bd}">{ic(i, P, 15)}<span style="flex:1;font-size:10.5px;font-weight:800">{a}</span><span style="font-size:10px;color:{N};font-weight:700">{b}</span>{ic("chev", "#9AA7A6", 11)}</div>'

# 6.1 Liste
c = title("Profil")
c += f'<div style="margin:8px 16px 0;background:{GRAD};border-radius:18px;padding:10px 12px;color:#FFFFFF;box-shadow:{SH}"><div style="font-size:12px;font-weight:900">Kartenwert Plus</div><div style="font-size:9.5px;line-height:1.35;margin-top:2px">Jahresabo 29,99 €. Nächste Abbuchung am 14.12.2027. In einem Tipper kündbar.</div></div>'
c = c.replace(f"background:{GRAD};border-radius:18px;padding:10px 12px;color:#FFFFFF", f"background:{P};border-radius:18px;padding:10px 12px;color:#FFFFFF")
c += f'<div style="margin:8px 16px 0;{CARD};padding:2px 12px">'
c += setrow("bolt", "Gratis heute", "2 von 3 übrig") + setrow("globe", "Sprache der Karten", "Deutsch") + setrow("euro", "Währung", "Euro") + setrow("link", "Herkunft der Preise", "Marktdaten") + setrow("shield", "Datenschutz", "", True)
c += '</div>'
c += f'<div style="padding:8px 18px 0;font-size:9px;line-height:1.4;color:{N};text-align:center">Unabhängig, nicht mit Herstellern oder Marktplätzen verbunden.<br>Fotos werden nur zur Auswertung gesendet und nicht gespeichert.</div>'
add(6, 1, "Liste mit Abo-Karte", page(c, "profil"))

# 6.2 Kacheln
c = title("Profil")
c += f'<div style="padding:8px 16px 0;display:grid;grid-template-columns:1fr 1fr;gap:8px">'
for i, a, b in (("globe", "Sprache", "Deutsch"), ("euro", "Währung", "Euro"), ("link", "Preise von", "Marktdaten, heute"), ("shield", "Datenschutz", "Nichts gespeichert"), ("bell", "Erinnerungen", "Aus"), ("heart", "Hilfe", "Fragen und Antworten")):
    c += f'<div style="{CARD};padding:9px 10px;height:68px;display:flex;flex-direction:column;justify-content:space-between;border-radius:14px">{ic(i, P, 17)}<div><div style="font-size:10.5px;font-weight:900">{a}</div><div style="font-size:9px;color:{N};line-height:1.2">{b}</div></div></div>'
c += '</div>'
c += f'<div style="margin:10px 16px 0;{CARD};padding:10px 12px"><div style="display:flex;justify-content:space-between;align-items:center"><div><div style="font-size:12px;font-weight:900">Gratis-Version</div><div style="font-size:9.5px;color:{N}">3 Bestimmungen pro Tag</div></div>{btn("Plus ansehen", False, "height:30px;font-size:10px")}</div></div>'
c += f'<div style="padding:10px 18px 0;font-size:9px;line-height:1.4;color:{N};text-align:center">Unabhängig, nicht mit Herstellern oder Marktplätzen verbunden.</div>'
add(6, 2, "Sechs Kacheln", page(c, "profil"))

# 6.3 Gratis zuerst
c = title("Profil")
c += f'<div style="margin:8px 16px 0;{CARD};padding:12px;text-align:center"><div style="font-size:9px;font-weight:800;color:{N};letter-spacing:.05em">GRATIS-BESTIMMUNGEN HEUTE</div><div style="display:flex;justify-content:center;gap:10px;margin:8px 0">'
for u in (1, 0, 0):
    c += f'<span style="width:34px;height:34px;border-radius:50%;background:{"#E2EAEA" if u else P};display:flex;align-items:center;justify-content:center">{ic("cam", N if u else "#FFFFFF", 16)}</span>'
c += f'</div><div style="font-size:11px;font-weight:900">Noch 2 von 3 heute</div><div style="font-size:9.5px;color:{N};margin-top:1px">Morgen sind es wieder 3.</div></div>'
c += f'<div style="margin:8px 16px 0;{CARD};padding:10px 12px"><div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font-size:12px;font-weight:900">Plus, ein Jahr</span><span style="font-size:13px;font-weight:900">29,99 €</span></div><div style="font-size:9.5px;color:{N};line-height:1.35;margin:3px 0 7px">Kein Wochenabo. Abbuchung am 14.12.2027. Kündigen mit einem Tipp.</div>{btn("Plus holen", True, "width:100%;height:34px")}</div>'
c += f'<div style="margin:8px 16px 0;{CARD};padding:2px 12px">{setrow("globe", "Sprache der Karten", "Deutsch")}{setrow("euro", "Währung", "Euro", True)}</div>'
c += f'<div style="padding:7px 18px 0;font-size:9px;line-height:1.4;color:{N};text-align:center">Unabhängig, nicht mit Herstellern oder Marktplätzen verbunden.</div>'
add(6, 3, "Gratis-Anzeige zuerst", page(c, "profil"))

# ---------------- S7 Gesamtbild ----------------
# 7.1 ruhig hell
c = title("Kartenwert")
c += f'<div style="padding:14px 16px 0;text-align:center"><div style="font-size:19px;font-weight:900;line-height:1.2">Was ist deine Karte wert?</div><div style="font-size:10.5px;color:{N};margin-top:4px">Foto machen, Wert in Euro erfahren.</div></div>'
c += f'<div style="padding:14px 16px 0">{btn("Bestimmen", True, "width:100%;height:46px;font-size:14px", "cam")}<div style="display:flex;gap:6px;margin-top:8px">{btn("Zustand schätzen", False, "flex:1;height:34px;font-size:10.5px;padding:0 6px")}</div></div>'
c += f'<div style="margin:14px 16px 0;{CARD};padding:10px 12px"><div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font-size:11px;font-weight:900">Sammlung</span><span style="font-size:15px;font-weight:900">1.240 €</span></div><div style="display:flex;gap:8px;margin-top:8px;align-items:flex-end">{card(34, "p")}{card(34, "b")}{card(34, "g")}{coin(42, "k", "2")}<span style="flex:1"></span><span style="font-size:9.5px;color:{N};align-self:center">214 Stücke</span></div></div>'
c += f'<div style="padding:12px 16px 0">{hint()}</div>'
add(7, 1, "Ruhig und hell", page(c, "start"))

# 7.2 Petrol-Kopf
head = f'<div style="position:absolute;left:0;top:0;width:260px;height:230px;background:{P};border-radius:0 0 30px 30px"></div>'
body = f'<div style="position:relative">{sb(True)}<div style="text-align:center;color:#FFFFFF;font-weight:900;font-size:16px;padding-top:4px">Kartenwert</div>'
body += f'<div style="text-align:center;color:#FFFFFF;margin-top:12px"><div style="font-size:10px;font-weight:700;opacity:.9">Deine Sammlung ist</div><div style="font-size:34px;font-weight:900;line-height:1.1">1.240 €</div><div style="font-size:9.5px;opacity:.9">ca. wert · 214 Stücke</div></div>'
body += f'<div style="display:flex;gap:6px;padding:14px 16px 0"><button style="flex:1;height:36px;border-radius:999px;border:0;background:#FFFFFF;color:{P};font-family:{FONT};font-weight:900;font-size:11px">Bestimmen</button><button style="flex:1;height:36px;border-radius:999px;border:1.5px solid #FFFFFF;background:transparent;color:#FFFFFF;font-family:{FONT};font-weight:900;font-size:11px">Zustand schätzen</button></div>'
body += f'<div style="padding:14px 16px 0;display:flex;justify-content:center"><div style="display:flex;background:#FFFFFF;border-radius:999px;padding:3px"><span style="background:{P};color:#FFFFFF;border-radius:999px;padding:4px 14px;font-size:10px;font-weight:800">Karte</span><span style="color:{N};padding:4px 14px;font-size:10px;font-weight:800">Münze</span></div></div>'
body += f'<div style="margin:30px 16px 0;{CARD};padding:10px 12px;display:flex;align-items:center;gap:10px"><div style="width:44px;height:44px;border-radius:50%;background:{GRAD};display:flex;align-items:center;justify-content:center;flex:none">{ic("cam", "#FFFFFF", 22)}</div>{tx("Neue Karte fotografieren", "Heute noch 3 Gratis-Bestimmungen", 11.5, 9.5)}</div>'
body += f'<div style="padding:10px 16px 0;display:flex;gap:6px;align-items:center">{verdict("wert")}<span style="font-size:10px;font-weight:700">Glutfuchs · 38–55 €</span></div></div>'
add(7, 2, "Petrol-Kopf mit Zahl", root(head + body + menu("start", 1)))

# 7.3 Gold-Fund
c = title("Kartenwert")
c += f'<div style="padding:10px 16px 0">{seg("Bestimmen", "Zustand schätzen")}</div>'
c += f'<div style="margin:10px 16px 0;background:{G};color:{T};border-radius:18px;padding:12px;box-shadow:{SH};display:flex;gap:10px;align-items:center">{card(60, "g", holo=True)}<div style="flex:1;min-width:0"><div style="font-size:9px;font-weight:900;letter-spacing:.05em">FUND DER WOCHE</div><div style="font-size:15px;font-weight:900;line-height:1.15;margin-top:2px">5 Mark 1958 J</div><div style="font-size:9.5px;font-weight:700;margin-top:2px;line-height:1.3">Silber · Deutschland</div><div style="font-size:16px;font-weight:900;margin-top:4px">180–320 €</div></div></div>'
c = c.replace(card(60, "g", holo=True), coin(64, "s", "5"), 1)
c += f'<div style="margin:12px auto 0;width:84px;height:84px;border-radius:50%;background:{GRAD};box-shadow:0 10px 22px rgba(14,138,125,.35);border:6px solid #FFFFFF;box-sizing:border-box;display:flex;align-items:center;justify-content:center">{ic("cam", "#FFFFFF", 34)}</div>'
c += f'<div style="text-align:center;font-weight:900;font-size:12px;margin-top:6px">Foto machen</div>'
c += f'<div style="margin:10px 16px 0;{CARD};padding:8px 12px;display:flex;justify-content:space-between;align-items:center"><div><div style="font-size:9px;font-weight:800;color:{N}">SAMMLUNG</div><div style="font-size:16px;font-weight:900">1.240 €</div></div><div style="font-size:9.5px;color:{N};text-align:right">214 Stücke<br>3 Ordner</div></div>'
add(7, 3, "Gold-Fund und Kamera", page(c, "start"))

open("/home/user/Neue-App/Apps/Kartenwert/entwuerfe/setB.html", "w").write("\n".join(M) + "\n")
