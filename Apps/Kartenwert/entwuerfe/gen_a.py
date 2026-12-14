P="#0E8A7D"; B="#2D6BE0"; G="#E3A82B"; GD="#8A5A00"; T="#14201F"; N="#55605F"; BG="#F3F7F7"; R="#E2EAEA"
SH="box-shadow: 0 6px 18px rgba(14,40,40,.10)"
FONT="font-family: Nunito, system-ui, sans-serif"
GRAD=f"background: linear-gradient(135deg, {P}, {B})"

def ic(name, size=18, color=T, sw=2):
    paths = {
     "home":'<path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z"/>',
     "folder":'<rect x="4" y="4" width="7" height="7" rx="2"/><rect x="13" y="4" width="7" height="7" rx="2"/><rect x="4" y="13" width="7" height="7" rx="2"/><rect x="13" y="13" width="7" height="7" rx="2"/>',
     "cam":'<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>',
     "euro":'<path d="M17 6a7 7 0 1 0 0 12"/><path d="M5 10h9M5 14h9"/>',
     "user":'<circle cx="12" cy="8" r="4"/><path d="M4 20c1.5-4 4.5-6 8-6s6.5 2 8 6"/>',
     "chev":'<path d="M9 5l7 7-7 7"/>',
     "back":'<path d="M15 5l-7 7 7 7"/>',
     "shield":'<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/>',
     "search":'<circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/>',
     "check":'<path d="M5 12l5 5 9-10"/>',
     "link":'<path d="M14 4h6v6"/><path d="M20 4l-9 9"/><path d="M18 14v6H4V6h6"/>',
     "info":'<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.5"/>',
     "lens":'<circle cx="11" cy="11" r="6"/><path d="M16 16l4 4"/><path d="M9 11h4"/>',
     "spark":'<path d="M12 3l2 6 6 2-6 2-2 6-2-6-6-2 6-2z"/>',
     "flash":'<path d="M13 3L5 14h6l-1 7 8-11h-6z"/>',
     "img":'<rect x="4" y="5" width="16" height="14" rx="2"/><circle cx="9" cy="10" r="1.5"/><path d="M4 17l5-4 4 3 3-2 4 3"/>',
     "globe":'<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
     "lock":'<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
     "list":'<path d="M8 6h12M8 12h12M8 18h12M4 6h.5M4 12h.5M4 18h.5"/>',
     "plus":'<path d="M12 5v14M5 12h14"/>',
     "box":'<path d="M4 8l8-4 8 4v9l-8 4-8-4z"/><path d="M4 8l8 4 8-4M12 12v9"/>',
     "heart":'<path d="M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.5-7 10-7 10z"/>',
     "tag":'<path d="M4 4h8l8 8-8 8-8-8z"/><circle cx="8.5" cy="8.5" r="1.3"/>',
     "chart":'<path d="M4 19h16"/><path d="M5 15l4-4 3 3 6-7"/>',
     "clock":'<circle cx="12" cy="12" r="8"/><path d="M12 8v4l3 2"/>',
     "filter":'<path d="M4 6h16M7 12h10M10 18h4"/>',
     "x":'<path d="M6 6l12 12M18 6L6 18"/>',
     "bell":'<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
     "coin":'<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="5"/>',
     "card":'<rect x="6" y="3" width="12" height="18" rx="2"/><circle cx="12" cy="10" r="2.5"/>',
    }
    return f'<svg aria-hidden="true" width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{color}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" style="flex: none">{paths[name]}</svg>'

def card(w, h, tone="petrol", holo=False):
    # drawn card placeholder, 60x84 viewBox
    sky = {"petrol":"#CFEAE6","blue":"#D6E3FA","gold":"#F6E3B8","grey":"#E3E8E8"}[tone]
    hill = {"petrol":P,"blue":B,"gold":G,"grey":"#9AA6A5"}[tone]
    frame = G if holo else "#C9D6D5"
    return (f'<svg aria-hidden="true" width="{w}" height="{h}" viewBox="0 0 60 84" style="flex: none; display: block">'
            f'<rect x="1" y="1" width="58" height="82" rx="5" fill="#FFFFFF" stroke="{frame}" stroke-width="2"/>'
            f'<rect x="6" y="6" width="48" height="8" rx="2" fill="#EEF3F3"/><rect x="9" y="8.5" width="22" height="3" rx="1.5" fill="{T}" opacity=".55"/>'
            f'<rect x="6" y="17" width="48" height="36" rx="2" fill="{sky}"/><circle cx="40" cy="28" r="6" fill="#FFFFFF" opacity=".9"/>'
            f'<path d="M6 53l14-17 10 10 8-7 16 14z" fill="{hill}" opacity=".85"/>'
            f'<rect x="8" y="58" width="44" height="3" rx="1.5" fill="#C9D6D5"/><rect x="8" y="64" width="34" height="3" rx="1.5" fill="#C9D6D5"/>'
            f'<rect x="8" y="70" width="40" height="3" rx="1.5" fill="#C9D6D5"/>'
            + (f'<path d="M6 17l48 36M6 30l30 23" stroke="#FFFFFF" stroke-width="2" opacity=".55"/>' if holo else '')
            + '</svg>')

def coin(d, num="5", silver=True):
    face = "#E4E9EA" if silver else "#E8D2B0"
    rim = "#AEB9BA" if silver else "#B98E55"
    return (f'<svg aria-hidden="true" width="{d}" height="{d}" viewBox="0 0 60 60" style="flex: none; display: block">'
            f'<circle cx="30" cy="30" r="28" fill="{face}" stroke="{rim}" stroke-width="3"/>'
            f'<circle cx="30" cy="30" r="22" fill="none" stroke="{rim}" stroke-width="1" stroke-dasharray="2 2"/>'
            f'<text x="30" y="36" text-anchor="middle" font-family="Nunito, system-ui, sans-serif" font-size="18" font-weight="900" fill="#5E6869">{num}</text>'
            f'<path d="M30 10l1.8 4 4.2.4-3.2 2.8 1 4.2-3.8-2.2-3.8 2.2 1-4.2-3.2-2.8 4.2-.4z" fill="{rim}"/>'
            f'<path d="M22 46c4-4 12-4 16 0M26 44c1-3 3-4 4-4s3 1 4 4" fill="none" stroke="{rim}" stroke-width="1.4"/>'
            '</svg>')

def chip(word, kind):
    if kind=="gold": st=f"background: {G}; color: {T}"
    elif kind=="petrol": st=f"background: {P}; color: #FFFFFF"
    else: st=f"background: #DDE3E3; color: {T}"
    return f'<span style="display: inline-block; {st}; border-radius: 999px; padding: 2px 8px; font-size: 9px; font-weight: 800; line-height: 1.4; white-space: nowrap">{word}</span>'

def status(dark=False):
    c = "#FFFFFF" if dark else T
    return f'<div style="display: flex; justify-content: space-between; height: 22px; padding: 6px 18px 0; font-size: 10px; font-weight: 800; color: {c}; box-sizing: border-box"><span>9:41</span><span>100 %</span></div>'

def title(t, sub=None, color=T, left=None, right=None):
    l = left or '<span style="width: 18px"></span>'
    r = right or '<span style="width: 18px"></span>'
    s = f'<div style="text-align: center; font-size: 10px; color: {N}; margin-top: 1px">{sub}</div>' if sub else ''
    return (f'<div style="display: flex; align-items: center; justify-content: space-between; padding: 4px 16px 0"><span style="display: flex">{l}</span>'
            f'<div style="flex: 1"><div style="text-align: center; font-size: 16px; font-weight: 900; color: {color}">{t}</div>{s}</div><span style="display: flex">{r}</span></div>')

