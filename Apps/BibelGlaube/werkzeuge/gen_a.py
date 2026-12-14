#!/usr/bin/env python3
"""Erzeugt Satz A der Entwürfe (A1 Pergament hell, A2 Abendblau dunkel)."""
import os
OUT = "/home/user/Neue-App/Apps/BibelGlaube/entwuerfe/quellen/a"

THEMES = {
 "A1": dict(bg="#F4EFE5", card="#FFFDF8", line="#E2D9C9", ink="#2A2520", mu="#665D52", ac="#1E5B57", acfg="#FFFFFF",
            soft="#E3EEEC", gold="#8A6416", goldbg="#F6EBCF", hl="#F4E3A1", bar="#FFFDF8", barline="#E2D9C9",
            serif="'Literata',Georgia,serif", sans="'Source Sans 3',system-ui,sans-serif",
            fonts="family=Literata:opsz,wght@7..72,400;7..72,600&family=Source+Sans+3:wght@400;600;700",
            radius="14px", btnr="12px"),
 "A2": dict(bg="#0F1B2A", card="#182839", line="#26394F", ink="#F1EBDF", mu="#AEB8C5", ac="#E8B75E", acfg="#1A1408",
            soft="#22364C", gold="#E8B75E", goldbg="#2A3442", hl="#5A4A1E", bar="#0B1521", barline="#22344A",
            serif="'EB Garamond',Georgia,serif", sans="'Inter',system-ui,sans-serif",
            fonts="family=EB+Garamond:wght@400;600&family=Inter:wght@400;600;700",
            radius="22px", btnr="999px"),
}

ICONS = {
 "home": '<path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/>',
 "book": '<path d="M4 5c3-1 6-1 8 1 2-2 5-2 8-1v14c-3-1-6-1-8 1-2-2-5-2-8-1z"/><path d="M12 6v14"/>',
 "plan": '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M9 3v4M15 3v4M8 14l2 2 4-4"/>',
 "compass": '<circle cx="12" cy="12" r="8"/><path d="M15 9l-2 5-4 1 2-5z"/>',
 "me": '<circle cx="12" cy="8" r="4"/><path d="M4 20c1-4 4-6 8-6s7 2 8 6"/>',
 "search": '<circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/>',
 "note": '<path d="M5 4h10l4 4v12H5z"/><path d="M9 12h6M9 16h4"/>',
 "mark": '<path d="M7 4h10v16l-5-4-5 4z"/>',
 "copy": '<rect x="8" y="8" width="11" height="12" rx="2"/><path d="M5 16V5a1 1 0 0 1 1-1h9"/>',
 "share": '<path d="M12 4v11M8 8l4-4 4 4"/><path d="M5 13v6h14v-6"/>',
 "flame": '<path d="M12 3c1 4 5 5 5 10a5 5 0 0 1-10 0c0-3 2-4 2-6 2 1 3 2 3 4"/>',
 "pray": '<path d="M12 4c-2 3-4 6-4 10v6M12 4c2 3 4 6 4 10v6M8 20h8"/>',
 "check": '<path d="M5 12l5 5 9-10"/>',
 "chev": '<path d="M9 6l6 6-6 6"/>',
 "bell": '<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
 "aa": '<path d="M3 18l5-12 5 12M5 14h6M15 18l3-8 3 8M16 16h4"/>',
 "lock": '<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
 "close": '<path d="M6 6l12 12M18 6L6 18"/>',
 "back": '<path d="M15 6l-6 6 6 6"/>',
}
def ic(n, s=24, c="currentColor", w=2):
    return f'<svg aria-hidden="true" width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round">{ICONS[n]}</svg>'

