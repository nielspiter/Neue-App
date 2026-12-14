from common import *

BTN = ('.§-bt{height:58px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;'
       'gap:10px;font-size:18px;font-weight:800}')
QUOTE = '„… verlängert sich um ein Jahr, wenn er nicht spätestens drei Monate vor Ablauf (31.12.) gekündigt wird.“'

# ---------------- 4 Dokument ----------------
def dok_mf():
    p = 'd1'
    css = ('.§-hd{display:flex;justify-content:space-between;align-items:center;padding:0 14px;height:48px}.§-hd b{font-size:16px}'
           '.§-g{display:grid;grid-template-columns:1fr 1fr;gap:14px;padding:12px 18px}.§-g div{height:220px;background:var(--card);border:1px solid var(--hair);'
           'padding:22px 16px;display:flex;flex-direction:column;gap:8px;position:relative}.§-g i{height:3px;background:var(--hair)}'
           '.§-g b{position:absolute;bottom:6px;left:0;right:0;text-align:center;font-size:12px;color:var(--sub);font-weight:400}'
           '.§-tb{position:absolute;left:0;right:0;bottom:0;height:92px;background:var(--card);border-top:1px solid var(--hair);display:flex;justify-content:space-around;padding-top:12px}'
           '.§-tb div{display:flex;flex-direction:column;align-items:center;gap:4px;font-size:11px;color:var(--sub);position:relative}'
           '.§-tb em{position:absolute;top:-6px;right:-4px;font-style:normal;background:var(--ac2);color:var(--onac);font-size:9px;padding:1px 4px;border-radius:var(--radius)}')
    body = SB + ('<div class="§-hd">' + ic('zurueck') + '<b>Neues Dokument 2026-12-14 10.02</b>' + ic('mehr') + '</div><div class="§-g">' +
                 ''.join(f'<div>{"<i></i>" * 12}<b>{n}</b></div>' for n in range(1, 5)) + '</div><div class="§-tb">')
    for i, t, e in [('teilen', 'Teilen', ''), ('akte', 'PDF', ''), ('scan', 'Text erkennen', 'PRO'), ('stift', 'Signieren', ''), ('mehr', 'Mehr', '')]:
        body += f'<div>{ic(i)}{t}{f"<em>{e}</em>" if e else ""}</div>'
    return ph(p, body + '</div>', css)


def dok_deckblatt():
    p = 'd2'
    css = TAB_CSS + THUMB_CSS + BTN + (
        '.§-nv{display:flex;align-items:center;gap:4px;padding:0 14px;height:34px;font-size:16px;font-weight:600}'
        '.§-az{padding:4px 20px 0;font-family:var(--font-num);font-size:12px;color:var(--sub);letter-spacing:.05em}'
        '.§-t{padding:2px 20px 0;font-family:var(--font-head);font-size:34px;font-weight:800;line-height:1;text-transform:uppercase}'
        '.§-s{padding:4px 20px 0;font-size:15px;color:var(--sub)}'
        '.§-fr{margin:14px 20px 0;border-left:6px solid var(--warn);padding:2px 0 2px 12px}.§-fr b{font-size:19px}.§-fr span{display:block;font-size:14px;color:var(--sub);margin-top:3px}'
        '.§-q{margin-top:8px;font-size:13.5px;line-height:1.4;font-family:var(--font-num);background:var(--tint);padding:7px 9px}'
        '.§-pp{display:flex;gap:8px;padding:14px 20px 0}.§-pp .§-th{width:56px;height:74px;position:relative}'
        '.§-pp em{position:absolute;bottom:0;right:0;font-style:normal;font-family:var(--font-num);font-size:11px;background:var(--ink);color:var(--bg);padding:0 4px}'
        '.§-ox{margin:14px 20px 0;border-top:1px solid var(--hair);padding-top:8px;font-size:14.5px;line-height:1.45;height:64px;overflow:hidden}'
        '.§-ox small{display:block;font-size:12px;font-weight:800;letter-spacing:.07em;color:var(--sub)}'
        '.§-row{display:flex;gap:18px;padding:10px 20px 0;font-size:15px;font-weight:600;white-space:nowrap}.§-row span{border-bottom:1px solid var(--ink)}'
        '.§-ki{margin:10px 20px 0;border:1px dashed var(--sub);padding:7px 10px;font-size:13.5px;color:var(--sub)}')
    body = SB + ('<div class="§-nv">' + ic('zurueck', 20) + 'Versicherung</div><div class="§-az">VER-07 · ABGELEGT 14.12.2026</div>'
                 '<div class="§-t">Hausrat Nordstern</div><div class="§-s">Police · Ganzer Haushalt · 3 Seiten</div>'
                 '<div class="§-fr"><b>Kündbar bis 30.09.2027</b><span>in 290 Tagen · Erinnerung am 02.09.2027 ✓</span>'
                 f'<div class="§-q">{QUOTE} – S. 2</div></div><div class="§-pp">' +
                 ''.join(f'<div style="position:relative">{thumb(7)}<em>{i}</em></div>' for i in (1, 2, 3)) +
                 '</div><div class="§-ox"><small>ERKANNTER TEXT · SEITE 1</small>Nordstern Versicherung AG · Hausratversicherung Nr. HR-4471-208 · '
                 'Versicherungsnehmer Tobias und Jana Berger, Lindenstraße 12 …</div>'
                 '<div style="padding:12px 20px 0"><div class="§-bt">' + ic('teilen', 22, 2) + 'Als PDF teilen</div></div>'
                 '<div class="§-row"><span>Erinnerung ändern</span><span>Mappe ändern</span><span>Suchen</span></div>'
                 '<div class="§-ki">Mit KI auslesen (freiwillig) – schickt nur die gewählte Seite, vorher schwärzen möglich ›</div>')
    body += tab('akte')
    return ph(p, body, css)


