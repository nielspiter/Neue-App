#!/usr/bin/env python3
# Wiederwert: Bildschirm-Entwürfe (dunkel) -> variants.json   (Aufruf: python3 -I gen.py)
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))
KEYS = ['Start', 'Name', 'Zuordnung', 'Anzeige', 'Nachher', 'Einnahmen', 'Profil', 'Boerse']
HS = dict(Start=600, Name=600, Zuordnung=600, Anzeige=660, Nachher=660, Einnahmen=640, Profil=700, Boerse=620)
COUNT = dict(Start=6, Name=6, Zuordnung=4, Anzeige=5, Nachher=4, Einnahmen=4, Profil=5, Boerse=3)
OUT = {k: [] for k in KEYS}

# ---------------------------------------------------------------- Farben (Abgleich, dunkle Darstellung)
BG, CARD, LINE = '#000000', '#1C1C1E', '#38383A'
ACC, TINT, TFG = '#A898FF', '#2A2342', '#B9ADFF'
INK, MUTE, ON = '#FFFFFF', '#A1A1A6', '#14112B'
SEC, WARN, WBG, RED = '#2C2C2E', '#F5A524', '#3A2A08', '#FF6B6B'
NAVBG, OFF = '#121214', '#636366'
NAVH = 72

# ---------------------------------------------------------------- Grundbausteine
def fx(x):
    return str(x).replace(' €', ' €')

def d(style='', *kids):
    return f'<div style="box-sizing:border-box;{style}">{"".join(kids)}</div>'

def s(text, style=''):
    return f'<span style="{style}">{fx(text)}</span>'

def t(text, size=11, color=INK, w=400, extra=''):
    return d(f'font-size:{size}px;font-weight:{w};color:{color};line-height:1.25;{extra}', fx(text))

def num(text, size=18, color=INK, w=800, extra=''):
    return d(f'font-size:{size}px;font-weight:{w};color:{color};line-height:1.1;font-variant-numeric:tabular-nums;letter-spacing:-.02em;white-space:nowrap;{extra}', fx(text))

def row(*kids, gap=6, al='center', ju='flex-start', st=''):
    return d(f'display:flex;align-items:{al};justify-content:{ju};gap:{gap}px;{st}', *kids)

def col(*kids, gap=4, st=''):
    return d(f'display:flex;flex-direction:column;gap:{gap}px;{st}', *kids)

def sp():
    return d('flex:1;min-width:0')

def hr(st=''):
    return d(f'height:1px;background:{LINE};flex:none;{st}')

def card(*kids, pad='10px', st='', bg=CARD, gap=None, r=12, bd=LINE):
    g = f'display:flex;flex-direction:column;gap:{gap}px;' if gap is not None else ''
    return d(f'background:{bg};border:1px solid {bd};border-radius:{r}px;padding:{pad};{g}{st}', *kids)

IC = dict(
    stack='<path d="M12 4l8 4-8 4-8-4z"/><path d="M4 12l8 4 8-4M4 16l8 4 8-4"/>',
    doccheck='<path d="M7 3h8l4 4v14H7z"/><path d="M10 14l2 2 4-4"/>',
    camera='<path d="M4 8h3l1.5-2.5h7L17 8h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z"/><circle cx="12" cy="13.2" r="3.4"/>',
    euro='<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5a4.5 4.5 0 1 0 0 7M7.5 11h6M7.5 13.5h5"/>',
    user='<circle cx="12" cy="8" r="3.6"/><path d="M5 20c0-3.6 3-6 7-6s7 2.4 7 6"/>',
    box='<path d="M4 8l8-4 8 4v9l-8 4-8-4z"/><path d="M4 8l8 4 8-4M12 12v9"/>',
    list='<path d="M9 7h11M9 12h11M9 17h11"/><circle cx="5" cy="7" r="1"/><circle cx="5" cy="12" r="1"/><circle cx="5" cy="17" r="1"/>',
    shelf='<path d="M5 3v18M19 3v18M5 9h14M5 15h14"/><path d="M8 9V6M11 9V5M15 15v-3h2v3"/>',
    grid='<rect x="4" y="4" width="7" height="7" rx="1.5"/><rect x="13" y="4" width="7" height="7" rx="1.5"/><rect x="4" y="13" width="7" height="7" rx="1.5"/><rect x="13" y="13" width="7" height="7" rx="1.5"/>',
    hall='<path d="M3 10l9-6 9 6v10H3z"/><path d="M8 20v-6h8v6M8 17h8"/>',
    jacket='<path d="M9 4l3 2 3-2 5 3-2 4-2-1v10H8V10l-2 1-2-4z"/><path d="M12 6v14"/>',
    shirt='<path d="M9 4l3 2 3-2 5 3-2 4-2-1v10H8V10l-2 1-2-4z"/>',
    pencil='<path d="M4 20l1-4L16 5l3 3L8 19z"/><path d="M14 7l3 3"/>',
    brick='<rect x="4" y="9" width="16" height="10" rx="1.5"/><path d="M7 9V6h3v3M14 9V6h3v3"/>',
    mill='<rect x="6" y="11" width="12" height="9" rx="1.5"/><path d="M8 11l1-4h6l1 4M12 7V4h4"/>',
    shoe='<path d="M3 18v-8l4 1 3 3 8 1c2 0 3 1 3 3z"/><path d="M3 15h7"/>',
    lamp='<path d="M8 4h8l3 8H5z"/><path d="M12 12v7M8 20h8"/>',
    photo='<rect x="3" y="5" width="18" height="14" rx="2.5"/><circle cx="8.5" cy="10" r="1.6"/><path d="M4 17l5-4 3 2.5 4-4 4 4"/>',
    store='<path d="M4 9l1.5-5h13L20 9v11H4z"/><path d="M4 9h16M9 20v-6h6v6"/>',
    send='<path d="M20 4L3 11l7 3 3 7z"/><path d="M20 4L10 14"/>',
    check='<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    chev='<path d="M9 5l7 7-7 7"/>',
    chevl='<path d="M15 5l-7 7 7 7"/>',
    chevd='<path d="M5 9l7 7 7-7"/>',
    chevu='<path d="M5 15l7-7 7 7"/>',
    plus='<path d="M12 5v14M5 12h14"/>',
    x='<path d="M6 6l12 12M18 6L6 18"/>',
    arrow='<path d="M4 12h15M13 6l6 6-6 6"/>',
    down='<path d="M12 5v14M6 13l6 6 6-6"/>',
    refresh='<path d="M19.5 12a7.5 7.5 0 1 1-2.4-5.5M19.5 5.5v5h-5"/>',
    open='<path d="M14 4h6v6M20 4l-9 9"/><path d="M18 14v5H5V6h5"/>',
    seal='<circle cx="12" cy="12" r="9"/><path d="M8.3 12.3l2.5 2.5 4.9-5.2"/>',
    globe='<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18"/>',
    doc='<path d="M7 3h8l4 4v14H7z"/><path d="M10 12h6M10 16h6"/>',
    undo='<path d="M8 6L4 10l4 4"/><path d="M4 10h10a5 5 0 0 1 0 10h-3"/>',
    trash='<path d="M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13"/>',
    help='<circle cx="12" cy="12" r="9"/><path d="M9.5 9.6a2.5 2.5 0 1 1 3.6 2.3c-.7.4-1.1 1-1.1 1.8M12 17v.4"/>',
    bell='<path d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15z"/><path d="M10 20.5a2 2 0 0 0 4 0"/>',
    sliders='<path d="M4 7h10M18 7h2M4 17h2M10 17h10"/><circle cx="16" cy="7" r="2"/><circle cx="8" cy="17" r="2"/>',
    bolt='<path d="M13 3L5 13h6l-1 8 8-10h-6z"/>',
    star='<path d="M12 4l2.5 5 5.5.8-4 3.9.9 5.5-4.9-2.6-4.9 2.6.9-5.5-4-3.9 5.5-.8z"/>',
    spark='<path d="M11 4l1.7 4.8L17.5 10.5l-4.8 1.7L11 17l-1.7-4.8L4.5 10.5l4.8-1.7z"/><path d="M18.5 15v4M16.5 17h4"/>',
    clock='<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
    link='<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
    handoff='<path d="M5 12h10M11 7l5 5-5 5"/><path d="M19 5v14"/>',
    card='<rect x="3" y="6" width="18" height="12" rx="2.5"/><path d="M3 10h18M7 14.5h4"/>',
    pin='<path d="M12 21c4-4.5 6-7.6 6-10.5a6 6 0 0 0-12 0C6 13.4 8 16.500 12 21z"/><circle cx="12" cy="10.5" r="2.2"/>',
    truck='<path d="M3 7h11v9H3zM14 10h4l3 3v3h-7z"/><circle cx="7" cy="17.500" r="1.8"/><circle cx="17" cy="17.500" r="1.8"/>',
    text='<path d="M5 7h14M5 12h14M5 17h9"/>',
    tag='<path d="M4 4h8l8 8-8 8-8-8z"/><circle cx="8.5" cy="8.5" r="1.4"/>',
)

def ic(name, size=16, color=INK, sw=1.7, st=''):
    return (f'<svg aria-hidden="true" width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{color}" '
            f'stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" style="flex:none;display:block;{st}">{IC[name]}</svg>')

def btn(label, icn=None, h=38, st='', fs=12):
    return row(ic(icn, 14, ON, 2.1) if icn else '', s(label), gap=6, ju='center',
               st=f'height:{h}px;border-radius:12px;background:{ACC};color:{ON};font-size:{fs}px;font-weight:700;flex:none;text-align:center;line-height:1.15;{st}')

def btn2(label, icn=None, h=34, st='', fs=11):
    return row(ic(icn, 13, ACC, 2.0) if icn else '', s(label), gap=5, ju='center',
               st=f'height:{h}px;border-radius:10px;background:{SEC};color:{ACC};font-size:{fs}px;font-weight:700;flex:none;text-align:center;line-height:1.15;{st}')

def chip(label, kind='tint', icn=None, st=''):
    bg, fg = dict(tint=(TINT, TFG), warn=(WBG, WARN), mute=(SEC, MUTE), acc=(ACC, ON))[kind]
    return row(ic(icn, 10, fg, 2.2) if icn else '', s(label), gap=3,
               st=f'background:{bg};color:{fg};font-size:9px;font-weight:700;line-height:1.2;padding:2px 7px;border-radius:999px;white-space:nowrap;flex:none;{st}')

def switch(on=True):
    return d(f'width:30px;height:18px;border-radius:9px;background:{ACC if on else OFF};position:relative;flex:none',
             d(f'position:absolute;top:2px;left:{14 if on else 2}px;width:14px;height:14px;border-radius:7px;background:#FFFFFF'))

def thumb(kind='photo', size=30, r=8, bg=SEC, c=MUTE):
    return d(f'width:{size}px;height:{size}px;border-radius:{r}px;background:{bg};display:flex;align-items:center;justify-content:center;flex:none',
             ic(kind, round(size * .58), c, 1.5))

