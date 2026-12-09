#!/usr/bin/env python3
# GainPlate: 7 Bildschirme x 10 Entwurfs-Varianten -> variants.json   (Aufruf: python3 -I gen.py)
import json, os, calendar, datetime

HERE = os.path.dirname(os.path.abspath(__file__))
KEYS = ['Heute', 'Kalender', 'Leiste', 'Mahlzeiten', 'Fortschritt', 'Profil', 'Gesamtbild']
OUT = {k: [] for k in KEYS}

# ---------------------------------------------------------------- Erscheinungsbild
class Th(dict):
    __getattr__ = dict.get

BASE = Th(bg='#F4F0E6', bgc='#F4F0E6', card='#FFFFFF', line='#E0D9C8', bw=1, r=14, sh='none',
          ink='#17261E', mute='#525C55', acc='#1F6B4A', acct='#1F6B4A', on='#FFFFFF', soft='#E3EEE6',
          track='#ECE7DA', cell='#DDD6C6', seg='#E6DFCF', p='#1F6B4A', c='#E9B44C', f='#A87FB8',
          lowbg='#DCE8F8', lowfg='#1D4B8F', okbg='#DCEFE3', okfg='#17573B', hibg='#A3231A', hifg='#FFFFFF',
          red='#A3231A', nav='#FFFFFF', wn=300, wt=700, br=999, cardcss=None)
X = BASE

def mk(**o):
    t_ = Th(BASE); t_.update(o)
    if 'acc' in o and 'acct' not in o: t_['acct'] = o['acc']
    if 'bg' in o and 'bgc' not in o: t_['bgc'] = o['bg']
    return t_

def use(th):
    global X
    X = th

# ---------------------------------------------------------------- Grundbausteine
def d(style='', *kids):
    return f'<div style="box-sizing:border-box;{style}">{"".join(kids)}</div>'

def s(text, style=''):
    return f'<span style="{style}">{text}</span>'

def t(text, size=11, color=None, w=400, extra=''):
    return d(f'font-size:{size}px;font-weight:{w};color:{color or X.ink};line-height:1.2;{extra}', str(text))

def num(text, size=11, color=None, w=None, extra=''):
    w = w or (X.wn if size >= 18 else 600)
    return d(f'font-size:{size}px;font-weight:{w};color:{color or X.ink};line-height:1.1;'
             f'font-variant-numeric:tabular-nums;letter-spacing:-.02em;white-space:nowrap;{extra}', str(text))

def row(*kids, gap=6, al='center', ju='flex-start', st=''):
    return d(f'display:flex;align-items:{al};justify-content:{ju};gap:{gap}px;{st}', *kids)

def col(*kids, gap=4, st=''):
    return d(f'display:flex;flex-direction:column;gap:{gap}px;{st}', *kids)

def sp():
    return d('flex:1')

def hr(st=''):
    return d(f'height:1px;background:{X.line};flex:none;{st}')

def dot(color, size=7):
    return d(f'width:{size}px;height:{size}px;border-radius:{size}px;background:{color};flex:none')

def card(*kids, pad=10, st='', bg=None, gap=None):
    base = X.cardcss or f'background:{bg or X.card};border:{X.bw}px solid {X.line};border-radius:{X.r}px;box-shadow:{X.sh};'
    if bg and X.cardcss: base += f'background:{bg};'
    g = f'display:flex;flex-direction:column;gap:{gap}px;' if gap is not None else ''
    return d(f'{base}padding:{pad}px;{g}{st}', *kids)

def bar(fr, color, h=6, track=None, st=''):
    return d(f'height:{h}px;border-radius:{h}px;background:{track or X.track};overflow:hidden;{st}',
             d(f'width:{max(0, min(1, fr)) * 100:.1f}%;height:100%;background:{color};border-radius:{h}px'))

IC = dict(
    today='<rect x="4" y="5" width="16" height="15" rx="3"/><path d="M4 10h16M9 3v4M15 3v4"/><circle cx="12" cy="15" r="1.2"/>',
    bowl='<path d="M3 11h18a9 9 0 0 1-18 0z"/><path d="M8 7.5c0-1.5 1.2-1.5 1.2-3M12 7.5c0-1.5 1.2-1.5 1.2-3M16 7.5c0-1.5 1.2-1.5 1.2-3"/>',
    camera='<path d="M4 8h3l1.5-2.5h7L17 8h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z"/><circle cx="12" cy="13.2" r="3.4"/>',
    trend='<path d="M3 17l6-6 4 4 8-8"/><path d="M15 7h6v6"/>',
    user='<circle cx="12" cy="8" r="3.6"/><path d="M5 20c0-3.6 3-6 7-6s7 2.4 7 6"/>',
    search='<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.6-4.6"/>',
    star='<path d="M12 4l2.5 5 5.5.8-4 3.9.9 5.5-4.9-2.6-4.9 2.6.9-5.5-4-3.9 5.5-.8z"/>',
    plus='<path d="M12 5v14M5 12h14"/>',
    minus='<path d="M5 12h14"/>',
    check='<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    chev='<path d="M9 5l7 7-7 7"/>',
    chevl='<path d="M15 5l-7 7 7 7"/>',
    chevd='<path d="M5 9l7 7 7-7"/>',
    chevu='<path d="M5 15l7-7 7 7"/>',
    up='<path d="M12 19V5M6 11l6-6 6 6"/>',
    down='<path d="M12 5v14M6 13l6 6 6-6"/>',
    steps='<ellipse cx="8" cy="8.5" rx="2.6" ry="4"/><circle cx="8" cy="16.5" r="1.7"/><ellipse cx="16" cy="11.5" rx="2.6" ry="4"/><circle cx="16" cy="19.5" r="1.7"/>',
    bike='<circle cx="6" cy="16" r="3.5"/><circle cx="18" cy="16" r="3.5"/><path d="M6 16l4-7.5h5l3 7.5M10 8.5l4 7.5M10 8.5L9.2 6.5H7.5M15 8.5l-.8-2.5h2.3"/>',
    flame='<path d="M12 3c1 3.2 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3.2 2-4.2 0 2 1 3.2 2 3.2 0-3-1-5 1-9z"/>',
    bell='<path d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15z"/><path d="M10 20.5a2 2 0 0 0 4 0"/>',
    export='<path d="M12 15V4M8 8l4-4 4 4M5 14v5h14v-5"/>',
    trash='<path d="M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13"/>',
    help='<circle cx="12" cy="12" r="9"/><path d="M9.5 9.6a2.5 2.5 0 1 1 3.6 2.3c-.7.4-1.1 1-1.1 1.8M12 17v.4"/>',
    shield='<path d="M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6z"/>',
    sliders='<path d="M4 7h10M18 7h2M4 17h2M10 17h10"/><circle cx="16" cy="7" r="2"/><circle cx="8" cy="17" r="2"/>',
    flag='<path d="M6 21V4M6 5h11l-2.2 3.5L17 12H6"/>',
    idcard='<rect x="3" y="5" width="18" height="14" rx="2.5"/><circle cx="9" cy="11" r="2"/><path d="M6 16c.5-1.5 1.5-2 3-2s2.5.5 3 2M15 10h3M15 14h3"/>',
    scale='<rect x="4" y="4" width="16" height="16" rx="4"/><path d="M8.5 9.5a5 5 0 0 1 7 0L12 12.5z"/>',
    bookmark='<path d="M7 4h10v16l-5-4-5 4z"/>',
    clock='<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
    again='<path d="M4.5 12a7.5 7.5 0 1 1 2.4 5.5M4.5 18.5v-5h5"/>',
    sort='<path d="M7 5v14M4 16l3 3 3-3M14 7h6M14 12h4.5M14 17h3"/>',
)

def ic(name, size=16, color=None, sw=1.7, fill='none', st=''):
    return (f'<svg aria-hidden="true" width="{size}" height="{size}" viewBox="0 0 24 24" fill="{fill}" stroke="{color or X.ink}" '
            f'stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" style="flex:none;display:block;{st}">{IC[name]}</svg>')

def svg(w, h, body, st=''):
    return f'<svg aria-hidden="true" width="{w}" height="{h}" viewBox="0 0 {w} {h}" fill="none" style="display:block;flex:none;{st}">{body}</svg>'

def chip(kind='low', label=None, icn=None):
    lab = label or dict(low='zu wenig', ok='im Ziel', hi='zu viel')[kind]
    icn = icn or dict(low='down', ok='check', hi='up')[kind]
    bg, fg = X[kind + 'bg'], X[kind + 'fg']
    return row(ic(icn, 10, fg, 2.4), s(lab), gap=3,
               st=f'background:{bg};color:{fg};font-size:9px;font-weight:700;line-height:1.2;padding:2px 7px 2px 5px;border-radius:999px;white-space:nowrap;flex:none')

def btn(label, icn='plus', h=36, st='', outline=False):
    look = (f'background:transparent;color:{X.acct};border:1.5px solid {X.acct};' if outline else f'background:{X.acc};color:{X.on};')
    return row(ic(icn, 14, X.acct if outline else X.on, 2.2), s(label), gap=6, ju='center',
               st=f'height:{h}px;border-radius:{X.br}px;{look}font-size:12px;font-weight:700;flex:none;{st}')

def pillbtn(label, icn='plus'):
    return row(ic(icn, 11, X.on, 2.6), s(label), gap=4,
               st=f'height:24px;padding:0 9px 0 7px;border-radius:{X.br}px;background:{X.acc};color:{X.on};font-size:10px;font-weight:700;white-space:nowrap;flex:none')

def roundbtn(size=26, icn='plus', bg=None, fg=None):
    return d(f'width:{size}px;height:{size}px;border-radius:{size}px;background:{bg or X.acc};display:flex;align-items:center;justify-content:center;flex:none',
             ic(icn, round(size * .5), fg or X.on, 2.4))

def thumb(size=28, icn='bowl', bg=None):
    return d(f'width:{size}px;height:{size}px;border-radius:{min(X.r, 9)}px;background:{bg or X.soft};display:flex;align-items:center;justify-content:center;flex:none',
             ic(icn, round(size * .58), X.acct, 1.6))

def seg(items, a=0, st='', fs=10):
    cells = [d(f'flex:1;text-align:center;font-size:{fs}px;line-height:1.2;font-weight:{700 if i == a else 500};color:{X.ink if i == a else X.mute};'
               f'padding:5px 2px;border-radius:{min(X.br, 999)}px;white-space:nowrap;' + (f'background:{X.card};box-shadow:0 1px 2px rgba(0,0,0,.10)' if i == a else ''), x)
             for i, x in enumerate(items)]
    return d(f'display:flex;gap:2px;padding:2px;border-radius:{min(X.br, 999)}px;background:{X.seg};{st}', *cells)

# ---------------------------------------------------------------- Rahmen: Kopf, Leiste, Seite
def logo(word=True, c=None):
    c = c or X.ink
    mark = (f'<svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="{X.acct}" stroke-width="2.2" '
            f'stroke-linecap="round" stroke-linejoin="round" style="flex:none;display:block"><circle cx="12" cy="12" r="9.5"/><path d="M7.5 14l4.5-4.5 4.5 4.5"/></svg>')
    if not word: return mark
    return row(mark, d(f'color:{c};font-size:12px;letter-spacing:-.2px;line-height:1.2', s('Gain', 'font-weight:800') + s('Plate', 'font-weight:500')), gap=4, st='flex:none')

def head(title='Heute', sub='Mi., 9. Dez.'):
    return row(t(title, 17, w=X.wt, extra='letter-spacing:-.3px'), t(sub, 10, X.mute, 500, 'padding-top:4px') if sub else '', sp(), logo(),
               gap=7, st='padding:12px 14px 6px;height:40px')

TABS = [('Heute', 'today'), ('Mahlzeiten', 'bowl'), ('Foto', 'camera'), ('Fortschritt', 'trend'), ('Profil', 'user')]

def slot(i, active, w=52, fg=None, fga=None, pt=9, label=True, isz=19):
    lab, icn = TABS[i]
    a = i == active
    c = (fga or X.acct) if a else (fg or X.mute)
    return col(ic(icn, isz, c, 2.0 if a else 1.6), t(lab, 9, c, 700 if a else 500, 'letter-spacing:-.1px;white-space:nowrap') if label else '',
               gap=3, st=f'width:{w}px;flex:none;align-items:center;padding-top:{pt}px')

def nav(active=0):
    slots = [slot(i, active) if i != 2 else d('width:52px;flex:none;display:flex;justify-content:center;align-items:flex-end;padding-bottom:6px', t('Foto', 9, X.mute, 500))
             for i in range(5)]
    bar_ = d(f'position:absolute;left:0;right:0;bottom:0;height:56px;background:{X.nav};border-top:{max(X.bw, 1)}px solid {X.line};display:flex', *slots)
    knob = d(f'position:absolute;left:104px;top:0;width:52px;height:52px;border-radius:{min(X.br * 2, 26)}px;background:{X.acc};border:4px solid {X.bgc};display:flex;align-items:center;justify-content:center',
             ic('camera', 22, X.on, 1.8))
    return d('position:absolute;left:0;right:0;bottom:0;height:70px', bar_, knob)

def root(H, *kids):
    return (f'<div style="position:relative;overflow:hidden;width:260px;height:{H}px;box-sizing:border-box;background:{X.bg};color:{X.ink};'
            f'font-size:11px;line-height:1.25;text-align:left">{"".join(kids)}</div>')

def page(kids, active=0, H=548, hd=None, nv=None, gap=8, pad=12):
    return root(H, hd if hd is not None else head(), d(f'padding:0 {pad}px;display:flex;flex-direction:column;gap:{gap}px', *kids), nv if nv is not None else nav(active))

def add(key, rank, name, desc, html):
    OUT[key].append(dict(rank=rank, name=name, desc=desc, html=html))

# ---------------------------------------------------------------- Beispieldaten und Bausteine der Startseite
WD = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So']
MON = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember']
MON3 = ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez']
NOV = {3, 4, 6, 10, 11, 13, 17, 19, 20, 24, 26, 30}   # 12 Tage mit Einträgen (Lage frei gewählt)
KSH = [15 * 4, 81 * 4, 56 * 9]                         # Kalorien-Anteile nur für Balkenbreiten

def has(m, dd): return (m == 11 and dd in NOV) or (m == 12 and dd <= 9)
def weeks(m): return calendar.Calendar(0).monthdayscalendar(2026, m)
def cnt(m): return sum(1 for dd in range(1, 32) if has(m, dd))
def mac(): return [('Eiweiß', 15, 122, X.p), ('Kohlenhydrate', 81, 397, X.c), ('Fett', 56, 85, X.f)]

def sbar(h=10, st='', r=None, total=2840):
    k = 900 / sum(KSH)
    segs = ''.join(d(f'width:{v * k / total * 100:.2f}%;background:{m_[3]};height:100%;flex:none') for v, m_ in zip(KSH, mac()))
    return d(f'display:flex;gap:1px;height:{h}px;border-radius:{h if r is None else r}px;background:{X.track};overflow:hidden;flex:none;{st}', segs)

