# Restitu Design v2 – Grundlage: Grundstile, Symbole, Telefon-Rahmen, Markenzeichen
# Projektstandard: koordination/DESIGN_STANDARD.md (weiß/kühles Grau, eine Akzentfarbe, feine Karten, Systemschrift)

STILE = [
    dict(name="Rückweg", fam="Schwarz/Monochrom", ac="#15171C", tint="#ECEEF2",
         font="SF Pro / -apple-system", r="22", sh="0 4 16 rgba(0,0,0,.05)", bgname="#F6F7F9 kühles Grau, Karten #FFFFFF",
         css="--bg:#F6F7F9;--card:#FFFFFF;--cardline:transparent;--sh:0 4 16px rgba(0,0,0,.05);--r:22px;--ac:#15171C;--acInk:#15171C;"
             "--tint:#ECEEF2;--onac:#FFFFFF;--btn:#15171C;--btnInk:#FFFFFF;--acSoft:#9EA3AD;"
             "--font:-apple-system,'SF Pro Text','SF Pro Display',Inter,system-ui,sans-serif;--num:-apple-system,'SF Pro Rounded',Inter,system-ui,sans-serif;"),
    dict(name="Rücklicht", fam="Orange", ac="#F25C05", tint="#FFEEE4",
         font="Inter", r="18", sh="keiner, Flächen hellgrau auf Weiß", bgname="#FFFFFF Weiß, Flächen #F6F7F9",
         css="--bg:#FFFFFF;--card:#F6F7F9;--cardline:transparent;--sh:none;--r:18px;--ac:#F25C05;--acInk:#C94800;"
             "--tint:#FFEEE4;--onac:#FFFFFF;--btn:#F25C05;--btnInk:#FFFFFF;--acSoft:#F9AE85;"
             "--font:Inter,system-ui,sans-serif;--num:Inter,system-ui,sans-serif;"),
    dict(name="Orchidee", fam="Lila-Pink", ac="#B0369B", tint="#F7E8F3",
         font="Manrope", r="24", sh="0 6 20 rgba(17,17,26,.06)", bgname="#FAFAFB, Karten #FFFFFF",
         css="--bg:#FAFAFB;--card:#FFFFFF;--cardline:transparent;--sh:0 6px 20px rgba(17,17,26,.06);--r:24px;--ac:#B0369B;--acInk:#A02E8C;"
             "--tint:#F7E8F3;--onac:#FFFFFF;--btn:#B0369B;--btnInk:#FFFFFF;--acSoft:#DDA2D2;"
             "--font:Manrope,Inter,system-ui,sans-serif;--num:Manrope,Inter,system-ui,sans-serif;"),
    dict(name="Zitrus", fam="Gelb (sparsam, Knopf schwarz)", ac="#FFCC1A", tint="#FFF6CF",
         font="Plus Jakarta Sans", r="16", sh="keiner, feine Linie #ECEDF0", bgname="#FFFFFF Weiß, Flächen #F7F7F8",
         css="--bg:#FFFFFF;--card:#F7F7F8;--cardline:#ECEDF0;--sh:none;--r:16px;--ac:#FFCC1A;--acInk:#15171C;"
             "--tint:#FFF6CF;--onac:#15171C;--btn:#15171C;--btnInk:#FFFFFF;--acSoft:#FFE27A;"
             "--font:'Plus Jakarta Sans',Inter,system-ui,sans-serif;--num:'Plus Jakarta Sans',Inter,system-ui,sans-serif;"),
    dict(name="Tinte", fam="Tintenblau (kühl, Runde 2)", ac="#1D3C8F", tint="#EAEEF8",
         font="SF Pro / -apple-system", r="20", sh="keiner; Listen direkt auf der Fläche, Karten nur für Eingaben", bgname="#FFFFFF Weiß, Flächen #F6F7F9",
         css="--bg:#FFFFFF;--card:#F6F7F9;--cardline:transparent;--sh:none;--r:20px;--ac:#1D3C8F;--acInk:#1D3C8F;"
             "--tint:#EAEEF8;--onac:#FFFFFF;--btn:#1D3C8F;--btnInk:#FFFFFF;--acSoft:#8FA0CC;"
             "--font:-apple-system,'SF Pro Text','SF Pro Display',Inter,system-ui,sans-serif;--num:-apple-system,'SF Pro Rounded',Inter,system-ui,sans-serif;"),
]
EMPF_STIL = 4

