# Erzeugt entwuerfe/v4/index.html: drei leichte Grundstile x fuenf Bildschirme (je 390x844).
# Aufruf: python3 gen.py  (danach: node shot.js fuer die JPGs)
import os

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "index.html")

# ---------------------------------------------------------------- Symbole (feine Linien)
def ico(name, size=24, stroke="currentColor", sw=1.6):
    p = {
        "heute": '<circle cx="12" cy="12" r="4"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6l1.4 1.4M17 17l1.4 1.4M5.6 18.4 7 17M17 7l1.4-1.4"/>',
        "wasser": '<path d="M3 9c2 0 2-1.5 4.5-1.5S10 9 12 9s2-1.5 4.5-1.5S19 9 21 9"/><path d="M3 14c2 0 2-1.5 4.5-1.5S10 14 12 14s2-1.5 4.5-1.5S19 14 21 14"/><path d="M3 19c2 0 2-1.5 4.5-1.5S10 19 12 19s2-1.5 4.5-1.5S19 19 21 19"/>',
        "uhr": '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
        "ich": '<circle cx="12" cy="8.5" r="3.5"/><path d="M5 20c1.2-3.6 4-5.2 7-5.2s5.8 1.6 7 5.2"/>',
        "kamera": '<path d="M4 8.5h3l1.6-2.2h6.8L17 8.5h3v10H4z"/><circle cx="12" cy="13.2" r="3.3"/>',
        "x": '<path d="M6 6l12 12M18 6 6 18"/>',
        "chev": '<path d="M9.5 6l6 6-6 6"/>',
        "suche": '<circle cx="11" cy="11" r="6"/><path d="M15.5 15.5 20 20"/>',
        "teilen": '<path d="M12 4v11M8 8l4-4 4 4"/><path d="M6 12v7h12v-7"/>',
        "zurueck": '<path d="M14.5 6l-6 6 6 6"/>',
    }[name]
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{stroke}" '
            f'stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round">{p}</svg>')


def statusbar(time="8:20", dark=False):
    c = "#fff" if dark else "#0B0B0C"
    return f'''<div class="sb" style="color:{c}"><span>{time}</span><span class="sbr">
<svg width="18" height="11" viewBox="0 0 18 11"><rect x="0" y="7" width="3" height="4" rx="1" fill="{c}"/><rect x="5" y="5" width="3" height="6" rx="1" fill="{c}"/><rect x="10" y="2.5" width="3" height="8.5" rx="1" fill="{c}"/><rect x="15" y="0" width="3" height="11" rx="1" fill="{c}"/></svg>
<svg width="25" height="12" viewBox="0 0 25 12"><rect x=".5" y=".5" width="21" height="11" rx="3.2" fill="none" stroke="{c}" opacity=".4"/><rect x="2" y="2" width="15" height="8" rx="2" fill="{c}"/><rect x="23" y="4" width="1.6" height="4" rx=".8" fill="{c}" opacity=".4"/></svg></span></div>'''


def tabbar(active, st):
    items = [("Heute", "heute"), ("Gewässer", "wasser"), None, ("Beißzeit", "uhr"), ("Ich", "ich")]
    out = ['<nav class="tb">']
    for it in items:
        if it is None:
            out.append(f'<div class="tb-fang">{ico("kamera", 20, sw=1.7)}<span>Fang</span></div>')
            continue
        lab, i = it
        on = " on" if lab == active else ""
        out.append(f'<div class="tb-i{on}">{ico(i, 24, sw=1.5)}<span>{lab}</span></div>')
    out.append('</nav><div class="home-ind"></div>')
    return "".join(out)


def fish_svg(w, h, bg, body, line, accent, scale=False, rng=(61, 67)):
    """Platzhalter fuer das Fangfoto: Hecht auf hellem Messbrett, feine Skala am unteren Rand."""
    ticks = ""
    if scale:
        x0, x1 = 24, w - 24
        for cm in range(0, 91):
            x = x0 + (x1 - x0) * cm / 90
            hh = 12 if cm % 10 == 0 else (7 if cm % 5 == 0 else 4)
            ticks += f'<line x1="{x:.1f}" y1="{h-14}" x2="{x:.1f}" y2="{h-14-hh}" stroke="{line}" stroke-width="1"/>'
            if cm % 10 == 0 and cm:
                ticks += f'<text x="{x:.1f}" y="{h-30}" font-size="9" fill="{line}" text-anchor="middle">{cm}</text>'
        a = x0 + (x1 - x0) * rng[0] / 90
        b = x0 + (x1 - x0) * rng[1] / 90
        ticks += f'<rect x="{a:.1f}" y="{h-12}" width="{b-a:.1f}" height="3" rx="1.5" fill="{accent}"/>'
    # Hecht: langer Koerper, Schwanz links, Maul rechts; Laenge ca. 64/90 der Skala
    L = (w - 48) * 64 / 90 if scale else w * 0.72
    x0 = 24 if scale else (w - L) / 2
    sx = L / 300.0
    cy = h * (0.47 if scale else 0.5)
    g = f'transform="translate({x0},{cy}) scale({sx:.3f},{sx*1.05:.3f})"'
    fish = f'''<g {g}>
<path d="M0,-24 L32,-3 L32,3 L0,24 L12,0 Z" fill="{body}"/>
<path d="M30,0 C40,-14 70,-20 110,-20 L230,-17 C255,-15 276,-10 302,-3 L302,2 C282,6 262,10 240,14 L110,20 C70,20 40,14 30,0 Z" fill="{body}"/>
<path d="M50,-14 L68,-31 L90,-19 Z M52,14 L70,30 L92,18 Z M148,19 L162,31 L172,19 Z M238,8 L222,21 L248,12 Z" fill="{body}"/>
<circle cx="268" cy="-8" r="3.2" fill="{bg}"/>
<path d="M236,-12 C240,-2 240,6 236,12" stroke="{bg}" stroke-width="1.4" fill="none" opacity=".7"/>
</g>'''
    return (f'<svg width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="display:block">'
            f'<rect width="{w}" height="{h}" fill="{bg}"/>{fish}{ticks}</svg>')


def thumb(cls="th"):
    return f'<div class="{cls}"><svg viewBox="6 12 50 36" width="100%" height="100%"><path d="M8,30 L16,24 L16,36 Z M15,30 C24,22 40,22 52,28 L52,32 C40,38 24,38 15,30Z" fill="currentColor"/></svg></div>'


# 24-h Werte (relative Beisswahrscheinlichkeit, aus eigenen Faengen + Licht)
BITE = [0, 0, 0, 0, 0, 1, 2, 4, 4, 3, 1, 1, 1, 1, 1, 2, 4, 4, 2, 1, 0, 0, 0, 0]
NOW_H = 8 + 20 / 60

# ================================================================ STIL A: Messbrett
A_ACC = "#0E9AA7"
A_TINT = ["#EEF1F3", "#D3EEF0", "#A6DDE1", "#5BC0C8", "#0E9AA7"]