def box(inner, extra=""):
    return f'<div style="background: #FFFFFF; border: 1px solid {R}; border-radius: 18px; {SH}; {extra}">{inner}</div>'

def mainbtn(label, icon=None, h=40, extra=""):
    i = ic(icon, 16, "#FFFFFF") if icon else ""
    return f'<button style="display: flex; align-items: center; justify-content: center; gap: 7px; width: 100%; height: {h}px; {GRAD}; color: #FFFFFF; border: 0; border-radius: 999px; {FONT}; font-size: 13px; font-weight: 800; {extra}">{i}<span>{label}</span></button>'

def subbtn(label, icon=None, h=34, extra=""):
    i = ic(icon, 14, P) if icon else ""
    return f'<button style="display: flex; align-items: center; justify-content: center; gap: 6px; width: 100%; height: {h}px; background: #FFFFFF; color: {P}; border: 1.5px solid {P}; border-radius: 999px; {FONT}; font-size: 11px; font-weight: 800; {extra}">{i}<span>{label}</span></button>'

ITEMS=[("Start","home"),("Sammlung","folder"),None,("Wert","euro"),("Profil","user")]

def pill(active, style="std", bottom=12):
    slots=[]
    for k,it in enumerate(ITEMS):
        if it is None:
            if style=="dark":
                slots.append(f'<div style="flex: none; width: 52px; display: flex; justify-content: center"><button style="width: 50px; height: 50px; margin-top: -18px; border-radius: 999px; background: #FFFFFF; border: 3px solid {P}; display: flex; align-items: center; justify-content: center; {SH}">{ic("cam",22,P)}</button></div>')
            elif style=="flat":
                slots.append(f'<div style="flex: none; width: 52px; display: flex; justify-content: center"><button style="width: 46px; height: 46px; border-radius: 999px; background: {P}; border: 0; display: flex; align-items: center; justify-content: center">{ic("cam",21,"#FFFFFF")}</button></div>')
            else:
                slots.append(f'<div style="flex: none; width: 56px; display: flex; justify-content: center"><button style="width: 54px; height: 54px; margin-top: -20px; border-radius: 999px; background: {P}; border: 4px solid {BG}; display: flex; align-items: center; justify-content: center; box-shadow: 0 6px 14px rgba(14,138,125,.35)">{ic("cam",22,"#FFFFFF")}</button></div>')
            continue
        lab,icn = it
        on = (lab==active)
        if style=="dark":
            col = "#FFFFFF" if on else "#BFE3DF"
            mark = f'<div style="width: 4px; height: 4px; border-radius: 999px; background: {G if on else P}"></div>'
            slots.append(f'<div style="flex: 1; display: flex; flex-direction: column; align-items: center; gap: 2px; color: {col}; font-size: 9px; font-weight: {900 if on else 700}">{ic(icn,18,col)}<span>{lab}</span>{mark}</div>')
        elif style=="flat":
            if on:
                slots.append(f'<div style="flex: none; display: flex; align-items: center; gap: 4px; background: #DDF1EE; color: {P}; border-radius: 999px; padding: 7px 9px; font-size: 10px; font-weight: 900">{ic(icn,16,P)}<span>{lab}</span></div>')
            else:
                slots.append(f'<div style="flex: 1; display: flex; justify-content: center">{ic(icn,19,N)}</div>')
        else:
            col = P if on else N
            mark = f'<div style="width: 14px; height: 3px; border-radius: 999px; background: {P if on else "transparent"}"></div>'
            slots.append(f'<div style="flex: 1; display: flex; flex-direction: column; align-items: center; gap: 2px; color: {col}; font-size: 9px; font-weight: {900 if on else 700}">{ic(icn,18,col)}<span>{lab}</span>{mark}</div>')
    bg = P if style=="dark" else "#FFFFFF"
    brd = "0" if style=="dark" else f"1px solid {R}"
    pad = "6px 8px" if style=="flat" else "8px 6px 4px"
    al = "center" if style=="flat" else "flex-start"
    return (f'<div style="position: absolute; left: 12px; right: 12px; bottom: {bottom}px; height: 58px; background: {bg}; border: {brd}; border-radius: 999px; {SH}; display: flex; align-items: {al}; padding: {pad}; box-sizing: border-box">'
            + "".join(slots) + '</div>')

def root(inner, h=563, bg=BG):
    return f'<div style="position: relative; width: 260px; height: {h}px; overflow: hidden; background: {bg}; {FONT}; font-size: 11px; color: {T}; box-sizing: border-box">{inner}</div>'

def mock(s,i,name,inner,h=563):
    return f'<div class="mock" data-screen="{s}" data-idx="{i}" data-name="{name}" data-h="{h}">\n{inner}\n</div>\n'

def toggle(a="Karte", b="Münze", on=0, w="100%"):
    def seg(t,o):
        return (f'<span style="flex: 1; text-align: center; padding: 5px 0; border-radius: 999px; font-size: 11px; font-weight: 800; '
                + (f'background: #FFFFFF; color: {P}; box-shadow: 0 2px 6px rgba(14,40,40,.12)' if o else f'color: {N}') + f'">{t}</span>')
    return f'<div style="display: flex; width: {w}; background: #E3ECEB; border-radius: 999px; padding: 3px; box-sizing: border-box">{seg(a,on==0)}{seg(b,on==1)}</div>'

def label(t, mt=12):
    return f'<div style="font-size: 10px; font-weight: 900; color: {N}; letter-spacing: .05em; margin: {mt}px 0 6px">{t}</div>'

def privacy(mt=8):
    return f'<div style="display: flex; gap: 5px; align-items: flex-start; font-size: 9px; line-height: 1.35; color: {N}; margin-top: {mt}px">{ic("shield",11,N)}<span>Fotos werden nur zur Auswertung gesendet und nicht gespeichert.</span></div>'

out=[]

# ---------- SCREEN 1 ----------
# 1.1 Großer Kamera-Kreis
inner = status() + title("Kartenwert") + f'<div style="padding: 10px 16px 0">' + toggle() + \
 box(f'<div style="display: flex; flex-direction: column; align-items: center; padding: 18px 14px 14px">'
     f'<div style="width: 112px; height: 112px; border-radius: 999px; background: #DDF1EE; display: flex; align-items: center; justify-content: center">'
     f'<div style="width: 84px; height: 84px; border-radius: 999px; {GRAD}; display: flex; align-items: center; justify-content: center">{ic("cam",36,"#FFFFFF")}</div></div>'
     f'<div style="font-size: 15px; font-weight: 900; margin-top: 10px">Karte fotografieren</div>'
     f'<div style="font-size: 10px; color: {N}; margin-top: 2px">Vorderseite zuerst, Rückseite freiwillig</div>'
     f'<div style="display: flex; gap: 6px; width: 100%; margin-top: 12px">'
     f'<button style="flex: 1; height: 32px; background: {P}; color: #FFFFFF; border: 0; border-radius: 999px; {FONT}; font-size: 11px; font-weight: 800">Bestimmen</button>'
     f'<button style="flex: 1; height: 32px; background: #FFFFFF; color: {P}; border: 1.5px solid {P}; border-radius: 999px; {FONT}; font-size: 10px; font-weight: 800; white-space: nowrap">Zustand schätzen</button></div></div>', "margin-top: 12px") + \
 label("DEINE SAMMLUNG", 14) + \
 box(f'<div style="display: flex; align-items: center; gap: 10px; padding: 10px 12px"><div style="display: flex">{card(30,42,"petrol",True)}<div style="margin-left: -14px">{coin(30,"5")}</div></div>'
     f'<div style="flex: 1"><div style="font-size: 18px; font-weight: 900">ca. 1.240 €</div><div style="font-size: 10px; color: {N}">214 Stücke in 3 Ordnern</div></div>{ic("chev",14,N)}</div>') + \
 f'<div style="text-align: center; font-size: 10px; color: {N}; margin-top: 10px">Heute noch <b style="color: {T}">3 von 3</b> gratis</div>' + '</div>' + pill("Start")