def seg(items, a=0, st='', fs=10.5, h=28):
    cells = [d(f'flex:1 1 auto;text-align:center;font-size:{fs}px;line-height:1.2;font-weight:{700 if i == a else 500};color:{ON if i == a else MUTE};'
               f'padding:0 6px;height:{h - 6}px;display:flex;align-items:center;justify-content:center;border-radius:8px;white-space:nowrap;' + (f'background:{ACC}' if i == a else ''), fx(x))
             for i, x in enumerate(items)]
    return d(f'display:flex;gap:2px;padding:3px;border-radius:10px;background:{SEC};height:{h}px;flex:none;{st}', *cells)

def box(on=True, size=20):
    if on:
        return d(f'width:{size}px;height:{size}px;border-radius:6px;background:{ACC};display:flex;align-items:center;justify-content:center;flex:none', ic('check', round(size * .62), ON, 2.8))
    return d(f'width:{size}px;height:{size}px;border-radius:6px;border:1.5px solid {OFF};flex:none')

def bar(fr, color=ACC, h=6, track=SEC, st=''):
    return d(f'height:{h}px;border-radius:{h}px;background:{track};overflow:hidden;{st}',
             d(f'width:{max(0, min(1, fr)) * 100:.1f}%;height:100%;background:{color};border-radius:{h}px'))

# ---------------------------------------------------------------- Rahmen: Kopf, Leiste, Seite
def logo():
    mark = (f'<svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="{ACC}" stroke-width="2.3" stroke-linecap="round" '
            f'stroke-linejoin="round" style="flex:none;display:block"><path d="M19.500 9.500A8 8 0 0 0 5 8.500"/><path d="M4.500 4.500v4.200h4.200"/>'
            f'<path d="M4.500 14.500A8 8 0 0 0 19 15.500"/><path d="M19.500 19.500v-4.200h-4.200"/><path d="M9.500 13l2 2 3.500-4.500"/></svg>')
    word = d(f'font-size:16px;font-weight:800;letter-spacing:-.4px;line-height:1.2;color:{INK};white-space:nowrap', s('Wieder') + s('wert', f'color:{ACC}'))
    return row(mark, word, gap=6, st='flex:none')

def head_main(right=''):
    return row(logo(), sp(), right, gap=6, st='height:40px;padding:8px 14px 0')

def head_sub(title, back='Zurück', right=''):
    return d('height:40px;position:relative',
             d(f'position:absolute;left:0;right:0;top:13px;text-align:center;font-size:13px;font-weight:700;color:{INK};line-height:1.25', title),
             row(ic('chevl', 13, ACC, 2.2), t(back, 11, ACC, 600), sp(), right, gap=2, st='position:absolute;left:10px;right:14px;top:13px;height:17px'))

FIRST = ('Stapel', 'stack')

def nav(active=0, first=FIRST, w=(50, 48, 64, 54, 44)):
    tabs = [first, ('Angebot prüfen', 'doccheck'), ('Fotografieren', 'camera'), ('Einnahmen', 'euro'), ('Profil', 'user')]
    slots = []
    for i, (lab, icn) in enumerate(tabs):
        if i == 2:
            slots.append(d(f'width:{w[2]}px;flex:none;display:flex;justify-content:center;align-items:flex-end;padding-bottom:9px', t(lab, 9, MUTE, 500, 'white-space:nowrap;letter-spacing:-.1px')))
        else:
            a = i == active
            c = ACC if a else MUTE
            slots.append(col(ic(icn, 18, c, 2.0 if a else 1.6), t(lab, 9, c, 700 if a else 500, 'text-align:center;line-height:1.1;letter-spacing:-.2px'),
                             gap=3, st=f'width:{w[i]}px;flex:none;align-items:center;padding-top:8px'))
    bar_ = d(f'position:absolute;left:0;right:0;bottom:0;height:58px;background:{NAVBG};border-top:1px solid {LINE};display:flex', *slots)
    knob = d(f'position:absolute;left:{w[0] + w[1] + w[2] // 2 - 23}px;top:0;width:46px;height:46px;border-radius:23px;background:{ACC};border:3px solid {BG};display:flex;align-items:center;justify-content:center',
             ic('camera', 20, ON, 1.9))
    return d(f'position:absolute;left:0;right:0;bottom:0;height:{NAVH}px', bar_, knob)

def root(H, *kids):
    return (f'<div style="position:relative;overflow:hidden;width:260px;height:{H}px;box-sizing:border-box;background:{BG};color:{INK};'
            f'font-size:11px;line-height:1.25;text-align:left">{"".join(kids)}</div>')

def page(key, kids, active=0, hd=None, first=FIRST, gap=8, navw=None):
    body = d(f'position:absolute;left:0;right:0;top:40px;bottom:{NAVH}px;padding:2px 12px 10px;display:flex;flex-direction:column;gap:{gap}px', *kids)
    return root(HS[key], hd if hd is not None else head_main(), body, nav(active, first, navw) if navw else nav(active, first))

def add(key, rank, name, desc, html):
    OUT[key].append(dict(rank=rank, name=name, desc=desc, html=html))

def title(text, right=''):
    return row(t(text, 18, INK, 800, 'letter-spacing:-.3px'), sp(), right, st='flex:none')

def label(text, right=''):
    return row(t(text, 11, MUTE, 700), sp(), right, st='padding:2px 2px 0;flex:none')

# ================================================================ 1. START
OV = [('Vorbereitet', 2, '60 €'), ('Übergeben', 4, '150 €'), ('Online', 3, '120 €'), ('Verkauft', 5, '185 €')]
CUR = 2

def steps(s2=('Sachen sammeln', '6 Sachen im Stapel')):
    return [('Fotos machen', '12 Fotos in der Mediathek', 'camera', 'Fotos', '12 Fotos'), (s2[0], s2[1], 'stack', 'Sammeln', '6 Sachen'),
            ('Börsen wählen', 'Welche Sache auf welche Börse?', 'store', 'Börsen', 'jetzt dran'),
            ('Anzeigen prüfen', 'Titel, Text und Preis je Börse', 'doccheck', 'Prüfen', 'danach'),
            ('Übergeben', 'Einstellen bei der Börse', 'send', 'Übergeben', 'zum Schluss')]

def bullet(i, size=22, bg=None):
    if i < CUR:
        return d(f'width:{size}px;height:{size}px;border-radius:{size}px;background:{TINT};display:flex;align-items:center;justify-content:center;flex:none', ic('check', round(size * .55), TFG, 2.6))
    if i == CUR:
        return d(f'width:{size}px;height:{size}px;border-radius:{size}px;background:{ACC};color:{ON};font-size:{max(9, size // 2)}px;font-weight:800;line-height:1;display:flex;align-items:center;justify-content:center;flex:none', str(i + 1))
    return d(f'width:{size}px;height:{size}px;border-radius:{size}px;background:{bg or CARD};border:1.5px solid {OFF};color:{MUTE};font-size:{max(9, size // 2)}px;font-weight:700;line-height:1;display:flex;align-items:center;justify-content:center;flex:none', str(i + 1))

FOOT = 'Zahlen und Werte aus deinen Angaben'

def ov_row4():
    cells = []
    for i, (l, n, v) in enumerate(OV):
        if i: cells.append(d(f'width:1px;align-self:stretch;background:{LINE};flex:none'))
        cells.append(col(num(n, 20), t(l, 9, MUTE, 600, 'white-space:nowrap;letter-spacing:-.1px'), t(v, 10.5, INK, 600), gap=2, st='flex:1;min-width:0;align-items:center'))
    return card(row(*cells, gap=0, al='flex-start'), hr('margin:0 6px'), t(FOOT, 9, MUTE, extra='padding:0 6px'), gap=7, pad='10px 4px')

def timeline(S):
    rows = []
    for i, (ti, sub, icn, _, _) in enumerate(S):
        line = d(f'width:2px;flex:1;background:{ACC if i < CUR else LINE};border-radius:1px;min-height:8px') if i < 4 else ''
        left = col(bullet(i), line, gap=3, st='align-items:center;width:22px;flex:none')
        kids = [row(t(ti, 12, INK, 700), chip('braucht dich', 'warn') if i == CUR else '', gap=6), t(sub, 10, MUTE)]
        if i == CUR:
            kids.append(btn('Börsen wählen', 'arrow', h=32, st='margin-top:5px', fs=11.5))
        rows.append(row(left, col(*kids, gap=2, st=f'flex:1;min-width:0;padding:2px 0 {15 if i < 4 else 0}px'), gap=9, al='stretch'))
    return card(*rows, pad='12px 10px 10px')

def start1(head_t='Dein Stapel', first=FIRST, s2=('Sachen sammeln', '6 Sachen im Stapel'), navw=None, key='Start'):
    return page(key, [title(head_t), ov_row4(), label('So geht es weiter', t('Schritt 3 von 5', 10, MUTE)), timeline(steps(s2))], first=first, navw=navw)

def stepper(S):
    cells = [col(bullet(i, 22, BG), t(x[3], 9, INK if i == CUR else MUTE, 700 if i == CUR else 500, 'white-space:nowrap;letter-spacing:-.2px'), gap=4, st='flex:1;align-items:center;min-width:0')
             for i, x in enumerate(S)]
    return d('position:relative;flex:none', d(f'position:absolute;left:23px;right:23px;top:10px;height:2px;background:{LINE}'),
             d(f'position:absolute;left:23px;width:95px;top:10px;height:2px;background:{ACC}'), row(*cells, gap=0, al='flex-start', st='position:relative'))

def start2():
    S = steps()
    side = col(*[row(t(l, 10, MUTE), sp(), num(f'{n} · {v}', 10.5, INK, 600)) for l, n, v in OV[:3][::-1]], gap=5, st='width:112px;flex:none')
    hero = card(row(col(t('Verkauft', 10, MUTE, 700), num('185 €', 26), t('5 Sachen', 9.5, MUTE), gap=3), sp(), side, gap=6, al='flex-end'), hr(), t(FOOT, 9, MUTE), gap=8)
    nxt = card(row(t('Schritt 3 von 5', 9.5, TFG, 700), sp(), chip('braucht dich', 'warn')), t('Börsen wählen', 15, INK, 800),
               t('6 Sachen warten. Alle auf alle Börsen oder jede Sache einzeln.', 10.5, MUTE), btn('Börsen wählen', 'arrow', h=36, st='margin-top:3px'), gap=5, bd=ACC, pad='11px')
    after = card(*[row(bullet(i, 18), col(t(S[i][0], 11, INK, 600), t(S[i][1], 9.5, MUTE), gap=1), gap=8) for i in (3, 4)], gap=8)
    return page('Start', [title('Dein Stapel'), hero, label('Dein Ablauf'), stepper(S), nxt, label('Danach'), after])