def a_strip(w=310):
    seg = w / 24
    s = f'<svg width="{w}" height="58" viewBox="0 0 {w} 58">'
    for i, v in enumerate(BITE):
        s += f'<rect x="{i*seg+1:.1f}" y="6" width="{seg-2:.1f}" height="26" rx="3" fill="{A_TINT[v]}"/>'
    for hh in (0, 6, 12, 18, 24):
        x = min(max(hh * seg, 6), w - 8)
        s += f'<text x="{x:.1f}" y="52" font-size="11" fill="#9CA3AF" text-anchor="middle">{hh}</text>'
    nx = NOW_H * seg
    s += f'<line x1="{nx:.1f}" y1="0" x2="{nx:.1f}" y2="38" stroke="#0B0B0C" stroke-width="1.5"/><circle cx="{nx:.1f}" cy="0" r="0"/>'
    return s + "</svg>"


def a_scale(w, lo, hi, mark, minimum, rng=None, acc=A_ACC):
    s = f'<svg width="{w}" height="54" viewBox="0 0 {w} 54">'
    def X(v): return 12 + (w - 24) * (v - lo) / (hi - lo)
    if rng:
        s += f'<rect x="{X(rng[0]):.1f}" y="8" width="{X(rng[1])-X(rng[0]):.1f}" height="22" rx="4" fill="{acc}" opacity=".14"/>'
    for v in range(lo, hi + 1):
        hh = 16 if v % 10 == 0 else (10 if v % 5 == 0 else 6)
        s += f'<line x1="{X(v):.1f}" y1="30" x2="{X(v):.1f}" y2="{30-hh}" stroke="#C7CBD1" stroke-width="1"/>'
        if v % 10 == 0:
            s += f'<text x="{X(v):.1f}" y="46" font-size="11" fill="#9CA3AF" text-anchor="middle">{v}</text>'
    s += f'<line x1="{X(minimum):.1f}" y1="4" x2="{X(minimum):.1f}" y2="30" stroke="#6B7280" stroke-width="1" stroke-dasharray="2 2"/>'
    s += f'<line x1="{X(mark):.1f}" y1="2" x2="{X(mark):.1f}" y2="30" stroke="{acc}" stroke-width="2"/>'
    return s + "</svg>"


def a_heute():
    return f'''
{statusbar()}
<div class="pad">
  <div class="sub" style="margin-top:12px">Montag, 14. Dezember</div>
  <h1 class="h1" style="margin-top:4px">Heute</h1>
  <div class="row-at"><span>Ammersee · Gummifisch 12&nbsp;cm</span><span class="link">Ändern</span></div>

  <div class="card" style="margin-top:24px">
    <div class="ch"><span class="t">Beißzeit</span><span class="sub">gut bis 9:00 · noch 40 Min.</span></div>
    <div style="margin-top:12px">{a_strip(310)}</div>
  </div>

  <div class="card" style="margin-top:16px">
    <div class="sub">Längster Fang heute</div>
    <div class="big" style="margin-top:4px">64<span class="unit">cm</span></div>
    <div class="sub">Hecht · 7:24 · nachgemessen</div>
    <div style="margin-top:12px">{a_scale(310, 30, 90, 64, 50)}</div>
    <div class="cap">gestrichelt: Mindestmaß Hecht in Bayern, 50 cm</div>
  </div>

  <div class="list" style="margin-top:16px">
    <div class="li"><span>Hecht</span><span class="num">64 cm</span><span class="st">7:24 · zurück</span></div>
    <div class="li"><span>Barsch</span><span class="num">31 cm</span><span class="st">8:05 · entnommen</span></div>
  </div>
  <div class="cap" style="margin-top:16px;padding-left:4px"><i class="dot a"></i>In Bayern geschont: Bachforelle bis 28. Februar</div>
</div>
{tabbar("Heute", "a")}'''


def a_ergebnis():
    return f'''
{statusbar()}
<div class="topbar"><span class="ic">{ico("x", 22)}</span><span class="tt">Fang</span><span class="ic"></span></div>
<div class="pad">
  <div class="photo">{fish_svg(342, 184, "#EEF1F3", "#B8C3C9", "#9AA4AB", A_ACC)}</div>
  <div class="ch" style="margin-top:20px;align-items:baseline"><span class="h2">Hecht</span><span class="sub">sicher erkannt · <span class="link">ändern</span></span></div>
  <div class="big" style="margin-top:8px">61–67<span class="unit">cm</span></div>
  <div class="sub">geschätzt aus dem Foto · <span class="link">nachmessen</span></div>
  <div style="margin-top:12px">{a_scale(342, 30, 90, 64, 50, rng=(61, 67))}</div>
  <div class="card verdict" style="margin-top:16px">
    <div class="vt"><i class="dot g lg"></i>Darf mit</div>
    <div class="sub" style="margin-top:4px">Über dem Mindestmaß von 50 cm. Schonzeit erst ab 15. Februar.</div>
    <div class="cap" style="margin-top:8px">Fischereiverordnung Bayern · geprüft 1. Dez. 2026 · Vereinsregeln können strenger sein</div>
  </div>
  <div class="pill" style="margin-top:20px">Ins Fangbuch</div>
  <div class="ghost">Verwerfen</div>
</div>
<div class="home-ind"></div>'''


def a_liste():
    def day(title, rows):
        r = "".join(f'<div class="li2">{thumb()}<div class="lt"><div class="ln">{a}</div><div class="sub">{c}</div></div><div class="num">{b}</div></div>' for a, b, c in rows)
        return f'<div class="dayh">{title}</div><div class="list">{r}</div>'
    return f'''
{statusbar()}
<div class="pad">
  <h1 class="h1" style="margin-top:20px">Fangbuch</h1>
  <div class="search">{ico("suche", 18, "#9CA3AF")}<span>Art, Gewässer oder Köder</span></div>
  <div class="chips"><span class="chip on">Alle 41</span><span class="chip">Hecht 9</span><span class="chip">Barsch 14</span><span class="chip">Zander 6</span></div>
  {day("Heute · Ammersee", [("Hecht", "64 cm", "7:24 · Gummifisch 12 cm · zurück"), ("Barsch", "31 cm", "8:05 · Gummifisch 12 cm")])}
  {day("Samstag, 5. Dezember · Ammersee", [("Zander", "55–61 cm", "16:40 · Gummifisch 12 cm"), ("Barsch", "27 cm", "15:55 · Spinner 3 · zurück")])}
  {day("Sonntag, 29. November · Starnberger See", [("Hecht", "72 cm", "11:10 · Wobbler 14 cm · zurück")])}
</div>
{tabbar("Ich", "a")}'''