out.append(mock(1,1,"Großer Kamera-Kreis",root(inner)))

# 1.2 Zwei Wege als Kacheln
def way(t,sub,icn,filled):
    bgc = f"{GRAD}; color: #FFFFFF" if filled else f"background: #FFFFFF; color: {T}; border: 1px solid {R}"
    icc = "#FFFFFF" if filled else P
    subc = "#E6F5F3" if filled else N
    return (f'<button style="flex: 1; height: 106px; {bgc}; border-radius: 18px; {SH}; {FONT}; text-align: left; padding: 12px; display: flex; flex-direction: column; justify-content: space-between; box-sizing: border-box">'
            f'<span style="width: 34px; height: 34px; border-radius: 999px; background: {"rgba(255,255,255,.2)" if filled else "#DDF1EE"}; display: flex; align-items: center; justify-content: center">{ic(icn,18,icc)}</span>'
            f'<span><span style="display: block; font-size: 14px; font-weight: 900">{t}</span><span style="display: block; font-size: 10px; font-weight: 600; color: {subc}; margin-top: 2px">{sub}</span></span></button>')
def recent(img, name, sub, ch):
    return (f'<div style="display: flex; align-items: center; gap: 10px; padding: 8px 0; border-bottom: 1px solid {R}">{img}'
            f'<div style="flex: 1; min-width: 0"><div style="font-size: 12px; font-weight: 800; white-space: nowrap">{name}</div><div style="font-size: 10px; color: {N}; white-space: nowrap">{sub}</div></div>'
            f'<div style="text-align: right">{ch}</div></div>')
inner = status() + f'<div style="padding: 6px 16px 0"><div style="text-align: center; font-size: 22px; font-weight: 900">Was hast du da?</div>' + \
 f'<div style="text-align: center; font-size: 11px; color: {N}; margin: 2px 0 10px">Foto machen, wir sagen dir, was es wert ist.</div>' + toggle(on=1) + \
 f'<div style="display: flex; gap: 10px; margin-top: 12px">' + way("Bestimmen","Name, Ausgabe, Wert","cam",True) + way("Zustand schätzen","Abnutzung, Kratzer, Glanz","lens",False) + '</div>' + \
 label("ZULETZT BESTIMMT", 14) + box('<div style="padding: 0 12px">' +
   recent(coin(32,"5"),"5 Mark 1958 J","Silber · 180–320 €",chip("Wertvoll","gold")) +
   recent(coin(32,"2",False),"2 Mark 1951 D","Kupfer · 4–9 €",chip("Ein paar Euro","petrol")) +
   recent(card(24,34,"grey"),"Moosling","112/198 · 0,10–0,30 €",chip("Kleinkram","grey")).replace(f"border-bottom: 1px solid {R}","border-bottom: 0") + '</div>') + \
 privacy(10) + '</div>' + pill("Start")
out.append(mock(1,2,"Zwei Wege als Kacheln",root(inner)))

# 1.3 Wert oben, Kamera-Balken
def mini(img, name, val):
    return f'<div style="flex: 1; min-width: 0; background: #FFFFFF; border: 1px solid {R}; border-radius: 14px; {SH}; padding: 8px 6px; display: flex; flex-direction: column; align-items: center; gap: 4px">{img}<div style="font-size: 10px; font-weight: 800; text-align: center">{name}</div><div style="font-size: 9px; color: {N}; white-space: nowrap">{val}</div></div>'
inner = status() + title("Kartenwert", right=ic("bell",18,N)) + '<div style="padding: 10px 16px 0">' + \
 box(f'<div style="padding: 14px; text-align: center"><div style="font-size: 10px; font-weight: 800; color: {N}">SAMMLUNG GESAMT</div>'
     f'<div style="font-size: 30px; font-weight: 900; margin-top: 2px">ca. 1.240 €</div>'
     f'<div style="font-size: 10px; color: {N}">214 Stücke · 3 Ordner · Stand heute 8:10</div>'
     f'<div style="display: flex; justify-content: center; gap: 6px; margin-top: 8px">{chip("12 wertvoll","gold")}{chip("58 ein paar Euro","petrol")}{chip("144 Kleinkram","grey")}</div></div>') + \
 '<div style="height: 12px"></div>' + mainbtn("Karte oder Münze fotografieren","cam",48) + \
 f'<div style="display: flex; gap: 8px; margin-top: 8px"><button style="flex: 1; height: 32px; background: #FFFFFF; border: 1px solid {R}; border-radius: 999px; {FONT}; font-size: 11px; font-weight: 800; color: {T}; display: flex; align-items: center; justify-content: center; gap: 5px">{ic("search",13,P)}Bestimmen</button>' \
 f'<button style="flex: 1; height: 32px; background: #FFFFFF; border: 1px solid {R}; border-radius: 999px; {FONT}; font-size: 10px; font-weight: 800; color: {T}; white-space: nowrap; display: flex; align-items: center; justify-content: center; gap: 5px">{ic("lens",13,P)}Zustand schätzen</button></div>' + \
 label("NEU IN DER SAMMLUNG", 14) + f'<div style="display: flex; gap: 8px">' + mini(card(36,50,"petrol",True),"Glutfuchs","38–55 €") + mini(coin(46,"5"),"5 Mark 1958","180–320 €") + mini(card(36,50,"grey"),"Moosling","0,10–0,30 €") + '</div>' + \
 '</div>' + pill("Start")
out.append(mock(1,3,"Gesamtwert oben",root(inner)))

# ---------- SCREEN 2 ----------
# 2.1 Kamera mit Schritten
def step(n, t, state):
    if state=="done": c=f'<span style="width: 18px; height: 18px; border-radius: 999px; background: {P}; display: flex; align-items: center; justify-content: center">{ic("check",11,"#FFFFFF",3)}</span>'
    elif state=="now": c=f'<span style="width: 18px; height: 18px; border-radius: 999px; background: #FFFFFF; color: {P}; font-size: 10px; font-weight: 900; display: flex; align-items: center; justify-content: center">{n}</span>'
    else: c=f'<span style="width: 18px; height: 18px; border-radius: 999px; border: 1.5px solid #8FA3A1; color: #C7D3D2; font-size: 10px; font-weight: 900; display: flex; align-items: center; justify-content: center; box-sizing: border-box">{n}</span>'
    col = "#FFFFFF" if state!="todo" else "#9FB2B0"
    return f'<div style="display: flex; align-items: center; gap: 5px; font-size: 10px; font-weight: 800; color: {col}">{c}<span>{t}</span></div>'
