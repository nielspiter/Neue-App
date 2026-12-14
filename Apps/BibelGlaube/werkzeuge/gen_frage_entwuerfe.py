# Erzeugt Apps/BibelGlaube/entwuerfe/frage-entwuerfe.json und auswahl.html
import json, html as H, os

OUT = '/home/user/Neue-App/Apps/BibelGlaube/entwuerfe'

# ---------- Grundbausteine ----------
P = {
 'sun': '<circle cx="12" cy="12" r="4"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9 7 7M17 17l2.1 2.1M4.9 19.1 7 17M17 7l2.1-2.1"/>',
 'home': '<path d="M3 11l9-7 9 7v9a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/>',
 'book': '<path d="M4 19V5a2 2 0 0 1 2-2h14v15H6a2 2 0 0 0-2 2 2 2 0 0 0 2 2h14M8 7h8"/>',
 'plans': '<path d="M10 6h10M10 12h10M10 18h10M3.5 6l1.5 1.5L8 4.5M3.5 12l1.5 1.5L8 10.5M3.5 18l1.5 1.5L8 16.5"/>',
 'compass': '<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5l-2 5-5 2 2-5z"/>',
 'person': '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4-6 8-6s7 2 8 6"/>',
 'menu': '<path d="M4 6h16M4 12h16M4 18h16"/>',
 'search': '<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>',
 'down': '<path d="M6 9l6 6 6-6"/>',
 'right': '<path d="M9 6l6 6-6 6"/>',
 'left': '<path d="M15 6l-6 6 6 6"/>',
 'mark': '<path d="M6 3h12v18l-6-4-6 4z"/>',
 'note': '<path d="M5 3h10l4 4v14H5zM9 12h6M9 16h6"/>',
 'copy': '<rect x="8" y="8" width="12" height="12" rx="1"/><path d="M4 16V4h12"/>',
 'share': '<path d="M12 3v12M7 8l5-5 5 5M5 13v8h14v-8"/>',
 'check': '<path d="M5 12l5 5 9-10"/>',
 'bell': '<path d="M6 16v-5a6 6 0 0 1 12 0v5l2 2H4zM10 21h4"/>',
 'gear': '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9 7 7M17 17l2.1 2.1M4.9 19.1 7 17M17 7l2.1-2.1"/>',
 'flame': '<path d="M12 3c1 4 6 6 6 11a6 6 0 0 1-12 0c0-3 2-5 3-6 0 2 1 3 2 3 0-3-1-5 1-8z"/>',
 'speaker': '<path d="M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6"/>',
 'plus': '<path d="M12 5v14M5 12h14"/>',
 'x': '<path d="M6 6l12 12M18 6 6 18"/>',
 'dots': '<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3.5"/>',
 'pray': '<path d="M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.5-7 10-7 10z"/>',
 'image': '<rect x="3" y="5" width="18" height="14" rx="1"/><path d="M3 16l5-5 4 4 3-3 6 6"/>',
 'play': '<path d="M8 5l11 7-11 7z"/>',
 'lock': '<rect x="5" y="11" width="14" height="10" rx="1"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
 'cmp': '<path d="M8 4v16M16 4v16M4 8h4M16 16h4"/>',
}

def ic(n, s=22, w=1.8, extra=''):
    return (f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" '
            f'stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"{extra}>{P[n]}</svg>')

def mix(a, p, b='bg'):
    return f'color-mix(in srgb,var(--{a}) {p}%,var(--{b}))'

HF = 'font-family:var(--font-head)'
BR = 'border-radius:var(--radius)'
BD = 'border:var(--lw,1px) solid var(--line)'
BT = 'border-top:var(--lw,1px) solid var(--line)'
BB = 'border-bottom:var(--lw,1px) solid var(--line)'
ROW = 'display:flex;align-items:center'

def SB():
    return ('<div style="height:47px;flex:none;display:flex;align-items:flex-end;justify-content:space-between;'
            'padding:0 28px 6px;font-weight:700;font-size:15px"><span>9:41</span><span style="display:flex;gap:6px">'
            '<svg width="17" height="11" viewBox="0 0 17 11"><path d="M1.5 10v-1M5.5 10V7M9.5 10V4M13.5 10V1" '
            'stroke="currentColor" stroke-width="2.6"/></svg><svg width="25" height="12" viewBox="0 0 25 12">'
            '<rect x=".5" y=".5" width="21" height="11" rx="3" fill="none" stroke="currentColor"/>'
            '<rect x="2.5" y="2.5" width="15" height="7" rx="1.5" fill="currentColor"/></svg></span></div>')

import re, itertools
_ids = itertools.count(1)
def compact(h):
    fid = f'bg{next(_ids)}'
    cnt = {}
    for m in re.finditer(r' style="([^"]*)"', h):
        cnt[m.group(1)] = cnt.get(m.group(1), 0) + 1
    cls = {}
    for st, n in sorted(cnt.items(), key=lambda x: -x[1] * len(x[0])):
        if n >= 2 and len(st) >= 18:
            cls[st] = f'c{len(cls)}'
    if not cls:
        return h
    css = ''.join(f'#{fid} .{c}{{{st}}}' for st, c in cls.items())
    first = h.index('>')
    head, rest = h[:first], h[first:]
    rest = re.sub(r' style="([^"]*)"', lambda m: f' class="{cls[m.group(1)]}"' if m.group(1) in cls else m.group(0), rest)
    return head + f' id="{fid}"' + rest[:1] + f'<style>{css}</style>' + rest[1:]

def frame(body):
    return compact('<div style="width:390px;height:844px;overflow:hidden;position:relative;display:flex;flex-direction:column;'
            'box-sizing:border-box;background:var(--bg);color:var(--fg);font-family:var(--font);font-size:15px;line-height:1.4">'
            + SB() + body + '</div>')

def main(inner, pad='0 20px'):
    return f'<div style="flex:1;overflow:hidden;padding:{pad};position:relative">{inner}</div>'

def lab(t, c='mute'):
    return (f'<div style="font-size:12px;font-weight:700;letter-spacing:.12em;text-transform:uppercase;'
            f'color:var(--{c});margin:18px 0 8px">{t}</div>')

def btn(t, w='100%', h=48, fs=17):
    return (f'<div style="{ROW};justify-content:center;width:{w};height:{h}px;background:var(--ac);color:var(--onac);'
            f'{BR};font-weight:700;font-size:{fs}px;{HF}">{t}</div>')

def bar(p, h=6):
    return (f'<div style="height:{h}px;background:{mix("fg",14)};{BR};overflow:hidden">'
            f'<div style="width:{p}%;height:100%;background:var(--ac)"></div></div>')

def row(left, right='', sub='', icon='', h=52):
    i = f'<span style="color:var(--ac);display:flex">{ic(icon)}</span>' if icon else ''
    s = f'<div style="font-size:13px;color:var(--mute)">{sub}</div>' if sub else ''
    return (f'<div style="{ROW};gap:12px;min-height:{h}px;{BB}">{i}<div style="flex:1"><div>{left}</div>{s}</div>'
            f'<span style="color:var(--mute);font-size:14px">{right}</span>'
            f'<span style="color:var(--mute);display:flex">{ic("right", 16)}</span></div>')

OWN = [('Heute', 'sun'), ('Bibel', 'book'), ('Pläne', 'plans'), ('Entdecken', 'compass'), ('Ich', 'person')]
YV = [('Start', 'home'), ('Bibel', 'book'), ('Pläne', 'plans'), ('Entdecken', 'compass'), ('Mehr', 'menu')]

def tab_yv(act):
    it = ''
    for l, n in YV:
        on = l == act
        it += (f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:2px;'
               f'color:var(--{"fg" if on else "mute"});font-size:10.5px;font-weight:{700 if on else 500}">'
               f'{ic(n, 25, 2.4 if on else 1.6)}{l}</div>')
    return f'<div style="flex:none;height:83px;{BT};background:var(--card);display:flex;padding-top:7px">{it}</div>'

def tab_alt(act):
    it = ''
    for l, n in OWN:
        on = l == act
        st = 'box-shadow:inset 0 3px 0 var(--ac);' if on else ''
        it += (f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;padding-top:9px;{st}'
               f'color:var(--{"ac" if on else "mute"});font-size:11px;font-weight:600">{ic(n, 23)}{l}</div>')
    return f'<div style="flex:none;height:84px;{BT};background:var(--bg);display:flex">{it}</div>'

def tab_rec(act, mini=True):
    m = ''
    if mini:
        m = (f'<div style="{ROW};gap:10px;height:44px;padding:0 16px;{BT};background:{mix("ac",10)};font-size:14px">'
             f'<span style="color:var(--ac);display:flex">{ic("book", 18)}</span><b style="font-weight:700">Weiterlesen</b>'
             f'<span style="color:var(--mute);flex:1">Johannes 3,16</span>{ic("right", 16)}</div>')
    it = ''
    for l, n in OWN:
        on = l == act
        rib = (f'<span style="position:absolute;top:0;left:50%;margin-left:-8px;width:16px;height:22px;background:var(--ac);'
               f'clip-path:polygon(0 0,100% 0,100% 100%,50% 72%,0 100%)"></span>') if on else ''
        it += (f'<div style="flex:1;position:relative;display:flex;flex-direction:column;align-items:center;gap:3px;'
               f'padding-top:{26 if on else 12}px;color:var(--{"fg" if on else "mute"});font-size:11px;'
               f'font-weight:{800 if on else 500}">{rib}{"" if on else ic(n, 23)}{l}</div>')
    return f'{m}<div style="flex:none;height:84px;{BT};background:var(--card);display:flex">{it}</div>'

def tab_3(act):
    def t(l, n):
        on = l == act
        return (f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;padding-top:12px;'
                f'color:var(--{"ac" if on else "mute"});font-size:11px;font-weight:700">{ic(n, 24)}{l}</div>')
    mid = (f'<div style="flex:1;display:flex;justify-content:center"><div style="margin-top:-26px;width:70px;height:70px;'
           f'border-radius:50%;background:var(--ac);color:var(--onac);display:flex;flex-direction:column;align-items:center;'
           f'justify-content:center;font-size:11px;font-weight:800;border:5px solid var(--bg)">{ic("book", 24, 2)}Lesen</div></div>')
    return f'<div style="flex:none;height:84px;{BT};background:var(--card);display:flex">{t("Heute","sun")}{mid}{t("Ich","person")}</div>'

def top_tabs(act, items=('Heute', 'Bibel', 'Pläne', 'Ich')):
    s = ''
    for l in items:
        on = l == act
        s += (f'<span style="padding:0 14px;height:36px;{ROW};{BR};font-weight:700;font-size:15px;'
              f'{"background:var(--fg);color:var(--bg)" if on else "color:var(--mute)"}">{l}</span>')
    return (f'<div style="flex:none;{ROW};gap:4px;padding:4px 16px 10px;{BB}">{s}'
            f'<span style="margin-left:auto;color:var(--mute);display:flex">{ic("search")}</span></div>')