def css(t):
    return f"""
body{{margin:0;background:#ddd}}
.ph{{width:390px;height:844px;overflow:hidden;position:relative;font-family:{t['sans']};color:{t['ink']};background:{t['bg']};display:flex;flex-direction:column}}
.ph *{{box-sizing:border-box}}
.st{{height:44px;display:flex;align-items:center;justify-content:space-between;padding:0 24px;font:600 15px {t['sans']}}}
.hd{{display:flex;align-items:center;justify-content:space-between;padding:4px 16px 8px;min-height:52px}}
.hd h1{{margin:0;font:600 28px/1.1 {t['serif']}}}
.ib{{width:44px;height:44px;border:0;background:transparent;display:flex;align-items:center;justify-content:center;color:{t['ink']};border-radius:12px}}
.sc{{flex:1;overflow:hidden;padding:4px 16px 12px;display:flex;flex-direction:column;gap:12px}}
.cd{{background:{t['card']};border:1px solid {t['line']};border-radius:{t['radius']};padding:16px}}
.lb{{font-size:12px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:{t['mu']};margin:0}}
.mu{{color:{t['mu']}}}
.vs{{font:400 19px/1.5 {t['serif']};margin:8px 0 6px}}
.ref{{font-weight:600;color:{t['ac']};font-size:15px}}
.btn{{display:inline-flex;align-items:center;justify-content:center;gap:8px;height:48px;padding:0 20px;border:0;border-radius:{t['btnr']};font:700 16px {t['sans']};background:{t['ac']};color:{t['acfg']}}}
.btn.ghost{{background:transparent;color:{t['ac']};border:1.5px solid {t['ac']}}}
.row{{display:flex;align-items:center;gap:12px;min-height:52px}}
.row+.row{{border-top:1px solid {t['line']}}}
.f1{{flex:1;min-width:0}}
.t{{font-size:16px;font-weight:600;margin:0}}
.s{{font-size:14px;color:{t['mu']};margin:2px 0 0}}
.pill{{display:inline-flex;align-items:center;gap:6px;font-size:13px;font-weight:700;padding:5px 10px;border-radius:999px;background:{t['goldbg']};color:{t['gold']}}}
.prog{{height:8px;border-radius:4px;background:{t['soft']};overflow:hidden}}.prog i{{display:block;height:100%;background:{t['ac']};border-radius:4px}}
.tb{{display:flex;align-items:flex-start;justify-content:space-around;height:84px;padding:8px 4px 0;background:{t['bar']};border-top:1px solid {t['barline']};flex:none}}
.ti{{display:flex;flex-direction:column;align-items:center;gap:3px;width:70px;font-size:11px;font-weight:600;color:{t['mu']};padding-top:2px}}
.ti.on{{color:{t['ac']}}}
.ti .dot{{width:44px;height:30px;border-radius:15px;display:flex;align-items:center;justify-content:center}}
.ti.on .dot{{background:{t['soft']}}}
.chip{{display:inline-flex;align-items:center;height:36px;padding:0 14px;border:1px solid {t['line']};border-radius:999px;font-size:14px;font-weight:600;background:{t['card']};white-space:nowrap}}
.rd p{{font:400 18px/1.62 {t['serif']};margin:0 0 10px}}
.rd sup{{font:700 11px {t['sans']};color:{t['mu']};margin-right:4px}}
"""

def page(name, title, t, body, w=390):
    return f"""<!doctype html>
<html lang="de"><head><meta charset="utf-8"><title>{title}</title>
<link href="https://fonts.googleapis.com/css2?{t['fonts']}&display=swap" rel="stylesheet">
<style>{css(t)}</style></head><body>
{body}
</body></html>
"""

def status():
    return '<div class="st"><span>9:41</span><span>●●● ▮</span></div>'

def tabbar(active):
    items = [("home","Heute"),("book","Bibel"),("plan","Pläne"),("compass","Entdecken"),("me","Ich")]
    h = '<nav class="tb" aria-label="Menü">'
    for k,l in items:
        on = " on" if l==active else ""
        h += f'<div class="ti{on}"><span class="dot">{ic(k)}</span><span>{l}</span></div>'
    return h + '</nav>'

