from common import *

# ---------------- 1 Akte (Start) ----------------
def akte_mf():
    p = 'a1'
    css = MF_TAB_CSS + THUMB_CSS + (
        '.§-sr{margin:6px 16px 0;height:40px;background:var(--card);border-radius:var(--radius);display:flex;align-items:center;gap:8px;'
        'padding:0 12px;color:var(--sub);font-size:15px;border:1px solid var(--hair)}'
        '.§-tl{display:flex;justify-content:space-between;padding:16px 14px 10px}.§-tl div{display:flex;flex-direction:column;align-items:center;'
        'gap:6px;font-size:11px;width:68px;text-align:center}.§-tl span{width:46px;height:46px;border-radius:50%;background:var(--tint);'
        'color:var(--ac);display:flex;align-items:center;justify-content:center}'
        '.§-h{display:flex;justify-content:space-between;padding:10px 16px 6px;font-size:17px;font-weight:700}.§-h span{font-size:14px;color:var(--ac);font-weight:500}'
        '.§-r{display:flex;gap:12px;align-items:center;padding:9px 16px;border-bottom:1px solid var(--hair)}.§-r b{display:block;font-size:15px;font-weight:600}'
        '.§-r small{font-size:12.5px;color:var(--sub)}.§-r>span{margin-left:auto;color:var(--sub)}'
        '.§-ad{margin:8px 16px;border:1px dashed var(--hair);padding:9px 12px;font-size:12.5px;color:var(--sub);display:flex;justify-content:space-between}')
    rows = [('Neues Dokument 2026-12-14 10.02', '14.12.2026 10:02 · 3 Seiten'), ('Neues Dokument 2026-12-12 18.47', '12.12.2026 18:47 · 1 Seite'),
            ('Neues Dokument 2026-12-09 08.15', '09.12.2026 08:15 · 2 Seiten'), ('Ausweis 2026-12-03', '03.12.2026 · 1 Seite'),
            ('Neues Dokument 2026-11-28 21.30', '28.11.2026 · 4 Seiten'), ('Neues Dokument 2026-11-20 12.11', '20.11.2026 · 1 Seite')]
    tools = [('teilen', 'PDF-Werk&shy;zeuge'), ('scan', 'Bild zu Text'), ('ich', 'Ausweis'), ('stift', 'Signieren'), ('mehr', 'Alle')]
    body = SB + ('<div style="display:flex;justify-content:space-between;align-items:center;padding:4px 16px 4px">'
                 '<b style="font-size:24px">Dokumente</b><span style="display:flex;gap:14px;color:var(--sub)">' + ic('glocke') + ic('mehr') + '</span></div>'
                 '<div class="§-sr">' + ic('lupe', 18) + 'Suchen</div><div class="§-tl">')
    for i, t in tools:
        body += f'<div><span>{ic(i)}</span>{t}</div>'
    body += '</div><div class="§-ad"><span>Anzeige · Werbung</span><span>Premium testen ›</span></div><div class="§-h">Zuletzt<span>Alle ›</span></div>'
    for n, s in rows:
        body += f'<div class="§-r">{thumb()}<div><b>{n}</b><small>{s}</small></div><span>{ic("mehr", 20)}</span></div>'
    body += mftab(0)
    return ph(p, body, css)