# ---------- Texte (Lutherbibel 1912) ----------
JOH = {
 14: 'Und wie Mose in der Wüste eine Schlange erhöht hat, also muß des Menschen Sohn erhöht werden,',
 15: 'auf daß alle, die an ihn glauben, nicht verloren werden, sondern das ewige Leben haben.',
 16: 'Also hat Gott die Welt geliebt, daß er seinen eingeborenen Sohn gab, auf daß alle, die an ihn glauben, nicht verloren werden, sondern das ewige Leben haben.',
 17: 'Denn Gott hat seinen Sohn nicht gesandt in die Welt, daß er die Welt richte, sondern daß die Welt durch ihn selig werde.',
 18: 'Wer an ihn glaubt, der wird nicht gerichtet; wer aber nicht glaubt, der ist schon gerichtet, denn er glaubt nicht an den Namen des eingeborenen Sohnes Gottes.',
 19: 'Das ist aber das Gericht, daß das Licht in die Welt gekommen ist, und die Menschen liebten die Finsternis mehr als das Licht; denn ihre Werke waren böse.',
 20: 'Wer arges tut, der haßt das Licht und kommt nicht an das Licht, auf daß seine Werke nicht gestraft werden.',
 21: 'Wer aber die Wahrheit tut, der kommt an das Licht, daß seine Werke offenbar werden; denn sie sind in Gott getan.',
}
JES = 'Fürchte dich nicht, ich bin mit dir; weiche nicht, denn ich bin dein Gott; ich stärke dich, ich helfe dir auch, ich erhalte dich durch die rechte Hand meiner Gerechtigkeit.'
PS = 'Der HERR ist mein Hirte; mir wird nichts mangeln.'
HL = mix('ac2', 38)          # gelbe Markierung
SEL = mix('ac', 16)          # Auswahl
SW = [mix('ac2', 55), mix('ac', 40), f'color-mix(in srgb,var(--ac) 50%,var(--ac2))', mix('fg', 28), mix('ac2', 30, 'ac')]

def sw(size=30, sel=0, shape='50%'):
    s = ''
    for i, c in enumerate(SW):
        ring = 'outline:2px solid var(--fg);outline-offset:2px;' if i == sel else ''
        s += f'<span style="width:{size}px;height:{size}px;border-radius:{shape};background:{c};{ring}flex:none"></span>'
    return s

def act(n, l, col=True):
    if col:
        return (f'<div style="display:flex;flex-direction:column;align-items:center;gap:3px;font-size:11px;'
                f'color:var(--fg);min-width:48px">{ic(n, 22)}{l}</div>')
    return f'<div style="{ROW};gap:14px;height:50px;{BB};font-size:16px"><span style="color:var(--ac);display:flex">{ic(n)}</span>{l}</div>'

# =========================================================
# 1 · Startseite „Heute“
# =========================================================
def start_yv():
    b = (f'<div style="{ROW};justify-content:space-between;padding:6px 0 10px"><span style="width:36px;height:36px;border-radius:50%;'
         f'background:var(--ac);color:var(--onac);{ROW};justify-content:center;font-weight:700">M</span>'
         f'<span style="color:var(--fg);display:flex">{ic("bell")}</span></div>'
         f'<div style="font-weight:700;font-size:13px;color:var(--mute)">VERS DES TAGES · 14. DEZ.</div>'
         f'<div style="margin-top:8px;height:230px;{BR};background:linear-gradient(160deg,{mix("ac",45)},{mix("ac2",45)});'
         f'display:flex;flex-direction:column;justify-content:center;padding:24px;text-align:center">'
         f'<div style="font-size:18px;font-weight:600;line-height:1.35">„{JES[:86]} …“</div>'
         f'<div style="margin-top:10px;font-size:13px;font-weight:700">Jesaja 41,10 · LUT</div></div>'
         f'<div style="{ROW};justify-content:space-around;padding:10px 0;color:var(--fg);font-size:12px">'
         + act('pray', 'Gefällt mir') + act('image', 'Bild') + act('share', 'Teilen') + act('copy', 'Kopieren') +
         f'</div><div style="display:flex;gap:10px">'
         + ''.join(f'<div style="flex:1;height:74px;{BR};background:var(--card);{BD};padding:10px;box-sizing:border-box">'
                   f'<span style="color:var(--ac)">{ic("play", 18)}</span><div style="font-weight:700;font-size:14px">{t}</div></div>'
                   for t in ('Geführte Schrift', 'Geführtes Gebet')) +
         f'</div><div style="{ROW};gap:12px;margin-top:12px;padding:10px;background:var(--card);{BR};{BD}">'
         f'<span style="width:52px;height:52px;flex:none;{BR};background:linear-gradient(135deg,var(--ac),var(--ac2))"></span>'
         f'<div style="flex:1"><b>Psalmen in 30 Tagen</b><div style="font-size:13px;color:var(--mute)">Tag 5 · heute lesen</div></div>'
         f'{ic("right", 18)}</div>'
         f'<div style="margin-top:12px;padding:10px;{BR};{BD};font-size:14px"><b>Anna</b> hat Johannes 3,16 markiert</div>')
    return frame(main(b) + tab_yv('Start'))

def start_alt():
    b = (f'<div style="{HF};font-size:34px;font-weight:600;margin-top:6px">Heute</div>'
         f'<div style="color:var(--mute);font-size:14px">Montag, 14. Dezember</div>'
         f'<div style="{BT};{BB};margin:16px 0;padding:18px 4px;text-align:center">'
         f'<div style="font-size:20px;line-height:1.45;font-style:italic">„{JES}“</div>'
         f'<div style="margin-top:8px;font-size:13px;font-weight:700;letter-spacing:.1em;color:var(--ac)">JESAJA 41,10</div></div>'
         f'<div style="padding:14px;{BD};{BR};background:var(--card)">'
         f'<div style="font-size:12px;font-weight:700;letter-spacing:.1em;color:var(--mute)">HEUTIGER PLAN</div>'
         f'<div style="{HF};font-size:19px;font-weight:600;margin:4px 0">Psalmen in 30 Tagen</div>'
         f'<div style="font-size:14px;color:var(--mute);margin-bottom:8px">Tag 5 von 30 · Psalm 23–25</div>{bar(17)}'
         f'<div style="margin-top:12px">{btn("Lesen")}</div></div>'
         + row('Weiterlesen', 'Johannes 3', icon='book') + row('6 Tage in Folge', '', icon='flame')
         + row('Für Mama: Genesung', 'Gebet', icon='pray'))
    return frame(main(b) + tab_alt('Heute'))

def start_tag():
    def blk(z, t, inner, last=False):
        ln = '' if last else f'<span style="position:absolute;left:7px;top:22px;bottom:-6px;width:var(--lw,1px);background:var(--line)"></span>'
        return (f'<div style="position:relative;padding:0 0 22px 32px">{ln}<span style="position:absolute;left:0;top:4px;width:15px;'
                f'height:15px;border-radius:50%;background:var(--ac)"></span><div style="font-size:12px;font-weight:700;'
                f'letter-spacing:.12em;color:var(--mute)">{z}</div><div style="{HF};font-size:20px;font-weight:600;margin:2px 0 8px">{t}</div>{inner}</div>')
    b = (f'<div style="{HF};font-size:28px;font-weight:600;margin:8px 0 22px">Montag, 14. Dezember</div>'
         + blk('MORGENS', 'Tagesvers', f'<div style="font-size:16px;line-height:1.5">„{JES}“</div><div style="font-size:13px;color:var(--mute);margin-top:4px">Jesaja 41,10</div>')
         + blk('TAGSÜBER', 'Psalmen in 30 Tagen', f'<div style="font-size:14px;color:var(--mute);margin-bottom:10px">Tag 5 von 30 · Psalm 23–25</div>{btn("Psalm 23 lesen", "200px", 44, 15)}')
         + blk('ABENDS', 'Gebet', f'<div style="font-size:16px">Für Mama: Genesung</div><div style="font-size:13px;color:var(--mute)">seit 3 Tagen auf der Liste · 6 Tage in Folge</div>', True))
    return frame(main(b) + tab_3('Heute'))

def start_one():
    b = (f'<div style="margin-top:18px;padding:22px;{BR};background:var(--fg);color:var(--bg)">'
         f'<div style="font-size:13px;font-weight:700;letter-spacing:.12em;opacity:.75">WEITER BEI</div>'
         f'<div style="{HF};font-size:44px;font-weight:700;line-height:1.05;margin:6px 0">Psalm 23</div>'
         f'<div style="font-size:15px;opacity:.8">Psalmen in 30 Tagen · Tag 5 von 30</div>'
         f'<div style="margin-top:20px;{ROW};justify-content:center;height:56px;background:var(--ac);color:var(--onac);{BR};'
         f'font-weight:800;font-size:18px">Jetzt lesen</div></div>'
         f'<div style="{ROW};gap:16px;margin:22px 0;padding-bottom:18px;{BB}"><span style="{HF};font-size:56px;font-weight:700;color:var(--ac);line-height:1">6</span>'
         f'<span style="font-size:15px">Tage in Folge gelesen<br><span style="color:var(--mute)">Nächster Halt: 7 Tage</span></span></div>'
         f'{lab("Tagesvers")}<div style="font-size:16px;line-height:1.5">„{JES}“</div>'
         f'<div style="font-size:13px;color:var(--mute);margin-top:6px">Jesaja 41,10</div>')
    return frame(top_tabs('Heute') + main(b))

def chk(t, done, sub=''):
    c = (f'background:var(--ac);color:var(--onac);border:2px solid var(--ac)' if done else 'border:2px solid var(--line);color:transparent')
    s = f'<span style="color:var(--mute);font-size:13px;margin-left:auto">{sub}</span>' if sub else ''
    return (f'<div style="{ROW};gap:12px;height:48px;{BB}"><span style="width:26px;height:26px;border-radius:50%;{c};'
            f'{ROW};justify-content:center;flex:none">{ic("check", 16, 3)}</span>'
            f'<span style="font-size:17px;{"text-decoration:line-through;color:var(--mute)" if done else ""}">{t}</span>{s}</div>')

def start_rec():
    b = (f'<div style="{ROW};gap:14px;margin-top:6px"><span style="{HF};font-size:64px;font-weight:700;line-height:1;color:var(--ac)">14</span>'
         f'<div style="flex:1;line-height:1.2"><div style="{HF};font-size:20px;font-weight:600">Montag</div><div style="color:var(--mute)">Dezember</div></div>'
         f'<span style="{ROW};gap:4px;padding:6px 10px;{BD};{BR};font-weight:700;font-size:14px"><span style="color:var(--ac2);display:flex">{ic("flame", 18)}</span>6 Tage</span></div>'
         f'<div style="margin-top:16px;padding:2px 0 2px 16px;border-left:4px solid var(--ac)"><div style="font-size:18px;line-height:1.5">„{JES}“</div>'
         f'<div style="font-size:13px;font-weight:700;color:var(--mute);margin-top:6px">Jesaja 41,10 · Tagesvers</div></div>'
         + lab('Heute im Plan · Tag 5 von 30') +
         f'<div style="{HF};font-size:19px;font-weight:600;margin-bottom:2px">Psalmen in 30 Tagen</div>'
         + chk('Psalm 23', True, 'gelesen') + chk('Psalm 24', False, '10 Verse') + chk('Psalm 25', False, '22 Verse') +
         f'<div style="{ROW};gap:10px;margin-top:14px;font-size:15px"><span style="color:var(--ac);display:flex">{ic("pray", 20)}</span>'
         f'Für Mama: Genesung<span style="margin-left:auto;color:var(--mute);font-size:13px">Gebet</span></div>')
    return frame(main(b) + tab_rec('Heute'))

# =========================================================
# 2 · Lesen
# =========================================================
def verses(rng, num_style, sep=' ', hl=None, sel=None, note=None, selstyle=''):
    s = ''
    for v in rng:
        st = ''
        if v == 14: st = f'background:{HL};'
        if v == 16: st = selstyle
        n = f'<sup style="{num_style}">{v}</sup>'
        nt = f'<span style="color:var(--ac);vertical-align:-3px">{ic("note", 16)}</span>' if v == 17 else ''
        s += f'<span style="{st}">{n}{JOH[v]}</span>{nt}{sep}'
    return s