def _s(d, w=1.6, size=22, extra=""):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" '
            f'stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" {extra}>{d}</svg>')

IC = {
    "uhr": '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
    "sucher": '<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/><circle cx="12" cy="12" r="3"/>',
    "liste": '<path d="M9 6.5h11M9 12h11M9 17.5h11"/><circle cx="4.8" cy="6.5" r=".9"/><circle cx="4.8" cy="12" r=".9"/><circle cx="4.8" cy="17.5" r=".9"/>',
    "akte": '<path d="M3.5 7.5a2 2 0 0 1 2-2h4l2 2h7a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z"/>',
    "ich": '<circle cx="12" cy="8.5" r="3.5"/><path d="M5 19.5c1.2-3.2 3.8-4.8 7-4.8s5.8 1.6 7 4.8"/>',
    "pfeil": '<path d="M9 5l7 7-7 7"/>',
    "zurueck": '<path d="M15 5l-7 7 7 7"/>',
    "kopie": '<rect x="8.5" y="8.5" width="11" height="11" rx="2.5"/><path d="M15.5 8.5V6.5a2 2 0 0 0-2-2h-7a2 2 0 0 0-2 2v7a2 2 0 0 0 2 2h2"/>',
    "mail": '<rect x="3.5" y="5.5" width="17" height="13" rx="2.5"/><path d="M4 7l8 6 8-6"/>',
    "kamera": '<path d="M4 8.5a2 2 0 0 1 2-2h2l1.5-2h5L16 6.5h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z"/><circle cx="12" cy="13" r="3.5"/>',
    "haken": '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    "glocke": '<path d="M6.5 16.5V11a5.5 5.5 0 0 1 11 0v5.5l1.5 1.5h-14z"/><path d="M10 20.5a2 2 0 0 0 4 0"/>',
    "schild": '<path d="M12 3.5l7 2.5v5.5c0 4.5-3 7.8-7 9-4-1.2-7-4.5-7-9V6z"/>',
    "suche": '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>',
    "x": '<path d="M6 6l12 12M18 6L6 18"/>',
    "flug": '<path d="M12 3.5c.8 0 1.4.7 1.4 1.6v4.6l6.6 4v1.8l-6.6-2v4.1l2 1.5v1.4L12 19.6l-3.4.9v-1.4l2-1.5v-4.1l-6.6 2v-1.8l6.6-4V5.1c0-.9.6-1.6 1.4-1.6z"/>',
    "zug": '<rect x="6" y="3.5" width="12" height="13" rx="3"/><path d="M6 11h12M9 20l-1.5 1M15 20l1.5 1M9 16.5L8 19M15 16.5l1 2.5"/><circle cx="9.5" cy="13.8" r=".6"/><circle cx="14.5" cy="13.8" r=".6"/>',
    "dok": '<path d="M7 3.5h7l4 4V19a1.5 1.5 0 0 1-1.5 1.5h-9.5A1.5 1.5 0 0 1 5.5 19V5A1.5 1.5 0 0 1 7 3.5z"/><path d="M14 3.5V8h4M8.5 12.5h7M8.5 16h5"/>',
    "ab": '<path d="M12 4v11M7.5 10.5L12 15l4.5-4.5M5 19.5h14"/>',
    "muell": '<path d="M5 7h14M10 7V5h4v2M7 7l1 12.5h8L17 7"/>',
    "info": '<circle cx="12" cy="12" r="8.5"/><path d="M12 11v5.5M12 7.8v.1"/>',
    "plus": '<path d="M12 5v14M5 12h14"/>',
    "kalender": '<rect x="4" y="5.5" width="16" height="14" rx="2.5"/><path d="M4 10h16M8.5 3.5v4M15.5 3.5v4"/>',
    "welt": '<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12h17M12 3.5c2.5 2.6 3.5 5.4 3.5 8.5s-1 5.9-3.5 8.5c-2.5-2.6-3.5-5.4-3.5-8.5s1-5.9 3.5-8.5z"/>',
    "sprache": '<path d="M4 6h9M8.5 4v2M6 6c.5 3 2.5 5.5 5.5 7M11 6c-.5 3-2.5 5.5-6 7.5"/><path d="M12.5 20l3.5-8.5 3.5 8.5M13.7 17h4.6"/>',
    "haus": '<path d="M4.5 11L12 4.5l7.5 6.5V19a1.5 1.5 0 0 1-1.5 1.5H6A1.5 1.5 0 0 1 4.5 19z"/><path d="M10 20.5v-5h4v5"/>',
    "stern": '<path d="M12 4l2.4 5 5.4.6-4 3.7 1.1 5.3L12 16l-4.9 2.6 1.1-5.3-4-3.7 5.4-.6z"/>',
    "schloss": '<rect x="5.5" y="10.5" width="13" height="9.5" rx="2.5"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>',
    "waage": '<path d="M12 4v16M7 20h10M5 7h14M5 7l-2.5 6a2.8 2.8 0 0 0 5 0zM19 7l-2.5 6a2.8 2.8 0 0 0 5 0z"/>',
    "teilen": '<path d="M12 15V4M8 7.5L12 3.5l4 4M6.5 11H6a1.5 1.5 0 0 0-1.5 1.5v6A1.5 1.5 0 0 0 6 20h12a1.5 1.5 0 0 0 1.5-1.5v-6A1.5 1.5 0 0 0 18 11h-.5"/>',
}

