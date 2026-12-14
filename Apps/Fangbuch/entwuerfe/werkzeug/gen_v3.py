# Erzeugt Apps/Fangbuch/entwuerfe/auswahl-v3.html aus v2 (Fishbrain-Nachzeichnungen) + neuen Entwürfen.
import re, json, sys
BASE = '/home/user/Neue-App/Apps/Fangbuch/entwuerfe/'
v2 = open(BASE + 'auswahl.html', encoding='utf-8').read()

# ---------- aus v2 übernehmen ----------
v2css = re.search(r'<style>(.*?)</style>', v2, re.S).group(1)
v2defs = re.search(r'<svg width="0" height="0".*?</svg>', v2, re.S).group(0)
SIG_LIGHT = "--bg:#F2F4F7;--card:#FFFFFF;--ink:#0E1116;--sub:#4A5361;--line:#CDD4DE;--acc:#1C4FD6;--acc2:#D9480F;--warn:#946200;--ok:#137A45;--bad:#C62828;--onacc:#FFFFFF;--onacc2:#FFFFFF;--shadow:none;--radius:12px;--font:-apple-system,BlinkMacSystemFont,\"SF Pro Text\",\"Segoe UI\",Roboto,\"Helvetica Neue\",Arial,sans-serif;--fh:-apple-system,BlinkMacSystemFont,\"SF Pro Text\",\"Segoe UI\",Roboto,\"Helvetica Neue\",Arial,sans-serif;--num:-apple-system,BlinkMacSystemFont,\"SF Pro Text\",\"Segoe UI\",Roboto,\"Helvetica Neue\",Arial,sans-serif;--hw:800;--hls:-0.6px;--sw:2.2;--icf:0.15;--cap:round;--pill:999px;--bw:1.5px"

def fishbrain_article(sid):
    sec = re.search(r'<section id="%s">(.*?)</section>' % sid, v2, re.S).group(1)
    a = re.search(r'<article class="v is-m">.*?</article>', sec, re.S).group(0)
    return a.replace('<div class="ph ">', '<div class="ph fb">').replace('<div class="ph">', '<div class="ph fb">')

# ---------- Grunddesigns ----------
F_SOFIA = "'Sofia Sans Condensed','Arial Narrow',sans-serif"
F_ATK = "'Atkinson Hyperlegible',system-ui,sans-serif"
guil_l = "url(\"data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='120' height='36' viewBox='0 0 120 36'%3E%3Cg fill='none' stroke='%236A2C91' stroke-opacity='.11' stroke-width='.8'%3E%3Cpath d='M0 9c15-9 15 9 30 0s15 9 30 0 15 9 30 0 15 9 30 0'/%3E%3Cpath d='M0 13c15-9 15 9 30 0s15 9 30 0 15 9 30 0 15 9 30 0'/%3E%3Cpath d='M0 27c15 9 15-9 30 0s15-9 30 0 15-9 30 0 15-9 30 0'/%3E%3Cpath d='M0 23c15 9 15-9 30 0s15-9 30 0 15-9 30 0 15-9 30 0'/%3E%3C/g%3E%3C/svg%3E\")"
guil_d = guil_l.replace('%236A2C91', '%23C8A8E8').replace(".11", ".10")
raster = "linear-gradient(rgba(143,161,174,.07) 1px,transparent 1px),linear-gradient(90deg,rgba(143,161,174,.07) 1px,transparent 1px)"

def V(**k):
    return ';'.join('--%s:%s' % (a.replace('_', '-'), b) for a, b in k.items())

echolot = V(bg='#070B10', bgimg=raster, bgsize='100% 24px,24px 100%', ink='#E6EDF2', sub='#9AABB8', line='#22303A', rule='#4A5C69', lw='1px', acc='#E6EDF2', onacc='#070B10', acct='#E6EDF2',
            ok='#4CC26A', warn='#FFB020', bad='#FF5A48', span='rgba(255,176,32,.28)', e1='#FFE14A', e2='#FF9A2E', e3='#FF4A3D',
            font="'IBM Plex Sans',sans-serif", fh="'Oxanium',sans-serif", num="'Martian Mono',monospace", hw='700', hls='.01em', htt='uppercase', hs='.74', hst='100%', radius='2px', sw='1.4', photo='#2A343B', nfs='.8')
GD = {
 'tusche': {
  'light': V(bg='#F1F2EF', bgimg='none', bgsize='auto', ink='#121416', sub='#4A4F53', line='#B4B8B1', rule='#121416', lw='2px', acc='#C9E22C', onacc='#121416', acct='#121416',
             ok='#2E7D32', warn='#8A5A00', bad='#C62828', span='#C9E22C', e1='#121416', e2='#121416', e3='#121416',
             font=F_ATK, fh=F_SOFIA, num=F_SOFIA, hw='900', hls='0', htt='uppercase', hs='1', hst='100%', radius='3px', sw='1.8', photo='#3A454B', nfs='1'),
  'dark': V(bg='#0E0F10', bgimg='none', bgsize='auto', ink='#ECEDE8', sub='#A8ACA5', line='#3A3D3F', rule='#ECEDE8', lw='2px', acc='#C9E22C', onacc='#121416', acct='#ECEDE8',
             ok='#6CC070', warn='#F0B43C', bad='#FF6B5E', span='rgba(201,226,44,.55)', e1='#ECEDE8', e2='#ECEDE8', e3='#ECEDE8',
             font=F_ATK, fh=F_SOFIA, num=F_SOFIA, hw='900', hls='0', htt='uppercase', hs='1', hst='100%', radius='3px', sw='1.8', photo='#2E373C', nfs='1')},
 'echolot': {'light': echolot, 'dark': echolot},
 'schein': {
  'light': V(bg='#EDEDF0', bgimg=guil_l, bgsize='120px 36px', ink='#111111', sub='#4A4A52', line='#A9A7B0', rule='#111111', lw='1.5px', acc='#6A2C91', onacc='#FFFFFF', acct='#6A2C91',
             ok='#2E7D32', warn='#8A5A00', bad='#C62828', span='rgba(106,44,145,.22)', e1='#6A2C91', e2='#6A2C91', e3='#6A2C91',
             font="'Public Sans',sans-serif", fh="'Zilla Slab',serif", num="'Zilla Slab',serif", hw='700', hls='0', htt='none', hs='.8', hst='100%', radius='2px', sw='1.6', photo='#3A454B', nfs='.9'),
  'dark': V(bg='#141317', bgimg=guil_d, bgsize='120px 36px', ink='#EEEDF2', sub='#ADAAB8', line='#3B3842', rule='#EEEDF2', lw='1.5px', acc='#B48AD6', onacc='#141317', acct='#C9A6E6',
             ok='#6CC070', warn='#F0B43C', bad='#FF6B5E', span='rgba(180,138,214,.3)', e1='#C9A6E6', e2='#C9A6E6', e3='#C9A6E6',
             font="'Public Sans',sans-serif", fh="'Zilla Slab',serif", num="'Zilla Slab',serif", hw='700', hls='0', htt='none', hs='.8', hst='100%', radius='2px', sw='1.6', photo='#2E373C', nfs='.9')},
 'pose': {
  'light': V(bg='#FFFFFF', bgimg='none', bgsize='auto', ink='#000000', sub='#4D4D4D', line='#CFCFCF', rule='#000000', lw='2px', acc='#FF5A1F', onacc='#000000', acct='#000000',
             ok='#1E7B34', warn='#8A5A00', bad='#C8102E', span='rgba(0,0,0,.14)', e1='#000', e2='#000', e3='#000',
             font="'Inter Tight',sans-serif", fh="'Anybody',sans-serif", num="'Anybody',sans-serif", hw='800', hls='0', htt='uppercase', hs='.6', hst='135%', radius='0px', sw='2', photo='#3A454B', nfs='.78'),
  'dark': V(bg='#000000', bgimg='none', bgsize='auto', ink='#FFFFFF', sub='#B5B5B5', line='#333333', rule='#FFFFFF', lw='2px', acc='#FF5A1F', onacc='#000000', acct='#FFFFFF',
             ok='#5CCB6E', warn='#F0B43C', bad='#FF5A5A', span='rgba(255,255,255,.2)', e1='#fff', e2='#fff', e3='#fff',
             font="'Inter Tight',sans-serif", fh="'Anybody',sans-serif", num="'Anybody',sans-serif", hw='800', hls='0', htt='uppercase', hs='.6', hst='135%', radius='0px', sw='2', photo='#2E373C', nfs='.78')},
 'nebel': {
  'light': V(bg='#E9ECEE', bgimg='none', bgsize='auto', ink='#23282C', sub='#555C62', line='#C3C9CE', rule='#23282C', lw='1px', acc='#B3263E', onacc='#FFFFFF', acct='#B3263E',
             ok='#2E7D32', warn='#8A5A00', bad='#C62828', span='rgba(179,38,62,.18)', e1='#23282C', e2='#23282C', e3='#23282C',
             font="'Figtree',sans-serif", fh="'Young Serif',serif", num="'Figtree',sans-serif", hw='400', hls='-.01em', htt='none', hs='.72', hst='100%', radius='6px', sw='1.3', photo='#3A454B', nfs='.85'),
  'dark': V(bg='#15181A', bgimg='none', bgsize='auto', ink='#E4E8EA', sub='#A3AAB0', line='#33393E', rule='#E4E8EA', lw='1px', acc='#E0566C', onacc='#15181A', acct='#E0566C',
             ok='#6CC070', warn='#F0B43C', bad='#FF6B5E', span='rgba(224,86,108,.25)', e1='#E4E8EA', e2='#E4E8EA', e3='#E4E8EA',
             font="'Figtree',sans-serif", fh="'Young Serif',serif", num="'Figtree',sans-serif", hw='400', hls='-.01em', htt='none', hs='.72', hst='100%', radius='6px', sw='1.3', photo='#2E373C', nfs='.85')},
}