def start3():
    S = steps()
    rows = [row(t(l, 10, INK, 500, 'width:62px;flex:none'), bar(n / 5, ACC, 8, st='flex:1'), num(f'{n} · {v}', 10.5, INK, 600, 'width:58px;text-align:right;flex:none'), gap=6) for l, n, v in OV]
    ov = card(*rows, hr(), t(FOOT, 9, MUTE), gap=8)
    tiles = []
    for i, x in enumerate(S):
        a = i == CUR
        tiles.append(card(row(bullet(i, 18), sp(), ic(x[2], 14, ACC if a else MUTE, 1.5)), t(x[0], 11, INK, 700), chip('braucht dich', 'warn', st='align-self:flex-start') if a else t(x[4], 9.5, MUTE), gap=3,
                          pad='8px', bd=ACC if a else LINE, st='flex:1;min-width:0' if i < 4 else 'flex:1;min-width:0'))
    last = card(row(bullet(4, 18), col(t(S[4][0], 11, INK, 700), t(S[4][1], 9.5, MUTE), gap=1, st='flex:1;min-width:0'), ic('send', 14, MUTE, 1.5), gap=8), pad='8px')
    grid = col(row(tiles[0], ic('chev', 10, MUTE), tiles[1], gap=3), row(tiles[2], ic('chev', 10, MUTE), tiles[3], gap=3), last, gap=6)
    return page('Start', [title('Dein Stapel'), ov, label('Dein Ablauf in 5 Schritten'), grid, btn('Weiter: Börsen wählen', 'arrow')])

def start4():
    S = steps()
    tl = lambda l, n, v: card(t(l, 10, MUTE, 600), row(num(n, 22), sp(), t(v, 11, INK, 600), al='baseline'), gap=4, pad='9px 10px', st='flex:1;min-width:0')
    tiles = col(row(tl(*OV[0]), tl(*OV[1]), gap=6), row(tl(*OV[2]), tl(*OV[3]), gap=6), gap=6)
    rows = []
    for i, x in enumerate(S):
        a = i == CUR
        mark = box(True, 18) if i < CUR else d(f'width:18px;height:18px;border-radius:6px;border:1.5px solid {ACC if a else OFF};flex:none')
        r_ = row(mark, col(t(x[0], 11.5, INK, 700 if a else 600), t(x[1], 9.5, MUTE), gap=1, st='flex:1;min-width:0'),
                 chip('braucht dich', 'warn') if a else ic('chev', 11, MUTE), gap=9, st=f'padding:7px 8px;border-radius:9px;{"background:" + TINT if a else ""}')
        rows.append(r_)
    return page('Start', [title('Dein Stapel'), tiles, t(FOOT, 9, MUTE, extra='padding:0 2px'), label('Deine Abhakliste', t('2 von 5 erledigt', 10, MUTE)), card(*rows, pad='4px', gap=1)])

def start5():
    S = steps()
    hd_ = row(t('Stand', 9, MUTE, 700, 'flex:1'), t('Anzahl', 9, MUTE, 700, 'width:50px;text-align:right'), t('Wert', 9, MUTE, 700, 'width:56px;text-align:right'))
    rows = []
    for l, n, v in OV:
        rows += [hr(), row(t(l, 11, INK, 500, 'flex:1'), num(n, 12, INK, 700, 'width:50px;text-align:right'), num(v, 12, INK, 700, 'width:56px;text-align:right'))]
    ov = card(hd_, *rows, hr(), t(FOOT, 9, MUTE), gap=6)
    segs = row(*[d(f'flex:1;height:5px;border-radius:3px;background:{ACC if i < CUR else (TFG if i == CUR else SEC)};' + ('opacity:.55' if i == CUR else '')) for i in range(5)], gap=3)
    nxt = card(row(t('Schritt 3 von 5', 9.5, TFG, 700), sp(), chip('braucht dich', 'warn')), segs, t('Börsen wählen', 16, INK, 800, 'margin-top:2px'),
               t('Für 6 Sachen: alle auf alle Börsen oder jede Sache einzeln.', 10.5, MUTE), btn('Börsen wählen', 'arrow', h=36, st='margin-top:3px'), gap=6, bd=ACC, pad='11px')
    info = card(row(ic('check', 12, TFG, 2.4), t('Erledigt: Fotos machen, Sachen sammeln', 10, MUTE), gap=6),
                row(ic('arrow', 12, MUTE, 1.8), t('Danach: Anzeigen prüfen, dann übergeben', 10, MUTE), gap=6), gap=7)
    return page('Start', [title('Dein Stapel'), ov, label('Dein nächster Schritt'), nxt, info])

SEQ = ['#5546A8', '#7E6FE0', '#A898FF', '#E1DBFF']

def start6():
    segs = row(*[d(f'flex:{n};height:12px;background:{c};border-radius:3px') for (l, n, v), c in zip(OV, SEQ)], gap=2)
    leg = lambda i: row(d(f'width:8px;height:8px;border-radius:2px;background:{SEQ[i]};flex:none;margin-top:2px'), col(t(OV[i][0], 9.5, MUTE, 500), num(f'{OV[i][1]} · {OV[i][2]}', 11, INK, 700), gap=1), gap=6, al='flex-start', st='flex:1;min-width:0')
    ov = card(row(t('14 Anzeigen', 12, INK, 700), sp(), t('nach Stand', 9.5, MUTE)), segs, row(leg(0), leg(1), gap=10), row(leg(2), leg(3), gap=10), hr(), t(FOOT, 9, MUTE), gap=7)
    P = [('12', 'Fotos gemacht', 'liegen in der Mediathek'), ('6', 'Sachen gesammelt', 'warten im Stapel'), ('0 / 6', 'Börsen gewählt', 'jetzt dran'),
         ('0', 'Anzeigen geprüft', 'kommt danach'), ('0', 'neu übergeben', 'zum Schluss')]
    rows = []
    for i, (n, a_, b_) in enumerate(P):
        a = i == CUR
        if i:
            rows.append(row(d('width:46px;display:flex;justify-content:center;flex:none', ic('chevd', 9, ACC if i <= CUR else OFF, 2.2)), hr('flex:1'), gap=8, st='height:8px'))
        rows.append(row(num(n, 15, ACC if i <= CUR else MUTE, 800, 'width:46px;text-align:center;flex:none'), col(t(a_, 11.5, INK, 700 if a else 600), t(b_, 9.5, WARN if a else MUTE, 700 if a else 400), gap=1, st='flex:1;min-width:0'),
                        ic('chev', 11, ACC if a else MUTE, 2.0 if a else 1.6), gap=8, st=f'padding:4px 8px 4px 0;border-radius:9px;{"background:" + TINT if a else ""}'))
    return page('Start', [title('Dein Stapel'), ov, label('Dein Ablauf mit Zahlen'), card(*rows, pad='6px', gap=0), btn('Börsen wählen', 'arrow', h=36)])

add('Start', 1, 'Zahlenreihe mit Schrittliste', 'Oben vier Zahlen nebeneinander mit dem Wert darunter, darunter die fünf Schritte von oben nach unten. Der Schritt, der gerade dran ist, hat den Knopf. Sehr klar, braucht aber etwas Höhe.', start1())
add('Start', 2, 'Große Summe mit Band', 'Oben groß, was schon verkauft ist, daneben die anderen Stände. Der Ablauf ist ein Band mit fünf Punkten, darunter steht groß der nächste Schritt. Wirkt aufgeräumt, die späteren Schritte sind aber nur kurz erklärt.', start2())
add('Start', 3, 'Abhakliste mit Kacheln', 'Vier Kacheln für die Zahlen, darunter eine Liste zum Abhaken. Erledigtes hat einen Haken, der aktuelle Schritt ist hervorgehoben. Vertraut wie eine Einkaufsliste, aber ohne großen Knopf.', start4())
add('Start', 4, 'Tabelle und nächster Schritt', 'Die Zahlen stehen als kleine Tabelle mit Anzahl und Wert. Darunter nur ein großer Kasten für den nächsten Schritt. Sehr ruhig, dafür sieht man nicht alle fünf Schritte einzeln.', start5())
add('Start', 5, 'Balken und Schritt-Kacheln', 'Die Zahlen als vier Balken zum Vergleichen, der Ablauf als fünf Kacheln mit Pfeilen. Man sieht alles auf einmal, es ist aber die unruhigste Form.', start3())
add('Start', 6, 'Ein Streifen, Ablauf mit Zahlen', 'Ein einziger Streifen zeigt, wie sich alle Anzeigen verteilen. Im Ablauf steht bei jedem Schritt eine Zahl. Zeigt am meisten, verlangt aber auch am meisten Lesen.', start6())

# ================================================================ 2. NAME
NAMES = [
    (1, 'Meine Sachen', 'Meine Sachen', ('Meine Sachen', 'shirt'), ('Sachen sammeln', '6 Sachen gesammelt'), None,
     'Jeder versteht es sofort, und es passt zum Schritt „Sachen sammeln“. Schlicht, aber eben auch kein besonderes Wort.'),
    (2, 'Verkaufsliste', 'Deine Verkaufsliste', ('Verkaufsliste', 'list'), ('Auf die Liste setzen', '6 Sachen auf der Verkaufsliste'), (64, 37, 58, 57, 44),
     'Sagt genau, worum es geht: eine Liste von Sachen, die verkauft werden sollen. Klingt etwas trocken, und das Wort ist für den Reiter unten fast zu lang.'),
    (3, 'Kiste', 'Deine Kiste', ('Kiste', 'box'), ('In die Kiste legen', '6 Sachen in der Kiste'), None,
     'Passt zu Ihrem Bild vom Behälter: Sachen kommen in die Kiste und gehen von dort zu den Börsen. Kurz und freundlich, klingt aber ein wenig nach Keller.'),
    (4, 'Übersicht', 'Übersicht', ('Übersicht', 'grid'), ('Sachen sammeln', '6 Sachen gesammelt'), None,
     'Passt, weil der Bildschirm jetzt vor allem Zahlen und Ablauf zeigt. Neutral und richtig, sagt aber nichts über das Verkaufen.'),
    (5, 'Regal', 'Dein Regal', ('Regal', 'shelf'), ('Ins Regal stellen', '6 Sachen im Regal'), None,
     'Erinnert an einen kleinen Laden, in dem die Sachen bereitstehen. Hübsches Bild, aber verkaufte Sachen stehen ja nicht mehr im Regal.'),
    (6, 'Lager', 'Dein Lager', ('Lager', 'hall'), ('Ins Lager legen', '6 Sachen im Lager'), None,
     'Klar und kurz. Klingt aber nach Händler und Gewerbe und passt deshalb schlecht zu Privatleuten, die ein paar Sachen loswerden wollen.'),
]
for r_, n_, h_, f_, s2_, w_, de_ in NAMES:
    add('Name', r_, f'Name „{n_}“', de_, start1(h_, f_, s2_, w_, key='Name'))

