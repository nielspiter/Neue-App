from common import *

# ---------- 5 Echtheits-Prüfung per Selfie (Ergebnis mit Sicherheitsstufe, nie „Fake“) ----------


def m():
    c = "e5m"
    css = ('& .x{padding:6px 18px}& .il{margin:60px auto 0;width:200px;height:200px;border-radius:50%;background:var(--hair);display:flex;align-items:center;justify-content:center;position:relative}'
           '& .ck{position:absolute;right:10px;bottom:14px;width:52px;height:52px;border-radius:50%;background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center}'
           '& h1{text-align:center;font-size:28px;font-weight:800;margin:40px 24px 10px}& p{text-align:center;color:var(--sub);margin:0 32px;font-size:16px}'
           '& .bt{position:absolute;left:24px;right:24px;bottom:60px;background:var(--ac);color:var(--onac);border-radius:30px;padding:17px;text-align:center;font-weight:800;font-size:17px}'
           '& .ft{position:absolute;left:24px;right:24px;bottom:24px;text-align:center;font-size:13px;color:var(--sub)}')
    body = (SB + f'<div class="x">{I("kreuz", 24, 2)}</div><div class="il">{P(150, "50%")}<span class="ck">{I("haken", 30, 3)}</span></div>'
            '<h1>Bist du es wirklich?</h1><p>Mach ein Video-Selfie und zeig allen, dass du echt bist. Verifizierte Profile bekommen mehr Matches.</p>'
            '<div class="bt">Weiter</div><div class="ft">Mehr erfahren</div>')
    return dict(name="So macht es der Marktführer (Tinder)", marke="marktfuehrer",
                text="Nachzeichnung: zentrierte runde Abbildung mit blauem Haken, Titel „Bist du es wirklich?“, Werbesatz „mehr Matches“, runder Pillen-Knopf „Weiter“. Ergebnis nur Haken oder nichts.",
                html=wrap(c, css, body))


def v_protokoll():
    c = "e5p"
    css = ('& h1{margin:2px 16px 0;font-family:var(--font-head);font-size:28px;font-weight:400}& .dt{margin:2px 16px 0;font-size:12px;color:var(--sub);letter-spacing:.06em;font-weight:700}'
           '& .cmp{display:flex;gap:6px;margin:14px 16px 0;align-items:flex-end}& .cmp div{text-align:center;font-size:11px;color:var(--sub)}& .cmp .pf{display:block;margin-bottom:3px}'
           '& .eq{font-family:var(--font-num);font-size:22px;padding:0 2px 26px}& .st{margin:16px 16px 0;display:flex;gap:12px;align-items:center}'
           '& .stp{border:3px solid var(--ok);color:var(--ok);padding:6px 12px;transform:rotate(-4deg);font-weight:800;letter-spacing:.06em;font-size:18px;line-height:1.1}& .stp small{display:block;font-size:11px;letter-spacing:.04em;font-weight:700}'
           '& .lv{margin:16px 16px 0}& .lv .lb{font-size:12px;font-weight:700;letter-spacing:.08em;color:var(--sub);margin-bottom:5px}& .sc{display:flex;border:1px solid var(--line)}'
           '& .sc span{flex:1;text-align:center;padding:7px 0;font-size:13px;border-right:1px solid var(--line)}& .sc span:last-child{border:0}& .sc .on{background:var(--ok);color:var(--onac);font-weight:700}'
           '& .wy{margin:14px 16px 0;border-top:var(--rule) solid var(--line)}& .wy div{display:flex;gap:8px;padding:8px 0;border-bottom:1px solid var(--hair);font-size:14px}'
           '& .ft{margin:12px 16px 0;font-size:12px;color:var(--sub)}& .bt{position:absolute;left:16px;right:16px;bottom:34px;display:flex;gap:10px}& .bt span{flex:1;padding:14px;text-align:center;font-weight:700;border-radius:var(--radius)}')
    body = (SB + f'<div class="r" style="padding:2px 16px">{I("zurueck", 22, 2)}</div><h1>Echtheits-Prüfung</h1><div class="dt">ERGEBNIS VOM 14.12.2026, 18:42</div>'
            f'<div class="cmp"><div>{P(78)}Selfie</div><div class="eq">=</div><div>{P(56)}Foto 1 ✓</div><div>{P(56)}Foto 2 ✓</div><div style="opacity:.5">{P(56)}Foto 3 –</div><div>{P(56)}Foto 4 ✓</div></div>'
            '<div class="st"><div class="stp">ECHT GEPRÜFT<small>gültig bis 14.06.2027</small></div><div style="font-size:13.5px">Andere sehen auf deinen Plänen das Zeichen „echt“.</div></div>'
            '<div class="lv"><div class="lb">SICHERHEITSSTUFE</div><div class="sc"><span>niedrig</span><span>mittel</span><span class="on">hoch</span></div></div>'
            '<div class="wy">'
            f'<div>{I("haken", 18, 2.2)}Gesicht passt zu Foto 1, 2 und 4.</div>'
            f'<div>{I("gruppe", 18)}Foto 3 ist ein Gruppenbild und wurde nicht verglichen.</div>'
            f'<div>{I("licht", 18)}Kein starker Filter erkannt, Licht gut.</div></div>'
            '<div class="ft">Die Foto-KI kann sich irren. Das Selfie wird nach der Prüfung gelöscht und nie gezeigt.</div>'
            '<div class="bt"><span style="border:1px solid var(--line)">Neues Selfie</span><span style="background:var(--ac);color:var(--onac)">Fertig</span></div>')
    return dict(name="Prüf-Protokoll mit Stempel", marke="empfehlung",
                text="Wie ein Prüfprotokoll: Datum, Selfie = Foto 1/2/4 (Gruppenbild ausgenommen), schräger Stempel „Echt geprüft“ mit Gültigkeit, Sicherheitsstufe als dreiteilige Skala, Begründung in drei Zeilen und ein ehrlicher Satz, dass die KI sich irren kann.",
                html=wrap(c, css, body))