def a_stat():
    rec = [("Hecht", 86, False), ("Zander", 71, True), ("Brachse", 52, False), ("Barsch", 38, False), ("Rotauge", 29, False)]
    rows = ""
    for n, v, est in rec:
        rows += f'''<div class="rec"><span class="rn">{n}</span><div class="bar"><i style="width:{v/90*100:.0f}%;{'opacity:.35' if est else ''}"></i></div><span class="num">{('~' if est else '')}{v} cm</span></div>'''
    hours = [0, 0, 0, 0, 0, 1, 3, 6, 7, 4, 2, 1, 1, 1, 2, 3, 5, 6, 3, 1, 0, 0, 0, 0]
    hb = '<svg width="310" height="76" viewBox="0 0 310 76">'
    for i, v in enumerate(hours):
        hb += f'<rect x="{i*310/24+3:.1f}" y="{56-v*7}" width="{310/24-6:.1f}" height="{max(v*7,2)}" rx="2" fill="{A_ACC if v>=5 else "#C9E9EC" if v else "#ECEDF0"}"/>'
    for hh in (0, 6, 12, 18, 24):
        hb += f'<text x="{min(max(hh*310/24,6),302):.1f}" y="72" font-size="11" fill="#9CA3AF" text-anchor="middle">{hh}</text>'
    hb += "</svg>"
    return f'''
{statusbar()}
<div class="topbar"><span class="ic">{ico("zurueck", 22)}</span><span class="tt">Statistik</span><span class="ic"></span></div>
<div class="pad">
  <div class="big xl" style="margin-top:8px">41<span class="unit">Fänge</span></div>
  <div class="sub">9 Arten seit Mai 2026 · 28 davon zurückgesetzt</div>
  <div class="card" style="margin-top:24px">
    <div class="ch"><span class="t">Rekorde</span><span class="sub">blass = geschätzt</span></div>
    <div style="margin-top:12px">{rows}</div>
  </div>
  <div class="card" style="margin-top:16px">
    <div class="ch"><span class="t">Wann es beißt</span><span class="sub">deine Fänge je Stunde</span></div>
    <div style="margin-top:12px">{hb}</div>
    <div class="sub" style="margin-top:4px">Am meisten zwischen 7 und 9 Uhr – meist mit Gummifisch 12 cm.</div>
  </div>
</div>
{tabbar("Ich", "a")}'''


def rows(items):
    return "".join(f'<div class="li"><span>{a}</span><span class="val">{b}{ico("chev", 16, "#C7CBD1")}</span></div>' for a, b in items)


def a_ich():
    return f'''
{statusbar()}
<div class="pad">
  <h1 class="h1" style="margin-top:20px">Ich</h1>
  <div class="card" style="margin-top:16px">
    <div class="t">Dein Fangbuch</div>
    <div class="sub" style="margin-top:4px">41 Fänge · 9 Arten · seit Mai 2026</div>
    <div class="cap" style="margin-top:12px">Alles liegt nur auf diesem iPhone.</div>
  </div>
  <div class="grp">Regeln</div>
  <div class="list">{rows([("Region", "Bayern"), ("Schonzeit-Kalender", ""), ("Vereinsregeln", "2"), ("Erinnerung", "aus")])}</div>
  <div class="grp">Fangbuch</div>
  <div class="list">{rows([("Statistik", ""), ("Fangliste teilen", ""), ("Abzeichen", "7 von 24")])}</div>
  <div class="cap center" style="margin-top:20px">Sprache · Datenschutz · Hilfe</div>
</div>
{tabbar("Ich", "a")}'''


# ================================================================ STIL B: Seenebel
B_ACC = "#0891B2"
B_TINT = "#E6F4F8"


def ring(size, r_out, r_in, hours, acc, base, now=True, labels=True):
    import math
    c = size / 2
    s = f'<svg width="{size}" height="{size}" viewBox="0 0 {size} {size}">'
    for i, v in enumerate(hours):
        a0 = (i / 24) * 2 * math.pi - math.pi / 2 + 0.035
        a1 = ((i + 1) / 24) * 2 * math.pi - math.pi / 2 - 0.035
        col = acc if v >= 3 else ("#9ED3E2" if v == 2 else ("#CFE8F0" if v == 1 else base))
        p = []
        for (a, r) in ((a0, r_out), (a1, r_out), (a1, r_in), (a0, r_in)):
            p.append((c + r * math.cos(a), c + r * math.sin(a)))
        s += (f'<path d="M{p[0][0]:.1f},{p[0][1]:.1f} A{r_out},{r_out} 0 0 1 {p[1][0]:.1f},{p[1][1]:.1f} '
              f'L{p[2][0]:.1f},{p[2][1]:.1f} A{r_in},{r_in} 0 0 0 {p[3][0]:.1f},{p[3][1]:.1f} Z" fill="{col}"/>')
    if labels:
        for hh, (dx, dy, anc) in {0: (0, -1, "middle"), 6: (1, 0, "start"), 12: (0, 1, "middle"), 18: (-1, 0, "end")}.items():
            rr = r_out + 10
            x = c + dx * rr
            y = c + dy * rr + (4 if dy == 0 else (10 if dy > 0 else -2))
            s += f'<text x="{x:.1f}" y="{y:.1f}" font-size="11" fill="#9CA3AF" text-anchor="{anc}">{hh}</text>'
    if now:
        a = NOW_H / 24 * 2 * math.pi - math.pi / 2
        x0, y0 = c + (r_in - 6) * math.cos(a), c + (r_in - 6) * math.sin(a)
        x1, y1 = c + (r_out + 4) * math.cos(a), c + (r_out + 4) * math.sin(a)
        s += f'<line x1="{x0:.1f}" y1="{y0:.1f}" x2="{x1:.1f}" y2="{y1:.1f}" stroke="#0B0B0C" stroke-width="2" stroke-linecap="round"/>'
    return s + "</svg>"


def season_band(w, start, end, today_m=11.45, acc=B_ACC):
    # start/end als Monat mit Bruchteil (0 = 1. Januar)
    s = f'<svg width="{w}" height="10" viewBox="0 0 {w} 10"><rect x="0" y="3" width="{w}" height="4" rx="2" fill="#ECEDF0"/>'
    if start is not None:
        s += f'<rect x="{w*start/12:.1f}" y="3" width="{w*(end-start)/12:.1f}" height="4" rx="2" fill="{acc}"/>'
    s += f'<line x1="{w*today_m/12:.1f}" y1="0" x2="{w*today_m/12:.1f}" y2="10" stroke="#0B0B0C" stroke-width="1.5"/></svg>'
    return s


