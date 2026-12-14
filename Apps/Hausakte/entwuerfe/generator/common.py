# Gemeinsame Bausteine fuer die Hausakte-Entwuerfe. Jede Variante bekommt eigenes Praefix (§ wird ersetzt).

def ph(p, body, css=''):
    css = css.replace('§', p)
    body = body.replace('§', p)
    css = (f'.{p} *{{box-sizing:border-box}}.{p} svg{{fill:none;stroke:currentColor;stroke-width:1.8;flex:none}}' + css).replace(';}', '}')
    st = f'<style>{css}</style>'
    return (f'<div class="{p}" style="width:390px;height:844px;position:relative;overflow:hidden;'
            f'background:var(--bg);color:var(--ink);font-family:var(--font)">{st}{body}</div>')

def svg(d, s=22, w=1.8):
    sw = '' if w == 1.8 else f' style="stroke-width:{w}"'
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24"{sw}><path d="{d}"/></svg>'

IC = {
    'akte': 'M4 3h6v18H4zM10 5h4v16h-4M14 7h6v14h-6M6 16h2',
    'frist': 'M3 13h18M7 9v8M12 6v14M17 10v6',
    'scan': 'M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M4 12h16',
    'notfall': 'M3 7h7l2 2h9v11H3zM12 11v6M9 14h6',
    'ich': 'M12 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM5 21c1-4 3.5-6 7-6s6 2 7 6',
    'lupe': 'M10.5 17a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13zM15.5 15.5 21 21',
    'schloss': 'M6 11h12v10H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3',
    'glocke': 'M6 17V11a6 6 0 0 1 12 0v6l2 2H4zM10 21h4',
    'teilen': 'M12 3v12M7 8l5-5 5 5M5 13v8h14v-8',
    'pfeil': 'M9 5l7 7-7 7',
    'zurueck': 'M15 5l-7 7 7 7',
    'kamera': 'M4 7h4l2-2h4l2 2h4v12H4zM12 16a3 3 0 1 0 0-6 3 3 0 0 0 0 6z',
    'plus': 'M12 5v14M5 12h14',
    'stift': 'M4 20l4-1 11-11-3-3L5 16zM14 6l3 3',
    'blitz': 'M13 3 5 14h6l-1 7 8-11h-6z',
    'x': 'M6 6l12 12M18 6 6 18',
    'haken': 'M5 12.5l4.5 4.5L19 7',
    'mehr': 'M4 11h2v2H4zM11 11h2v2h-2zM18 11h2v2h-2z',
}

def ic(n, s=22, w=1.8):
    return svg(IC[n], s, w)

SB = ('<div style="height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 28px;'
      'font-size:15px;font-weight:700"><span>9:41</span><span style="display:flex;gap:6px;align-items:center;'
      'font-size:12px"><span>5G</span><span style="width:22px;height:10px;border:1.5px solid currentColor;'
      'padding:1px"><span style="display:block;height:100%;width:70%;background:currentColor"></span></span></span></div>')

TAB_CSS = ('.§-tb{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:var(--rule) solid var(--line);'
           'display:flex;align-items:flex-start;justify-content:space-between;padding:7px 8px 0}'
           '.§-ti{display:flex;flex-direction:column;align-items:center;gap:3px;font-size:11.5px;font-weight:600;color:var(--sub);width:64px}'
           '.§-ti.on{color:var(--ink)}.§-ti.on b{border-bottom:2px solid var(--ac2)}.§-ti b{font-weight:700}'
           '.§-sc{background:var(--ac);color:var(--onac);border-radius:var(--radius);height:50px;width:92px;display:flex;'
           'flex-direction:column;align-items:center;justify-content:center;gap:1px;font-size:13px;font-weight:700}')

def tab(active='akte'):
    def it(k, label):
        on = ' on' if k == active else ''
        return f'<div class="§-ti{on}">{ic(k)}<b>{label}</b></div>'
    return ('<div class="§-tb">' + it('akte', 'Akte') + it('frist', 'Fristen') +
            f'<div class="§-sc">{ic("scan", 22, 2)}Scannen</div>' + it('notfall', 'Notfallmappe') + it('ich', 'Ich') + '</div>')