JES = "fürchte dich nicht, ich bin mit dir; weiche nicht, denn ich bin dein Gott; ich stärke dich, ich helfe dir auch, ich erhalte dich durch die rechte Hand meiner Gerechtigkeit."
JOH = {14:"Und wie Mose in der Wüste eine Schlange erhöht hat, also muß des Menschen Sohn erhöht werden,",
15:"auf das alle, die an ihn glauben, nicht verloren werden, sondern das ewige Leben haben.",
16:"Also hat Gott die Welt geliebt, daß er seinen eingeborenen Sohn gab, auf daß alle, die an ihn glauben, nicht verloren werden, sondern das ewige Leben haben.",
17:"Denn Gott hat seinen Sohn nicht gesandt in die Welt, daß er die Welt richte, sondern daß die Welt durch ihn selig werde.",
18:"Wer an ihn glaubt, der wird nicht gerichtet; wer aber nicht glaubt, der ist schon gerichtet, denn er glaubt nicht an den Namen des eingeborenen Sohnes Gottes.",
19:"Das ist aber das Gericht, daß das Licht in die Welt gekommen ist, und die Menschen liebten die Finsternis mehr als das Licht; denn ihre Werke waren böse.",
20:"Wer arges tut, der haßt das Licht und kommt nicht an das Licht, auf daß seine Werke nicht gestraft werden.",
21:"Wer aber die Wahrheit tut, der kommt an das Licht, daß seine Werke offenbar werden; denn sie sind in Gott getan."}

# ---------- Screens ----------
def start(v, t):
    if v == "A1":
        body = f"""<div class="ph">{status()}<header class="hd"><div><p class="lb">Sonntag, 14. Dezember</p><h1>Heute</h1></div><span class="pill">{ic('flame',16)} 6 Tage</span></header>
<div class="sc">
<div class="cd" style="background:{t['ac']};border:0;color:#fff"><p class="lb" style="color:#CFE3E0">Vers des Tages</p><p class="vs" style="color:#fff">„{JES}“</p><p style="margin:0;font-weight:600;color:#E7F1EF">Jesaja 41,10</p></div>
<div class="cd"><p class="lb">Heutiger Plan</p><p class="t" style="margin-top:6px;font:600 19px {t['serif']}">Psalmen in 30 Tagen</p><p class="s">Tag 5 von 30 · Psalm 23–25 · ca. 6 Minuten</p><div class="prog" style="margin:12px 0"><i style="width:17%"></i></div><button class="btn" style="width:100%">{ic('book',20)} Lesen</button></div>
<div class="cd" style="padding:4px 16px"><div class="row">{ic('book',22,t['ac'])}<div class="f1"><p class="t">Weiterlesen</p><p class="s">Johannes 3 · Luther 1912</p></div>{ic('chev',20,t['mu'])}</div><div class="row">{ic('pray',22,t['ac'])}<div class="f1"><p class="t">Für Mama: Genesung</p><p class="s">Gebetsanliegen seit 3 Tagen</p></div>{ic('chev',20,t['mu'])}</div></div>
</div>{tabbar('Heute')}</div>"""
    else:
        body = f"""<div class="ph">{status()}<div class="sc" style="gap:14px">
<div style="display:flex;justify-content:space-between;align-items:center"><p class="lb">So · 14. Dezember</p><span class="pill">{ic('flame',16)} 6 Tage in Folge</span></div>
<div style="padding:18px 4px 6px;text-align:center"><p class="lb" style="color:{t['ac']}">Vers des Tages</p><p class="vs" style="font-size:25px;line-height:1.4">„{JES}“</p><p class="ref">Jesaja 41,10</p></div>
<div class="cd" style="display:flex;gap:14px;align-items:center"><div style="width:64px;height:64px;border-radius:50%;background:conic-gradient({t['ac']} 0 17%,{t['soft']} 17% 100%);display:flex;align-items:center;justify-content:center"><div style="width:50px;height:50px;border-radius:50%;background:{t['card']};display:flex;align-items:center;justify-content:center;font-weight:700">5/30</div></div><div class="f1"><p class="t">Psalmen in 30 Tagen</p><p class="s">Heute: Psalm 23–25</p></div><button class="btn" style="height:44px;padding:0 16px">Lesen</button></div>
<div style="display:flex;gap:12px"><div class="cd f1" style="padding:14px">{ic('book',22,t['ac'])}<p class="t" style="margin-top:8px">Weiterlesen</p><p class="s">Johannes 3</p></div><div class="cd f1" style="padding:14px">{ic('pray',22,t['ac'])}<p class="t" style="margin-top:8px">Gebet</p><p class="s">Für Mama: Genesung</p></div></div>
</div>{tabbar('Heute')}</div>"""
    return body