# ---------- Symbole (eigene Strichsymbole) ----------
SYM = {
 'fish': 'M2 12C5 7.6 9 6 13 6c3 0 5 2 6.5 4L22 7.5v9L19.5 14c-1.5 2-3.5 4-6.5 4-4 0-8-1.6-11-6z M9 8.8c1 2 1 4.4 0 6.4 M5.6 11.3h.6',
 'board': 'M2 8.5h20v7H2z M5 8.5v2.6 M8 8.5v1.6 M11 8.5v2.6 M14 8.5v1.6 M17 8.5v2.6 M20 8.5v1.6',
 'hook': 'M15 2.5v11.5a5 5 0 0 1-10 0V11 M5 11l3 3 M13.2 2.5h3.6',
 'pose': 'M12 2v4 M12 6c2.4 2 3 4.8 3 6.8S13.6 17 12 17s-3-2.2-3-4.2S9.6 8 12 6z M9.2 12.5h5.6 M12 17v3 M3 19.5c1.6-1.2 3.2-1.2 4.8 0 M16.2 19.5c1.6-1.2 3.2-1.2 4.8 0',
 'lake': 'M3.5 12.5C3.5 8 7.5 5 12.5 5S20.5 7.6 20.5 11s-3 7.5-8.5 7.5S3.5 16.4 3.5 12.5z M7.5 12.3c0-2.2 2.3-3.6 5-3.6s3.9 1.4 3.9 3-1.7 3.6-4.3 3.6-4.6-1-4.6-3z M11.2 12h2.2',
 'heute': 'M2 16.5h20 M6 16.5a6 6 0 0 1 12 0 M12 4v3 M4.6 8.6l2.1 1.5 M19.4 8.6l-2.1 1.5 M5 20.5h14',
 'card': 'M4 3h16v18H4z M7.5 8h9 M7.5 12h9 M7.5 16h5',
 'cam': 'M3 8h4.2l1.6-2.6h6.4L16.8 8H21v11H3z M12 16.6a3.6 3.6 0 1 0 0-7.2 3.6 3.6 0 0 0 0 7.2z',
 'search': 'M10.5 17a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13z M15.5 15.5 21 21',
 'take': 'M4 12.5l5 5L20 6',
 'ret': 'M8.5 4 4 8.5 8.5 13 M4 8.5h10a6 6 0 0 1 0 12h-3',
 'pen': 'M4 20h4L19 9l-4-4L4 16z M13 7l4 4',
 'arrow': 'M4 12h15 M14 7l5 5-5 5',
 'back': 'M15 5l-7 7 7 7',
 'more': 'M9 5l7 7-7 7',
 'minus': 'M5 12h14', 'plus': 'M12 5v14 M5 12h14',
 'share': 'M12 3v12 M7.5 7.5 12 3l4.5 4.5 M5 12v8.5h14V12',
}
DEFS = '<svg width="0" height="0" style="position:absolute" aria-hidden="true">' + ''.join(
    '<symbol id="k-%s" viewBox="0 0 24 24"><path d="%s"/></symbol>' % (k, d) for k, d in SYM.items()) + '</svg>'

def ic(n, s=24, cls=''):
    return '<svg class="ki %s" width="%d" height="%d" viewBox="0 0 24 24" aria-hidden="true"><use href="#k-%s"/></svg>' % (cls, s, s, n)

def H(t, px, cls='', st=''):
    return '<div class="H %s" style="font-size:calc(var(--hs) * %spx);%s">%s</div>' % (cls, px, st, t)

SB = '<div class="sb"><b>9:41</b><span class="sbi"><i></i><i></i><i></i><i></i><em></em></span></div>'
RT = '<div class="rt"></div>'

def cap(t, st=''):
    return '<div class="cp" style="%s">%s</div>' % (st, t)

def cap2(t, st=''):
    return '<div class="cp gh2" style="%s">%s</div>' % (st, t)

# ---------- Messbrett (SVG) ----------
def ruler(lo, hi, w, h=46, span=None, minl=None, minlab='Schonmaß', meas=None, step=10, cls='', marks=None, top=18, numsize=13, framed=True, minanchor=None):
    pad = 10
    W = w - 2 * pad
    sx = lambda c: pad + (c - lo) * W / (hi - lo)
    H_ = top + h + 18
    o = ['<svg class="rl %s" width="%d" height="%d" viewBox="0 0 %d %d" aria-hidden="true">' % (cls, w, H_, w, H_)]
    o.append('<rect class="rl-b" x="1" y="%d" width="%d" height="%d"/>' % (top, w - 2, h))
    if span:
        o.append('<rect class="rl-s" x="%.1f" y="%d" width="%.1f" height="%d"/>' % (sx(span[0]), top + h * 0.42, sx(span[1]) - sx(span[0]), h * 0.58 - 1))
    for c in range(lo, hi + 1):
        x = sx(c)
        L = h * 0.42 if c % 10 == 0 else (h * 0.3 if c % 5 == 0 else h * 0.17)
        o.append('<line class="rl-t%s" x1="%.1f" y1="%d" x2="%.1f" y2="%.1f"/>' % (' l' if c % 10 == 0 else '', x, top, x, top + L))
        if c % step == 0:
            o.append('<text class="rl-n" x="%.1f" y="%d" font-size="%d">%d</text>' % (x, top + h + 14, numsize, c))
    if marks:
        for c, lab in marks:
            x = sx(c)
            o.append('<line class="rl-m" x1="%.1f" y1="%d" x2="%.1f" y2="%d"/>' % (x, top + 4, x, top + h - 2))
            o.append('<text class="rl-ml" x="%.1f" y="%d">%s</text>' % (x + 4, top + h - 6, lab))
    if minl is not None:
        x = sx(minl)
        o.append('<line class="rl-min" x1="%.1f" y1="%d" x2="%.1f" y2="%d"/>' % (x, top - 6, x, top + h + 4))
        if minlab:
            anchor = minanchor or ('end' if x > w * 0.62 else 'start')
            dx = -6 if anchor == 'end' else 6
            o.append('<text class="rl-mt" x="%.1f" y="%d" text-anchor="%s">%s %d</text>' % (x + dx, top - 5, anchor, minlab, minl))
    if meas is not None:
        x = sx(meas)
        o.append('<line class="rl-me" x1="%.1f" y1="%d" x2="%.1f" y2="%d"/>' % (x, top - 2, x, top + h + 2))
    o.append('</svg>')
    return ''.join(o)