MF_TAB_CSS = ('.§-mt{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:1px solid var(--hair);'
              'display:flex;justify-content:space-around;align-items:flex-start;padding-top:9px}'
              '.§-mi{display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10.5px;color:var(--sub);width:60px}'
              '.§-mi.on{color:var(--ac)}.§-mc{width:62px;height:62px;border-radius:50%;background:var(--ac);color:var(--onac);'
              'margin-top:-26px;display:flex;align-items:center;justify-content:center;border:4px solid var(--card)}')

def mftab(active=0):
    names = [('akte', 'Start'), ('mehr', 'Werkzeuge'), None, ('notfall', 'Dateien'), ('ich', 'Ich')]
    out = '<div class="§-mt">'
    for i, n in enumerate(names):
        if n is None:
            out += f'<div class="§-mc">{ic("kamera", 28)}</div>'
        else:
            out += f'<div class="§-mi{" on" if i == active else ""}">{ic(n[0])}{n[1]}</div>'
    return out + '</div>'

# Ordnerruecken (Leitz-artig) mit Griffloch
SP_CSS = ('.§-rg{display:flex;gap:4px;align-items:flex-end;padding:0 0 0 0;border-bottom:6px solid var(--ink)}'
          '.§-sp{flex:1;background:var(--card);border:var(--rule) solid var(--line);border-bottom:0;display:flex;flex-direction:column;'
          'align-items:center;position:relative}'
          '.§-sp>u{display:block;width:100%;height:9px;text-decoration:none}'
          '.§-sp>em{font-style:normal;font-family:var(--font-num);font-size:13px;font-weight:700;margin-top:5px}'
          '.§-sp>b{writing-mode:vertical-rl;transform:rotate(180deg);font-size:14px;font-weight:700;'
          'margin:6px 0;flex:1;min-height:0;overflow:hidden;background:var(--bg);border:1px solid var(--hair);padding:3px 1px}'
          '.§-sp>s{width:17px;height:17px;border-radius:50%;border:var(--rule) solid var(--line);margin-bottom:8px;background:var(--bg)}'
          '.§-sp>i{align-self:stretch;margin:0 -1px 6px;font-style:normal;font-size:10.5px;font-weight:800;text-align:center;'
          'background:var(--warn);color:var(--onac);padding:2px 0}')

MAPPEN = [('Ausweise', 6, '--ac2', 0), ('Wohnen', 9, '--ok', 1), ('Versicherung', 11, '--warn', 0), ('Auto', 4, '--sub', 1),
          ('Gesundheit', 7, '--ac', 1), ('Arbeit', 5, '--tint', 0), ('Garantien', 12, '--ac2', 0)]

def regal(h=190, mappen=MAPPEN, hi=None):
    fs = '' if h >= 180 else f';font-size:{12 if h > 120 else 11}px'
    out = f'<div class="§-rg" style="height:{h}px">'
    for n, c, col, miss in mappen:
        extra = ''
        sty = f'height:{h - (0 if n == hi else 4 + (len(n) % 3) * 4)}px'
        if hi and n == hi:
            sty += ';border-color:var(--ac2);border-width:3px'
        if miss and not hi:
            extra = f'<i>{miss} fehlt</i>'
        out += f'<div class="§-sp" style="{sty}"><u style="background:var({col})"></u><em>{c}</em><b style="{fs[1:]}">{n}</b>{extra}<s></s></div>'
    return out + '</div>'

THUMB_CSS = ('.§-th{width:44px;height:58px;background:var(--card);border:1px solid var(--hair);padding:7px 6px;display:flex;'
             'flex-direction:column;gap:4px;flex:none}.§-th i{height:2px;background:var(--hair)}.§-th i:nth-child(1){width:60%;background:var(--sub)}')

def thumb(n=5, sty=''):
    return f'<div class="§-th" style="{sty}">' + '<i></i>' * n + '</div>'