def akte_regal():
    p = 'a2'
    css = TAB_CSS + SP_CSS + (
        '.§-k{display:flex;justify-content:space-between;align-items:flex-end;padding:2px 20px 0}'
        '.§-az{font-family:var(--font-num);font-size:12px;letter-spacing:.06em;color:var(--sub)}'
        '.§-t{font-family:var(--font-head);font-size:40px;font-weight:800;line-height:1;text-transform:uppercase;letter-spacing:.01em}'
        '.§-s{display:flex;align-items:center;gap:6px;border:var(--rule) solid var(--line);border-radius:var(--radius);padding:8px 12px;font-size:15px;font-weight:600}'
        '.§-lb{display:flex;justify-content:space-between;align-items:baseline;padding:0 20px;margin-top:16px;font-size:13px;font-weight:800;'
        'text-transform:uppercase;letter-spacing:.08em}.§-lb span{color:var(--sub);letter-spacing:0}'
        '.§-zs{position:relative;height:164px;margin:8px 20px 0}'
        '.§-ax{position:absolute;left:0;right:0;top:126px;border-top:var(--rule) solid var(--line)}'
        '.§-m{position:absolute;top:120px;padding:12px 0 0 3px;border-left:1px solid var(--line);font-family:var(--font-num);font-size:11px;color:var(--sub)}'
        '.§-f{position:absolute;font-size:14px;line-height:1.2;white-space:nowrap}.§-f b{display:block;font-size:15px}'
        '.§-ck{padding:10px 20px 0;font-size:14.5px;line-height:1.55}.§-ck b{font-weight:700}.§-ck em{font-style:normal;color:var(--warn);font-weight:700}'
        '.§-z{display:flex;gap:12px;align-items:baseline;padding:9px 20px;border-bottom:1px solid var(--hair);font-size:15.5px}'
        '.§-z i{font-style:normal;font-family:var(--font-num);font-size:12px;color:var(--sub);width:42px}'
        '.§-z span{margin-left:auto;font-size:12px;font-weight:700;border-left:4px solid var(--ac2);padding-left:6px}')
    # Zeitstrahl: 14.12.26 bis 31.10.27 (321 Tage) auf 350 px
    def x(d): return round(d * 350 / 321)
    months = ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt']
    md = [18, 49, 77, 108, 138, 169, 199, 230, 261, 291]
    body = SB + ('<div class="§-k"><div><div class="§-az">AKTE BERGER · 54 PAPIERE</div><div class="§-t">Akte</div></div>'
                 '<div class="§-s">' + ic('lupe', 18) + 'Suchen</div></div>'
                 '<div class="§-lb">Nächste Fristen<span>alle 6 ›</span></div><div class="§-zs"><div class="§-ax"></div>')
    for m, d in zip(months, md):
        body += f'<div class="§-m" style="left:{x(d)}px">{m}</div>'
    # Frist-Marken: (tag, titel, zeile2, zeile_y, rechtsbuendig, betont)
    marks = [(76, 'TÜV VW Golf', 'fällig Februar · in 11 Wochen', 0, False, True),
             (94, 'Garantie Waschmaschine', 'endet 18.03.', 42, False, False),
             (290, 'Hausrat Nordstern', 'kündbar bis 30.09.', 84, True, False)]
    for d, t, z, y, right, strong in marks:
        xx = x(d)
        c = 'var(--warn)' if strong else 'var(--ink)'
        pos = f'right:{350 - xx}px;text-align:right;padding-right:9px' if right else f'left:{xx}px;padding-left:9px'
        body += (f'<div style="position:absolute;left:{xx - 1}px;top:{y}px;height:{126 - y}px;border-left:2px solid {c}"></div>'
                 f'<div style="position:absolute;left:{xx - 6}px;top:120px;width:11px;height:11px;background:{c};transform:rotate(45deg)"></div>'
                 f'<div class="§-f" style="top:{y}px;{pos}"><b style="color:{c}">{t}</b>{z}</div>')
    body += ('<div style="position:absolute;right:0;top:146px;font-size:11.5px;color:var(--sub)">2029 › Ausweis Jana</div></div>'
             '<div class="§-lb" style="margin-top:14px">Mappen im Regal<span>5 von 7 vollständig</span></div>'
             '<div style="padding:8px 20px 0">' + regal(186) + '</div>'
             '<div class="§-ck"><b>Wohnen:</b> Mietvertrag ✓ · <em>Übergabeprotokoll fehlt</em><br><b>Gesundheit:</b> <em>Patientenverfügung fehlt</em></div>'
             '<div class="§-lb" style="margin-top:12px">Zuletzt abgelegt</div>'
             '<div class="§-z"><i>14.12.</i>Hausrat Nordstern · Police<span>Versicherung</span></div>'
             '<div class="§-z"><i>12.12.</i>Gehaltsnachweis Tobias<span style="border-color:var(--sub)">Arbeit</span></div>')
    body += tab('akte')
    return ph(p, body, css)


def akte_frist_gross():
    p = 'a3'
    css = TAB_CSS + SP_CSS + (
        '.§-n{margin:6px 16px 0;border:var(--rule) solid var(--line);border-radius:var(--radius);background:var(--card);padding:16px 18px;position:relative}'
        '.§-n small{font-size:13px;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:var(--warn)}'
        '.§-n h2{margin:6px 0 2px;font-family:var(--font-head);font-size:38px;line-height:1;font-weight:800}'
        '.§-n p{margin:4px 0;font-size:17px}.§-q{margin-top:10px;border-left:3px solid var(--ac2);padding:6px 10px;background:var(--tint);'
        'font-size:14px;font-family:var(--font-num)}.§-bt{margin-top:12px;display:flex;gap:8px}.§-bt div{flex:1;text-align:center;padding:12px 0;'
        'border-radius:var(--radius);font-weight:700;font-size:15px;border:var(--rule) solid var(--line)}.§-bt div:first-child{background:var(--ac);color:var(--onac);border-color:var(--ac)}'
        '.§-nx{display:flex;gap:10px;padding:8px 18px;border-bottom:1px solid var(--hair);font-size:15px}.§-nx i{font-style:normal;font-family:var(--font-num);'
        'font-size:13px;color:var(--sub);width:62px}.§-h{padding:14px 18px 6px;font-size:13px;font-weight:800;letter-spacing:.08em;text-transform:uppercase}'
        '.§-sr{margin:10px 16px;border-bottom:var(--rule) solid var(--line);padding:8px 2px;display:flex;gap:8px;color:var(--sub);font-size:16px}')
    body = SB + ('<div style="padding:0 18px;display:flex;justify-content:space-between;align-items:baseline"><b style="font-family:var(--font-head);'
                 'font-size:26px;text-transform:uppercase">Akte Berger</b><span style="font-family:var(--font-num);font-size:12px;color:var(--sub)">54 Papiere</span></div>'
                 '<div class="§-n"><small>Als Nächstes · in 11 Wochen</small><h2>TÜV VW Golf</h2><p>Hauptuntersuchung fällig im Februar 2027</p>'
                 '<div class="§-q">„Nächste HU 02/27“ – Fahrzeugschein, Seite 1</div>'
                 '<div class="§-bt"><div>Erinnern am 01.02.</div><div>Später</div></div></div>'
                 '<div class="§-nx"><i>18.03.27</i>Garantie Waschmaschine endet</div><div class="§-nx"><i>30.09.27</i>Hausrat Nordstern kündbar bis</div>'
                 '<div class="§-h">Mappen · 2 unvollständig</div><div style="padding:0 18px">'
                 + regal(172) + '</div><div class="§-sr">' + ic('lupe', 20) + 'In allen Papieren suchen</div>')
    body += tab('akte')
    return ph(p, body, css)