corner = lambda pos: f'<div style="position: absolute; {pos}; width: 22px; height: 22px; border-color: #FFFFFF; border-style: solid; border-width: 0"></div>'
inner = status(True) + f'<div style="display: flex; justify-content: space-between; align-items: center; padding: 4px 16px">{ic("x",20,"#FFFFFF")}<div style="color: #FFFFFF; font-size: 14px; font-weight: 900">Münze bestimmen</div>{ic("flash",18,"#FFFFFF")}</div>' + \
 f'<div style="display: flex; justify-content: center; gap: 10px; padding: 6px 12px 0">{step(1,"Vorderseite","done")}<div style="width: 14px; height: 2px; background: {P}; margin-top: 8px"></div>{step(2,"Rückseite","now")}<div style="width: 14px; height: 2px; background: #5D6E6C; margin-top: 8px"></div>{step(3,"Prüfung","todo")}</div>' + \
 f'<div style="position: relative; margin: 26px auto 0; width: 200px; height: 200px">' + \
   f'<div style="position: absolute; left: 0; top: 0; width: 200px; height: 200px; border-radius: 999px; border: 3px dashed #FFFFFF; box-sizing: border-box; opacity: .85"></div>' + \
   f'<div style="position: absolute; left: 30px; top: 30px; opacity: .55">{coin(140,"2",False)}</div></div>' + \
 f'<div style="text-align: center; color: #FFFFFF; font-size: 14px; font-weight: 900; margin-top: 18px">Jetzt die Rückseite</div>' + \
 f'<div style="text-align: center; color: #C7D6D4; font-size: 10px; margin: 3px 28px 0">Bei Münzen nötig: Dort stehen Jahr und Prägezeichen.</div>' + \
 f'<div style="display: flex; align-items: center; justify-content: space-between; padding: 0 34px; position: absolute; left: 0; right: 0; bottom: 34px">' + \
   f'<div style="width: 40px; height: 40px; border-radius: 10px; border: 2px solid {P}; overflow: hidden; background: #2A3735; display: flex; align-items: center; justify-content: center">{coin(32,"2",False)}</div>' + \
   f'<button style="width: 70px; height: 70px; border-radius: 999px; background: #FFFFFF; border: 5px solid {P}; box-sizing: border-box"></button>' + \
   f'<div style="width: 40px; display: flex; flex-direction: column; align-items: center; color: #FFFFFF; font-size: 9px; font-weight: 700">{ic("img",20,"#FFFFFF")}<span>Fotos</span></div></div>'
out.append(mock(2,1,"Kamera mit Schritten",root(inner,bg="#18211F")))

# 2.2 Scan-Strahl
def chk(t, state):
    if state=="done": i=f'<span style="width: 16px; height: 16px; border-radius: 999px; background: {P}; display: flex; align-items: center; justify-content: center">{ic("check",10,"#FFFFFF",3)}</span>'; c=T
    elif state=="now": i=f'<span style="width: 16px; height: 16px; border-radius: 999px; border: 2px solid {B}; border-top-color: transparent; box-sizing: border-box"></span>'; c=T
    else: i=f'<span style="width: 16px; height: 16px; border-radius: 999px; border: 2px solid {R}; box-sizing: border-box"></span>'; c=N
    return f'<div style="display: flex; align-items: center; gap: 8px; font-size: 12px; font-weight: {800 if state=="now" else 600}; color: {c}; padding: 5px 0">{i}<span>{t}</span></div>'
inner = status() + title("Wir schauen nach", left=ic("x",18,N)) + '<div style="padding: 0 16px">' + \
 f'<div style="position: relative; width: 150px; height: 210px; margin: 16px auto 0">{card(150,210,"petrol",True)}' + \
   f'<div style="position: absolute; left: -8px; right: -8px; top: 92px; height: 3px; background: {B}; border-radius: 999px; box-shadow: 0 0 14px 4px rgba(45,107,224,.45)"></div>' + \
   f'<div style="position: absolute; left: 0; right: 0; top: 95px; height: 40px; background: rgba(45,107,224,.10)"></div></div>' + \
 f'<div style="text-align: center; font-size: 15px; font-weight: 900; margin-top: 16px">Prüfung läuft …</div>' + \
 f'<div style="text-align: center; font-size: 10px; color: {N}; margin-top: 2px">Dauert meist unter 10 Sekunden</div>' + \
 box('<div style="padding: 6px 14px">' + chk("Name gelesen: Glutfuchs","done") + chk("Ausgabe und Sprache suchen","now") + chk("Echte Verkäufe zusammentragen","todo") + chk("Zustand ansehen","todo") + '</div>', "margin-top: 12px") + \
 privacy(10) + '</div>'
out.append(mock(2,2,"Scan-Strahl mit Liste",root(inner)))

# 2.3 Welche Ausgabe ist es?
def opt(tone, holo, t, sub, sel=False):
    brd = f"2px solid {P}" if sel else f"1px solid {R}"
    tick = f'<div style="position: absolute; right: 6px; top: 6px; width: 18px; height: 18px; border-radius: 999px; background: {P}; display: flex; align-items: center; justify-content: center">{ic("check",11,"#FFFFFF",3)}</div>' if sel else ''
    return (f'<button style="position: relative; flex: 1; background: #FFFFFF; border: {brd}; border-radius: 14px; {SH}; padding: 8px 4px; {FONT}; display: flex; flex-direction: column; align-items: center; gap: 4px">{tick}{card(52,73,tone,holo)}'
            f'<span style="font-size: 10px; font-weight: 900; color: {T}">{t}</span><span style="font-size: 9px; color: {N}; line-height: 1.25">{sub}</span></button>')
inner = status() + title("Fast geschafft", left=ic("back",18,N)) + '<div style="padding: 0 16px">' + \
 f'<div style="display: flex; gap: 10px; align-items: center; margin-top: 12px">{card(44,62,"petrol",True)}<div><div style="font-size: 10px; color: {N}">Erkannt</div><div style="font-size: 16px; font-weight: 900">Glutfuchs</div><div style="font-size: 10px; color: {N}">Set Nebelküste · 024/198</div></div></div>' + \
 f'<div style="font-size: 19px; font-weight: 900; text-align: center; margin-top: 16px">Welche Ausgabe ist es?</div>' + \
 f'<div style="font-size: 11px; color: {N}; text-align: center; margin: 3px 6px 0">Auf dem Foto nicht sicher zu sehen. Tippe, was zu deiner Karte passt.</div>' + \
 f'<div style="display: flex; gap: 6px; margin-top: 12px">' + opt("petrol",True,"Holo","Glänzt im Bild",True) + opt("petrol",False,"Normal","Glänzt nicht") + opt("gold",True,"Erste Auflage","Stempel unten links") + '</div>' + \
 f'<div style="display: flex; align-items: center; justify-content: space-between; background: #FFFFFF; border: 1px solid {R}; border-radius: 999px; padding: 7px 12px; margin-top: 10px; font-size: 11px">{ic("globe",14,B)}<span style="flex: 1; margin-left: 6px; font-weight: 700">Sprache: Deutsch</span><span style="color: {B}; font-weight: 800">ändern</span></div>' + \
 '<div style="height: 10px"></div>' + mainbtn("Weiter zum Wert") + \
 f'<div style="text-align: center; font-size: 11px; font-weight: 800; color: {P}; margin-top: 8px">Weiß ich nicht – beide zeigen</div></div>'
out.append(mock(2,3,"Welche Ausgabe ist es",root(inner)))

# ---------- SCREEN 3 ----------
def bg_behind(kind):
    if kind==1:
        rows = "".join(f'<div style="display: flex; align-items: center; gap: 10px; background: #FFFFFF; border: 1px solid {R}; border-radius: 14px; padding: 8px 10px; margin-bottom: 8px">{img}<div style="flex: 1"><div style="font-size: 12px; font-weight: 800">{n}</div><div style="font-size: 10px; color: {N}">{s}</div></div>{c}</div>'
            for img,n,s,c in [(card(22,31,"petrol",True),"Glutfuchs","38–55 €",chip("Wertvoll","gold")),(coin(30,"2",False),"2 Mark 1951 D","4–9 €",chip("Ein paar Euro","petrol"))])
        return f'<div style="padding: 14px 16px 0">{rows}</div>'
    if kind==2:
        cells = "".join(f'<div style="width: 70px; height: 92px; background: #FFFFFF; border: 1px solid {R}; border-radius: 12px; display: flex; align-items: center; justify-content: center">{x}</div>' for x in [card(44,62,"blue"),card(44,62,"petrol",True),coin(50,"5")])
        return f'<div style="display: flex; gap: 9px; padding: 16px 16px 0">{cells}</div>'
    return f'<div style="padding: 16px 16px 0">' + box(f'<div style="padding: 12px; display: flex; justify-content: space-between; align-items: center"><div><div style="font-size: 10px; color: {N}; font-weight: 800">GESAMTWERT</div><div style="font-size: 22px; font-weight: 900">ca. 1.240 €</div></div>{ic("chart",34,P)}</div>') + '</div>'