def b_heute():
    sb = ""
    for n, a, b_, txt in [("Hecht", 1.45, 4.0, "frei · geschont ab 15. Feb."), ("Zander", 1.45, 4.0, "frei · geschont ab 15. Feb."), ("Bachforelle", 9.0, 12.0, "geschont bis 28. Feb.")]:
        extra = ""
        if n == "Bachforelle":
            band = f'<svg width="294" height="10" viewBox="0 0 294 10"><rect x="0" y="3" width="294" height="4" rx="2" fill="#ECEDF0"/><rect x="0" y="3" width="{294*2/12:.1f}" height="4" rx="2" fill="{B_ACC}"/><rect x="{294*9/12:.1f}" y="3" width="{294*3/12:.1f}" height="4" rx="2" fill="{B_ACC}"/><line x1="{294*11.45/12:.1f}" y1="0" x2="{294*11.45/12:.1f}" y2="10" stroke="#0B0B0C" stroke-width="1.5"/></svg>'
        else:
            band = season_band(294, a, b_)
        dot = '<i class="dot a"></i>' if n == "Bachforelle" else '<i class="dot g"></i>'
        sb += f'<div class="sbrow"><div class="ch"><span class="ln">{n}</span><span class="st">{dot}{txt}</span></div>{band}</div>'
    return f'''
{statusbar()}
<div class="pad">
  <div class="sub" style="margin-top:12px">Montag, 14. Dezember</div>
  <h1 class="h1" style="margin-top:4px">Am Ammersee</h1>
  <div class="tag">Köder: Gummifisch 12 cm <span class="link">· ändern</span></div>

  <div class="card ringcard" style="margin-top:20px">
    <div class="ringwrap">{ring(232, 96, 80, BITE, B_ACC, "#EEF0F3")}
      <div class="ringc"><div class="sub">Gute Beißzeit</div><div class="big md">7–9 Uhr</div><div class="sub">noch 40 Minuten</div></div>
    </div>
    <div class="ch" style="margin-top:4px"><span class="sub">Nächstes Fenster 15:40–17:10</span><span class="sub">2 Fänge heute</span></div>
  </div>

  <div class="card" style="margin-top:16px">
    <div class="ch"><span class="t">Schonzeit · Bayern</span><span class="sub">Jan – Dez</span></div>
    <div style="margin-top:8px">{sb}</div>
  </div>
</div>
{tabbar("Heute", "b")}'''


def b_ergebnis():
    return f'''
{statusbar()}
<div class="topbar"><span class="ic">{ico("x", 22)}</span><span class="tt">Fangkarte</span><span class="ic"></span></div>
<div class="pad">
  <div class="card nopad">{fish_svg(342, 172, "#EDF1F4", "#B6C2C9", "#A0AAB1", B_ACC)}</div>
  <div class="card verdict-b" style="margin-top:12px">
    <div class="vt"><i class="dot g lg"></i>Darf mit</div>
    <div class="sub">Über 50 cm Mindestmaß · keine Schonzeit bis 15. Februar</div>
  </div>
  <div class="card steps" style="margin-top:12px">
    <div class="step"><span class="sn">Art</span><span class="sv">Hecht <span class="sub">· sicher</span></span><span class="link">ändern</span></div>
    <div class="step col"><div class="ch" style="width:100%"><span class="sn">Länge</span><span class="link">nachmessen</span></div>
      <div class="big md" style="margin-top:4px">61–67 cm</div>
      <div style="margin-top:4px">{a_scale(294, 30, 90, 64, 50, rng=(61, 67), acc=B_ACC)}</div></div>
    <div class="step"><span class="sn">Eintrag</span><span class="sv">Ammersee · Gummifisch 12 cm</span></div>
    <div class="seg"><span class="on">Zurückgesetzt</span><span>Entnommen</span></div>
  </div>
  <div class="pill" style="margin-top:16px">Ins Fangbuch</div>
  <div class="cap center" style="margin-top:12px">Art und Länge sind Schätzungen aus dem Foto. Kein Ersatz für die Regeln am Gewässer.</div>
</div>
<div class="home-ind"></div>'''


def b_liste():
    def day(title, sub, rows):
        r = "".join(f'<div class="li2">{thumb()}<div class="lt"><div class="ln">{a}</div><div class="sub">{c}</div></div><div class="num">{b}</div></div>' for a, b, c in rows)
        return f'<div class="card list-b" style="margin-top:12px"><div class="ch"><span class="t sm">{title}</span><span class="sub">{sub}</span></div>{r}</div>'
    return f'''
{statusbar()}
<div class="pad">
  <h1 class="h1" style="margin-top:20px">Fangbuch</h1>
  <div class="search">{ico("suche", 18, "#9CA3AF")}<span>Suchen</span></div>
  <div class="chips"><span class="chip on">Alle 41</span><span class="chip">Hecht 9</span><span class="chip">Barsch 14</span><span class="chip">Zander 6</span></div>
  {day("Heute", "Ammersee", [("Hecht", "64 cm", "7:24 · zurückgesetzt"), ("Barsch", "31 cm", "8:05 · entnommen")])}
  {day("Sa, 5. Dezember", "Ammersee", [("Zander", "55–61", "16:40 · geschätzt"), ("Barsch", "27 cm", "15:55 · zurückgesetzt")])}
  {day("So, 29. November", "Starnberger See", [("Hecht", "72 cm", "11:10 · zurückgesetzt")])}
</div>
{tabbar("Ich", "b")}'''


def b_stat():
    months = [("Mai", 3), ("Jun", 5), ("Jul", 7), ("Aug", 6), ("Sep", 8), ("Okt", 5), ("Nov", 4), ("Dez", 3)]
    mb = '<div class="months">' + "".join(f'<div class="mo"><i style="height:{v*9}px;{"background:"+B_ACC if v==8 else ""}"></i><span>{m}</span></div>' for m, v in months) + "</div>"
    rec = [("Hecht", "86 cm", "Starnberger See · 12. Okt."), ("Zander", "68–74 cm", "Ammersee · geschätzt"), ("Barsch", "38 cm", "Ammersee · 3. Sep.")]
    rr = "".join(f'<div class="li"><div><div class="ln">{a}</div><div class="sub">{c}</div></div><span class="num">{b}</span></div>' for a, b, c in rec)
    hours = [0, 0, 0, 0, 0, 1, 2, 3, 3, 2, 1, 1, 1, 1, 1, 2, 3, 3, 2, 1, 0, 0, 0, 0]
    return f'''
{statusbar()}
<div class="topbar"><span class="ic">{ico("zurueck", 22)}</span><span class="tt">Statistik</span><span class="ic"></span></div>
<div class="pad">
  <div class="card">
    <div class="ch" style="align-items:flex-end"><div><div class="big xl">41</div><div class="sub">Fänge seit Mai · 9 Arten</div></div><div class="sub" style="text-align:right">68 %<br>zurückgesetzt</div></div>
    {mb}
  </div>
  <div class="card" style="margin-top:12px"><div class="t">Rekorde</div>{rr}</div>
  <div class="card" style="margin-top:12px;display:flex;gap:16px;align-items:center">
    <div style="flex:none">{ring(96, 44, 34, hours, B_ACC, "#EEF0F3", now=False, labels=False)}</div>
    <div><div class="t">Deine Beißzeit</div><div class="sub" style="margin-top:4px">7–9 Uhr und 16–18 Uhr. 31 von 41 Fängen fielen in diese Fenster.</div></div>
  </div>
</div>
{tabbar("Ich", "b")}'''