def akte_kartei():
    p = 'a4'
    css = TAB_CSS + (
        '.§-tk{margin:0 0 6px;padding:8px 18px;background:var(--ink);color:var(--bg);font-family:var(--font-num);font-size:12.5px;white-space:nowrap;overflow:hidden}'
        '.§-tk b{color:var(--ac2)}.§-c{position:relative;margin:0 16px;height:66px;border:var(--rule) solid var(--line);border-bottom:0;background:var(--card);padding:16px 14px 0}'
        '.§-c:last-of-type{border-bottom:var(--rule) solid var(--line)}'
        '.§-c>i{position:absolute;top:-22px;height:22px;padding:2px 12px 0;border:var(--rule) solid var(--line);border-bottom:0;'
        'border-radius:var(--radius) var(--radius) 0 0;font-style:normal;font-size:13px;font-weight:800;text-transform:uppercase;letter-spacing:.05em;background:var(--card)}'
        '.§-c b{font-family:var(--font-head);font-size:22px;font-weight:800}.§-c span{float:right;font-family:var(--font-num);font-size:13px;color:var(--sub)}'
        '.§-c small{display:block;font-size:13.5px;color:var(--sub);margin-top:2px}.§-c em{font-style:normal;color:var(--warn);font-weight:700}')
    cards = [('Ausweise', '--ac2', 6, 'Ausweis Jana · läuft ab 03/2029', 0), ('Wohnen', '--ok', 9, 'Mietvertrag ✓ · <em>Übergabeprotokoll fehlt</em>', 70),
             ('Versicherung', '--warn', 11, 'Hausrat Nordstern · kündbar bis 30.09.', 150), ('Auto', '--sub', 4, 'TÜV VW Golf · 02/2027', 30),
             ('Gesundheit', '--ac', 7, '<em>Patientenverfügung fehlt</em>', 110), ('Arbeit', '--tint', 5, 'Gehaltsnachweis Tobias · 12.12.', 190),
             ('Garantien', '--ac2', 12, 'Waschmaschine · endet 18.03.', 60)]
    body = SB + ('<div style="display:flex;justify-content:space-between;align-items:center;padding:0 18px 8px"><b style="font-family:var(--font-head);font-size:32px">Akte</b>'
                 '<span style="display:flex;gap:16px">' + ic('lupe', 24) + '</span></div>'
                 '<div class="§-tk">FRISTEN › <b>02/27 TÜV Golf</b> · 18.03. Garantie · 30.09. Hausrat · 31.10. Zahnzusatz</div><div style="height:28px"></div>')
    for n, col, c, s, off in cards:
        body += (f'<div class="§-c" style="margin-top:{0 if n == "Ausweise" else 22}px"><i style="left:{off + 10}px;border-top:6px solid var({col})">{n}</i>'
                 f'<b>{n}</b><span>{c} Papiere</span><small>{s}</small></div>')
    body += tab('akte')
    return ph(p, body, css)