def dok_randnotiz():
    p = 'd3'
    css = TAB_CSS + BTN + ('.§-pg{position:absolute;left:20px;width:250px;top:100px;height:470px;background:var(--card);border:1px solid var(--hair);padding:26px 18px;'
                           'display:flex;flex-direction:column;gap:9px}.§-pg i{height:3px;background:var(--hair)}.§-pg mark{height:14px;background:var(--tint);border:2px solid var(--warn)}'
                           '.§-nt{position:absolute;left:280px;right:12px;top:262px;border-top:2px solid var(--warn);padding-top:6px;font-size:14px;line-height:1.35}'
                           '.§-nt b{display:block;font-size:16px;color:var(--warn)}.§-ln{position:absolute;left:268px;width:14px;top:262px;border-top:2px solid var(--warn)}'
                           '.§-sd{position:absolute;left:280px;right:12px;top:110px;font-family:var(--font-num);font-size:12px;color:var(--sub);line-height:1.6}')
    body = SB + ('<div style="padding:0 20px"><span style="font-size:14px;color:var(--sub)">‹ Versicherung</span><div style="font-family:var(--font-head);'
                 'font-size:28px;font-weight:800">Hausrat Nordstern</div></div>'
                 '<div class="§-pg">' + '<i></i>' * 10 + '<mark></mark>' + '<i></i>' * 12 + '</div>'
                 '<div class="§-sd">SEITE 2 / 3<br>VER-07<br>14.12.2026</div><div class="§-ln"></div>'
                 '<div class="§-nt"><b>Frist hier gefunden</b>kündbar bis 30.09.2027<br>Erinnerung 02.09. ✓</div>'
                 '<div style="position:absolute;left:20px;right:20px;top:592px"><div class="§-bt">Als PDF teilen</div>'
                 '<div style="display:flex;justify-content:space-between;font-size:14.5px;margin-top:10px"><span>‹ Seite 1</span><span>Text zeigen</span><span>Seite 3 ›</span></div></div>')
    body += tab('akte')
    return ph(p, body, css)


def dok_text():
    p = 'd4'
    css = TAB_CSS + THUMB_CSS + ('.§-pp{display:flex;gap:6px;padding:8px 20px}.§-pp .§-th{width:34px;height:44px;padding:4px}'
                                 '.§-tx{padding:6px 20px;font-size:19px;line-height:1.55}.§-tx mark{background:var(--tint);border-bottom:3px solid var(--warn);color:var(--ink)}'
                                 '.§-tx small{display:block;font-family:var(--font-num);font-size:12px;color:var(--sub);margin-bottom:4px}'
                                 '.§-ac{position:absolute;left:20px;right:20px;bottom:100px;display:flex;gap:10px}.§-ac div{flex:1;height:52px;border:var(--rule) solid var(--line);'
                                 'border-radius:var(--radius);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:15.5px}')
    body = SB + ('<div style="padding:0 20px;display:flex;justify-content:space-between;align-items:baseline"><b style="font-family:var(--font-head);font-size:26px">Hausrat Nordstern</b>'
                 '<span style="font-size:14px">Aa+</span></div><div class="§-pp">' + thumb(4) + thumb(4) + thumb(4) + '</div>'
                 '<div class="§-tx"><small>SEITE 2 · ERKANNTER TEXT</small>&sect; 4 Vertragsdauer. Der Vertrag beginnt am 01.01.2025 und läuft bis 31.12.2027. '
                 'Er verlängert sich um ein Jahr, wenn er nicht <mark>spätestens drei Monate vor Ablauf</mark> gekündigt wird.<br><br>'
                 '<b>Frist daraus: kündbar bis 30.09.2027</b> · Erinnerung am 02.09. ✓</div>'
                 '<div class="§-ac"><div>Vorlesen</div><div style="background:var(--ac);color:var(--onac);border-color:var(--ac)">PDF teilen</div></div>')
    body += tab('akte')
    return ph(p, body, css)