def week(st='', grab=True):
    cells = []
    for i, dn in enumerate(range(7, 14)):
        td = dn == 9
        cells.append(col(
            t(WD[i], 9, X.acct if td else X.mute, 700 if td else 500),
            d(f'width:26px;height:26px;border-radius:{min(X.r, 13)}px;display:flex;align-items:center;justify-content:center;font-size:12px;'
              f'font-weight:{700 if td else 500};font-variant-numeric:tabular-nums;' + (f'background:{X.acc};color:{X.on}' if td else f'color:{X.ink}'), str(dn)),
            d(f'width:4px;height:4px;border-radius:2px;background:{X.acct if dn <= 9 else "transparent"}'),
            gap=3, st='align-items:center;flex:1'))
    return col(row(*cells, gap=0), d(f'width:28px;height:3px;border-radius:2px;background:{X.cell};align-self:center') if grab else '', gap=4, st=st)

def macro3():
    cells = []
    for (lab, a, b, c_), fx in zip(mac(), (1, 1.38, 1)):
        cells.append(col(t(lab, 9, X.mute, 600), row(num(a, 13), t(f'/ {b} g', 9, X.mute), gap=3, al='baseline'), bar(a / b, c_, 4), gap=3, st=f'flex:{fx};min-width:0'))
    return row(*cells, gap=8, al='stretch')

def act3():
    items = [('steps', '8.008', 'Schritte'), ('bike', '20 Min.', 'Radfahren'), ('flame', '361 kcal', 'verbrannt')]
    return row(*[row(ic(i, 14, X.acct), col(num(v, 11), t(l, 9, X.mute), gap=1), gap=4, st='flex:1;min-width:0') for i, v, l in items], gap=4)

def act2():
    return row(ic('steps', 13, X.mute), t('8.008 Schritte', 10, X.mute), sp(), ic('bike', 14, X.mute), t('Radfahren 20 Min.', 10, X.mute), gap=4)

def eqrow():
    blk = lambda n, l, c=None, w=None: col(num(n, 20, c, w), t(l, 9, c or X.mute, 700 if c else 600), gap=2)
    op = lambda x: t(x, 15, X.mute, 400, 'padding-top:1px')
    return row(blk('2.840', 'Ziel'), op('−'), blk('900', 'gegessen'), op('='), blk('1.940', 'kcal offen', X.lowfg, 700), gap=6, al='flex-start', ju='space-between')

def bilanz1():
    return card(row(t('Bilanz heute', 10, X.mute, 700), chip('low'), ju='space-between'), eqrow(), sbar(8), macro3(), hr(),
                row(ic('flame', 14, X.acct), t('Verbraucht', 10, w=600), sp(), num('361 kcal', 11), gap=5), act2(), gap=9)

def mrow(name, sub, right=''):
    return row(thumb(28), col(t(name, 11, w=600), t(sub, 9, X.mute), gap=1, st='flex:1;min-width:0'), right, gap=8)

def meals_today(mode='full'):
    hd_ = row(t('Heute gegessen', 10, X.mute, 700, 'white-space:nowrap'), pillbtn('Mahlzeit eintragen') if mode == 'head' else t('2 Mahlzeiten', 9, X.mute), gap=2, ju='space-between')
    c_ = card(hd_, mrow('Haferflocken mit Beeren', 'Frühstück · 420 kcal'), hr(), mrow('Linsensalat', 'Mittag · 480 kcal'), gap=7)
    return c_ if mode == 'head' else c_ + btn('Mahlzeit eintragen')

def bilanz_mini():
    return card(row(col(t('Noch offen', 9, X.mute, 700), row(num('1.940', 20, X.lowfg, 700), t('kcal', 10, X.lowfg, 700), gap=3, al='baseline'), gap=2), sp(),
                    col(chip('low'), t('900 von 2.840 kcal', 9, X.mute), gap=3, st='align-items:flex-end')), sbar(6), gap=8)

# ================================================================ 1. HEUTE
def h1():
    return page([week(), bilanz1(), meals_today('full')])

def h2():
    c_ = card(
        row(col(t('Noch offen', 10, X.mute, 700), row(num('1.940', 32, X.lowfg), t('kcal', 11, X.lowfg, 700), gap=4, al='baseline'), gap=3), chip('low'), ju='space-between', al='flex-start'),
        col(sbar(18, r=6), row(t('900 kcal gegessen', 9, X.mute, 600), t('Ziel 2.840 kcal', 9, X.mute, 600), ju='space-between'), gap=4),
        col(*[row(dot(c), t(l, 10, w=500), sp(), num(a, 11), t(f'von {b} g', 9, X.mute, extra='width:48px')) for l, a, b, c in mac()], gap=5),
        hr(), act3(), gap=10)
    return page([week(), c_, meals_today('head')])

def h3():
    W = (30, 36, 50)
    cell = lambda x, w, c=None, wt=600: num(x, 11, c, wt, f'width:{w}px;text-align:right')
    hdr = row(t('Bilanz heute', 10, X.mute, 700, 'flex:1'), *[t(x, 9, X.mute, 700, f'width:{w}px;text-align:right') for x, w in zip(('Ist', 'Ziel', 'Rest'), W)])
    def r_(lab, a, b, rest, strip):
        return col(row(t(lab, 11, w=600, extra='flex:1'), cell(a, W[0]), cell(b, W[1], X.mute, 500), cell(rest, W[2], X.lowfg, 700)), strip, gap=4)
    rows = [r_('Kalorien', '900', '2.840', '1.940', sbar(6))] + [r_(l, a, b, f'{b - a} g', bar(a / b, c, 4)) for l, a, b, c in mac()]
    c_ = card(hdr, *rows, row(t('Angaben in kcal und Gramm', 9, X.mute), sp(), chip('low')), hr(), act3(), gap=9)
    return page([week(), c_, meals_today('head')])

def h4():
    Hc, bw_ = 92, 32
    k = 900 / sum(KSH)
    def colm(val, lab, inner, vc=None):
        return col(num(val, 11, vc), d(f'height:{Hc}px;display:flex;align-items:flex-end;justify-content:center;width:100%', inner), t(lab, 9, vc or X.mute, 600, 'text-align:center'), gap=3, st='flex:1;align-items:center')
    ziel = d(f'width:{bw_}px;height:{Hc}px;border-radius:6px;background:{X.cell}')
    eat = d(f'width:{bw_}px;display:flex;flex-direction:column-reverse;gap:1px;border-radius:6px;overflow:hidden', *[d(f'height:{v * k / 2840 * Hc:.1f}px;background:{m_[3]};flex:none') for v, m_ in zip(KSH, mac())])
    burn = d(f'width:{bw_}px;height:{361 / 2840 * Hc:.1f}px;border-radius:4px;background:{X.ink}')
    rest = d(f'width:{bw_}px;height:{1940 / 2840 * Hc:.1f}px;border-radius:6px;background:{X.lowbg};border:1.5px dashed {X.lowfg}')
    c_ = card(row(t('Bilanz heute in kcal', 10, X.mute, 700), chip('low'), ju='space-between'),
              row(colm('2.840', 'Ziel', ziel), colm('900', 'gegessen', eat), colm('361', 'verbraucht', burn), colm('1.940', 'offen', rest, X.lowfg), gap=4, al='flex-end'),
              macro3(), act2(), gap=9)
    return page([week(), c_, meals_today('head')])

def h5():
    tile = lambda *k, **kw: card(*k, pad=9, st='flex:1;min-width:0;' + kw.pop('st', ''), **kw)
    a = tile(t('Ziel', 10, X.mute, 700), num('2.840', 22), t('kcal am Tag', 9, X.mute), gap=3)
    b = tile(t('Noch offen', 10, X.lowfg, 700), num('1.940', 22, X.lowfg, 700), row(ic('down', 10, X.lowfg, 2.4), t('zu wenig', 9, X.lowfg, 700), gap=3), gap=3, bg=X.lowbg, st=f'border-color:{X.lowbg};')
    c_ = tile(t('Gegessen', 10, X.mute, 700), row(num('900', 20), t('kcal', 10, X.mute), gap=3, al='baseline'),
              *[col(row(t(l, 9, X.mute), sp(), num(f'{a_} g', 10)), bar(a_ / b_, cc, 4), gap=3) for l, a_, b_, cc in mac()], gap=6)
    e = tile(t('Verbraucht', 10, X.mute, 700), row(num('361', 20), t('kcal', 10, X.mute), gap=3, al='baseline'),
             row(ic('steps', 15, X.acct), col(num('8.008', 11), t('Schritte', 9, X.mute), gap=1), gap=6, st='margin-top:3px'),
             row(ic('bike', 15, X.acct), col(num('20 Min.', 11), t('Radfahren', 9, X.mute), gap=1), gap=6), gap=6)
    return page([week(), row(a, b, gap=8, al='stretch'), row(c_, e, gap=8, al='stretch'), meals_today('head')])

def h6():
    hero = row(num('1.940', 50, X.lowfg), col(chip('low'), t('kcal noch offen', 10, X.lowfg, 700), gap=4, st='padding-bottom:6px;align-items:flex-start'), gap=8, al='flex-end')
    ln = lambda *k: row(*k, gap=6, st=f'padding:6px 0;border-top:1px solid {X.line}')
    lines = [ln(t('Ziel 2.840 kcal', 10, X.mute, 600), sp(), t('gegessen 900 kcal', 10, X.mute, 600))]
    lines += [ln(t(l, 11, w=500, extra='width:84px'), bar(a / b, c, 4, st='flex:1'), num(a, 11, extra='width:20px;text-align:right'), t(f'/ {b} g', 9, X.mute, extra='width:38px')) for l, a, b, c in mac()]
    lines += [ln(ic('flame', 14, X.acct), col(t('Verbraucht', 11, w=500), t('8.008 Schritte · Radfahren 20 Min.', 9, X.mute), gap=1), sp(), num('361 kcal', 11))]
    ml = lambda n, sub, k: ln(col(t(n, 11, w=600), t(sub, 9, X.mute), gap=1), sp(), num(k, 11))
    meals = [t('Heute gegessen', 10, X.mute, 700, 'padding:6px 0 5px'), ml('Haferflocken mit Beeren', 'Frühstück', '420 kcal'), ml('Linsensalat', 'Mittag', '480 kcal')]
    return page([week(), hero, col(*lines, gap=0), col(*meals, gap=0), btn('Mahlzeit eintragen', outline=True, h=34)], gap=7)

def h7():
    cellx = lambda n, l, c=None: col(num(n, 17, c, 700 if c else 600), t(l, 9, c or X.mute, 600), gap=2, st='flex:1')
    vr = d(f'width:1px;align-self:stretch;background:{X.line}')
    top = card(row(cellx('2.840', 'Ziel'), vr, cellx('900', 'gegessen'), vr, cellx('1.940', 'kcal offen', X.lowfg), gap=9), sbar(6), macro3(), gap=8)
    def node(icn, slot_, body, dashed=False):
        mark = d(f'width:20px;height:20px;border-radius:10px;background:{X.card};border:1.5px {"dashed" if dashed else "solid"} {X.acct};display:flex;align-items:center;justify-content:center;flex:none;position:relative', ic(icn, 11, X.acct, 2))
        return row(mark, col(t(slot_, 9, X.mute, 700), body, gap=2, st='flex:1;min-width:0'), gap=9, al='flex-start')
    lr = lambda n, k: row(t(n, 11, w=600, extra='flex:1'), num(k, 10))
    tl = d('position:relative;display:flex;flex-direction:column;gap:9px',
           d(f'position:absolute;left:9px;top:8px;bottom:16px;width:1.5px;background:{X.line}'),
           node('bowl', 'Frühstück', lr('Haferflocken mit Beeren', '420 kcal')),
           node('bowl', 'Mittag', lr('Linsensalat', '480 kcal')),
           node('bike', 'Bewegung', col(lr('Radfahren, 20 Min.', '361 kcal'), t('8.008 Schritte · Kalorien verbraucht', 9, X.mute), gap=1)),
           node('plus', 'Abend', pillbtn('Mahlzeit eintragen'), dashed=True))
    return page([week(), top, card(tl)])

def h8():
    Ht = 188
    k = 900 / sum(KSH)
    tube = d(f'width:44px;height:{Ht}px;border-radius:22px;background:{X.track};overflow:hidden;display:flex;flex-direction:column-reverse;gap:1px;flex:none',
             *[d(f'height:{v * k / 2840 * Ht:.1f}px;background:{m_[3]};flex:none') for v, m_ in zip(KSH, mac())])
    right = col(
        row(ic('flag', 12, X.mute), t('Ziel 2.840 kcal', 10, X.mute, 600), gap=4),
        col(row(num('1.940', 28, X.lowfg), t('kcal offen', 10, X.lowfg, 700), gap=4, al='baseline'), row(chip('low')), gap=4),
        col(t('Gegessen 900 kcal', 10, w=700), *[row(dot(c), t(l, 10), sp(), num(a, 11), t(f'/ {b} g', 9, X.mute, extra='width:38px')) for l, a, b, c in mac()], gap=4),
        col(row(ic('flame', 13, X.acct), t('Verbraucht 361 kcal', 10, w=700), gap=4), t('8.008 Schritte · Radfahren 20 Min.', 9, X.mute), gap=3),
        gap=0, st='flex:1;min-width:0;justify-content:space-between')
    return page([week(), card(row(tube, right, gap=12, al='stretch')), meals_today('head')])

def h9():
    ac, ln_ = X.acct, X.ink
    body = (f'<path d="M107 22v50M84 74h46" stroke="{ln_}" stroke-width="2" stroke-linecap="round"/>'
            f'<path d="M32 12L182 30" stroke="{ln_}" stroke-width="2.5" stroke-linecap="round"/><circle cx="107" cy="21" r="4" fill="{X.card}" stroke="{ln_}" stroke-width="2"/>'
            f'<path d="M32 12L16 40M32 12L48 40M182 30L166 58M182 30L198 58" stroke="{X.mute}" stroke-width="1.2"/>'
            f'<path d="M10 40h44a22 10 0 0 1-44 0z" fill="{X.soft}" stroke="{ac}" stroke-width="1.6"/>'
            f'<path d="M160 58h44a22 10 0 0 1-44 0z" fill="{X.track}" stroke="{ln_}" stroke-width="1.6"/>')
    labels = row(col(t('Gegessen', 9, X.mute, 600), num('900 kcal', 12), gap=2), col(num('1.940', 18, X.lowfg, 700), t('kcal fehlen', 9, X.lowfg, 700), gap=1, st='align-items:center'),
                 col(t('Ziel', 9, X.mute, 600, 'text-align:right'), num('2.840 kcal', 12), gap=2, st='align-items:flex-end'), ju='space-between', al='flex-end')
    c_ = card(svg(214, 78, body, 'width:100%'), labels, macro3(), hr(), act3(), gap=8)
    return page([week(), c_, meals_today('head')])