def lesen(v, t):
    verses = ""
    for n, s in JOH.items():
        style = ""
        if n == 14: style = f"background:{t['hl']};border-radius:4px;padding:0 2px"
        if n == 16: style = f"text-decoration:underline;text-decoration-style:dotted;text-decoration-color:{t['ac']};text-underline-offset:5px;background:{t['soft']};border-radius:4px"
        mark = f' <span title="Notiz" style="color:{t["ac"]}">{ic("note",15,t["ac"])}</span>' if n == 17 else ""
        verses += f'<span style="{style}"><sup>{n}</sup>{s}</span>{mark} '
    cols = ["#F4E3A1", "#CFE6C4", "#C9DDF2", "#F2CFD8", "#DCD0F0"]
    sw = "".join(f'<span aria-label="Farbe" style="width:36px;height:36px;border-radius:50%;background:{c};border:2px solid {t["line"]}"></span>' for c in cols)
    acts = "".join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:4px;font-size:12px;font-weight:600;width:64px">{ic(i,22)}<span>{l}</span></div>' for i, l in [("note","Notiz"),("mark","Lesezeichen"),("copy","Kopieren"),("share","Teilen")])
    if v == "A1":
        head = f'<header class="hd" style="border-bottom:1px solid {t["line"]}"><button class="ib" aria-label="Suche">{ic("search")}</button><div style="display:flex;gap:8px"><span class="chip">Johannes 3</span><span class="chip">LUT1912</span></div><button class="ib" aria-label="Schrift">{ic("aa")}</button></header>'
        sheet = f'<div style="background:{t["card"]};border-top:1px solid {t["line"]};border-radius:18px 18px 0 0;padding:12px 16px 10px;box-shadow:0 -6px 20px rgba(0,0,0,.08)"><p class="s" style="margin:0 0 10px;font-weight:600;color:{t["ink"]}">Johannes 3,16 ausgewählt</p><div style="display:flex;justify-content:space-between;margin-bottom:12px">{sw}<span aria-label="Ohne Farbe" style="width:36px;height:36px;border-radius:50%;border:2px dashed {t["mu"]}"></span></div><div style="display:flex;justify-content:space-between">{acts}</div></div>'
        body = f'<div class="ph">{status()}{head}<div class="sc rd" style="padding-top:14px"><p style="font:600 24px {t["serif"]};margin:0 0 6px">Johannes 3</p><p>{verses}</p></div>{sheet}{tabbar("Bibel")}</div>'
    else:
        head = f'<header class="hd"><button class="ib" aria-label="Zurück">{ic("back")}</button><div style="text-align:center"><p style="margin:0;font:600 20px {t["serif"]}">Johannes 3</p><p class="s" style="margin:0">Luther 1912</p></div><button class="ib" aria-label="Schrift">{ic("aa")}</button></header>'
        sheet = f'<div style="position:absolute;left:12px;right:12px;bottom:96px;background:{t["card"]};border:1px solid {t["line"]};border-radius:22px;padding:12px 14px;box-shadow:0 10px 30px rgba(0,0,0,.4)"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:10px">{sw}</div><div style="display:flex;justify-content:space-between">{acts}</div></div>'
        body = f'<div class="ph">{status()}{head}<div class="sc rd" style="padding-top:6px"><p>{verses}</p></div>{sheet}{tabbar("Bibel")}</div>'
    return body