# ---------- Schonzeit-Band ----------
def frac(d, m):
    md = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    return (sum(md[:m - 1]) + d - 1) / 365.0

TODAY = frac(17, 4) + 0.5 / 365

def yband(rows, today=TODAY, head=True, right=True, lab=72, rh=26, todaylab='heute 17.4.'):
    cols = ('%dpx ' % lab if lab else '') + '1fr' + (' 34px' if right else '')
    L = (lambda x: x) if lab else (lambda x: '')
    R = (lambda x: x) if right else (lambda x: '')
    o = ['<div class="yb" style="--rh:%dpx;--cols:%s">' % (rh, cols)]
    if head:
        o.append('<div class="ybr ybh">%s<div class="ybm">%s</div>%s</div>' % (L('<span></span>'), ''.join('<i>%s</i>' % x for x in 'JFMAMJJASOND'), R('<span class="ybv">Maß</span>')))
    for r in rows:
        name, spans, val = r[0], r[1], r[2] if len(r) > 2 else ''
        segs = ''
        for (a, b) in spans:
            fa, fb = frac(*a), frac(*b) + 1 / 365
            if fb < fa:
                segs += '<b style="left:0;width:%.2f%%"></b><b style="left:%.2f%%;width:%.2f%%"></b>' % (fb * 100, fa * 100, (1 - fa) * 100)
            else:
                segs += '<b style="left:%.2f%%;width:%.2f%%"></b>' % (fa * 100, (fb - fa) * 100)
        free = '' if spans else '<em>keine Schonzeit</em>'
        o.append('<div class="ybr">%s<div class="ybt">%s%s<u style="left:%.2f%%"></u></div>%s</div>' % (L('<span class="ybn">%s</span>' % name), segs, free, today * 100, R('<span class="ybv N">%s</span>' % val)))
    if todaylab:
        o.append('<div class="ybr ybf">%s<div class="ybm2"><span style="left:%.2f%%">%s</span></div>%s</div>' % (L('<span></span>'), today * 100, todaylab, R('<span></span>')))
    o.append('</div>')
    return ''.join(o)

# ---------- 24-Stunden-Band ----------
BINS = {10: 2, 11: 2, 12: 3, 13: 2, 14: 2, 15: 1, 18: 1, 21: 1, 24: 1, 29: 1, 32: 1, 35: 2, 36: 2, 37: 2, 38: 3, 39: 4, 40: 3, 41: 3, 42: 2, 44: 2, 46: 1}
assert sum(BINS.values()) == 41

def dband(w=358, h=120, sq=6, now=8.25, sun=(6.4, 20.08), labels=True, cls='', bins=BINS, maxh=None):
    pad = 2
    W = w - 2 * pad
    hx = lambda t: pad + t * W / 24
    o = ['<svg class="db %s" width="%d" height="%d" viewBox="0 0 %d %d" aria-hidden="true">' % (cls, w, h + 20, w, h + 20)]
    # Nacht schraffiert
    o.append('<rect class="db-n" x="%.1f" y="0" width="%.1f" height="%d"/>' % (hx(0), hx(sun[0]) - hx(0), h))
    o.append('<rect class="db-n" x="%.1f" y="0" width="%.1f" height="%d"/>' % (hx(sun[1]), hx(24) - hx(sun[1]), h))
    o.append('<line class="db-base" x1="%.1f" y1="%d" x2="%.1f" y2="%d"/>' % (hx(0), h, hx(24), h))
    for t in range(25):
        L = 8 if t % 6 == 0 else 4
        o.append('<line class="db-t" x1="%.1f" y1="%d" x2="%.1f" y2="%d"/>' % (hx(t), h, hx(t), h + L))
        if labels and t % 6 == 0:
            o.append('<text class="db-l" x="%.1f" y="%d" text-anchor="%s">%d</text>' % (hx(t), h + 19, 'start' if t == 0 else ('end' if t == 24 else 'middle'), t))
    bw = W / 48
    for b, n in bins.items():
        for k in range(n):
            cl = 'e1' if k < 1 else ('e2' if k < 3 else 'e3')
            o.append('<rect class="db-s %s" x="%.1f" y="%.1f" width="%.1f" height="%.1f"/>' % (cl, hx(b / 2) + 1, h - (k + 1) * (sq + 2), bw - 2, sq))
    if now is not None:
        o.append('<line class="db-now" x1="%.1f" y1="0" x2="%.1f" y2="%d"/>' % (hx(now), hx(now), h))
    o.append('</svg>')
    return ''.join(o)

# ---------- Strichliste ----------
def tally(n, h=18, gw=26):
    o = []
    x = 1
    groups = n // 5
    rest = n % 5
    w = (groups * gw + rest * 5 + 4)
    o.append('<svg class="ty" width="%d" height="%d" viewBox="0 0 %d %d" aria-hidden="true">' % (w, h, w, h))
    for g in range(groups):
        for i in range(4):
            o.append('<line x1="%.1f" y1="1" x2="%.1f" y2="%d"/>' % (x + i * 5 + 1, x + i * 5 + 1, h - 1))
        o.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="2"/>' % (x - 2, h - 3, x + 19, ))
        x += gw
    for i in range(rest):
        o.append('<line x1="%.1f" y1="1" x2="%.1f" y2="%d"/>' % (x + i * 5 + 1, x + i * 5 + 1, h - 1))
    o.append('</svg>')
    return ''.join(o)

# ---------- Fangliste-Tabelle ----------
def fk(rows, head=True, cls=''):
    o = ['<table class="fk %s">' % cls]
    if head:
        o.append('<tr><th class="c1">Zeit</th><th>Art</th><th class="c3">cm</th><th class="c4">Köder</th><th class="c5" title="entnommen oder zurück">'+ic('take',12)+ic('ret',12)+'</th></tr>')
    for r in rows:
        k = r[0]
        if k == 'M':
            o.append('<tr class="mon"><td colspan="5"><span>%s</span></td></tr>' % r[1])
        elif k == 'D':
            o.append('<tr class="day"><td colspan="5"><b>%s</b> · %s%s</td></tr>' % (r[1], r[2], ('<span class="dn">%s</span>' % r[3]) if len(r) > 3 else ''))
        elif k == 'S':
            o.append('<tr class="sch"><td colspan="5"><b>%s</b> · %s <span class="dn">Schneidertag</span></td></tr>' % (r[1], r[2]))
        elif k == 'E':
            o.append('<tr class="emp"><td></td><td></td><td></td><td></td><td></td></tr>')
        else:
            _, t, art, cm, koe, ent = r[:6]
            note = r[6] if len(r) > 6 else ''
            est = cm.startswith('ca')
            cmh = ('<small>ca.</small>%s' % cm[3:]) if est else cm
            sym = ic('take', 18, 'tk') if ent == 't' else ic('ret', 18, 'rt2')
            word = 'entn.' if ent == 't' else 'zur.'
            o.append('<tr><td class="c1 N">%s</td><td class="c2">%s%s</td><td class="c3 N%s">%s</td><td class="c4">%s</td><td class="c5">%s<span class="vh">%s</span></td></tr>' % (
                t, art, ('<span class="nt">%s</span>' % note) if note else '', ' est' if est else '', cmh, koe, sym, word))
    o.append('</table>')
    return ''.join(o)