def h10():
    L = 3.14159 * 88
    k = 900 / sum(KSH)
    arcs, off = f'<path d="M19 104A88 88 0 0 1 195 104" stroke="{X.track}" stroke-width="14" stroke-linecap="round"/>', 0
    for v, m_ in zip(KSH, mac()):
        ln_ = v * k / 2840 * L
        arcs += f'<path d="M19 104A88 88 0 0 1 195 104" stroke="{m_[3]}" stroke-width="14" stroke-dasharray="{ln_ - 1:.1f} 1000" stroke-dashoffset="{-off:.1f}"/>'
        off += ln_
    mid = d('position:absolute;left:0;right:0;bottom:0;display:flex;flex-direction:column;align-items:center;gap:3px',
            t('Ziel 2.840 kcal', 9, X.mute, 600), num('1.940', 26, X.lowfg), t('kcal offen', 10, X.lowfg, 700), chip('low'))
    c_ = card(d('position:relative;height:112px', svg(214, 112, arcs, 'margin:0 auto'), mid), macro3(), hr(), act3(), gap=9)
    return page([week(), c_, meals_today('head')])

HE = [
 (1, 'Bilanz als Rechenzeile', h1, 'Ziel minus gegessen gleich Rest steht als eine Zeile da, darunter Eiweiß, Kohlenhydrate, Fett und der Verbrauch. Alles auf einen Blick und ganz ohne Ringe.'),
 (2, 'Ein Tagesbalken', h2, 'Ein dicker Balken zeigt, wie weit der Tag gefüllt ist, der Rest steht groß und farbig darüber. Sehr schnell zu lesen, das Ziel steht aber nur klein am Balken.'),
 (3, 'Soll und Ist', h3, 'Kleine Tabelle mit Ist, Ziel und Rest für Kalorien und die drei Nährstoffe. Am genauesten für Muskelaufbau, wirkt aber etwas nüchtern.'),
 (4, 'Vier Kacheln', h5, 'Ziel, Rest, gegessen und verbraucht als vier Felder, der Rest ist farbig hinterlegt. Übersichtlich, aber Kacheln kennt man aus vielen Apps.'),
 (5, 'Tag als Zeitstrahl', h7, 'Bilanz oben in einer Zeile, darunter der Tag der Reihe nach: Frühstück, Mittag, Bewegung, Abend. Mahlzeiten und Bilanz gehören hier zusammen, die Bewegung steht mitten im Tag.'),
 (6, 'Große Zahl ohne Karten', h6, 'Der Rest steht riesig oben, alles andere als feine Zeilen ohne Kästen. Sehr leicht und eigen, aber das Ziel und der Verbrauch treten zurück.'),
 (7, 'Vier Säulen', h4, 'Ziel, gegessen, verbraucht und offen stehen als Säulen nebeneinander. Größen lassen sich gut vergleichen, die kleinen Werte sind aber schwer zu erkennen.'),
 (8, 'Füllstand als Röhre', h8, 'Eine hohe Röhre füllt sich von unten bis zum Ziel, die Zahlen stehen daneben. Bildhaft, braucht aber viel Platz für wenig Auskunft.'),
 (9, 'Bilanz als Waage', h9, 'Eine Waage zeigt gegessen gegen Ziel. Das Bild für Bilanz versteht jeder, es ist aber eher Schmuck als genaue Anzeige.'),
 (10, 'Halber Teller-Bogen', h10, 'Ein halber Bogen wie ein Tellerrand füllt sich. Passt zum Namen, erinnert mit der runden Form aber am ehesten an die alten Ringe.'),
]
for r_, n_, f_, de_ in HE: add('Heute', r_, n_, de_, f_())


# ================================================================ 2. KALENDER
def daycell(m, dd, ch=28, tiles=False, tag=None):
    td = m == 12 and dd == 9
    fut = m == 12 and dd > 9
    e = has(m, dd)
    if tiles:
        if td: look = f'background:{X.acc};color:{X.on};font-weight:700'
        elif e: look = f'background:{X.soft};color:{X.acct};font-weight:700'
        elif fut: look = f'color:{X.mute};border:1px dashed {X.cell}'
        else: look = f'background:{X.track};color:{X.ink}'
        return d('flex:1;padding:1.5px', d(f'height:{ch}px;border-radius:7px;display:flex;align-items:center;justify-content:center;font-size:11px;font-variant-numeric:tabular-nums;{look}', str(dd)))
    n_ = d('width:22px;height:22px;border-radius:11px;display:flex;align-items:center;justify-content:center;font-size:11px;font-variant-numeric:tabular-nums;'
           + (f'background:{X.acc};color:{X.on};font-weight:700' if td else f'color:{X.mute if fut else X.ink};font-weight:{400 if fut else 500}'), str(dd))
    top = t(tag, 9, X.acct, 700, 'line-height:1') if tag else ''
    return d(f'flex:1;height:{ch}px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:1px', top, n_,
             d(f'width:4px;height:4px;border-radius:2px;flex:none;background:{X.acct if e else "transparent"}'))

def wdhead(kw=False):
    return row(*([t('KW', 9, X.mute, 600, 'width:22px;text-align:center')] if kw else []), *[t(x, 9, X.mute, 600, 'flex:1;text-align:center') for x in WD], gap=0)

def mgrid(m=12, ch=28, band=False, tiles=False, kw=False):
    rows = [wdhead(kw)]
    for wk in weeks(m):
        first = next(x for x in wk if x)
        cur = m == 12 and 9 in wk
        cells = [daycell(m, dd, ch, tiles) if dd else d('flex:1') for dd in wk]
        kwc = [t(datetime.date(2026, m, first).isocalendar()[1], 9, X.acct if cur else X.mute, 700 if cur else 500, 'width:22px;text-align:center')] if kw else []
        rows.append(row(*kwc, *cells, gap=0, st=(f'background:{X.soft};border-radius:10px;' if band and cur else '')))
    return col(*rows, gap=2)

def caltitle(txt, right=None):
    return row(t(txt, 14, w=700, extra='letter-spacing:-.2px'), sp(), right if right is not None else row(ic('chevl', 14, X.mute, 2), ic('chev', 14, X.mute, 2), gap=10))

def grabber(txt):
    return col(d(f'width:28px;height:3px;border-radius:2px;background:{X.cell};align-self:center'), t(txt, 9, X.mute, extra='text-align:center'), gap=4)

def minimonth(m, cs=7, g=2):
    cells = []
    for wk in weeks(m):
        for dd in wk:
            if not dd:
                cells.append(d(f'width:{cs}px;height:{cs}px'))
                continue
            td = m == 12 and dd == 9
            cells.append(d(f'width:{cs}px;height:{cs}px;border-radius:{max(1, cs // 3)}px;background:{X.acc if has(m, dd) else X.cell};'
                           + (f'box-shadow:0 0 0 1.5px {X.card},0 0 0 3px {X.ink}' if td else '')))
    return d(f'display:grid;grid-template-columns:repeat(7,{cs}px);gap:{g}px', *cells)

SEG3 = ['Woche', 'Monat', 'Jahr']
sq = lambda c, extra='': d(f'width:8px;height:8px;border-radius:2px;background:{c};flex:none;{extra}')

def k1():
    c_ = card(caltitle('Dezember 2026'), mgrid(12), grabber('Noch einmal tippen: ganzes Jahr'), gap=8)
    return page([seg(SEG3, 1), c_, bilanz_mini(), btn('Mahlzeit eintragen')])

def k2():
    months = [col(row(t(MON3[m - 1], 10, X.acct if m == 12 else X.ink, 700), t(f'{cnt(m)} Tage', 9, X.mute, extra='white-space:nowrap') if cnt(m) else '', gap=2, ju='space-between'), minimonth(m), gap=4) for m in range(1, 13)]
    grid = d('display:grid;grid-template-columns:repeat(3,61px);justify-content:space-between;row-gap:11px', *months)
    c_ = card(caltitle('2026', row(sq(X.acc), t('Tag mit Eintrag', 9, X.mute), sq(X.cell, f'box-shadow:0 0 0 1.5px {X.card},0 0 0 3px {X.ink};margin-left:8px'), t('heute', 9, X.mute), gap=5)), grid, gap=10)
    return page([seg(SEG3, 2), c_, t('Tippe auf einen Monat, dann klappt er an dieser Stelle auf.', 9, X.mute, extra='text-align:center')])

def k3():
    scale = d('position:relative;height:11px', *[t(n, 9, X.mute, 500, f'position:absolute;top:0;left:{28 + (n - 1) * 6 - 5}px;width:15px;text-align:center') for n in (1, 10, 20, 31)])
    rows = [scale]
    for m in range(1, 13):
        nd = calendar.monthrange(2026, m)[1]
        cells = [d(f'width:5px;height:12px;border-radius:1.5px;flex:none;background:{X.acc if has(m, dd) else X.cell};' + (f'box-shadow:0 0 0 1.5px {X.card},0 0 0 3px {X.ink}' if (m == 12 and dd == 9) else '')) for dd in range(1, nd + 1)]
        rows.append(row(t(MON3[m - 1], 9, X.acct if m == 12 else X.ink, 700 if m == 12 else 500, 'width:24px;flex:none'), d('display:flex;gap:1px', *cells), gap=4))
    c_ = card(caltitle('2026', row(sq(X.acc), t('Tag mit Eintrag', 9, X.mute), gap=5)), col(*rows, gap=5), gap=9)
    return page([seg(SEG3, 2), c_, bilanz_mini(), btn('Mahlzeit eintragen')])

def k4():
    caps = []
    for i, dn in enumerate(range(7, 14)):
        td, e = dn == 9, dn <= 9
        look = (f'background:{X.acc};border:1.5px solid {X.acc}' if td else (f'background:{X.card};border:1.5px solid {X.line}' if e else f'border:1.5px dashed {X.cell}'))
        caps.append(d(f'flex:1;height:66px;border-radius:15px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;{look}',
                      t(WD[i], 9, X.on if td else X.mute, 600), t(dn, 13, X.on if td else X.ink, 700 if td else 500, 'font-variant-numeric:tabular-nums'),
                      ic('check', 11, X.on if td else X.acct, 2.8) if e else d('height:11px')))
    top = row(t('Dezember 2026', 14, w=700, extra='letter-spacing:-.2px;white-space:nowrap'), seg(SEG3, 0, 'width:118px', fs=9), gap=2, ju='space-between')
    return page([top, row(*caps, gap=4), grabber('Tippen: Monat klappt hier nach unten auf'), bilanz_mini(), meals_today('head')])

def k5():
    crumb = lambda x, a=False: d(f'padding:5px 11px;border-radius:999px;font-size:11px;line-height:1.2;font-weight:{700 if a else 500};white-space:nowrap;'
                                 + (f'background:{X.acc};color:{X.on};border:1px solid {X.acc}' if a else f'background:{X.card};color:{X.ink};border:1px solid {X.line}'), x)
    crumbs = row(crumb('2026'), ic('chev', 11, X.mute, 2), crumb('Dezember', True), ic('chev', 11, X.mute, 2), crumb('KW 50'), gap=4)
    c_ = card(mgrid(12, band=True, kw=True), hr(), t('Tippe oben auf Jahr, Monat oder Woche. Der Kalender wächst oder schrumpft an dieser Stelle.', 9, X.mute), gap=8)
    return page([crumbs, c_, bilanz_mini(), btn('Mahlzeit eintragen')])

def k6():
    cols_ = []
    for m in range(1, 13):
        n = cnt(m)
        cur = m == 12
        cols_.append(col(d('height:22px;display:flex;align-items:flex-end', d(f'width:9px;height:{max(2, round(n / 12 * 22))}px;border-radius:2px;background:{X.acc if n else X.cell}')),
                         t(MON3[m - 1][0], 9, X.acct if cur else X.mute, 700 if cur else 500), gap=3,
                         st='flex:1;align-items:center;padding:3px 0;border-radius:7px;' + (f'background:{X.soft}' if cur else '')))
    year = card(row(t('2026', 10, w=700), sp(), t('Balken: Tage mit Eintrag', 9, X.mute)), row(*cols_, gap=0, al='flex-end'), gap=5, pad=9)
    month = card(caltitle('Dezember'), mgrid(12, ch=25, band=True), row(sq(X.soft), t('Diese Woche: 7. bis 13. Dezember', 9, X.mute), gap=5), gap=6, pad=9)
    return page([year, month, bilanz_mini()])

def k7():
    chips = []
    for m in range(1, 13):
        cur = m == 12
        chips.append(d(f'height:27px;border-radius:9px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;font-size:10px;line-height:1;font-weight:{700 if cur else 500};'
                       + (f'background:{X.acc};color:{X.on}' if cur else f'background:{X.card};color:{X.ink};border:1px solid {X.line}'),
                       s(MON3[m - 1]), d(f'width:4px;height:4px;border-radius:2px;background:{(X.on if cur else X.acct) if cnt(m) else "transparent"}')))
    top = row(ic('chevl', 13, X.mute, 2), t('2026', 14, w=700), ic('chev', 13, X.mute, 2), sp(), t('Punkt: Monat mit Einträgen', 9, X.mute), gap=6)
    grid = d('display:grid;grid-template-columns:repeat(6,1fr);gap:4px', *chips)
    return page([top, grid, card(mgrid(12, ch=27)), bilanz_mini(), btn('Mahlzeit eintragen')])

def k8():
    start = datetime.date(2026, 11, 9)
    rows = [row(d('width:24px;flex:none'), d('flex:1', wdhead()), gap=0)]
    for w in range(7):
        days = [start + datetime.timedelta(days=w * 7 + i) for i in range(7)]
        lab = 'Nov' if w == 0 else ('Dez' if any(x.month == 12 and x.day == 1 for x in days) else '')
        cur = any(x.month == 12 and x.day == 9 for x in days)
        cells = [daycell(x.month, x.day, 28) for x in days]
        rows.append(row(t(lab, 9, X.acct, 700, 'width:24px;flex:none'), d(f'flex:1;display:flex;border-radius:10px;{("background:" + X.soft) if cur else ""}', *cells), gap=0))
    c_ = card(row(t('November · Dezember 2026', 12, w=700, extra='white-space:nowrap'), sp(), ic('chevu', 13, X.mute, 2), ic('chevd', 13, X.mute, 2), gap=6), col(*rows, gap=1), gap=7)
    return page([seg(SEG3, 1), c_, bilanz_mini(), btn('Mahlzeit eintragen')], gap=7)

def k9():
    leg = row(sq(X.soft), t('Eintrag', 9, X.mute), sq(X.acc, 'margin-left:6px'), t('heute', 9, X.mute), sq('transparent', f'border:1px dashed {X.mute};box-sizing:border-box;margin-left:6px'), t('kommt noch', 9, X.mute), gap=4)
    c_ = card(caltitle('Dezember 2026'), mgrid(12, ch=27, tiles=True), leg, gap=8)
    return page([seg(SEG3, 1), c_, bilanz_mini(), btn('Mahlzeit eintragen')])

def k10():
    tiles = []
    for m in range(1, 13):
        n, cur = cnt(m), m == 12
        tiles.append(card(t(MON[m - 1], 10, X.acct if cur else X.ink, 700), row(num(n, 18, X.ink if n else X.mute, 600 if n else 300), t('Tage', 9, X.mute), gap=3, al='baseline'),
                          bar(n / calendar.monthrange(2026, m)[1], X.acc, 4), pad=7, gap=4, st=(f'border-color:{X.acct};' if cur else '')))
    grid = d('display:grid;grid-template-columns:repeat(3,1fr);gap:6px', *tiles)
    return page([seg(SEG3, 2), caltitle('2026'), grid, t('Zahl: Tage mit Einträgen. Tippen öffnet den Monat.', 9, X.mute, extra='text-align:center')])