def leiste(v, t):
    grid = "".join(f'<span style="height:48px;display:flex;align-items:center;justify-content:center;border-radius:12px;font-weight:600;font-size:16px;{"background:"+t["ac"]+";color:"+t["acfg"] if i==3 else "background:"+t["soft"]}">{i}</span>' for i in range(1, 22))
    books = "".join(f'<div class="row" style="min-height:46px"><span class="f1 t" style="font-weight:{700 if b=="Johannes" else 400}">{b}</span>{ic("chev",18,t["mu"]) if b!="Johannes" else ""}</div>' for b in ["Matthäus", "Markus", "Lukas", "Johannes"])
    if v == "A1":
        head = f'<header class="hd" style="border-bottom:1px solid {t["line"]}"><button class="ib" aria-label="Suche">{ic("search")}</button><div style="display:flex;gap:8px"><span class="chip" style="border-color:{t["ac"]};color:{t["ac"]}">Johannes 3 ▾</span><span class="chip">LUT1912 ▾</span></div><button class="ib" aria-label="Schrift">{ic("aa")}</button></header>'
        sheet = f'<div class="sc" style="gap:8px"><div style="display:flex;gap:8px"><span class="chip" style="background:{t["ac"]};color:{t["acfg"]};border-color:{t["ac"]}">Neues Testament</span><span class="chip">Altes Testament</span></div><div class="cd" style="padding:2px 16px">{books}</div><p class="lb" style="margin-top:4px">Johannes · Kapitel</p><div style="display:grid;grid-template-columns:repeat(6,1fr);gap:8px">{grid}</div></div>'
    else:
        head = f'<header class="hd"><div><p class="lb">Bibel</p><p style="margin:2px 0 0;font:600 26px {t["serif"]}">Johannes 3</p></div><div style="display:flex;gap:4px"><span class="chip">LUT1912</span><button class="ib" aria-label="Suche">{ic("search")}</button></div></header>'
        sheet = f'<div class="sc" style="gap:10px"><div style="display:flex;background:{t["card"]};border-radius:999px;padding:4px"><span style="flex:1;text-align:center;padding:10px;border-radius:999px;font-weight:700;background:{t["ac"]};color:{t["acfg"]}">Neues Testament</span><span style="flex:1;text-align:center;padding:10px;font-weight:600;color:{t["mu"]}">Altes Testament</span></div><div style="display:flex;gap:8px;flex-wrap:wrap"><span class="chip">Matthäus</span><span class="chip">Markus</span><span class="chip">Lukas</span><span class="chip" style="background:{t["ac"]};color:{t["acfg"]}">Johannes</span><span class="chip">Apostelgeschichte</span><span class="chip">Römer</span></div><p class="lb">Kapitel</p><div style="display:grid;grid-template-columns:repeat(6,1fr);gap:8px">{grid}</div></div>'
    return f'<div class="ph">{status()}{head}{sheet}{tabbar("Bibel")}</div>'

def plaene(v, t):
    mine = [("Psalmen in 30 Tagen", 5, 30, ""), ("Johannes in 21 Tagen", 12, 21, ""), ("Die Bibel in einem Jahr", 40, 365, "3 Tage im Rückstand")]
    topics = [("Trost", 7), ("Hoffnung", 10), ("Gebet", 14), ("Anfang", 5), ("Jahresplan", 365)]
    if v == "A1":
        rows = ""
        for n, d, tot, late in mine:
            extra = f'<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px"><span class="pill">{late}</span><span style="color:{t["ac"]};font-weight:700">Aufholen</span></div>' if late else ""
            rows += f'<div class="cd" style="padding:14px 16px"><div style="display:flex;justify-content:space-between"><p class="t" style="font:600 17px {t["serif"]}">{n}</p><span class="s" style="margin:0">{d}/{tot}</span></div><div class="prog" style="margin-top:10px"><i style="width:{max(3,int(d/tot*100))}%"></i></div>{extra}</div>'
        tp = "".join(f'<div class="cd" style="padding:12px;min-width:104px"><p class="t">{n}</p><p class="s">{d} Tage</p></div>' for n, d in topics[:3])
        body = f'<div class="ph">{status()}<header class="hd"><h1>Pläne</h1><button class="ib" aria-label="Suche">{ic("search")}</button></header><div class="sc"><p class="lb">Meine Pläne</p>{rows}<p class="lb" style="margin-top:4px">Entdecken nach Thema</p><div style="display:flex;gap:10px">{tp}</div></div>{tabbar("Pläne")}</div>'
    else:
        rows = ""
        for n, d, tot, late in mine:
            pct = int(d/tot*100)
            sub = f'<span style="color:{t["gold"]};font-weight:700">{late} · Aufholen</span>' if late else f"Tag {d} von {tot}"
            rows += f'<div class="row" style="min-height:66px"><div style="width:46px;height:46px;border-radius:50%;background:conic-gradient({t["ac"]} 0 {pct}%,{t["soft"]} {pct}% 100%);display:flex;align-items:center;justify-content:center"><div style="width:36px;height:36px;border-radius:50%;background:{t["card"]}"></div></div><div class="f1"><p class="t">{n}</p><p class="s">{sub}</p></div>{ic("chev",18,t["mu"])}</div>'
        chips = "".join(f'<span class="chip">{n} · {d} T.</span>' for n, d in topics)
        body = f'<div class="ph">{status()}<header class="hd"><h1>Pläne</h1><button class="ib" aria-label="Suche">{ic("search")}</button></header><div class="sc"><div class="cd" style="padding:4px 16px">{rows}</div><p class="lb">Neuen Plan finden</p><div style="display:flex;flex-wrap:wrap;gap:8px">{chips}</div><div class="cd" style="background:{t["soft"]};border:0"><p class="lb" style="color:{t["ac"]}">Empfohlen</p><p class="t" style="margin-top:6px;font:600 20px {t["serif"]}">Hoffnung in schweren Tagen</p><p class="s">10 Tage · je ca. 5 Minuten</p></div></div>{tabbar("Pläne")}</div>'
    return body

