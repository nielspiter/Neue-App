# Folenda – Claude-Entwürfe Runde 2 (Design-Standard 23:25). 3 Grundstile x 7 Bildschirme, je 390x844.
# Aufruf: python3 gen.py  -> html/<stil>-<nr>.html ; Rendern: node render.js
import pathlib
OUT = pathlib.Path(__file__).parent / 'html'; OUT.mkdir(exist_ok=True)
AC = '#9A3BD9'
STYLES = {
 'K': dict(name='Klammer', bg='#FFFFFF', surf='#F6F7F9', card='#FFFFFF', tint='#F5ECFD', ink='#16171C', sub='#6B7280', line='#ECEDF0', btn=AC, btnfg='#fff'),
 'S': dict(name='Stapel',  bg='#F3F4F7', surf='#FFFFFF', card='#FFFFFF', tint='#F5ECFD', ink='#121318', sub='#6B7280', line='#E9EAEE', btn='#121318', btnfg='#fff'),
 'Z': dict(name='Zeitband', bg='#FFFFFF', surf='#FAFAFB', card='#FFFFFF', tint='#F7F0FE', ink='#111216', sub='#70737C', line='#EEEFF2', btn=AC, btnfg='#fff'),
}
WARN = '#D92D45'
P = {  # Linien-Symbole 24er Raster
 'lupe':'M10.5 17a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13zM15.5 15.5 21 21','akte':'M3 6.5h6l2 2h10V19H3z','frist':'M4 6h16v14H4zM4 10h16M8 3v5M16 3v5',
 'scan':'M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M7 12h10','notfall':'M5 4h14v17H5zM12 8v6M9 11h6','ich':'M12 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM5 21c1-4 3.5-6 7-6s6 2 7 6',
 'pfeil':'M9 6l6 6-6 6','zur':'M15 6l-6 6 6 6','schloss':'M6 11h12v10H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3','glocke':'M6 17v-6a6 6 0 0 1 12 0v6l1.5 2h-15zM10 21h4',
 'teilen':'M12 3v12M7.5 7.5 12 3l4.5 4.5M5 13v8h14v-8','haken':'M5 12.5l4.5 4.5L19 7','plus':'M12 5v14M5 12h14','x':'M6 6l12 12M18 6 6 18','stift':'M4 20l4-1 11-11-3-3L5 16z',
 'blitz':'M13 3 5 14h6l-1 7 8-11h-6z','person':'M12 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM5 21c1-4 3.5-6 7-6s6 2 7 6','face':'M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M9 10v1M15 10v1M9.5 15c1.5 1 3.5 1 5 0',
 'iphone':'M7 3h10v18H7zM11 18h2','box':'M4 5h16v14H4z'}
def ic(n, s=22, c='currentColor', w=1.8):
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" style="flex:none;fill:none;stroke:{c};stroke-width:{w};stroke-linecap:round;stroke-linejoin:round"><path d="{P[n]}"/></svg>'

def css(s):
    v = STYLES[s]
    return f'''*{{box-sizing:border-box;margin:0;padding:0}}body{{background:#ddd}}
.ph{{width:390px;height:844px;position:relative;overflow:hidden;background:{v['bg']};color:{v['ink']};font-family:Inter,sans-serif;font-size:16px;letter-spacing:-.2px}}
.h1{{font:600 32px 'Inter Display',Inter;letter-spacing:-1px}} .h2{{font:600 19px 'Inter Display',Inter;letter-spacing:-.4px}} .sub{{color:{v['sub']};font-size:14px}} .ac{{color:{AC}}}
.num{{font-family:'Inter Display';font-feature-settings:'tnum';letter-spacing:-1.5px}}
.q{{display:inline-block;position:relative;padding:5px 10px 5px 12px;font-size:14px;line-height:1.35;color:{v['ink']}}}
.q:before{{content:'';position:absolute;left:0;top:0;bottom:0;width:7px;border:2px solid {AC};border-right:none;border-radius:4px 0 0 4px}}
.q:after{{content:'';position:absolute;right:0;top:0;bottom:0;width:7px;border:2px solid {AC};border-left:none;border-radius:0 4px 4px 0;opacity:.35}}
.row{{display:flex;align-items:center;gap:12px}} .sp{{flex:1}}
.btn{{height:54px;border-radius:27px;background:{v['btn']};color:{v['btnfg']};display:flex;align-items:center;justify-content:center;gap:8px;font-weight:600;font-size:17px}}
.chip{{white-space:nowrap;display:inline-flex;align-items:center;gap:5px;height:26px;padding:0 10px;border-radius:13px;font-size:13px;font-weight:500}}
.surf{{background:{v['surf']};border-radius:20px}} .card{{background:{v['card']};border-radius:20px;border:1px solid {v['line']};box-shadow:0 4px 16px rgba(17,18,24,.05)}}
.tint{{background:{v['tint']};border-radius:20px}} .hl{{border-top:1px solid {v['line']}}}
.pg{{background:#fff;border-radius:6px;box-shadow:0 1px 2px rgba(0,0,0,.08),0 6px 18px rgba(17,18,24,.08);position:relative;overflow:hidden}}
.pg i{{display:block;height:3px;border-radius:2px;background:#D9DBE1;margin:0 0 4px}}
.tab{{position:absolute;left:0;right:0;bottom:0;height:92px;display:flex;justify-content:space-around;align-items:flex-start;padding-top:12px;font-size:11px;font-weight:500;color:{v['sub']}}}
.tab>div{{display:flex;flex-direction:column;align-items:center;gap:4px;width:64px}} .tab .on{{color:{AC}}}'''