KA = [
 (1, 'Monat klappt auf', k1, 'Umschalter Woche, Monat, Jahr oben; der Monat wächst aus der Wochenzeile nach unten, die Bilanz rutscht mit, Punkte zeigen Tage mit Einträgen. Am nächsten am Apple-Kalender und am leichtesten zu verstehen.'),
 (2, 'Jahr in zwölf Feldern', k2, 'Jahresansicht: jeder Monat als kleines Punktfeld, gefüllte Punkte sind Tage mit Einträgen. Man sieht auf einen Blick, wann eingetragen wurde.'),
 (3, 'Woche als Kapseln', k4, 'Die zugeklappte Wochenzeile: jeder Tag eine Kapsel mit Haken, heute gefüllt. Gut zu treffen mit dem Finger, zeigt aber nur sieben Tage.'),
 (4, 'Jahr als Streifen', k3, 'Jahresansicht: zwölf Zeilen, jeder Tag ein kleiner Strich. Sehr ruhig und platzsparend, einzelne Tage sind aber klein zum Antippen.'),
 (5, 'Monatsleiste über dem Raster', k7, 'Alle zwölf Monate stehen als Knöpfe über dem Monat, ein Punkt zeigt Monate mit Einträgen. Jahr und Monat in einem Bild, braucht aber viel Höhe.'),
 (6, 'Jahr, Monat, Woche als Pfad', k5, 'Statt Umschalter ein Pfad zum Antippen: 2026, Dezember, Woche 50, die laufende Woche ist hinterlegt. Klar, aber ungewohnter als ein Umschalter.'),
 (7, 'Fortlaufende Wochen', k8, 'Die Wochen laufen ohne Bruch von November in den Dezember, wie beim Wischen im Apple-Kalender. Gut zum Zurückblättern, der Monatsanfang fällt weniger auf.'),
 (8, 'Monat aus Kacheln', k9, 'Jeder Tag ist eine kleine Kachel, Tage mit Eintrag sind getönt. Deutlich, wirkt aber schwerer als Zahlen mit Punkt.'),
 (9, 'Drei Ebenen zugleich', k6, 'Jahr als Balkenreihe, darunter der Monat, darin die Woche hinterlegt. Kein Umschalten nötig, dafür wächst hier nichts, und es ist viel auf einmal.'),
 (10, 'Jahr als Zahlenfelder', k10, 'Jahresansicht mit einer Zahl je Monat: so viele Tage wurden eingetragen. Sehr gut lesbar, zeigt aber keine einzelnen Tage mehr.'),
]
for r_, n_, f_, de_ in KA: add('Kalender', r_, n_, de_, f_())

# ================================================================ 3. LEISTE (Kopfzeile und Menüleiste)
def head2():
    return row(col(t('Mittwoch', 10, X.mute, 600), t('9. Dezember', 18, w=X.wt, extra='letter-spacing:-.3px'), gap=1), sp(), logo(), al='flex-start', st='padding:10px 14px 8px')

def head3():
    badge = d(f'width:34px;height:36px;border-radius:10px;background:{X.card};border:1px solid {X.line};display:flex;flex-direction:column;align-items:center;justify-content:center;flex:none',
              t('Dez', 9, X.acct, 700), t('9', 14, w=700, extra='line-height:1.05'))
    return row(badge, col(t('Heute', 15, w=700), t('Mittwoch', 10, X.mute, 500), gap=1), sp(), logo(), gap=8, st='padding:10px 14px 8px')

def head4():
    return row(t('Heute', 17, w=X.wt, extra='letter-spacing:-.3px'), ic('chevd', 14, X.ink, 2.2), sp(),
               d(f'padding:5px 10px 5px 8px;border-radius:999px;background:{X.card};border:1px solid {X.line}', logo()), gap=4, st='padding:9px 14px 8px')

def head5():
    return d('position:relative;height:46px', d('position:absolute;left:14px;top:13px', ic('today', 19, X.ink)),
             col(t('Heute', 14, w=700), t('Mi., 9. Dez.', 9, X.mute, 500), gap=1, st='align-items:center;padding-top:8px'),
             d('position:absolute;right:14px;top:14px', logo()))

def head6():
    return row(t('Heute', 14, w=700), t('Mittwoch, 9. Dez.', 10, X.mute, 500), sp(), logo(), gap=7,
               st=f'padding:0 14px;height:40px;background:{X.card};border-bottom:1px solid {X.line};margin-bottom:8px')

FOTO = lambda c=None, w=52, pb=6: d(f'width:{w}px;flex:none;display:flex;justify-content:center;align-items:flex-end;padding-bottom:{pb}px', t('Foto', 9, c or X.mute, 500))
KNOB = lambda size, extra='', isz=22, bg=None, fg=None: d(f'width:{size}px;height:{size}px;border-radius:{size}px;background:{bg or X.acc};display:flex;align-items:center;justify-content:center;flex:none;{extra}', ic('camera', isz, fg or X.on, 1.8))
SHD = 'box-shadow:0 6px 16px rgba(23,38,30,.14);'

def nav2(a=0):
    slots = [slot(i, a, w=47, pt=10) if i != 2 else d('width:50px;flex:none;display:flex;align-items:center;justify-content:center', KNOB(44)) for i in range(5)]
    pill = d(f'position:absolute;left:10px;right:10px;bottom:10px;height:58px;border-radius:29px;background:{X.nav};border:1px solid {X.line};{SHD}display:flex;justify-content:center', *slots)
    return d('position:absolute;left:0;right:0;bottom:0;height:78px', pill)

def nav3(a=0):
    edge = 'M0 26.5H86C97 26.5 100 29 104 35A28 28 0 0 0 156 35C160 29 163 26.5 174 26.5H260'
    shape = svg(260, 84, f'<path d="{edge}V84H0Z" fill="{X.nav}"/><path d="{edge}" stroke="{X.line}" stroke-width="1"/>', 'position:absolute;left:0;top:0')
    slots = d('position:absolute;left:0;right:0;bottom:0;height:58px;display:flex', *[slot(i, a, pt=10) if i != 2 else FOTO(pb=7) for i in range(5)])
    return d('position:absolute;left:0;right:0;bottom:0;height:84px', shape, slots, KNOB(44, 'position:absolute;left:108px;top:2px;box-shadow:0 3px 8px rgba(23,38,30,.20);', 21))

def nav4(a=0):
    items = []
    for i, (lab, icn) in enumerate(TABS):
        if i == 2: items.append(d(f'width:46px;height:40px;border-radius:13px;background:{X.acc};display:flex;align-items:center;justify-content:center;flex:none', ic('camera', 21, X.on, 1.8)))
        elif i == a: items.append(row(ic(icn, 18, X.acct, 2), t(lab, 11, X.acct, 700), gap=5, st=f'height:36px;padding:0 12px 0 10px;border-radius:18px;background:{X.soft};flex:none'))
        else: items.append(d('width:34px;display:flex;justify-content:center;flex:none', ic(icn, 20, X.mute, 1.6)))
    return d(f'position:absolute;left:0;right:0;bottom:0;height:62px;background:{X.nav};border-top:1px solid {X.line};display:flex;align-items:center;justify-content:space-between;padding:0 12px', *items)

def nav5(a=0):
    items = []
    for i, (lab, icn) in enumerate(TABS):
        if i == 2:
            items.append(KNOB(40, isz=20))
            continue
        act = i == a
        items.append(col(t(lab, 10, X.ink if act else X.mute, 700 if act else 500, 'white-space:nowrap'), d(f'height:2.5px;border-radius:2px;background:{X.acct if act else "transparent"};align-self:stretch'), gap=4, st='align-items:center;flex:none;padding-top:6px'))
    return d(f'position:absolute;left:0;right:0;bottom:0;height:58px;background:{X.nav};border-top:1px solid {X.line};display:flex;align-items:center;justify-content:space-between;padding:0 11px', *items)

def nav6(a=0):
    mid = row(ic('camera', 17, X.on, 1.8), t('Foto', 11, X.on, 700), gap=4, ju='center', st=f'width:60px;height:38px;border-radius:19px;background:{X.acc};flex:none;align-self:center;margin:0 4px')
    items = [slot(i, a, w=47, pt=11) if i != 2 else mid for i in range(5)]
    return d(f'position:absolute;left:0;right:0;bottom:0;height:60px;background:{X.nav};border-top:1px solid {X.line};display:flex;justify-content:center', *items)

def nav7(a=0):
    half = lambda ids, pos: d(f'position:absolute;{pos};bottom:10px;width:100px;height:54px;border-radius:18px;background:{X.nav};border:1px solid {X.line};display:flex;justify-content:center', *[slot(i, a, w=49, pt=9) for i in ids])
    return d('position:absolute;left:0;right:0;bottom:0;height:74px', half((0, 1), 'left:5px'), half((3, 4), 'right:5px'),
             KNOB(46, 'position:absolute;left:107px;bottom:14px;' + SHD))

def nav8(a=0):
    items = []
    for i in range(5):
        if i == 2:
            items.append(col(d(f'width:46px;height:28px;border-radius:10px;background:{X.acc};display:flex;align-items:center;justify-content:center', ic('camera', 19, X.on, 1.8)),
                             t('Foto', 9, X.ink, 700), gap=3, st='width:52px;flex:none;align-items:center;padding-top:7px'))
        else:
            items.append(d(f'width:52px;flex:none;border-top:2.5px solid {X.acct if i == a else "transparent"}', slot(i, a, pt=6)))
    return d(f'position:absolute;left:0;right:0;bottom:0;height:58px;background:{X.nav};border-top:1px solid {X.line};display:flex', *items)

def nav9(a=0):
    fg, fga = '#C9D4CC', '#FFFFFF'
    slots = [slot(i, a, fg=fg, fga=fga) if i != 2 else FOTO(fg) for i in range(5)]
    bar_ = d(f'position:absolute;left:0;right:0;bottom:0;height:56px;background:{X.ink};display:flex', *slots)
    mark = d(f'position:absolute;left:{a * 52 + 16}px;bottom:53px;width:20px;height:3px;border-radius:2px;background:{X.c}')
    return d('position:absolute;left:0;right:0;bottom:0;height:70px', bar_, mark,
             KNOB(52, f'position:absolute;left:104px;top:0;border:4px solid {X.bgc};box-sizing:border-box;', 22, X.c, X.ink))

def nav10(a=0):
    items = []
    for i, (lab, icn) in enumerate(TABS):
        if i == 2:
            items.append(KNOB(40, isz=20))
            continue
        act = i == a
        items.append(col(ic(icn, 21, X.acct if act else X.mute, 2 if act else 1.6), d(f'width:4px;height:4px;border-radius:2px;background:{X.acct if act else "transparent"}'), gap=4, st='align-items:center;padding-top:6px'))
    pill = d(f'position:absolute;left:28px;right:28px;bottom:12px;height:54px;border-radius:27px;background:{X.nav};border:1px solid {X.line};{SHD}display:flex;align-items:center;justify-content:space-between;padding:0 18px', *items)
    return d('position:absolute;left:0;right:0;bottom:0;height:78px', pill)

def leiste(hd, nv):
    return page([week(), bilanz1(), meals_today('head')], hd=hd, nv=nv)

LE = [
 (1, 'Teller-Knopf über der Leiste', lambda: leiste(head(), nav()), 'Ruhige weiße Leiste mit vier beschrifteten Bereichen, der runde Foto-Knopf steht in der Mitte halb darüber. Klar, leicht zu bauen, Logo rechts oben neben dem Datum.'),
 (2, 'Schwebende Insel', lambda: leiste(head2(), nav2()), 'Die Leiste schwebt als runde Kapsel über dem Inhalt, der Foto-Knopf sitzt mittig darin. Wirkt am modernsten, nimmt dem Inhalt aber etwas Höhe.'),
 (3, 'Strich oben, Knopf innen', lambda: leiste(head6(), nav8()), 'Gerade Leiste mit einem Strich über dem gewählten Bereich, der Foto-Knopf ist ein breites Feld in der Reihe. Sehr aufgeräumt, der Foto-Knopf fällt aber weniger auf.'),
 (4, 'Kerbe für den Foto-Knopf', lambda: leiste(head4(), nav3()), 'Die Leiste hat in der Mitte eine Mulde, darin schwebt der Foto-Knopf. Auffällig und eigen, aber die Form ist aufwendiger zu bauen.'),
 (5, 'Breiter Foto-Knopf mit Wort', lambda: leiste(head3(), nav6()), 'In der Mitte steht ein breiter Knopf mit Kamera und dem Wort Foto. Niemand muss raten, dafür wird es neben dem Knopf eng.'),
 (6, 'Zwei Hälften', lambda: leiste(head2(), nav7()), 'Zwei kleine Leisten links und rechts, dazwischen frei der Foto-Knopf. Ungewöhnlich und luftig, aber die Bereiche wirken getrennt.'),
 (7, 'Nur Wörter', lambda: leiste(head5(), nav5()), 'Keine Symbole, nur die vier Wörter und ein runder Foto-Knopf. Sehr ruhig, aber die Wörter sind klein und kleine Ziele für den Finger.'),
 (8, 'Dunkle Leiste', lambda: leiste(head(), nav9()), 'Dunkelgrüne Leiste mit gelbem Foto-Knopf. Starker Rahmen, wirkt aber schwerer und erinnert eher an dunkle Apps.'),
 (9, 'Gewählter Bereich mit Wort', lambda: leiste(head4(), nav4()), 'Nur der gewählte Bereich zeigt sein Wort, die anderen nur ein Symbol. Spart Platz, aber man muss die Symbole erst lernen.'),
 (10, 'Nur Symbole in kleiner Kapsel', lambda: leiste(head5(), nav10()), 'Kleine schwebende Kapsel ganz ohne Wörter. Sieht sehr leicht aus, ist aber am schwersten zu verstehen.'),
]
for r_, n_, f_, de_ in LE: add('Leiste', r_, n_, de_, f_())

# ================================================================ 4. MAHLZEITEN
ML = [('Haferflocken mit Beeren', 420, 'heute, Frühstück', True), ('Linsensalat', 480, 'heute, Mittag', False), ('Vollkornbrot mit Käse', 350, 'früher', False),
      ('Hähnchen mit Reis', 640, 'früher', True), ('Joghurt mit Nüssen', 260, 'früher', False)]

def mhead():
    return head('Mahlzeiten', '')

def search(ph='Mahlzeit suchen', h=34, right=''):
    return row(ic('search', 15, X.mute, 1.8), t(ph, 11, X.mute, extra='flex:1'), right, gap=7,
               st=f'height:{h}px;padding:0 12px;border-radius:{min(X.br, h // 2)}px;background:{X.card};border:1px solid {X.line};flex:none')

def mark(on, size=15):
    return ic('bookmark', size, X.acct if on else X.mute, 1.7, fill=X.acct if on else 'none')

def lrow(n, sub, *right, th=28, pad=7, fs=11):
    return row(thumb(th) if th else '', col(t(n, fs, w=600), t(sub, 9, X.mute), gap=2, st='flex:1;min-width:0'), *right, gap=6, st=f'padding:{pad}px 0')