def akte_plan():
    p = 'a5'
    css = TAB_CSS + (
        '.§-sr{margin:4px 18px 10px;display:flex;gap:8px;align-items:center;border-bottom:var(--rule) solid var(--line);padding:8px 0;font-size:16px;color:var(--sub)}'
        '.§-tb2{margin:0 18px;border-top:var(--rule) solid var(--line)}.§-r{display:grid;grid-template-columns:34px 1fr 40px;gap:8px;padding:10px 0;'
        'border-bottom:1px solid var(--hair);align-items:baseline}.§-r i{font-style:normal;font-family:var(--font-num);font-size:13px;color:var(--sub)}'
        '.§-r b{font-size:17px}.§-r small{display:block;font-size:13px;color:var(--sub);margin-top:2px}.§-r em{font-style:normal;font-family:var(--font-num);font-size:15px;text-align:right}'
        '.§-r u{text-decoration:none;color:var(--warn);font-weight:700}.§-hd{font-size:11.5px;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:var(--sub);padding:6px 0}')
    rows = [('01', 'Ausweise', 'Ausweis Jana läuft ab 03/2029', 6, ''), ('02', 'Wohnen', 'Übergabeprotokoll fehlt', 9, 'u'),
            ('03', 'Versicherung', 'Hausrat kündbar bis 30.09.', 11, ''), ('04', 'Auto', 'TÜV Golf 02/2027 · Kfz-Police fehlt', 4, 'u'),
            ('05', 'Gesundheit', 'Patientenverfügung fehlt', 7, 'u'), ('06', 'Arbeit', 'vollständig', 5, ''), ('07', 'Garantien', 'Waschmaschine endet 18.03.', 12, '')]
    body = SB + ('<div style="padding:0 18px"><div style="font-family:var(--font-num);font-size:12px;color:var(--sub)">AKTENPLAN · HAUSHALT BERGER</div>'
                 '<div style="font-family:var(--font-head);font-size:34px;font-weight:800">Akte</div></div>'
                 '<div class="§-sr">' + ic('lupe', 20) + 'Suchen in 54 Papieren</div><div class="§-tb2"><div class="§-r §-hd"><span>Nr.</span><span>Mappe · Stand</span><span>Stk.</span></div>')
    for nr, n, s, c, u in rows:
        st = f'<u>{s}</u>' if u else s
        body += f'<div class="§-r"><i>{nr}</i><div><b>{n}</b><small>{st}</small></div><em>{c}</em></div>'
    body += '</div><div style="padding:12px 18px;font-size:14px;color:var(--sub)">Nächste Frist: <b style="color:var(--ink)">TÜV VW Golf, Februar 2027</b></div>'
    body += tab('akte')
    return ph(p, body, css)


# ---------------- 2 Scannen ----------------
CAM_CSS = ('.§-cam{position:absolute;background:var(--ink);overflow:hidden}'
           '.§-pg{position:absolute;background:var(--bg);padding:22px 18px;display:flex;flex-direction:column;gap:7px}'
           '.§-pg i{height:3px;background:var(--hair)}.§-pg i:first-child{width:55%;height:6px;background:var(--sub)}'
           '.§-ed{position:absolute;border:3px solid var(--ac2)}')

def page(x, y, w, h, rot=-3, n=9):
    return f'<div class="§-pg" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;transform:rotate({rot}deg)">' + '<i></i>' * n + '</div>'

def scan_mf():
    p = 'b1'
    css = CAM_CSS + ('.§-tp{position:absolute;top:44px;left:0;right:0;display:flex;justify-content:space-between;padding:8px 20px;color:var(--bg)}'
                     '.§-md{position:absolute;bottom:150px;left:0;right:0;display:flex;justify-content:center;gap:20px;color:var(--bg);font-size:14px;opacity:.85}'
                     '.§-md b{color:var(--ac2);opacity:1}.§-bt{position:absolute;bottom:40px;left:0;right:0;display:flex;justify-content:space-between;align-items:center;padding:0 30px;color:var(--bg)}'
                     '.§-sh{width:74px;height:74px;border-radius:50%;border:5px solid var(--bg);display:flex;align-items:center;justify-content:center}'
                     '.§-sh i{width:58px;height:58px;border-radius:50%;background:var(--bg)}')
    body = ('<div class="§-cam" style="inset:0">' + page(70, 170, 250, 340, -4) +
            '<div class="§-ed" style="left:66px;top:164px;width:256px;height:350px;transform:rotate(-4deg)"></div></div>'
            '<div style="position:relative;color:var(--bg)">' + SB + '</div>'
            '<div class="§-tp">' + ic('x') + ic('blitz') + '<span style="font-size:14px">HD</span>' + ic('mehr') + '</div>'
            '<div class="§-md"><span>Ausweis</span><b>Dokument</b><span>Buch</span><span>Tafel</span><span>Text</span></div>'
            '<div class="§-bt"><div style="width:46px;height:58px;background:var(--bg);position:relative"><span style="position:absolute;top:-8px;right:-8px;'
            'background:var(--ac2);color:var(--onac);border-radius:50%;width:20px;height:20px;font-size:12px;text-align:center;line-height:20px">3</span></div>'
            '<div class="§-sh"><i></i></div><span style="font-size:15px;font-weight:600">Fertig ›</span></div>')
    return ph(p, body, css)


