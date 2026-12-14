# Satz A (eigenes Modell): 7 Bildschirme × 2 Entwürfe -> setA.html
import os
W = os.path.dirname(os.path.abspath(__file__))
OX, BR, BRT, INK, SUB, BG, CARD, LINE = "#7A2836", "#B8862E", "#8A6420", "#241A1A", "#6B5E5A", "#F6F1EA", "#FFFDF9", "#E7DDD0"
H = "font-family:'Playfair Display',Georgia,serif;font-weight:900;color:%s" % INK
T = "font-family:'Source Serif 4',Georgia,serif;color:%s" % INK

VASE = f'<svg viewBox="0 0 60 80" width="{{w}}" height="{{h}}"><path d="M22 6h16v8c0 4 12 10 12 30s-10 30-20 30S10 64 10 44 22 18 22 14z" fill="#EADFCF" stroke="{BRT}" stroke-width="2"/><path d="M14 40h32" stroke="{OX}" stroke-width="2"/></svg>'
WATCH = f'<svg viewBox="0 0 60 70" width="{{w}}" height="{{h}}"><circle cx="30" cy="40" r="24" fill="#EFE7DA" stroke="{BRT}" stroke-width="2.5"/><circle cx="30" cy="12" r="5" fill="none" stroke="{BRT}" stroke-width="2"/><path d="M30 40V24M30 40l10 6" stroke="{INK}" stroke-width="2"/></svg>'
CHAIR = f'<svg viewBox="0 0 60 80" width="{{w}}" height="{{h}}"><path d="M18 8c-4 20-2 34 0 40h26M18 48l-4 28M44 48l4 28M18 48c8 6 18 6 26 0M20 30h16" fill="none" stroke="{BRT}" stroke-width="3" stroke-linecap="round"/></svg>'
def img(kind, w=56, h=64, bg="#F1E8DA"):
    s = {"vase": VASE, "watch": WATCH, "chair": CHAIR}[kind].format(w=w * .7, h=h * .8)
    return f'<div style="width:{w}px;height:{h}px;border-radius:10px;background:{bg};display:flex;align-items:center;justify-content:center;flex:none">{s}</div>'

def phone(body, h=844, bar=True, active="start", pad=True):
    return (f'<div style="width:390px;height:{h}px;border-radius:28px;overflow:hidden;position:relative;background:{BG};{T};font-size:15px">'
            f'<div style="height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 24px;font:600 14px -apple-system,sans-serif">9:41<span>▮▮▮</span></div>'
            f'<div style="padding:{"4px 18px" if pad else "0"};height:{h - 44 - (96 if bar else 0)}px;overflow:hidden">{body}</div>'
            + (dock(active) if bar else "") + '</div>')