def dok_reiter():
    p = 'd5'
    css = TAB_CSS + BTN + ('.§-rt{display:flex;gap:3px;padding:12px 16px 0;border-bottom:var(--rule) solid var(--line)}'
                           '.§-rt span{flex:1;text-align:center;padding:10px 0;border:var(--rule) solid var(--line);border-bottom:0;border-radius:var(--radius) var(--radius) 0 0;'
                           'font-size:15px;font-weight:700;background:var(--card)}.§-rt .on{background:var(--ac2);color:var(--onac)}'
                           '.§-bd{padding:18px 20px}.§-bd h2{margin:0;font-family:var(--font-head);font-size:30px}.§-bd p{font-size:16px;line-height:1.45;margin:8px 0}'
                           '.§-q{font-family:var(--font-num);font-size:13.5px;background:var(--tint);padding:8px 10px;line-height:1.45}')
    body = SB + ('<div style="padding:0 20px"><div style="font-family:var(--font-num);font-size:12px;color:var(--sub)">VER-07</div>'
                 '<div style="font-family:var(--font-head);font-size:28px;font-weight:800">Hausrat Nordstern</div></div>'
                 '<div class="§-rt"><span>Seiten</span><span>Text</span><span class="on">Frist</span><span>Teilen</span></div>'
                 '<div class="§-bd"><h2>30.09.2027</h2><p>letzter Tag zum Kündigen · in 290 Tagen</p>'
                 f'<div class="§-q">{QUOTE}<br>Seite 2, Zeile 14</div><p>Erinnerung: 02.09.2027 und 23.09.2027</p>'
                 '<div class="§-bt" style="margin-top:20px">Erinnerung ändern</div></div>')
    body += tab('akte')
    return ph(p, body, css)


# ---------------- 5 Fristen ----------------
def frist_mf():
    p = 'e1'
    css = MF_TAB_CSS + ('.§-sr{margin:6px 16px;height:40px;background:var(--card);border-radius:var(--radius);display:flex;align-items:center;gap:8px;padding:0 12px;'
                        'color:var(--sub);border:1px solid var(--hair)}.§-so{display:flex;justify-content:space-between;padding:8px 16px;font-size:13px;color:var(--sub)}'
                        '.§-g{display:grid;grid-template-columns:repeat(3,1fr);gap:14px;padding:6px 16px}.§-g div{display:flex;flex-direction:column;align-items:center;gap:6px;font-size:13px}'
                        '.§-g span{width:84px;height:66px;background:var(--tint);border-radius:var(--radius);color:var(--ac);display:flex;align-items:center;justify-content:center}'
                        '.§-g small{color:var(--sub);font-size:11px}.§-no{margin:18px 16px;padding:12px;border:1px dashed var(--hair);font-size:13px;color:var(--sub)}')
    folders = [('Meine Dokumente', 23), ('Ausweise', 3), ('Rechnungen', 14), ('Verträge', 6), ('Auto', 2), ('Neuer Ordner', 0), ('Gesperrt', 4), ('Schule', 5), ('Steuer 2026', 9)]
    body = SB + ('<div style="padding:4px 16px"><b style="font-size:24px">Dateien</b></div><div class="§-sr">' + ic('lupe', 18) + 'Suchen</div>'
                 '<div class="§-so"><span>Zuletzt geändert ▾</span><span>Raster · Liste</span></div><div class="§-g">' +
                 ''.join(f'<div><span>{ic("notfall", 30)}</span>{n}<small>{c} Dateien</small></div>' for n, c in folders) +
                 '</div><div class="§-no">Keine Fristen, keine Erinnerungen – Ablaufdaten müsste man selbst im Kalender eintragen.</div>')
    body += mftab(3)
    return ph(p, body, css)


def frist_zeitstrahl():
    p = 'e2'
    css = TAB_CSS + (
        '.§-hd{padding:0 20px 6px;display:flex;justify-content:space-between;align-items:flex-end}.§-hd b{font-family:var(--font-head);font-size:38px;font-weight:800;line-height:1;text-transform:uppercase}'
        '.§-hd span{font-size:13px;color:var(--sub);text-align:right}'
        '.§-ln{position:relative;margin:6px 0 0 20px;padding-left:84px}'
        '.§-ln:before{content:"";position:absolute;left:74px;top:0;bottom:0;border-left:var(--rule) solid var(--line)}'
        '.§-e{position:relative;padding:8px 16px 10px 0}.§-e>i{position:absolute;left:-84px;top:10px;width:62px;font-style:normal;font-family:var(--font-num);font-size:12.5px;'
        'text-align:right;color:var(--sub);line-height:1.25}.§-e>i b{display:block;font-size:15px;color:var(--ink)}'
        '.§-e>u{position:absolute;left:-15px;top:14px;width:10px;height:10px;background:var(--bg);border:var(--rule) solid var(--line);transform:rotate(45deg)}'
        '.§-e>strong{display:block;font-size:17px}.§-e small{display:block;font-size:13.5px;color:var(--sub);margin-top:2px}'
        '.§-e q{display:block;font-family:var(--font-num);font-size:12px;border-left:3px solid var(--ac2);padding-left:7px;margin-top:4px;quotes:none}'
        '.§-e.hot>u{background:var(--warn);border-color:var(--warn)}.§-e.hot>strong{color:var(--warn)}'
        '.§-gap{font-family:var(--font-num);font-size:11.5px;color:var(--sub);padding:2px 0 4px;border-top:1px dashed var(--hair);border-bottom:1px dashed var(--hair);margin:2px 16px 2px 0}'
        '.§-nk{margin:8px 20px 0;padding:8px 10px;border:var(--rule) dashed var(--warn);font-size:14px}')
    ev = [('Feb', '2027', 'TÜV VW Golf', 'Hauptuntersuchung · in 11 Wochen · erinnert 01.02.', '„Nächste HU 02/27“ Fahrzeugschein', 1),
          ('18.03.', '2027', 'Garantie Waschmaschine endet', 'Kalmo W7 · erinnert 18.02.', '„Garantie 24 Monate ab 18.03.2025“ Kaufbeleg', 0),
          None,
          ('30.09.', '2027', 'Hausrat Nordstern kündbar bis', 'Police · erinnert 02.09.', '„… drei Monate vor Ablauf (31.12.)“ S. 2', 0),
          ('31.10.', '2027', 'Zahnzusatz Alpenmed kündbar bis', 'Gesundheit · erinnert 01.10.', None, 0),
          ('Nov', '2027', 'Reisepass Tobias läuft ab', 'Ausweise · erinnert Aug.', None, 0),
          None,
          ('März', '2029', 'Personalausweis Jana läuft ab', 'Ausweise · erinnert Dez. 2028', None, 0)]
    gaps = iter(['· · · 6 Monate ohne Frist · · ·', '· · · 16 Monate ohne Frist · · ·'])
    body = SB + ('<div class="§-hd"><b>Fristen</b><span>6 Fristen<br>6 Erinnerungen an</span></div>'
                 '<div style="padding:0 20px;font-family:var(--font-num);font-size:12px;color:var(--sub)">HEUTE 14.12.2026 ▾</div><div class="§-ln">')
    for e in ev:
        if e is None:
            body += f'<div class="§-gap">{next(gaps)}</div>'
            continue
        d, y, t, s, q, hot = e
        body += (f'<div class="§-e{" hot" if hot else ""}"><i><b>{d}</b>{y}</i><u></u><strong>{t}</strong><small>{s}</small>'
                 + (f'<q>{q}</q>' if q else '') + '</div>')
    body += '</div><div class="§-nk"><b>Nicht erkannt:</b> Mietvertrag Lindenstraße – bitte Kündigungsfrist eintragen ›</div>'
    body += tab('frist')
    return ph(p, body, css)