def v_sucher():
    c = "e5s"
    css = ('& {background:var(--ink);color:var(--bg)}& .vf{position:absolute;left:0;right:0;top:90px;height:520px;background:var(--sub)}'
           '& .ov{position:absolute;left:75px;top:50px;width:240px;height:320px;border:3px solid var(--bg);border-radius:50%}'
           '& .cn{position:absolute;width:30px;height:30px;border:3px solid var(--ac)}'
           '& .ti{position:absolute;left:16px;right:16px;top:50px;display:flex;justify-content:space-between;font-size:14px}'
           '& .hn{position:absolute;left:16px;right:16px;top:626px;font-size:16px}& .hn b{font-family:var(--font-head);font-size:22px;display:block}'
           '& .sh{position:absolute;left:50%;bottom:44px;margin-left:-40px;width:80px;height:80px;border:4px solid var(--bg);border-radius:var(--radius);padding:6px}& .sh i{display:block;width:100%;height:100%;background:var(--ac);border-radius:var(--radius)}')
    body = (f'<div class="ti"><span>{I("kreuz", 22, 2)}</span><span class="n">Schritt 1 von 2</span></div>'
            f'<div class="vf"><div class="ov"></div>'
            '<span class="cn" style="left:40px;top:20px;border-right:0;border-bottom:0"></span><span class="cn" style="right:40px;top:20px;border-left:0;border-bottom:0"></span>'
            '<span class="cn" style="left:40px;bottom:20px;border-right:0;border-top:0"></span><span class="cn" style="right:40px;bottom:20px;border-left:0;border-top:0"></span></div>'
            '<div class="hn"><b>Gesicht ins Oval</b>Licht von vorn, ohne Sonnenbrille. Danach drehst du den Kopf einmal langsam nach links.</div>'
            '<div class="sh"><i></i></div>')
    return dict(name="Sucher mit Oval", marke="",
                text="Vollbild-Kamera mit Oval und Eckmarken, Anleitung in zwei Sätzen, eckiger Auslöser; das Ergebnis folgt auf dem nächsten Bildschirm.",
                html=wrap(c, css, body))