inner = bg_behind(1) + f'<div style="position: absolute; left: 0; right: 0; bottom: 0; height: 110px; background: linear-gradient(rgba(243,247,247,0), {BG} 45%)"></div>' + pill("Sammlung","std",16) + \
  f'<div style="position: absolute; left: 0; right: 0; bottom: 3px; text-align: center; font-size: 9px; color: {N}">Kamera hebt sich ab, aktiver Platz mit Strich</div>'
out.append(mock(3,1,"Weiße Pille mit Kamerabuckel",root(inner,230)))
inner = bg_behind(2) + pill("Wert","flat",16) + f'<div style="position: absolute; left: 0; right: 0; bottom: 3px; text-align: center; font-size: 9px; color: {N}">Nur Zeichen, aktiver Platz mit Namen</div>'
out.append(mock(3,2,"Schlanke Pille mit Namensfeld",root(inner,230)))
inner = bg_behind(3) + pill("Start","dark",16) + f'<div style="position: absolute; left: 0; right: 0; bottom: 3px; text-align: center; font-size: 9px; color: {N}">Petrol-Pille, Kamera als weißer Ring</div>'
out.append(mock(3,3,"Petrol-Pille mit weißem Ring",root(inner,230)))

# ---------- SCREEN 4 ----------
# 4.1 Ordner mit Wert
def folder(art, name, cnt, val, bar):
    return box(f'<div style="display: flex; align-items: center; gap: 10px; padding: 10px 12px"><div style="width: 54px; height: 54px; border-radius: 14px; background: #EEF5F4; display: flex; align-items: center; justify-content: center">{art}</div>'
               f'<div style="flex: 1"><div style="font-size: 13px; font-weight: 900">{name}</div><div style="font-size: 10px; color: {N}">{cnt}</div>'
               f'<div style="height: 5px; background: #E3ECEB; border-radius: 999px; margin-top: 5px"><div style="width: {bar}%; height: 5px; background: {P}; border-radius: 999px"></div></div></div>'
               f'<div style="text-align: right"><div style="font-size: 14px; font-weight: 900">{val}</div><div style="font-size: 9px; color: {N}">Wert</div></div></div>', "margin-bottom: 9px")
inner = status() + title("Sammlung", right=ic("plus",18,P)) + '<div style="padding: 10px 16px 0">' + \
 box(f'<div style="padding: 12px; display: flex; justify-content: space-between; align-items: center"><div><div style="font-size: 10px; font-weight: 800; color: {N}">ALLES ZUSAMMEN</div><div style="font-size: 24px; font-weight: 900">ca. 1.240 €</div><div style="font-size: 10px; color: {N}">214 Stücke · Schätzung ohne Gewähr</div></div>'
     f'<div style="display: flex">{card(30,42,"petrol",True)}<div style="margin-left: -12px">{coin(34,"5")}</div></div></div>', "margin-bottom: 12px") + \
 f'<div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px"><span style="font-size: 12px; font-weight: 900">3 Ordner</span><span style="display: flex; gap: 4px">{ic("list",16,N)}{ic("folder",16,P)}</span></div>' + \
 folder(card(30,42,"petrol",True),"Nebelküste","96 von 198 Karten","612 €",48) + \
 folder(coin(40,"5"),"Mark-Münzen","38 Münzen","534 €",70) + \
 folder(card(30,42,"blue"),"Tauschstapel","80 Karten","94 €",30) + '</div>' + pill("Sammlung")
out.append(mock(4,1,"Ordner mit Wert",root(inner)))

# 4.2 Ordnerseite zu neun
def pocket(content, val, empty=False):
    if empty:
        return f'<div style="height: 92px; border: 1.5px dashed #BFCFCD; border-radius: 10px; display: flex; flex-direction: column; align-items: center; justify-content: center; color: #9AABA9; font-size: 9px; font-weight: 700">{ic("plus",16,"#9AABA9")}<span>{content}</span></div>'
    return f'<div style="height: 92px; background: #FFFFFF; border: 1px solid {R}; border-radius: 10px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 3px">{content}<span style="font-size: 9px; font-weight: 800; color: {T}">{val}</span></div>'
cells = [pocket(card(44,62,"grey"),"0,20 €"),pocket(card(44,62,"blue"),"1 €"),pocket(card(44,62,"petrol",True),"46 €"),
         pocket(card(44,62,"blue"),"3 €"),pocket("Nr. 025","",True),pocket(card(44,62,"gold",True),"12 €"),
         pocket(card(44,62,"grey"),"0,10 €"),pocket(card(44,62,"petrol"),"2 €"),pocket("Nr. 029","",True)]
inner = status() + title("Nebelküste", "96 von 198 · ca. 612 €", left=ic("back",18,N), right=ic("search",17,N)) + '<div style="padding: 10px 16px 0">' + \
 f'<div style="background: #FFFFFF; border: 1px solid {R}; border-radius: 18px; {SH}; padding: 8px; display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 6px">' + "".join(cells) + '</div>' + \
 f'<div style="display: flex; justify-content: center; align-items: center; gap: 10px; margin-top: 10px; font-size: 11px; font-weight: 800">{ic("back",14,N)}<span>Seite 3 von 22</span>{ic("chev",14,P)}</div>' + \
 f'<div style="display: flex; justify-content: center; gap: 4px; margin-top: 6px">' + "".join(f'<span style="width: {14 if k==2 else 5}px; height: 5px; border-radius: 999px; background: {P if k==2 else "#C9D6D5"}"></span>' for k in range(7)) + '</div>' + \
 '</div>' + pill("Sammlung")
out.append(mock(4,2,"Ordnerseite zu neun",root(inner)))

# 4.3 Liste nach Wert
def row(img, n, s, v, ch, last=False):
    b = "0" if last else f"1px solid {R}"
    return f'<div style="display: flex; align-items: center; gap: 9px; padding: 7px 0; border-bottom: {b}">{img}<div style="flex: 1; min-width: 0"><div style="font-size: 11px; font-weight: 800; white-space: nowrap">{n}</div><div style="font-size: 9px; color: {N}; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{s}</div></div><div style="text-align: right"><div style="font-size: 12px; font-weight: 900">{v}</div>{ch}</div></div>'
