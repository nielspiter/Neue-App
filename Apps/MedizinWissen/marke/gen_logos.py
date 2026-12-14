# Claude-Logos für „Recallo“ (Markenidee: „Dein Skript, abrufbereit“, Bildwelt Antwortbogen). Erzeugt logo/claude-<X>-{hell,dunkel}.svg
import os
B, P, R, D = "#1238A8", "#F3F7FF", "#F05A28", "#0D1A3A"
def wrap(bg, body): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><rect width="1024" height="1024" fill="{bg}"/>{body}</svg>'
def A(fg, bg, acc):  # Kreuz im Kästchen: das abgerufene Wissen sitzt
    return wrap(bg, f'<rect x="232" y="232" width="560" height="560" fill="none" stroke="{fg}" stroke-width="64"/>'
        f'<path d="M368 368 L656 656 M656 368 L368 656" stroke="{fg}" stroke-width="88" stroke-linecap="square"/>'
        f'<rect x="232" y="856" width="200" height="40" fill="{acc}"/>')
def Bf(fg, bg, acc):  # Antwortzeile A–C, eine Antwort angekreuzt
    out = ''
    for i in range(3):
        x = 152 + i*272; y = 412
        out += f'<rect x="{x}" y="{y}" width="176" height="176" fill="{fg if i==1 else "none"}" stroke="{fg}" stroke-width="36"/>'
    out += f'<rect x="152" y="700" width="720" height="36" fill="{acc}"/>'
    return wrap(bg, out)
def C(fg, bg, acc):  # R aus Kästchen (Raster 5x7), ein Kästchen rot = Markierung
    grid = ["1111.", "1...1", "1...1", "1111.", "1.1..", "1..1.", "1...1"]
    s = 92; ox = 512 - 5*s/2; oy = 512 - 7*s/2; out = ''
    for r, row in enumerate(grid):
        for c, ch in enumerate(row):
            if ch == '1':
                col = acc if (r, c) == (6, 4) else fg
                out += f'<rect x="{ox+c*s+6}" y="{oy+r*s+6}" width="{s-12}" height="{s-12}" fill="{col}"/>'
    return wrap(bg, out)
def Dg(fg, bg, acc):  # Karteikarte mit Ecke umgeklappt + Haken-Kästchen (Skript → Karte)
    return wrap(bg, f'<path d="M216 264 H688 L808 384 V760 H216 Z" fill="none" stroke="{fg}" stroke-width="56" stroke-linejoin="round"/>'
        f'<path d="M688 264 V384 H808" fill="none" stroke="{fg}" stroke-width="56" stroke-linejoin="round"/>'
        f'<rect x="296" y="472" width="152" height="152" fill="none" stroke="{fg}" stroke-width="40"/>'
        f'<path d="M318 548 L366 600 L448 480" fill="none" stroke="{acc}" stroke-width="56"/>'
        f'<rect x="512" y="496" width="216" height="40" fill="{fg}"/><rect x="512" y="572" width="160" height="40" fill="{fg}"/>')
L = {"A": (A, "Kreuz im Kästchen – die eine richtige Antwort, abgerufen"),
     "B": (Bf, "Antwortzeile A–C, eine angekreuzt, rote Korrekturlinie"),
     "C": (C, "R aus Antwortkästchen gesetzt, ein Kästchen rot markiert"),
     "D": (Dg, "Karteikarte mit Ankreuz-Haken – aus dem Skript wird Abfrage")}
for k, (f, idee) in L.items():
    open(f"logo/claude-{k}-hell.svg", "w").write(f(B, P, R))
    open(f"logo/claude-{k}-dunkel.svg", "w").write(f(P, D, R))
with open("logo/IDEEN.md", "w") as o:
    o.write("# Logo-Vorschläge Claude für „Recallo“ (blind als A–D)\n\nMarkenidee: „Dein Skript, abrufbereit.“ Bildwelt: Prüfungs-Antwortbogen (Kästchen, Kreuz-Blau #1238A8, Korrekturrot #F05A28 sparsam).\n\n")
    for k, (_, idee) in L.items(): o.write(f"- {k}: {idee}\n")