def lcard(rows, st=''):
    kids = []
    for i, r in enumerate(rows):
        if i: kids.append(hr())
        kids.append(r)
    return card(*kids, pad=8, st='padding-top:2px;padding-bottom:2px;' + st)

def mpage(kids, **kw):
    return page(kids, hd=mhead(), active=1, **kw)

def m1():
    rows = [lrow(n, f'{k} kcal · {w}', mark(f), roundbtn(26)) for n, k, w, f in ML]
    return mpage([search(), seg(['Zuletzt', 'Gemerkt', 'Alle'], 0), lcard(rows), t('Ein Tipp auf das Plus trägt die Mahlzeit für heute ein.', 9, X.mute, extra='text-align:center')])

def mtile(n, k, f, h=38, new=False):
    if new:
        return card(d('flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:6px', ic('camera', 22, X.acct, 1.6), t('Neue Mahlzeit', 10, X.acct, 700), t('per Foto eintragen', 9, X.mute)),
                    pad=9, st=f'flex:1;min-width:0;display:flex;background:transparent;border:1.5px dashed {X.acct};')
    banner = d(f'position:relative;height:{h}px;border-radius:{min(X.r, 9)}px;background:{X.soft};display:flex;align-items:center;justify-content:center', ic('bowl', 20, X.acct, 1.6),
               d('position:absolute;right:6px;top:6px', mark(f, 13)))
    return card(banner, t(n, 10, w=600, extra='min-height:24px'), row(num(f'{k} kcal', 10), sp(), roundbtn(24)), pad=9, gap=6, st='flex:1;min-width:0;')

def m2():
    favs = row(*[mtile(n, k, f) for n, k, w, f in ML if f], gap=8, al='stretch')
    rest = [lrow(n, f'{k} kcal · {w}', roundbtn(26)) for n, k, w, f in ML if not f]
    lab = lambda x, icn: row(ic(icn, 12, X.mute, 1.8), t(x, 10, X.mute, 700), gap=5)
    return mpage([search(), lab('Gemerkt', 'bookmark'), favs, lab('Zuletzt gegessen', 'clock'), lcard(rest)])

def m3():
    tiles = [mtile(n, k, f, h=36) for n, k, w, f in ML] + [mtile('', 0, False, new=True)]
    rows = [row(tiles[i], tiles[i + 1], gap=8, al='stretch') for i in (0, 2, 4)]
    return mpage([search(), *rows])

def m4():
    top = card(row(col(t('Heute noch offen', 10, X.lowfg, 700), row(num('1.940', 22, X.lowfg, 700), t('kcal', 10, X.lowfg, 700), gap=3, al='baseline'), gap=2), sp(),
                   t('Der Balken zeigt, wie viel vom Rest eine Mahlzeit deckt.', 9, X.lowfg, extra='width:112px')), bg=X.lowbg, st=f'border-color:{X.lowbg};')
    rows = [row(col(row(t(n, 11, w=600, extra='flex:1'), num(f'{k} kcal', 10)), bar(k / 1940, X.acc, 5), gap=5, st='flex:1;min-width:0'), roundbtn(26), gap=9, st='padding:8px 0')
            for n, k, w, f in sorted(ML, key=lambda x: -x[1])]
    return mpage([top, lcard(rows), search('Andere Mahlzeit suchen')])

def m5():
    kids = []
    for i, (n, k, w, f) in enumerate(ML):
        if i: kids.append(hr())
        body = row(thumb(28), col(t(n, 11, w=600), t(f'{k} kcal · {w}', 9, X.mute), gap=2, st='flex:1;min-width:0'), gap=7, st='flex:1;min-width:0;padding:8px 9px')
        act = d(f'width:74px;flex:none;align-self:stretch;background:{X.acc};color:{X.on};display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;font-size:9px;font-weight:700;line-height:1.15;text-align:center',
                ic('plus', 13, X.on, 2.6), s('Heute eintragen')) if i == 2 else d('padding-right:9px', ic('chevl', 11, X.mute, 2))
        kids.append(row(body, act, gap=0))
    c_ = card(*kids, pad=0, st='overflow:hidden;')
    return mpage([search(), seg(['Zuletzt', 'Gemerkt', 'Alle'], 0), c_, row(ic('chevl', 11, X.mute, 2), t('Zeile nach links wischen: für heute eintragen', 9, X.mute), gap=4, ju='center')])