def frist_monate():
    p = 'e3'
    css = TAB_CSS + ('.§-mo{display:flex;gap:3px;padding:10px 12px 0;border-bottom:var(--rule) solid var(--line);overflow:hidden}'
                     '.§-mo span{padding:8px 9px;border:var(--rule) solid var(--line);border-bottom:0;border-radius:var(--radius) var(--radius) 0 0;font-size:14px;font-weight:700;'
                     'background:var(--card);text-align:center;line-height:1.1}.§-mo span small{display:block;font-family:var(--font-num);font-size:11px;font-weight:400}'
                     '.§-mo .on{background:var(--ac);color:var(--onac);border-color:var(--ac)}'
                     '.§-it{margin:0 20px;padding:16px 0;border-bottom:1px solid var(--hair)}.§-it b{display:block;font-size:20px}.§-it span{font-size:15px;color:var(--sub)}'
                     '.§-it q{display:block;quotes:none;font-family:var(--font-num);font-size:13px;margin-top:6px;border-left:3px solid var(--ac2);padding-left:8px}')
    mo = [('Dez', ''), ('Jan', ''), ('Feb', '1'), ('Mär', '1'), ('Apr', ''), ('Mai', ''), ('Sep', '1'), ('Okt', '1')]
    body = SB + ('<div style="padding:0 20px"><b style="font-family:var(--font-head);font-size:34px">Fristen 2027</b></div><div class="§-mo">' +
                 ''.join(f'<span class="{"on" if m == "Mär" else ""}">{m}<small>{c or "–"}</small></span>' for m, c in mo) + '</div>'
                 '<div style="padding:16px 20px 0;font-size:13px;font-weight:800;letter-spacing:.08em;color:var(--sub)">MÄRZ 2027 · 1 FRIST</div>'
                 '<div class="§-it"><b>Garantie Waschmaschine endet</b><span>18.03.2027 · in 94 Tagen · Erinnerung 18.02.</span>'
                 '<q>„Garantie 24 Monate ab Kaufdatum 18.03.2025“ – Kaufbeleg Kalmo W7</q></div>'
                 '<div style="padding:16px 20px;font-size:15px;color:var(--sub)">Danach: 30.09. Hausrat Nordstern kündbar bis ›</div>')
    body += tab('frist')
    return ph(p, body, css)


def frist_dringend():
    p = 'e4'
    css = TAB_CSS + ('.§-g{margin:14px 20px 0;border-top:var(--rule) solid var(--line)}.§-g>b{display:flex;justify-content:space-between;padding:8px 0;font-size:13px;'
                     'letter-spacing:.08em;text-transform:uppercase}.§-r{display:flex;justify-content:space-between;gap:10px;padding:9px 0;border-top:1px solid var(--hair);font-size:16px}'
                     '.§-r em{font-style:normal;font-family:var(--font-num);font-size:14px;white-space:nowrap}.§-big .§-r{font-size:19px;font-weight:700}')
    body = SB + '<div style="padding:0 20px"><b style="font-family:var(--font-head);font-size:34px">Fristen</b></div>'
    body += ('<div class="§-g §-big"><b style="color:var(--warn)">Bald · unter 100 Tagen<span>2</span></b>'
             '<div class="§-r">TÜV VW Golf<em>02/2027</em></div><div class="§-r">Garantie Waschmaschine<em>18.03.</em></div></div>'
             '<div class="§-g"><b>2027<span>3</span></b><div class="§-r">Hausrat Nordstern kündbar bis<em>30.09.</em></div>'
             '<div class="§-r">Zahnzusatz Alpenmed kündbar bis<em>31.10.</em></div><div class="§-r">Reisepass Tobias<em>11/2027</em></div></div>'
             '<div class="§-g"><b>Später<span>1</span></b><div class="§-r">Personalausweis Jana<em>03/2029</em></div></div>'
             '<div style="margin:16px 20px;font-size:14px;color:var(--sub)">Jede Frist zeigt beim Antippen die Stelle im Papier.</div>')
    body += tab('frist')
    return ph(p, body, css)