def b_ich():
    return f'''
{statusbar()}
<div class="pad">
  <h1 class="h1" style="margin-top:20px">Ich</h1>
  <div class="card" style="margin-top:16px;display:flex;justify-content:space-between;align-items:center">
    <div><div class="t">Dein Fangbuch</div><div class="sub" style="margin-top:4px">41 Fänge · 9 Arten · seit Mai 2026</div></div>
    <div class="ringsmall">{ring(56, 26, 21, [3 if i < 7 else 0 for i in range(24)], B_ACC, "#EEF0F3", now=False, labels=False)}<span>7/24</span></div>
  </div>
  <div class="card list-b" style="margin-top:12px"><div class="t sm">Regeln</div>{rows([("Region", "Bayern"), ("Schonzeit-Kalender", ""), ("Vereinsregeln", "2"), ("Erinnerung", "aus")])}</div>
  <div class="card list-b" style="margin-top:12px"><div class="t sm">Fangbuch</div>{rows([("Statistik", ""), ("Fangliste teilen", ""), ("Abzeichen", "7 von 24")])}</div>
  <div class="cap center" style="margin-top:16px">Fotos und Fänge bleiben auf diesem iPhone.</div>
</div>
{tabbar("Ich", "b")}'''


# ================================================================ STIL C: Tusche
C_ACC = "#0E7C86"


def c_dayline(w=342, h0=4, h1=22):
    def X(t): return 6 + (w - 12) * (t - h0) / (h1 - h0)
    s = f'<svg width="{w}" height="96" viewBox="0 0 {w} 96">'
    for a, b in ((7.15, 9.0), (15.66, 17.16)):
        s += f'<rect x="{X(a):.1f}" y="44" width="{X(b)-X(a):.1f}" height="16" rx="3" fill="{C_ACC}" opacity=".12"/>'
        s += f'<rect x="{X(a):.1f}" y="58" width="{X(b)-X(a):.1f}" height="2" fill="{C_ACC}"/>'
    s += f'<line x1="6" y1="60" x2="{w-6}" y2="60" stroke="#D9DBE0" stroke-width="1"/>'
    for hh in range(h0, h1 + 1):
        s += f'<line x1="{X(hh):.1f}" y1="{60 if hh%3 else 54}" x2="{X(hh):.1f}" y2="{64 if hh%3 else 66}" stroke="#C7CBD1" stroke-width="1"/>'
    for t, lab, y in ((7.4, "Hecht 64", 14), (8.08, "Barsch 31", 30)):
        s += f'<line x1="{X(t):.1f}" y1="{y+4}" x2="{X(t):.1f}" y2="52" stroke="#0B0B0C" stroke-width="1"/>'
        s += f'<circle cx="{X(t):.1f}" cy="52" r="3.5" fill="#0B0B0C"/>'
        s += f'<text x="{X(t)+5:.1f}" y="{y+2}" font-size="12" fill="#0B0B0C">{lab}</text>'
    s += f'<line x1="{X(NOW_H):.1f}" y1="40" x2="{X(NOW_H):.1f}" y2="66" stroke="{C_ACC}" stroke-width="1.5"/>'
    for hh in (6, 9, 12, 15, 18, 21):
        s += f'<text x="{X(hh):.1f}" y="84" font-size="11" fill="#9CA3AF" text-anchor="middle">{hh}</text>'
    return s + "</svg>"


def c_heute():
    return f'''
{statusbar()}
<div class="pad">
  <div class="ch" style="margin-top:16px"><span class="sub">Montag, 14. Dezember</span><span class="sub">Bayern</span></div>
  <div class="lead" style="margin-top:24px">Zwei Fänge am Ammersee.<br><span class="mute">Längster:</span> Hecht, 64&nbsp;cm.</div>

  <div class="sec" style="margin-top:32px"><span class="t">Dein Tag</span><span class="sub">Beißzeit bis 9:00</span></div>
  <div style="margin-top:8px">{c_dayline()}</div>

  <div class="sec" style="margin-top:24px"><span class="t">Regeln heute</span><span class="sub">Mindestmaß · Schonzeit</span></div>
  <div class="tbl">
    <div class="tr"><span>Hecht</span><span class="num">50 cm</span><span class="st"><i class="dot g"></i>offen</span></div>
    <div class="tr"><span>Zander</span><span class="num">50 cm</span><span class="st"><i class="dot g"></i>offen</span></div>
    <div class="tr"><span>Bachforelle</span><span class="num">26 cm</span><span class="st"><i class="dot a"></i>bis 28. Feb.</span></div>
  </div>

  <div class="tr" style="margin-top:16px;border-top:1px solid #ECEDF0"><span style="flex:0 0 auto">Köder</span><span style="flex:1;color:#6B7280">Gummifisch 12 cm</span><span class="link">Ändern</span></div>
</div>
{tabbar("Heute", "c")}'''


def c_ergebnis():
    return f'''
<div class="fullphoto">{fish_svg(390, 330, "#E9EDF0", "#B3BEC4", "#98A2A9", C_ACC)}
  <div style="position:absolute;top:0;left:0;right:0">{statusbar()}</div>
  <span class="xbtn">{ico("x", 20)}</span></div>
<div class="pad">
  <div class="ch" style="margin-top:24px;align-items:baseline"><span class="h1">Hecht</span><span class="sub">sicher · <span class="link">andere Art</span></span></div>
  <div class="big xl" style="margin-top:8px">61–67<span class="unit">cm</span></div>
  <div class="sub">geschätzt · <span class="link">mit Messbrett nachmessen</span></div>
  <div style="margin-top:16px">{a_scale(342, 30, 90, 64, 50, rng=(61, 67), acc=C_ACC)}</div>
  <div class="verdict-c" style="margin-top:20px">
    <div class="vt"><i class="dot g lg"></i>Darf mit</div>
    <div class="sub" style="margin-top:4px">Über dem Mindestmaß von 50 cm, keine Schonzeit bis 15. Februar.</div>
    <div class="cap" style="margin-top:4px">Fischereiverordnung Bayern, geprüft 1. Dez. 2026</div>
  </div>
  <div class="pill" style="margin-top:24px">Ins Fangbuch</div>
</div>
<div class="home-ind"></div>'''


def c_liste():
    def day(title, rows):
        r = "".join(f'<div class="tr"><span class="tm">{t}</span><span style="flex:1">{a}<span class="mute"> · {c}</span></span><span class="num">{b}</span></div>' for t, a, b, c in rows)
        return f'<div class="dayc">{title}</div><div class="tbl">{r}</div>'
    return f'''
{statusbar()}
<div class="pad">
  <div class="ch" style="margin-top:20px;align-items:center"><h1 class="h1">Fangbuch</h1><span>{ico("suche", 22, "#0B0B0C")}</span></div>
  <div class="tabs"><span class="on">Alle 41</span><span>Hecht 9</span><span>Barsch 14</span><span>Zander 6</span></div>
  {day("Heute, Ammersee", [("7:24", "Hecht", "64", "zurück"), ("8:05", "Barsch", "31", "Gummifisch")])}
  {day("Sa 5. Dez., Ammersee", [("15:55", "Barsch", "27", "zurück"), ("16:40", "Zander", "55–61", "geschätzt"), ("17:02", "Barsch", "24", "zurück")])}
  {day("So 29. Nov., Starnberger See", [("11:10", "Hecht", "72", "zurück"), ("12:35", "Barsch", "29", "Spinner")])}
  <div class="cap" style="margin-top:12px">Längen in cm.</div>
</div>
{tabbar("Ich", "c")}'''