# ================================================================ 3. ZUORDNUNG
ART = [('Federmäppchen', 'pencil', '15 €'), ('Winterjacke', 'jacket', '45 €'), ('Lego-Set', 'brick', '60 €'), ('Kaffeemühle', 'mill', '35 €'), ('Wanderschuhe', 'shoe', '40 €'), ('Tischlampe', 'lamp', '25 €')]
BO = ['Kleinanzeigen', 'Vinted', 'eBay', 'willhaben']
SEL = [[1, 1, 1, 1], [1, 1, 0, 1], [1, 0, 1, 1], [1, 0, 1, 1], [1, 1, 1, 0], [1, 0, 0, 1]]
BSUM = [sum(r[i] for r in SEL) for i in range(4)]
ZH = lambda: head_sub('Börsen wählen', 'Stapel')
ZBTN = lambda: col(btn('Anzeigen erstellen', 'spark', h=40, fs=12.5), t('18 Anzeigen für 6 Sachen. Du prüfst jede, bevor etwas rausgeht.', 9.5, MUTE, extra='text-align:center'), gap=5, st='flex:none')

def zu1():
    vh = lambda x: d('width:30px;height:78px;display:flex;align-items:flex-end;justify-content:center;flex:none',
                     d(f'writing-mode:vertical-rl;transform:rotate(180deg);font-size:10px;font-weight:600;color:{INK};white-space:nowrap;line-height:1.2', x))
    hd_ = row(t('6 Sachen', 10, MUTE, 600, 'flex:1;align-self:flex-end'), *[vh(b) for b in BO], gap=0)
    rows = [hd_]
    for (n, icn, p), sel in zip(ART, SEL):
        rows += [hr(), row(t(n, 11, INK, 500, 'flex:1;min-width:0'), *[d('width:30px;display:flex;justify-content:center;flex:none', box(bool(v))) for v in sel], gap=0, st='height:31px')]
    rows += [hr(), row(t('Anzeigen', 10, MUTE, 600, 'flex:1'), *[num(v, 11, MUTE, 700, 'width:30px;text-align:center;flex:none') for v in BSUM], gap=0, st='height:20px')]
    return page('Zuordnung', [seg(['Alle auf alle Börsen', 'Einzeln wählen'], 1, h=32, fs=11), card(*rows, pad='4px 8px 6px 12px', gap=0),
                              t('Tippe auf ein Kästchen, um eine Sache bei einer Börse an- oder abzuwählen.', 9.5, MUTE, extra='padding:0 2px'), sp(), ZBTN()], hd=ZH())

def bchip(x, on):
    if on:
        return d(f'font-size:9px;font-weight:700;line-height:1.2;padding:4px 5px;border-radius:7px;background:{TINT};border:1px solid {ACC};color:{INK};white-space:nowrap;flex:none', x)
    return d(f'font-size:9px;font-weight:500;line-height:1.2;padding:4px 5px;border-radius:7px;border:1px dashed {OFF};color:{MUTE};white-space:nowrap;flex:none', x)

def zu2():
    rows = []
    for i, ((n, icn, p), sel) in enumerate(zip(ART, SEL)):
        if i: rows.append(hr())
        rows.append(col(row(t(n, 11.5, INK, 700), sp(), t(f'{sum(sel)} von 4', 9.5, MUTE)), row(*[bchip(b, v) for b, v in zip(BO, sel)], gap=4), gap=4, st='padding:7px 0'))
    top = card(row(col(t('Alle Sachen auf alle Börsen', 11, INK, 600), t('Aus: Du wählst je Sache.', 9.5, MUTE), gap=1, st='flex:1;min-width:0'), switch(False), gap=8), pad='8px 10px')
    return page('Zuordnung', [top, card(*rows, pad='1px 8px', gap=0), sp(), ZBTN()], hd=ZH(), gap=7)

def zu3():
    r1 = []
    for i, b in enumerate(BO):
        if i: r1.append(hr())
        r1.append(row(t(b, 11.5, INK, 600, 'flex:1'), t('alle 6' if BSUM[i] == 6 else f'{BSUM[i]} von 6', 9.5, MUTE), switch(True), gap=8, st='height:30px'))
    EX = [('Winterjacke', 'nicht bei eBay'), ('Lego-Set', 'nicht bei Vinted'), ('Kaffeemühle', 'nicht bei Vinted'), ('Wanderschuhe', 'nicht bei willhaben'), ('Tischlampe', 'nur Kleinanzeigen und willhaben')]
    r2 = []
    for i, (a_, b_) in enumerate(EX):
        if i: r2.append(hr())
        r2.append(row(col(t(a_, 11, INK, 600), t(b_, 9.5, MUTE), gap=1, st='flex:1;min-width:0'), ic('x', 11, MUTE, 2), gap=8, st='padding:4px 0'))
    r2 += [hr(), row(ic('plus', 12, ACC, 2.2), t('Ausnahme hinzufügen', 11, ACC, 600), gap=6, st='height:28px')]
    return page('Zuordnung', [label('1. Diese Börsen für alle Sachen'), card(*r1, pad='2px 10px', gap=0), label('2. Ausnahmen', t('5 Sachen', 10, MUTE)), card(*r2, pad='2px 10px', gap=0), sp(), ZBTN()], hd=ZH(), gap=6)

def zu4():
    TX = ['Alle 6 Sachen', 'Federmäppchen, Winterjacke, Wanderschuhe', 'Federmäppchen, Lego-Set, Kaffeemühle, Wanderschuhe', 'Alle außer Wanderschuhe']
    cards = []
    for bi, b in enumerate(BO):
        dots = row(*[d(f'width:9px;height:9px;border-radius:3px;flex:none;' + (f'background:{ACC}' if SEL[ai][bi] else f'border:1.5px solid {OFF}')) for ai in range(6)], gap=3)
        cards.append(card(row(t(b, 12, INK, 700), sp(), t(f'{BSUM[bi]} von 6', 10, MUTE, 600)), row(dots, sp(), row(t('Ändern', 10.5, ACC, 700), ic('chev', 10, ACC, 2.2), gap=2)), t(TX[bi], 9.5, MUTE), gap=5, pad='9px 10px'))
    return page('Zuordnung', [btn2('Alle Sachen auf alle Börsen', 'check', h=32), *cards, sp(), ZBTN()], hd=ZH(), gap=7)

add('Zuordnung', 1, 'Umschalter und Tafel', 'Oben wählen Sie „Alle auf alle Börsen“ oder „Einzeln wählen“. Beim Einzeln-Wählen erscheint eine Tafel: links die Sachen, oben die Börsen, in jedem Feld ein Haken. Zeigt alles auf einen Blick, die Börsen-Namen stehen dafür hochkant.', zu1())
add('Zuordnung', 2, 'Vier Knöpfe je Sache', 'Unter jeder Sache stehen die vier Börsen als kleine Knöpfe, gewählte sind hell umrandet. Die Namen sind gut lesbar, die Liste wird bei vielen Sachen aber lang.', zu2())
add('Zuordnung', 3, 'Für alle, mit Ausnahmen', 'Zuerst schalten Sie die Börsen für alle Sachen ein, darunter stehen nur die Ausnahmen. Am schnellsten, wenn fast alles überall hin soll, bei vielen Ausnahmen aber unübersichtlich.', zu3())
add('Zuordnung', 4, 'Eine Karte je Börse', 'Für jede Börse eine Karte mit den Sachen, die dort hin sollen. Passt gut zum nächsten Schritt, in dem die Anzeigen je Börse entstehen. Um eine einzelne Sache zu ändern, braucht es aber einen Schritt mehr.', zu4())

# ================================================================ 4. ANZEIGE
TIT = 'Winterjacke Damen, Größe 38, dunkelblau'
DES = 'Warme Winterjacke in Dunkelblau, Größe 38. Zwei Winter getragen, keine Flecken, Reißverschluss läuft leicht.'
KAT = 'Mode › Damen › Jacken und Mäntel'
VER = 'Versand mit DHL oder Abholung'
ORI = 'Grobe Orientierung: 35 bis 55 €.'
ORI2 = 'Den Preis legst du fest.'
AH = lambda: head_sub('Anzeige prüfen', 'Zurück', t('4 von 18', 9.5, MUTE))
ART_A = lambda right='': row(thumb('jacket', 30), col(t('Winterjacke', 12, INK, 700), t('4 Fotos · 3 Börsen', 9.5, MUTE), gap=1), sp(), right, gap=8, st='flex:none')

FOTOS = lambda n=4, sz=30: row(*[thumb('jacket', sz, 7, BG if False else SEC) for _ in range(n)], gap=5, st='padding-top:1px')

def fld(lab, val, pen=True, extra='', vs=11, vw=500, pad='7px 0'):
    return row(col(t(lab, 9, MUTE, 600), t(val, vs, INK, vw) if val else '', extra, gap=2, st='flex:1;min-width:0'), ic('pencil', 12, ACC) if pen else '', gap=8, al='flex-start', st=f'padding:{pad}')

def an1():
    tabs = row(*[d(f'padding:6px 1px 7px;font-size:11.5px;line-height:1.2;font-weight:{700 if i == 0 else 500};color:{INK if i == 0 else MUTE};border-bottom:2px solid {ACC if i == 0 else "transparent"};margin-bottom:-1px', x)
                 for i, x in enumerate(['Kleinanzeigen', 'Vinted', 'willhaben'])], gap=16, st=f'border-bottom:1px solid {LINE};flex:none')
    price = row(num('45 €', 17), t('VB', 10.5, MUTE, 600), sp(), chip('Empfohlener Preis', 'tint', 'spark'), gap=5, al='center')
    form = card(fld('Fotos', '', extra=FOTOS()), hr(), fld('Titel', TIT), hr(), fld('Beschreibung', DES, vs=10.5), hr(), fld('Preis', '', extra=price + t('Nur ein Vorschlag. Du entscheidest.', 9.5, MUTE)), hr(),
                row(fld('Zustand', 'Sehr gut', pen=False), d(f'width:1px;align-self:stretch;background:{LINE}'), fld('Versand', 'DHL oder Abholung', pen=False), gap=10, al='stretch', st='flex:none'), hr(),
                fld('Kategorie', KAT), pad='2px 10px', gap=0)
    return page('Anzeige', [ART_A(chip('Vorschlag', 'tint')), tabs, form, sp(), col(btn('Anzeige bestätigen', 'check', h=40, fs=12.5), t('Danach: Vinted. Übergeben wird erst am Schluss.', 9.5, MUTE, extra='text-align:center'), gap=5, st='flex:none')], hd=AH(), active=1)