def lesen_yv():
    hd = (f'<div style="flex:none;{ROW};gap:8px;padding:6px 14px 10px;{BB}">'
          f'<span style="{ROW};gap:4px;padding:0 12px;height:34px;background:var(--card);{BR};font-weight:700">Johannes 3{ic("down", 14)}</span>'
          f'<span style="{ROW};gap:4px;padding:0 10px;height:34px;background:var(--card);{BR};font-weight:700">LUT{ic("down", 14)}</span>'
          f'<span style="margin-left:auto;display:flex;gap:16px">{ic("speaker")}<b style="font-size:18px">Aa</b>{ic("dots")}</span></div>')
    txt = verses(range(14, 22), 'font-size:11px;color:var(--mute);margin-right:3px', selstyle='text-decoration:underline dotted;text-underline-offset:4px;text-decoration-thickness:2px')
    b = f'<div style="font-size:17px;line-height:1.7;padding-top:12px">{txt}</div>'
    sheet = (f'<div style="position:absolute;left:0;right:0;bottom:0;background:var(--card);border-radius:var(--radius) var(--radius) 0 0;'
             f'{BT};padding:12px 16px 30px"><div style="{ROW};justify-content:space-between;font-weight:700">Johannes 3,16 {ic("x", 18)}</div>'
             f'<div style="{ROW};gap:12px;margin:12px 0">{sw(32, 9)}<span style="width:32px;height:32px;border-radius:50%;{BD};{ROW};justify-content:center">{ic("plus", 16)}</span></div>'
             f'<div style="{ROW};justify-content:space-between">' + act('pray', 'Markieren') + act('note', 'Notiz') + act('image', 'Bild')
             + act('cmp', 'Vergleichen') + act('share', 'Teilen') + act('copy', 'Kopieren') + '</div></div>')
    return frame(hd + main(b + sheet, '0 20px'))

def lesen_alt():
    hd = (f'<div style="flex:none;{ROW};gap:10px;padding:4px 16px 10px;{BB}"><span style="color:var(--ac)">{ic("left")}</span>'
          f'<b style="{HF};font-size:20px">Johannes 3</b><span style="color:var(--mute);font-size:13px">Luther 1912</span>'
          f'<span style="margin-left:auto;display:flex;gap:16px"><b>Aa</b>{ic("search")}</span></div>')
    txt = verses(range(14, 22), f'font-size:12px;font-weight:700;color:var(--ac);margin-right:3px',
                 selstyle=f'background:{SEL};border-bottom:2px solid var(--ac)')
    b = f'<div style="font-size:18px;line-height:1.65;padding-top:12px;text-align:justify;hyphens:auto" lang="de">{txt}</div>'
    tb = (f'<div style="flex:none;{BT};padding:10px 16px;background:var(--bg)"><div style="{ROW};gap:12px">{sw(30, 9, "4px")}'
          f'<span style="font-size:13px;color:var(--mute);margin-left:auto">Vers 16</span></div><div style="{ROW};justify-content:space-around;margin-top:8px">'
          + act('note', 'Notiz') + act('mark', 'Lesezeichen') + act('copy', 'Kopieren') + act('share', 'Teilen') + '</div></div>')
    return frame(hd + main(b) + tb + tab_alt('Bibel'))

def lesen_rand():
    hd = (f'<div style="flex:none;{ROW};justify-content:space-between;padding:4px 16px 10px;color:var(--mute)">{ic("left")}'
          f'<b style="{HF};font-size:15px;letter-spacing:.18em;color:var(--fg)">JOHANNES · 3</b>{ic("right")}</div>')
    rows = ''
    for v in range(14, 21):
        st = f'background:{HL};' if v == 14 else (f'background:{SEL};' if v == 16 else '')
        mg = f'<div style="font-size:12px;color:var(--ac);line-height:1.3;font-style:italic">Notiz: Er kam zu retten.</div>' if v == 17 else ''
        rows += (f'<div style="display:flex;gap:10px;padding:6px 0;{st}"><span style="width:26px;flex:none;text-align:right;font-weight:700;'
                 f'font-size:13px;color:var(--ac);padding-top:3px">{v}</span><div style="width:228px;font-size:17px;line-height:1.55">{JOH[v]}</div>'
                 f'<div style="width:64px;flex:none">{mg}</div></div>')
    side = (f'<div style="position:absolute;right:8px;top:56px;width:50px;padding:8px 0;background:var(--card);{BD};{BR};'
            f'display:flex;flex-direction:column;align-items:center;gap:8px">{sw(26, 9)}<span style="height:1px;width:30px;background:var(--line)"></span>'
            + ''.join(f'<span style="display:flex">{ic(n)}</span>' for n in ('note', 'mark', 'copy', 'share')) + '</div>')
    return frame(hd + main(rows + side, '0 10px 0 0'))

def lesen_karte():
    hd = (f'<div style="flex:none;{ROW};justify-content:space-between;padding:4px 18px 8px"><b style="{HF};font-size:20px">Johannes 3</b>'
          f'<span style="color:var(--mute)">{ic("x")}</span></div>')
    txt = verses(range(14, 18), 'font-size:11px;margin-right:3px')
    b = f'<div style="font-size:17px;line-height:1.6;opacity:.3">{txt}</div>'
    sh = (f'<div style="position:absolute;left:0;right:0;bottom:0;height:560px;background:var(--bg);{BT};padding:16px 20px;box-sizing:border-box">'
          f'<div style="padding:16px;{BR};background:var(--card);{BD}"><div style="font-size:12px;font-weight:700;letter-spacing:.12em;color:var(--ac)">JOHANNES 3,16</div>'
          f'<div style="font-size:19px;line-height:1.45;margin-top:6px">{JOH[16]}</div></div>'
          f'{lab("Farbe")}<div style="display:flex;gap:8px">{sw(60, 9, "var(--radius)").replace("height:60px", "height:44px")}</div>'
          f'{lab("Mit diesem Vers")}' + act('note', 'Notiz schreiben', False) + act('mark', 'Lesezeichen setzen', False)
          + act('copy', 'Kopieren', False) + act('share', 'Teilen', False) + '</div>')
    return frame(hd + main(b + sh))

def lesen_rec():
    hd = (f'<div style="flex:none;{ROW};gap:8px;padding:4px 14px 10px;{BB}"><span style="{ROW};color:var(--ac);font-weight:700;font-size:14px">{ic("left", 18)}Heute</span>'
          f'<span style="margin:0 auto;{ROW};gap:4px;font-weight:700;{HF};font-size:18px">Johannes 3{ic("down", 16)}</span>'
          f'<span style="display:flex;gap:14px;font-weight:700">Aa {ic("search", 20)}</span></div>')
    ns = 'font-size:12px;font-weight:700;color:var(--ac);margin-right:4px'
    pre = verses(range(14, 16), ns)
    post = verses(range(17, 20), ns)
    tool = (f'<div style="margin:10px 0 12px;padding:10px 12px;{BD};{BR};background:var(--card)"><div style="{ROW};gap:10px">{sw(30, 9)}'
            f'<span style="margin-left:auto;font-size:12px;color:var(--mute)">Vers 16</span></div><div style="{ROW};justify-content:space-between;margin-top:10px">'
            + act('note', 'Notiz') + act('mark', 'Lesezeichen') + act('copy', 'Kopieren') + act('share', 'Teilen') + '</div></div>')
    b = (f'<div style="font-size:12px;color:var(--mute);text-align:center;padding:8px 0 4px">Luther 1912</div>'
         f'<div style="font-size:18px;line-height:1.62">{pre}<div style="margin-top:6px;padding:4px 0 4px 12px;border-left:4px solid var(--ac);background:{SEL}">'
         f'<sup style="{ns}">16</sup>{JOH[16]}</div>{tool}{post}</div>')
    nav = (f'<div style="flex:none;{ROW};justify-content:space-between;height:60px;padding:0 18px 14px;{BT};color:var(--mute);font-size:14px;font-weight:700">'
           f'<span style="{ROW};gap:4px">{ic("left", 18)}Kapitel 2</span><span>3 / 21</span><span style="{ROW};gap:4px">Kapitel 4{ic("right", 18)}</span></div>')
    return frame(hd + main(b) + nav)

# =========================================================
# 3 · Stelle wählen
# =========================================================
NT = ['Matthäus', 'Markus', 'Lukas', 'Johannes', 'Apostelgeschichte', 'Römer', '1. Korinther', '2. Korinther', 'Galater', 'Epheser', 'Philipper', 'Kolosser']

def grid(n, cols, sel=3, h=44, fs=16, gap=6):
    s = ''
    for i in range(1, n + 1):
        on = i == sel
        s += (f'<span style="height:{h}px;{ROW};justify-content:center;{BR};font-size:{fs}px;font-weight:600;'
              f'{"background:var(--ac);color:var(--onac)" if on else "background:var(--card)"}">{i}</span>')
    return f'<div style="display:grid;grid-template-columns:repeat({cols},1fr);gap:{gap}px">{s}</div>'

def stelle_yv():
    hd = (f'<div style="flex:none;{ROW};justify-content:space-between;padding:6px 16px 10px;{BB}"><span style="color:var(--mute)">Abbrechen</span>'
          f'<b style="font-size:17px">Bücher</b>{ic("search")}</div>'
          f'<div style="flex:none;display:flex;margin:10px 16px;{BD};{BR};overflow:hidden;font-weight:700;font-size:14px">'
          f'<span style="flex:1;text-align:center;padding:7px">Altes Testament</span><span style="flex:1;text-align:center;padding:7px;background:var(--fg);color:var(--bg)">Neues Testament</span></div>')
    b = ''
    for bk in NT[:9]:
        on = bk == 'Johannes'
        b += f'<div style="{ROW};justify-content:space-between;height:48px;{BB};font-size:17px;{"font-weight:700" if on else ""}">{bk}<span style="color:var(--mute);display:flex">{ic("down" if on else "right", 16)}</span></div>'
        if on:
            b += f'<div style="padding:10px 0 12px;{BB}">{grid(21, 5, 3, 46)}</div>'
    return frame(hd + main(b, '0 16px'))

def stelle_alt():
    hd = (f'<div style="flex:none;{ROW};gap:8px;padding:4px 16px 10px;{BB}"><span style="{ROW};gap:6px;padding:0 12px;height:38px;{BD};{BR};font-weight:700;{HF};font-size:17px">Johannes 3{ic("down", 14)}</span>'
          f'<span style="padding:0 10px;height:38px;{ROW};{BD};{BR};font-size:13px;font-weight:700">LUT1912</span><span style="margin-left:auto;display:flex;gap:16px"><b>Aa</b>{ic("search")}</span></div>')
    b = (lab('Zuletzt gelesen') + '<div style="display:flex;gap:8px;flex-wrap:wrap">' +
         ''.join(f'<span style="padding:6px 12px;{BD};{BR};font-size:14px;font-weight:600">{t}</span>' for t in ('Johannes 3', 'Psalm 23', 'Römer 8', 'Jesaja 41')) +
         f'</div>{lab("Johannes · Kapitel")}{grid(21, 6, 3, 48)}'
         f'<div style="margin-top:18px;{ROW};justify-content:space-between;padding:12px 0;{BT};font-size:15px">Anderes Buch wählen{ic("right", 18)}</div>')
    return frame(hd + main(b) + tab_alt('Bibel'))

ABBR = [('Mt', 1), ('Mk', 1), ('Lk', 1), ('Joh', 1), ('Apg', 2), ('Röm', 3), ('1Kor', 3), ('2Kor', 3), ('Gal', 3), ('Eph', 3), ('Phil', 3), ('Kol', 3),
        ('1Th', 3), ('2Th', 3), ('1Tim', 3), ('2Tim', 3), ('Tit', 3), ('Phlm', 3), ('Hebr', 4), ('Jak', 4), ('1Petr', 4), ('2Petr', 4),
        ('1Joh', 4), ('2Joh', 4), ('3Joh', 4), ('Jud', 4), ('Offb', 5)]