def c_stat():
    rec = [("Hecht", "86"), ("Zander", "~71"), ("Brachse", "52"), ("Barsch", "38")]
    rr = "".join(f'<div class="tr big-tr"><span>{a}</span><span class="numl">{b}<small> cm</small></span></div>' for a, b in rec)
    bait = [("Gummifisch 12 cm", 17), ("Spinner 3", 9), ("Wobbler 14 cm", 6)]
    br = "".join(f'<div class="tr"><span style="flex:1">{a}</span><span class="dots">{"".join("<i></i>" for _ in range(v))}</span><span class="num" style="width:28px">{v}</span></div>' for a, v in bait)
    return f'''
{statusbar()}
<div class="pad">
  <div style="margin-top:12px">{ico("zurueck", 22)}</div>
  <div class="lead" style="margin-top:16px">41 Fänge, 9 Arten.<br><span class="mute">28 zurückgesetzt.</span></div>
  <div class="sec" style="margin-top:28px"><span class="t">Rekorde</span><span class="sub">~ geschätzt</span></div>
  <div class="tbl">{rr}</div>
  <div class="sec" style="margin-top:24px"><span class="t">Köder</span><span class="sub">Fänge</span></div>
  <div class="tbl">{br}</div>
</div>
{tabbar("Ich", "c")}'''


def c_ich():
    def grp(title, items):
        r = "".join(f'<div class="tr"><span style="flex:1">{a}</span><span class="mute">{b}</span><span style="margin-left:4px">{ico("chev", 16, "#C7CBD1")}</span></div>' for a, b in items)
        return f'<div class="grp-c">{title}</div><div class="tbl">{r}</div>'
    return f'''
{statusbar()}
<div class="pad">
  <h1 class="h1" style="margin-top:20px">Ich</h1>
  <div class="lead sm" style="margin-top:16px">41 Fänge seit Mai 2026.<br><span class="mute">Alles nur auf diesem iPhone.</span></div>
  {grp("Regeln", [("Region", "Bayern"), ("Schonzeit-Kalender", ""), ("Vereinsregeln", "2"), ("Erinnerung", "aus")])}
  {grp("Fangbuch", [("Statistik", ""), ("Fangliste teilen", ""), ("Abzeichen", "7 von 24")])}
  <div class="cap" style="margin-top:20px">Sprache · Datenschutz · Hilfe</div>
</div>
{tabbar("Ich", "c")}'''