# ---------- Menüleisten ----------
TABS = [('heute', 'Heute'), ('lake', 'Gewässer'), None, ('pose', 'Beißzeit'), ('card', 'Ich')]

def tabbar(active='Heute', style='a'):
    o = ['<nav class="tb tb-%s">' % style]
    for t in TABS:
        if t is None:
            if style == 'a':
                o.append('<div class="tf"><div class="fk-a">%s<span>Fang</span></div></div>' % ic('cam', 24))
            elif style == 'b':
                o.append('<div class="tf tf-b"><div class="fk-b">%s<span>Fang</span></div></div>' % ic('cam', 22))
            elif style == 'c':
                o.append('<div class="tf"><div class="fk-c"><div class="fk-ci">%s<span>Fang</span></div></div></div>' % ic('cam', 24))
            else:
                o.append('<div class="tf"><div class="fk-d">%s<span>Fang</span></div></div>' % ic('cam', 24))
            continue

        on = ' on' if t[1] == active else ''
        if style == 'b':
            o.append('<div class="ti%s"><span>%s</span></div>' % (on, t[1]))
        else:
            o.append('<div class="ti%s">%s<span>%s</span></div>' % (on, ic(t[0], 24), t[1]))
    o.append('</nav>')
    return ''.join(o)

def phone(inner, tb=None, cls=''):
    return '<div class="dev"><div class="ph k %s">%s%s%s<div class="hi"></div></div></div>' % (cls, SB, inner, tb or '')

def photo(h, fish=True, cls='', extra=''):
    f = '<svg class="pf" viewBox="0 0 240 90" width="78%%" aria-hidden="true"><path d="M10 48C40 20 80 12 130 14c38 2 62 14 78 28l24-20v52l-24-18c-16 14-40 26-78 28C80 86 40 76 10 48z M150 30c6 12 6 24 0 36 M30 44l10 4 M44 44h3"/></svg>' if fish else ''
    return '<div class="ft %s" style="height:%dpx">%s%s</div>' % (cls, h, f, extra)

def stamp(t, kind='warn', st='', size=22):
    return '<div class="stp s-%s" style="font-size:calc(var(--hs) * %dpx);%s">%s</div>' % (kind, size, st, t)

ARTS = []
def art(num, title, diff, inner, emp=None, check=None):
    tag = '<span class="bx e">Empfehlung</span>' if emp else '<span class="bx n">Variante %d</span>' % num
    if emp:
        tag = '<span class="bx n">Variante %d</span>' % num + tag
    s = '<article class="v%s"><div class="vt">%s</div><h4>%s</h4><p class="ew"><b>Unterschied zu Fishbrain:</b> %s</p>' % (' is-e' if emp else '', tag, title, diff)
    if emp:
        s += '<p class="ew"><b>Warum Empfehlung:</b> %s</p>' % emp
    if check:
        s += '<p class="chk">%s</p>' % check
    s += inner + '</article>'
    return s

ISO = '<svg class="iso" width="230" height="150" viewBox="0 0 230 150" aria-hidden="true"><path d="M20 80C18 40 70 14 130 16s92 30 88 66-50 58-110 56S22 120 20 80z"/><path d="M48 80c0-26 38-44 84-42s68 20 64 46-38 40-82 38-66-16-66-42z"/><path d="M78 82c0-16 24-26 54-25s44 12 42 28-24 25-52 24-44-11-44-27z"/><path d="M104 84c0-8 12-13 28-12s22 7 21 14-12 12-26 12-23-6-23-14z"/></svg>'

# =====================================================================
# 1 HEUTE
# =====================================================================
HEUTE_ROWS = [('R', '06:20', 'Barsch', '24', 'Spinner', 'r'), ('R', '06:55', 'Hecht', '64', 'Spinner', 'r', 'geschont'), ('R', '07:40', 'Barsch', '31', 'Spinner', 't'), ('E',), ('E',), ('E',), ('E',)]

def heute2():
    inner = ('<div class="hx">' + ISO +
             '<div class="cp">Samstag</div>' + H('17. April', 62, 'hdate') +
             '<div class="hl2"><b>Ammersee</b> · Köder Spinner <span class="lk">ändern</span></div></div>' + RT +
             '<div class="mx sz1" style="margin-bottom:14px"><div class="szl"><span class="hsw"></span><b>Hecht · Zander geschont bis 30.4.</b></div>' +
             yband([('', [((15, 2), (30, 4))])], head=True, right=False, lab=0, rh=16, todaylab=None) + '</div>' +
             '<div class="mx"><div class="cp row-sb"><span>Heutige Seite · Fangliste</span><span class="N">Blatt 28</span></div>' + fk(HEUTE_ROWS) + '</div>' +
             '<div class="mx bil">3 Fänge · 1 entnommen · 2 zurück · längster: Hecht 64 cm</div>' +
             '<div class="bigf"><div class="bf-b">%s<span>Fang eintragen</span></div><div class="bf-s">%s ohne Foto eintragen</div></div>' % (ic('cam', 28), ic('pen', 15)))
    return phone(inner, tabbar('Heute', 'a'))

def heute3():
    top, bot = 168, 730
    hh = (bot - top) / 8.0
    y = lambda t: top + (t - 5) * hh
    ticks = ''
    for t in range(5, 14):
        ticks += '<div class="vtk l" style="top:%.0fpx"><span class="N">%d</span></div>' % (y(t), t)
        if t < 13:
            ticks += '<div class="vtk" style="top:%.0fpx"></div>' % (y(t + .5))
    ev = ''
    for t, txt, k in [(6 + 20 / 60, '<b class="N">6:20</b> Barsch <b class="N">24</b>', 'r'), (6 + 55 / 60, '<b class="N">6:55</b> Hecht <b class="N">64</b> <span class="nt">geschont</span>', 'r'), (7 + 40 / 60, '<b class="N">7:40</b> Barsch <b class="N">31</b>', 't')]:
        ev += '<div class="vev" style="top:%.0fpx">%s<span>%s</span></div>' % (y(t) - 14, ic('take' if k == 't' else 'ret', 18), txt)
    ni = '<div class="vni" style="top:%dpx;height:%.0fpx"></div><div class="vsun" style="top:%.0fpx">Sonne 6:24</div>' % (top, y(6.4) - top, y(6.4) - 8)
    now = '<div class="vnow" style="top:%.0fpx"><span class="N">jetzt 8:15</span><div class="vnb">%s Fang um 8:15</div></div>' % (y(8.25), ic('cam', 22))
    late = '<div class="vlate" style="top:%.0fpx">später: deine beste Zeit ist 19–22 Uhr</div>' % (y(12.3))
    inner = ('<div class="mx hd3"><div>' + H('Sa 17.4.', 46) + '<div class="hl2"><b>Ammersee</b> · Spinner</div></div><div class="szm"><span class="hsw"></span><span>Hecht · Zander<br>geschont bis 30.4.</span></div></div>' + RT +
             '<div class="vday" style="--t0:%dpx;--th:%dpx">' % (top, bot - top) + ticks + ni + ev + now + late + '</div>')
    return phone(inner, tabbar('Heute', 'a'))

def heute4():
    inner = ('<div class="mx h4t"><div class="cp">Sa 17. April · Ammersee · Spinner</div></div>' +
             '<div class="gfang"><div class="gf-in">%s%s<span class="gf-s">Foto machen, Art und Länge kommen von selbst</span></div><div class="gf-edge"></div></div>' % (ic('cam', 54), H('Fang<br>eintragen', 58)) +
             '<div class="mx lk2">%s ohne Foto eintragen</div>' % ic('pen', 16) +
             '<div class="mx"><div class="cp row-sb"><span>Heute auf dem Messbrett</span><span>3 Fänge</span></div>' +
             ruler(0, 70, 358, 54, minl=50, minlab='Hecht-Maß', marks=[(24, 'B 24'), (31, 'B 31'), (64, 'H 64')], step=10) + '</div>' +
             '<div class="mx szl"><span class="hsw"></span>Hecht und Zander sind bis 30.4. geschont. Darum ging der Hecht mit 64 cm zurück.</div>')
    return phone(inner, tabbar('Heute', 'a'))