def frist_jahresband():
    p = 'e5'
    css = TAB_CSS + ('.§-yr{display:flex;margin:12px 20px 0;border:var(--rule) solid var(--line)}.§-yr div{flex:1;height:96px;border-left:1px solid var(--hair);position:relative;'
                     'font-family:var(--font-num);font-size:10.5px;text-align:center;padding-top:4px}.§-yr div:first-child{border-left:0}'
                     '.§-yr i{position:absolute;left:3px;right:3px;background:var(--ac2)}.§-yr .w i{background:var(--warn)}'
                     '.§-l{margin:0 20px;padding:11px 0;border-bottom:1px solid var(--hair);display:flex;gap:12px;font-size:16px}'
                     '.§-l em{font-style:normal;font-family:var(--font-num);font-size:13px;width:60px;color:var(--sub)}')
    mon = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D']
    hits = {1: 'w', 2: 'w', 8: '', 9: '', 10: ''}
    body = SB + ('<div style="padding:0 20px"><b style="font-family:var(--font-head);font-size:34px">Fristen</b> <span style="font-family:var(--font-num);color:var(--sub)">2027</span></div>'
                 '<div class="§-yr">' + ''.join(f'<div class="{hits.get(i, "")}">{m}' + (f'<i style="bottom:6px;height:{30 + i * 3}px"></i>' if i in hits else '') + '</div>' for i, m in enumerate(mon)) + '</div>'
                 '<div style="padding:14px 20px 4px;font-size:13px;font-weight:800;letter-spacing:.08em;color:var(--sub)">IN DER REIHE</div>')
    for d, t in [('02/27', 'TÜV VW Golf'), ('18.03.', 'Garantie Waschmaschine'), ('30.09.', 'Hausrat Nordstern kündbar'), ('31.10.', 'Zahnzusatz kündbar'), ('11/27', 'Reisepass Tobias')]:
        body += f'<div class="§-l"><em>{d}</em>{t}</div>'
    body += tab('frist')
    return ph(p, body, css)


# ---------------- 6 Notfallmappe ----------------
def not_mf():
    p = 'f1'
    css = ('.§-hd{display:flex;justify-content:space-between;align-items:center;padding:0 16px;height:48px;font-size:15px}'
           '.§-g{display:grid;grid-template-columns:repeat(3,1fr);gap:12px;padding:10px 16px}.§-g div{height:150px;background:var(--card);border:1px solid var(--hair);position:relative;'
           'padding:16px 10px;display:flex;flex-direction:column;gap:6px}.§-g i{height:2px;background:var(--hair)}'
           '.§-g s{position:absolute;top:6px;right:6px;width:20px;height:20px;border-radius:50%;border:2px solid var(--sub)}.§-g .on s{background:var(--ac);border-color:var(--ac)}'
           '.§-g b{position:absolute;bottom:-20px;left:0;font-size:11px;font-weight:400;color:var(--sub)}'
           '.§-bt{position:absolute;left:16px;right:16px;bottom:34px;height:52px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;'
           'align-items:center;justify-content:center;font-weight:700;font-size:16px}')
    body = SB + '<div class="§-hd"><span>Abbrechen</span><b>PDF zusammenfügen</b><span>Alle</span></div><div class="§-g">'
    for i in range(9):
        on = ' class="on"' if i in (0, 2, 5) else ''
        body += f'<div{on}>' + '<i></i>' * 9 + f'<s></s><b>Dokument {12 - i}</b></div>'
    return ph(p, body + '</div><div class="§-bt">Zusammenfügen (3)</div>', css)