# ---------------------------------------------------------------- CSS
CSS = r'''
*{box-sizing:border-box;margin:0;padding:0}
body{background:#F6F7F9;color:#0B0B0C;font-family:-apple-system,"SF Pro Text",system-ui,Inter,sans-serif;-webkit-font-smoothing:antialiased}
.page{max-width:1320px;margin:0 auto;padding:48px 24px 80px}
.page h1{font-size:32px;font-weight:600;letter-spacing:-.02em}
.page p.lede{color:#6B7280;font-size:16px;line-height:1.55;max-width:760px;margin-top:12px}
.style-row{margin-top:56px}
.style-head{display:grid;grid-template-columns:1fr;gap:4px;max-width:900px}
.style-head h2{font-size:22px;font-weight:600}
.style-head p{color:#6B7280;font-size:14px;line-height:1.55}
.swatches{display:flex;gap:8px;margin-top:8px;flex-wrap:wrap}
.swatches span{display:inline-flex;align-items:center;gap:6px;font-size:12px;color:#6B7280}
.swatches i{width:14px;height:14px;border-radius:4px;border:1px solid #ECEDF0;display:inline-block}
.screens{display:flex;flex-wrap:wrap;gap:24px;padding:20px 0 8px}
.screen-wrap{flex:0 0 auto}
.screen-wrap .lab{font-size:13px;color:#6B7280;margin-bottom:8px}

/* ---------- Telefon-Grundgeruest */
.phone{width:390px;height:844px;position:relative;overflow:hidden;border-radius:44px;box-shadow:0 4px 16px rgba(0,0,0,.05);border:1px solid #ECEDF0}
.shot .phone{border-radius:0;border:0;box-shadow:none}
.sb{height:47px;display:flex;justify-content:space-between;align-items:center;padding:0 30px 0 44px;font-weight:600;font-size:16px;position:relative;z-index:2}
.sbr{display:flex;gap:6px;align-items:center}
.pad{padding:0 24px}
.home-ind{position:absolute;bottom:8px;left:50%;transform:translateX(-50%);width:134px;height:5px;border-radius:3px;background:#0B0B0C}
.tb{position:absolute;bottom:0;left:0;right:0;height:86px;padding:8px 12px 0;display:flex;justify-content:space-around;align-items:flex-start;background:var(--bg);border-top:1px solid #ECEDF0}
.tb-i{display:flex;flex-direction:column;align-items:center;gap:2px;font-size:10.5px;color:#9CA3AF;width:62px;padding-top:4px}
.tb-i.on{color:var(--ink)}
.tb-fang{display:flex;align-items:center;gap:6px;height:44px;padding:0 18px;border-radius:22px;background:var(--acc);color:#fff;font-weight:600;font-size:15px}
.topbar{height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 16px}
.topbar .tt{font-weight:600;font-size:17px}
.topbar .ic{width:32px;display:flex;justify-content:center}
.dot{display:inline-block;width:7px;height:7px;border-radius:50%;margin-right:6px;vertical-align:1px}
.dot.g{background:#22A06B}.dot.a{background:#E8A33A}.dot.r{background:#E5484D}
.dot.lg{width:9px;height:9px}
.link{color:var(--acc);font-weight:500}
.sub{color:#6B7280;font-size:14px;line-height:1.4}
.cap{color:#9CA3AF;font-size:12px;line-height:1.45}
.center{text-align:center}
.mute{color:#9CA3AF}
.ch{display:flex;justify-content:space-between;align-items:center;gap:12px}
.num{font-variant-numeric:tabular-nums}
.pill{height:54px;border-radius:27px;background:var(--acc);color:#fff;font-weight:600;font-size:17px;display:flex;align-items:center;justify-content:center}
.ghost{text-align:center;color:#6B7280;font-size:15px;margin-top:14px}
.photo{border-radius:20px;overflow:hidden}

/* ================= Stil A: Messbrett */
.A{--bg:#FFFFFF;--acc:#0E9AA7;--ink:#0B0B0C;background:#FFFFFF;font-family:Manrope,-apple-system,system-ui,sans-serif}
.A .h1{font-size:32px;font-weight:600;letter-spacing:-.02em}
.A .h2{font-size:26px;font-weight:600;letter-spacing:-.01em}
.A .t{font-size:16px;font-weight:600}
.A .big{font-size:48px;font-weight:300;letter-spacing:-.03em;line-height:1.05;font-variant-numeric:tabular-nums}
.A .big.xl{font-size:56px}
.A .unit{font-size:20px;font-weight:400;color:#6B7280;margin-left:6px;letter-spacing:0}
.A .card{border:1px solid #ECEDF0;border-radius:20px;padding:16px}
.A .row-at{display:flex;justify-content:space-between;margin-top:8px;font-size:15px;color:#3F4650}
.A .list{border:1px solid #ECEDF0;border-radius:20px;padding:0 16px}
.A .li{display:flex;align-items:center;gap:12px;height:50px;border-bottom:1px solid #F1F2F4;font-size:15px}
.A .li:last-child{border-bottom:0}
.A .li>span:first-child{flex:1;font-weight:500}
.A .li .num{width:64px;text-align:right;font-weight:500}
.A .li .st{width:120px;text-align:right;font-size:13px;color:#6B7280}
.A .li .val{color:#6B7280;display:flex;align-items:center;gap:4px;font-size:15px}
.A .verdict .vt{font-size:20px;font-weight:600}
.A .search{display:flex;align-items:center;gap:8px;height:44px;border-radius:22px;background:#F6F7F9;padding:0 16px;color:#9CA3AF;font-size:15px;margin-top:16px}
.A .chips{display:flex;gap:8px;margin-top:12px}
.A .chip{height:32px;padding:0 12px;border-radius:16px;border:1px solid #ECEDF0;font-size:13px;display:flex;align-items:center;color:#3F4650}
.A .chip.on{border-color:#0E9AA7;color:#0E9AA7;font-weight:600}
.A .dayh{font-size:13px;color:#6B7280;margin:20px 0 8px 4px}
.A .li2{display:flex;align-items:center;gap:12px;height:64px;border-bottom:1px solid #F1F2F4}
.A .li2:last-child{border-bottom:0}
.A .th,.B .th{width:44px;height:44px;border-radius:12px;background:#EEF1F3;color:#B8C3C9;padding:4px;flex:none}
.A .lt{flex:1}.A .ln{font-weight:600;font-size:15px}
.A .li2 .sub{font-size:13px}
.A .li2 .num{font-weight:500;font-size:15px}
.A .rec{display:flex;align-items:center;gap:12px;height:36px;font-size:14px}
.A .rn{width:68px;font-weight:500}
.A .rec .bar{flex:1;height:4px;border-radius:2px;background:#F1F2F4;position:relative}
.A .rec .bar i{position:absolute;left:0;top:0;bottom:0;border-radius:2px;background:#0E9AA7}
.A .rec .num{width:56px;text-align:right;color:#3F4650}
.A .grp{font-size:13px;color:#6B7280;margin:24px 0 8px 4px}

/* ================= Stil B: Seenebel */
.B{--bg:#F6F7F9;--acc:#0891B2;--ink:#0B0B0C;background:#F6F7F9;font-family:"Plus Jakarta Sans",-apple-system,system-ui,sans-serif}
.B .tb{background:#FFFFFF}
.B .h1{font-size:30px;font-weight:600;letter-spacing:-.02em}
.B .t{font-size:16px;font-weight:600}.B .t.sm{font-size:15px}
.B .big{font-size:44px;font-weight:300;letter-spacing:-.03em;line-height:1.1}
.B .big.md{font-size:34px}.B .big.xl{font-size:52px}
.B .card{background:#fff;border-radius:24px;padding:16px 18px;box-shadow:0 4px 16px rgba(0,0,0,.05)}
.B .card.nopad{padding:0;overflow:hidden}
.B .tag{display:inline-block;margin-top:12px;font-size:14px;color:#3F4650;background:#E6F4F8;border-radius:16px;padding:6px 12px}
.B .ringwrap{position:relative;width:232px;height:232px;margin:4px auto 0}
.B .ringc{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center}
.B .sbrow{padding:8px 0}
.B .sbrow .ln{font-weight:500;font-size:14px}
.B .sbrow .st{font-size:12.5px;color:#6B7280}
.B .sbrow svg{margin-top:6px}
.B .verdict-b{display:flex;flex-direction:column;gap:2px}
.B .verdict-b .vt{font-size:19px;font-weight:600}
.B .steps{padding:4px 18px 16px}
.B .step{display:flex;align-items:center;gap:12px;padding:12px 0;border-bottom:1px solid #F1F2F4;font-size:15px}
.B .step.col{flex-direction:column;align-items:flex-start;gap:0}
.B .sn{width:64px;color:#6B7280;font-size:14px}
.B .sv{flex:1;font-weight:500}
.B .seg{display:flex;background:#F1F3F5;border-radius:14px;padding:3px;margin-top:12px}
.B .seg span{flex:1;text-align:center;font-size:14px;padding:8px 0;border-radius:11px;color:#6B7280}
.B .seg span.on{background:#fff;color:#0B0B0C;font-weight:600;box-shadow:0 1px 3px rgba(0,0,0,.06)}
.B .search{display:flex;align-items:center;gap:8px;height:44px;border-radius:22px;background:#fff;padding:0 16px;color:#9CA3AF;font-size:15px;margin-top:16px;box-shadow:0 4px 16px rgba(0,0,0,.04)}
.B .chips{display:flex;gap:8px;margin-top:12px}
.B .chip{height:32px;padding:0 12px;border-radius:16px;background:#fff;font-size:13px;display:flex;align-items:center;color:#3F4650}
.B .chip.on{background:#0891B2;color:#fff;font-weight:600}
.B .list-b{padding:14px 18px 6px}
.B .li2{display:flex;align-items:center;gap:12px;height:60px}
.B .lt{flex:1}.B .ln{font-weight:600;font-size:15px}
.B .li2 .sub{font-size:13px}
.B .li2 .num{font-weight:500}
.B .months{display:flex;justify-content:space-between;align-items:flex-end;height:100px;margin-top:16px}
.B .mo{display:flex;flex-direction:column;align-items:center;gap:6px;width:28px}
.B .mo i{width:8px;border-radius:4px;background:#BFE3EC}
.B .mo span{font-size:11px;color:#9CA3AF}
.B .li{display:flex;justify-content:space-between;align-items:center;min-height:52px;border-bottom:1px solid #F1F2F4;font-size:15px}
.B .li:last-child{border-bottom:0}
.B .li .ln{font-weight:500}
.B .li .sub{font-size:12.5px}
.B .li .num{font-weight:500}
.B .li .val{color:#6B7280;display:flex;align-items:center;gap:4px}
.B .ringsmall{position:relative;width:56px;height:56px}
.B .ringsmall span{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;font-size:11px;font-weight:600}

/* ================= Stil C: Tusche */
.C{--bg:#FFFFFF;--acc:#0E7C86;--ink:#0B0B0C;background:#FFFFFF;font-family:-apple-system,"SF Pro Text",system-ui,Inter,sans-serif}
.C .tb-fang{background:#0B0B0C}
.C .tb-fang svg{color:#5CC7CF}
.C .pill{background:#0B0B0C}
.C .h1{font-size:34px;font-weight:600;letter-spacing:-.025em}
.C .t{font-size:15px;font-weight:600}
.C .lead{font-size:30px;font-weight:300;letter-spacing:-.02em;line-height:1.25}
.C .lead.sm{font-size:24px}
.C .big{font-size:52px;font-weight:300;letter-spacing:-.035em;line-height:1.05;font-variant-numeric:tabular-nums}
.C .big.xl{font-size:56px}
.C .unit{font-size:20px;font-weight:400;color:#6B7280;margin-left:6px;letter-spacing:0}
.C .sec{display:flex;justify-content:space-between;align-items:baseline;padding-bottom:8px;border-bottom:1px solid #0B0B0C}
.C .tbl{}
.C .tr{display:flex;align-items:center;gap:12px;min-height:48px;border-bottom:1px solid #ECEDF0;font-size:15px}
.C .tr>span:first-child{flex:1}
.C .tr .num{width:64px;text-align:right}
.C .tr .st{width:110px;text-align:right;font-size:13px;color:#6B7280}
.C .tr .tm{flex:0 0 48px !important;color:#9CA3AF;font-size:13px;font-variant-numeric:tabular-nums}
.C .big-tr{min-height:56px}
.C .numl{font-size:28px;font-weight:300;letter-spacing:-.02em;font-variant-numeric:tabular-nums}
.C .numl small{font-size:14px;color:#6B7280}
.C .dots{display:flex;gap:3px;width:150px;flex-wrap:wrap;justify-content:flex-end}
.C .dots i{width:5px;height:5px;border-radius:50%;background:#0E7C86}
.C .fullphoto{position:relative;height:330px}
.C .fullphoto>svg{position:absolute;inset:0}
.C .xbtn{position:absolute;top:56px;right:16px;width:36px;height:36px;border-radius:18px;background:#fff;display:flex;align-items:center;justify-content:center}
.C .verdict-c{border-left:2px solid #0E7C86;padding:2px 0 2px 14px}
.C .verdict-c .vt{font-size:20px;font-weight:600}
.C .tabs{display:flex;gap:20px;margin-top:16px;border-bottom:1px solid #ECEDF0;font-size:14px;color:#6B7280}
.C .tabs span{padding-bottom:10px}
.C .tabs span.on{color:#0B0B0C;font-weight:600;border-bottom:2px solid #0E7C86;margin-bottom:-1px}
.C .dayc{font-size:13px;color:#6B7280;margin-top:20px;padding-bottom:4px}
.C .grp-c{font-size:13px;color:#6B7280;margin:28px 0 0}
'''