def an2():
    dots = row(*[d(f'width:{14 if i == 0 else 6}px;height:6px;border-radius:3px;background:{ACC if i == 0 else OFF}') for i in range(3)], gap=4)
    sw = row(ic('chevl', 12, MUTE, 2), col(t('Kleinanzeigen', 13, INK, 800, 'text-align:center'), dots, gap=4, st='align-items:center;flex:1'), ic('chev', 12, ACC, 2.2), st='flex:none')
    photo = d(f'height:78px;border-radius:9px;background:{SEC};display:flex;align-items:center;justify-content:center;position:relative;flex:none', ic('jacket', 34, MUTE, 1.2),
              d(f'position:absolute;right:6px;bottom:6px;background:{BG};color:{INK};font-size:9px;font-weight:600;line-height:1.2;padding:2px 6px;border-radius:8px', '1 von 4'))
    pr = card(row(ic('tag', 13, WARN, 1.9), t('Preis fehlt noch', 11.5, WARN, 700), sp(), chip('braucht dich', 'warn'), gap=5), t(ORI + ' ' + ORI2, 9.5, MUTE),
              btn2('Preis eintragen', 'pencil', h=30), gap=5, pad='8px', bg=BG, bd=WARN, r=10)
    fact = lambda a_, b_: row(t(a_, 9.5, MUTE, 600, 'width:54px;flex:none'), t(b_, 10.5, INK, 500, 'flex:1;min-width:0'), ic('pencil', 11, ACC), gap=6, al='flex-start')
    prev = card(photo, row(t(TIT, 12.5, INK, 700, 'flex:1;min-width:0'), ic('pencil', 12, ACC), gap=8, al='flex-start'), pr, fact('Zustand', 'Sehr gut'), fact('Kategorie', KAT), fact('Versand', VER),
                hr(), row(t(DES, 10, MUTE, extra='flex:1;min-width:0'), ic('pencil', 11, ACC), gap=6, al='flex-start'), gap=7, pad='9px')
    return page('Anzeige', [sw, prev, sp(), col(btn('Passt so, bestätigen', 'check', h=38), t('Zur nächsten Börse nach links wischen', 9.5, MUTE, extra='text-align:center'), gap=5, st='flex:none')], hd=AH(), active=1, gap=7)

def an3():
    tile = lambda lab, val, st='', extra='', vs=11: card(row(t(lab, 9, MUTE, 600), sp(), ic('pencil', 11, ACC)), t(val, vs, INK, 500) if val else '', extra, gap=3, pad='8px 9px', st=st)
    price = row(col(row(num('45 €', 18), t('VB', 10.5, MUTE, 600), gap=4, al='baseline'), chip('dein Preis', 'mute'), gap=4, st='align-items:flex-start;flex:none'),
                d(f'width:1px;align-self:stretch;background:{LINE}'), col(t('Grobe Orientierung:<br>35 bis 55 €', 9.5, MUTE), t(ORI2, 9.5, INK, 600), gap=2, st='flex:1;min-width:0'), gap=10)
    return page('Anzeige', [ART_A(chip('Kleinanzeigen', 'tint')), tile('Fotos', '', extra=FOTOS()), tile('Titel', TIT, vs=11.5), tile('Beschreibung', DES, vs=10.5), tile('Preis', '', extra=price),
                            row(tile('Zustand', 'Sehr gut', 'flex:1;min-width:0'), tile('Versand', 'DHL oder Abholung', 'flex:1.5;min-width:0'), gap=6, al='stretch', st='flex:none'), tile('Kategorie', KAT), sp(),
                            col(seg(['Kleinanzeigen', 'Vinted', 'willhaben'], 0, h=30), btn('Für Kleinanzeigen bestätigen', 'check', h=38), gap=7, st='flex:none')], hd=AH(), active=1, gap=6)

def an4():
    common = card(row(t('Gilt für alle 3 Börsen', 11, INK, 700), sp(), row(ic('pencil', 11, ACC), t('Ändern', 10.5, ACC, 700), gap=3)), hr(),
                  col(t('Titel', 9, MUTE, 600), t(TIT, 11, INK, 500), gap=2), col(t('Beschreibung', 9, MUTE, 600), t(DES, 10.5, INK), gap=2),
                  row(t('Zustand', 9, MUTE, 600), t('Sehr gut', 11, INK, 500), gap=8, al='baseline'), gap=6)
    kv = lambda a_, b_: row(t(a_, 9.5, MUTE, 600, 'width:54px;flex:none'), b_, ic('pencil', 11, ACC), gap=6)
    op = card(row(t('Kleinanzeigen', 12, INK, 700), sp(), ic('chevu', 12, MUTE, 2)), hr(),
              kv('Preis', col(row(num('45 €', 14), t('VB', 10, MUTE, 600), gap=5, al='baseline'), chip('Empfohlener Preis', 'tint', 'spark', st='align-self:flex-start'), gap=3, st='flex:1;min-width:0')),
              kv('Kategorie', t(KAT, 10.5, INK, 500, 'flex:1;min-width:0')), kv('Versand', t(VER, 10.5, INK, 500, 'flex:1;min-width:0')), gap=5, bd=ACC)
    cl = lambda b_, x: card(row(col(t(b_, 12, INK, 700), t(x, 9.5, MUTE), gap=2, st='flex:1;min-width:0'), ic('chevd', 12, MUTE, 2), gap=8), pad='8px 10px')
    return page('Anzeige', [ART_A(), common, label('Eigene Felder je Börse'), op, cl('Vinted', '40 € empfohlen · Größe 38 · Paket mittel'), cl('willhaben', '45 € empfohlen · Versand oder Abholung'), sp(),
                            btn('Alle 3 Anzeigen bestätigen', 'check', h=38)], hd=AH(), active=1, gap=6)

def an5():
    F = ['Titel', 'Beschreibung', 'Preis', 'Zustand', 'Kategorie', 'Versand']
    top = row(row(t('Kleinanzeigen', 12, INK, 700), ic('chevd', 11, ACC, 2.2), gap=4, st=f'background:{SEC};border-radius:9px;padding:6px 9px'), sp(), t('Börse 1 von 3', 9.5, MUTE), st='flex:none')
    prog = col(row(*[d(f'flex:1;height:5px;border-radius:3px;background:{ACC if i < 2 else (WARN if i == 2 else SEC)}') for i in range(6)], gap=3), t('Feld 3 von 6', 9.5, MUTE), gap=4, st='flex:none')
    inp = row(num('45', 24), num('€', 18, MUTE, 600), d(f'width:2px;height:24px;background:{ACC};border-radius:1px'), gap=5, al='center', ju='center', st=f'height:48px;border-radius:10px;border:1.5px solid {ACC};background:{BG}')
    rng = d('position:relative;height:36px;flex:none', d(f'position:absolute;left:0;right:0;top:6px;height:6px;border-radius:3px;background:{SEC}'),
            d(f'position:absolute;left:25%;width:50%;top:6px;height:6px;border-radius:3px;background:{OFF}'),
            d(f'position:absolute;left:50%;top:1px;width:4px;height:16px;margin-left:-2px;border-radius:2px;background:{ACC}'),
            d(f'position:absolute;left:25%;top:19px;font-size:9.5px;line-height:1.25;color:{MUTE};white-space:nowrap;transform:translateX(-50%)', fx('35 €')),
            d(f'position:absolute;left:75%;top:19px;font-size:9.5px;line-height:1.25;color:{MUTE};white-space:nowrap;transform:translateX(-50%)', fx('55 €')),
            d(f'position:absolute;left:50%;top:19px;font-size:9.5px;line-height:1.25;font-weight:700;color:{TFG};white-space:nowrap;transform:translateX(-50%)', 'dein Preis'))
    big = card(row(t('Preis', 15, INK, 800), sp(), chip('braucht dich', 'warn')), inp, seg(['VB', 'Festpreis'], 0, h=28), hr(), t('Grobe Orientierung', 10, MUTE, 700), rng,
               t('Nur ein grober Rahmen. ' + ORI2, 9.5, MUTE), gap=8, pad='11px', bd=ACC)
    mini = lambda i, v: row(box(True, 16) if i < 2 else d(f'width:16px;height:16px;border-radius:5px;border:1.5px solid {OFF};flex:none'), t(F[i], 10.5, INK, 600, 'width:74px;flex:none'), t(v, 10, MUTE, extra='flex:1;min-width:0'), gap=7, st='height:22px')
    rest = card(mini(0, 'Winterjacke Damen'), mini(1, '3 Sätze'), hr(), mini(3, 'Sehr gut'), mini(4, 'Jacken und Mäntel'), mini(5, 'DHL oder Abholung'), gap=2, pad='6px 10px')
    return page('Anzeige', [ART_A(), top, prog, big, rest, sp(), row(btn2('Zurück', 'chevl', h=38, st='width:84px'), btn('Weiter: Zustand', 'arrow', h=38, st='flex:1'), gap=7, st='flex:none')], hd=AH(), active=1, gap=7)

P_ORI = ' Preis nach heutiger Regel: nur „Grobe Orientierung“, den Preis legt der Nutzer selbst fest.'
add('Anzeige', 1, 'Reiter und Formular', 'Oben die Börsen als Reiter, darunter die Felder wie im Formular der Börse, jedes mit Stift zum Ändern. Der Preis steht als „Empfohlener Preis“ da. Das wäre neu, denn heute nennt die App bewusst keinen festen Preis, das müssten Sie entscheiden.', an1())
add('Anzeige', 2, 'Vorschau zum Wischen', 'Die Anzeige sieht aus wie später bei der Börse, zur nächsten Börse wischt man. Man sieht das Ergebnis, es wirkt aber weniger wie ein Formular.' + P_ORI, an2())
add('Anzeige', 3, 'Kacheln, Wechsel unten', 'Jedes Feld ist eine eigene Kachel, die Börse wechselt man unten beim Daumen. Gut zu treffen, braucht aber mehr Platz.' + P_ORI, an3())
add('Anzeige', 4, 'Gemeinsames und Börsen-Felder', 'Oben steht, was für alle Börsen gleich ist, darunter klappt jede Börse mit ihren eigenen Feldern auf. Texte ändert man nur einmal, es sieht aber nicht mehr eins zu eins wie das Formular der Börse aus. Der Preis steht als „Empfohlener Preis“ da, das wäre neu und müssten Sie entscheiden.', an4())
add('Anzeige', 5, 'Feld für Feld', 'Die App führt durch ein Feld nach dem anderen, hier gerade der Preis. Nichts wird übersehen, es dauert aber länger.' + P_ORI, an5())

# ================================================================ 5. NACHHER
NH = lambda: head_sub('Federmäppchen', 'Stapel')
# Börse, Stand, Herkunft, Knopf, Art des Knopfs
NB = [('eBay', 'Online', 'laut eBay', 'Bei eBay aktualisieren', 'refresh', 3), ('Kleinanzeigen', 'Online', 'von dir bestätigt', 'Änderung übernehmen', 'open', 3),
      ('willhaben', 'Übergeben', 'An willhaben übergeben', 'Änderung übernehmen', 'open', 2), ('Vinted', 'Vorbereitet', 'noch nicht übergeben', 'Übergeben', 'send', 1)]
HINT = '„Änderung übernehmen“ öffnet die Börse und hält den neuen Preis zum Einfügen bereit.'
CHG = lambda: row(ic('pencil', 13, TFG), t('Geändert: Preis von 15 € auf 12 €. Bei 3 Börsen steht noch der alte Preis.', 10, TFG, 500, 'flex:1;min-width:0'), gap=7, al='flex-start', st=f'background:{TINT};border-radius:10px;padding:8px 10px;flex:none')