def not_inhalt():
    p = 'f2'
    css = TAB_CSS + BTN + (
        '.§-hd{padding:0 20px}.§-hd b{display:block;font-family:var(--font-head);font-size:36px;font-weight:800;line-height:1;text-transform:uppercase}'
        '.§-hd span{font-size:15px;color:var(--sub)}.§-ls{margin:12px 20px 0;border-top:var(--rule) solid var(--line)}'
        '.§-r{display:flex;align-items:center;gap:12px;padding:8px 0;border-bottom:1px solid var(--hair);font-size:17px}'
        '.§-r s{width:22px;height:22px;border:var(--rule) solid var(--line);flex:none;text-decoration:none;display:flex;align-items:center;justify-content:center}'
        '.§-r.on s{background:var(--ac);border-color:var(--ac);color:var(--onac)}.§-r u{width:6px;height:24px;flex:none}'
        '.§-r em{margin-left:auto;font-style:normal;font-family:var(--font-num);font-size:13px;color:var(--sub)}'
        '.§-pv{margin:14px 20px 0;display:flex;gap:12px}.§-pa{width:150px;height:196px;background:var(--card);border:1px solid var(--line);padding:12px 11px;font-size:9.5px;line-height:1.5;flex:none}'
        '.§-pa b{display:block;font-family:var(--font-head);font-size:14px;line-height:1.1;margin-bottom:6px}.§-pa div{display:flex;justify-content:space-between;border-bottom:1px dotted var(--sub)}'
        '.§-in{font-size:14px;line-height:1.45}.§-in b{font-size:16px}')
    rows = [('Ausweise', 6, '--ac2', 1), ('Gesundheit', 7, '--ac', 1), ('Versicherung', 11, '--warn', 1), ('Wohnen', 9, '--ok', 0), ('Auto', 4, '--sub', 0)]
    body = SB + '<div class="§-hd"><b>Notfallmappe</b><span>Ein PDF für Angehörige, wenn etwas passiert.</span></div><div class="§-ls">'
    for n, c, col, on in rows:
        body += f'<div class="§-r{" on" if on else ""}"><s>{"✓" if on else ""}</s><u style="background:var({col})"></u>{n}<em>{c} Papiere</em></div>'
    body += ('</div><div class="§-pv"><div class="§-pa"><b>Notfallmappe Familie Berger</b>Stand 14.12.2026<br><br>'
             '<div><span>1 Ausweise</span><span>2</span></div><div><span>2 Gesundheit</span><span>9</span></div><div><span>3 Versicherung</span><span>17</span></div>'
             '<div><span>Kontakte</span><span>28</span></div></div><div class="§-in"><b>24 Seiten</b><br>mit Inhaltsverzeichnis und Kontaktblatt.<br><br>'
             'Wird erst beim Teilen erstellt. Nichts landet in einer fremden Wolke.</div></div>'
             '<div style="padding:14px 20px 0"><div class="§-bt">' + ic('teilen', 22, 2) + 'Als PDF teilen</div></div>')
    body += tab('notfall')
    return ph(p, body, css)


def not_fuerwen():
    p = 'f3'
    css = TAB_CSS + BTN + ('.§-o{margin:0 20px;padding:14px 0;border-bottom:1px solid var(--hair);display:flex;justify-content:space-between;align-items:center}'
                           '.§-o b{font-size:19px;display:block}.§-o small{font-size:14px;color:var(--sub)}.§-o.on{border:var(--rule) solid var(--ac);margin:0 12px;padding:14px 8px}')
    body = SB + ('<div style="padding:0 20px 10px"><b style="font-family:var(--font-head);font-size:32px">Notfallmappe</b><br><span style="font-size:16px">Für wen ist sie?</span></div>'
                 '<div class="§-o on"><div><b>Für die Familie</b><small>Ausweise, Gesundheit, Versicherung · 24 S.</small></div>✓</div>'
                 '<div class="§-o"><div><b>Für den Hausarzt</b><small>Gesundheit, Ausweis · 9 S.</small></div>›</div>'
                 '<div class="§-o"><div><b>Für die Nachbarin</b><small>Kontakte, Wohnen · 4 S.</small></div>›</div>'
                 '<div class="§-o"><div><b>Selbst zusammenstellen</b><small>Mappen einzeln wählen</small></div>›</div>'
                 '<div style="position:absolute;left:20px;right:20px;bottom:110px"><div class="§-bt">Als PDF teilen · 24 Seiten</div></div>')
    body += tab('notfall')
    return ph(p, body, css)


def not_deckblatt():
    p = 'f4'
    css = TAB_CSS + BTN + ('.§-pa{margin:6px auto 0;width:250px;height:330px;background:var(--card);border:var(--rule) solid var(--line);padding:22px 20px;font-size:12px;line-height:1.6}'
                           '.§-pa b{display:block;font-family:var(--font-head);font-size:22px;line-height:1.05;margin-bottom:8px}.§-pa div{display:flex;justify-content:space-between;border-bottom:1px dotted var(--sub)}'
                           '.§-ch{display:flex;flex-wrap:wrap;gap:6px;padding:14px 20px 0}.§-ch span{padding:7px 11px;border:var(--rule) solid var(--line);border-radius:var(--radius);font-size:14.5px;font-weight:600}'
                           '.§-ch .on{background:var(--ac);color:var(--onac);border-color:var(--ac)}')
    body = SB + ('<div style="padding:0 20px;font-family:var(--font-head);font-size:28px;font-weight:800">Notfallmappe</div>'
                 '<div class="§-pa"><b>Notfallmappe Familie Berger</b>Stand 14.12.2026 · 24 Seiten<br><br><div><span>1 Ausweise</span><span>2</span></div>'
                 '<div><span>2 Gesundheit</span><span>9</span></div><div><span>3 Versicherung</span><span>17</span></div><div><span>Kontakte</span><span>28</span></div></div>'
                 '<div class="§-ch"><span class="on">Ausweise ✓</span><span class="on">Gesundheit ✓</span><span class="on">Versicherung ✓</span><span>Wohnen</span><span>Auto</span><span>Arbeit</span><span>Garantien</span></div>'
                 '<div style="padding:16px 20px 0"><div class="§-bt">Als PDF teilen</div></div>')
    body += tab('notfall')
    return ph(p, body, css)