def v_nicht():
    c = "e5n"
    css = ('& .hd{margin:8px 16px 0;border-left:6px solid var(--ac2);padding:4px 0 4px 12px}& .hd b{font-family:var(--font-head);font-size:27px;line-height:1.1;display:block}'
           '& .hd p{font-size:14px;color:var(--sub);margin-top:4px}& .lv{margin:18px 16px 0;display:flex;align-items:center;gap:10px;font-size:14px}'
           '& .bar{flex:1;display:flex;gap:3px}& .bar i{flex:1;height:10px;background:var(--hair)}& .bar i.on{background:var(--ac2)}'
           '& .lst{margin:16px 16px 0}& .lst div{display:flex;gap:10px;padding:10px 0;border-top:1px solid var(--hair)}& .lst b{display:block;font-size:15px}& .lst small{font-size:13px;color:var(--sub)}'
           '& .tp{margin:16px 16px 0;background:var(--card);border:1px solid var(--line);padding:12px;font-size:14px;border-radius:var(--radius)}'
           '& .bt{position:absolute;left:16px;right:16px;bottom:34px;background:var(--ac);color:var(--onac);text-align:center;padding:15px;font-weight:700;border-radius:var(--radius)}')
    body = (SB + f'<div class="r" style="padding:2px 16px">{I("zurueck", 22, 2)}</div>'
            '<div class="hd"><b>Noch nicht bestätigt</b><p>Das heißt nicht, dass etwas falsch ist. Die Foto-KI war sich nur nicht sicher genug.</p></div>'
            '<div class="lv">Sicherheit<div class="bar"><i class="on"></i><i></i><i></i></div><b>niedrig</b></div>'
            '<div class="lst">'
            f'<div>{I("licht", 22)}<p><b>Gegenlicht</b><small>Dein Gesicht ist im Selfie dunkel.</small></p></div>'
            f'<div>{I("kamera", 22)}<p><b>Nur 1 Profilfoto zeigt dich allein</b><small>Zum Vergleich braucht es mindestens 2.</small></p></div></div>'
            '<div class="tp">So klappt es: zum Fenster drehen, Brille ab, Profilfoto mit dir allein ergänzen.</div>'
            '<div class="bt">Neues Selfie aufnehmen</div>')
    return dict(name="Ehrlicher Zwischenstand", marke="",
                text="Zeigt den schwierigen Fall: „Noch nicht bestätigt“ mit Sicherheitsstufe niedrig, zwei Gründe mit Strich-Symbolen und konkretem Rat; nie das Wort „Fake“.",
                html=wrap(c, css, body))


def v_ausweis():
    c = "e5a"
    css = ('& .id{margin:14px 16px 0;border:var(--rule) solid var(--line);background:var(--card);padding:14px;display:flex;gap:14px;border-radius:var(--radius);position:relative}'
           '& .id small{display:block;font-size:10.5px;letter-spacing:.1em;color:var(--sub);font-weight:700;margin-top:6px}& .id b{font-size:17px}'
           '& .sp{position:absolute;right:12px;bottom:12px;width:92px;height:92px;border:3px solid var(--ok);border-radius:50%;color:var(--ok);display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:11px;font-weight:800;transform:rotate(-10deg);text-align:center}'
           '& .ru{margin:18px 16px 0;position:relative;height:46px;border-bottom:2px solid var(--line)}& .ru i{position:absolute;bottom:0;width:1px;height:10px;background:var(--line)}'
           '& .ru b{position:absolute;bottom:-6px;left:84%;width:12px;height:12px;background:var(--ok);transform:rotate(45deg)}& .rl{display:flex;justify-content:space-between;margin:6px 16px 0;font-size:12px;color:var(--sub)}'
           '& h3{margin:20px 16px 4px;font-size:12px;letter-spacing:.08em;color:var(--sub)}& .hs div{display:flex;justify-content:space-between;margin:0 16px;padding:9px 0;border-bottom:1px solid var(--hair);font-size:14px}')
    ticks = "".join(f'<i style="left:{k*10}%"></i>' for k in range(11))
    body = (SB + f'<div class="r" style="padding:2px 16px;justify-content:space-between">{I("zurueck", 22, 2)}<b>Echtheit</b><span></span></div>'
            f'<div class="id">{P(90)}<div><b>Daniel, 37</b><small>STADT</small>Wien<small>GEPRÜFT</small><span class="n">14.12.2026</span></div><div class="sp">ECHT<br>GEPRÜFT<br>12/26</div></div>'
            f'<div class="ru">{ticks}<b></b></div><div class="rl"><span>niedrig</span><span>mittel</span><span>hoch · 84 von 100</span></div>'
            '<h3>VERLAUF</h3><div class="hs"><div><span>14.12. · Selfie mit 3 Fotos</span><b style="color:var(--ok)">hoch</b></div>'
            '<div><span>02.12. · Selfie mit Gegenlicht</span><span class="s">nicht bestätigt</span></div><div><span>Nächste Prüfung</span><span class="s">spätestens Juni 2027</span></div></div>')
    return dict(name="Ausweis mit Stempel und Lineal", marke="",
                text="Ein kleiner Ausweis mit rundem Stempel, darunter die Sicherheitsstufe als Lineal (84 von 100) und der Verlauf aller Prüfungen.",
                html=wrap(c, css, body))


def varianten():
    return [m(), v_protokoll(), v_sucher(), v_nicht(), v_ausweis()]