def scan_streifen():
    p = 'b2'
    css = CAM_CSS + (
        '.§-hd{display:flex;justify-content:space-between;align-items:center;padding:0 18px;height:46px;font-size:16px;font-weight:600}'
        '.§-hd b{font-family:var(--font-head);font-size:22px;text-transform:uppercase}'
        '.§-hn{position:absolute;left:12px;right:12px;bottom:12px;background:var(--bg);color:var(--ink);padding:8px 12px;font-size:14.5px;'
        'font-weight:600;border-left:5px solid var(--ok)}'
        '.§-pv{display:flex;gap:8px;align-items:center;padding:12px 18px 0;font-size:15px}'
        '.§-st{display:flex;gap:10px;padding:14px 18px 0;align-items:flex-end}.§-st div{width:52px;height:68px;border:var(--rule) solid var(--line);'
        'background:var(--card);position:relative}.§-st div b{position:absolute;bottom:-1px;right:-1px;background:var(--ink);color:var(--bg);font-family:var(--font-num);'
        'font-size:12px;padding:1px 5px}.§-st .e{border-style:dashed;background:var(--bg)}'
        '.§-ct{margin-left:auto;text-align:right}.§-ct em{font-style:normal;display:block;font-family:var(--font-num);font-size:40px;font-weight:700;line-height:1}'
        '.§-ct small{font-size:13px;color:var(--sub)}'
        '.§-a{position:absolute;left:18px;right:18px;bottom:30px;display:flex;flex-direction:column;gap:10px}'
        '.§-a div{height:58px;display:flex;align-items:center;justify-content:center;gap:10px;font-size:18px;font-weight:700;border-radius:var(--radius)}')
    body = SB + ('<div class="§-hd"><span>Abbrechen</span><b>Seite 3</b><span style="display:flex;gap:4px;align-items:center">' + ic('blitz', 18) + 'aus</span></div>'
                 '<div class="§-cam" style="left:0;right:0;top:90px;height:450px">' + page(62, 40, 260, 350, 2) +
                 '<div class="§-ed" style="left:58px;top:34px;width:266px;height:360px;transform:rotate(2deg)"></div>'
                 '<div class="§-hn">Kante erkannt · still halten, nimmt selbst auf</div></div><div style="height:450px"></div>'
                 '<div class="§-pv">' + ic('schloss', 20) + '<span><b>Alles bleibt auf diesem iPhone.</b> Kein Konto, keine Wolke.</span></div>'
                 '<div class="§-st"><div><b>1</b></div><div><b>2</b></div><div class="e"></div>'
                 '<div class="§-ct"><em>2</em><small>Seiten bisher</small></div></div>'
                 '<div class="§-a"><div style="background:var(--ac);color:var(--onac)">' + ic('kamera', 24) + 'Seite aufnehmen</div>'
                 '<div style="border:var(--rule) solid var(--line)">Fertig · 2 Seiten ablegen</div></div>')
    return ph(p, body, css)


def scan_reiter():
    p = 'b3'
    css = CAM_CSS + ('.§-rt{display:flex;gap:4px;padding:4px 10px 0;overflow:hidden;white-space:nowrap}'
                     '.§-rt span{padding:8px 12px;border:var(--rule) solid var(--line);border-bottom:0;border-radius:var(--radius) var(--radius) 0 0;font-size:14px;font-weight:700}'
                     '.§-rt .on{background:var(--ac);color:var(--onac);border-color:var(--ac)}'
                     '.§-sh{position:absolute;right:0;top:104px;bottom:0;width:92px;background:var(--bg);color:var(--ink);border-left:6px solid var(--ac2);display:flex;flex-direction:column;'
                     'align-items:center;justify-content:center;gap:10px;font-weight:800;font-size:15px;writing-mode:vertical-rl}'
                     '.§-ft{position:absolute;left:0;right:92px;bottom:0;height:120px;background:var(--bg);padding:14px 16px;font-size:14.5px}'
                     '.§-ft b{font-family:var(--font-num);font-size:30px}')
    body = SB + ('<div style="padding:0 14px 6px;display:flex;justify-content:space-between;font-size:15px"><span>Abbrechen</span><span style="color:var(--sub)">Ziel-Mappe</span></div>'
                 '<div class="§-rt"><span class="on">Versicherung</span><span>Automatisch</span><span>Ausweise</span><span>Wohnen</span></div>'
                 '<div class="§-cam" style="left:0;right:92px;top:104px;bottom:120px;border-top:3px solid var(--ac)">' + page(30, 60, 220, 300, -2) +
                 '<div class="§-ed" style="left:26px;top:54px;width:226px;height:310px;transform:rotate(-2deg)"></div></div>'
                 '<div class="§-sh">' + ic('kamera', 28) + 'Aufnehmen</div>'
                 '<div class="§-ft"><b>3</b> Seiten · Fertig ›<br><span style="color:var(--sub)">Bleibt auf diesem iPhone.</span></div>')
    return ph(p, body, css)