def stelle_regal():
    col = {1: 'var(--ac)', 2: 'var(--ac2)', 3: mix('ac', 30), 4: mix('ac2', 40), 5: 'var(--fg)'}
    fgc = {1: 'var(--onac)', 2: 'var(--fg)', 3: 'var(--fg)', 4: 'var(--fg)', 5: 'var(--bg)'}
    t = ''
    for a, g in ABBR:
        on = a == 'Joh'
        t += (f'<span style="height:58px;{ROW};justify-content:center;font-weight:800;font-size:14px;background:{col[g]};color:{fgc[g]};{BR};'
              f'{"outline:3px solid var(--fg);outline-offset:2px" if on else ""}">{a}</span>')
    leg = ''.join(f'<span style="{ROW};gap:5px"><i style="width:10px;height:10px;background:{col[g]};display:inline-block"></i>{n}</span>'
                  for n, g in (('Evangelien', 1), ('Geschichte', 2), ('Briefe', 3), ('Hebr.–Jud.', 4), ('Offenbarung', 5)))
    b = (f'<div style="{HF};font-size:28px;font-weight:700;margin:6px 0 4px">Neues Testament</div>'
         f'<div style="color:var(--mute);font-size:14px;margin-bottom:12px">27 Bücher · Altes Testament: nach links wischen</div>'
         f'<div style="display:grid;grid-template-columns:repeat(5,1fr);gap:7px">{t}</div>'
         f'<div style="display:flex;flex-wrap:wrap;gap:6px 12px;margin-top:14px;font-size:12px;color:var(--mute)">{leg}</div>'
         f'<div style="margin-top:14px;padding:12px;{BD};{BR};font-size:15px">Johannes: 21 Kapitel · zuletzt Kapitel 3</div>')
    return frame(main(b) + tab_3('Lesen'))

def stelle_tipp():
    b = (f'<div style="{HF};font-size:26px;font-weight:700;margin:16px 0 10px">Wohin?</div>'
         f'<div style="{ROW};gap:10px;height:60px;padding:0 14px;border:2px solid var(--ac);{BR};font-size:24px;font-weight:600">'
         f'<span style="color:var(--mute);display:flex">{ic("search")}</span>Joh 3<span style="width:2px;height:28px;background:var(--ac)"></span></div>'
         f'<div style="font-size:13px;color:var(--mute);margin:6px 0 6px">Kurz tippen genügt: „ps 23“, „röm 8,28“, „1kor 13“</div>'
         + row('<b>Johannes 3</b>', '21 Verse', icon='book') + row('Johannes 3,16', 'Vers', icon='book') + row('1. Johannes 3', '24 Verse', icon='book')
         + lab('Zuletzt') + '<div style="display:flex;gap:8px;flex-wrap:wrap">'
         + ''.join(f'<span style="padding:8px 14px;background:var(--card);{BR};font-size:15px">{t}</span>' for t in ('Psalm 23', 'Römer 8', 'Jesaja 41', 'Matthäus 5'))
         + '</div>' + lab('Oder blättern') + row('Altes Testament', '39 Bücher') + row('Neues Testament', '27 Bücher'))
    return frame(top_tabs('Bibel') + main(b))

def stelle_rec():
    hd = (f'<div style="flex:none;{ROW};justify-content:space-between;padding:4px 18px 8px"><b style="{HF};font-size:22px">Stelle wählen</b>'
          f'<span style="color:var(--mute)">{ic("x")}</span></div><div style="flex:none;display:flex;gap:8px;padding:0 18px 10px;overflow:hidden">'
          + ''.join(f'<span style="flex:none;padding:7px 12px;{BD};{BR};font-size:14px;font-weight:600">{t}</span>' for t in ('Johannes 3', 'Psalm 23', 'Römer 8', 'Jesaja 41')) +
          f'</div><div style="flex:none;display:flex;margin:0 18px;{BB};font-weight:700;font-size:14px"><span style="padding:8px 0;margin-right:22px;color:var(--mute)">Altes T.</span>'
          f'<span style="padding:8px 0;box-shadow:inset 0 -3px 0 var(--ac)">Neues Testament</span></div>')
    bl = ''
    for bk in NT:
        on = bk == 'Johannes'
        bl += (f'<div style="height:46px;{ROW};padding:0 10px;font-size:16px;{BR};'
               f'{"background:var(--fg);color:var(--bg);font-weight:700" if on else ""}">{bk}</div>')
    b = (f'<div style="display:flex;gap:12px;height:100%"><div style="width:168px;flex:none">{bl}</div>'
         f'<div style="flex:1;padding-top:6px"><div style="font-size:12px;font-weight:700;color:var(--mute);margin-bottom:8px">JOHANNES · 21</div>{grid(21, 3, 3, 46)}</div></div>')
    return frame(hd + main(b, '10px 18px 0') + tab_rec('Bibel', False))

# =========================================================
# 4 · Menüleiste
# =========================================================
def disc_content(dim=True):
    op = 'opacity:.45;' if dim else ''
    tiles = ''.join(f'<span style="height:64px;{ROW};padding:0 12px;{BR};background:var(--card);{BD};font-weight:700;font-size:15px">{t}</span>'
                    for t in ('Trost', 'Hoffnung', 'Gebet', 'Anfang', 'Psalmen', 'Jahresplan'))
    return (f'<div style="{op}"><div style="{HF};font-size:30px;font-weight:700;margin:6px 0 12px">Entdecken</div>'
            f'<div style="{ROW};gap:8px;height:44px;padding:0 12px;background:var(--card);{BR};color:var(--mute)">{ic("search", 18)}Bibel und Pläne durchsuchen</div>'
            f'{lab("Themen")}<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px">{tiles}</div>'
            f'{lab("Bekannte Stellen")}<div style="font-size:15px;line-height:2">Psalm 23 · Johannes 3 · Römer 8 · Jesaja 41</div></div>')

def note(t):
    return (f'<div style="position:absolute;left:16px;right:16px;bottom:14px;padding:10px 12px;background:var(--fg);color:var(--bg);'
            f'{BR};font-size:13px;line-height:1.35">{t}</div>')

def menu_yv():
    return frame(main(disc_content() + note('Fünf Plätze: Start · Bibel · Pläne · Entdecken · Mehr. Profil, Notizen und Einstellungen liegen unter „Mehr“.')) + tab_yv('Entdecken'))

def menu_alt():
    return frame(main(disc_content() + note('Fünf Plätze mit eigenen Namen: Heute · Bibel · Pläne · Entdecken · Ich. Strich über dem aktiven Platz.')) + tab_alt('Entdecken'))

def menu_3():
    c = (f'<div style="opacity:.45"><div style="{HF};font-size:30px;font-weight:700;margin:6px 0 12px">Ich</div>'
         + row('Meine Pläne', '3') + row('Entdecken', 'Themen') + row('Notizen', '12') + row('Gebete', '7') + row('Einstellungen') + '</div>')
    return frame(main(c + note('Nur drei Plätze: Heute · Lesen · Ich. Der große Knopf in der Mitte öffnet immer die Bibel an der letzten Stelle; Pläne und Entdecken liegen in „Heute“ und „Ich“.')) + tab_3('Ich'))

def menu_side():
    items = [('sun', 'Heute', 0), ('book', 'Bibel', 0), ('plans', 'Pläne', 0), ('compass', 'Entdecken', 1), ('pray', 'Gebete', 0), ('note', 'Notizen', 0), ('gear', 'Einstellungen', 0)]
    li = ''.join(f'<div style="{ROW};gap:14px;height:52px;padding:0 14px;{BR};font-size:17px;font-weight:600;'
                 f'{"background:var(--ac);color:var(--onac)" if on else ""}">{ic(n)}{l}</div>' for n, l, on in items)
    dr = (f'<div style="position:absolute;left:0;top:0;bottom:0;width:290px;background:var(--card);border-right:var(--lw,1px) solid var(--line);padding:10px 14px;box-sizing:border-box">'
          f'<div style="{HF};font-size:22px;font-weight:700;margin:6px 6px 16px">Bibel &amp; Glaube</div>{li}'
          f'<div style="position:absolute;left:20px;right:20px;bottom:30px;font-size:13px;color:var(--mute)">Ohne Leiste unten: das Menü klappt von links auf, die Seite bleibt ganz frei zum Lesen.</div></div>')
    hd = f'<div style="flex:none;{ROW};gap:12px;padding:4px 16px 10px">{ic("menu")}<b>Entdecken</b></div>'
    return frame(hd + main(disc_content() + dr, '0'))

def menu_rec():
    return frame(main(disc_content() + note('Lesebändchen-Leiste: das Band hängt über dem aktiven Platz. Darüber führt „Weiterlesen“ mit einem Tipp zurück an die letzte Stelle.')) + tab_rec('Entdecken'))

# =========================================================
# 5 · Lesepläne
# =========================================================
PL = [('Psalmen in 30 Tagen', 5, 30, 'Psalm 23–25', ''), ('Johannes in 21 Tagen', 12, 21, 'Johannes 12', ''),
      ('Die Bibel in einem Jahr', 40, 365, '1. Mose 40–41', '3 Tage im Rückstand')]
TH = [('Trost', 7), ('Hoffnung', 14), ('Gebet', 10), ('Anfang', 21), ('Jahresplan', 365)]

def plaene_yv():
    seg = ''.join(f'<span style="padding:0 12px;height:34px;{ROW};{BR};font-size:13px;font-weight:700;{"background:var(--fg);color:var(--bg)" if i == 0 else "background:var(--card)"}">{t}</span>'
                  for i, t in enumerate(('Meine Pläne', 'Pläne finden', 'Gespeichert', 'Fertig')))
    li = ''
    for t, d, n, r, w in PL:
        li += (f'<div style="{ROW};gap:12px;padding:12px 0;{BB}"><span style="width:64px;height:64px;flex:none;{BR};background:linear-gradient(135deg,{mix("ac",70)},{mix("ac2",70)})"></span>'
               f'<div style="flex:1"><b style="font-size:16px">{t}</b><div style="font-size:13px;color:var(--mute);margin:2px 0 6px">Tag {d} von {n}</div>{bar(round(d * 100 / n), 4)}</div>'
               f'<span style="color:var(--mute)">{ic("dots")}</span></div>')
    b = (f'<div style="{HF};font-size:30px;font-weight:700;margin:6px 0 12px">Pläne</div><div style="display:flex;gap:6px;margin-bottom:6px">{seg}</div>{li}'
         f'<div style="font-size:13px;color:var(--mute);margin-top:10px">Rückstand? Menü „…“ → „Aufholen“</div><div style="margin-top:14px">{btn("Pläne finden")}</div>')
    return frame(main(b) + tab_yv('Pläne'))

def plaene_alt():
    c = ''
    for t, d, n, r, w in PL:
        wl = (f'<div style="{ROW};justify-content:space-between;margin-top:8px;font-size:13px;font-weight:700;color:var(--ac)">{w}<span style="padding:4px 10px;{BD};{BR}">Aufholen</span></div>') if w else ''
        c += (f'<div style="padding:12px 14px;margin-bottom:8px;{BD};{BR};background:var(--card)"><div style="{ROW};justify-content:space-between"><b style="{HF};font-size:17px">{t}</b>'
              f'<span style="font-size:13px;color:var(--mute)">{d}/{n}</span></div><div style="font-size:13px;color:var(--mute);margin:2px 0 8px">Heute: {r}</div>{bar(round(d * 100 / n), 4)}{wl}</div>')
    th = ''.join(row(t, f'{n} Tage', h=44) for t, n in TH)
    b = f'<div style="{HF};font-size:30px;font-weight:600;margin:6px 0 12px">Meine Pläne</div>{c}{lab("Entdecken")}{th}'
    return frame(main(b) + tab_alt('Pläne'))