def not_regal():
    p = 'f5'
    css = TAB_CSS + SP_CSS + BTN + ('.§-bx{margin:12px 20px 0;border:var(--rule) solid var(--line);border-top:6px solid var(--warn);padding:10px 12px;min-height:150px}'
                                    '.§-bx>b{font-family:var(--font-head);font-size:20px;text-transform:uppercase}.§-bx .§-rg{margin-top:8px;border-bottom:0}')
    sel = [m for m in MAPPEN if m[0] in ('Ausweise', 'Gesundheit', 'Versicherung')]
    rest = [m for m in MAPPEN if m not in sel]
    body = SB + ('<div style="padding:0 20px"><b style="font-family:var(--font-head);font-size:30px">Notfallmappe</b><br><span style="font-size:15px;color:var(--sub)">Rücken antippen, um ihn einzupacken</span></div>'
                 '<div style="padding:12px 20px 0">' + regal(160, rest) + '</div>'
                 '<div class="§-bx"><b>In der Notfallmappe · 24 S.</b>' + regal(160, [(n, c, col, 0) for n, c, col, _ in sel]) + '</div>'
                 '<div style="padding:16px 20px 0"><div class="§-bt">Als PDF teilen</div></div>')
    body += tab('notfall')
    return ph(p, body, css)


# ---------------- 7 Ich ----------------
def ich_mf():
    p = 'g1'
    css = MF_TAB_CSS + ('.§-ac{margin:6px 16px;padding:16px;background:var(--card);border-radius:var(--radius);display:flex;gap:12px;align-items:center}'
                        '.§-ac span{width:52px;height:52px;border-radius:50%;background:var(--tint)}.§-pr{margin:6px 16px;padding:14px 16px;background:var(--ac);color:var(--onac);'
                        'border-radius:var(--radius);font-weight:700;display:flex;justify-content:space-between}'
                        '.§-cl{margin:8px 16px;font-size:13px;color:var(--sub)}.§-cl div{height:6px;background:var(--hair);margin-top:6px}.§-cl i{display:block;width:30%;height:100%;background:var(--ac)}'
                        '.§-r{display:flex;align-items:center;gap:12px;padding:12px 16px;border-bottom:1px solid var(--hair);font-size:15.5px}'
                        '.§-r span{width:34px;height:34px;border-radius:50%;background:var(--tint);color:var(--ac);display:flex;align-items:center;justify-content:center}')
    body = SB + ('<div style="padding:4px 16px"><b style="font-size:24px">Ich</b></div><div class="§-ac"><span></span><div><b>Anmelden / Registrieren</b><br>'
                 '<small style="color:var(--sub)">Dokumente in der Cloud sichern</small></div></div><div class="§-pr">Premium holen<span>›</span></div>'
                 '<div class="§-cl">Cloud-Speicher 60 MB von 200 MB<div><i></i></div></div>')
    for i, t in [('kamera', 'Scan-Einstellungen'), ('akte', 'Dokument-Einstellungen'), ('teilen', 'Synchronisierung'), ('glocke', 'Benachrichtigungen'), ('ich', 'Hilfe & Feedback'), ('mehr', 'Über uns')]:
        body += f'<div class="§-r"><span>{ic(i, 18)}</span>{t}</div>'
    body += mftab(4)
    return ph(p, body, css)


def ich_haushalt():
    p = 'g2'
    css = TAB_CSS + (
        '.§-hd{padding:0 20px}.§-hd small{font-family:var(--font-num);font-size:12px;color:var(--sub)}.§-hd b{display:block;font-family:var(--font-head);font-size:38px;line-height:1;text-transform:uppercase}'
        '.§-lb{padding:16px 20px 6px;font-size:12.5px;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:var(--sub)}'
        '.§-ps{display:flex;gap:6px;padding:0 20px;flex-wrap:wrap}.§-ps span{border:var(--rule) solid var(--line);border-top:6px solid var(--ac2);padding:6px 10px;font-size:16px;font-weight:700}'
        '.§-ps small{display:block;font-size:11.5px;font-weight:400;color:var(--sub)}.§-ps .ad{border-style:dashed;border-top-width:var(--rule);color:var(--sub);font-weight:600}'
        '.§-r{display:flex;justify-content:space-between;align-items:center;margin:0 20px;padding:11px 0;border-bottom:1px solid var(--hair);font-size:16.5px}'
        '.§-r em{font-style:normal;font-size:14px;color:var(--sub)}.§-sw{width:50px;height:30px;background:var(--ok);border-radius:var(--radius);position:relative}'
        '.§-sw i{position:absolute;right:3px;top:3px;width:24px;height:24px;background:var(--bg);border-radius:var(--radius)}'
        '.§-tag{font-size:12px;border:1px solid var(--sub);padding:2px 6px;color:var(--sub)}'
        '.§-st{margin:14px 20px 0;border:3px double var(--ok);padding:8px 12px;font-size:14px;line-height:1.4;transform:rotate(-1deg)}'
        '.§-st b{display:block;font-family:var(--font-head);font-size:17px;text-transform:uppercase;color:var(--ok)}')
    body = SB + ('<div class="§-hd"><small>HAUSHALT BERGER · LINDENSTRASSE 12</small><b>Ich</b></div><div class="§-lb">Personen im Haushalt</div><div class="§-ps">'
                 '<span>Jana<small>14 Papiere</small></span><span style="border-top-color:var(--ok)">Tobias<small>11 Papiere</small></span>'
                 '<span style="border-top-color:var(--warn)">Lea<small>5 Papiere</small></span><span style="border-top-color:var(--sub)">Opa Kurt<small>8 Papiere</small></span>'
                 '<span class="ad">+ Person</span></div><div class="§-lb">Einstellungen</div>'
                 '<div class="§-r">Sperre mit Face ID<span class="§-sw"><i></i></span></div><div class="§-r">Sprache<em>Deutsch ›</em></div>'
                 '<div class="§-r">Sicherung in Ihrer iCloud<span class="§-tag">kommt später</span></div>'
                 '<div class="§-r"><span>Hausakte Voll<br><em>einmalig 19,99 € oder 9,99 €/Jahr</em></span><em>›</em></div>'
                 '<div class="§-r"><em>Gratis: 15 Papiere, 1 Notfallmappe · kein Wasserzeichen</em></div>'
                 '<div class="§-st"><b>Nur auf diesem iPhone</b>54 Papiere, 6 Fristen. Übertragen: nichts. KI-Auslesen nur, wenn Sie es je Papier antippen.</div>')
    body += tab('ich')
    return ph(p, body, css)