def scan_ausweis():
    p = 'b4'
    css = CAM_CSS + ('.§-st{display:flex;gap:0;margin:10px 18px 0;border:var(--rule) solid var(--line)}.§-st div{flex:1;padding:10px 12px;font-size:15px;font-weight:700}'
                     '.§-st div+div{border-left:var(--rule) solid var(--line);background:var(--ac);color:var(--onac)}'
                     '.§-fr{position:absolute;left:40px;right:40px;top:120px;height:200px;border:3px dashed var(--ac2);border-radius:var(--radius)}'
                     '.§-id{position:absolute;left:54px;right:54px;top:134px;height:172px;background:var(--bg);border-radius:var(--radius);padding:16px}'
                     '.§-id i{display:block;height:4px;background:var(--hair);margin:10px 0 0 110px}.§-id s{position:absolute;left:16px;top:20px;width:80px;height:100px;background:var(--hair)}'
                     '.§-bt{position:absolute;left:18px;right:18px;bottom:34px;height:60px;background:var(--ac);color:var(--onac);border-radius:var(--radius);'
                     'display:flex;align-items:center;justify-content:center;font-size:18px;font-weight:700;gap:10px}')
    body = SB + ('<div style="padding:0 18px;font-family:var(--font-head);font-size:26px;font-weight:800">Ausweis scannen</div>'
                 '<div class="§-st"><div>1 Vorderseite ✓</div><div>2 Rückseite</div></div>'
                 '<div class="§-cam" style="left:0;right:0;top:150px;height:440px"><div class="§-fr"></div><div class="§-id"><s></s><i></i><i></i><i></i><i></i></div>'
                 '<div style="position:absolute;left:0;right:0;bottom:40px;text-align:center;color:var(--bg);font-size:16px">Rückseite in den Rahmen legen</div></div>'
                 '<div style="position:absolute;top:606px;left:18px;right:18px;font-size:14.5px;display:flex;gap:8px">' + ic('schloss', 18) +
                 '<span>Beide Seiten kommen auf ein Blatt. Alles bleibt auf diesem iPhone.</span></div>'
                 '<div class="§-bt">' + ic('kamera', 24) + 'Rückseite aufnehmen</div>')
    return ph(p, body, css)


def scan_stapel():
    p = 'b5'
    css = CAM_CSS + ('.§-sk{position:absolute;right:0;top:44px;width:104px;bottom:110px;border-left:var(--rule) solid var(--line);padding:14px 10px}'
                     '.§-sk em{font-style:normal;display:block;font-family:var(--font-num);font-size:52px;font-weight:700;line-height:1}'
                     '.§-sk small{font-size:13px;color:var(--sub)}.§-pl{position:relative;height:200px;margin-top:20px}'
                     '.§-pl div{position:absolute;width:62px;height:82px;background:var(--card);border:var(--rule) solid var(--line)}'
                     '.§-bb{position:absolute;left:0;right:0;bottom:0;height:110px;border-top:var(--rule) solid var(--line);background:var(--bg);display:flex;gap:10px;padding:16px 16px 30px}'
                     '.§-bb div{flex:1;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:17px;border-radius:var(--radius)}')
    body = (SB + '<div class="§-cam" style="left:0;right:104px;top:44px;bottom:110px">' + page(26, 120, 210, 290, 3) +
            '<div class="§-ed" style="left:22px;top:114px;width:216px;height:300px;transform:rotate(3deg)"></div>'
            '<div style="position:absolute;left:12px;top:12px;color:var(--bg);font-size:14px">' + ic('schloss', 16) + ' nur auf diesem iPhone</div></div>'
            '<div class="§-sk"><em>4</em><small>Seiten im Stapel</small><div class="§-pl">' +
            ''.join(f'<div style="left:{8 + i * 4}px;top:{i * 22}px;transform:rotate({(-1) ** i * 3}deg)"></div>' for i in range(4)) +
            '</div><small>Tippen zum Ordnen</small></div>'
            '<div class="§-bb"><div style="background:var(--ac);color:var(--onac)">Aufnehmen</div><div style="border:var(--rule) solid var(--line);flex:.6">Fertig</div></div>')
    return ph(p, body, css)


# ---------------- 3 Ablegen ----------------
def ablegen_mf():
    p = 'c1'
    css = ('.§-hd{display:flex;justify-content:space-between;align-items:center;padding:0 14px;height:48px;font-size:15px}.§-hd b{font-size:15.5px}'
           '.§-pg{margin:10px auto 0;width:270px;height:370px;background:var(--card);border:1px solid var(--hair);padding:28px 22px;display:flex;flex-direction:column;gap:9px}'
           '.§-pg i{height:3px;background:var(--hair)}.§-fl{display:flex;justify-content:center;gap:12px;padding:20px 0 0}'
           '.§-fl div{display:flex;flex-direction:column;align-items:center;gap:5px;font-size:11.5px;color:var(--sub)}'
           '.§-fl span{width:62px;height:62px;background:var(--card);border:2px solid var(--hair);border-radius:var(--radius)}.§-fl .on span{border-color:var(--ac)}.§-fl .on{color:var(--ac)}'
           '.§-tb{position:absolute;left:0;right:0;bottom:0;height:92px;background:var(--card);border-top:1px solid var(--hair);display:flex;justify-content:space-around;padding-top:12px}'
           '.§-tb div{display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;color:var(--sub)}')
    body = SB + ('<div class="§-hd">' + ic('zurueck') + '<b>Neues Dokument 2026-12-14 10.02</b><span style="color:var(--ac);font-weight:700">Speichern</span></div>'
                 '<div class="§-pg">' + '<i></i>' * 22 + '</div><div class="§-fl"><div><span></span>Original</div><div class="on"><span></span>Verbessert</div>'
                 '<div><span></span>Schwarzweiß</div><div><span></span>Graustufen</div></div><div class="§-tb">')
    for i, t in [('scan', 'Zuschneiden'), ('pfeil', 'Drehen'), ('stift', 'Filter'), ('akte', 'Text'), ('x', 'Löschen')]:
        body += f'<div>{ic(i)}{t}</div>'
    return ph(p, body + '</div>', css)