STYLES = [
    ("a", "A", "Messbrett", A_ACC,
     "Wie ein gutes Messgerät aus Aluminium: weiß, genau, mit einer feinen Millimeter-Skala als roter Faden.",
     "Manrope (300 für Zahlen, 600 für Titel)",
     [("#FFFFFF", "Grund"), ("#0E9AA7", "Petrol"), ("#ECEDF0", "Linie"), ("#6B7280", "Nebentext")],
     "Weiße Fläche, Karten nur als 1-px-Linie mit Radius 20, Zahlen groß und leicht, viele feine Teilstriche.",
     "Feine Längenskala (30–90 cm, Mindestmaß gestrichelt) und 24-h-Beißzeit-Streifen in Petrol-Stufen.",
     [a_heute, a_ergebnis, a_liste, a_stat, a_ich]),
    ("b", "B", "Seenebel", B_ACC,
     "Ein stiller Wintermorgen am See: kühles Hellgrau, darauf weiße, weich schwebende Karten.",
     "Plus Jakarta Sans (300 für Zahlen, 600 für Titel)",
     [("#F6F7F9", "Grund"), ("#FFFFFF", "Karte"), ("#0891B2", "Petrol"), ("#E6F4F8", "Petrol hell")],
     "Hellgrauer Grund, weiße Karten mit Radius 24 und Hauchschatten, runde Formen, Petrol auch als zarte Fläche.",
     "24-h-Beißzeit-Ring (Uhr mit Petrol-Fenstern und Jetzt-Zeiger) und Schonzeit-Band (12 Monate je Art).",
     [b_heute, b_ergebnis, b_liste, b_stat, b_ich]),
    ("c", "C", "Tusche", C_ACC,
     "Wie ein sauber gesetztes Notizbuch: Schwarz auf Weiß, ganze Sätze statt Kacheln, Petrol nur als feine Spur.",
     "SF Pro (im Entwurf Systemschrift; 300 für Zahlen und Sätze, 600 für Titel)",
     [("#FFFFFF", "Grund"), ("#0B0B0C", "Tinte"), ("#0E7C86", "Petrol-Spur"), ("#ECEDF0", "Haarlinie")],
     "Keine Karten, nur Haarlinien und Tabellen; Text führt. Hauptknopf schwarz, Petrol nur für Beißfenster, Jetzt-Strich und Spanne.",
     "Tageslinie (24 h, Fänge als Punkte, Beißfenster als Petrol-Strich) und Sätze statt Zahlenkacheln („Zwei Fänge am Ammersee.“).",
     [c_heute, c_ergebnis, c_liste, c_stat, c_ich]),
]
NAMES = ["Heute", "Fang-Ergebnis", "Fangbuch", "Statistik", "Ich"]


def main():
    fonts = ('<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>'
             '<link href="https://fonts.googleapis.com/css2?family=Manrope:wght@300;400;500;600&family=Plus+Jakarta+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">')
    body = []
    for key, cls, name, acc, insp, font, sw, forms, marks, screens in STYLES:
        sws = "".join(f'<span><i style="background:{c}"></i>{c} {n}</span>' for c, n in sw)
        ph = ""
        for i, fn in enumerate(screens, 1):
            ph += f'<div class="screen-wrap"><div class="lab">{i} · {NAMES[i-1]}</div><div class="phone {cls}" id="{key}-{i}">{fn()}</div></div>'
        body.append(f'''<section class="style-row"><div class="style-head"><h2>Stil {cls} · {name}</h2>
<p>{insp}</p><p><b>Schrift:</b> {font}. <b>Formen:</b> {forms}</p><p><b>Markenzeichen:</b> {marks}</p>
<div class="swatches">{sws}</div></div><div class="screens">{ph}</div></section>''')
    html = f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Fangbuch leichte Entwürfe</title>{fonts}<style>{CSS}</style></head><body><div class="page">
<h1>Fangbuch · drei leichte Grundstile</h1>
<p class="lede">Neue Entwürfe (Fassung 4) nach dem Projektstandard: weiß oder kühles Hellgrau, feine Karten, leichte große Zahlen, ein einziger
Pillen-Knopf, Petrol-Türkis als Akzent. Jede Zeile ist ein Stil, gezeigt an denselben fünf Bildschirmen mit denselben Beispielen
(Hecht 64 cm am Ammersee, Gummifisch 12 cm). Die Länge erscheint ehrlich als Spanne, das Urteil mit Quelle. Ampelfarben nur als kleiner Punkt.
Empfehlung und Selbstprüfung: README.md im selben Ordner.</p>
{"".join(body)}</div></body></html>'''
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(html)
    print("geschrieben:", os.path.abspath(OUT))


if __name__ == "__main__":
    main()