def photos(n=3, size=40):
    return row(*[thumb('pencil', size, 8) for _ in range(n)], d(f'width:{size}px;height:{size}px;border-radius:8px;border:1.5px dashed {OFF};display:flex;align-items:center;justify-content:center;flex:none', ic('plus', 14, ACC, 2)), gap=5)

def na1():
    art = card(row(photos(3, 36), sp(), col(num('12 €', 17), t('statt 15 €', 9.5, MUTE), gap=2, st='align-items:flex-end')), row(btn2('Fotos ändern', 'photo', h=32, st='flex:1'), btn2('Anzeige ändern', 'pencil', h=32, st='flex:1'), gap=6), gap=8)
    rows = []
    for i, (b, stt, src, bt, icn, lv) in enumerate(NB):
        if i: rows.append(hr())
        state = stt
        sub = src if lv != 2 else 'von dir geöffnet'
        bb = btn(bt, icn, h=30, fs=11) if b == 'eBay' else btn2(bt, icn, h=30)
        rows.append(col(row(t(b, 12, INK, 700), sp(), t(state, 11, INK, 600)), row(t('alter Preis 15 €' if lv > 1 else 'neuer Preis ist drin', 9.5, MUTE, extra='white-space:nowrap'), sp(), t(sub, 9.5, TFG if b == 'eBay' else MUTE, 600, 'white-space:nowrap')), bb, gap=4, st='padding:8px 0'))
    return page('Nachher', [art, CHG(), card(*rows, pad='1px 10px', gap=0), t(HINT, 9.5, MUTE, extra='padding:0 2px')], hd=NH(), gap=7)

def na2():
    hd_ = row(thumb('pencil', 34), col(t('Federmäppchen', 12.5, INK, 700), t('12 € · Sehr gut · 3 Fotos', 9.5, MUTE), gap=1), gap=8, st='flex:none')
    tiles = []
    for b, stt, src, bt, icn, lv in NB:
        two = bt.replace('Änderung übernehmen', 'Änderung<br>übernehmen').replace('Bei eBay aktualisieren', 'Bei eBay<br>aktualisieren')
        bb = btn(two, None, h=34, fs=10.5) if b == 'eBay' else btn2(two, None, h=34, fs=10.5)
        tiles.append(card(t(b, 11.5, INK, 700), t(stt, 11, ACC if lv == 3 else INK, 700), t('An willhaben übergeben' if lv == 2 else src, 9.5, MUTE, extra='min-height:24px'), bb, gap=3, pad='9px', st='flex:1;min-width:0'))
    grid = col(row(tiles[0], tiles[1], gap=6, al='stretch'), row(tiles[2], tiles[3], gap=6, al='stretch'), gap=6, st='flex:none')
    sold = card(row(ic('euro', 15, ACC), col(t('Schon verkauft?', 11.5, INK, 700), t('Trag den Erlös ein. Er zählt dann bei den Einnahmen als deine Angabe.', 9.5, MUTE), gap=2, st='flex:1;min-width:0'), gap=8, al='flex-start'),
                btn2('Als verkauft eintragen', 'check', h=32), gap=8)
    return page('Nachher', [hd_, seg(['Stand', 'Fotos', 'Anzeige'], 0, h=30, fs=11), CHG(), grid, t(HINT, 9.5, MUTE, extra='padding:0 2px'), sold], hd=NH(), gap=8)

def na3():
    hd_ = col(row(thumb('pencil', 34), col(t('Preis geändert: 12 € statt 15 €', 11.5, INK, 700), t('Bei 3 Börsen steht noch der alte Preis.', 9.5, MUTE), gap=1), gap=8),
              row(btn2('Fotos ändern', 'photo', h=30, st='flex:1'), btn2('Anzeige ändern', 'pencil', h=30, st='flex:1'), gap=6), gap=7, st='flex:none')
    L = ['Vorbereitet', 'Übergeben', 'Online', 'Verkauft']
    cards = []
    for b, stt, src, bt, icn, lv in NB:
        dots = []
        for i in range(4):
            on = i < lv
            dots.append(d(f'width:12px;height:12px;border-radius:6px;flex:none;' + (f'background:{ACC}' if on else f'background:{CARD};border:1.5px solid {OFF}')))
            if i < 3: dots.append(d(f'flex:1;height:2px;background:{ACC if i < lv - 1 else LINE}'))
        labs = row(*[t(x, 9, INK if i == lv - 1 else MUTE, 700 if i == lv - 1 else 400, 'white-space:nowrap') for i, x in enumerate(L)], ju='space-between', gap=2)
        cards.append(card(row(t(b, 11.5, INK, 700), sp(), t('An willhaben übergeben' if lv == 2 else src, 9.5, TFG if b == 'eBay' else MUTE, 600)), row(*dots, gap=0, st='padding:0 18px 0 20px'), labs, gap=5, pad='8px 10px'))
    return page('Nachher', [hd_, *cards, sp(), col(btn('Bei eBay aktualisieren', 'refresh', h=36), btn2('Änderung übernehmen · 2 Börsen', 'open', h=34), t('Die beiden Börsen öffnen sich nacheinander, der neue Preis liegt zum Einfügen bereit.', 9.5, MUTE, extra='text-align:center'), gap=6, st='flex:none')],
                hd=NH(), gap=6)

def na4():
    dif = lambda a_, b_, c_, e=True: row(t(a_, 10, MUTE, 600, 'width:38px;flex:none'), t(b_, 11, INK, 600, 'flex:1;min-width:0'), row(ic('pencil', 11, ACC), t(c_, 10.5, ACC, 700), gap=3) if e else '', gap=6, st='height:24px')
    ch = card(row(photos(3, 34), sp(), t('3 Fotos', 9.5, MUTE)), hr(), dif('Preis', '15 € → 12 €', 'Ändern'), dif('Fotos', '1 neues Foto', 'Ändern'), dif('Text', 'unverändert', 'Ändern'), gap=5)
    rows = []
    for b, stt, src, bt, icn, lv in NB:
        st_txt = {3: f'{stt}, {src}', 2: 'An willhaben übergeben', 1: 'Vorbereitet, Änderung ist schon drin'}[lv]
        act = row(ic(icn, 12, ACC, 2), t(bt, 11, ACC, 700), gap=5) if lv > 1 else row(ic('check', 12, MUTE, 2.2), t('Nichts zu tun', 11, MUTE, 600), gap=5)
        rows.append(card(row(col(row(t(b, 12, INK, 700), chip('laut eBay', 'tint') if b == 'eBay' else '', gap=6), t(st_txt, 9.5, MUTE), act, gap=3, st='flex:1;min-width:0'), ic('chev', 12, ACC if lv > 1 else OFF, 2), gap=8), pad='8px 10px',
                         bd=ACC if b == 'eBay' else LINE))
    return page('Nachher', [label('Was du geändert hast', chip('2 Änderungen', 'tint')), ch, label('Wo soll es ankommen?'), *rows, t(HINT, 9.5, MUTE, extra='padding:0 2px')], hd=NH(), gap=6)

add('Nachher', 1, 'Liste mit Knopf je Börse', 'Oben Fotos und Anzeige ändern, darunter jede Börse mit ihrem Stand, der Herkunft der Angabe und einem eigenen Knopf. Man sieht sofort, wo noch der alte Preis steht. Die Liste ist recht lang.', na1())
add('Nachher', 2, 'Erst die Änderung, dann wohin', 'Oben steht, was Sie geändert haben, darunter jede Börse als antippbare Zeile mit dem passenden Schritt. Der Gedankengang ist sehr klar, die Stände fallen aber weniger ins Auge.', na4())
add('Nachher', 3, 'Weg mit vier Punkten', 'Jede Börse zeigt einen kleinen Weg von vorbereitet bis verkauft. Unten zwei Knöpfe: einer für eBay, einer für die Börsen von Hand. Schön anschaulich, aber man ändert nicht mehr jede Börse einzeln.', na3())
add('Nachher', 4, 'Vier Kacheln mit Reitern', 'Stand, Fotos und Anzeige sind drei Reiter, die Börsen stehen als vier Kacheln nebeneinander. Kompakt, aber Fotos und Anzeige sind hinter einem Reiter versteckt.', na2())

# ================================================================ 6. EINNAHMEN
SRC_ME, SRC_EB = 'deine Angaben', 'laut eBay'
EB = [('Kleinanzeigen', 95, SRC_ME), ('eBay', 60, SRC_EB), ('Vinted', 30, SRC_ME), ('willhaben', 0, SRC_ME)]
src = lambda x: chip(x, 'tint' if x == SRC_EB else 'mute')

def legend():
    return card(row(chip(SRC_ME, 'mute'), t('von dir eingetragen', 9.5, MUTE), gap=7), row(chip(SRC_EB, 'tint'), t('von eBay gemeldet', 9.5, MUTE), gap=7), gap=5, pad='8px 10px', st='flex:none')

def per_boerse(compact=False):
    rows = []
    for b, v, sr in EB:
        rows.append(row(col(t(b, 10.5, INK, 600), t(sr, 9, TFG if sr == SRC_EB else MUTE), gap=1, st='width:78px;flex:none'), bar(v / 95, ACC, 8, st='flex:1'), num(f'{v} €', 11.5, INK, 700, 'width:38px;text-align:right;flex:none'), gap=6))
    return card(t('Erlös je Börse', 11.5, INK, 700), *rows, gap=5 if compact else 8)

def ei1():
    P = [('Eingenommen', '5 Sachen verkauft', 185, ACC), ('Steht online', '3 Anzeigen, deine Preise', 120, '#6E5FCC'), ('Noch nicht online', '12 Sachen, deine Preise', 430, OFF)]
    segs = row(*[d(f'flex:{v};height:12px;background:{c};border-radius:3px') for _, _, v, c in P], gap=2)
    rows = [row(d(f'width:9px;height:9px;border-radius:3px;background:{c};flex:none'), col(t(a_, 11, INK, 600), t(b_, 9.5, MUTE), gap=1, st='flex:1;min-width:0'), num(f'{v} €', 14 if i == 0 else 12.5, INK, 800 if i == 0 else 700), gap=8) for i, (a_, b_, v, c) in enumerate(P)]
    pots = card(row(t('Deine Rechnung', 11.5, INK, 700), sp(), t('zusammen 735 €', 9.5, MUTE)), segs, *rows, gap=8)
    fast = row(card(row(ic('bolt', 13, ACC), t('Schnellster Verkauf', 9.5, MUTE, 600), gap=4), t('Rucksack', 11.5, INK, 700), t('nach 2 Tagen', 9.5, MUTE), gap=2, pad='8px 9px', st='flex:1.25;min-width:0'),
               card(t('Im Schnitt', 9.5, MUTE, 600), num('37 €', 15), t('je Sache', 9.5, MUTE), gap=2, pad='8px 9px', st='flex:1;min-width:0'), gap=6, al='stretch', st='flex:none')
    return page('Einnahmen', [title('Einnahmen'), pots, per_boerse(), fast, legend()], active=3)