def m6():
    groups, cur = [], None
    for n, k, w, f in sorted(ML, key=lambda x: x[0].replace('ä', 'a')):
        if n[0] != cur:
            cur = n[0]
            groups.append(row(t(cur, 12, X.acct, 700), d(f'flex:1;height:1px;background:{X.line}'), gap=7, st='padding-top:4px'))
        groups.append(row(col(t(n, 11, w=600), t(f'{k} kcal', 9, X.mute), gap=2, st='flex:1;min-width:0'), mark(f), roundbtn(26), gap=8, st='padding:2px 0'))
    present = {x[0][0] for x in ML}
    idx = col(*[t(ch, 9, X.acct if ch in present else X.mute, 700 if ch in present else 400, 'text-align:center;line-height:1.38') for ch in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'], gap=0, st='width:14px;flex:none')
    return mpage([search(), row(col(*groups, gap=7, st='flex:1;min-width:0'), idx, gap=8, al='flex-start')])

def m7():
    chips = [row(t(n, 10, w=600), t(f'{k} kcal', 9, X.mute), ic('plus', 11, X.acct, 2.6), gap=5, st=f'height:27px;padding:0 10px;border-radius:999px;background:{X.card};border:1px solid {X.line};white-space:nowrap') for n, k, w, f in ML]
    favs = [lrow(n, f'{k} kcal', roundbtn(26), pad=6) for n, k, w, f in ML if f]
    return mpage([t('Was hast du gegessen?', 17, w=700, extra='letter-spacing:-.3px'), search('Name eingeben', 42, ic('camera', 17, X.acct, 1.7)),
                  t('Zuletzt gegessen: antippen trägt für heute ein', 10, X.mute, 700), d('display:flex;flex-wrap:wrap;gap:5px', *chips),
                  t('Gemerkt', 10, X.mute, 700), lcard(favs)], gap=7)

def m8():
    def box(on):
        return d(f'width:20px;height:20px;border-radius:6px;flex:none;display:flex;align-items:center;justify-content:center;' + (f'background:{X.acc}' if on else f'border:1.5px solid {X.mute}'), ic('check', 12, X.on, 2.8) if on else '')
    rows = [row(box(n in ('Haferflocken mit Beeren', 'Hähnchen mit Reis')), col(t(n, 11, w=600), t(f'{k} kcal · {w}', 9, X.mute), gap=2, st='flex:1;min-width:0'), mark(f), gap=8, st='padding:7px 0') for n, k, w, f in ML]
    summ = card(row(col(t('2 gewählt', 9, X.mute, 700), num('1.060 kcal', 13), gap=2), sp(), pillbtn('Für heute eintragen')), pad=9)
    return mpage([search(), lcard(rows), summ])

def m9():
    def big(n, k, w, f):
        banner = d(f'position:relative;height:58px;border-radius:{min(X.r, 10)}px;background:{X.soft};display:flex;align-items:center;justify-content:center', ic('bowl', 28, X.acct, 1.4), d('position:absolute;right:8px;top:8px', mark(f)))
        return card(banner, row(t(n, 13, w=700, extra='flex:1'), num(f'{k} kcal', 11)), t(w, 9, X.mute), btn('Heute eintragen', 'again', h=30), gap=6)
    dots = row(*[d(f'width:{14 if i == 0 else 5}px;height:5px;border-radius:3px;background:{X.acc if i == 0 else X.cell}') for i in range(3)], t('wischen für weitere', 9, X.mute, extra='margin-left:4px'), gap=4, ju='center')
    return mpage([search(), big(*ML[0]), big(*ML[3]), dots])

def m10():
    W = (30, 22, 26)
    hd_ = row(t('Mahlzeit', 9, X.mute, 700, 'flex:1'), t('kcal', 9, X.mute, 700, f'width:{W[0]}px;text-align:right'), d(f'width:{W[1]}px;display:flex;justify-content:center', ic('bookmark', 11, X.mute, 1.8)),
              d(f'width:{W[2]}px;display:flex;justify-content:center', ic('plus', 11, X.mute, 2.4)), gap=6, st='padding:7px 0 6px')
    rows = [hd_] + [row(col(t(n, 10, w=600), t(w, 9, X.mute), gap=1, st='flex:1;min-width:0'), num(k, 11, extra=f'width:{W[0]}px;text-align:right'),
                        d(f'width:{W[1]}px;display:flex;justify-content:center', mark(f, 14)), roundbtn(26), gap=6, st='padding:6px 0') for n, k, w, f in ML]
    return mpage([search(), row(ic('sort', 13, X.mute, 1.8), t('Sortiert: zuletzt gegessen', 10, X.mute, 600), gap=5), lcard(rows), btn('Neue Mahlzeit per Foto', 'camera', outline=True, h=34)])

MA = [
 (1, 'Suche, drei Reiter, Plus', m1, 'Oben suchen, darunter Zuletzt, Gemerkt, Alle; jede Zeile hat ein Plus, ein Tipp und die Mahlzeit steht bei heute. Am einfachsten zu verstehen, dafür ohne Überraschung.'),
 (2, 'Gemerkt oben, Zuletzt darunter', m2, 'Gemerkte Mahlzeiten als zwei große Felder, darunter die zuletzt gegessenen als Liste. Kein Umschalten nötig, zeigt aber weniger Mahlzeiten auf einmal.'),
 (3, 'Was passt in den Rest', m4, 'Oben steht, was heute noch offen ist, und jede Mahlzeit zeigt als Balken, wie viel davon sie deckt. Hilft beim Auffüllen für den Muskelaufbau, die Suche rutscht aber nach unten.'),
 (4, 'Suche zuerst', m7, 'Große Frage und großes Suchfeld, darunter die letzten Mahlzeiten als antippbare Schildchen. Schnell für Leute, die tippen, wirkt aber etwas voll.'),
 (5, 'Raster aus Feldern', m3, 'Mahlzeiten als Felder in zwei Spalten mit Platz für das Foto, dazu ein Feld für neue Mahlzeiten. Schön mit echten Fotos, aber man sieht weniger auf einmal.'),
 (6, 'Kleine Tabelle', m10, 'Dichte Tabelle mit Kalorien, Merken und Plus in Spalten. Sehr viel auf wenig Platz, sieht aber nach Arbeit aus.'),
 (7, 'Kartei von A bis Z', m6, 'Alle Mahlzeiten nach Buchstaben sortiert mit Leiste am Rand. Gut bei sehr vielen Mahlzeiten, am Anfang wirkt es leer.'),
 (8, 'Wischen zum Eintragen', m5, 'Aufgeräumte Liste, eine Zeile nach links wischen trägt sie für heute ein. Sauber, aber das Wischen muss man erst kennen.'),
 (9, 'Mehrere auf einmal', m8, 'Mahlzeiten ankreuzen und zusammen für heute eintragen, die Summe steht unten. Praktisch für ganze Tage, braucht aber zwei Tipps statt einem.'),
 (10, 'Große Karten', m9, 'Jede Mahlzeit als große Karte mit breitem Knopf. Sehr deutlich, aber man sieht nur zwei Mahlzeiten und muss viel wischen.'),
]
for r_, n_, f_, de_ in MA: add('Mahlzeiten', r_, n_, de_, f_())

# ================================================================ 5. FORTSCHRITT
ZB, ZG, ZY, ZR = '#8FB4E6', '#3E9A6C', '#E9B44C', '#B94A3F'      # BMI-Bereiche: niedrig, normal, erhöht, hoch

def fpage(kids, **kw):
    return page(kids, hd=head('Fortschritt', ''), active=3, H=668, **kw)

def wtrack(h=8, fill=None, track=None, fg=None, mute=None, knob=None):
    fill, fg, mute = fill or X.acc, fg or X.ink, mute or X.mute
    line = d(f'position:absolute;left:0;right:0;top:19px;height:{h}px;border-radius:{h}px;background:{track or X.track}',
             d(f'width:20%;height:100%;border-radius:{h}px;background:{fill}'))
    ticks = ''.join(d(f'position:absolute;left:{p}%;top:{19 + h / 2 - 1.5}px;width:3px;height:3px;margin-left:-1.5px;border-radius:2px;background:{X.cell}') for p in (40, 60, 80))
    dotm = d(f'position:absolute;left:20%;top:{19 + h / 2 - 8}px;width:16px;height:16px;margin-left:-8px;border-radius:8px;background:{knob or X.card};border:4px solid {fill}')
    now = t('jetzt 79,3 kg', 9, fg, 700, 'position:absolute;left:20%;top:0;transform:translateX(-50%);white-space:nowrap')
    ends = row(t('Start 78,3 kg', 9, mute), t('Ziel 83,3 kg', 9, mute, 600), ju='space-between', st=f'position:absolute;left:0;right:0;top:{19 + h + 7}px')
    return d(f'position:relative;height:{19 + h + 19}px;margin:0 6px', line, ticks, dotm, now, ends)

def bmiscale(h=8, labels=True):
    zones = d(f'position:absolute;left:0;right:0;top:6px;height:{h}px;display:flex;gap:2px', *[d(f'width:{w}%;background:{c};border-radius:{h}px;flex:auto') for w, c in ((17.5, ZB), (32.5, ZG), (25, ZY), (25, ZR))])
    mk_ = d(f'position:absolute;left:42%;top:1px;width:4px;height:{h + 10}px;margin-left:-2px;border-radius:2px;background:{X.ink};box-shadow:0 0 0 1.5px {X.card}')
    lab = ''.join(t(x, 9, X.mute, extra=f'position:absolute;left:{p}%;top:{h + 12}px;transform:translateX(-50%)') for x, p in (('18,5', 17.5), ('25', 50), ('30', 75))) if labels else ''
    return d(f'position:relative;height:{h + (24 if labels else 12)}px', zones, mk_, lab)

def bullet(val, target, mx=3000, color=None, h=10):
    return d(f'position:relative;height:{h + 8}px', d(f'position:absolute;left:0;right:0;top:4px;height:{h}px;border-radius:{h}px;background:{X.track}'),
             d(f'position:absolute;left:0;top:4px;height:{h}px;width:{val / mx * 100:.1f}%;border-radius:{h}px;background:{color or X.acc}'),
             d(f'position:absolute;left:{target / mx * 100:.1f}%;top:0;width:3px;height:{h + 8}px;margin-left:-1.5px;border-radius:2px;background:{X.ink}'))

def seg5(h=6, on=None, off=None):
    return row(*[d(f'flex:1;height:{h}px;border-radius:{h}px;background:{(on or X.acc) if i == 0 else (off or X.track)}') for i in range(5)], gap=3)

def big(v, unit='', size=22, c=None, w=None):
    return row(num(v, size, c, w), t(unit, 10, c or X.mute, 600) if unit else '', gap=3, al='baseline')

lab_ = lambda x, c=None: t(x, 10, c or X.mute, 700)
up_ = lambda: chip('ok', '+1,0 kg seit Start', 'up')

def en_card():
    br = lambda l, v, c, n: row(t(l, 10, w=500, extra='width:62px'), bar(v / 3000, c, 8, st='flex:1'), num(n, 11, extra='width:34px;text-align:right'))
    return card(lab_('Gegessen und verbraucht im Schnitt'), br('Gegessen', 2430, X.acc, '2.430'), br('Verbraucht', 2650, X.ink, '2.650'), t('Du isst am Tag 220 kcal weniger, als du verbrauchst.', 9, X.lowfg, 600), gap=7)

def kc_card(h=10):
    return card(row(lab_('Tageskalorien im Schnitt'), sp(), chip('low')), row(big('2.430', 'kcal'), sp(), row(d(f'width:3px;height:11px;border-radius:2px;background:{X.ink}'), t('Ziel 2.840 kcal', 9, X.mute), gap=4)), bullet(2430, 2840, h=h), gap=7)

def two_tiles():
    t1 = card(lab_('Veränderung'), big('+1,0', 'kg'), t('seit dem Start', 9, X.mute), gap=3, st='flex:1')
    t2 = card(lab_('Weg zum Ziel'), big('4,0', 'kg fehlen'), seg5(), gap=5, st='flex:1')
    return row(t1, t2, gap=8, al='stretch')

def f1():
    g = card(row(col(lab_('Gewicht'), big('79,3', 'kg', 30), gap=3), sp(), col(up_(), t('noch 4,0 kg bis zum Ziel', 9, X.mute), gap=4, st='align-items:flex-end')), wtrack(), gap=10)
    kc = card(row(lab_('Tageskalorien im Schnitt'), sp(), chip('low')), row(big('2.430', 'kcal'), sp(), row(d(f'width:3px;height:11px;border-radius:2px;background:{X.ink}'), t('Ziel 2.840 kcal', 9, X.mute), gap=4)), bullet(2430, 2840), gap=7)
    br = lambda l, v, c, n: row(t(l, 10, w=500, extra='width:62px'), bar(v / 3000, c, 8, st='flex:1'), num(n, 11, extra='width:34px;text-align:right'))
    en = card(lab_('Gegessen und verbraucht im Schnitt'), br('Gegessen', 2430, X.acc, '2.430'), br('Verbraucht', 2650, X.ink, '2.650'), t('Du isst am Tag 220 kcal weniger, als du verbrauchst.', 9, X.lowfg, 600), gap=7)
    bm = card(row(lab_('BMI'), sp(), chip('ok', 'im Normalbereich')), row(big('23,4'), d('flex:1;margin-left:10px', bmiscale())), gap=4)
    t1 = card(lab_('Veränderung'), big('+1,0', 'kg'), t('seit dem Start', 9, X.mute), gap=3, st='flex:1')
    t2 = card(lab_('Weg zum Ziel'), big('1 von 5', 'kg'), seg5(), gap=5, st='flex:1')
    return fpage([g, kc, en, bm, row(t1, t2, gap=8, al='stretch')])

def scale_svg(w=214, h=92):
    ln_ = X.ink
    return svg(w, h, f'<path d="M107 20v62M80 84h54" stroke="{ln_}" stroke-width="2" stroke-linecap="round"/><path d="M37 11L177 27" stroke="{ln_}" stroke-width="2.5" stroke-linecap="round"/>'
               f'<circle cx="107" cy="19" r="4" fill="{X.card}" stroke="{ln_}" stroke-width="2"/><path d="M37 11L19 44M37 11L55 44M177 27L159 60M177 27L195 60" stroke="{X.mute}" stroke-width="1.2"/>'
               f'<path d="M13 44h48a24 11 0 0 1-48 0z" fill="{X.soft}" stroke="{X.acct}" stroke-width="1.6"/><path d="M153 60h48a24 11 0 0 1-48 0z" fill="{X.track}" stroke="{ln_}" stroke-width="1.6"/>', 'width:100%')

def f2():
    lbl = row(col(t('Gegessen', 9, X.mute, 600), num('2.430 kcal', 12), gap=2), col(num('220', 20, X.lowfg, 700), t('kcal zu wenig', 9, X.lowfg, 700), gap=1, st='align-items:center'),
              col(t('Verbraucht', 9, X.mute, 600, 'text-align:right'), num('2.650 kcal', 12), gap=2, st='align-items:flex-end'), ju='space-between', al='flex-end')
    w_ = card(lab_('Energie am Tag im Schnitt'), scale_svg(), lbl, hr(), t('Dein Plan sieht 2.840 kcal am Tag vor. Im Schnitt isst du 2.430 kcal.', 9, X.mute), gap=7)
    g = card(row(col(lab_('Gewicht'), big('79,3', 'kg', 24), gap=3), sp(), col(up_(), t('noch 4,0 kg bis zum Ziel', 9, X.mute), gap=4, st='align-items:flex-end')), wtrack(), gap=8)
    t1 = card(lab_('BMI'), big('23,4'), bmiscale(labels=False), t('Normalbereich', 9, X.okfg, 700), gap=4, st='flex:1;min-width:0')
    t2 = card(lab_('Tageskalorien'), big('2.430', 'kcal'), bullet(2430, 2840, h=8), t('Strich: Ziel 2.840 kcal', 9, X.mute), gap=4, st='flex:1;min-width:0')
    return fpage([w_, g, row(t1, t2, gap=8, al='stretch'), two_tiles()])

def f3():
    sw, sh, x0, base = 36, 29, 30, 178
    body = f'<rect x="4" y="{base - 8}" width="{x0 - 4}" height="8" rx="2" fill="{X.cell}"/>'
    labels = ''
    for i in range(5):
        top = base - 8 - sh * (i + 1)
        body += f'<rect x="{x0 + sw * i}" y="{top}" width="{sw - 2}" height="{base - top}" rx="3" fill="{X.acc if i == 0 else X.track}"/>'
        labels += t(f'{79.3 + i:.1f}'.replace('.', ','), 9, X.on if i == 0 else X.mute, 700 if i in (0, 4) else 500, f'position:absolute;left:{x0 + sw * i + 4}px;top:{top + 5}px;width:{sw - 10}px;text-align:center;background:{X.acc if i == 0 else X.track}')
    top1 = base - 8 - sh
    body += f'<circle cx="{x0 + sw / 2 - 1}" cy="{top1 - 11}" r="7" fill="{X.card}" stroke="{X.ink}" stroke-width="2.5"/>'
    fx = x0 + sw * 4 + sw / 2 - 1
    ftop = base - 8 - sh * 5
    body += f'<path d="M{fx} {ftop}v-20" stroke="{X.ink}" stroke-width="2" stroke-linecap="round"/><path d="M{fx} {ftop - 20}l13 4.5-13 4.5z" fill="{X.acc}"/>'
    labels += t('Start 78,3', 9, X.mute, extra=f'position:absolute;left:0;top:{base - 8 - 26}px;width:{x0 - 2}px;line-height:1.15')
    labels += t('du', 9, X.ink, 700, f'position:absolute;left:{x0}px;top:{top1 - 32}px;width:{sw - 2}px;text-align:center')
    labels += t('Ziel', 9, X.ink, 700, f'position:absolute;left:{x0 + sw * 4 - 26}px;top:{ftop - 20}px')
    hero = card(row(col(lab_('Gewicht in Stufen'), big('79,3', 'kg', 26), gap=3), sp(), col(up_(), t('noch 4 Stufen bis zum Ziel', 9, X.mute), gap=4, st='align-items:flex-end')),
                d(f'position:relative;height:{base}px', svg(214, base, body), labels), gap=4)
    rw = lambda title, val, gauge, cap: col(row(t(title, 11, w=600), sp(), num(val, 12)), gauge, t(cap, 9, X.mute), gap=5)
    lst = card(rw('BMI', '23,4', bmiscale(labels=False), 'Normalbereich: 18,5 bis 25'), hr(), rw('Tageskalorien im Schnitt', '2.430 kcal', bullet(2430, 2840, h=8), 'Strich: Ziel 2.840 kcal'), hr(),
               rw('Verbrauch im Schnitt', '2.650 kcal', bar(2650 / 3000, X.ink, 8), '220 kcal mehr verbraucht als gegessen'), gap=9)
    return fpage([hero, lst])

def f4():
    def strip(title, val, gauge, cap, extra=''):
        return col(row(t(title, 11, w=600, extra='white-space:nowrap'), num(val, 13), gap=2, ju='space-between'), gauge, row(t(cap, 9, X.mute), sp(), extra) if cap else '', gap=8)
    c_ = card(strip('Gewicht bis zum Ziel', '79,3 kg', wtrack(), ''), hr(),
              strip('Gewichtsveränderung', '+1,0 kg', seg5(8), '1 von 5 kg geschafft, noch 4,0 kg', ''), hr(),
              strip('Tageskalorien im Schnitt', '2.430 kcal', bullet(2430, 2840), 'Strich: Ziel 2.840 kcal', chip('low')), hr(),
              strip('Verbrauch im Schnitt', '2.650 kcal', bar(2650 / 3000, X.ink, 10), '220 kcal mehr als gegessen', ''), hr(),
              strip('BMI', '23,4', bmiscale(), '', ''), row(t('Normal: 18,5 bis 25', 9, X.mute), sp(), chip('ok', 'im Normalbereich')), gap=14, pad=12)
    return fpage([c_])

def f5():
    on2 = '#D9EDE1'
    tube = d(f'position:relative;width:10px;border-radius:5px;background:rgba(255,255,255,.28);flex:none', d(f'position:absolute;left:0;right:0;bottom:0;height:20%;border-radius:5px;background:{X.on}'),
             d(f'position:absolute;left:-3px;bottom:20%;width:16px;height:16px;margin-bottom:-8px;border-radius:8px;background:{X.acc};border:3.5px solid {X.on}'))
    marks = col(col(t('Ziel', 9, on2, 600), num('83,3 kg', 11, X.on), gap=1), sp(), col(t('jetzt', 9, on2, 600), num('79,3 kg', 11, X.on), gap=1, st='margin-bottom:12px'), col(t('Start', 9, on2, 600), num('78,3 kg', 11, X.on), gap=1), gap=0)
    g = card(t('Gewicht', 10, on2, 700), big('79,3', 'kg', 30, X.on), row(tube, marks, gap=10, al='stretch', st='flex:1;margin-top:6px'), bg=X.acc, gap=3, st=f'flex:1.1;min-width:0;border-color:{X.acc};display:flex;flex-direction:column;')
    b = card(lab_('BMI'), big('23,4'), bmiscale(labels=False), t('Normalbereich', 9, X.okfg, 700), gap=4)
    v = card(lab_('Veränderung', X.okfg), big('+1,0', 'kg', 22, X.okfg, 700), t('seit dem Start', 9, X.okfg), gap=3, bg=X.okbg, st=f'border-color:{X.okbg};')
    kc = card(row(lab_('Tageskalorien im Schnitt'), sp(), chip('low')), row(big('2.430', 'kcal', 24), sp(), row(d(f'width:3px;height:11px;border-radius:2px;background:{X.ink}'), t('Ziel 2.840 kcal', 9, X.mute), gap=4)), bullet(2430, 2840, h=12), gap=7)
    e = card(row(ic('flame', 13, X.acct), lab_('Verbrauch'), gap=4), big('2.650', 'kcal'), t('im Schnitt am Tag', 9, X.mute), gap=3, st='flex:1;min-width:0')
    z = card(row(ic('flag', 13, X.acct), lab_('Weg zum Ziel'), gap=4), big('4,0', 'kg fehlen'), seg5(), gap=5, st='flex:1;min-width:0')
    return fpage([row(g, col(b, v, gap=8, st='flex:1;min-width:0'), gap=8, al='stretch'), kc, row(e, z, gap=8, al='stretch'), en_card()])

def f6():
    Hc = 150
    def colm(val, lab, hpx, look):
        return col(num(val, 11), d(f'height:{Hc}px;display:flex;align-items:flex-end', d(f'width:30px;height:{hpx:.0f}px;border-radius:7px 7px 3px 3px;{look}')), t(lab, 9, X.mute, 500, 'text-align:center;white-space:nowrap'), gap=4, st='flex:1;align-items:center;min-width:0')
    c1 = card(lab_('Kalorien am Tag'), row(colm('2.840', 'Ziel', Hc, f'border:1.5px dashed {X.ink};background:{X.track}'), colm('2.430', 'Essen', 2430 / 2840 * Hc, f'background:{X.acc}'),
                                         colm('2.650', 'Verbrauch', 2650 / 2840 * Hc, f'background:{X.ink}'), gap=0, al='flex-end'), t('Essen und Verbrauch: Schnitt', 9, X.mute), gap=7, st='flex:1;min-width:0')
    tube = d(f'position:relative;width:12px;height:{Hc}px;border-radius:6px;background:{X.track};flex:none', d(f'position:absolute;left:0;right:0;bottom:0;height:20%;border-radius:6px;background:{X.acc}'),
             d(f'position:absolute;left:-3px;bottom:20%;width:18px;height:18px;margin-bottom:-9px;border-radius:9px;background:{X.card};border:4px solid {X.acc}'))
    marks = d(f'position:relative;height:{Hc}px;flex:1', t('Ziel 83,3', 9, X.ink, 700, 'position:absolute;left:0;top:0;width:30px;line-height:1.15'), t('jetzt 79,3', 9, X.acct, 700, f'position:absolute;left:0;bottom:{Hc * .2 + 2}px;width:30px;line-height:1.15'),
              t('Start 78,3', 9, X.mute, extra='position:absolute;left:0;bottom:-2px;width:30px;line-height:1.15'))
    c2 = card(lab_('Gewicht'), d('height:11px'), row(tube, marks, gap=9), t('in kg', 9, X.mute), gap=6, st='width:74px;flex:none')
    bm = card(row(lab_('BMI'), sp(), chip('ok', 'im Normalbereich')), row(big('23,4'), d('flex:1;margin-left:10px', bmiscale())), gap=4)
    t1 = card(lab_('Veränderung'), big('+1,0', 'kg'), t('seit dem Start', 9, X.mute), gap=3, st='flex:1')
    t2 = card(lab_('Weg zum Ziel'), big('4,0', 'kg fehlen'), seg5(), gap=5, st='flex:1')
    return fpage([row(c1, c2, gap=8, al='stretch'), bm, row(t1, t2, gap=8, al='stretch'), kc_card()])

def f7():
    Y = lambda y: round(y * 1.3, 1)
    pts = [(14, 138), (104, 127), (86, 104), (128, 92), (112, 70), (144, 56), (150, 30)]
    path = 'M' + 'L'.join(f'{x} {Y(y)}' for x, y in pts)
    mx_, my_ = 64.1, Y(131.9)
    Hm = Y(146)
    body = (f'<path d="M0 {Hm}L58 {Y(78)}L86 {Y(100)}L150 {Y(28)}L214 {Hm}Z" fill="{X.soft}"/><path d="M130 {Y(51)}L150 {Y(28)}L168 {Y(49)}L158 {Y(45)}L150 {Y(52)}L141 {Y(45)}Z" fill="{X.card}"/>'
            f'<path d="{path}" stroke="{X.mute}" stroke-width="1.8" stroke-dasharray="2 5" stroke-linecap="round"/><path d="M14 {Y(138)}L{mx_} {my_}" stroke="{X.acc}" stroke-width="3.5" stroke-linecap="round"/>'
            f'<circle cx="14" cy="{Y(138)}" r="3.5" fill="{X.acc}"/><circle cx="{mx_}" cy="{my_}" r="6.5" fill="{X.card}" stroke="{X.acc}" stroke-width="3.5"/>'
            f'<path d="M150 {Y(30)}V{Y(30) - 24}" stroke="{X.ink}" stroke-width="2" stroke-linecap="round"/><path d="M150 {Y(30) - 24}l14 5-14 5z" fill="{X.acc}"/>')
    labels = (t('Ziel 83,3 kg', 10, X.ink, 700, f'position:absolute;right:70px;top:{Y(30) - 26}px;white-space:nowrap') + t('du: 79,3 kg', 10, X.ink, 700, f'position:absolute;left:36px;top:{my_ - 27}px;white-space:nowrap'))
    hero = card(row(lab_('Weg zum Ziel'), sp(), up_()), d(f'position:relative;height:{Hm}px', svg(214, Hm, body), labels), row(t('Start 78,3 kg', 9, X.mute), sp(), t('noch 4,0 kg bergauf', 9, X.mute, 600)), gap=6)
    tl = lambda *k: card(*k, gap=4, st='flex:1;min-width:0')
    a = tl(lab_('BMI'), big('23,4'), bmiscale(labels=False), t('Normalbereich', 9, X.okfg, 700))
    b = tl(lab_('Veränderung'), big('+1,0', 'kg'), seg5(), t('1 von 5 kg geschafft', 9, X.mute))
    c_ = tl(lab_('Tageskalorien'), big('2.430', 'kcal'), bullet(2430, 2840, h=8), t('Schnitt · Ziel 2.840', 9, X.mute))
    e = tl(lab_('Verbrauch'), big('2.650', 'kcal'), bar(2650 / 3000, X.ink, 8, st='margin:4px 0'), t('Schnitt am Tag', 9, X.mute))
    return fpage([hero, row(a, b, gap=8, al='stretch'), row(c_, e, gap=8, al='stretch')])

def f8():
    mm = lambda m: col(row(t(MON[m - 1], 10, w=700), t(f'{cnt(m)} Tage', 9, X.mute, extra='white-space:nowrap'), gap=2, ju='space-between'), minimonth(m, 11, 3), gap=6, st='width:95px')
    top = card(row(big('21', 'Tage eingetragen', 28), sp(), row(sq(X.acc), t('Eintrag', 9, X.mute), gap=4)), row(mm(11), mm(12), ju='space-between', al='flex-start'), gap=10)
    rw = lambda title, val, gauge: row(t(title, 11, w=500, extra='flex:1;white-space:nowrap'), num(val, 12), d('width:62px;flex:none;margin-left:6px', gauge), gap=4, st='min-height:27px')
    mini = d(f'position:relative;height:16px', d(f'position:absolute;left:0;right:0;top:5px;height:6px;border-radius:3px;background:{X.track}', d(f'width:20%;height:100%;border-radius:3px;background:{X.acc}')),
             d(f'position:absolute;left:20%;top:2px;width:12px;height:12px;margin-left:-6px;border-radius:6px;background:{X.card};border:3px solid {X.acc}'))
    lst = card(rw('Gewicht', '79,3 kg', mini), hr(), rw('Veränderung', '+1,0 kg', seg5()), hr(), rw('Bis zum Ziel', '4,0 kg', bar(.2, X.acc, 6)), hr(), rw('BMI', '23,4', bmiscale(6, False)), hr(),
               rw('Kalorien (Schnitt)', '2.430', bullet(2430, 2840, h=6)), hr(), rw('Verbrauch (Schnitt)', '2.650', bar(2650 / 3000, X.ink, 6)), gap=8)
    return fpage([top, lst, t('Ziel am Tag: 2.840 kcal · Zielgewicht 83,3 kg', 9, X.mute, extra='text-align:center')])

def arc(w, r, sw, segs, marker=None):
    top = 5 if marker is not None else 0
    h = r + sw / 2 + 2 + top
    cx, cy = w / 2, r + sw / 2 + top
    L = 3.14159265 * r
    pth = f'M{cx - r} {cy}A{r} {r} 0 0 1 {cx + r} {cy}'
    body = f'<path d="{pth}" stroke="{X.track}" stroke-width="{sw}" stroke-linecap="round"/>'
    for a0, a1, c in segs:
        body += f'<path d="{pth}" stroke="{c}" stroke-width="{sw}" stroke-dasharray="{(a1 - a0) * L:.1f} 1000" stroke-dashoffset="{-a0 * L:.1f}" stroke-linecap="{"round" if a0 == 0 and marker is None else "butt"}"/>'
    if marker is not None:
        import math
        ang = math.pi * (1 - marker)
        mx_, my_ = cx + r * math.cos(ang), cy - r * math.sin(ang)
        body += f'<circle cx="{mx_:.1f}" cy="{my_:.1f}" r="{sw / 2 + 2.5}" fill="{X.card}" stroke="{X.ink}" stroke-width="3"/>'
    return svg(w, h, body), h

def f9():
    a1, h1_ = arc(190, 84, 13, [(0, .2, X.acc)])
    mid = d('position:absolute;left:0;right:0;bottom:0;display:flex;flex-direction:column;align-items:center;gap:3px', t('Gewicht', 10, X.mute, 700), big('79,3', 'kg', 28), up_())
    g = card(d(f'position:relative;height:{h1_}px;display:flex;justify-content:center', a1, mid), row(t('Start 78,3 kg', 9, X.mute), sp(), t('noch 4,0 kg', 9, X.ink, 700), sp(), t('Ziel 83,3 kg', 9, X.mute)), gap=6)
    a2, h2_ = arc(94, 40, 9, [(0, 2430 / 2840, X.acc)])
    a3, h3_ = arc(94, 40, 9, [(0, .17, ZB), (.18, .495, ZG), (.505, .745, ZY), (.755, 1, ZR)], marker=.42)
    inner = lambda v, u: d('position:absolute;left:0;right:0;bottom:-2px;display:flex;flex-direction:column;align-items:center;gap:1px', num(v, 15, w=600), t(u, 9, X.mute))
    k_ = card(lab_('Tageskalorien'), d(f'position:relative;height:{h2_}px;display:flex;justify-content:center', a2, inner('2.430', 'von 2.840')), t('Schnitt gegen Ziel', 9, X.mute, extra='text-align:center'), gap=6, st='flex:1;min-width:0')
    b_ = card(lab_('BMI'), d(f'position:relative;height:{h3_}px;display:flex;justify-content:center', a3, inner('23,4', 'normal')), t('Normal: 18,5 bis 25', 9, X.mute, extra='text-align:center'), gap=6, st='flex:1;min-width:0')
    t1 = card(lab_('Verbrauch im Schnitt'), big('2.650', 'kcal'), t('220 kcal mehr als gegessen', 9, X.lowfg, 600), gap=3, st='flex:1.25;min-width:0')
    t2 = card(lab_('Veränderung'), big('+1,0', 'kg'), t('seit dem Start', 9, X.mute), gap=3, st='flex:1;min-width:0')
    z = card(row(lab_('Weg zum Ziel'), sp(), t('1 von 5 kg geschafft', 9, X.mute)), seg5(8), gap=7)
    return fpage([g, row(k_, b_, gap=8, al='stretch'), row(t1, t2, gap=8, al='stretch'), z, en_card()])

def f10():
    def ln(v, unit, txt, gauge='', c=None):
        return row(col(num(v, 32, c), t(unit, 10, c or X.mute, 600), gap=3, st='width:98px;flex:none'), col(t(txt, 10, X.ink, extra='line-height:1.35'), gauge, gap=6, st='flex:1;min-width:0'), gap=8, al='flex-start', st=f'padding:15px 0;border-top:1px solid {X.line}')
    rows = [ln('79,3', 'kg Gewicht', 'Am Start waren es 78,3 kg. Dein Ziel sind 83,3 kg.', bar(.2, X.acc, 5)),
            ln('+1,0', 'kg Veränderung', 'So viel hast du seit dem Start zugelegt.', '', X.okfg),
            ln('4,0', 'kg bis zum Ziel', '1 von 5 kg ist geschafft.', seg5()),
            ln('23,4', 'BMI', 'Das liegt im Normalbereich von 18,5 bis 25.', bmiscale(6, False)),
            ln('2.430', 'kcal am Tag', 'So viel isst du im Schnitt. Dein Ziel sind 2.840 kcal.', bullet(2430, 2840, h=6), X.lowfg),
            ln('2.650', 'kcal Verbrauch', 'So viel verbrauchst du im Schnitt am Tag.', bar(2650 / 3000, X.ink, 5))]
    return fpage([col(*rows, gap=0, st=f'border-bottom:1px solid {X.line}')])

FO = [
 (1, 'Weg zum Ziel', f1, 'Oben das Gewicht als Strecke von Start bis Ziel mit dem heutigen Punkt, darunter Kalorien gegen Ziel, gegessen gegen verbraucht und der BMI als Farbband. Alle fünf Messpunkte ohne Linien- und Balkendiagramm.'),
 (2, 'Mosaik aus Feldern', f5, 'Felder in verschiedenen Größen, das Gewicht als großes grünes Feld mit senkrechter Strecke. Sieht am lebendigsten aus, die Felder sind aber unterschiedlich leicht zu lesen.'),
 (3, 'Fünf Messstreifen', f4, 'Fünf gleich gebaute Streifen untereinander, je ein Messpunkt mit Zahl und Marke. Am klarsten und einheitlich, aber weniger verspielt.'),
 (4, 'Bergweg zum Ziel', f7, 'Das Zielgewicht ist ein Gipfel, der Punkt zeigt, wie weit man ist. Macht Lust und ist unverwechselbar, braucht aber eine eigene Zeichnung.'),
 (5, 'Waage der Energie', f2, 'Eine Waage zeigt gegessen gegen verbraucht, darunter Gewicht, BMI und Kalorien. Das Bild erklärt die Energie sofort, zeigt aber nur den Schnitt.'),
 (6, 'Treppe in Kilo-Stufen', f3, 'Jedes Kilo ist eine Stufe, eine ist geschafft. Gut für kleine Erfolge, bei einem anderen Ziel als fünf Kilo muss die Treppe anders gebaut werden.'),
 (7, 'Säulen und Röhre', f6, 'Ziel, gegessen und verbraucht als drei Säulen, das Gewicht als Röhre daneben. Leicht zu vergleichen, kommt dem Balkenbild der alten App aber am nächsten.'),
 (8, 'Tagebuch in Punkten', f8, 'Oben die Tage mit Einträgen als Punktfelder, darunter alle Messpunkte als Zeilen. Zeigt den Fleiß, die eigentlichen Messwerte sind aber klein.'),
 (9, 'Zahlenblatt mit Sätzen', f10, 'Große Zahlen links, ein einfacher Satz rechts. Sehr leicht zu lesen, aber kaum Grafik und damit wenig Dashboard.'),
 (10, 'Halbe Bögen', f9, 'Halbe Bögen für Gewicht, Kalorien und BMI. Schnell erfasst, die runden Formen erinnern aber an die Ringe der alten App.'),
]
for r_, n_, f_, de_ in FO: add('Fortschritt', r_, n_, de_, f_())

# ================================================================ 6. PROFIL
PI = dict(
    ziel=('Ziel und Tagesmengen', 'flag', '2.840 kcal am Tag'), ang=('Meine Angaben', 'idcard', '79,3 kg · BMI 23,4'), dar=('Darstellung und Einheiten', 'sliders', 'Hell · Kilogramm'),
    eri=('Erinnerungen', 'bell', 'ans Eintragen erinnern'), exp=('Export und Sicherung', 'export', 'Daten als Datei sichern'), hil=('Hilfe und Fragen', 'help', 'Antworten und Kontakt'),
    dat=('Datenschutz und Rechtliches', 'shield', 'Was mit deinen Daten geschieht'), weg=('Alles löschen', 'trash', 'Entfernt alle Daten von diesem Gerät'))
REDBG = '#F8E4E1'

def ppage(kids, **kw):
    return page(kids, hd=head('Profil', ''), active=4, H=688, pad=10, **kw)

def pico(key, size=28):
    red = key == 'weg'
    return d(f'width:{size}px;height:{size}px;border-radius:{min(X.r, 9)}px;background:{REDBG if red else X.soft};display:flex;align-items:center;justify-content:center;flex:none', ic(PI[key][1], round(size * .55), X.red if red else X.acct, 1.7))

def prow(key, sub=True, icon=True, h=46, right=None, fs=11):
    title, icn, s_ = PI[key]
    red = key == 'weg'
    return row(pico(key) if icon else '', col(t(title, fs, X.red if red else X.ink, 600 if sub else 500), t(s_, 9, X.mute) if sub else '', gap=2, st='flex:1;min-width:0'),
               right if right is not None else ic('chev', 12, X.mute, 2), gap=8, st=f'min-height:{h}px')

def pgroup(keys, **kw):
    kids = []
    for i, k in enumerate(keys):
        if i: kids.append(hr())
        kids.append(prow(k, **kw))
    return card(*kids, pad=10, st='padding-top:2px;padding-bottom:2px;')

def plan_card():
    macs = row(*[col(row(dot(c, 6), t(l, 9, X.mute, 600), gap=4), num(f'{b} g', 12), gap=2, st=f'flex:{fx}') for (l, a, b, c), fx in zip(mac(), (1, 1.5, .8))], gap=6, st=f'padding-top:8px;border-top:1px solid {X.line}')
    return card(row(lab_('Dein Plan'), sp(), t('Ändern', 10, X.acct, 700)), row(big('2.840', 'kcal am Tag', 26), sp(), col(t('79,3 kg', 10, w=600, extra='text-align:right'), t('Ziel 83,3 kg', 9, X.mute), gap=1)), macs, gap=8)

def p1():
    return ppage([plan_card(), pgroup(['ziel', 'ang']), pgroup(['dar', 'eri', 'exp']), pgroup(['hil', 'dat']),
                  row(ic('trash', 13, X.red, 1.8), t('Alles löschen', 11, X.red, 700), gap=6, ju='center', st='height:34px')])

def p2():
    def tile(k):
        red = k == 'weg'
        return card(pico(k, 32), t(PI[k][0], 11, X.red if red else X.ink, 700, 'min-height:27px'), t(PI[k][2], 9, X.mute, extra='min-height:22px'), pad=10, gap=7, st='flex:1;min-width:0;' + (f'border-color:{X.red};' if red else ''))
    ks = ['ziel', 'ang', 'dar', 'eri', 'exp', 'hil', 'dat', 'weg']
    return ppage([row(tile(ks[i]), tile(ks[i + 1]), gap=8, al='stretch') for i in (0, 2, 4, 6)])

def p3():
    rows = [row(col(t(PI[k][0], 14, X.red if k == 'weg' else X.ink, 500, 'letter-spacing:-.2px'), t(PI[k][2], 10, X.mute), gap=3, st='flex:1'), ic('chev', 13, X.mute, 1.8), st=f'padding:13px 2px;border-top:1px solid {X.line}')
            for k in ['ziel', 'ang', 'dar', 'eri', 'exp', 'hil', 'dat', 'weg']]
    return ppage([col(*rows, gap=0, st=f'border-bottom:1px solid {X.line}')])

def p4():
    sec = lambda title, keys: col(t(title, 10, X.mute, 700, 'padding-left:4px'), pgroup(keys), gap=6)
    return ppage([sec('Mein Plan', ['ziel', 'ang']), sec('App', ['dar', 'eri']), sec('Meine Daten', ['exp', 'weg']), sec('Hilfe', ['hil', 'dat'])], gap=12)

def p5():
    a = card(pico('ziel', 30), t('Ziel und Tagesmengen', 11, w=700), big('2.840', 'kcal', 20), col(*[row(t(l, 9, X.mute, extra='flex:1'), num(f'{b} g', 10), gap=3) for l, a_, b, c in mac()], gap=4), pad=10, gap=7, st='flex:1.25;min-width:0')
    kv = lambda k, v: row(t(k, 9, X.mute, extra='flex:1'), num(v, 10), gap=4)
    b = card(pico('ang', 30), t('Meine Angaben', 11, w=700, extra='min-height:27px'), big('79,3', 'kg', 20), col(kv('Start', '78,3 kg'), kv('Ziel', '83,3 kg'), kv('BMI', '23,4'), gap=4), pad=10, gap=7, st='flex:1;min-width:0')
    return ppage([row(a, b, gap=8, al='stretch'), pgroup(['dar', 'eri', 'exp', 'hil', 'dat']), pgroup(['weg'])])

def p6():
    step = lambda icn: d(f'width:24px;height:24px;border-radius:12px;border:1.5px solid {X.acct};display:flex;align-items:center;justify-content:center;flex:none', ic(icn, 11, X.acct, 2.6))
    ed = lambda l, v: row(t(l, 11, w=500, extra='flex:1'), step('minus'), num(v, 11, extra='width:66px;text-align:center'), step('plus'), gap=4)
    inner = d(f'background:{X.soft};border-radius:{min(X.r, 12)}px;padding:10px;display:flex;flex-direction:column;gap:8px;margin-bottom:8px', ed('Kalorien', '2.840 kcal'), *[ed(l, f'{b} g') for l, a, b, c in mac()])
    kids = [prow('ziel', right=ic('chevu', 13, X.acct, 2.2)), inner]
    for k in ['ang', 'dar', 'eri', 'exp', 'hil', 'dat', 'weg']:
        kids += [hr(), prow(k, right=ic('chevd', 12, X.mute, 2), h=44)]
    return ppage([card(*kids, pad=10, st='padding-top:2px;padding-bottom:2px;'), t('Tippen klappt einen Punkt an Ort und Stelle auf.', 9, X.mute, extra='text-align:center')])

def toggle(on=True):
    return d(f'position:relative;width:36px;height:22px;border-radius:11px;background:{X.acc if on else X.cell};flex:none', d(f'position:absolute;top:2px;{"right" if on else "left"}:2px;width:18px;height:18px;border-radius:9px;background:#FFFFFF'))

def p7():
    opt = lambda l, items, a=0: row(t(l, 10, X.mute, 600, 'width:60px;flex:none'), seg(items, a, 'flex:1'), gap=6)
    mid = card(row(pico('dar'), t('Darstellung und Einheiten', 11, w=600), gap=8), opt('Aussehen', ['Hell', 'Dunkel', 'Auto']), opt('Gewicht', ['kg', 'lb']), opt('Energie', ['kcal', 'kJ']), hr(),
               prow('eri', right=toggle(True), h=34), gap=9)
    return ppage([pgroup(['ziel', 'ang']), mid, pgroup(['exp', 'hil', 'dat']), row(ic('trash', 13, X.red, 1.8), t('Alles löschen', 11, X.red, 700), gap=6, ju='center', st='height:30px')])

def p8():
    ks = ['ziel', 'ang', 'dar', 'eri', 'exp', 'weg', 'hil', 'dat']
    rows = [row(num(f'{i + 1:02d}', 22, X.red if k == 'weg' else X.acct, 300, 'width:34px'), col(t(PI[k][0], 13, X.red if k == 'weg' else X.ink, 600), t(PI[k][2], 9, X.mute), gap=3, st='flex:1'), ic('chev', 12, X.mute, 2),
                gap=8, st=f'padding:12px 2px;border-top:1px solid {X.line}') for i, k in enumerate(ks)]
    return ppage([col(*rows, gap=0, st=f'border-bottom:1px solid {X.line}')])

def p9():
    kv = lambda k, v: row(t(k, 11, extra='flex:1'), num(v, 11), st='min-height:21px')
    def box(key, pairs):
        kids = [row(pico(key), t(PI[key][0], 11, w=600, extra='flex:1'), t('Ändern', 10, X.acct, 700), gap=8)]
        for k, v in pairs: kids += [hr(), kv(k, v)]
        return card(*kids, gap=6)
    rest = card(t('In den anderen Reitern', 10, X.mute, 700), *[row(t(a, 10, X.mute, 700, 'width:38px;flex:none'), t(b, 10, X.ink, extra='flex:1;line-height:1.35'), gap=6, al='flex-start') for a, b in
                (('App', 'Darstellung und Einheiten, Erinnerungen'), ('Daten', 'Export und Sicherung, Alles löschen'), ('Hilfe', 'Hilfe und Fragen, Datenschutz und Rechtliches'))], gap=7, bg='transparent', st='border-style:dashed;')
    return ppage([seg(['Plan', 'App', 'Daten', 'Hilfe'], 0, fs=11), box('ziel', [('Kalorien', '2.840 kcal'), ('Eiweiß', '122 g'), ('Kohlenhydrate', '397 g'), ('Fett', '85 g')]),
                  box('ang', [('Gewicht', '79,3 kg'), ('Startgewicht', '78,3 kg'), ('Zielgewicht', '83,3 kg'), ('BMI', '23,4')]), rest])

def p10():
    ks = sorted(PI, key=lambda k: PI[k][0])
    return ppage([search('Im Profil suchen'), row(ic('sort', 13, X.mute, 1.8), t('Von A bis Z', 10, X.mute, 600), gap=5), pgroup(ks, icon=False, sub=False, h=45, fs=12)])

PR = [
 (1, 'Plan-Karte und drei Gruppen', p1, 'Oben steht der eigene Plan in Zahlen, darunter drei ruhige Gruppen, Alles löschen klein in Rot am Ende. Man findet alles sofort und sieht sein Ziel ohne Tippen.'),
 (2, 'Vier Abschnitte mit Namen', p4, 'Mein Plan, App, Meine Daten, Hilfe als Überschriften mit je zwei Punkten. Sehr ordentlich, aber Alles löschen steht mitten in der Liste.'),
 (3, 'Schalter direkt im Profil', p7, 'Hell oder Dunkel, Einheiten und Erinnerungen lassen sich gleich hier umstellen, ohne Unterseite. Spart Wege, macht die Seite aber voller.'),
 (4, 'Zwei große Felder', p5, 'Ziel und Angaben stehen groß mit ihren Zahlen oben, der Rest als Liste darunter. Das Wichtigste fällt auf, die Zahlen stehen aber auch schon auf anderen Seiten.'),
 (5, 'Nur Linien', p3, 'Große Schrift, feine Linien, keine Kästen und keine Symbole. Sehr leicht und ruhig, aber etwas nackt.'),
 (6, 'Aufklappen statt Wechseln', p6, 'Jeder Punkt klappt an Ort und Stelle auf, hier Ziel und Tagesmengen mit Plus und Minus. Keine Unterseiten, aber die Liste wird lang.'),
 (7, 'Acht Kacheln', p2, 'Jeder Punkt ein Feld mit Symbol und kurzer Erklärung. Freundlich, aber Alles löschen bekommt so viel Platz wie das Ziel.'),
 (8, 'Vier Reiter', p9, 'Plan, App, Daten, Hilfe als Reiter, der Plan zeigt gleich alle Werte. Viel Auskunft, aber sechs Punkte sind hinter Reitern versteckt.'),
 (9, 'Nummerierte Liste', p8, 'Acht Punkte mit großen Nummern in der Reihenfolge des Inhabers. Sieht eigen aus, die Nummern helfen aber niemandem.'),
 (10, 'Suche und A bis Z', p10, 'Suchfeld und Liste nach dem Alphabet. Für acht Punkte unnötig, und Alles löschen steht ganz oben.'),
]
for r_, n_, f_, de_ in PR: add('Profil', r_, n_, de_, f_())

# ================================================================ 7. GESAMTBILD (dieselbe Startseite in zehn Stilen)
TH = [
 (1, 'Hafer und Tanne', BASE, 'Warmes helles Papier, weiße Karten mit feiner Linie, dunkles Tannengrün, leichte große Zahlen. Mein gewählter Stil: hell, ruhig und weit weg vom dunklen Vorbild.'),
 (2, 'Kreide und Kobalt', mk(bg='#F1F3F9', card='#FFFFFF', line='#D9DFEC', ink='#111A33', mute='#4D5873', acc='#2447D6', soft='#E3E9FB', track='#E6EAF3', cell='#D0D7E7', seg='#DFE4F0',
                               p='#2447D6', c='#F2B84B', f='#E2738C', r=8, br=8, wn=600, wt=800),
  'Kühles Hellgrau mit kräftigem Blau, kleine Ecken, fette Zahlen. Sehr klar und sachlich, wirkt aber eher wie eine Bank-App als wie Essen.'),
 (3, 'Salbei, weich und rund', mk(bg='#E6EDE4', card='#FAFCF8', line='#DDE6DB', bw=0, sh='0 6px 16px rgba(47,74,58,.09)', r=22, ink='#1E2B24', mute='#4A584F', acc='#3E6B57', soft='#DCE8DD',
                                   track='#E3EAE0', cell='#CAD6CB', seg='#D3DED2', p='#3E6B57', c='#E3B85C', f='#B79CC9', nav='#FAFCF8', wn=400),
  'Graugrüner Grund, sehr runde Karten mit weichem Schatten statt Linien. Freundlich und ruhig, aber weniger knackig.'),
 (4, 'Papier und Linien', mk(bg='#FFFFFF', card='#FFFFFF', cardcss='border-top:1.5px solid #141414;border-radius:0;', line='#D6D6D1', ink='#141414', mute='#555555', acc='#C2410C', soft='#FBE9E0',
                               track='#EEEEEA', cell='#D8D8D3', seg='#ECECE7', p='#141414', c='#EDB45F', f='#C2410C', r=4, br=6, wn=200, wt=800),
  'Reines Weiß, keine Kästen, nur dünne Linien und sehr dünne Zahlen, ein Orangerot als Farbe. Am leichtesten, aber ohne Karten verschwimmen die Bereiche etwas.'),
 (5, 'Flieder und Pflaume', mk(bg='#F4F1FA', card='#FFFFFF', line='#E0D9EF', ink='#1F1638', mute='#575070', acc='#5B3FBF', soft='#EAE4FA', track='#ECE8F5', cell='#D6CEE8', seg='#E3DCF1',
                                 p='#5B3FBF', c='#F0B84C', f='#E58AA8', r=16),
  'Helles Flieder mit Violett. Eigen und modern, passt aber weniger zu Essen und Kraft.'),
 (6, 'Pfirsich und Terrakotta', mk(bg='#FFF2E8', card='#FFFFFF', line='#F0D8C6', ink='#3A1F14', mute='#6E4D3B', acc='#B5432A', soft='#FBE3D6', track='#F6E6DA', cell='#E8CCBA', seg='#F2DBCB',
                                     p='#B5432A', c='#F0B861', f='#7FA08A', r=18, wn=400),
  'Warmer Pfirsichton mit Ziegelrot. Appetitlich, aber Rot als Hauptfarbe beißt sich mit dem Rot für zu viel.'),
 (7, 'Himmel mit Verlauf', mk(bg='linear-gradient(180deg,#D4E6FA 0%,#F4F8FD 55%,#FFFFFF 100%)', bgc='#F9FBFE', card='rgba(255,255,255,.80)', line='#FFFFFF', ink='#0F2238', mute='#3F5166', acc='#0B63C4',
                               soft='#DCEBFB', track='#E1E9F3', cell='#C6D5E6', seg='#CFDDED', p='#0B63C4', c='#F2B950', f='#E0789A', r=20, sh='0 4px 14px rgba(15,34,56,.08)', wn=300),
  'Heller Farbverlauf von Blau nach Weiß, halb durchsichtige Karten. Luftig, aber Verläufe wirken schnell beliebig.'),
 (8, 'Kantig mit Gelb', mk(bg='#FFFDF4', card='#FFFFFF', line='#151515', bw=2, r=0, br=0, sh='3px 3px 0 #151515', ink='#151515', mute='#474747', acc='#FFD83A', acct='#151515', on='#151515',
                            soft='#FFF1AE', track='#EFEDE3', cell='#D6D3C5', seg='#ECE9DB', p='#151515', c='#FFD83A', f='#8FB8FF', wn=700, wt=800),
  'Eckige Kästen mit schwarzem Rand, harter Schatten, Gelb als Signal. Unverwechselbar und frech, aber nicht leicht.'),
 (9, 'Nachtblau mit Limette', mk(bg='#0F1A2B', card='#172539', line='#2A3B55', ink='#EEF3FA', mute='#A9B7CB', acc='#B6F05A', on='#12210A', soft='#22344E', track='#26364F', cell='#3D5070', seg='#22324A',
                                  p='#B6F05A', c='#5DA9E9', f='#8C6FE0', lowbg='#1F3A63', lowfg='#A9CCF8', okbg='#1E4A36', okfg='#A6E9C2', hibg='#F28B82', hifg='#3A0B07', red='#F28B82', nav='#131F33', r=16),
  'Dunkles Blau mit hellem Grün. Sieht stark aus, ist aber dunkel und damit dem alten Bild am ähnlichsten.'),
 (10, 'Grau und Schwarz', mk(bg='#F2F2F0', card='#FFFFFF', line='#DEDEDA', ink='#111111', mute='#555555', acc='#111111', soft='#EBEBE8', track='#EAEAE6', cell='#D0D0CC', seg='#E2E2DE',
                              p='#111111', c='#8A8A8A', f='#C6C6C2', r=12, wn=600),
  'Nur Schwarz, Weiß und Grau, Farbe allein für den Rest. Zeitlos, aber genau diese Farbwelt nutzt das Vorbild.'),
]
for r_, n_, th_, de_ in TH:
    use(th_)
    add('Gesamtbild', r_, n_, de_, h1())
use(BASE)

# ---------------------------------------------------------------- Abschluss
def finish():
    for k in KEYS:
        OUT[k].sort(key=lambda v: v['rank'])
        if not OUT[k]: continue
        assert [v['rank'] for v in OUT[k]] == list(range(1, 11)), (k, [v['rank'] for v in OUT[k]])
        for v in OUT[k]:
            assert 2 <= len(v['name'].split()) <= 5, v['name']
            h = v['html']
            assert '{{' not in h and '}}' not in h and '<style' not in h and '<script' not in h and 'class=' not in h and "'" not in h and 'data:' not in h, (k, v['name'])
    with open(os.path.join(HERE, 'variants.json'), 'w', encoding='utf-8') as fh:
        json.dump(OUT, fh, ensure_ascii=False, indent=1)
    print({k: len(v) for k, v in OUT.items()})

finish()