def ic(name, size=22, w=1.6, style=""):
    return _s(IC[name], w, size, f'style="{style}"' if style else "")

STATUS = ('<div class="sb"><span>9:41</span><span class="sbr">'
          '<svg width="17" height="11" viewBox="0 0 17 11"><rect x="0" y="7" width="3" height="4" rx="1" fill="currentColor"/>'
          '<rect x="4.5" y="5" width="3" height="6" rx="1" fill="currentColor"/><rect x="9" y="2.5" width="3" height="8.5" rx="1" fill="currentColor"/>'
          '<rect x="13.5" y="0" width="3" height="11" rx="1" fill="currentColor"/></svg>'
          '<svg width="16" height="11" viewBox="0 0 16 11" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">'
          '<path d="M1.5 4a9.5 9.5 0 0 1 13 0M4 6.6a6 6 0 0 1 8 0"/><circle cx="8" cy="9.3" r="1" fill="currentColor" stroke="none"/></svg>'
          '<svg width="26" height="12" viewBox="0 0 26 12" fill="none"><rect x=".7" y=".7" width="22" height="10.6" rx="3.3" stroke="currentColor" opacity=".4"/>'
          '<rect x="2.4" y="2.4" width="17" height="7.2" rx="2" fill="currentColor"/><path d="M24.3 4v4" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" opacity=".5"/></svg>'
          '</span></div>')

TABS = [("Fristen", "uhr"), ("Prüfen", "sucher"), ("Verfahren", "liste"), ("Akten", "akte"), ("Ich", "ich")]

def tabbar(aktiv):
    t = "".join(f'<div class="tab{" on" if n == aktiv else ""}">{ic(i, 24, 1.5)}<span>{n}</span></div>' for n, i in TABS)
    return f'<div class="tabbar">{t}</div>'

MF_TABS = [("Entdecken", "haus"), ("Anträge", "dok"), ("Prämien", "stern"), ("Profil", "ich")]

def mftabs(aktiv):
    t = "".join(f'<div class="tab{" on" if n == aktiv else ""}">{ic(i, 24, 1.8)}<span>{n}</span></div>' for n, i in MF_TABS)
    return f'<div class="tabbar mft">{t}</div>'

def phone(inner, tabs="", mf=False):
    cls = "phone mf" if mf else "phone"
    return f'<div class="{cls}">{STATUS}<div class="scr{" notab" if not tabs else ""}">{inner}</div>{tabs}</div>'