def ei2():
    ln = lambda a_, v, b_='', big=False, c=INK: col(row(t(a_, 12 if big else 11, c, 700 if big else 500, 'white-space:nowrap'), d(f'flex:1;border-bottom:1px dotted {OFF};height:9px'), num(v, 14 if big else 12, c, 800 if big else 700), gap=5, al='center'),
                                                   t(b_, 9.5, MUTE, extra='padding-left:10px') if b_ else '', gap=2)
    sub = lambda a_, v: row(t(a_, 10, MUTE, extra='padding-left:10px'), sp(), num(v, 10.5, MUTE, 600))
    rc = card(t('Deine Rechnung', 12, INK, 800), ln('Verkauft, 5 Sachen', '185 €'), sub('davon laut eBay', '60 €'), sub('davon deine Angaben', '125 €'), hr(),
              ln('Online, 3 Anzeigen', '120 €', 'deine Preise, von dir bestätigt'), ln('Übergeben, 4 Anzeigen', '150 €', 'deine Preise, noch nicht online'), ln('Im Schrank, 8 Sachen', '280 €', 'deine Preise, noch nicht übergeben'),
              d(f'height:2px;background:{INK};flex:none'), ln('Alles zusammen', '735 €', big=True), gap=7, pad='12px')
    done = card(row(t('Schon geschafft', 11, INK, 600), sp(), num('25 %', 12, INK, 800)), bar(.252, ACC, 8), t('185 € von 735 € sind eingenommen.', 9.5, MUTE), gap=6)
    fast = card(row(ic('bolt', 14, ACC), col(t('Schnellster Verkauf: Rucksack', 11, INK, 600), t('nach 2 Tagen bei Kleinanzeigen, deine Angabe', 9.5, MUTE), gap=1, st='flex:1;min-width:0'), gap=8), pad='8px 10px')
    return page('Einnahmen', [title('Einnahmen'), rc, done, fast, legend()], active=3)

def ei3():
    M = [('Sep', 20), ('Okt', 65), ('Nov', 60), ('Dez', 40)]
    cols = [col(num(f'{v} €', 10.5, INK, 700), d(f'width:30px;height:{round(v / 65 * 80)}px;background:{ACC if m != "Dez" else TFG};border-radius:4px 4px 0 0;' + ('opacity:.6' if m == 'Dez' else '')), gap=3, st='align-items:center;flex:1;justify-content:flex-end') for m, v in M]
    chart = col(row(*cols, gap=0, al='flex-end', st='height:100px'), hr(), row(*[t(m, 9.5, MUTE, 600, 'flex:1;text-align:center') for m, _ in M], gap=0), gap=3)
    top = card(row(col(t('Eingenommen seit September', 10, MUTE, 700), num('185 €', 26), gap=3), sp(), col(t('5 Sachen', 10.5, INK, 600), t('verkauft', 9.5, MUTE), gap=1, st='align-items:flex-end'), al='flex-end'), chart,
               t('Dezember läuft noch.', 9.5, MUTE), gap=9)
    L = [('Rucksack', 'Dez · Kleinanzeigen', 40, SRC_ME), ('Brettspiele', 'Nov · eBay', 60, SRC_EB), ('Strickpullover', 'Okt · Vinted', 30, SRC_ME), ('Toaster', 'Okt · Kleinanzeigen', 35, SRC_ME)]
    rows = [t('Letzte Verkäufe', 11.5, INK, 700)]
    for a_, b_, v, sr in L:
        rows += [hr(), row(col(t(a_, 11, INK, 600), t(b_, 9.5, MUTE), gap=1, st='flex:1;min-width:0'), src(sr.replace('Angaben', 'Angabe')), num(f'{v} €', 12, INK, 700, 'width:36px;text-align:right'), gap=6)]
    return page('Einnahmen', [title('Einnahmen'), top, card(*rows, gap=6), row(t('Steht online: 120 €', 10, MUTE), sp(), t('Noch nicht online: 430 €', 10, MUTE), st='padding:0 2px;flex:none')], active=3)

def ei4():
    hero = card(row(col(t('Eingenommen', 10, MUTE, 700), num('185 €', 26), gap=3), sp(), col(src(SRC_ME + ' 125 €'), src(SRC_EB + ' 60 €'), gap=4, st='align-items:flex-end'), al='flex-end'))
    tl = lambda icn, a_, b_, c_: card(row(ic(icn, 13, ACC), t(a_, 9.5, MUTE, 600), gap=4), t(b_, 12, INK, 700), t(c_, 9.5, MUTE), gap=3, pad='9px', st='flex:1;min-width:0')
    grid = col(row(tl('bolt', 'Schnellster Verkauf', 'Rucksack', '2 Tage, deine Angabe'), tl('star', 'Bester Preis', 'Brettspiele', '60 €, laut eBay'), gap=6, al='stretch'),
               row(tl('store', 'Beste Börse', 'Kleinanzeigen', '95 € aus 3 Verkäufen'), tl('euro', 'Im Schnitt', '37 € je Sache', 'bei 5 Verkäufen'), gap=6, al='stretch'), gap=6, st='flex:none')
    slow = card(row(ic('clock', 14, ACC), col(t('Am längsten online: Tischlampe', 11, INK, 600), t('seit 21 Tagen, von dir bestätigt', 9.5, MUTE), gap=1, st='flex:1;min-width:0'), ic('chev', 11, MUTE), gap=8), pad='8px 10px')
    return page('Einnahmen', [title('Einnahmen'), hero, label('Deine Bestwerte'), grid, slow, per_boerse(True)], active=3, gap=6)

add('Einnahmen', 1, 'Drei Töpfe', 'Eine Rechnung in drei Teilen: eingenommen, steht online, noch nicht online. Darunter der Erlös je Börse mit Herkunft der Zahl und der schnellste Verkauf. Zeigt auch, was noch zu holen ist, ist aber recht voll.', ei1())
add('Einnahmen', 2, 'Rechnung wie ein Kassenzettel', 'Alle Posten stehen untereinander wie auf einem Kassenzettel, unten die Summe und wie viel davon schon geschafft ist. Sehr ehrlich und leicht zu lesen, aber ohne Bilder etwas nüchtern.', ei2())
add('Einnahmen', 3, 'Verlauf je Monat', 'Große Summe, darunter Säulen für jeden Monat und die letzten Verkäufe mit Herkunft. Man sieht, ob es bergauf geht. Am Anfang mit wenigen Verkäufen wirkt es leer.', ei3())
add('Einnahmen', 4, 'Bestwerte in Kacheln', 'Vier Kacheln mit schnellstem Verkauf, bestem Preis, bester Börse und Schnitt, dazu der Ladenhüter. Macht Spaß und spornt an, die eigentliche Rechnung tritt aber zurück.', ei4())

# ================================================================ 7. PROFIL
HAND = 'Übergabe von Hand'
HSATZ = 'Wiederwert bereitet die Anzeige vor, einstellen tust du bei der Börse.'

def prow(icn, lab, right='chev', color=INK, rt=''):
    r_ = dict(chev=ic('chev', 11, MUTE), on=switch(True), off=switch(False), none='')[right]
    return row(ic(icn, 14, ACC if color == INK else color, 1.6), t(lab, 11, color, 500, 'flex:1;min-width:0'), t(rt, 9.5, MUTE) if rt else '', r_, gap=8, st='height:27px')

def pcard(*rows):
    kids = []
    for i, r_ in enumerate(rows):
        if i: kids.append(hr())
        kids.append(r_)
    return card(*kids, pad='1px 10px', gap=0, st='flex:none')

plab = lambda x: t(x, 10, MUTE, 700, 'padding:1px 4px 0')

def prest():
    return [pcard(prow('sliders', 'Feste Angaben je Börse'), prow('bell', 'An Ladenhüter erinnern', 'off')),
            plab('Abo'), pcard(prow('seal', 'Premium ist aktiv', 'none'), prow('refresh', 'Käufe wiederherstellen'), prow('card', 'Abo verwalten')),
            plab('Datenschutz'), pcard(prow('undo', 'Zustimmung zurücknehmen'), prow('trash', 'Alle Daten löschen', 'none', RED)),
            plab('Hilfe und Rechtliches'), pcard(prow('help', 'Hilfe und Kontakt'), prow('globe', 'Sprache ändern', rt='Deutsch'), prow('doc', 'Rechtliches'))]

PG = 5
def ppage(*top):
    return page('Profil', [title('Profil'), *top, *prest()], active=4, gap=PG)

def pr1():
    rows = [row(t('eBay', 11.5, INK, 700), t('Nicht verbunden', 9.5, MUTE, extra='white-space:nowrap'), sp(), btn('Verbinden', None, h=24, st='padding:0 12px', fs=10.5), gap=7, st='height:30px')]
    for b in ['Kleinanzeigen', 'Vinted', 'willhaben']:
        rows += [hr(), row(t(b, 11.5, INK, 700), sp(), t(HAND, 9.5, MUTE, 600), ic('chev', 11, MUTE), gap=6, st='height:26px')]
    rows += [hr(), t(HAND + ': ' + HSATZ, 9, MUTE, extra='padding:5px 0 6px')]
    return ppage(plab('Deine Börsen'), card(*rows, pad='2px 10px 0', gap=0, st='flex:none'))

def pr2():
    def tile(b, conn=None):
        if conn is None:
            stt = t(HAND, 9.5, MUTE, 600, 'white-space:nowrap')
        else:
            stt = row(ic('check', 11, TFG, 2.6), t('Verbunden', 9.5, TFG, 700), gap=4)
        return card(t(b, 11.5, INK, 700), stt, gap=4, pad='8px 9px', st='flex:1;min-width:0', bd=ACC if conn else LINE)
    grid = col(row(tile('Kleinanzeigen'), tile('Vinted'), gap=6), row(tile('eBay', True), tile('willhaben'), gap=6), gap=6, st='flex:none')
    return ppage(plab('Deine Börsen'), grid, t(HAND + ': ' + HSATZ + ' Verbunden ist nur eBay.', 9, MUTE, extra='padding:0 4px'))

def pr3():
    L = [('Kleinanzeigen', 'von Hand', True), ('Vinted', 'von Hand', True), ('eBay', 'Verbunden', True), ('willhaben', 'von Hand', True), ('Ricardo', 'von Hand', False)]
    rows = []
    for i, (b, stt, on) in enumerate(L):
        if i: rows.append(hr())
        rows.append(row(t(b, 11.5, INK if on else MUTE, 700, 'flex:1'), t(stt, 9.5, TFG if stt == 'Verbunden' else MUTE, 700 if stt == 'Verbunden' else 500, 'white-space:nowrap'), switch(on), gap=8, st='height:26px'))
    return ppage(plab('Diese Börsen nutze ich'), card(*rows, pad='1px 10px', gap=0, st='flex:none'), t('Schalter an heißt nur: Hier will ich einstellen. Von Hand heißt: Du stellst selbst bei der Börse ein.', 9, MUTE, extra='padding:0 4px'))