inner = status() + title("Sammlung") + '<div style="padding: 8px 16px 0">' + \
 f'<div style="display: flex; align-items: center; gap: 6px; background: #FFFFFF; border: 1px solid {R}; border-radius: 999px; padding: 7px 12px; color: {N}; font-size: 11px">{ic("search",14,N)}<span>In 214 Stücken suchen</span></div>' + \
 f'<div style="display: flex; gap: 5px; margin-top: 8px">' + "".join(f'<span style="padding: 4px 9px; border-radius: 999px; font-size: 10px; font-weight: 800; {s}">{t}</span>' for t,s in [("Alle",f"background: {P}; color: #FFFFFF"),("Karten",f"background: #FFFFFF; border: 1px solid {R}"),("Münzen",f"background: #FFFFFF; border: 1px solid {R}"),("Wertvoll",f"background: #FFFFFF; border: 1px solid {R}")]) + '</div>' + \
 f'<div style="display: flex; justify-content: space-between; align-items: baseline; margin: 10px 0 4px"><span style="font-size: 11px; font-weight: 800; color: {N}">Nach Wert sortiert</span><span style="font-size: 15px; font-weight: 900">ca. 1.240 €</span></div>' + \
 box('<div style="padding: 0 12px">' +
   row(coin(32,"5"),"5 Mark 1958 J","Mark-Münzen · Silber","180–320 €",chip("Wertvoll","gold")) +
   row(card(23,32,"petrol",True),"Glutfuchs","Nebelküste 024 · Deutsch","38–55 €",chip("Wertvoll","gold")) +
   row(coin(32,"2",False),"2 Mark 1951 D","Mark-Münzen · Kupfer","4–9 €",chip("Ein paar Euro","petrol")) +
   row(card(23,32,"blue"),"Wellenreiter","Nebelküste 077 · Deutsch","2–4 €",chip("Ein paar Euro","petrol")) +
   row(card(23,32,"grey"),"Moosling","Nebelküste 112 · Deutsch","0,10–0,30 €",chip("Kleinkram","grey"),True) + '</div>') + \
 f'<div style="text-align: center; font-size: 9px; color: {N}; margin-top: 6px">Schätzung ohne Gewähr</div></div>' + pill("Sammlung")
out.append(mock(4,3,"Liste nach Wert",root(inner)))

# ---------- SCREEN 5 ----------
def rarity(pos):
    return (f'<div style="margin-top: 4px"><div style="position: relative; height: 8px; border-radius: 999px; background: #E3ECEB">'
            f'<div style="position: absolute; left: 0; top: 0; width: {pos}%; height: 8px; border-radius: 999px; background: {P}"></div>'
            f'<div style="position: absolute; left: {pos}%; top: -4px; margin-left: -8px; width: 16px; height: 16px; border-radius: 999px; background: #FFFFFF; border: 3px solid {P}; box-sizing: border-box"></div></div>'
            f'<div style="display: flex; justify-content: space-between; font-size: 9px; color: {N}; margin-top: 4px"><span>gewöhnlich</span><span>selten</span><span>sehr selten</span></div></div>')
verdict_gold = f'<div style="display: flex; align-items: center; gap: 8px; background: {G}; color: {T}; border-radius: 18px; padding: 7px 12px">{ic("spark",18,T)}<div><div style="font-size: 15px; font-weight: 900">Wertvoll</div><div style="font-size: 10px; font-weight: 700">Lohnt sich, gut aufzuheben oder einzeln zu verkaufen.</div></div></div>'
# 5.1 Karte Glutfuchs
inner = status() + title("Ergebnis", left=ic("back",18,N), right=ic("x",18,N)) + '<div style="padding: 6px 16px 0">' + verdict_gold + \
 f'<div style="display: flex; gap: 12px; margin-top: 10px">{card(70,98,"petrol",True)}<div style="flex: 1; min-width: 0"><div style="font-size: 18px; font-weight: 900; line-height: 1.1">Glutfuchs</div>' + \
 f'<div style="font-size: 10px; color: {N}; margin-top: 2px">Set Nebelküste · 024/198 · Holo</div>' + \
 f'<div style="display: inline-flex; align-items: center; gap: 4px; background: #E6EEFC; color: {B}; border-radius: 999px; padding: 3px 8px; font-size: 10px; font-weight: 800; margin-top: 5px">{ic("globe",11,B)}Deutsch · ändern</div>' + \
 f'<div style="font-size: 9px; font-weight: 800; color: {N}; margin-top: 7px">SELTENHEIT</div>' + rarity(72) + '</div></div>' + \
 box(f'<div style="padding: 10px 12px"><div style="display: flex; justify-content: space-between; align-items: baseline"><span style="font-size: 10px; font-weight: 800; color: {N}">WERT BEI GUTEM ZUSTAND</span><span style="font-size: 9px; color: {N}">Schätzung ohne Gewähr</span></div>'
     f'<div style="font-size: 22px; font-weight: 900; margin-top: 1px">38–55 €</div>'
     f'<div style="font-size: 9px; color: {N}">Quelle: 14 Verkäufe der letzten 30 Tage · abgerufen heute 9:38</div>'
     f'<div style="display: flex; gap: 5px; align-items: flex-start; background: #E6EEFC; border-radius: 10px; padding: 5px 7px; margin-top: 6px; font-size: 9px; line-height: 1.3; color: {T}">{ic("info",12,B)}<span>5 der 14 Preise stammen von der englischen Fassung.</span></div>'
     f'<div style="display: flex; align-items: center; gap: 4px; color: {B}; font-size: 11px; font-weight: 800; margin-top: 7px">{ic("link",13,B)}Echte Verkäufe ansehen</div></div>', "margin-top: 8px") + \
 '<div style="height: 8px"></div>' + mainbtn("In die Sammlung","plus",36) + '</div>' + pill("Wert")
out.append(mock(5,1,"Karte mit Urteil oben",root(inner)))

# 5.2 Münze mit Zustand
def fact(k,v): return f'<div style="background: #FFFFFF; border: 1px solid {R}; border-radius: 12px; padding: 5px 8px"><div style="font-size: 9px; color: {N}">{k}</div><div style="font-size: 11px; font-weight: 900">{v}</div></div>'
def cond(k, w, lvl):
    dots = "".join(f'<span style="width: 7px; height: 7px; border-radius: 999px; background: {P if j<lvl else "#DCE5E4"}"></span>' for j in range(4))
    return f'<div style="display: flex; align-items: center; gap: 6px; padding: 3px 0; font-size: 10px"><span style="width: 56px; font-weight: 800">{k}</span><span style="flex: 1; color: {N}">{w}</span><span style="display: flex; gap: 2px">{dots}</span></div>'
def tier(k, v, on=False):
    st = f"background: {P}; color: #FFFFFF" if on else f"background: #EEF5F4; color: {T}"
    return f'<div style="flex: 1; {st}; border-radius: 12px; padding: 5px 2px; text-align: center"><div style="font-size: 9px; font-weight: 700">{k}</div><div style="font-size: 11px; font-weight: 900">{v}</div></div>'
inner = status() + title("Ergebnis", left=ic("back",18,N)) + '<div style="padding: 6px 16px 0">' + \
 f'<div style="display: flex; gap: 12px; align-items: center">{coin(78,"5")}<div><span style="display: inline-block; background: {G}; color: {T}; border-radius: 999px; padding: 3px 10px; font-size: 12px; font-weight: 900">Wertvoll</span>' + \
 f'<div style="font-size: 17px; font-weight: 900; margin-top: 4px">5 Mark 1958 J</div><div style="font-size: 10px; color: {N}; line-height: 1.3">Selten geprägtes Jahr, Silber. Gut aufheben.</div></div></div>' + \
 f'<div style="display: grid; grid-template-columns: 1fr 1fr 1fr 1fr; gap: 5px; margin-top: 10px">{fact("Land","Deutschl.")}{fact("Jahr","1958")}{fact("Zeichen","J")}{fact("Metall","Silber")}</div>' + \
 box(f'<div style="padding: 8px 12px"><div style="display: flex; justify-content: space-between"><span style="font-size: 10px; font-weight: 900; color: {N}">ZUSTAND</span><span style="font-size: 9px; color: {N}">Nach Foto geschätzt</span></div>'
     + cond("Abnutzung","Höchste Stellen leicht flach",3) + cond("Kratzer","Ein feiner am Rand",3) + cond("Glanz","Matt, etwas Belag",2) + '</div>', "margin-top: 9px") + \
 f'<div style="font-size: 10px; font-weight: 900; color: {N}; margin: 9px 0 5px">WERT JE ZUSTAND</div><div style="display: flex; gap: 4px">{tier("abgenutzt","120 €")}{tier("gut","180–320 €",True)}{tier("sehr gut","400 €+")}</div>' + \
 f'<div style="font-size: 9px; color: {N}; margin-top: 5px">Quelle: Auktionsergebnisse, abgerufen heute 9:41 · Schätzung ohne Gewähr</div>' + \
 f'<div style="display: flex; gap: 6px; margin-top: 8px"><div style="flex: 1">{subbtn("Echte Verkäufe","link",36,"font-size: 10px; white-space: nowrap")}</div><div style="flex: 1.2">{mainbtn("In die Sammlung",None,36,"font-size: 12px")}</div></div></div>' + pill("Wert")