def heute5():
    rows = [('Hecht', [((15, 2), (30, 4))], '50'), ('Zander', [((15, 2), (30, 4))], '50'), ('Äsche', [((1, 1), (30, 4))], '35')]
    inner = ('<div class="mx">' + cap('Sa 17. April · Ammersee') + H('Was darf<br>heute raus?', 50) + '</div>' + RT +
             '<div class="mx"><div class="grp"><div class="grh"><span class="hsw"></span>Geschont, sofort zurück</div>' + yband(rows, lab=64, rh=22, todaylab='heute') + '</div>' +
             '<div class="grp"><div class="grh">Erlaubt ab Mindestmaß</div><div class="kv"><span>Karpfen</span><b class="N">35 cm</b></div><div class="kv"><span>Renke</span><b class="N">30 cm</b></div><div class="kv"><span>Schleie</span><b class="N">26 cm</b><em>ab 1.5. geschont</em></div></div>' +
             '<div class="grp"><div class="grh">Ohne Maß und Schonzeit</div><p class="fr">Barsch, Döbel, Rotauge, Brachse</p></div></div>' +
             '<div class="bigf low"><div class="bil2">Heute schon: Barsch 24 zurück · Hecht 64 zurück · Barsch 31 entnommen</div><div class="bf-b">%s<span>Fang eintragen</span></div></div>' % ic('cam', 26))
    return phone(inner, tabbar('Heute', 'a'))

# =====================================================================
# 2 FANG
# =====================================================================
def fang2():
    inner = ('<div class="fbar mx"><span>%s Zurück</span><span class="cp">So 13. Dez · 8:12</span></div>' % ic('back', 18) +
             photo(206, extra=stamp('Knapp · Nachmessen', 'warn', 'position:absolute;right:14px;bottom:-20px', 23)) +
             '<div class="mx f2a"><div class="row-b">' + H('Hecht', 60) + '<span class="et">sicher</span></div>' +
             '<p class="mk">Maul wie ein Entenschnabel, Rückenflosse weit hinten.</p></div>' +
             '<div class="mx"><div class="row-b"><span class="N bigcm">47–53</span><span class="u">cm geschätzt</span></div>' +
             ruler(30, 70, 358, 50, span=(47, 53), minl=50) +
             '<p class="ex">Die Spanne berührt das Schonmaß. Unter 50 cm muss er zurück.</p></div>' +
             '<div class="mx two"><div class="ob">%s Nachmessen</div><div class="ob">%s Art ändern</div></div>' % (ic('board', 22), ic('fish', 22)) +
             '<div class="mx src">Bayern · Schonzeit 15.2.–30.4., heute frei · AVBayFiG, Stand 28.11.2026 · ohne Gewähr</div>' +
             '<div class="fbot"><div class="bf-b">%s<span>Ins Fangbuch</span></div><div class="bf-s">Ammersee · Wobbler · ändern</div></div>' % ic('card', 24))
    return phone(inner)

def fang3():
    over = ('<div class="ovr">' + ruler(30, 70, 340, 40, span=(47, 53), minl=50, cls='onph') + '</div>' +
            stamp('Knapp · Nachmessen', 'warn', 'position:absolute;left:16px;top:76px;background:var(--bg)', 21))
    inner = ('<div class="f3ph">' + photo(556, extra=over, cls='full') + '<div class="f3x">%s</div></div>' % ic('back', 22) +
             '<div class="f3p"><div class="row-b">' + H('Hecht', 44) + '<span class="et">sicher</span><span class="grow"></span><span class="N bigcm sm">47–53 cm</span></div>' +
             '<p class="mk">Spanne liegt über der roten Linie (Schonmaß 50 cm).</p>' +
             '<div class="two"><div class="ob">%s Nachmessen</div><div class="ob">Art ändern</div></div>' % ic('board', 20) +
             '<div class="bf-b sm">Ins Fangbuch</div></div>')
    return phone(inner)

def fang4():
    # Maßband zum Ablesen, 1 cm = 22 px
    lo, hi = 43, 61
    tape = ruler(lo, hi, 420, 64, minl=50, minlab='Schonmaß', step=1, cls='tape4', numsize=15, minanchor='end')
    inner = ('<div class="mx fbar"><span>%s</span><span class="cp">Schritt 2 von 3 · Länge</span><span>Abbrechen</span></div>' % ic('back', 20) +
             '<div class="mx">' + H('Wie lang<br>ist er wirklich?', 40) + '<p class="mk">Leg den Hecht aufs Brett, Maul geschlossen, und lies an der Schwanzspitze ab.</p></div>' +
             '<div class="bn4"><span class="N">52</span><em>cm</em></div>' +
             '<div class="tp4">' + tape + '<div class="ndl"></div></div>' +
             '<div class="mx pm4"><div class="pmb">%s</div><div class="pmt">Schätzung war 47–53 cm</div><div class="pmb">%s</div></div>' % (ic('minus', 30), ic('plus', 30)) +
             '<div class="mx st4">' + stamp('Maßig', 'ok', '', 30) + '<p>Gemessen <b>52 cm</b>, Schonmaß 50 cm. Du darfst ihn behalten.</p></div>' +
             '<div class="fbot"><div class="bf-b">Weiter %s</div></div>' % ic('arrow', 24))
    return phone(inner)

def fang5():
    inner = ('<div class="mx fbar"><span>%s</span><span class="cp">Fangzettel</span><span></span></div>' % ic('back', 20) +
             '<div class="zet"><div class="zh"></div>' + photo(92, cls='zph') + stamp('Knapp ·<br>Nachmessen', 'warn', 'position:absolute;right:12px;top:30px;line-height:1.05', 20) +
             '<div class="zf zf1"><span>Art</span><b>Hecht <small>sicher</small></b></div>' +
             '<div class="zf"><span>Länge</span><b class="N">47–53 cm <small>geschätzt</small></b></div>' +
             '<div class="zrl">' + ruler(40, 60, 236, 28, span=(47, 53), minl=50, minlab='', step=5, numsize=11) + '</div>' +
             '<div class="zf"><span>Gewässer</span><b>Ammersee</b></div>' +
             '<div class="zf"><span>Köder</span><b>Wobbler</b></div>' +
             '<div class="zf"><span>Zeit</span><b class="N">So 13.12.2026 · 8:12</b></div>' +
             '<div class="zf zck"><span>Verbleib</span><b><i class="cb"></i> entnommen <i class="cb"></i> zurück</b></div></div>' +
             '<div class="mx two"><div class="ob">%s Nachmessen</div><div class="ob prim">Ins Fangbuch</div></div>' % ic('board', 20))
    return phone(inner)

# =====================================================================
# 3 LEISTE (Inhalt Gewässer)
# =====================================================================
GW = [('Ammersee', 21, '5 Arten · meist Gummifisch', True), ('Wörthsee', 9, '3 Arten · meist Wobbler', False), ('Lech bei Landsberg', 7, '3 Arten · meist Spinner', False), ('Weiher am Sportplatz', 4, '2 Arten · meist Mais', False)]

def gwrows(style='a'):
    o = ''
    for n, c, s, today in GW:
        if style == 'tally':
            o += '<div class="gw"><div class="grow"><div class="gwn">%s%s</div>%s</div><b class="N gwc">%d</b></div>' % (n, ' <span class="et">heute</span>' if today else '', tally(c, 16, 24), c)
        else:
            o += '<div class="gw"><div class="grow"><div class="gwn">%s%s</div><div class="gws">%s</div></div><div class="gwc"><b class="N">%d</b><span>Fänge</span></div></div>' % (n, ' <span class="et">heute</span>' if today else '', s, c)
    return o