def plaene_kal():
    pills = ''.join(f'<span style="flex:none;padding:7px 12px;{BR};font-size:13px;font-weight:700;{"background:var(--fg);color:var(--bg)" if i == 0 else BD}">{t}</span>'
                    for i, t in enumerate(('Psalmen 30', 'Johannes 21', 'Bibel 365')))
    cells = ''
    for i in range(1, 31):
        st = ('background:var(--ac);color:var(--onac)' if i < 5 else ('border:2px solid var(--ac);font-weight:800' if i == 5 else 'background:var(--card);color:var(--mute)'))
        cells += f'<span style="height:46px;{ROW};justify-content:center;{BR};font-size:15px;{st}">{i}</span>'
    b = (f'<div style="display:flex;gap:6px;margin:6px 0 14px">{pills}</div>'
         f'<div style="{HF};font-size:26px;font-weight:700">Psalmen in 30 Tagen</div><div style="font-size:14px;color:var(--mute);margin:2px 0 12px">4 geschafft · heute Tag 5 · noch 25</div>'
         f'<div style="display:grid;grid-template-columns:repeat(6,1fr);gap:6px">{cells}</div>'
         f'<div style="margin-top:14px;padding:12px;{BD};{BR}"><b>Tag 5 · Psalm 23–25</b><div style="font-size:13px;color:var(--mute);margin:2px 0 10px">etwa 6 Minuten</div>{btn("Tag 5 lesen", "100%", 44, 16)}</div>'
         f'<div style="font-size:13px;color:var(--mute);margin-top:10px">Ausgelassene Tage bleiben einfach offen und lassen sich nachholen.</div>')
    return frame(main(b) + tab_3('Heute'))

def plaene_regal():
    t = ''
    for i, (tt, d, n, r, w) in enumerate(PL + [('Trost', 0, 7, '', ''), ]):
        p = round(d * 100 / n)
        t += (f'<div style="height:{196 if i < 2 else 150}px;{BR};padding:14px;box-sizing:border-box;display:flex;flex-direction:column;justify-content:space-between;'
              f'background:{"var(--ac)" if i == 0 else mix("ac", 22) if i == 1 else "var(--card)"};color:{"var(--onac)" if i == 0 else "var(--fg)"};{BD}">'
              f'<b style="{HF};font-size:19px;line-height:1.2">{tt}</b><div><div style="{HF};font-size:34px;font-weight:800;line-height:1">{p if d else "neu"}{"%" if d else ""}</div>'
              f'<div style="font-size:12px;opacity:.8">{"Tag %d von %d" % (d, n) if d else "7 Tage · Starten"}</div></div></div>')
    b = (f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:14px">{t}</div>{lab("Themen")}<div style="display:flex;flex-wrap:wrap;gap:8px">'
         + ''.join(f'<span style="padding:8px 12px;{BD};{BR};font-size:14px">{a} · {n} T.</span>' for a, n in TH) + '</div>')
    return frame(top_tabs('Pläne') + main(b))

def plaene_rec():
    li = ''
    for t, d, n, r, w in PL[:2]:
        li += (f'<div style="{ROW};gap:12px;padding:12px 0;{BB}"><div style="flex:1"><div style="font-size:13px;color:var(--mute)">{t} · Tag {d}/{n}</div>'
               f'<b style="{HF};font-size:19px">{r}</b><div style="margin-top:6px;width:170px">{bar(round(d * 100 / n), 4)}</div></div>'
               f'{btn("Lesen", "92px", 44, 15)}</div>')
    rk = (f'<div style="margin-top:12px;padding:12px 14px;{BR};background:{mix("ac2", 22)};{BD}"><b>Die Bibel in einem Jahr · 3 Tage offen</b>'
          f'<div style="font-size:14px;margin:4px 0 10px">Kein Druck: Aufholen verschiebt den Plan um 3 Tage, oder lies die offenen Tage nach.</div>'
          f'<div style="display:flex;gap:8px"><span style="padding:8px 14px;background:var(--fg);color:var(--bg);{BR};font-weight:700;font-size:14px">Plan verschieben</span>'
          f'<span style="padding:8px 14px;{BD};{BR};font-weight:700;font-size:14px">Nachlesen</span></div></div>')
    ln = ''.join(f'<span style="flex:1;text-align:center;padding:8px 0;{BR};font-size:14px;font-weight:700;{"background:var(--fg);color:var(--bg)" if i == 0 else BD}">{t}</span>'
                 for i, t in enumerate(('1 Woche', '2–3 Wo.', '1 Monat', '1 Jahr')))
    b = (f'<div style="{HF};font-size:28px;font-weight:700;margin:6px 0 4px">Pläne</div>{lab("Heute fällig")}{li}{rk}'
         f'{lab("Neuer Plan · nach Länge")}<div style="display:flex;gap:6px;margin-bottom:6px">{ln}</div>'
         + row('Trost', '7 Tage', h=44) + row('Gebet lernen', '10 Tage', h=44))
    return frame(main(b) + tab_rec('Pläne'))

# =========================================================
# 6 · Tag geschafft
# =========================================================
WD = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So']

def week(n_done=6, today=6, size=36):
    s = ''
    for i, d in enumerate(WD):
        dn = i < n_done
        s += (f'<div style="display:flex;flex-direction:column;align-items:center;gap:4px;font-size:12px;color:var(--mute)">{d}'
              f'<span style="width:{size}px;height:{size}px;border-radius:50%;{ROW};justify-content:center;'
              f'{"background:var(--ac);color:var(--onac)" if dn else "border:2px dashed var(--line)"}">{ic("check", 16, 3) if dn else ""}</span></div>')
    return f'<div style="display:flex;justify-content:space-between">{s}</div>'

def ring(p, inner, s=150):
    return (f'<div style="width:{s}px;height:{s}px;border-radius:50%;margin:0 auto;background:conic-gradient(var(--ac) {p}%,{mix("fg", 12)} 0);'
            f'{ROW};justify-content:center"><div style="width:{s - 24}px;height:{s - 24}px;border-radius:50%;background:var(--bg);{ROW};'
            f'flex-direction:column;justify-content:center">{inner}</div></div>')

def gesch_yv():
    b = (f'<div style="{ROW};justify-content:space-between;padding:4px 0">{ic("x")}{ic("share")}</div>'
         f'<div style="margin:16px auto 0;width:200px;height:120px;{BR};background:linear-gradient(135deg,{mix("ac",70)},{mix("ac2",70)})"></div>'
         f'<div style="width:84px;height:84px;margin:-42px auto 0;border-radius:50%;background:var(--ac);color:var(--onac);{ROW};justify-content:center;border:6px solid var(--bg)">{ic("check", 40, 3)}</div>'
         f'<div style="text-align:center;{HF};font-size:28px;font-weight:800;margin-top:12px">Tag 5 abgeschlossen!</div>'
         f'<div style="text-align:center;color:var(--mute)">Psalmen in 30 Tagen</div>'
         f'<div style="margin:20px 0;padding:14px;{BR};background:var(--card)"><div style="{ROW};gap:8px;font-weight:700;margin-bottom:10px">'
         f'<span style="color:var(--ac2);display:flex">{ic("flame", 20)}</span>6 Tage Serie</div>{week(6, 6, 30)}</div>'
         f'{btn("Weiter zu Tag 6")}<div style="text-align:center;margin-top:14px;font-weight:700;color:var(--ac)">Mit Freunden teilen</div>')
    return frame(main(b))

def gesch_alt():
    inner = '<span style="color:var(--ac);display:flex">' + ic('check', 36, 3) + '</span><b style="' + HF + ';font-size:22px">5 von 30</b>'
    b = (f'<div style="margin-top:34px">{ring(17, inner)}</div>'
         f'<div style="text-align:center;{HF};font-size:27px;font-weight:600;margin-top:18px">Tag 5 geschafft</div>'
         f'<div style="text-align:center;color:var(--mute);margin:4px 20px 20px">Schön, dass du dir heute Zeit genommen hast.</div>'
         f'<div style="font-weight:700;margin-bottom:10px">6 Tage in Folge</div>{week()}'
         f'<div style="margin-top:20px">' + row('Morgen: Psalm 26–28', '', icon='book') + row('Erinnerung täglich 7:00', '', icon='bell') + '</div>'
         f'<div style="margin-top:20px">{btn("Fertig")}</div>')
    return frame(main(b))

def gesch_weg():
    pts = []
    for i in range(30):
        r, c = divmod(i, 6)
        x = 40 + (c if r % 2 == 0 else 5 - c) * 58
        pts.append((x, 30 + r * 62))
    path = 'M' + ' L'.join(f'{x} {y}' for x, y in pts)
    dots = ''.join(f'<circle cx="{x}" cy="{y}" r="{11 if i == 4 else 7}" fill="{"var(--ac)" if i < 5 else "var(--bg)"}" stroke="var(--ac)" stroke-width="2"/>' for i, (x, y) in enumerate(pts))
    svg = (f'<svg width="350" height="318" viewBox="0 0 350 318"><path d="{path}" fill="none" stroke="var(--line)" stroke-width="4" stroke-dasharray="2 8" stroke-linecap="round"/>{dots}'
           f'<text x="{pts[4][0]}" y="{pts[4][1] - 18}" text-anchor="middle" fill="currentColor" font-size="13" font-weight="700">heute</text>'
           f'<text x="{pts[29][0]}" y="{pts[29][1] + 28}" text-anchor="middle" fill="var(--mute)" font-size="12">Tag 30</text></svg>')
    b = (f'<div style="{HF};font-size:30px;font-weight:700;margin:14px 0 2px">Ein Stück weiter</div>'
         f'<div style="color:var(--mute);margin-bottom:12px">Psalmen in 30 Tagen · Tag 5 von 30 geschafft</div>{svg}'
         f'<div style="{ROW};gap:10px;margin:8px 0 16px;padding:12px;{BD};{BR}"><span style="color:var(--ac2);display:flex">{ic("flame")}</span><b>6 Tage in Folge</b>'
         f'<span style="margin-left:auto;color:var(--mute);font-size:14px">Morgen: Psalm 26–28</span></div>{btn("Fertig")}')
    return frame(main(b))

def gesch_still():
    b = (f'<div style="text-align:center;margin-top:70px;font-size:13px;font-weight:700;letter-spacing:.14em;color:var(--mute)">TAG 5 VON 30 GELESEN</div>'
         f'<div style="text-align:center;{HF};font-size:30px;line-height:1.3;margin:24px 8px">„{PS}“</div>'
         f'<div style="text-align:center;color:var(--mute)">Psalm 23,1</div>'
         f'<div style="margin-top:40px;font-weight:700">Was nimmst du heute mit?</div><div style="margin-top:8px;height:120px;padding:12px;{BD};{BR};color:var(--mute);box-sizing:border-box">'
         f'Ein Satz für dich, bleibt nur auf diesem iPhone …</div>'
         f'<div style="margin-top:22px">{btn("Speichern und fertig")}</div><div style="text-align:center;margin-top:14px;color:var(--mute);font-weight:700">Ohne Notiz schließen</div>'
         f'<div style="text-align:center;margin-top:22px;font-size:13px;color:var(--mute)">6 Tage in Folge · morgen Psalm 26–28</div>')
    return frame(main(b))