def ablegen_laufzettel():
    p = 'c2'
    css = THUMB_CSS + (
        '.§-hd{padding:2px 20px 0;display:flex;gap:14px;align-items:flex-start}.§-hd h1{margin:0;font-family:var(--font-head);font-size:32px;line-height:1;font-weight:800;text-transform:uppercase}'
        '.§-hd p{margin:4px 0 0;font-size:15px;color:var(--sub)}.§-stk{position:relative;width:62px;height:82px;flex:none}'
        '.§-stk .§-th{position:absolute;width:56px;height:74px}'
        '.§-lz{margin:14px 20px 0;border:var(--rule) solid var(--line)}'
        '.§-lz>b{display:block;background:var(--ink);color:var(--bg);font-family:var(--font-num);font-size:12px;letter-spacing:.08em;padding:5px 10px;font-weight:600}'
        '.§-r{display:grid;grid-template-columns:78px 1fr auto;gap:8px;align-items:center;padding:10px 10px;border-top:1px solid var(--hair);font-size:17px}'
        '.§-r i{font-style:normal;font-size:12.5px;color:var(--sub);font-weight:700;text-transform:uppercase;letter-spacing:.05em}'
        '.§-r u{text-decoration:none;font-size:13.5px;color:var(--sub);border-bottom:1px solid var(--sub)}'
        '.§-tg{border-left:6px solid var(--warn);padding-left:7px;font-weight:700}'
        '.§-q{margin:0 10px 10px;padding:9px 11px;background:var(--tint);border-left:3px solid var(--ac2);font-size:14px;line-height:1.4}'
        '.§-q mark{background:var(--ac2);color:var(--onac);padding:0 3px}.§-q small{display:block;margin-top:5px;font-family:var(--font-num);font-size:11.5px;color:var(--sub)}'
        '.§-ok{position:absolute;left:20px;right:20px;bottom:34px}.§-ok div{height:60px;background:var(--ac);color:var(--onac);border-radius:var(--radius);'
        'display:flex;align-items:center;justify-content:center;gap:10px;font-size:19px;font-weight:800}'
        '.§-ok p{text-align:center;margin:12px 0 0;font-size:15px;color:var(--sub)}')
    body = SB + ('<div class="§-hd"><div class="§-stk">' + thumb(6, 'left:6px;top:0') + thumb(6, 'left:3px;top:4px') + thumb(6, 'left:0;top:8px') + '</div>'
                 '<div><h1>Hausrat&shy;versicherung</h1><p>Nordstern Versicherung · 3 Seiten<br>auf diesem iPhone erkannt</p></div></div>'
                 '<div class="§-lz"><b>LAUFZETTEL · VORSCHLAG</b>'
                 '<div class="§-r"><i>Art</i><span>Police</span><u>ändern</u></div>'
                 '<div class="§-r"><i>Mappe</i><span class="§-tg">Versicherung</span><u>ändern</u></div>'
                 '<div class="§-r"><i>Person</i><span>Ganzer Haushalt</span><u>ändern</u></div>'
                 '<div class="§-r"><i>Frist</i><b>kündbar bis 30.09.2027</b><u>ändern</u></div>'
                 '<div class="§-q">„… verlängert sich um ein Jahr, wenn er nicht <mark>spätestens drei Monate vor Ablauf</mark> (31.12.) gekündigt wird.“'
                 '<small>SEITE 2, ZEILE 14 · SICHER ERKANNT</small></div>'
                 '<div class="§-r"><i>Erinnern</i><span>02.09.2027, 4 Wochen vorher</span><u>ändern</u></div></div>'
                 '<div style="margin:10px 20px 0;font-size:14px;color:var(--sub)">Bild: Verbessert · Kanten gerade gezogen</div>'
                 '<div class="§-ok"><div>' + ic('haken', 24, 2.4) + 'So ablegen</div><p>Nur als PDF sichern, ohne Mappe</p></div>')
    return ph(p, body, css)


def ablegen_regal():
    p = 'c3'
    css = SP_CSS + THUMB_CSS + (
        '.§-d{margin:4px 20px 0;display:flex;gap:14px;align-items:center}.§-d b{font-family:var(--font-head);font-size:26px;font-weight:800}'
        '.§-ar{text-align:center;font-family:var(--font-num);font-size:13px;color:var(--sub);margin:14px 0 6px}'
        '.§-f{margin:16px 20px 0;border-top:var(--rule) solid var(--line);padding-top:12px;font-size:16px;line-height:1.45}'
        '.§-f small{display:block;font-size:13.5px;color:var(--sub)}'
        '.§-bt{position:absolute;left:20px;right:20px;bottom:34px;height:60px;background:var(--ac);color:var(--onac);border-radius:var(--radius);'
        'display:flex;align-items:center;justify-content:center;font-size:18px;font-weight:800}')
    body = SB + ('<div style="padding:0 20px;font-size:13px;font-weight:800;letter-spacing:.08em;color:var(--sub)">ABLEGEN</div>'
                 '<div class="§-d">' + thumb(6, 'width:60px;height:80px') + '<div><b>Hausrat Nordstern</b><br>Police · 3 Seiten</div></div>'
                 '<div class="§-ar">▼ gehört hierhin ▼</div><div style="padding:0 20px">' + regal(230, hi='Versicherung') + '</div>'
                 '<div class="§-f"><b>Frist:</b> kündbar bis 30.09.2027<small>„… spätestens drei Monate vor Ablauf (31.12.) …“ · Seite 2</small></div>'
                 '<div class="§-f"><b>Person:</b> Ganzer Haushalt <small>Andere Mappe: anderen Rücken antippen</small></div>'
                 '<div class="§-bt">In „Versicherung“ ablegen</div>')
    return ph(p, body, css)