NOTE_GW = '<p class="mx fnote2">Nur Namen, die du selbst eingetragen hast. Fangbuch fragt nie nach deinem Standort.</p>'

def leiste2():
    inner = '<div class="mx">' + H('Gewässer', 56) + '</div>' + RT + '<div class="mx">' + gwrows() + '</div>' + NOTE_GW
    return phone(inner, tabbar('Gewässer', 'a'))

def leiste3():
    inner = '<div class="mx l3h"><span class="cp">4 Gewässer · 41 Fänge</span>' + H('Gewässer', 40) + '</div>' + RT + '<div class="mx">' + gwrows() + '</div>' + NOTE_GW
    return phone(inner, tabbar('Gewässer', 'b'))

def leiste4():
    inner = '<div class="mx l4h">' + ISO + H('Gewässer', 52) + '<div class="hl2">Ammersee ist heute eingestellt</div></div>' + RT + '<div class="mx">' + gwrows('tally') + '</div>' + NOTE_GW
    return phone(inner, tabbar('Gewässer', 'c'))

def leiste5():
    inner = '<div class="mx">' + H('Gewässer', 48) + '</div>' + RT + '<div class="mx">' + gwrows() + '</div>' + NOTE_GW
    return phone(inner, tabbar('Gewässer', 'd'))

# =====================================================================
# 4 LISTE
# =====================================================================
LROWS = [('M', 'April 2027'), ('D', 'Sa 17. Apr', 'Ammersee'), ('R', '07:40', 'Barsch', '31', 'Spinner', 't'), ('R', '06:55', 'Hecht', '64', 'Spinner', 'r', 'geschont'), ('R', '06:20', 'Barsch', '24', 'Spinner', 'r'),
         ('S', 'Sa 3. Apr', 'Wörthsee'), ('M', 'Dezember 2026'), ('D', 'So 13. Dez', 'Ammersee'), ('R', '09:05', 'Barsch', '28', 'Spinner', 'r'), ('R', '08:12', 'Hecht', '52', 'Wobbler', 't')]