def gesch_rec():
    segs = ''.join(f'<span style="flex:1;height:10px;background:{"var(--ac)" if i < 5 else mix("fg", 12)}"></span>' for i in range(30))
    b = (f'<div style="position:relative;margin-top:16px;padding:18px;{BD};{BR};background:var(--card)">'
         f'<div style="font-size:12px;font-weight:700;letter-spacing:.12em;color:var(--mute)">MONTAG, 14. DEZEMBER</div>'
         f'<div style="{HF};font-size:30px;font-weight:700;margin:4px 0 10px">Tag 5 geschafft</div>'
         + chk('Psalm 23', True) + chk('Psalm 24', True) + chk('Psalm 25', True) +
         f'<span style="position:absolute;right:16px;bottom:20px;transform:rotate(-12deg);padding:4px 10px;border:3px solid var(--ac);color:var(--ac);'
         f'font-weight:800;letter-spacing:.12em;{BR}">GELESEN</span></div>'
         f'<div style="{ROW};justify-content:space-between;margin:18px 0 6px;font-size:14px"><b>Psalmen in 30 Tagen</b><span style="color:var(--mute)">5 / 30</span></div>'
         f'<div style="display:flex;gap:2px">{segs}</div>'
         f'<div style="{ROW};gap:8px;margin:20px 0 10px;font-weight:700"><span style="color:var(--ac2);display:flex">{ic("flame", 20)}</span>6 Tage in Folge</div>{week(6, 6, 34)}'
         f'<div style="margin-top:14px">' + row('Morgen: Psalm 26–28', 'ca. 6 Min.', icon='book', h=48) + row('Erinnerung 7:00', 'ändern', icon='bell', h=48) + '</div>'
         f'<div style="margin-top:16px">{btn("Fertig")}</div>')
    return frame(main(b))

# =========================================================
# 7 · Profil „Ich“
# =========================================================
def prof_yv():
    li = ''.join(row(t, '', icon=n, h=50) for n, t in (('pray', 'Markierungen'), ('note', 'Notizen'), ('mark', 'Lesezeichen'), ('image', 'Bilder'),
                                                     ('flame', 'Abzeichen'), ('plans', 'Gebete'), ('gear', 'Einstellungen'), ('compass', 'Hilfe und Rückmeldung')))
    b = (f'<div style="text-align:center;margin-top:8px"><span style="display:inline-flex;width:84px;height:84px;border-radius:50%;background:var(--ac);color:var(--onac);'
         f'align-items:center;justify-content:center;{HF};font-size:34px;font-weight:700">M</span><div style="{HF};font-size:24px;font-weight:700;margin-top:8px">Maria</div>'
         f'<div style="{ROW};justify-content:center;gap:24px;margin:10px 0 6px;font-size:13px;color:var(--mute)"><span><b style="color:var(--fg);font-size:17px">4</b> Freunde</span>'
         f'<span><b style="color:var(--fg);font-size:17px">3</b> Pläne</span><span><b style="color:var(--fg);font-size:17px">6</b> Tage</span></div>'
         f'<div style="display:inline-block;padding:6px 16px;{BD};{BR};font-size:14px;font-weight:700">Profil bearbeiten</div></div>{li}')
    return frame(main(b) + tab_yv('Mehr'))

def toggle(on=True):
    return (f'<span style="width:50px;height:30px;border-radius:15px;background:{"var(--ac)" if on else mix("fg", 20)};position:relative;flex:none">'
            f'<i style="position:absolute;top:3px;{"right" if on else "left"}:3px;width:24px;height:24px;border-radius:50%;background:var(--bg)"></i></span>')

def prof_alt():
    nums = ''.join(f'<div style="flex:1;text-align:center"><div style="{HF};font-size:28px;font-weight:700">{n}</div><div style="font-size:12px;color:var(--mute)">{t}</div></div>'
                   for n, t in (('48', 'Markierungen'), ('12', 'Notizen'), ('9', 'Lesezeichen')))
    b = (f'<div style="{HF};font-size:32px;font-weight:600;margin:4px 0 10px">Ich</div><div style="display:flex;padding:12px 0;{BT};{BB}">{nums}</div>'
         + lab('Meine Sammlung') + row('Markierungen', '48', h=44) + row('Notizen', '12', h=44) + row('Lesezeichen', '9', h=44) + row('Gebete', '7', h=44)
         + lab('Einstellungen') + row('Übersetzung', 'Luther 1912', h=44) + f'<div style="{ROW};justify-content:space-between;height:44px;{BB}">Nachtmodus{toggle(False)}</div>'
         + lab('Abo und Texte') + row('Über die Texte (gemeinfrei)', '', h=44))
    return frame(main(b) + tab_alt('Ich'))

def prof_tage():
    chips = ''.join(f'<span style="padding:7px 12px;{BR};font-size:13px;font-weight:700;{"background:var(--fg);color:var(--bg)" if i == 0 else BD}">{t}</span>'
                    for i, t in enumerate(('Alles', 'Markiert', 'Notizen', 'Gebete')))
    def e(d, k, t, x=''):
        return (f'<div style="display:flex;gap:12px;padding:10px 0;{BB}"><div style="width:58px;flex:none;font-size:12px;font-weight:700;color:var(--mute);padding-top:2px">{d}</div>'
                f'<div><div style="font-size:12px;font-weight:700;letter-spacing:.08em;color:var(--ac)">{k}</div><div style="font-size:16px;line-height:1.4">{t}</div>'
                f'{f"<div style=font-size:14px;color:var(--mute)>{x}</div>" if x else ""}</div></div>')
    b = (f'<div style="{ROW};justify-content:space-between;margin:4px 0 12px"><b style="{HF};font-size:30px">Mein Weg</b>{ic("gear")}</div>'
         f'<div style="display:flex;gap:6px;margin-bottom:6px">{chips}</div>'
         + e('HEUTE', 'MARKIERT · JOHANNES 3,16', 'Also hat Gott die Welt geliebt …')
         + e('HEUTE', 'PLAN', 'Psalmen in 30 Tagen · Tag 5 geschafft')
         + e('GESTERN', 'NOTIZ · JOHANNES 3,17', '„Er kam nicht zum Richten, sondern zum Retten.“')
         + e('12. DEZ.', 'GEBET ERHÖRT', 'Bewerbung von Jonas', 'nach 9 Tagen abgehakt')
         + e('10. DEZ.', 'LESEZEICHEN', 'Psalm 23'))
    return frame(main(b) + tab_3('Ich'))

def prof_kachel():
    k = ''.join(f'<div style="height:112px;padding:12px;box-sizing:border-box;{BR};{BD};background:{"var(--ac)" if i == 0 else "var(--card)"};'
                f'color:{"var(--onac)" if i == 0 else "var(--fg)"};display:flex;flex-direction:column;justify-content:space-between">'
                f'<span style="display:flex">{ic(n, 22)}</span><div><div style="{HF};font-size:30px;font-weight:800;line-height:1">{z}</div><div style="font-size:13px">{t}</div></div></div>'
                for i, (n, z, t) in enumerate((('pray', '48', 'Markierungen'), ('note', '12', 'Notizen'), ('mark', '9', 'Lesezeichen'),
                                               ('plans', '7', 'Gebete · 2 erhört'), ('book', '3', 'Pläne'), ('flame', '6', 'Tage in Folge'))))
    b = (f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:14px">{k}</div>'
         + lab('Einstellungen') + row('Schrift und Größe', 'Literatur, 18 pt', h=44) + row('Erinnerung', '7:00', h=44) + row('Abo', 'Jahr', h=44))
    return frame(top_tabs('Ich') + main(b))

def dots5(k):
    return ''.join('<i style="width:10px;height:10px;border-radius:50%;background:' + c + '"></i>' for c in SW[:k])

def prof_rec():
    bk = ''.join(f'<div style="{ROW};gap:10px;height:46px;{BB}"><b style="flex:1;font-weight:600">{t}</b>'
                 f'<span style="display:flex;gap:3px">{dots5(k)}</span>'
                 f'<span style="color:var(--mute);font-size:14px;white-space:nowrap">{n}</span></div>'
                 for t, k, n in (('Psalmen', 3, '22 Einträge'), ('Johannes', 4, '14 Einträge'), ('Römer', 2, '8 Einträge'), ('Jesaja', 1, '4 Einträge')))
    b = (f'<div style="{HF};font-size:30px;font-weight:700;margin:4px 0 10px">Ich</div>'
         f'<div style="{ROW};gap:8px;height:48px;padding:0 12px;{BD};{BR};color:var(--mute);font-size:15px">{ic("search", 20)}Notizen und Markierungen durchsuchen</div>'
         f'<div style="display:flex;gap:6px;margin:10px 0 0;font-size:13px;font-weight:700"><span style="padding:6px 10px;background:var(--fg);color:var(--bg);{BR}">Nach Buch</span>'
         f'<span style="padding:6px 10px;{BD};{BR}">Nach Datum</span><span style="padding:6px 10px;{BD};{BR}">Nach Farbe</span></div>{bk}'
         + row('Gebete', '7 · 2 erhört', icon='pray', h=48) + row('Einstellungen', 'Schrift, Nachtmodus', icon='gear', h=48) + row('Über die Texte', 'gemeinfrei', icon='book', h=48) +
         f'<div style="{ROW};gap:8px;margin-top:12px;font-size:13px;color:var(--mute)">{ic("lock", 16)}Alles bleibt auf diesem iPhone · ohne Konto</div>')
    return frame(main(b) + tab_rec('Ich', False))