out.append(mock(5,2,"Münze mit Zustand",root(inner)))

# 5.3 Wert-Reiter
def advice(icn, t, sub, sum_, on=False):
    st = f"border: 2px solid {P}" if on else f"border: 1px solid {R}"
    return f'<div style="flex: 1; background: #FFFFFF; {st}; border-radius: 14px; padding: 7px 5px; text-align: center">{ic(icn,16,P)}<div style="font-size: 10px; font-weight: 900; margin-top: 2px">{t}</div><div style="font-size: 9px; color: {N}">{sub}</div><div style="font-size: 11px; font-weight: 900; margin-top: 2px">{sum_}</div></div>'
inner = status() + title("Wert") + '<div style="padding: 6px 16px 0">' + \
 box(f'<div style="padding: 10px 12px"><div style="font-size: 10px; font-weight: 800; color: {N}">GESAMTWERT</div><div style="display: flex; align-items: baseline; justify-content: space-between"><span style="font-size: 24px; font-weight: 900; white-space: nowrap">ca. 1.240 €</span><span style="font-size: 10px; font-weight: 800; color: {P}; white-space: nowrap">+86 € seit Sep</span></div>'
     f'<svg aria-hidden="true" width="204" height="40" viewBox="0 0 204 56" preserveAspectRatio="none" style="display: block; margin-top: 4px"><path d="M0 52H204" stroke="{R}"/><path d="M2 44 L36 40 L70 42 L104 30 L138 32 L172 20 L202 12" fill="none" stroke="{P}" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/><circle cx="202" cy="12" r="3.5" fill="{P}"/></svg>'
     f'<div style="display: flex; justify-content: space-between; font-size: 9px; color: {N}"><span>Sep</span><span>Okt</span><span>Nov</span><span>Dez</span></div></div>') + \
 label("DEINE TOP-STÜCKE", 10) + box('<div style="padding: 0 12px">' +
   row(coin(28,"5"),"5 Mark 1958 J","Mark-Münzen","180–320 €",chip("Wertvoll","gold")) +
   row(card(20,28,"petrol",True),"Glutfuchs","Nebelküste · Deutsch","38–55 €",chip("Wertvoll","gold"),True) + '</div>') + \
 label("UNSER RAT", 10) + f'<div style="display: flex; gap: 5px">' + advice("tag","Einzeln","12 Stücke","ca. 860 €",True) + advice("box","Als Paket","144 Kleine","ca. 25 €") + advice("heart","Behalten","58 Stücke","ca. 355 €") + '</div>' + \
 f'<div style="font-size: 9px; color: {N}; text-align: center; margin-top: 5px">Schätzung ohne Gewähr · kein Rat zur Geldanlage</div></div>' + pill("Wert")
out.append(mock(5,3,"Wert-Reiter mit Rat",root(inner)))

# ---------- SCREEN 6 ----------
def srow(icn, t, v=None, last=False, vc=N):
    b = "0" if last else f"1px solid {R}"
    vv = f'<span style="font-size: 10px; color: {vc}; font-weight: 700; white-space: nowrap">{v}</span>' if v else ''
    return f'<div style="display: flex; align-items: center; gap: 9px; padding: 6px 0; border-bottom: {b}">{ic(icn,16,P)}<span style="flex: 1; font-size: 11px; font-weight: 700; white-space: nowrap">{t}</span>{vv}{ic("chev",12,N)}</div>'
indep = f'<div style="display: flex; gap: 5px; align-items: flex-start; font-size: 9px; line-height: 1.35; color: {N}; margin-top: 8px">{ic("info",11,N)}<span>Unabhängig, nicht mit Herstellern oder Marktplätzen verbunden.</span></div>'
# 6.1 Gruppierte Liste
inner = status() + title("Profil") + '<div style="padding: 8px 16px 0">' + \
 box(f'<div style="display: flex; align-items: center; gap: 10px; padding: 10px 12px"><div style="width: 38px; height: 38px; border-radius: 999px; background: #DDF1EE; display: flex; align-items: center; justify-content: center">{ic("user",20,P)}</div><div style="flex: 1"><div style="font-size: 13px; font-weight: 900">Gratis-Version</div><div style="font-size: 10px; color: {N}">Heute noch 2 von 3 Bestimmungen</div></div>'
     f'<button style="height: 28px; padding: 0 12px; background: {P}; color: #FFFFFF; border: 0; border-radius: 999px; {FONT}; font-size: 10px; font-weight: 800">Mehr</button></div>') + \
 label("KARTEN UND PREISE", 12) + box('<div style="padding: 0 12px">' + srow("globe","Sprache der Karten","Deutsch") + srow("euro","Währung","Euro") + srow("chart","Herkunft der Preise","Verkäufe",True) + '</div>') + \
 label("SICHERHEIT", 12) + box('<div style="padding: 0 12px">' + srow("shield","Datenschutz") + srow("lock","Abo verwalten") + srow("info","Hilfe und Kontakt",None,True) + '</div>') + \
 privacy(8) + indep + '</div>' + pill("Profil")
out.append(mock(6,1,"Gruppierte Liste",root(inner)))

# 6.2 Kacheln mit Zähler
def stile(icn, t, v):
    return f'<div style="background: #FFFFFF; border: 1px solid {R}; border-radius: 16px; {SH}; padding: 7px 10px">{ic(icn,16,P)}<div style="font-size: 9px; color: {N}; margin-top: 2px">{t}</div><div style="font-size: 12px; font-weight: 900">{v}</div></div>'
inner = status() + title("Profil") + '<div style="padding: 8px 16px 0">' + \
 box(f'<div style="padding: 12px; text-align: center"><div style="font-size: 10px; font-weight: 800; color: {N}">GRATIS HEUTE</div>'
     f'<div style="display: flex; justify-content: center; gap: 8px; margin: 6px 0">' + "".join(f'<div style="width: 38px; height: 38px; border-radius: 999px; {("background: "+P) if k<1 else "background: #E3ECEB"}; display: flex; align-items: center; justify-content: center">{ic("cam",18,"#FFFFFF" if k<1 else "#9AABA9")}</div>' for k in range(3)) + '</div>'
     f'<div style="font-size: 12px; font-weight: 800">1 benutzt, noch 2 frei</div><div style="font-size: 10px; color: {N}">Morgen wieder 3 gratis</div></div>') + \
 f'<div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 10px">{stile("globe","Sprache der Karten","Deutsch")}{stile("euro","Währung","Euro (€)")}{stile("chart","Preise aus","Echte Verkäufe")}{stile("lock","Abo","Keins aktiv")}</div>' + \
 box('<div style="padding: 0 12px">' + srow("shield","Datenschutz") + srow("info","Über Kartenwert",None,True) + '</div>', "margin-top: 10px") + \
 privacy(8) + indep + '</div>' + pill("Profil")