def ich_datenschutz():
    p = 'g3'
    css = TAB_CSS + ('.§-big{margin:4px 20px 0;padding:18px;border:var(--rule) solid var(--line);background:var(--card)}.§-big b{display:block;font-family:var(--font-head);font-size:30px;line-height:1.05}'
                     '.§-big p{font-size:15px;margin:8px 0 0;line-height:1.45}.§-big em{font-style:normal;font-family:var(--font-num);font-size:13px;color:var(--sub)}'
                     '.§-r{display:flex;justify-content:space-between;margin:0 20px;padding:12px 0;border-bottom:1px solid var(--hair);font-size:16.5px}.§-r em{font-style:normal;color:var(--sub);font-size:14.5px}')
    body = SB + ('<div style="padding:0 20px 8px;font-family:var(--font-head);font-size:32px;font-weight:800">Ich</div>'
                 '<div class="§-big"><b>Nichts verlässt dieses iPhone.</b><p>Kein Konto, keine Wolke, keine Werbung.</p><p><em>SPEICHER · 54 PAPIERE · 212 MB · ÜBERTRAGEN 0 BYTE</em></p></div>'
                 '<div style="height:12px"></div><div class="§-r">Personen<em>Jana, Tobias, Lea, Kurt ›</em></div><div class="§-r">Face ID<em>an ›</em></div>'
                 '<div class="§-r">Sprache<em>Deutsch ›</em></div><div class="§-r">iCloud-Sicherung<em>später</em></div><div class="§-r">Hausakte Voll<em>19,99 € einmalig ›</em></div>')
    body += tab('ich')
    return ph(p, body, css)


def ich_klingel():
    p = 'g4'
    css = TAB_CSS + ('.§-kl{margin:6px 20px 0;border:var(--rule) solid var(--line);background:var(--card)}.§-kl div{display:flex;justify-content:space-between;align-items:center;'
                     'padding:12px 14px;border-bottom:1px solid var(--hair);font-size:18px;font-weight:700}.§-kl div:last-child{border-bottom:0}'
                     '.§-kl s{width:18px;height:18px;border:var(--rule) solid var(--line);border-radius:50%}'
                     '.§-r{display:flex;justify-content:space-between;margin:0 20px;padding:12px 0;border-bottom:1px solid var(--hair);font-size:16px}.§-r em{font-style:normal;color:var(--sub)}')
    body = SB + ('<div style="padding:0 20px;font-family:var(--font-head);font-size:32px;font-weight:800">Haushalt</div>'
                 '<div class="§-kl"><div>Jana Berger<s></s></div><div>Tobias Berger<s></s></div><div>Lea Berger<s></s></div><div>Kurt Berger<s></s></div></div>'
                 '<div style="height:16px"></div><div class="§-r">Sperre mit Face ID<em>an</em></div><div class="§-r">Sprache<em>Deutsch</em></div>'
                 '<div class="§-r">Sicherung iCloud<em>später</em></div><div class="§-r">Kauf<em>Hausakte Voll</em></div><div class="§-r">Datenschutz<em>alles lokal</em></div>')
    body += tab('ich')
    return ph(p, body, css)


def ich_plan():
    p = 'g5'
    css = TAB_CSS + ('.§-r{display:grid;grid-template-columns:40px 1fr auto;margin:0 20px;padding:12px 0;border-bottom:1px solid var(--hair);font-size:16.5px;align-items:baseline}'
                     '.§-r i{font-style:normal;font-family:var(--font-num);font-size:13px;color:var(--sub)}.§-r em{font-style:normal;font-size:14px;color:var(--sub)}')
    body = SB + '<div style="padding:0 20px 10px;font-family:var(--font-head);font-size:32px;font-weight:800">Ich</div>'
    for n, t, v in [('A1', 'Personen', '4'), ('A2', 'Face-ID-Sperre', 'an'), ('A3', 'Sprache', 'Deutsch'), ('A4', 'Erinnerungen', '4 Wochen vorher'),
                    ('B1', 'Sicherung iCloud', 'später'), ('B2', 'Hausakte Voll', '19,99 €'), ('C1', 'Datenschutz', 'lokal'), ('C2', 'Hilfe', '')]:
        body += f'<div class="§-r"><i>{n}</i>{t}<em>{v}</em></div>'
    body += tab('ich')
    return ph(p, body, css)