# =========================================================
YVN = 'So macht es YouVersion'
BILD = [
 ('Startseite „Heute“', [
   (YVN, 'Nachzeichnung zum Vergleich: Profilbild oben, Vers des Tages als großes Bild mit Gefällt-mir/Bild/Teilen, geführte Schrift und geführtes Gebet, aktive Pläne, Beiträge von Freunden; Leiste Start · Bibel · Pläne · Entdecken · Mehr. Wird nie gebaut.', start_yv, 'marktfuehrer'),
   ('Andachtsbuch (bisher gebaut)', 'Wie die bisher gebaute App: Tagesvers frei zwischen Linien statt Bildkarte, darunter nur der heutige Plan mit „Lesen“, Weiterlesen, Serie und Gebet, ohne Freunde und Videos; eigene Leiste Heute · Bibel · Pläne · Entdecken · Ich.', start_alt, ''),
   ('Tageslauf wie ein Stundenbuch', 'Statt Kartenstapel ein Tageslauf Morgens · Tagsüber · Abends (Vers, Plan, Gebet) und nur drei Plätze in der Leiste mit großem Lesen-Knopf in der Mitte.', start_tag, ''),
   ('Ein großer Knopf', 'Statt vieler Bereiche ein einziger großer Block „Weiter bei Psalm 23“, die Serie als große Zahl und das Menü als Reiter oben statt unten.', start_one, ''),
   ('Kalenderblatt', 'Empfehlung: Datum wie auf einem Abreißkalender, Tagesvers ohne Bild und die Teile des heutigen Plan-Tags direkt zum Abhaken; so ist der Plan-Tag in 2 Tipps erledigt (Ziel aus SOLL.md), ohne Freunde-Beiträge und ruhiger als beim Marktführer.', start_rec, 'empfehlung')]),
 ('Lesen: Kapitel mit markiertem Vers und Vers-Leiste', [
   (YVN, 'Nachzeichnung zum Vergleich: oben Buch/Kapitel und Übersetzung als Knöpfe, Hören, Aa; Fließtext mit kleinen Versnummern, ausgewählter Vers gepunktet unterstrichen; Blatt von unten mit Farben und sechs Aktionen. Wird nie gebaut.', lesen_yv, 'marktfuehrer'),
   ('Buchsatz mit Leiste unten (bisher gebaut)', 'Wie die bisher gebaute App: Lesetext im Blocksatz wie ein gedrucktes Buch, Vers-Leiste flach über der Menüleiste statt als Blatt, nur vier Aktionen, kein Hören und keine Bilder.', lesen_alt, ''),
   ('Randspalte', 'Jeder Vers als eigene Zeile mit Nummer im Rand, Notizen stehen als Randbemerkung daneben, die Werkzeuge kommen als schmale Säule am rechten Rand statt unten.', lesen_rand, ''),
   ('Vers-Karte', 'Der gewählte Vers erscheint groß als Karte, der Rest tritt zurück; Farben als große Felder und Aktionen als beschriftete Liste statt kleiner Symbole.', lesen_karte, ''),
   ('Leiste im Text', 'Empfehlung: Die Werkzeuge öffnen sich direkt unter dem gewählten Vers im Text, verdecken also nichts; Menüleiste blendet beim Lesen aus, unten nur Kapitel vor/zurück. Lesetext in 18 pt mit viel Zeilenabstand, ruhigste Lesefläche.', lesen_rec, 'empfehlung')]),
 ('Stelle wählen: Buch und Kapitel', [
   (YVN, 'Nachzeichnung zum Vergleich: Liste aller Bücher in Bibel-Reihenfolge mit Umschalter Altes/Neues Testament; ein Buch klappt auf und zeigt darunter das Kapitelraster. Wird nie gebaut.', stelle_yv, 'marktfuehrer'),
   ('Wähler mit Zuletzt gelesen (bisher gebaut)', 'Wie die bisher gebaute App: Wähler „Johannes 3“ oben, darunter zuerst die zuletzt gelesenen Stellen und das Kapitelraster des aktuellen Buchs statt einer langen Bücherliste.', stelle_alt, ''),
   ('Bücherregal', 'Alle 27 Bücher als farbige Kacheln mit Kurznamen auf einem Blick, nach Gruppen (Evangelien, Briefe …) gefärbt, statt einer langen Liste.', stelle_regal, ''),
   ('Stelle eintippen', 'Statt Listen ein großes Eingabefeld: „Joh 3“ tippen und die Stelle wählen; zuletzt gelesene Stellen als Knöpfe darunter.', stelle_tipp, ''),
   ('Zwei Spalten', 'Empfehlung: Bücher links und Kapitel rechts gleichzeitig sichtbar, darüber die letzten Stellen; jede Stelle in 2 Tipps ohne Auf- und Zuklappen, große Tippflächen.', stelle_rec, 'empfehlung')]),
 ('Menüleiste', [
   (YVN, 'Nachzeichnung zum Vergleich: fünf Plätze Start · Bibel · Pläne · Entdecken · Mehr, aktiver Platz kräftiger; Profil und Sammlung liegen unter „Mehr“. Wird nie gebaut.', menu_yv, 'marktfuehrer'),
   ('Fünf Plätze mit Strich (bisher gebaut)', 'Wie die bisher gebaute App: eigene Namen Heute · Bibel · Pläne · Entdecken · Ich, das Profil hat einen eigenen Platz und ein Strich markiert den aktiven Platz.', menu_alt, ''),
   ('Drei Plätze mit Lesen-Knopf', 'Nur Heute · Lesen · Ich, die Bibel als großer runder Knopf in der Mitte; Pläne und Entdecken wandern in die anderen Seiten.', menu_3, ''),
   ('Seitenmenü', 'Keine Leiste unten: ein Menü klappt von links auf und zeigt auch Gebete und Notizen direkt, die Seite bleibt zum Lesen ganz frei.', menu_side, ''),
   ('Lesebändchen', 'Empfehlung: Fünf eigene Plätze, über dem aktiven hängt ein Band wie das Lesebändchen einer Bibel; darüber eine Zeile „Weiterlesen“, die mit einem Tipp an die letzte Stelle führt (gibt es beim Marktführer so nicht).', menu_rec, 'empfehlung')]),
 ('Lesepläne', [
   (YVN, 'Nachzeichnung zum Vergleich: Reiter Meine Pläne · Pläne finden · Gespeichert · Fertig, Pläne mit Vorschaubild, „Tag x von y“ und Balken; Aufholen versteckt im Menü „…“. Wird nie gebaut.', plaene_yv, 'marktfuehrer'),
   ('Plan-Karten mit Rückstand (bisher gebaut)', 'Wie die bisher gebaute App: Karten ohne Bilder mit dem heutigen Abschnitt, Rückstand und „Aufholen“ sichtbar auf der Karte statt im Menü, Themen als Liste mit Länge.', plaene_alt, ''),
   ('Kalender je Plan', 'Ein Plan auf einmal als Kalender mit allen Tagen (erledigt, heute, offen) statt einer Liste, Wechsel über Knöpfe oben.', plaene_kal, ''),
   ('Regal mit großen Zahlen', 'Pläne als große Kacheln mit Prozentzahl statt Liste mit Bildern, Themen als Schlagworte; Menü als Reiter oben.', plaene_regal, ''),
   ('Heute fällig', 'Empfehlung: Oben steht nur, was heute zu lesen ist, mit eigenem „Lesen“-Knopf je Plan; Rückstand ohne Druck mit zwei klaren Wegen (verschieben oder nachlesen) statt verstecktem Menüpunkt; neue Pläne nach Länge.', plaene_rec, 'empfehlung')]),
 ('Tag geschafft: Plan-Tag fertig, Serie', [
   (YVN, 'Nachzeichnung zum Vergleich: Plan-Bild mit großem Haken, „Tag 5 abgeschlossen!“, Serie mit Wochenpunkten, Knopf zum nächsten Tag und Teilen mit Freunden. Wird nie gebaut.', gesch_yv, 'marktfuehrer'),
   ('Ring und Wochenstreifen (bisher gebaut)', 'Wie die bisher gebaute App: Ring mit „5 von 30“, ein freundlicher Satz, Wochenstreifen, morgen und Erinnerung, Knopf „Fertig“; kein Teilen, kein Drängen zum nächsten Tag.', gesch_alt, ''),
   ('Pilgerweg', 'Der Plan als gewundener Weg mit 30 Stationen, „heute“ ist markiert; zeigt die ganze Strecke statt nur eines Hakens.', gesch_weg, ''),
   ('Stiller Abschluss', 'Statt Feier ein Vers zum Mitnehmen (Psalm 23,1) und ein Feld für einen eigenen Gedanken; die Serie steht nur klein darunter.', gesch_still, ''),
   ('Abgehaktes Kalenderblatt', 'Empfehlung: Das Tagesblatt mit allen drei abgehakten Psalmen und einem Stempel „Gelesen“, 30 Felder für den ganzen Plan, Serie als Woche und morgen mit Erinnerung; freut sich mit, ohne zu drängen und ohne Teilen.', gesch_rec, 'empfehlung')]),
 ('Profil „Ich“', [
   (YVN, 'Nachzeichnung zum Vergleich: unter „Mehr“ Profilbild, Name, Freunde und Zahlen, dann Markierungen, Notizen, Lesezeichen, Bilder, Abzeichen, Gebete, Einstellungen, Hilfe. Wird nie gebaut.', prof_yv, 'marktfuehrer'),
   ('Zahlen und Sammlung (bisher gebaut)', 'Wie die bisher gebaute App: eigener Platz „Ich“ ohne Profilbild und Freunde, Zahlen oben, dann Sammlung, Einstellungen mit Nachtmodus und „Über die Texte“.', prof_alt, ''),
   ('Mein Weg', 'Statt Listen ein Tagebuch: alle Markierungen, Notizen, Pläne und erhörten Gebete nach Datum, mit Filtern oben.', prof_tage, ''),
   ('Sechs Kacheln', 'Sechs große Zahlenkacheln (auch Gebete und Serie) statt Liste, Einstellungen kurz darunter, Menü als Reiter oben.', prof_kachel, ''),
   ('Suchen und nach Buch', 'Empfehlung: Oben eine Suche über alle Notizen und Markierungen, darunter nach Bibelbuch geordnet; behebt die Schwäche des Marktführers „alte Notizen schwer wiederzufinden“ (jede Notiz in höchstens 2 Tipps) und zeigt klar „Alles bleibt auf diesem iPhone“.', prof_rec, 'empfehlung')]),
]

# ---------- Stile ----------
def gf(q):
    return f'<link rel="stylesheet" href="https://fonts.googleapis.com/css2?{q}&display=swap">'