def geschafft(v, t):
    days = ["Mo","Di","Mi","Do","Fr","Sa","So"]
    def wk():
        h = '<div style="display:flex;justify-content:space-between">'
        for i, d in enumerate(days):
            done = i < 6
            h += f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px;font-size:12px;font-weight:600"><span style="width:38px;height:38px;border-radius:50%;display:flex;align-items:center;justify-content:center;{"background:"+t["ac"]+";color:"+t["acfg"] if done else "border:2px dashed "+t["mu"]}">{ic("check",18) if done else ""}</span>{d}</div>'
        return h + '</div>'
    if v == "A1":
        body = f'''<div class="ph">{status()}<header class="hd"><button class="ib" aria-label="Schließen">{ic("close")}</button><span class="s" style="margin:0">Psalmen in 30 Tagen</span><span style="width:44px"></span></header><div class="sc" style="align-items:stretch;text-align:center;gap:16px">
<div style="margin:18px auto 0;width:150px;height:150px;border-radius:50%;background:conic-gradient({t["ac"]} 0 17%,{t["soft"]} 17% 100%);display:flex;align-items:center;justify-content:center"><div style="width:124px;height:124px;border-radius:50%;background:{t["bg"]};display:flex;flex-direction:column;align-items:center;justify-content:center">{ic("check",40,t["ac"],2.5)}<b>5 von 30</b></div></div>
<p style="font:600 26px {t["serif"]};margin:0">Tag 5 geschafft</p><p class="mu" style="margin:-8px 0 0">Psalm 23–25 gelesen. Schön, dass du dabei bist.</p>
<div class="cd" style="text-align:left"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px"><p class="t">Diese Woche</p><span class="pill">{ic("flame",16)} 6 Tage in Folge</span></div>{wk()}</div>
<div class="cd" style="text-align:left;padding:4px 16px"><div class="row">{ic("book",22,t["ac"])}<div class="f1"><p class="t">Morgen: Psalm 26–28</p><p class="s">Erinnerung täglich um 7:00</p></div>{ic("bell",20,t["mu"])}</div></div>
<button class="btn" style="width:100%;margin-top:auto">Fertig</button></div></div>'''
    else:
        body = f'''<div class="ph">{status()}<div class="sc" style="text-align:center;gap:18px;padding-top:40px">
<p class="lb" style="color:{t["ac"]}">Psalmen in 30 Tagen</p><p style="font:600 34px/1.15 {t["serif"]};margin:0">Tag 5<br>geschafft</p>
<div style="display:flex;gap:4px;justify-content:center">{"".join(f'<span style="width:8px;height:28px;border-radius:4px;background:{t["ac"] if i<5 else t["soft"]}"></span>' for i in range(30))}</div>
<p class="mu" style="margin:0">Noch 25 Tage · im Plan</p>
<div class="cd" style="text-align:left"><p class="t" style="margin-bottom:12px">{ic("flame",18,t["gold"])} 6 Tage in Folge</p>{wk()}</div>
<div class="cd" style="text-align:left;display:flex;align-items:center;gap:12px"><div class="f1"><p class="lb">Morgen</p><p class="t" style="font:600 19px {t["serif"]}">Psalm 26–28</p></div><span class="chip">{ic("bell",16)} 7:00</span></div>
<button class="btn" style="width:100%;margin-top:auto">Fertig</button></div></div>'''
    return body