out.append(mock(6,2,"Zähler und Kacheln",root(inner)))

# 6.3 Offenes Abo
inner = status() + title("Profil") + '<div style="padding: 8px 16px 0">' + \
 box(f'<div style="padding: 12px"><div style="display: flex; justify-content: space-between; align-items: center"><span style="font-size: 14px; font-weight: 900">Kartenwert Plus</span>{chip("aktiv","petrol")}</div>'
     f'<div style="font-size: 11px; color: {N}; margin-top: 3px">Jahresabo · 29,99 € im Jahr</div>'
     f'<div style="display: flex; gap: 6px; align-items: center; background: #EEF5F4; border-radius: 12px; padding: 7px 9px; margin-top: 8px; font-size: 10px">{ic("clock",14,P)}<span>Nächste Abbuchung am <b>14.01.2027</b></span></div>'
     f'<div style="display: flex; gap: 6px; margin-top: 8px"><div style="flex: 1">{subbtn("Kündigen",None,30)}</div><div style="flex: 1">{subbtn("Belege",None,30)}</div></div></div>') + \
 label("EINSTELLUNGEN", 12) + box('<div style="padding: 0 12px">' + srow("globe","Sprache der Karten","Deutsch") + srow("euro","Währung","Euro") + srow("chart","Herkunft der Preise","3 Quellen") + srow("bell","Wert-Hinweise","Aus",True) + '</div>') + \
 label("DATENSCHUTZ", 12) + box(f'<div style="padding: 9px 12px; font-size: 10px; line-height: 1.4">Fotos werden nur zur Auswertung gesendet und nicht gespeichert. Deine Sammlung bleibt auf diesem iPhone.</div>') + \
 indep + '</div>' + pill("Profil")
out.append(mock(6,3,"Offenes Abo oben",root(inner)))

# ---------- SCREEN 7 ----------
# 7.1 Ruhig hell
inner = status() + f'<div style="padding: 10px 16px 0"><div style="font-size: 11px; color: {N}; text-align: center">Guten Morgen</div><div style="font-size: 20px; font-weight: 900; text-align: center">Was willst du wissen?</div>' + \
 f'<div style="margin-top: 10px">{toggle()}</div>' + \
 f'<div style="display: flex; flex-direction: column; align-items: center; margin-top: 26px"><div style="width: 126px; height: 126px; border-radius: 999px; border: 2px solid {R}; display: flex; align-items: center; justify-content: center; background: #FFFFFF; {SH}"><div style="width: 92px; height: 92px; border-radius: 999px; {GRAD}; display: flex; align-items: center; justify-content: center">{ic("cam",38,"#FFFFFF")}</div></div>' + \
 f'<div style="font-size: 14px; font-weight: 900; margin-top: 10px">Antippen und fotografieren</div></div>' + \
 f'<div style="display: flex; gap: 8px; margin-top: 18px"><div style="flex: 1">{subbtn("Bestimmen","search")}</div><div style="flex: 1">{subbtn("Zustand schätzen","lens",34,"font-size: 10px; white-space: nowrap")}</div></div>' + \
 f'<div style="display: flex; justify-content: space-between; align-items: center; border-top: 1px solid {R}; margin-top: 18px; padding-top: 10px"><div><div style="font-size: 10px; color: {N}">Sammlung</div><div style="font-size: 16px; font-weight: 900">ca. 1.240 €</div></div><div style="font-size: 10px; color: {N}; text-align: right">214 Stücke<br/>3 Ordner</div></div>' + \
 '</div>' + pill("Start")
out.append(mock(7,1,"Ruhig und hell",root(inner)))

# 7.2 Kräftig Petrol
inner = f'<div style="background: {P}; padding-bottom: 54px; border-radius: 0 0 28px 28px">' + status(True) + \
 f'<div style="padding: 6px 16px 0; color: #FFFFFF"><div style="text-align: center; font-size: 16px; font-weight: 900">Kartenwert</div>' + \
 f'<div style="text-align: center; font-size: 10px; color: #CFEDE9; margin-top: 10px">DEINE SAMMLUNG</div><div style="text-align: center; font-size: 30px; font-weight: 900">ca. 1.240 €</div>' + \
 f'<div style="text-align: center; font-size: 10px; color: #CFEDE9">214 Stücke · 3 Ordner</div></div></div>' + \
 f'<div style="padding: 0 16px; margin-top: -42px">' + box(f'<div style="padding: 12px">{toggle()}<div style="height: 10px"></div>{mainbtn("Bestimmen","cam",46)}<div style="height: 8px"></div>{subbtn("Zustand schätzen","lens",38)}<div style="text-align: center; font-size: 10px; color: {N}; margin-top: 8px">Heute noch 3 Bestimmungen gratis</div></div>') + \
 label("ZULETZT", 14) + f'<div style="display: flex; gap: 8px">' + mini(card(36,50,"petrol",True),"Glutfuchs","38–55 €") + mini(coin(46,"2",False),"2 Mark 1951","4–9 €") + mini(card(36,50,"grey"),"Moosling","0,10–0,30 €") + '</div></div>' + pill("Start","dark")
out.append(mock(7,2,"Kräftig in Petrol",root(inner)))

# 7.3 Sammler-Gold (Gold as fläche mit dunkler Schrift)
inner = status() + title("Kartenwert", right=ic("user",18,N)) + '<div style="padding: 10px 16px 0">' + \
 f'<div style="background: {G}; color: {T}; border-radius: 18px; {SH}; padding: 12px; display: flex; gap: 10px; align-items: center">{coin(50,"5")}<div style="flex: 1"><div style="font-size: 10px; font-weight: 800">FUND DER WOCHE</div><div style="font-size: 15px; font-weight: 900">5 Mark 1958 J</div><div style="font-size: 11px; font-weight: 700">180–320 € · Wertvoll</div></div>{ic("chev",14,T)}</div>' + \
 '<div style="height: 12px"></div>' + toggle(on=0) + \
 f'<div style="display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 10px">' + \
  f'<button style="height: 110px; {GRAD}; border: 0; border-radius: 18px; {FONT}; color: #FFFFFF; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px; {SH}">{ic("cam",30,"#FFFFFF")}<span style="font-size: 13px; font-weight: 900">Bestimmen</span></button>' + \
  f'<button style="height: 110px; background: #FFFFFF; border: 1px solid {R}; border-radius: 18px; {FONT}; color: {T}; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px; {SH}">{ic("lens",30,P)}<span style="font-size: 13px; font-weight: 900">Zustand schätzen</span></button></div>' + \
 label("ORDNER", 14) + f'<div style="display: flex; gap: 6px">' + "".join(
   f'<div style="flex: 1; background: #FFFFFF; border: 1px solid {R}; border-radius: 14px; padding: 8px; {SH}"><div style="font-size: 11px; font-weight: 900">{n}</div><div style="font-size: 9px; color: {N}">{c}</div><div style="font-size: 12px; font-weight: 900; margin-top: 3px">{v}</div></div>'
   for n,c,v in [("Nebelküste","96 Karten","612 €"),("Mark","38 Münzen","534 €"),("Tausch","80 Karten","94 €")]) + '</div>' + \
 f'<div style="text-align: center; font-size: 10px; color: {N}; margin-top: 8px">Zusammen ca. <b style="color: {T}">1.240 €</b> · Schätzung ohne Gewähr</div></div>' + pill("Start")
out.append(mock(7,3,"Sammler-Gold als Akzent",root(inner)))

open("/home/user/Neue-App/Apps/Kartenwert/entwuerfe/setA.html","w").write("".join(out))