STILE = [
 {'name': 'Laudes – Morgenlicht', 'marke': 'empfehlung',
  'inspiration': 'Das Morgengebet (Laudes) im Stundengebet bei kühlem Frühlicht: heller, leicht bläulicher Himmel, tiefes Nachtblau als Tinte, ein Streifen Sonnengold am Horizont.',
  'text': 'Gelesen wird meist morgens, oft bei Tageslicht: deshalb ein heller, kühler Grund (kein Creme) mit fast schwarzer blauer Schrift, Kontrast etwa 16:1 für den Fließtext, Nebentext über 7:1. Lesetext in Literata, einer Schrift, die für langes Lesen auf Bildschirmen gezeichnet wurde, Titel in der kantigen Familjen Grotesk. Übernommen: die Stille und Ordnung des Stundenbuchs (Tageszeiten, schmale Linien); eigen: kühle Farbwelt, Indigo statt Kirchenrot, Gold nur für Serie und Markierung, fast eckige Formen (2 px) und Haarlinien statt Karten mit Schatten. Klar anders als YouVersion (kein Weiß mit Rot, keine schlichte Sans im Text). Gegenprobe (2. Modell, ohne Vorwissen): bestanden.',
  'vars': {'--bg': '#F2F5FA', '--fg': '#0D1828', '--mute': '#3D4A60', '--ac': '#2D3A9E', '--ac2': '#E2A23B', '--card': '#E6ECF5', '--line': '#BFCADB',
           '--radius': '2px', '--font': "'Literata', Georgia, serif", '--font-head': "'Familjen Grotesk', 'Literata', sans-serif", '--onac': '#F2F5FA', '--lw': '1px'},
  'fonts': gf('family=Literata:opsz,wght@7..72,400;7..72,600;7..72,700&family=Familjen+Grotesk:wght@500;600;700')},
 {'name': 'Bleiglas – Rubin und Smaragd', 'marke': '',
  'inspiration': 'Mittelalterliches Bleiglas im Kerzendunkel: tiefes Rubinrot und Flaschengrün, von dunklen Bleiruten in Rauten gefasst.',
  'text': 'Für Menschen, die den Raum Kirche lieben und abends lesen: fast schwarzer Weinrot-Grund, Smaragd als Hauptfarbe, Rubin als zweite Farbe, kein Gold und kein Blau (also kein üblicher Nacht-Modus). Übernommen: dicke Konturen (3 px) wie Bleiruten, Spitzbogen-Ecken; eigen: Titel in der kantigen Fraunces, Lesetext in Source Serif 4 für lange Kapitel, Flächen nur als klare Felder ohne Leuchten. Gegenprobe (2. Modell): ersetzt den durchgefallenen Stil „Bleiglas Nachtblau-Gold“ (zu nah am üblichen Dunkel-Bibel-Look); neuer Stil nach Vorschlag der Gegenprobe.',
  'vars': {'--bg': '#1A0E12', '--fg': '#F3ECE6', '--mute': '#C9B9B4', '--ac': '#3FAE84', '--ac2': '#D2445C', '--card': '#2A161C', '--line': '#5A3A40',
           '--radius': '14px 14px 2px 2px', '--font': "'Source Serif 4', Georgia, serif", '--font-head': "'Fraunces', serif", '--onac': '#10090B', '--lw': '3px'},
  'fonts': gf('family=Fraunces:opsz,wght@9..144,600;9..144,800&family=Source+Serif+4:opsz,wght@8..60,400;8..60,600;8..60,700')},
 {'name': 'Siegellack – Klosterkerze', 'marke': '',
  'inspiration': 'Wachs, Ruß und Siegellack einer Klosterschreibstube: Kohlegrau-Braun, ein einziges Siegelrot, Schreibmaschinen-Ziffern wie im Archivbuch.',
  'text': 'Für das Lesen am Abend ohne grelles Licht: dunkler, warmer Kohle-Grund, gebrochenes Weiß als Schrift, Siegelrot nur für Knöpfe, Serie und Markierung – kein Leuchten, keine Verläufe, kein Orange. Übernommen: Siegel und Archiv-Ordnung (Linien statt Karten, kleine Radien 4 px); eigen: Titel in Newsreader, Lesetext in Spectral. Gegenprobe (2. Modell): ersetzt den durchgefallenen Stil „Kerzenlicht“ (KI-typischer Dunkelmodus mit Orange); neuer Stil nach Vorschlag der Gegenprobe.',
  'vars': {'--bg': '#211C1A', '--fg': '#F1E9DF', '--mute': '#C2B6AA', '--ac': '#C4473A', '--ac2': '#D9B26A', '--card': '#2B2522', '--line': '#4A403B',
           '--radius': '4px', '--font': "'Spectral', Georgia, serif", '--font-head': "'Newsreader', serif", '--onac': '#FBF5EE', '--lw': '1px'},
  'fonts': gf('family=Newsreader:opsz,wght@6..72,500;6..72,700&family=Spectral:wght@400;600;700')},
 {'name': 'Gesangbuch', 'marke': '',
  'inspiration': 'Das Gesangbuch in der Kirchenbank: Notenlinien, große Liednummern, schwarzer Satz auf weißem Dünndruckpapier, Violett als liturgische Farbe von Advent und Passion.',
  'text': 'Für alle, die mit Gesangbuch und Liturgie aufgewachsen sind: vertraut, klar und gut zu lesen. Übernommen: feine schwarze Linien wie Notensysteme, große Zahlen wie an der Liedtafel, eckige Kanten (0 px); eigen: Violett und Gold statt Schwarz-Rot, Titel in Old Standard TT (Notendruck des 19. Jahrhunderts), Text in Crimson Pro. Kein Creme, sondern reines Papierweiß. Gegenprobe (2. Modell): bestanden.',
  'vars': {'--bg': '#FFFFFF', '--fg': '#14111A', '--mute': '#4F4859', '--ac': '#5A2A86', '--ac2': '#C9A227', '--card': '#F3EFF8', '--line': '#2A2433',
           '--radius': '0px', '--font': "'Crimson Pro', serif", '--font-head': "'Old Standard TT', serif", '--onac': '#FFFFFF', '--lw': '1px'},
  'fonts': gf('family=Old+Standard+TT:wght@400;700&family=Crimson+Pro:wght@400;600;700;800')},
 {'name': 'Flugblatt', 'marke': '',
  'inspiration': 'Holzschnitt-Flugblätter der Reformationszeit, neu gedruckt als kräftiges Plakat: schwarze Druckerschwärze auf Safrangelb, dazu ein greller Magenta-Stempel.',
  'text': 'Für junge Leser und Gruppen, die es kräftig und direkt mögen: wie ein Plakat, das man von weitem liest. Übernommen: harte schwarze Kanten (3 px), keine Rundungen, schwere Slab-Titel (Alfa Slab One) wie geschnittene Holzlettern; eigen: helles Safrangelb statt altem Papier, Magenta als zweite Druckfarbe für Markierungen und Serie, Text in der klaren Karla. Gegenprobe (2. Modell): bestanden.',
  'vars': {'--bg': '#FFD43B', '--fg': '#121212', '--mute': '#3E3510', '--ac': '#121212', '--ac2': '#E0408F', '--card': '#FFE47F', '--line': '#121212',
           '--radius': '0px', '--font': "'Karla', sans-serif", '--font-head': "'Alfa Slab One', serif", '--onac': '#FFD43B', '--lw': '3px'},
  'fonts': gf('family=Alfa+Slab+One&family=Karla:wght@400;600;700;800')},
]

bild = []
for titel, vs in BILD:
    bild.append({'titel': titel, 'varianten': [{'name': n, 'text': t, 'html': f(), 'marke': m} for n, t, f, m in vs]})

frage = {
 'id': 'bibel-entwuerfe', 'projekt': 'bibel', 'art': 'entscheidung',
 'frage': 'Bibel & Glaube: Welcher Grundstil und welche Variante je Bildschirm?',
 'warum': 'Gebaut wird bis zu deiner Antwort mit dem empfohlenen Stil „Laudes – Morgenlicht“ und den als Empfehlung markierten Varianten; eine andere Wahl lässt sich jetzt noch ohne Mehraufwand umsetzen.',
 'stile': STILE, 'bildschirme': bild,
 'optionen': ['Empfehlungen überall übernehmen', 'Ich wähle anders (im Kommentar, z. B. „Stil 3, Lesen: Variante 4“)', 'Später'],
 'empfehlung': 0, 'prio': 2, 'status': 'offen', 'quelle': 'Apps/BibelGlaube/entwuerfe/frage-entwuerfe.json', 'erstellt': '2026-12-14T15:30:00Z'}

with open(f'{OUT}/frage-entwuerfe.json', 'w', encoding='utf-8') as fh:
    json.dump(frage, fh, ensure_ascii=False, indent=1)

# ---------- Vorschauseite ----------
data = json.dumps(frage, ensure_ascii=False).replace('</', '<\\/')
fonts = '\n'.join(s['fonts'] for s in STILE)
page = '''<!doctype html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Bibel und Glaube Entwürfe</title>
''' + fonts + '''
<style>
:root{--p-bg:#ECEDEF;--p-fg:#16181C;--p-mute:#555B66;--p-line:#C9CCD2;--p-yv:#6B6F78;--p-rec:#0B7A43}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--p-bg:#16181C;--p-fg:#ECEDEF;--p-mute:#A9AFBA;--p-line:#353943;--p-yv:#9AA0AA;--p-rec:#4CC38A}}
:root[data-theme="dark"]{--p-bg:#16181C;--p-fg:#ECEDEF;--p-mute:#A9AFBA;--p-line:#353943;--p-yv:#9AA0AA;--p-rec:#4CC38A}
*{box-sizing:border-box}body{margin:0;background:var(--p-bg);color:var(--p-fg);font:15px/1.45 ui-sans-serif,-apple-system,"Segoe UI",sans-serif}
header{padding:20px 16px 8px;max-width:1320px;margin:0 auto}h1{font-size:22px;margin:0 0 6px}h2{font-size:18px;margin:26px 0 10px}
.marken{font-size:14px;color:var(--p-mute);max-width:820px}
.tag{display:inline-block;font-size:12px;font-weight:700;padding:3px 8px;border-radius:4px;color:#fff;vertical-align:1px}
.tag.yv{background:var(--p-yv)}.tag.rec{background:var(--p-rec)}
.stile{display:flex;flex-wrap:wrap;gap:8px;margin:14px 0 6px}
.stile button{font:inherit;font-weight:600;padding:10px 14px;border-radius:8px;border:2px solid var(--p-line);background:transparent;color:var(--p-fg);cursor:pointer;display:flex;gap:8px;align-items:center;min-height:44px}
.stile button[aria-pressed="true"]{border-color:var(--p-fg)}
.stile i{width:16px;height:16px;border-radius:50%;display:inline-block;border:1px solid var(--p-line)}
#stiltext{font-size:14px;color:var(--p-mute);max-width:900px}#stiltext b{color:var(--p-fg)}
main{max-width:1320px;margin:0 auto;padding:0 16px 40px}
.reihe{display:flex;gap:12px;overflow-x:auto;padding-bottom:10px}
.v{flex:none;width:242px}
.box{box-sizing:content-box;width:234px;height:506px;overflow:hidden;border-radius:18px;border:3px solid var(--p-line);position:relative}
.v.mf .box{border-color:var(--p-yv);border-style:dashed}.v.rec .box{border-color:var(--p-rec);border-width:4px}
.inner{transform:scale(.6);transform-origin:0 0;width:390px;height:844px}
.v h3{font-size:14px;margin:8px 0 2px}.v p{font-size:12.5px;color:var(--p-mute);margin:0}
.m{min-height:22px;margin-bottom:6px}
</style></head><body>
<header><h1>Bibel &amp; Glaube: Grundstil und Variante je Bildschirm</h1>
<p class="marken"><span class="tag yv">So macht es YouVersion</span> = Nachzeichnung des Marktführers nur zum Vergleich (wird nie gebaut). <span class="tag rec">Empfehlung</span> = unser Vorschlag mit eigenständigem Aufbau; damit wird bis zu deiner Wahl gebaut. Oben den Grundstil wählen: alle Bildschirme färben sich um.</p>
<div class="stile" id="stile"></div><p id="stiltext"></p></header>
<main id="wrap"></main>
<script id="daten" type="application/json">''' + data + '''</script>
<script>
const D=JSON.parse(document.getElementById('daten').textContent);
const wrap=document.getElementById('wrap'),sb=document.getElementById('stile'),st=document.getElementById('stiltext');
function setStil(i){const s=D.stile[i];for(const k in s.vars)wrap.style.setProperty(k,s.vars[k]);
 [...sb.children].forEach((b,j)=>b.setAttribute('aria-pressed',j===i));
 st.innerHTML='<b>'+(i+1)+' · '+s.name+(s.marke?' (Empfehlung)':'')+'</b> · Inspiration: '+s.inspiration+'<br>'+s.text;
 try{localStorage.setItem('bibelStil',i)}catch(e){}}
D.stile.forEach((s,i)=>{const b=document.createElement('button');b.type='button';
 b.innerHTML='<i style="background:'+s.vars['--bg']+'"></i><i style="background:'+s.vars['--ac']+'"></i>'+(i+1)+' · '+s.name+(s.marke?' ★':'');
 b.onclick=()=>setStil(i);sb.appendChild(b)});
D.bildschirme.forEach((bs,n)=>{const h=document.createElement('h2');h.textContent=(n+1)+' · '+bs.titel;wrap.appendChild(h);
 const r=document.createElement('div');r.className='reihe';
 bs.varianten.forEach((v,k)=>{const d=document.createElement('div');d.className='v'+(v.marke==='marktfuehrer'?' mf':v.marke==='empfehlung'?' rec':'');
  const tag=v.marke==='marktfuehrer'?'<span class="tag yv">So macht es YouVersion</span>':v.marke==='empfehlung'?'<span class="tag rec">Empfehlung</span>':'';
  d.innerHTML='<div class="m">'+tag+'</div><div class="box"><div class="inner">'+v.html+'</div></div><h3>Variante '+(k+1)+' · '+v.name+'</h3><p>'+v.text+'</p>';
  r.appendChild(d)});wrap.appendChild(r)});
let start=D.stile.findIndex(s=>s.marke==='empfehlung');
try{const q=new URLSearchParams(location.search).get('stil');if(q!==null)start=+q;else{const l=localStorage.getItem('bibelStil');if(l!==null)start=+l}}catch(e){}
setStil(start);
</script></body></html>'''
with open(f'{OUT}/auswahl.html', 'w', encoding='utf-8') as fh:
    fh.write(page)
print('ok')