def ablegen_fragen():
    p = 'c4'
    css = ('.§-q{margin:0 20px;padding:14px 0;border-bottom:var(--rule) solid var(--line)}.§-q>small{font-family:var(--font-num);font-size:12px;color:var(--sub)}'
           '.§-q h3{margin:4px 0 10px;font-size:20px;font-weight:700}.§-o{display:flex;gap:8px;flex-wrap:wrap}'
           '.§-o span{padding:9px 14px;border:var(--rule) solid var(--line);border-radius:var(--radius);font-size:15.5px;font-weight:600}'
           '.§-o .on{background:var(--ac);color:var(--onac);border-color:var(--ac)}.§-c{margin-top:10px;font-size:14px;color:var(--sub);border-left:3px solid var(--ac2);padding-left:9px}'
           '.§-bt{position:absolute;left:20px;right:20px;bottom:34px;height:60px;background:var(--ac);color:var(--onac);border-radius:var(--radius);'
           'display:flex;align-items:center;justify-content:center;font-size:18px;font-weight:800}')
    body = SB + ('<div style="padding:0 20px 6px"><div style="font-family:var(--font-head);font-size:30px;font-weight:800">Wohin damit?</div>'
                 '<div style="font-size:15px;color:var(--sub)">Hausrat Nordstern · 3 Seiten</div></div>'
                 '<div class="§-q"><small>1 / 3</small><h3>Ist das eine Versicherungspolice?</h3><div class="§-o"><span class="on">Ja ✓</span><span>Etwas anderes</span></div></div>'
                 '<div class="§-q"><small>2 / 3</small><h3>Wem gehört das Papier?</h3><div class="§-o"><span class="on">Ganzer Haushalt</span><span>Jana</span><span>Tobias</span><span>Lea</span></div></div>'
                 '<div class="§-q"><small>3 / 3</small><h3>Frist übernehmen: kündbar bis 30.09.2027?</h3><div class="§-o"><span class="on">Ja, erinnern ✓</span><span>Nein</span></div>'
                 '<div class="§-c">„… spätestens drei Monate vor Ablauf (31.12.) gekündigt …“ Seite 2</div></div>'
                 '<div class="§-bt">In Versicherung ablegen</div>')
    return ph(p, body, css)


def ablegen_stempel():
    p = 'c5'
    css = ('.§-pg{position:absolute;left:30px;right:30px;top:60px;height:500px;background:var(--card);border:1px solid var(--hair);padding:30px 24px;display:flex;flex-direction:column;gap:10px}'
           '.§-pg i{height:3px;background:var(--hair)}.§-pg mark{display:block;height:12px;background:var(--tint);border:2px solid var(--ac2)}'
           '.§-st{position:absolute;left:150px;top:110px;transform:rotate(-8deg);border:4px double var(--warn);color:var(--warn);padding:8px 14px;'
           'font-family:var(--font-head);font-size:24px;font-weight:800;text-transform:uppercase;line-height:1.05;background:var(--card)}'
           '.§-st small{display:block;font-family:var(--font-num);font-size:13px}'
           '.§-sh{position:absolute;left:0;right:0;bottom:0;height:250px;background:var(--bg);border-top:var(--rule) solid var(--line);padding:16px 20px}'
           '.§-sh p{margin:0 0 6px;font-size:16px}.§-bt{margin-top:14px;height:58px;background:var(--ac);color:var(--onac);border-radius:var(--radius);'
           'display:flex;align-items:center;justify-content:center;font-size:18px;font-weight:800}')
    body = SB + ('<div class="§-pg">' + '<i></i>' * 9 + '<mark></mark>' + '<i></i>' * 10 + '</div>'
                 '<div class="§-st">Versicherung<small>kündbar bis 30.09.27</small></div>'
                 '<div class="§-sh"><p><b>Police · Hausrat Nordstern</b></p><p style="font-size:14px;color:var(--sub)">Markierte Stelle: „… spätestens drei Monate vor Ablauf …“</p>'
                 '<p style="font-size:14px;color:var(--sub)">Person: Ganzer Haushalt · Stempel antippen zum Ändern</p><div class="§-bt">Abstempeln und ablegen</div></div>')
    return ph(p, body, css)