def liste2():
    inner = ('<div class="mx l2h"><span class="lk">%s Ich</span></div><div class="mx">' % ic('back', 16) + H('Fangbuch', 56) + '</div>' + RT +
             '<div class="mx srch">%s<span>Art, Köder oder Gewässer suchen</span></div>' % ic('search', 20) +
             '<div class="mx utabs"><span class="on">Alle <b class="N">41</b></span><span>Barsch <b class="N">14</b></span><span>Hecht <b class="N">9</b></span><span>Zander <b class="N">6</b></span><span>Renke <b class="N">3</b></span></div>' +
             '<div class="mx">' + fk(LROWS) + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

MON = [('Mai', '26', [2, 9, 23, 30], [16], 4), ('Jun', '26', [6, 13, 14, 27], [20], 7), ('Jul', '26', [4, 18, 25], [], 6), ('Aug', '26', [1, 15, 29], [22], 5), ('Sep', '26', [5, 12], [], 5),
       ('Okt', '26', [3, 10, 24], [], 6), ('Nov', '26', [14], [], 2), ('Dez', '26', [5, 13], [], 3), ('Jan', '27', [], [], 0), ('Feb', '27', [], [], 0), ('Mär', '27', [], [20], 0), ('Apr', '27', [17], [3], 3)]
assert sum(m[4] for m in MON) == 41 and sum(len(m[3]) for m in MON) == 5

def liste3():
    dim = [31, 30, 31, 31, 30, 31, 30, 31, 31, 28, 31, 30]
    rows = ''
    for i, (m, y, days, sch, n) in enumerate(MON):
        cells = ''
        mo = (i + 4) % 12 + 1
        for d in range(1, 32):
            if d > dim[i]:
                cells += '<i class="x"></i>'
                continue
            hatch = (mo == 2 and d >= 15) or mo in (3, 4)
            cl = 'f' if d in days else ('s' if d in sch else '')
            if mo == 4 and d == 17: cl += ' td'
            cells += '<i class="%s%s"></i>' % (cl, ' h' if hatch else '')
        rows += '<div class="smr%s"><span class="smn">%s <small>%s</small></span><div class="smc">%s</div><b class="N">%s</b></div>' % (' sel' if m == 'Dez' else '', m, y, cells, n if n else '–')
    inner = ('<div class="mx">' + H('Saisonblatt', 50) + '<div class="hl2">Mai 2026 bis heute · 28 Angeltage · 41 Fänge</div></div>' + RT +
             '<div class="mx smk"><span><i class="f"></i> Angeltag</span><span><i class="s"></i> Schneidertag</span><span><i class="h"></i> Hecht · Zander geschont</span></div>' +
             '<div class="mx sm">' + rows + '</div>' +
             '<div class="mx smd"><div class="cp">So 13. Dez · Ammersee</div>' + fk([('R', '09:05', 'Barsch', '28', 'Spinner', 'r'), ('R', '08:12', 'Hecht', '52', 'Wobbler', 't')], head=False) + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

def liste4():
    def tile(art_, cm, d, k, est=False):
        return '<div class="pt">' + photo(116, cls='sq', extra='<span class="pl4 N">%s%s</span><span class="pk4">%s</span>' % ('ca.' if est else '', cm, ic('take' if k == 't' else 'ret', 16))) + '<div class="ptl"><b>%s</b> %s</div></div>' % (art_, d)
    inner = ('<div class="mx">' + H('Fangbuch', 52) + '</div>' + RT +
             '<div class="mx mrow">April 2027 <span>3</span></div><div class="pg">' + tile('Barsch', '31', '17.4.', 't') + tile('Hecht', '64', '17.4.', 'r') + tile('Barsch', '24', '17.4.', 'r') + '</div>' +
             '<div class="mx mrow">Dezember 2026 <span>3</span></div><div class="pg">' + tile('Barsch', '28', '13.12.', 'r') + tile('Hecht', '52', '13.12.', 't') + tile('Döbel', '44', '5.12.', 'r', True) + '</div>' +
             '<div class="mx mrow">November 2026 <span>2</span></div><div class="pg">' + tile('Zander', '58', '14.11.', 't') + tile('Barsch', '35', '14.11.', 'r') + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

def liste5():
    tabs = ''.join('<span class="%s">%s</span>' % ('on' if x == 'H' else '', x) for x in 'ABDHKRSZ')
    data = [(92, '3.10.26', 't', False), (78, '12.9.26', 't', False), (64, '17.4.27', 'r', False), (61, '6.6.26', 't', False), (52, '13.12.26', 't', False), (48, '23.5.26', 'r', False), (45, '4.7.26', 'r', True), (41, '14.11.26', 'r', True), (38, '15.8.26', 'r', False)]
    rows = ''
    for cm, d, k, est in data:
        rows += '<div class="hr5"><span class="N d5">%s</span><div class="b5"><i class="%s" style="width:%.1f%%"></i></div><b class="N">%s%d</b>%s</div>' % (d, 'est' if est else '', cm, 'ca.' if est else '', cm, ic('take' if k == 't' else 'ret', 16))
    inner = ('<div class="thumb">' + tabs + '</div><div class="l5">' + cap('Register · Art') + H('Hecht', 64) +
             '<div class="hl2"><b>9 Fänge</b> · Schonmaß 50 cm · <span style="white-space:nowrap">Schonzeit 15.2.–30.4.</span></div>' + RT +
             '<div class="ax5"><span style="left:0">0</span><span style="left:50%;transform:translateX(-50%)">50</span><span style="left:100%;transform:translateX(-100%)">100</span></div><div class="r5">' + rows + '<u class="m5"></u></div>' +
             '<p class="fnote3">Voll = gemessen, schraffiert = nur geschätzt. Rote Linie: Schonmaß.</p></div>')
    return phone(inner, tabbar('Ich', 'a'))

# =====================================================================
# 5 STATISTIK
# =====================================================================
REC = [('Hecht', 92, None, '3.10.'), ('Karpfen', 68, None, '1.8.'), ('Zander', 58, 71, '14.11.'), ('Döbel', 48, None, '30.5.'), ('Barsch', 41, None, '14.6.'), ('Schleie', 38, None, '4.7.')]
KOE = [('Gummifisch', 13), ('Spinner', 10), ('Wobbler', 9), ('Wurm', 7), ('Mais', 2)]

def recbars(rows=REC):
    o = '<div class="rb"><div class="rbax">' + ruler(0, 100, 244, 10, step=50, numsize=10, top=2, framed=False, cls='rbr') + '</div>'
    for n, g, e, d in rows:
        est = '<i class="est" style="left:%.1f%%;width:%.1f%%"></i>' % (g, e - g) if e else ''
        o += '<div class="rbr2"><span class="rbn">%s</span><div class="rbt"><i class="g" style="width:%.1f%%"></i>%s</div><b class="N">%d%s</b></div>' % (n, g, est, g, '<small> ca.%d</small>' % e if e else '')
    return o + '</div>'

def statistik2():
    inner = ('<div class="mx">' + H('Statistik', 50) + '</div>' + RT +
             '<p class="mx typo"><b class="N">41</b> Fänge an 28 Angeltagen, <b class="N">9</b> Arten, <b class="N">63 %</b> wieder zurück.</p>' +
             '<div class="mx">' + cap('Rekorde · zählt nur gemessen') + recbars() + '</div>' +
             '<div class="mx">' + cap('Köder · Strichliste') + ''.join('<div class="kt"><span>%s</span>%s<b class="N">%d</b></div>' % (k, tally(n, 15, 23), n) for k, n in KOE) + '</div>' +
             '<div class="mx">' + cap('Beißzeit · 24 Stunden') + dband(358, 52, 5, now=None, labels=True) + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

def statistik3():
    rows = ''
    data = [('Hecht', '92', 'gemessen · Ammersee · 3.10.2026', True), ('Karpfen', '68', 'gemessen · Weiher am Sportplatz · 1.8.', False), ('Zander', '58', 'gemessen · Wörthsee · 14.11. (geschätzt ca. 71)', False),
            ('Döbel', '48', 'gemessen · Lech · 30.5.', False), ('Barsch', '41', 'gemessen · Ammersee · 14.6.', False)]
    for i, (n, cm, s, top) in enumerate(data):
        rows += '<div class="bt%s"><div class="grow"><div class="btn3">%s</div><div class="bts">%s</div></div><div class="btc N">%s<small>cm</small></div></div>%s' % (' top' if top else '', n, s, cm, RT if top else '')
    inner = ('<div class="mx">' + cap('Seit Mai 2026 · nur gemessene Längen') + H('Bestenliste', 52) + '</div>' + RT +
             '<div class="mx">' + rows + '</div><p class="mx fnote2">Noch ohne gemessenen Fang: Renke, Rotauge, Aal, Schleie. Geschätzte Längen zählen nie als Rekord.</p>')
    return phone(inner, tabbar('Ich', 'a'))

def statistik4():
    rows = ''
    for m, y, days, sch, n in MON:
        rows += '<div class="mt"><span class="mtn">%s</span><div class="grow">%s%s</div><b class="N">%s</b></div>' % (m, tally(n, 18, 26) if n else '', '<span class="sch">%s</span>' % ('Schneidertag' if sch else 'nicht am Wasser') if (n == 0) else '', n if n else '–')
    inner = ('<div class="mx">' + H('Fänge je Monat', 46) + '<div class="hl2">Bester Monat: <b>Juni</b> mit 7 Fängen · Schneidertage: 5</div></div>' + RT +
             '<div class="mx">' + rows + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

def statistik5():
    M = [('Gummifisch', [3, 5, 5, 0, 0]), ('Spinner', [2, 0, 7, 0, 1]), ('Wobbler', [4, 1, 2, 0, 2]), ('Wurm', [0, 0, 0, 3, 4]), ('Mais', [0, 0, 0, 0, 2])]
    head = '<tr><th></th>' + ''.join('<th>%s</th>' % a for a in ['Hecht', 'Zander', 'Barsch', 'Renke', 'andere']) + '<th>Σ</th></tr>'
    body = ''
    for k, v in M:
        body += '<tr><th>%s</th>' % k + ''.join('<td class="N%s">%s</td>' % (' hv' if x >= 5 else (' z' if x == 0 else ''), x if x else '·') for x in v) + '<td class="N sum">%d</td></tr>' % sum(v)
    body += '<tr class="tot"><th>Σ</th>' + ''.join('<td class="N">%d</td>' % s for s in [9, 6, 14, 3, 9]) + '<td class="N sum">41</td></tr>'
    inner = ('<div class="mx">' + H('Was fängt was', 48) + '</div>' + RT +
             '<p class="mx typo sm">Deine Zander beißen auf <b>Gummifisch</b>: 5 von 6.</p>' +
             '<div class="mx"><table class="mxt">' + head + body + '</table></div>' +
             '<div class="mx" style="margin-top:14px">' + cap('Wann · 24 Stunden') + dband(358, 50, 5, now=None) + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

# =====================================================================
# 6 BEISSZEIT
# =====================================================================
SZ = [('Hecht', [((15, 2), (30, 4))], '50'), ('Zander', [((15, 2), (30, 4))], '50'), ('Äsche', [((1, 1), (30, 4))], '35'), ('Schleie', [((1, 5), (30, 6))], '26'),
      ('Renke', [((15, 10), (31, 12))], '30'), ('Bachforelle', [((1, 10), (15, 3))], '26'), ('Barsch', [], '–')]

def beiss2():
    inner = ('<div class="mx">' + H('Beißzeit', 52) + '<div class="hl2">aus deinen 41 Fängen · keine Vorhersage</div></div>' + RT +
             '<div class="mx">' + dband(358, 118, 7) + '<div class="dbk"><span><i class="ns"></i> Nacht</span><span><i class="nw"></i> jetzt 8:15</span><span>je Kästchen 1 Fang</span></div></div>' +
             '<div class="mx bz"><div><b class="N">19–22</b><span>Uhr · 15 Fänge · deine beste Zeit</span></div><div class="b2"><b class="N">5–8</b><span>Uhr · 12 Fänge</span></div></div>' +
             '<div class="mx">' + cap('Schonzeiten Bayern', 'margin-bottom:4px') + yband(SZ, lab=84, rh=24) +
             '<p class="src">AVBayFiG, Stand 28.11.2026 · Verein und Gewässer können strenger sein</p></div>')
    return phone(inner, tabbar('Beißzeit', 'a'))

def beiss3():
    top, bot = 150, 690
    hh = (bot - top) / 24.0
    y = lambda t: top + t * hh
    o = ''
    for t in range(25):
        o += '<div class="vtk%s" style="top:%.0fpx"><span class="N">%s</span></div>' % (' l' if t % 6 == 0 else '', y(t), t if t % 3 == 0 else '')
    for b, n in BINS.items():
        o += '<div class="vst" style="top:%.0fpx;width:%dpx"></div>' % (y(b / 2) + 1, n * 14)
    o += '<div class="vni" style="top:%dpx;height:%.0fpx"></div><div class="vni" style="top:%.0fpx;height:%.0fpx"></div>' % (top, y(6.4) - top, y(20.08), bot - y(20.08))
    o += '<div class="vbr" style="top:%.0fpx;height:%.0fpx"><b class="N">19–22 Uhr</b><span>15 Fänge, deine beste Zeit</span></div>' % (y(19), y(22) - y(19))
    o += '<div class="vbr b2" style="top:%.0fpx;height:%.0fpx"><b class="N">5–8 Uhr</b><span>12 Fänge</span></div>' % (y(5), y(8) - y(5))
    o += '<div class="vnow2" style="top:%.0fpx"><span>jetzt</span></div>' % y(8.25)
    inner = ('<div class="mx">' + H('Beißzeit', 46) + '<div class="hl2">Tag von oben nach unten · 1 Strich je Fang</div></div>' + RT +
             '<div class="vday b3">' + o + '</div>' +
             '<div class="mx szl b3s"><span class="hsw"></span>Heute geschont: Hecht, Zander, Äsche · bis 30.4.</div>')
    return phone(inner, tabbar('Beißzeit', 'a'))

def beiss4():
    def blk(n, cnt, best, bins, sz, maß):
        return ('<div class="b4"><div class="row-b">' + H(n, 34) + '<span class="N b4c">%d Fänge</span><span class="grow"></span><span class="b4b">%s</span></div>' % (cnt, best) +
                dband(358, 34, 4, now=None, labels=False, bins=bins) + yband([('', sz, maß)], head=False, right=False, lab=0, rh=12, todaylab=None) + '</div>')
    hb = {11: 1, 12: 2, 13: 1, 14: 1, 38: 1, 39: 2, 40: 1}
    zb = {37: 1, 40: 1, 41: 2, 42: 1, 44: 1}
    bb = {10: 2, 11: 1, 13: 1, 15: 1, 18: 1, 21: 1, 24: 1, 29: 1, 35: 1, 36: 2, 39: 1, 46: 1}
    inner = ('<div class="mx">' + cap('Je Zielfisch · Tag und Jahr') + H('Beißzeit', 50) + '</div>' + RT +
             '<div class="mx">' + blk('Hecht', 9, 'morgens 5–7 Uhr', hb, [((15, 2), (30, 4))], '50') + blk('Zander', 6, 'abends ab 18 Uhr', zb, [((15, 2), (30, 4))], '50') + blk('Barsch', 14, 'den ganzen Tag', bb, [], '') +
             '<div class="b4k"><span>oben: Fänge über 24 Stunden</span><span><i class="hsw"></i> unten: Schonzeit im Jahr, Strich = heute</span></div></div>')
    return phone(inner, tabbar('Beißzeit', 'a'))

def beiss5():
    cells = ''.join('<i class="cd">%s</i>' % d for d in ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'])
    cells += '<i class="cx"></i>' * 3
    for d in range(1, 31):
        cl = 'h'
        if d == 17: cl += ' td'
        lab = '<b class="N">%d</b>' % d
        mk = ''
        if d == 3: mk = '<em>Schneider</em>'
        if d == 17: mk = '<em class="N">3 Fänge</em>'
        cells += '<i class="cdy %s">%s%s</i>' % (cl, lab, mk)
    inner = ('<div class="mx">' + H('April 2027', 50) + '<div class="hl2"><span class="hsw"></span> ganzer Monat: Hecht, Zander, Äsche geschont</div></div>' + RT +
             '<div class="mx cal">' + cells + '</div>' +
             '<div class="mx nx5"><b>Ab 1. Mai</b> Hecht und Zander wieder frei, dafür Schleie geschont bis 30.6.</div>' +
             '<div class="mx">' + cap('Deine Beißzeit') + dband(358, 46, 5) + '</div>')
    return phone(inner, tabbar('Beißzeit', 'a'))

# =====================================================================
# 7 ICH
# =====================================================================
def row(l, v='', more=True):
    return '<div class="ir"><span>%s</span><b>%s</b>%s</div>' % (l, v, ic('more', 16) if more else '')

def ich2():
    inner = ('<div class="mx ih">' + cap('Dein Fangbuch · nur auf diesem iPhone') + H('41 Fänge', 70) + '<div class="ih2">9 Arten · seit Mai 2026</div></div>' + RT +
             '<div class="mx">' + cap2('Regeln', 'margin-top:4px') + row('Region', 'Bayern · geprüft 28.11.') + row('Schonzeit-Kalender', 'Erinnerung 3 Tage vorher') + row('Vereinsregeln', 'Ammersee: Hecht 60 cm') +
             cap2('Fangbuch', 'margin-top:8px') + row('Fangbuch', '41') + row('Statistik', '9 Arten') + row('Fangliste teilen', 'als PDF') + row('Abzeichen', '7 von 20') +
             cap2('Zielfische und Köder', 'margin-top:8px') + row('Zielfische', 'Hecht, Zander, Barsch') + row('Köder', '5 in der Box') +
             cap2('Konto', 'margin-top:8px') + row('Abo verwalten', 'Jahresabo bis 1.6.2027') + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

def ich3():
    inner = ('<div class="mx">' + H('Ich', 52) + '</div>' +
             '<div class="mx lic"><div class="lic-h"><span>Fangbuch · privat</span><span class="N">Nr. 0041</span></div>' +
             '<div class="lic-g"><span>Region</span><b>Bayern</b><span>Zielfische</span><b>Hecht, Zander, Barsch</b><span>Geführt seit</span><b>Mai 2026</b><span>Einträge</span><b class="N">41 Fänge · 9 Arten</b></div>' +
             stamp('Regeln geprüft<br>28.11.2026', 'ink', 'position:absolute;right:2px;bottom:-34px;line-height:1.05', 15) + '</div>' +
             '<div class="mx">' + row('Fangbuch und Statistik', '41') + row('Fangliste teilen', 'PDF') + row('Abzeichen', '7 von 20') + row('Schonzeit-Kalender', '3 Tage vorher') + row('Vereinsregeln', '1') + row('Köder', '5') + row('Abo verwalten', 'Jahresabo') + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

def ich4():
    items = [('Fangbuch', '41 Fänge'), ('Statistik und Rekorde', '9 Arten'), ('Abzeichen', '7 / 20'), ('Fangliste teilen', 'PDF'), ('Region', 'Bayern'), ('Schonzeit-Kalender', '7 Arten'), ('Erinnerung', '3 Tage'),
             ('Vereinsregeln', '1'), ('Zielfische', '3'), ('Köder', '5'), ('Abo verwalten', 'Jahresabo')]
    o = ''
    for i, (a, b) in enumerate(items, 1):
        o += '<div class="toc"><span class="N tn">%d</span><span class="tt">%s</span><i></i><b class="N">%s</b></div>' % (i, a, b)
        if i in (4, 8, 10):
            o += '<div class="tsp"></div>'
    inner = ('<div class="mx">' + cap('41 Fänge · 9 Arten · seit Mai 2026') + H('Inhalt', 64) + '</div>' + RT + '<div class="mx">' + o + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

def ich5():
    rows = [('Hecht', [((15, 2), (30, 4))], '50'), ('Zander', [((15, 2), (30, 4))], '50'), ('Barsch', [], '–'), ('Renke', [((15, 10), (31, 12))], '30')]
    inner = ('<div class="mx">' + H('Meine Zielfische', 42) + '<div class="hl2">Bayern · Erinnerung 3 Tage vor jeder Schonzeit</div></div>' + RT +
             '<div class="mx">' + yband(rows, lab=64, rh=30) + '<div class="lk">+ Zielfisch hinzufügen</div></div>' +
             '<div class="mx lnk2">' + ''.join('<div class="ir"><span>%s</span><b>%s</b>%s</div>' % (a, b, ic('more', 16)) for a, b in [('Fangbuch', '41'), ('Statistik', '9 Arten'), ('Fangliste teilen', 'PDF'), ('Abzeichen', '7 von 20'), ('Köder', '5'), ('Abo verwalten', 'Jahresabo')]) + '</div>')
    return phone(inner, tabbar('Ich', 'a'))

SCREENS = {}
exec(open('/tmp/claude-0/s/950222475499/scratchpad/gen_v3_texts.py', encoding='utf-8').read())
exec(open('/tmp/claude-0/s/950222475499/scratchpad/gen_v3_page.py', encoding='utf-8').read())