def pr4():
    a = card(row(col(t('eBay', 11.5, INK, 700), t('Nicht verbunden', 9.5, MUTE), gap=1, st='flex:1;min-width:0'), btn('Verbinden', 'link', h=26, st='padding:0 11px', fs=10.5), gap=8), pad='7px 10px', st='flex:none')
    names = row(*[row(ic('check', 10, TFG, 2.6), t(b, 10.5, INK, 600), gap=3) for b in ['Kleinanzeigen', 'Vinted', 'willhaben']], gap=9, st='flex-wrap:wrap')
    b_ = card(names, t(HSATZ, 9, MUTE), row(t('Börsen ändern', 10.5, ACC, 700), ic('chev', 10, ACC, 2.2), gap=2), gap=5, pad='8px 10px', st='flex:none')
    return ppage(plab('Mit Verbindung'), a, plab(HAND), b_)

def pr5():
    ban = card(row(ic('link', 15, ACC), col(t('eBay verbinden', 12, INK, 700), t('Nur hier geht das Einstellen direkt aus Wiederwert.', 9.5, MUTE), gap=2, st='flex:1;min-width:0'), gap=8, al='flex-start'),
               btn('Mit eBay verbinden', None, h=30, fs=11), gap=7, pad='9px 10px', bd=ACC, bg=TINT, st='flex:none')
    lst = card(row(ic('handoff', 14, MUTE, 1.6), col(t(HAND, 11, INK, 600), t('Kleinanzeigen, Vinted, willhaben', 9.5, MUTE), gap=1, st='flex:1;min-width:0'), ic('chev', 11, MUTE), gap=8), pad='7px 10px', st='flex:none')
    return ppage(ban, lst)

add('Profil', 1, 'Liste, eBay zuerst', 'Die Börsen als Liste, eBay ganz oben mit dem Knopf „Verbinden“. Bei den anderen steht ehrlich „Übergabe von Hand“ mit einem kurzen Satz dazu. Klar und ehrlich, optisch aber schlicht.', pr1())
add('Profil', 2, 'Zwei Gruppen', 'Oben „Mit Verbindung“ mit eBay, darunter „Übergabe von Hand“ mit den übrigen Börsen in einer Zeile. Der Unterschied ist auf einen Blick klar, die einzelnen Börsen sind dafür kleiner.', pr4())
add('Profil', 3, 'Vier Kacheln', 'Jede Börse ist eine Kachel mit ihrem Zustand, hier ist eBay als Beispiel schon verbunden. Sieht moderner aus, der Unterschied zwischen verbunden und von Hand fällt aber weniger auf.', pr2())
add('Profil', 4, 'Hinweis für eBay oben', 'Ein auffälliger Kasten lädt zum Verbinden mit eBay ein, alle anderen Börsen stehen in einer einzigen Zeile. Spart viel Platz, die anderen Börsen wirken aber wie Nebensache.', pr5())
add('Profil', 5, 'Liste mit Schaltern', 'Jede Börse hat einen Schalter für „nutze ich“ und daneben ihren Zustand. Schnell bedient, aber ein Schalter kann fälschlich wie „verbunden“ wirken.', pr3())

# ================================================================ 8. BOERSE
BH = lambda: head_sub('Kleinanzeigen', 'Profil', chip('von Hand', 'mute'))
SATZ = 'Privatverkauf, keine Rücknahme. Tierfreier Nichtraucherhaushalt.'
BINTRO = lambda: t('Was hier steht, setzt Wiederwert in jede Anzeige für Kleinanzeigen ein.', 10, MUTE, extra='padding:0 2px')
inp = lambda x, st='': d(f'height:30px;border-radius:8px;border:1px solid {LINE};background:{BG};padding:0 9px;display:flex;align-items:center;font-size:11.5px;color:{INK};font-weight:500;{st}', x)

def bo1():
    sec = lambda n, *kids: col(t(n, 11.5, INK, 700), *kids, gap=5)
    lab = lambda x: t(x, 9.5, MUTE, 600)
    drop = row(t('DHL Paket', 11.5, INK, 500), sp(), ic('chevd', 11, ACC, 2), st=f'height:30px;border-radius:8px;border:1px solid {LINE};background:{BG};padding:0 9px')
    form = card(sec('Preis', lab('Preisart'), seg(['VB', 'Festpreis', 'Zu verschenken'], 0)), hr(),
                sec('Versand', seg(['Versand möglich', 'Nur Abholung'], 0), lab('Immer versenden mit'), drop, row(box(True, 16), t('Abholung ist auch möglich', 10.5, INK), gap=7)), hr(),
                sec('Ort', row(col(lab('Postleitzahl'), inp('12345', 'width:84px'), gap=4), col(lab('Anbieter'), seg(['Privat', 'Gewerblich'], 0, h=30), gap=4, st='flex:1'), gap=10, al='flex-end')), hr(),
                sec('Fester Satz am Ende', d(f'border-radius:8px;border:1px solid {LINE};background:{BG};padding:7px 9px;font-size:10.5px;line-height:1.3;color:{INK}', SATZ)), gap=9, pad='11px 10px')
    return page('Boerse', [BINTRO(), form, sp(), btn('Speichern', 'check', h=38)], hd=BH(), active=4, gap=7)

def bo2():
    hl = lambda x: s(x, f'background:{TINT};color:{TFG};font-weight:700;border-radius:4px;padding:1px 4px')
    prev = card(row(t('So sieht jede Anzeige aus', 10, MUTE, 700), sp(), chip('Beispiel', 'mute')), row(thumb('jacket', 44), col(t('Winterjacke, dunkelblau', 11.5, INK, 700), d('font-size:11px;line-height:1.5', s('45 € ', 'font-weight:700') + hl('VB')), gap=2, st='flex:1;min-width:0'), gap=8),
                d(f'font-size:10px;line-height:1.75;color:{MUTE}', hl('Versand möglich') + ' ' + hl('DHL Paket') + ' ' + hl('Abholung') + ' ' + hl('12345')),
                d(f'font-size:10px;line-height:1.6;color:{MUTE}', 'Warme Winterjacke in Dunkelblau … ' + hl(SATZ)), t('Hell hinterlegt: deine festen Angaben', 9, MUTE), gap=6, bd=ACC)
    r_ = lambda icn, a_, b_: row(ic(icn, 14, ACC, 1.6), t(a_, 11, INK, 500, 'width:76px;flex:none'), t(b_, 11, TFG, 600, 'flex:1;min-width:0;text-align:right'), ic('chev', 11, MUTE), gap=7, st='min-height:30px;padding:3px 0')
    rows = [r_('tag', 'Preisart', 'VB'), hr(), r_('truck', 'Versand', 'immer DHL Paket'), hr(), r_('handoff', 'Abholung', 'auch möglich'), hr(), r_('pin', 'Postleitzahl', '12345'), hr(), r_('text', 'Fester Satz', '2 Sätze')]
    return page('Boerse', [BINTRO(), prev, label('Feste Angaben ändern'), card(*rows, pad='1px 10px', gap=0), sp(), t('Für die anderen Börsen gibt es je eine eigene Seite.', 9.5, MUTE, extra='text-align:center')], hd=BH(), active=4, gap=7)

def bo3():
    chips = row(*[d(f'font-size:10px;font-weight:{700 if i == 0 else 500};line-height:1.2;padding:5px 6px;border-radius:8px;white-space:nowrap;flex:none;' + (f'background:{ACC};color:{ON}' if i == 0 else f'background:{SEC};color:{MUTE}'), b) for i, b in enumerate(BO)], gap=4, st='flex:none')
    r_ = lambda a_, b_, right='chev': row(t(a_, 11, INK, 500, 'flex:1;min-width:0'), t(b_, 11, TFG, 600) if b_ else '', dict(chev=ic('chev', 11, MUTE), on=switch(True), off=switch(False))[right], gap=7, st='height:30px')
    g = lambda *rows: pcard(*rows)
    txt = card(row(t('Fester Satz am Ende', 11, INK, 500), sp(), ic('chev', 11, MUTE)), t(SATZ, 10, MUTE), gap=3, pad='8px 10px')
    return page('Boerse', [chips, plab('Preis'), g(r_('Preisart', 'VB')), plab('Versand'), g(r_('Versand anbieten', '', 'on'), r_('Immer versenden mit', 'DHL Paket'), r_('Abholung möglich', '', 'on')),
                           plab('Ort und Anbieter'), g(r_('Postleitzahl', '12345'), r_('Anbieter', 'Privat')), plab('Text'), txt, sp(), btn2('Für alle Börsen übernehmen', 'check', h=34)], hd=BH(), active=4, gap=5)

add('Boerse', 1, 'Formular wie bei der Börse', 'Die festen Angaben stehen in derselben Reihenfolge wie im Formular von Kleinanzeigen: Preis, Versand, Ort, Text. Man erkennt es sofort wieder, die Seite ist dafür lang.', bo1())
add('Boerse', 2, 'Mit Vorschau', 'Oben eine Beispiel-Anzeige, in der die festen Angaben hell hinterlegt sind, darunter die Zeilen zum Ändern. Man sieht sofort, wo die Angaben landen. Das Ändern braucht aber je Zeile einen Tipp mehr.', bo2())
add('Boerse', 3, 'Liste mit Börsen-Wechsel', 'Oben wechselt man zwischen den Börsen, darunter stehen die Angaben als kurze Zeilen mit Schaltern. Schnell und platzsparend, sieht aber eher nach Einstellungen als nach dem Formular der Börse aus.', bo3())

# ---------------------------------------------------------------- Abschluss
def finish():
    for k in KEYS:
        OUT[k].sort(key=lambda v: v['rank'])
        assert [v['rank'] for v in OUT[k]] == list(range(1, COUNT[k] + 1)), (k, [v['rank'] for v in OUT[k]])
        for v in OUT[k]:
            assert 2 <= len(v['name'].split()) <= 5, v['name']
            h = v['html']
            assert h.startswith(f'<div style="position:relative;overflow:hidden;width:260px;height:{HS[k]}px;'), (k, v['name'])
            assert '{{' not in h and '}}' not in h and '<style' not in h and '<script' not in h and 'class=' not in h and "'" not in h and 'data:' not in h and 'http' not in h, (k, v['name'])
            for bad in ('–', '—', ' - '):
                assert bad not in v['desc'] and bad not in v['name'], (k, v['name'], bad)
                assert bad not in h, (k, v['name'], 'html', bad)
    with open(os.path.join(HERE, 'variants.json'), 'w', encoding='utf-8') as fh:
        json.dump(OUT, fh, ensure_ascii=False, indent=1)
    print({k: len(v) for k, v in OUT.items()})

finish()