def page(s, body):
    return f'<!doctype html><html><head><meta charset="utf-8"><style>{css(s)}</style></head><body><div class="ph">{body}</div></body></html>'

def paper(w, h, lines=9, mark=4, title=True, seed=0):
    """Mini-Dokument: graue Zeilen, Zeile `mark` in der Textstellen-Klammer."""
    pad = max(5, w//11); out = []
    if title: out.append(f'<i style="width:{int((w-2*pad)*.55)}px;height:{max(3,h//45)+1}px;background:#9EA2AC;margin-bottom:{max(5,h//22)}px"></i>')
    for k in range(lines):
        lw = (w-2*pad) * (0.92 - ((k*37+seed*13) % 30)/100)
        if k == mark:
            out.append(f'<i style="width:{lw:.0f}px;background:{AC};opacity:.85;box-shadow:-{pad//2+1}px 0 0 -1px #fff,-{pad//2+3}px 0 0 0 {AC}"></i>')
        else: out.append(f'<i style="width:{lw:.0f}px"></i>')
    return f'<div class="pg" style="width:{w}px;height:{h}px;padding:{pad}px">{"".join(out)}</div>'

def tabbar(s, on):
    v = STYLES[s]; items = [('akte','Akte'),('frist','Fristen'),('scan','Scannen'),('notfall','Notfall'),('ich','Ich')]
    cells = []
    for k, t in items:
        if k == 'scan':
            if s == 'Z':
                cells.append(f'<div style="width:auto"><div style="height:44px;padding:0 18px;border-radius:22px;background:{AC};color:#fff;flex-direction:row;display:flex;align-items:center;gap:6px;font-size:15px;font-weight:600">{ic("scan",20,"#fff")}Scannen</div></div>')
            else:
                bg = AC if s == 'K' else '#121318'
                cells.append(f'<div><div style="width:52px;height:52px;border-radius:26px;background:{bg};display:flex;align-items:center;justify-content:center;margin-top:-6px;box-shadow:0 6px 16px rgba(154,59,217,.25)">{ic("scan",24,"#fff")}</div></div>')
        else:
            cells.append(f'<div class="{"on" if k==on else ""}">{ic(k,24)}<span>{t}</span></div>')
    if s == 'S':  # schwebende Kapsel
        return f'<div class="tab" style="left:14px;right:14px;bottom:22px;height:70px;border-radius:35px;background:#fff;box-shadow:0 8px 28px rgba(17,18,24,.10);align-items:center;padding:0 6px">{"".join(cells)}</div>'
    return f'<div class="tab" style="background:{v["bg"]};border-top:1px solid {v["line"]}">{"".join(cells)}</div>'

def head(title, right='', sub=''):
    return f'<div style="padding:58px 20px 0"><div class="row"><div class="h1">{title}</div><div class="sp"></div>{right}</div>{f"<div class=sub style=margin-top:4px>{sub}</div>" if sub else ""}</div>'

def search(s):
    v = STYLES[s]
    return f'<div class="row" style="margin:16px 20px 0;height:44px;border-radius:22px;background:{v["surf"] if s!="S" else "#fff"};padding:0 14px;color:{v["sub"]};font-size:15px;{"border:1px solid "+v["line"] if s=="Z" else ""}">{ic("lupe",19)}In 12 Dokumenten suchen</div>'

def mark(s=20):  # Folenda-Klammer-Marke
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" style="fill:none;stroke:{AC};stroke-width:2.4;stroke-linecap:round;stroke-linejoin:round"><path d="M9 4H5v16h4M15 4h4v16h-4"/></svg>'

def toggle(on=True):
    return f'<div style="width:50px;height:30px;border-radius:15px;background:{AC if on else "#E3E4E8"};position:relative"><div style="position:absolute;top:2px;{"right" if on else "left"}:2px;width:26px;height:26px;border-radius:13px;background:#fff;box-shadow:0 1px 3px rgba(0,0,0,.2)"></div></div>'

def check(on=False):
    return (f'<div style="width:24px;height:24px;border-radius:7px;background:{AC};display:flex;align-items:center;justify-content:center">{ic("haken",16,"#fff",2.4)}</div>' if on
            else '<div style="width:24px;height:24px;border-radius:7px;border:1.6px solid #C9CBD2"></div>')

def ftype(label, date, cert, s, sure=True):
    v = STYLES[s]
    if date is None:
        val = f'<span style="color:{WARN};font-weight:600">Bitte eintragen</span>'; cert = 'nicht erkannt'
    else:
        val = f'<span style="font-weight:600">{date}</span>'
    c = f'<span class="chip" style="background:{v["surf"] if s!="S" else "#F3F4F7"};color:{v["sub"]};height:22px;font-size:12px">{cert}</span>' if cert else ''
    return f'<div class="row" style="height:50px"><div style="width:122px;color:{v["sub"]};font-size:15px">{label}</div>{val}<div class="sp"></div>{c}</div>'

# ---------- 1 Akte ----------
def akte(s):
    v = STYLES[s]
    if s == 'K':
        hero = f'''<div class="tint" style="margin:18px 20px 0;padding:18px 18px 18px 20px;display:flex;gap:14px">
<div style="flex:1"><div class="sub" style="color:{AC};font-weight:600">Nächste Frist · noch 3 Tage</div>
<div class="num" style="font:300 64px/66px 'Inter Display';color:{v['ink']};margin-top:6px">18. Dez.</div>
<div style="font-weight:600;margin:6px 0 8px">Glasfaservertrag kündigen</div><div class="q" style="background:#fff;border-radius:4px">„Kündigung bis 18.12.2026“</div></div>
<div style="padding-top:4px">{paper(78,104,8,4)}</div></div>'''
        folders = ''.join(f'''<div class="surf" style="width:150px;flex:none;padding:14px;height:150px;position:relative">
<div style="position:absolute;right:14px;top:14px;transform:rotate(4deg)">{paper(46,60,5,9,seed=i)}</div><div style="position:absolute;right:24px;top:18px;transform:rotate(-3deg)">{paper(46,60,5,2 if i==0 else 9,seed=i+3)}</div>
<div style="position:absolute;left:14px;bottom:14px"><div style="font-weight:600">{n}</div><div class="sub">{c} Dokumente</div></div></div>''' for i,(n,c) in enumerate([('Wohnen',3),('Versicherung',2),('Ausweise',2)]))
        body = head('Akte', mark(24)) + search(s) + hero + f'''<div class="row" style="margin:26px 20px 12px"><div class="h2">Mappen</div><div class="sp"></div><span class="ac" style="font-size:15px">Alle 7</span></div>
<div style="display:flex;gap:10px;padding:0 20px;overflow:hidden">{folders}</div>
<div class="h2" style="margin:24px 20px 6px">Zuletzt abgelegt</div>
<div class="row" style="margin:0 20px;height:64px">{paper(36,48,4,9)}<div><div style="font-weight:600">Glasfaservertrag</div><div class="sub">Wohnen · heute</div></div></div>'''
    elif s == 'S':
        tiles = ''.join(f'''<div class="card" style="padding:14px;height:146px;position:relative;box-shadow:0 2px 10px rgba(17,18,24,.04)">
<div style="position:absolute;left:22px;top:12px;transform:rotate(-5deg)">{paper(52,68,5,9,seed=i+2)}</div><div style="position:absolute;left:42px;top:16px;transform:rotate(3deg)">{paper(52,68,5,2 if i==0 else 9,seed=i)}</div>
<div style="position:absolute;left:14px;right:14px;bottom:12px" class="row"><div style="font-weight:600">{n}</div><div class="sp"></div><div class="num sub" style="font-size:15px">{c}</div></div></div>''' for i,(n,c) in enumerate([('Wohnen',3),('Versicherung',2),('Ausweise',2),('Gesundheit',2)]))
        body = f'''<div style="padding:58px 20px 0" class="row"><div><div class="sub">Familie Faber</div><div class="h1" style="margin-top:2px">Ihre Akte</div></div><div class="sp"></div>
<div style="width:40px;height:40px;border-radius:20px;background:#fff;display:flex;align-items:center;justify-content:center">{ic("lupe",20)}</div></div>
<div class="card" style="margin:18px 20px 0;padding:18px;display:flex;align-items:center;gap:16px">
<div><div class="num" style="font:300 72px/70px 'Inter Display';color:{AC}">3</div><div style="font-weight:600;margin-top:2px">Tage</div></div>
<div style="flex:1;border-left:1px solid {v['line']};padding-left:16px"><div style="font-weight:600">Glasfaser kündigen</div><div class="sub" style="margin:2px 0 8px">bis Fr., 18. Dezember</div><div class="q" style="font-size:13px">„Kündigung bis 18.12.2026“</div></div></div>
<div class="row" style="margin:24px 20px 12px"><div class="h2">Mappen</div><div class="sp"></div><span class="sub">7 · 12 Dokumente</span></div>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:0 20px">{tiles}</div>'''
    else:
        months = [('Dez',[18],True),('Jan',[31],False),('Feb',[],False),('Mär',[],False),('Apr',[3],False)]
        band = ''.join(f'''<div style="flex:1;position:relative;height:60px;border-left:1px solid {v['line']};padding:6px 0 0 8px"><div class="sub" style="font-size:12px;font-weight:600;{f'color:{AC}' if cur else ''}">{m}</div>
{''.join(f'<div style="position:absolute;left:{8+d*1.6:.0f}px;bottom:10px;width:10px;height:10px;border-radius:5px;background:{AC if cur else v["ink"]}"></div>' for d in ds)}</div>''' for m,ds,cur in months)
        body = head('Akte', f'<span class="sub">12 Dokumente</span>') + f'''
<div style="display:flex;margin:18px 20px 0;border-bottom:1px solid {v['line']}">{band}</div>
<div class="row" style="margin:26px 20px 0;gap:20px">
<div style="width:132px;height:132px;border-radius:66px;flex:none;background:conic-gradient({AC} 0 10%,{v['line']} 10% 100%);display:flex;align-items:center;justify-content:center">
<div style="width:124px;height:124px;border-radius:62px;background:#fff;display:flex;flex-direction:column;align-items:center;justify-content:center"><div class="num" style="font:300 54px/52px 'Inter Display'">3</div><div class="sub">Tage</div></div></div>
<div><div class="sub">Freitag, 18. Dezember</div><div style="font-weight:600;font-size:18px;margin:4px 0 10px">Glasfaservertrag kündigen</div><div class="q">„Kündigung bis 18.12.2026“</div></div></div>
<div class="h2" style="margin:30px 20px 4px">Mappen</div>
{''.join(f'<div class="row hl" style="margin:0 20px;height:58px">{paper(28,36,3,9,False,i)}<div style="font-weight:500">{n}</div><div class="sp"></div><span class="sub num" style="font-size:15px">{c}</span>{ic("pfeil",18,v["sub"])}</div>' for i,(n,c) in enumerate([('Wohnen',3),('Versicherung',2),('Ausweise',2),('Gesundheit',2)]))}'''
    return body + tabbar(s, 'akte')

# ---------- 2 Scannen (modal, ohne Menüleiste) ----------
def scannen(s):
    v = STYLES[s]; dark = s == 'Z'
    vf_bg = '#1B1C21' if dark else ('#E9EAEE' if s == 'K' else '#DADCE2')
    fg = '#fff' if dark else v['ink']
    corners = ''.join(f'<div style="position:absolute;{a}:-6px;{b}:-6px;width:26px;height:26px;border:3px solid {AC};border-{c}:none;border-{d}:none;border-radius:{r}"></div>'
                      for a,b,c,d,r in [('top','left','right','bottom','6px 0 0 0'),('top','right','left','bottom','0 6px 0 0'),('bottom','left','right','top','0 0 0 6px'),('bottom','right','left','top','0 0 6px 0')])
    doc = f'<div style="position:relative;transform:rotate(-2deg)">{paper(232,310,16,7,seed=2)}{corners}</div>'
    strip = ''.join(f'<div style="position:relative">{paper(40,54,4,9,seed=i)}<div style="position:absolute;right:-5px;top:-5px;width:18px;height:18px;border-radius:9px;background:{AC};color:#fff;font-size:11px;font-weight:700;display:flex;align-items:center;justify-content:center">{i+1}</div></div>' for i in range(1))
    top = f'<div class="row" style="padding:56px 20px 0;color:{fg}"><span style="font-size:16px">Abbrechen</span><div class="sp"></div><span class="row" style="gap:5px;font-size:15px">{ic("blitz",18,fg)}Auto</span></div>'
    if s == 'K':
        body = f'''{top}<div style="margin:14px 20px 0"><div class="sub">Glasfaservertrag</div><div class="row" style="gap:10px;align-items:baseline"><div class="num" style="font:300 56px/60px 'Inter Display'">Seite 2</div><span class="sub">von ?</span></div></div>
<div style="margin:12px 20px 0;height:410px;border-radius:24px;background:{vf_bg};display:flex;align-items:center;justify-content:center">{doc}</div>
<div class="row" style="margin:12px 20px 0;color:{AC};font-size:14px;font-weight:500;justify-content:center">{ic("haken",18,AC,2.2)}Alle vier Kanten erkannt – halten Sie still</div>
<div class="row" style="position:absolute;left:20px;right:20px;bottom:40px">{strip}<div class="sp"></div>
<div style="width:78px;height:78px;border-radius:39px;border:3px solid {AC};display:flex;align-items:center;justify-content:center"><div style="width:64px;height:64px;border-radius:32px;background:{AC}"></div></div><div class="sp"></div>
<div style="width:56px;text-align:right;font-weight:600;color:{AC}">Fertig</div></div>'''
    elif s == 'S':
        body = f'''<div style="position:absolute;inset:0;background:{vf_bg}"></div><div style="position:relative">{top}
<div style="display:flex;justify-content:center;margin-top:60px">{doc}</div></div>
<div style="position:absolute;left:0;right:0;bottom:0;height:250px;background:#fff;border-radius:28px 28px 0 0;padding:20px">
<div class="row"><div><div class="num" style="font:300 44px/46px 'Inter Display'">2 Seiten</div><div class="sub">Glasfaservertrag · Seite 2 wird erkannt</div></div></div>
<div class="row" style="margin:16px 0 0;gap:10px">{paper(40,54,4,9)}{paper(40,54,4,4,seed=2)}<div style="width:40px;height:54px;border-radius:6px;border:1.6px dashed #C9CBD2;display:flex;align-items:center;justify-content:center">{ic("plus",18,"#A0A3AB")}</div><div class="sp"></div>
<div style="width:72px;height:72px;border-radius:36px;background:#121318;display:flex;align-items:center;justify-content:center"><div style="width:60px;height:60px;border-radius:30px;border:2.5px solid #fff"></div></div></div>
<div class="btn" style="margin-top:16px;background:#F3F4F7;color:#121318">Fertig mit 2 Seiten</div></div>'''
    else:
        body = f'''<div style="position:absolute;inset:0;background:{vf_bg}"></div><div style="position:relative">{top}
<div style="display:flex;justify-content:center;margin-top:34px">{doc}</div>
<div style="text-align:center;margin-top:26px;color:#fff"><div class="num" style="font:300 48px/50px 'Inter Display'">2</div><div style="color:#A9ACB5;font-size:14px">Seiten aufgenommen · alles bleibt auf dem iPhone</div></div></div>
<div class="row" style="position:absolute;left:24px;right:24px;bottom:42px">{paper(40,54,4,9)}<div class="sp"></div>
<div style="width:76px;height:76px;border-radius:38px;background:#fff;display:flex;align-items:center;justify-content:center"><div style="width:62px;height:62px;border-radius:31px;border:2.5px solid #1B1C21"></div></div><div class="sp"></div>
<div style="height:40px;padding:0 16px;border-radius:20px;background:{AC};color:#fff;display:flex;align-items:center;font-weight:600">Fertig</div></div>'''
    return body

# ---------- 3 Ablegen (Fristarten getrennt) ----------
def ablegen(s):
    v = STYLES[s]
    rows = (ftype('Kündigung bis', '18.12.2026', 'sicher erkannt', s) + f'<div class="hl"></div>' +
            ftype('Vertragsende', '31.01.2027', 'sicher erkannt', s) + f'<div class="hl"></div>' +
            ftype('Verlängerung', None, '', s) + f'<div class="hl"></div>' +
            f'<div class="row" style="height:50px"><div style="width:122px;color:{v["sub"]};font-size:15px">Erinnerung</div><span style="font-weight:600">16.12., 9:00</span><div class="sp"></div><span class="ac" style="font-size:14px">von Ihnen</span></div>')
    excerpt = f'''<div style="font-size:13px;color:{v['sub']}">Seite 2 von 2 · Elbufer Netz</div>
<div style="font-size:15px;line-height:1.5;margin-top:8px;color:#4B4F58">Vertragsbeginn: 01.02.2025<br>Vertragsende: 31.01.2027</div>
<div class="q" style="font-size:16px;font-weight:600;margin:4px 0;padding:6px 14px">Kündigung bis 18.12.2026</div>
<div style="font-size:15px;line-height:1.5;color:#4B4F58">Maßgeblich ist der Eingang der Kündigung.</div>'''
    top = f'<div class="row" style="padding:56px 20px 0"><span class="ac row" style="gap:2px">{ic("zur",20,AC)}Kamera</span><div class="sp"></div><span class="sub">2 Seiten</span></div>'
    if s == 'K':
        body = top + f'''<div class="h1" style="margin:14px 20px 0">Stimmt das so?</div><div class="sub" style="margin:4px 20px 0">Folenda hat diese Stelle gefunden.</div>
<div class="tint" style="margin:16px 20px 0;padding:16px 18px">{excerpt}</div>
<div style="margin:14px 20px 0" class="surf"><div style="padding:0 16px">{rows}</div></div>
<div class="row sub" style="margin:14px 22px 0">Ablage: <b style="color:{v['ink']};font-weight:600">Wohnen · Lea Faber</b><div class="sp"></div><span class="ac">Ändern</span></div>
<div class="btn" style="position:absolute;left:20px;right:20px;bottom:40px">In „Wohnen“ ablegen</div>'''
    elif s == 'S':
        body = top + f'''<div class="row" style="margin:14px 20px 0;gap:14px">{paper(64,86,7,5)}<div><div class="h1" style="font-size:26px">Glasfaservertrag</div><div class="sub" style="margin-top:2px">Wohnen · Lea Faber · <span class="ac">ändern</span></div></div></div>
<div class="card" style="margin:16px 20px 0;padding:16px 18px">{excerpt}</div>
<div class="h2" style="margin:20px 20px 4px">Erkannte Daten</div><div class="card" style="margin:0 20px;padding:0 16px">{rows}</div>
<div class="btn" style="position:absolute;left:20px;right:20px;bottom:40px">Ablegen</div>'''
    else:
        body = top + f'''<div style="margin:14px 20px 0"><div class="sub">Glasfaservertrag · Wohnen · Lea</div>
<div class="num" style="font:300 58px/62px 'Inter Display';margin-top:6px">18.12.2026</div><div style="font-weight:600;color:{AC}">letzter Tag zum Kündigen</div></div>
<div style="margin:18px 20px 0;padding:14px 0;border-top:1px solid {v['line']};border-bottom:1px solid {v['line']}">{excerpt}</div>
<div style="margin:6px 20px 0">{rows}</div>
<div class="btn" style="position:absolute;left:20px;right:20px;bottom:40px">Bestätigen und ablegen</div>'''
    return body

# ---------- 4 Dokument ----------
def dokument(s):
    v = STYLES[s]
    big = f'''<div class="pg" style="width:{'300' if s!='S' else '268'}px;height:{'330' if s!='S' else '300'}px;padding:22px 22px">
<div style="font-size:10px;color:#9EA2AC;display:flex;justify-content:space-between"><span>Elbufer Netz</span><span>Seite 2 von 2</span></div>
<div style="font:600 15px Inter;margin:14px 0 10px">Vertragslaufzeit</div>
<div style="font-size:11px;line-height:1.7;color:#4B4F58">Vertragsbeginn: 01.02.2025<br>Vertragsende: 31.01.2027</div>
<div class="q" style="font-size:12px;font-weight:600;margin:6px 0;background:{v['tint']}">Kündigung bis 18.12.2026</div>
<div style="font-size:11px;line-height:1.7;color:#4B4F58">Maßgeblich ist der Eingang der Kündigung.<br>Bitte geben Sie bei Rückfragen Ihre Vertragsnummer an.</div>
<div style="margin-top:14px">{''.join(f'<i style="width:{w}%"></i>' for w in (92,84,88,60))}</div></div>'''
    top = f'<div class="row" style="padding:56px 20px 0"><span class="ac row" style="gap:2px">{ic("zur",20,AC)}Wohnen</span><div class="sp"></div>{ic("teilen",22,AC)}</div>'
    title = f'<div style="margin:12px 20px 0"><div class="h1" style="font-size:28px">Glasfaservertrag</div><div class="sub" style="margin-top:2px">Elbufer Netz · 2 Seiten · Lea Faber</div></div>'
    if s == 'K':
        body = top + title + f'''<div class="surf" style="margin:16px 20px 0;height:370px;display:flex;align-items:center;justify-content:center;position:relative">{big}
<div class="chip" style="position:absolute;bottom:12px;background:#fff;color:{v['sub']}">2 / 2</div></div>
<div class="row" style="margin:16px 20px 0;gap:16px"><div class="num" style="font:300 46px/46px 'Inter Display';color:{AC}">18.12.</div><div><div style="font-weight:600">Kündigung bis</div><div class="sub">Erinnerung 16.12., 9:00</div></div><div class="sp"></div>{ic("pfeil",20,v['sub'])}</div>'''
    elif s == 'S':
        body = top + title + f'''<div style="margin:18px 0 0;display:flex;gap:14px;padding-left:61px;align-items:center">{big}<div style="opacity:.6">{paper(120,300,14,20)}</div></div>
<div class="card" style="margin:18px 20px 0;padding:14px 16px" class="row"><div class="row"><div><div class="sub">Kündigung bis</div><div class="num" style="font:400 30px 'Inter Display'">18. Dezember</div></div><div class="sp"></div><div class="chip" style="background:{v['tint']};color:{AC}">noch 3 Tage</div></div></div>'''
    else:
        body = top + title + f'''<div class="row" style="margin:14px 20px 0;gap:8px"><span class="chip" style="background:{v['ink']};color:#fff">Seite</span><span class="chip" style="color:{v['sub']};border:1px solid {v['line']}">Text</span></div>
<div style="margin:14px 0 0;display:flex;justify-content:center">{big}</div>
<div class="row" style="margin:18px 20px 0;padding:14px 0;border-top:1px solid {v['line']}"><div style="width:4px;height:44px;background:{AC};border-radius:2px"></div><div><div style="font-weight:600">Kündigung bis 18.12.2026</div><div class="sub">aus Seite 2 · Erinnerung 16.12., 9:00</div></div></div>'''
    return body + tabbar(s, 'akte')

# ---------- 5 Fristen ----------
FR = [('31','Jan.','2027','Reisepass · Martin','Ablauf','„Gültig bis 31.01.2027“'),('31','Jan.','2027','Glasfaservertrag','Vertragsende','„Vertragsende: 31.01.2027“'),('03','Apr.','2027','Waschmaschine','Garantie','„Garantie bis 03.04.2027“')]
def fristen(s):
    v = STYLES[s]
    def item(d,m,y,t,k,q,line=True):
        return f'''<div class="row" style="align-items:flex-start;padding:14px 0;{'border-top:1px solid '+v['line'] if line else ''}"><div style="width:52px;text-align:center"><div class="num" style="font:300 30px/30px 'Inter Display'">{d}</div><div class="sub" style="font-size:13px">{m}</div></div>
<div style="flex:1"><div class="row" style="gap:8px"><span style="font-weight:600">{t}</span></div><div class="sub" style="font-size:13px;margin:2px 0 6px">{k}</div><div class="q" style="font-size:13px">{q}</div></div></div>'''
    filt = ''.join(f'<span class="chip" style="{"background:"+v["ink"]+";color:#fff" if i==0 else "color:"+v["sub"]+";border:1px solid "+v["line"]}">{t}</span>' for i,t in enumerate(['Alle','Kündigung','Ablauf','Garantie']))
    if s == 'K':
        body = head('Fristen', f'<span class="ac" style="font-size:15px">Erledigte</span>') + f'''
<div class="tint" style="margin:16px 20px 0;padding:18px 20px"><div class="row"><span class="chip" style="background:#fff;color:{WARN}">noch 3 Tage</span><div class="sp"></div><span class="sub">Kündigung</span></div>
<div class="num" style="font:300 60px/64px 'Inter Display';margin-top:8px">18. Dez.</div><div style="font-weight:600;margin:2px 0 10px">Glasfaservertrag · Lea</div>
<div class="q" style="background:#fff">„Kündigung bis 18.12.2026“</div>
<div class="row" style="margin-top:14px;gap:10px"><div class="btn" style="height:44px;flex:1;font-size:15px">Kündigung vorbereiten</div><div class="btn" style="height:44px;width:120px;font-size:15px;background:#fff;color:{AC}">Erledigt</div></div></div>
<div class="row" style="margin:20px 20px 4px;gap:6px">{filt}</div>
<div style="margin:0 20px">{''.join(item(*f, line=i>0) for i,f in enumerate(FR))}</div>'''
    elif s == 'S':
        cards = ''.join(f'<div class="card" style="padding:4px 16px;margin-top:10px">{item(*f, line=False)}</div>' for f in FR)
        body = f'''<div style="padding:58px 20px 0"><div class="sub">Familie Faber</div><div class="h1">Fristen</div></div>
<div class="card" style="margin:16px 20px 0;padding:18px"><div class="row" style="align-items:flex-end"><div class="num" style="font:300 72px/68px 'Inter Display';color:{AC}">3</div><div style="padding-bottom:6px"><div style="font-weight:600">Tage</div><div class="sub">bis 18. Dezember</div></div></div>
<div style="font-weight:600;margin:12px 0 8px">Glasfaservertrag kündigen</div><div class="q">„Kündigung bis 18.12.2026“</div></div>
<div class="row" style="margin:22px 20px 0"><div class="h2">Danach</div><div class="sp"></div><span class="sub">3 weitere</span></div><div style="margin:0 20px">{cards}</div>'''
    else:
        tl = ''.join(f'''<div style="position:relative;padding:0 0 18px 30px"><div style="position:absolute;left:4px;top:8px;width:11px;height:11px;border-radius:6px;background:{AC if i==0 else '#fff'};border:2px solid {AC if i==0 else v['ink']}"></div>
<div class="row" style="gap:10px;align-items:baseline"><span class="num" style="font:{'300 44px' if i==0 else '400 20px'} 'Inter Display'">{d}. {m}</span><span class="sub">{k}</span></div>
<div style="font-weight:600;margin:2px 0 6px">{t}</div><div class="q" style="font-size:13px">{q}</div></div>''' for i,(d,m,y,t,k,q) in enumerate([('18','Dez.','2026','Glasfaservertrag · Lea','Kündigung · noch 3 Tage','„Kündigung bis 18.12.2026“')]+FR))
        body = head('Fristen', f'<span class="sub">4 offen</span>') + f'''<div class="row" style="margin:14px 20px 0;gap:6px">{filt}</div>
<div style="margin:22px 20px 0;position:relative"><div style="position:absolute;left:9px;top:10px;bottom:30px;width:1.5px;background:{v['line']}"></div>{tl}</div>'''
    return body + tabbar(s, 'frist')

# ---------- 6 Notfallmappe (ohne Vorauswahl) ----------
def notfall(s):
    v = STYLES[s]
    fl = [('Gesundheit','Medikamentenplan, Vorsorgevollmacht'),('Versicherung','Haftpflicht, Auslandskranken'),('Ausweise','Reisepass, Personalausweis'),('Wohnen','Mietvertrag, Glasfaser')]
    rows = ''.join(f'<div class="row" style="height:62px;{"border-top:1px solid "+v["line"] if i else ""}">{check(False)}<div style="flex:1"><div style="font-weight:600">{n}</div><div class="sub" style="font-size:13px">{d}</div></div><span class="sub num">2</span></div>' for i,(n,d) in enumerate(fl))
    who = ''.join(f'<span class="chip" style="height:36px;padding:0 14px;font-size:15px;{"border:1px solid "+v["line"]};background:#fff">{p}</span>' for p in ['Für Lea','Für Martin','Für beide'])
    cover = f'''<div class="pg" style="width:96px;height:128px;padding:10px"><div style="font:600 9px Inter">Notfallmappe</div><div style="font-size:7px;color:#9EA2AC;margin:2px 0 8px">Inhalt</div>
<div style="height:62px;border:1.2px dashed #D0D2D8;border-radius:4px;display:flex;align-items:center;justify-content:center;font-size:7px;color:#9EA2AC;text-align:center">noch leer</div></div>'''
    disabled = f'<div class="btn" style="position:absolute;left:20px;right:20px;bottom:112px;background:#ECEDF0;color:#9A9DA6">Mappen auswählen</div>' if s != 'S' else f'<div class="btn" style="position:absolute;left:20px;right:20px;bottom:110px;background:#E4E5EA;color:#9A9DA6">Mappen auswählen</div>'
    if s == 'K':
        body = head('Notfall', '', 'Eine PDF für Angehörige – Sie wählen jede Mappe selbst.') + f'''
<div class="tint row" style="margin:16px 20px 0;padding:16px;gap:16px">{cover}<div><div class="num" style="font:300 52px/52px 'Inter Display'">0</div><div style="font-weight:600">Mappen gewählt</div><div class="sub" style="font-size:13px;margin-top:4px">Nichts ist vorausgewählt.</div></div></div>
<div class="h2" style="margin:20px 20px 6px">Was soll hinein?</div><div class="surf" style="margin:0 20px;padding:0 16px">{rows}</div>{disabled}'''
    elif s == 'S':
        body = f'''<div style="padding:58px 20px 0"><div class="h1">Notfallmappe</div><div class="sub" style="margin-top:4px">Schritt 1 von 2 · Für wen ist die Mappe?</div></div>
<div class="row" style="margin:16px 20px 0;gap:8px">{who}</div>
<div class="row" style="margin:18px 20px 0;gap:14px;align-items:flex-end"><div style="transform:rotate(-3deg)">{cover}</div><div class="sub" style="font-size:13px;padding-bottom:6px">Vorschau der PDF.<br>Gesundheitsdaten nur,<br>wenn Sie sie auswählen.</div></div>
<div class="card" style="margin:18px 20px 0;padding:0 16px">{rows}</div>{disabled}'''
    else:
        body = head('Notfallmappe', '<span class="sub">PDF</span>') + f'''<div class="sub" style="margin:6px 20px 0">1 · Für wen</div><div class="row" style="margin:8px 20px 0;gap:8px">{who}</div>
<div class="sub" style="margin:22px 20px 0">2 · Welche Mappen</div><div style="margin:4px 20px 0">{rows}</div>
<div class="row" style="margin:16px 20px 0;gap:10px;color:{v['sub']};font-size:13px">{ic("schloss",18,v['sub'])}Die PDF entsteht auf dem iPhone. Sie entscheiden, wem Sie sie geben.</div>{disabled}'''
    return body + tabbar(s, 'notfall')

# ---------- 7 Ich ----------
def ich(s):
    v = STYLES[s]
    set_rows = [('Mit Face ID sperren', toggle(True)), ('Sprache', f'<span class="sub">Deutsch</span>{ic("pfeil",18,v["sub"])}'), ('Datenschutz', ic("pfeil",18,v["sub"]))]
    sr = ''.join(f'<div class="row" style="height:54px;{"border-top:1px solid "+v["line"] if i else ""}"><span>{a}</span><div class="sp"></div>{b}</div>' for i,(a,b) in enumerate(set_rows))
    ppl = ''.join(f'<div class="row" style="height:54px;{"border-top:1px solid "+v["line"] if i else ""}"><div style="width:34px;height:34px;border-radius:17px;background:{v["tint"]};color:{AC};display:flex;align-items:center;justify-content:center;font-weight:600">{n[0]}</div><span style="font-weight:500">{n}</span><div class="sp"></div><span class="sub">{c} Dokumente</span></div>' for i,(n,c) in enumerate([('Lea Faber',8),('Martin Faber',4)]))
    plan = f'<div class="row"><div><div style="font-weight:600">Folenda Voll</div><div class="sub" style="font-size:13px">Unbegrenzt ablegen · 9,99 € im Jahr</div></div><div class="sp"></div><span class="ac" style="font-weight:600">Ansehen</span></div>'
    if s == 'K':
        body = head('Ich', mark(24)) + f'''<div class="tint" style="margin:16px 20px 0;padding:18px 20px"><div class="row" style="align-items:flex-end;gap:8px"><div class="num" style="font:300 60px/58px 'Inter Display'">12</div><div class="sub" style="padding-bottom:6px">von 15 kostenlosen Dokumenten</div></div>
<div style="height:6px;border-radius:3px;background:#fff;margin:14px 0 12px"><div style="width:80%;height:6px;border-radius:3px;background:{AC}"></div></div>{plan}</div>
<div class="h2" style="margin:22px 20px 4px">Haushalt</div><div class="surf" style="margin:0 20px;padding:0 16px">{ppl}</div>
<div class="h2" style="margin:22px 20px 4px">Einstellungen</div><div class="surf" style="margin:0 20px;padding:0 16px">{sr}</div>'''
    elif s == 'S':
        body = f'''<div style="padding:58px 20px 0" class="row"><div class="h1">Ich</div></div>
<div class="card" style="margin:16px 20px 0;padding:18px;display:flex;gap:16px;align-items:center"><div style="width:56px;height:56px;border-radius:18px;background:{v['tint']};display:flex;align-items:center;justify-content:center">{ic("iphone",28,AC)}</div>
<div><div style="font-weight:600">Alles bleibt auf diesem iPhone</div><div class="sub" style="font-size:13px;margin-top:2px">Kein Konto. Texterkennung auf dem Gerät.</div></div></div>
<div class="card" style="margin:12px 20px 0;padding:0 16px">{ppl}</div><div class="card" style="margin:12px 20px 0;padding:0 16px">{sr}</div>
<div class="card" style="margin:12px 20px 0;padding:16px">{plan}</div>'''
    else:
        body = head('Ich', '') + f'''<div class="row" style="margin:18px 20px 0;gap:18px"><div style="width:96px;height:96px;border-radius:48px;background:conic-gradient({AC} 0 80%,{v['line']} 80% 100%);display:flex;align-items:center;justify-content:center"><div style="width:88px;height:88px;border-radius:44px;background:#fff;display:flex;align-items:center;justify-content:center" class="num"><span style="font:300 34px 'Inter Display'">12</span></div></div>
<div><div style="font-weight:600">12 von 15 Dokumenten</div><div class="sub" style="font-size:13px;margin:2px 0 6px">kostenlos abgelegt</div><span class="ac" style="font-weight:600;font-size:15px">Folenda Voll ansehen</span></div></div>
<div class="sub" style="margin:26px 20px 0">Haushalt</div><div style="margin:2px 20px 0">{ppl}</div><div class="sub" style="margin:18px 20px 0">Einstellungen</div><div style="margin:2px 20px 0">{sr}</div>
<div class="row" style="margin:14px 20px 0;gap:10px;color:{v['sub']};font-size:13px">{ic("schloss",18,v['sub'])}Kein Konto. Alles bleibt auf diesem iPhone.</div>'''
    return body + tabbar(s, 'ich')
SCREENS = {'1': akte, '2': scannen, '3': ablegen, '4': dokument, '5': fristen, '6': notfall, '7': ich}

if __name__ == '__main__':
    for s in STYLES:
        for n, f in SCREENS.items():
            (OUT / f'{s}-{n}.html').write_text(page(s, f(s)), encoding='utf-8')