ICON = {"start": '<path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/>', "fragen": '<path d="M4 5h16v11H9l-5 4z"/>',
        "sammlung": '<path d="M3 20h18M5 20V9l7-5 7 5v11M9 20v-6h6v6"/>', "profil": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-5 15-5 16 0"/>'}
def ico(k, c, f=False):
    return f'<svg viewBox="0 0 24 24" width="24" height="24" fill="{c if f else "none"}" stroke="{c}" stroke-width="1.8" stroke-linejoin="round">{ICON[k]}</svg>'
def dock(active="start", style="dock"):
    items = [("start", "Start"), ("fragen", "Fragen"), None, ("sammlung", "Sammlung"), ("profil", "Profil")]
    cells = ""
    for it in items:
        if it is None:
            cells += (f'<div style="flex:1;display:flex;justify-content:center"><div style="width:64px;height:64px;border-radius:32px;background:{OX};'
                      f'margin-top:-26px;display:flex;align-items:center;justify-content:center;box-shadow:0 6px 16px rgba(122,40,54,.35);border:4px solid {CARD}">'
                      f'<svg viewBox="0 0 24 24" width="28" height="28" fill="none" stroke="#fff" stroke-width="2"><rect x="3" y="7" width="18" height="13" rx="3"/><circle cx="12" cy="13.5" r="4"/><path d="M8 7l2-3h4l2 3"/></svg></div></div>')
            continue
        k, n = it; on = k == active; c = OX if on else SUB
        cells += f'<div style="flex:1;text-align:center;font:{700 if on else 500} 11px -apple-system,sans-serif;color:{c}">{ico(k, c, False)}<div>{n}</div></div>'
    if style == "dock":
        return f'<div style="position:absolute;left:0;right:0;bottom:0;height:96px;background:{CARD};border-top:1px solid {LINE};display:flex;padding-top:10px">{cells}</div>'
    return (f'<div style="position:absolute;left:14px;right:14px;bottom:22px;height:70px;background:{CARD};border:1px solid {LINE};border-radius:22px;'
            f'display:flex;align-items:center;box-shadow:0 8px 22px rgba(36,26,26,.12)">{cells}</div>')

def card(inner, extra=""):
    return f'<div style="background:{CARD};border:1px solid {LINE};border-radius:12px;padding:14px;{extra}">{inner}</div>'
def btn(t, full=True, sec=False):
    st = f"background:{OX};color:#fff" if not sec else f"background:transparent;color:{OX};border:1.5px solid {OX}"
    return f'<div style="{st};border-radius:12px;padding:13px 16px;text-align:center;font:700 16px -apple-system,sans-serif;{"width:100%;box-sizing:border-box" if full else "display:inline-block"}">{t}</div>'
def h1(t, s=30): return f'<div style="{H};font-size:{s}px;line-height:1.1;margin:8px 0 10px">{t}</div>'
def sub(t): return f'<div style="color:{SUB};font-size:13px">{t}</div>'
def chip(t, on=False): return f'<span style="display:inline-block;padding:6px 12px;border-radius:999px;font:600 13px -apple-system,sans-serif;{"background:"+OX+";color:#fff" if on else "background:#EFE6D8;color:"+INK};margin:0 6px 6px 0">{t}</span>'
def stufe(label, wert, n):
    dots = "".join(f'<span style="display:inline-block;width:18px;height:6px;border-radius:3px;margin-right:3px;background:{BR if i < n else LINE}"></span>' for i in range(3))
    return f'<div style="display:flex;justify-content:space-between;align-items:center;font-size:13px;margin:4px 0"><span style="color:{SUB}">{label}</span><span>{dots} <b>{wert}</b></span></div>'

TOOLS = [("Flohmarkt-Preis prüfen", "Preis am Stand"), ("Möbel einschätzen", "Etikett, Bauweise"), ("Marke zeigen", "Unterseite fotografieren"), ("Zustand prüfen", "Schritt für Schritt")]
GUIDES = ["Porzellanmarken lesen", "Silber: Punzen", "Nachbau erkennen"]

def s1a():
    b = h1("Was hast du gefunden?", 30) + sub("Foto machen, wir bestimmen Zeit, Herkunft und Wertspanne.")
    b += card(f'<div style="display:flex;gap:14px;align-items:center">{img("vase", 84, 96)}<div style="flex:1"><div style="{H};font-size:21px">Stück bestimmen</div>'
              f'<div style="color:{SUB};font-size:13px;margin:4px 0 10px">Bis zu 4 Fotos · noch 2 von 3 gratis</div>{btn("Foto machen")}</div></div>', "margin:14px 0")
    b += f'<div style="{H};font-size:18px;margin:16px 0 8px">Werkzeugkasten</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">'
    for t, s in TOOLS: b += card(f'<div style="font-weight:700">{t}</div>{sub(s)}', "padding:12px")
    b += f'</div><div style="{H};font-size:18px;margin:16px 0 8px">Leitfäden</div>'
    b += "".join(f'<div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid {LINE}"><span>{g}</span><span style="color:{SUB}">›</span></div>' for g in GUIDES[:2])
    return phone(b)

def s1b():
    b = f'<div style="background:{OX};color:#fff;border-radius:16px;padding:18px;margin-top:6px"><div style="font:600 12px -apple-system;letter-spacing:.08em;opacity:.8">FUNDWERT</div>'
    b += f'<div style="font-family:Playfair Display,serif;font-weight:900;font-size:28px;line-height:1.1;margin:6px 0 12px">Ein Foto.<br>Zeit, Herkunft, Wert.</div>'
    b += f'<div style="background:#fff;color:{OX};border-radius:12px;padding:12px;text-align:center;font:700 16px -apple-system">Stück bestimmen</div><div style="font-size:12px;opacity:.85;margin-top:8px;text-align:center">noch 2 von 3 gratis</div></div>'
    b += f'<div style="display:flex;gap:10px;margin:14px 0;overflow:hidden">'
    for t, s in TOOLS: b += f'<div style="flex:none;width:104px;background:{CARD};border:1px solid {LINE};border-radius:12px;padding:10px;font-size:13px"><div style="width:28px;height:28px;border-radius:8px;background:#F1E4CF;margin-bottom:6px"></div><b>{t}</b></div>'
    b += f'</div><div style="{H};font-size:18px;margin:6px 0 8px">Zuletzt bestimmt</div>'
    for k, n, v in [("vase", "Jugendstil-Vase", "180–380 €"), ("watch", "Silberne Savonnette", "120–260 €")]:
        b += card(f'<div style="display:flex;gap:12px;align-items:center">{img(k, 48, 54)}<div style="flex:1"><b>{n}</b>{sub("wahrscheinlich")}</div><div style="{H};font-size:16px;color:{BRT}">{v}</div></div>', "margin-bottom:8px;padding:10px")
    return phone(b)

def cam(h=600):
    c = lambda pos: f'<div style="position:absolute;{pos};width:34px;height:34px;border-color:#fff;border-style:solid;border-width:0"></div>'
    return (f'<div style="position:relative;height:{h}px;background:#2A2220;border-radius:0;display:flex;align-items:center;justify-content:center">{img("vase", 200, 260, "transparent")}'
            f'<div style="position:absolute;inset:80px 50px 120px 50px">'
            + c("top:0;left:0;border-top-width:4px;border-left-width:4px;border-radius:10px 0 0 0") + c("top:0;right:0;border-top-width:4px;border-right-width:4px;border-radius:0 10px 0 0")
            + c("bottom:0;left:0;border-bottom-width:4px;border-left-width:4px;border-radius:0 0 0 10px") + c("bottom:0;right:0;border-bottom-width:4px;border-right-width:4px;border-radius:0 0 10px 0")
            + '</div></div>')
def steps(done):
    names = ["Stück erkennen", "Zeit und Herkunft einordnen", "Merkmale lesen", "Wertspanne schätzen"]
    return "".join(f'<div style="display:flex;gap:10px;align-items:center;margin:7px 0;color:{INK if i < done else SUB}"><span style="width:18px;height:18px;border-radius:9px;'
                   f'background:{OX if i < done else LINE};color:#fff;font-size:11px;display:flex;align-items:center;justify-content:center">{"✓" if i < done else ""}</span>{n}</div>' for i, n in enumerate(names))

def s2a():
    left = (f'<div style="width:390px;height:844px;border-radius:28px;overflow:hidden;position:relative;background:#1E1816;color:#fff;{T.replace(INK, "#fff")}">'
            f'<div style="padding:54px 20px 0;display:flex;justify-content:space-between;font:600 15px -apple-system"><span>Schließen</span><span>Foto 1 von 4 · Ganzes Stück</span></div>'
            + cam(560) +
            f'<div style="position:absolute;left:0;right:0;bottom:38px;text-align:center"><div style="font-size:14px;opacity:.85;margin-bottom:14px">Ganzes Stück in den Rahmen, gutes Licht</div>'
            f'<div style="display:inline-block;width:72px;height:72px;border-radius:36px;border:5px solid #fff;background:{OX}"></div>'
            f'<div style="display:flex;justify-content:center;gap:8px;margin-top:14px">{"".join(chip(t, i == 0) for i, t in enumerate(["Ganz", "Marke", "Unterseite", "Schaden"]))}</div></div></div>')
    right = phone(f'<div style="height:330px;border-radius:14px;background:#EADFCF;position:relative;overflow:hidden;display:flex;align-items:center;justify-content:center;margin-top:8px">'
                  f'{img("vase", 200, 260, "transparent")}<div style="position:absolute;left:0;right:0;top:46%;height:3px;background:{BR};box-shadow:0 0 18px 6px rgba(184,134,46,.55)"></div></div>'
                  + h1("Wir sehen genau hin …", 24) + steps(2) + sub("Dauert etwa 10 Sekunden."), bar=False)
    return f'<div style="display:flex;gap:20px;width:800px">{left}{right}</div>'

def s2b():
    b = (f'<div style="position:relative;height:420px;border-radius:16px;background:#2A2220;overflow:hidden;margin-top:6px">{cam(420)}</div>'
         f'<div style="display:flex;gap:8px;margin:12px 0">' + "".join(f'<div style="flex:1;height:64px;border-radius:10px;border:1.5px dashed {LINE if i else OX};background:{"#EADFCF" if i == 0 else CARD};'
                                                          f'font-size:11px;display:flex;align-items:flex-end;justify-content:center;padding-bottom:4px;color:{SUB}">{t}</div>' for i, t in enumerate(["Ganz ✓", "+ Marke", "+ Unterseite", "+ Schaden"]))
         + '</div>' + card(f'<div style="display:flex;justify-content:space-between;align-items:center"><div><b>Auswertung läuft</b>{sub("Merkmale lesen · 2 von 4")}</div>'
                          f'<div style="width:120px;height:6px;border-radius:3px;background:{LINE}"><div style="width:55%;height:6px;border-radius:3px;background:{BR}"></div></div></div>')
         + f'<div style="margin-top:12px">{btn("Ohne weitere Fotos auswerten")}</div>')
    return phone(b, bar=False)

def s3a():
    inner = f'<div style="height:134px;padding:14px 18px">{card("<b>Sammlung</b> · 23 Stücke · 2.100–4.300 €")}</div>'
    return f'<div style="width:390px;height:230px;border-radius:28px;overflow:hidden;position:relative;background:{BG};{T}">{inner}{dock("start")}</div>'
def s3b():
    inner = f'<div style="height:134px;padding:14px 18px">{card("<b>Sammlung</b> · 23 Stücke · 2.100–4.300 €")}</div>'
    return f'<div style="width:390px;height:230px;border-radius:28px;overflow:hidden;position:relative;background:{BG};{T}">{inner}{dock("sammlung", "pill")}</div>'

ROWS = [("vase", "Jugendstil-Vase", "um 1905 · Steinzeug", "180–380 €", ""), ("watch", "Silberne Savonnette", "um 1890 · Silber", "120–260 €", ""),
        ("chair", "Bugholzstuhl", "Nachbau 1970er möglich", "40–90 €", ""), ("vase", "Meissen-Teller", "begutachtet", "650 €", "begutachtet")]
def s4a():
    b = h1("Meine Vitrine", 30) + card(f'<div style="color:{SUB};font-size:13px">Gesamtwert (Spanne)</div><div style="{H};font-size:32px;color:{BRT}">2.100–4.300 €</div>'
                                        f'<div style="font-size:13px;color:{SUB}">23 Stücke · davon 2 begutachtet</div>', "margin-bottom:12px")
    b += f'<div style="display:flex;align-items:center;gap:8px;background:{CARD};border:1px solid {LINE};border-radius:12px;padding:10px;color:{SUB};margin-bottom:10px">Suchen</div>'
    b += "".join(chip(t, i == 0) for i, t in enumerate(["Alle", "Porzellan", "Silber", "Möbel", "Uhren"])) + f'<div style="float:right;font-size:13px;color:{OX};margin-top:6px">Wert ↓</div>'
    for k, n, s_, v, g in ROWS:
        b += f'<div style="display:flex;gap:12px;align-items:center;padding:10px 0;border-bottom:1px solid {LINE}">{img(k, 52, 58)}<div style="flex:1"><b>{n}</b>{sub(s_)}</div><div style="{H};font-size:16px;color:{BRT}">{v}</div></div>'
    return phone(b, active="sammlung")
def s4b():
    b = f'<div style="display:flex;justify-content:space-between;align-items:end">{h1("Sammlung", 30)}<span style="color:{OX};font-weight:700">Verlauf</span></div>'
    b += f'<div style="display:flex;gap:8px;margin-bottom:12px">' + "".join(card(f'<div style="color:{SUB};font-size:12px">{a}</div><div style="{H};font-size:18px">{v}</div>', "flex:1;padding:10px") for a, v in [("Stücke", "23"), ("Spanne", "2,1–4,3 T€"), ("Begutachtet", "2")]) + '</div>'
    b += "".join(chip(t, i == 0) for i, t in enumerate(["Alle", "Porzellan", "Silber", "Möbel"]))
    b += f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:6px">'
    for k, n, s_, v, g in ROWS:
        b += card(f'{img(k, 140, 110)}<div style="font-weight:700;margin-top:8px">{n}</div><div style="{H};font-size:15px;color:{BRT}">{v}</div>', "padding:10px")
    return phone(b + '</div>', active="sammlung")

def res_body(order_b=False):
    top = f'<div style="height:220px;border-radius:14px;background:#EADFCF;display:flex;align-items:center;justify-content:center;margin-top:4px">{img("vase", 160, 200, "transparent")}</div>'
    name = f'<div style="{H};font-size:25px;margin-top:12px">Jugendstil-Vase</div>{sub("Steinzeug, Deutschland · um 1900–1910")}'
    val = card(f'<div style="color:{SUB};font-size:12px">Wertspanne beim Verkauf</div><div style="{H};font-size:34px;color:{BRT}">180–380 €</div>'
               f'<div style="font-size:12px;color:{SUB}">KI-Schätzung aus Fotos, keine echten Verkaufsdaten · Händler verlangen etwa 350–600 €</div>', "margin:10px 0")
    sure = card(stufe("Bestimmung", "wahrscheinlich", 2) + stufe("Wert", "unklar", 1) + f'<div style="font-size:12px;color:{SUB};margin-top:4px">Erkannt an: Glasur, Schulterform, Stempel am Boden</div>', "margin-bottom:10px")
    save = f'<div style="display:flex;gap:8px">{btn("In die Sammlung")}<div style="width:120px">{btn("Teilen", sec=True)}</div></div>'
    orig = card(f'<b>Original oder Nachbau?</b>{sub("Am Foto nicht sicher. Prüfe den Bodenstempel und Haarrisse in der Glasur.")}', "margin-top:10px")
    return top + name + (sure + val if order_b else val + sure) + save + orig
def s5a(): return phone(res_body(), bar=False)
def s5b():
    b = (f'<div style="display:flex;gap:12px;align-items:center;margin-top:6px">{img("vase", 96, 110)}<div><div style="{H};font-size:22px">Jugendstil-Vase</div>{sub("um 1900–1910 · Steinzeug")}'
         f'<div style="{H};font-size:24px;color:{BRT};margin-top:4px">180–380 €</div></div></div>')
    b += card(stufe("Bestimmung", "wahrscheinlich", 2) + stufe("Wert", "unklar", 1) + stufe("Seltenheit", "eher selten", 2), "margin:12px 0")
    b += f'<div style="display:flex;border-bottom:1px solid {LINE};margin-bottom:10px">' + "".join(f'<div style="padding:8px 12px;font-weight:{700 if i == 0 else 500};color:{OX if i == 0 else SUB};border-bottom:2px solid {OX if i == 0 else "transparent"}">{t}</div>' for i, t in enumerate(["Wert", "Merkmale", "Geschichte", "Rat"])) + '</div>'
    b += card(f'<div style="display:flex;justify-content:space-between"><span>Dein Verkauf</span><b>180–380 €</b></div><div style="display:flex;justify-content:space-between;margin-top:6px;color:{SUB}"><span>Händler verlangen</span><span>350–600 €</span></div>'
              f'<div style="font-size:12px;color:{SUB};margin-top:8px">KI-Schätzung aus Fotos, keine echten Verkaufsdaten.</div>')
    b += f'<div style="margin:10px 0;color:{OX};font-weight:700">Verkaufte Vergleichsstücke ansehen ›</div>' + btn("In die Sammlung")
    return phone(b, bar=False)

QS = [("vase", "Ist der Stempel echt?", "Jugendstil-Vase · gestern", True), ("watch", "Lohnt sich eine Reparatur?", "Savonnette · 3. Dez.", True), ("chair", "Wie reinige ich Bugholz?", "Bugholzstuhl · offen", False)]
def s6a():
    b = h1("Fragen", 30) + sub("Frag etwas zu einem deiner Stücke. Die Antwort bezieht sich auf deine Fotos.")
    b += f'<div style="margin:14px 0">{btn("Neue Frage")}</div>'
    for k, q, m, ok in QS:
        b += card(f'<div style="display:flex;gap:12px;align-items:center">{img(k, 44, 50)}<div style="flex:1"><b>{q}</b>{sub(m)}</div><span style="color:{BRT if ok else SUB};font-size:12px">{"beantwortet" if ok else "…"}</span></div>', "margin-bottom:8px;padding:10px")
    b += f'<div style="{H};font-size:16px;margin:14px 0 6px">Vorschläge</div>' + "".join(chip(t) for t in ["Woran erkenne ich einen Nachbau?", "Wie lagere ich Silber?", "Wo verkaufe ich am besten?"])
    return phone(b, active="fragen")
def s6b():
    b = f'<div style="display:flex;gap:10px;align-items:center;margin-top:4px">{img("vase", 44, 50)}<div><b>Jugendstil-Vase</b>{sub("Stück wechseln ›")}</div></div>'
    b += f'<div style="margin:16px 0 8px;margin-left:60px;background:{OX};color:#fff;border-radius:14px 14px 4px 14px;padding:10px 12px">Ist der Stempel echt?</div>'
    b += card(f'Der Stempel ähnelt Marken aus Westerwälder Werkstätten um 1905. Sicher klären lässt sich das nur am Stück: Ist er eingeprägt statt aufgedruckt? {sub("Sicherheit: unklar · keine Echtheitsgarantie")}', "margin-right:30px")
    b += f'<div style="position:absolute;left:18px;right:18px;bottom:110px;display:flex;gap:8px"><div style="flex:1;background:{CARD};border:1px solid {LINE};border-radius:12px;padding:12px;color:{SUB}">Frage eingeben …</div>{btn("Senden", full=False)}</div>'
    return phone(b, active="fragen")

LANGS = ["Wie das iPhone", "Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"]
def row(a, b_="", c=SUB): return f'<div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:1px solid {LINE}"><span>{a}</span><span style="color:{c}">{b_} ›</span></div>'
def s7a():
    b = h1("Profil", 30) + card(f'<b>Fundwert Premium</b>{sub("Noch 2 von 3 Einschätzungen gratis")}<div style="margin-top:10px">{btn("Pläne ansehen")}</div>', "margin-bottom:12px")
    b += card(row("Sprache", "Wie das iPhone") + row("Sicherung", "Datei") + row("Bestandsliste teilen") + row("Datenschutz") + row("Hilfe und Kontakt"), "padding:2px 14px")
    b += f'<div style="font-size:12px;color:{SUB};margin-top:12px">Fotos werden nur zur Auswertung gesendet und nicht gespeichert. Fundwert ist kein Gutachten und keine Echtheitsgarantie.</div>'
    return phone(b, active="profil")
def s7b():
    b = h1("Sprache", 28) + sub("Wirkt sofort, ohne Neustart.")
    b += card("".join(f'<div style="display:flex;justify-content:space-between;padding:11px 0;border-bottom:1px solid {LINE if i < 8 else "transparent"}"><span>{l}</span><span style="color:{OX};font-weight:900">{"✓" if i == 1 else ""}</span></div>' for i, l in enumerate(LANGS)), "padding:2px 14px;margin-top:12px")
    return phone(b, active="profil")

MOCKS = [(1, 1, "Karte + Werkzeugkasten", s1a), (1, 2, "Ochsenblut-Kopf + Zuletzt", s1b), (2, 1, "Kamera mit Foto-Chips + Scan-Strahl", s2a), (2, 2, "Kamera mit 4 Feldern", s2b),
         (3, 1, "Leiste über ganze Breite, Mittelknopf", s3a), (3, 2, "Schwebende Pille, Mittelknopf", s3b), (4, 1, "Vitrine als Liste", s4a), (4, 2, "Kennzahlen + Raster", s4b),
         (5, 1, "Leitbild-Reihenfolge", s5a), (5, 2, "Kompakt mit Reitern", s5b), (6, 1, "Liste der Fragen", s6a), (6, 2, "Gespräch zum Stück", s6b),
         (7, 1, "Profil mit Abo oben", s7a), (7, 2, "Sprachauswahl", s7b)]
out = ['<!doctype html><html lang="de"><head><meta charset="utf-8"><title>Fundwert Satz A</title><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@800;900&family=Source+Serif+4:wght@400;600;700&display=swap"></head><body style="background:#ddd">']
for n, i, name, f in MOCKS:
    html = f(); h = 844 if n != 3 else 230
    out.append(f'<h2>{n}.{i} {name}</h2>\n<div class="mock" data-screen="{n}" data-idx="{i}" data-name="{name}" data-h="{h}">{html}</div>')
open(W + "/setA.html", "w").write("\n".join(out) + "</body></html>")
print("ok", len(MOCKS))