# ---------- Markenzeichen 1: Fristfaden ----------
def fristfaden(nodes, done_upto, cur, w=318, heute=None):
    """nodes: [(titel, datum)]; bis done_upto erledigt; cur = laufende Frist; heute = Anteil 0..1 zwischen erledigt und laufend"""
    n = len(nodes); x0, x1 = 14, w - 14; step = (x1 - x0) / (n - 1); Y = 22
    xs = [x0 + i * step for i in range(n)]
    xd = xs[done_upto]
    xh = xd + (xs[cur] - xd) * (heute if heute is not None else 0)
    s = [f'<svg width="{w}" height="74" viewBox="0 0 {w} 74" class="faden" style="display:block">']
    s.append(f'<line x1="{x0}" y1="{Y}" x2="{x1}" y2="{Y}" stroke="var(--line2)" stroke-width="2" stroke-linecap="round"/>')
    s.append(f'<line x1="{x0}" y1="{Y}" x2="{xh:.1f}" y2="{Y}" stroke="var(--ac)" stroke-width="2.5" stroke-linecap="round"/>')
    if heute is not None:
        s.append(f'<circle cx="{xh:.1f}" cy="{Y}" r="3" fill="var(--ac)"/>')
        s.append(f'<text x="{xh:.1f}" y="9" text-anchor="middle" class="fd-h">heute</text>')
    for i, (t, d) in enumerate(nodes):
        x = xs[i]
        if i <= done_upto:
            s.append(f'<circle cx="{x}" cy="{Y}" r="7.5" fill="var(--ac)"/><path d="M{x-3.2} {Y+.2}l2.1 2.1 4.2-4.4" stroke="var(--onac)" stroke-width="1.7" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
        elif i == cur:
            s.append(f'<circle cx="{x}" cy="{Y}" r="7.5" fill="var(--cardsolid)" stroke="var(--ac)" stroke-width="2.5"/><circle cx="{x}" cy="{Y}" r="2.8" fill="var(--ac)"/>')
        else:
            s.append(f'<circle cx="{x}" cy="{Y}" r="6" fill="var(--cardsolid)" stroke="var(--line3)" stroke-width="1.6"/>')
        anc = "start" if i == 0 else ("end" if i == n - 1 else "middle")
        xx = x - 7 if i == 0 else (x + 7 if i == n - 1 else x)
        s.append(f'<text x="{xx}" y="50" text-anchor="{anc}" class="fd-t{" fd-c" if i == cur else ""}">{t}</text>')
        s.append(f'<text x="{xx}" y="66" text-anchor="{anc}" class="fd-d">{d}</text>')
    s.append('</svg>')
    return "".join(s)

# ---------- Markenzeichen 2: Rückhol-Bogen ----------
def rueckbogen(zurueck=422.48, offen=400.0, abgelehnt=0.0, w=318, h=92):
    total = zurueck + offen + abgelehnt
    x0, x1 = 22, w - 40; r = 26; y1, y2 = 18, 18 + 2 * r
    L = x1 - x0
    xz = x0 + L * zurueck / total
    xo = xz + L * offen / total
    s = [f'<svg width="{w}" height="{h}" viewBox="0 0 {w} {h}" class="bogen">']
    # Hinweg: gefordert
    s.append(f'<line x1="{x0}" y1="{y1}" x2="{x1}" y2="{y1}" stroke="var(--line3)" stroke-width="2" stroke-linecap="round"/>')
    s.append(f'<circle cx="{x0}" cy="{y1}" r="4" fill="var(--cardsolid)" stroke="var(--line3)" stroke-width="2"/>')
    s.append(f'<path d="M{x1} {y1} A{r} {r} 0 0 1 {x1} {y2}" fill="none" stroke="var(--line3)" stroke-width="2"/>')
    # Rückweg: offen gestrichelt, zurück voll
    if abgelehnt:
        s.append(f'<line x1="{xo}" y1="{y2}" x2="{x1}" y2="{y2}" stroke="#E5484D" stroke-width="5" stroke-linecap="round" opacity=".35"/>')
    s.append(f'<line x1="{xz+4}" y1="{y2}" x2="{xo if abgelehnt else x1}" y2="{y2}" stroke="var(--ac)" stroke-width="5" stroke-dasharray="2 8" stroke-linecap="round"/>')
    s.append(f'<line x1="{x0+6}" y1="{y2}" x2="{xz}" y2="{y2}" stroke="var(--ac)" stroke-width="5" stroke-linecap="round"/>')
    s.append(f'<path d="M{x0+12} {y2-8}L{x0+2} {y2}L{x0+12} {y2+8}" fill="none" stroke="var(--ac)" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>')
    s.append(f'<text x="{x0+10}" y="{y1-6}" class="bg-l">gefordert {fmt(total)} €</text>')
    s.append(f'<text x="{x0}" y="{y2+24}" class="bg-l">bei Ihnen</text>')
    s.append('</svg>')
    return "".join(s)

def fmt(v):
    s = f"{v:,.2f}".replace(",", "X").replace(".", ",").replace("X", ".")
    return s

def legende(items):
    return '<div class="leg">' + "".join(
        f'<div><b><span class="lk" style="{st}"></span>{b}</b><small>{a}</small></div>' for a, b, st in items) + '</div>'

CSS = r"""
*{box-sizing:border-box;margin:0;padding:0}
body{font-family:Inter,system-ui,sans-serif;background:#F3F4F6;color:#111318;-webkit-font-smoothing:antialiased}
.wrap{max-width:1760px;margin:0 auto;padding:40px 32px 80px}
h1{font-size:34px;font-weight:650;letter-spacing:-.02em}
h2{font-size:24px;font-weight:620;letter-spacing:-.01em;margin:56px 0 6px}
.lead{color:#6B7280;font-size:15px;max-width:980px;line-height:1.5;margin-top:8px}
.stile{display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-top:24px}
.stil{background:#fff;border-radius:18px;padding:18px;cursor:pointer;border:1.5px solid transparent;box-shadow:0 4px 16px rgba(0,0,0,.04)}
.stil.on{border-color:#111318}
.stil .sw{display:flex;gap:6px;margin-bottom:12px}.stil .sw i{width:28px;height:28px;border-radius:50%;display:block;border:1px solid #E5E7EB}
.stil b{font-size:17px}.stil p{font-size:13px;color:#6B7280;line-height:1.45;margin-top:4px}
.empf{background:#fff;border-radius:18px;padding:18px 20px;margin-top:16px;font-size:14px;line-height:1.55;box-shadow:0 4px 16px rgba(0,0,0,.04)}
.pts{font-size:13px;color:#6B7280;margin-top:4px}
.grid{display:grid;grid-template-columns:repeat(4,390px);gap:28px;margin-top:20px;justify-content:start}
.var h3{font-size:15px;font-weight:620;margin:14px 0 4px}
.var p{font-size:13px;color:#4B5563;line-height:1.45;width:390px}
.var .anders{color:#6B7280;font-size:12px;margin-top:4px}
.pill{display:inline-block;font-size:12px;font-weight:600;padding:3px 10px;border-radius:999px;background:#111318;color:#fff;margin-left:6px;vertical-align:2px}
.pill.mfp{background:#E5E7EB;color:#374151}

/* Telefon */
.phone{--fg:#111318;--mute:#6B7280;--line:#ECEDF0;--line2:#E3E5E9;--line3:#C4C8CF;--cardsolid:#fff;--ok:#16A34A;--okt:#E7F6EC;--okInk:#137A3A;--warn:#F59E0B;--warnt:#FFF4E0;--warnInk:#8A5300;--bad:#E5484D;--badt:#FDECEC;--badInk:#B42328;
 width:390px;height:844px;border-radius:44px;overflow:hidden;position:relative;background:var(--bg);color:var(--fg);font-family:var(--font);box-shadow:0 0 0 1px #E5E7EB,0 20px 50px rgba(0,0,0,.08)}
.sb{height:50px;display:flex;justify-content:space-between;align-items:center;padding:6px 30px 0 34px;font-weight:600;font-size:16px}
.sbr{display:flex;gap:6px;align-items:center}
.scr{position:absolute;top:50px;left:0;right:0;bottom:84px;padding:6px 20px 0;overflow:hidden}
.scr.notab{bottom:0}
.tabbar{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:1px solid var(--line);display:flex;justify-content:space-around;padding:8px 6px 0}
.tab{display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10.5px;font-weight:500;color:#9AA0A8;width:70px}
.tab.on{color:var(--acInk)}
.h1{font-size:30px;font-weight:650;letter-spacing:-.025em;line-height:1.1}
.h2{font-size:19px;font-weight:620;letter-spacing:-.01em}
.h3{font-size:16px;font-weight:600}
.sub{color:var(--mute);font-size:14px;line-height:1.4}
.sm{color:var(--mute);font-size:12.5px;line-height:1.4}
.num{font-family:var(--num);font-weight:300;letter-spacing:-.03em;line-height:1}
.card{background:var(--card);border-radius:var(--r);box-shadow:var(--sh);border:1px solid var(--cardline);padding:16px}
.row{display:flex;align-items:center;gap:12px;padding:11px 0;border-top:1px solid var(--line)}
.row:first-child{border-top:0}
.grow{flex:1;min-width:0}
.btn{background:var(--btn);color:var(--btnInk);border-radius:999px;height:52px;display:flex;align-items:center;justify-content:center;gap:8px;font-weight:600;font-size:16px}
.btn2{background:var(--tint);color:var(--acInk);border-radius:999px;height:48px;display:flex;align-items:center;justify-content:center;gap:8px;font-weight:600;font-size:15px}
.btn3{border:1px solid var(--line2);color:var(--fg);border-radius:999px;height:48px;display:flex;align-items:center;justify-content:center;gap:8px;font-weight:550;font-size:15px;background:var(--cardsolid)}
.chip{display:inline-flex;align-items:center;gap:4px;font-size:12px;font-weight:550;padding:3px 9px;border-radius:999px;background:var(--tint);color:var(--acInk);white-space:nowrap;align-self:flex-start}
.chip.g{background:#F1F2F4;color:#4B5563}.chip.ok{background:var(--okt);color:var(--okInk)}.chip.wa{background:var(--warnt);color:var(--warnInk)}.chip.bad{background:var(--badt);color:var(--badInk)}
.dot{width:8px;height:8px;border-radius:50%;display:inline-block}
.seg{display:flex;background:#EEF0F3;border-radius:999px;padding:3px;font-size:13.5px;font-weight:550}
.seg div{flex:1;text-align:center;padding:7px 0;border-radius:999px;color:#4B5563}
.seg .on{background:#fff;color:var(--fg);box-shadow:0 1px 4px rgba(0,0,0,.08)}
.field{background:var(--cardsolid);border:1px solid var(--line2);border-radius:14px;padding:8px 12px}
.field small{display:block;font-size:11.5px;color:var(--mute)}.field b{font-size:16px;font-weight:550}
.ico{width:38px;height:38px;border-radius:12px;background:var(--tint);color:var(--acInk);display:flex;align-items:center;justify-content:center;flex:none}
.ico.g{background:#F1F2F4;color:#4B5563}
.mark{background:var(--tint);border-radius:4px;padding:0 3px}
.faden text,.bogen text{font-family:var(--font)}
.fd-t{font-size:12px;font-weight:600;fill:#111318}.fd-c{fill:var(--acInk)}.fd-d{font-size:11.5px;fill:#6B7280}.fd-h{font-size:10.5px;fill:var(--acInk);font-weight:600}
.bg-l{font-size:11.5px;fill:#6B7280}
.leg{display:flex;gap:18px;margin-top:4px}.leg div{display:flex;flex-direction:column;gap:2px;font-size:15px}
.leg b{font-weight:600;font-size:15px;display:flex;align-items:center;gap:6px}.leg small{font-size:12px;color:var(--mute);padding-left:16px}
.lk{width:10px;height:10px;border-radius:3px;display:inline-block;margin-right:0;flex:none}
.chev{color:#B4B9C1;display:flex}
.amt{font-family:var(--num);font-weight:500;font-size:16px;white-space:nowrap}
.letter{font-size:13.5px;line-height:1.55;color:#1F2329}
.hr{height:1px;background:var(--line);margin:12px 0}
.tog{width:46px;height:28px;border-radius:999px;background:#E3E5E9;position:relative;flex:none}
.tog:after{content:"";position:absolute;top:3px;left:3px;width:22px;height:22px;border-radius:50%;background:#fff;box-shadow:0 1px 3px rgba(0,0,0,.2)}
.tog.on{background:var(--ac)}.tog.on:after{left:21px}

/* Nachzeichnung Marktführer (fest, unabhängig vom Grundstil) */
.phone.mf{--bg:#FFFFFF;--card:#FFFFFF;--cardline:#E8EAED;--sh:0 2px 8px rgba(0,0,0,.06);--r:14px;--ac:#12B76A;--acInk:#0B7A47;--tint:#E3F8EE;--onac:#fff;--btn:#0B1F33;--btnInk:#fff;--font:Inter,system-ui,sans-serif;--num:Inter,system-ui,sans-serif}
.mft .tab.on{color:#0B1F33}
.logo{width:44px;height:44px;border-radius:10px;background:#E9ECF0;color:#9AA1AB;font-size:9.5px;font-weight:700;display:flex;align-items:center;justify-content:center;flex:none;letter-spacing:.02em}
.badge{display:inline-block;font-size:11px;font-weight:650;padding:3px 8px;border-radius:6px;background:#E3F8EE;color:#0B7A47}
.badge.o{background:#FFF1E0;color:#A55A00}
"""