def profil(v, t):
    lists = [("mark","Markierungen","48"),("note","Notizen","12"),("mark","Lesezeichen","9"),("pray","Gebete","4")]
    sets = [("book","Übersetzung","Luther 1912"),("aa","Schrift und Größe","Literata · 18"),("bell","Erinnerung","täglich 7:00"),("lock","Abo verwalten oder kündigen","")]
    def rows(items):
        return "".join(f'<div class="row">{ic(i,22,t["ac"])}<span class="f1 t" style="font-weight:600">{l}</span><span class="s" style="margin:0">{r}</span>{ic("chev",18,t["mu"])}</div>' for i,l,r in items)
    if v == "A1":
        stats = "".join(f'<div style="flex:1;text-align:center"><p style="margin:0;font:600 24px {t["serif"]}">{n}</p><p class="s" style="margin:0">{l}</p></div>' for l,n in [("Markierungen",48),("Notizen",12),("Lesezeichen",9)])
        body = f'<div class="ph">{status()}<header class="hd"><h1>Ich</h1><span class="pill">{ic("flame",16)} 6 Tage</span></header><div class="sc" style="gap:10px"><div class="cd" style="display:flex">{stats}</div><p class="lb">Gesammelt</p><div class="cd" style="padding:0 16px">{rows(lists[1:])}</div><p class="lb">Einstellungen</p><div class="cd" style="padding:0 16px">{rows(sets)}</div><p class="s" style="text-align:center">{ic("lock",14,t["mu"])} Alles bleibt auf diesem iPhone · Über die Texte (gemeinfrei)</p></div>{tabbar("Ich")}</div>'
    else:
        tiles = "".join(f'<div class="cd" style="padding:14px;flex:1 1 40%">{ic(i,22,t["ac"])}<p style="margin:8px 0 0;font:600 24px {t["serif"]}">{n}</p><p class="s" style="margin:0">{l}</p></div>' for i,l,n in lists)
        body = f'<div class="ph">{status()}<header class="hd"><h1>Ich</h1><button class="ib" aria-label="Einstellungen">{ic("aa")}</button></header><div class="sc" style="gap:10px"><div style="display:flex;flex-wrap:wrap;gap:10px">{tiles}</div><div class="cd" style="padding:0 16px">{rows(sets)}</div><div class="cd" style="background:{t["soft"]};border:0;display:flex;gap:10px;align-items:center;padding:12px 16px">{ic("lock",20,t["ac"])}<p class="s" style="margin:0;color:{t["ink"]}">Ohne Konto. Alles bleibt auf diesem iPhone. Texte gemeinfrei.</p></div></div>{tabbar("Ich")}</div>'
    return body

def gesamt(v, t):
    frames = "".join(f'<div style="width:390px;height:844px;transform:scale(.86);transform-origin:top center;border-radius:36px;overflow:hidden;box-shadow:0 10px 30px rgba(0,0,0,.25);flex:none">{f}</div>' for f in [start(v,t), lesen(v,t), plaene(v,t)])
    return f'<div style="width:1170px;height:844px;overflow:hidden;background:{t["line"] if v=="A1" else "#08111B"};display:flex;justify-content:center;gap:0;padding-top:50px;font-family:{t["sans"]}">{frames}</div>'

SCREENS = [("Start","Startseite Heute",start),("Lesen","Bibel lesen und Vers markieren",lesen),("Leiste","Menüleiste und Kopfzeile",leiste),
           ("Plaene","Pläne",plaene),("Geschafft","Plan-Tag geschafft",geschafft),("Profil","Profil Ich",profil),("Gesamtbild","Gesamtbild",gesamt)]
os.makedirs(OUT, exist_ok=True)
for v, t in THEMES.items():
    for n, title, f in SCREENS:
        open(f"{OUT}/{n}-{v}.html", "w").write(page(n, f"{n} {v}: {title}", t, f(v, t)))
print("ok")
