from common import *

# ---------- 4 Treffen (angenommene Treffen, Chat nur mit Termin, Ablauf 48 Std., Begleiter) ----------


def m():
    c = "d4m"
    tc, th = mtab(c, 3)
    css = tc + ('& .sr{margin:6px 16px 12px;background:var(--card);border-radius:10px;padding:10px 12px;color:var(--sub);display:flex;gap:8px;align-items:center}'
                '& h3{margin:0 16px 10px;font-size:16px;color:var(--warn)}& .nm{display:flex;gap:12px;padding:0 16px 16px}& .nm div{text-align:center;font-size:13px;font-weight:600}'
                '& .nm .pf{border-radius:12px;display:block;margin-bottom:4px}& .ms{display:flex;gap:12px;align-items:center;padding:10px 16px}& .ms .pf{border-radius:50%}& .ms p{flex:1;border-bottom:1px solid var(--hair);padding-bottom:12px}& .ms small{display:block;color:var(--sub);font-size:14px}')
    msg = [("Lena", "Haha, ja das kenne ich"), ("Sarah", "Hey! Wie war dein Wochenende?"), ("Julia", "Du hast ein Match mit Julia."), ("Anna", "Okay, schreib mir einfach :)"), ("Kathi", "Wo genau wohnst du?")]
    body = (SB + '<div class="r" style="justify-content:space-between;padding:4px 16px"><div style="width:96px;height:22px;background:var(--hair);border-radius:4px"></div>' + I("schild", 24) + '</div>'
            f'<div class="sr">{I("regler", 18)} Suche nach {len(msg)} Matches</div><h3>Neue Matches</h3>'
            '<div class="nm">' + "".join(f'<div>{P(76)}{n}</div>' for n in ["Mia", "Clara", "Eva", "Tina"]) + '</div><h3>Nachrichten</h3>'
            + "".join(f'<div class="ms">{P(64, "50%")}<p><b>{n}</b><small>{t}</small></p></div>' for n, t in msg) + th)
    return dict(name="So macht es der Marktführer (Tinder)", marke="marktfuehrer",
                text="Nachzeichnung: Reiter „Chats“ mit Suchfeld, Reihe „Neue Matches“ mit Fotos und Nachrichtenliste mit runden Fotos. Chat ohne Termin, unbegrenzt.",
                html=wrap(c, css, body))


def v_naechstes():
    c = "d4n"
    tc, th = tab(c, 3)
    css = tc + ('& .lb{margin:4px 16px 0;font-size:12px;font-weight:700;letter-spacing:.08em;color:var(--sub)}'
                '& .big{margin:2px 16px 0;display:flex;gap:12px;align-items:flex-end}& .big .n{font-size:50px;line-height:.95}& .big .d{font-family:var(--font-head);font-size:24px;line-height:1.05}'
                '& .tt{margin:6px 16px 0;font-family:var(--font-head);font-size:21px;line-height:1.15}& .wh{margin:6px 16px 0;display:flex;gap:6px;align-items:center;font-size:13px;color:var(--sub)}'
                '& .ac{display:flex;margin:10px 16px 0;border-top:var(--rule) solid var(--line);border-bottom:1px solid var(--line)}'
                '& .ac span{flex:1;display:flex;gap:5px;align-items:center;justify-content:center;padding:10px 0;font-size:13px;font-weight:700;border-right:1px solid var(--hair)}& .ac span:last-child{border:0}& .ac .p{background:var(--ac);color:var(--onac);flex:1.7}'
                '& .bg{margin:6px 16px 0;font-size:12.5px;color:var(--sub);display:flex;gap:5px;align-items:center}'
                '& .ch{margin:12px 16px 0;border:1px solid var(--line);background:var(--card);border-radius:var(--radius)}'
                '& .chh{display:flex;justify-content:space-between;padding:7px 10px;font-size:12px;border-bottom:1px solid var(--hair)}'
                '& .m{margin:7px 10px;padding:7px 10px;font-size:14px;max-width:250px;background:var(--bg);border-radius:var(--radius)}& .m.me{margin-left:auto;background:var(--tint)}'
                '& .in{border-top:1px solid var(--hair);padding:8px 10px;color:var(--sub);font-size:14px}'
                '& .lt{margin:10px 16px 0;display:flex;gap:10px;align-items:center;font-size:13.5px;border-top:1px solid var(--hair);padding-top:8px}& .lt .n{font-size:16px;flex:none;white-space:nowrap}')
    body = (SB + '<div class="lb">NÄCHSTES TREFFEN · ZUGESAGT</div>'
            '<div class="big"><div class="n">15:00</div><div class="d">Samstag<br>19. Dez.</div></div>'
            '<div class="tt">Flohmarkt Naschmarkt, danach Melange im Café Sperl</div>'
            f'<div class="wh">{P(20)}mit Mara, 34 · echt geprüft · Wieden</div>'
            f'<div class="ac"><span class="p">{I("teilen", 16, 2)}An Vertrauensperson</span><span>{I("kreuz", 15, 2)}Absagen</span><span>{I("flagge", 15)}Melden</span></div>'
            f'<div class="bg">{I("glocke", 14)}Um 17:00 fragt dich dein iPhone, ob alles gut ist.</div>'
            f'<div class="ch"><div class="chh"><b class="r" style="gap:4px">{I("chat", 14)}Gespräch zum Treffen</b><span class="s">schließt Mo 21.12., 15:00</span></div>'
            '<div class="m">Treffen wir uns beim Kameras-Stand? Ich trag eine grüne Mütze.</div><div class="m me">Passt! Ich bin ab 14:50 da.</div>'
            '<div class="in">Nachricht an Mara …</div></div>'
            f'<div class="lt"><span class="n">Fr 18:00</span><span style="flex:1">Eislaufen Rathausplatz · Sophie</span><span class="s r" style="gap:3px;font-size:12px">{I("schloss", 13)}wartet</span></div>'
            + th)
    return dict(name="Nächstes Treffen groß, Gespräch darunter", marke="empfehlung",
                text="Oben das nächste Treffen mit riesiger Uhrzeit und Datum, die Person nur eine Zeile. Darunter eine Linienleiste: An Vertrauensperson teilen (Hauptknopf), Absagen, Melden – je ein Tipp. Das Gespräch hängt am Treffen und zeigt, wann es schließt; noch nicht zugesagte Treffen haben ein Schloss.",
                html=wrap(c, css, body))


def v_tabelle():
    c = "d4t"
    tc, th = tab(c, 3)
    css = tc + ('& h1{margin:4px 14px 10px;font-family:var(--font-head);font-size:28px}'
                '& .hd,& .rw{display:grid;grid-template-columns:64px 1fr 86px;gap:8px;margin:0 14px;padding:9px 0;border-bottom:1px solid var(--hair);align-items:center}'
                '& .hd{border-bottom:var(--rule) solid var(--line);font-size:11px;font-weight:700;letter-spacing:.1em;color:var(--sub);padding:4px 0}'
                '& .rw .n{font-size:16px;line-height:1.1}& .rw b{display:block;font-size:15px}& .rw small{font-size:12px;color:var(--sub)}'
                '& .tg{font-size:11.5px;font-weight:700;padding:3px 6px;border:1px solid currentColor;text-align:center;border-radius:var(--radius)}'
                '& .op{background:var(--tint)}& .xp{margin:0 14px;padding:10px;border:1px solid var(--line);border-top:0;background:var(--card);font-size:14px}'
                '& .xp p{margin-bottom:6px}& .xp .s{font-size:12px}')
    body = (SB + '<h1>Treffen</h1><div class="hd"><span>WANN</span><span>WAS · MIT WEM</span><span>STATUS</span></div>'
            '<div class="rw op"><span class="n">Sa 19.<br>15:00</span><span><b>Flohmarkt Naschmarkt</b><small>Mara, 34 · Wieden</small></span><span class="tg" style="color:var(--ok)">zugesagt</span></div>'
            f'<div class="xp"><p>„Ich trag eine grüne Mütze.“ <span class="s">– Mara, 10:12</span></p><div class="r" style="justify-content:space-between"><span class="s">Gespräch offen bis Mo 15:00</span><b class="r" style="gap:4px;color:var(--ac)">{I("teilen", 15, 2)}Teilen</b></div></div>'
            '<div class="rw"><span class="n">Fr 18.<br>18:00</span><span><b>Eislaufen Rathausplatz</b><small>Sophie, 29</small></span><span class="tg" style="color:var(--sub)">wartet</span></div>'
            '<div class="rw"><span class="n">So 20.<br>11:00</span><span><b>Prater Hauptallee</b><small>3 Bewerbungen auf deinen Plan</small></span><span class="tg" style="color:var(--ac)">auswählen</span></div>'
            '<div class="rw" style="opacity:.55"><span class="n">Sa 12.<br>19:00</span><span><b>Kino Breitensee</b><small>Gespräch geschlossen</small></span><span class="tg">vorbei</span></div>'
            + th)
    return dict(name="Fahrplan-Tabelle der Treffen", marke="",
                text="Alle Treffen als Tabelle WANN · WAS/MIT WEM · STATUS; das zugesagte Treffen ist aufgeklappt mit der letzten Nachricht, Ablaufzeit und „Teilen“. Bewerbungen auf eigene Pläne stehen als „auswählen“ dazwischen.",
                html=wrap(c, css, body))


def v_chat():
    c = "d4c"
    css = ('& .pin{margin:4px 12px 0;border:var(--rule) solid var(--line);background:var(--card);border-radius:var(--radius);padding:10px 12px;display:flex;gap:10px;align-items:center}'
           '& .pin .n{font-size:26px;line-height:1}& .pin b{display:block;font-size:14px}& .pin small{font-size:12px;color:var(--sub)}'
           '& .tm{margin:8px 12px 0;height:6px;background:var(--hair);position:relative}& .tm i{position:absolute;left:0;top:0;bottom:0;width:62%;background:var(--ac)}'
           '& .tl{margin:4px 12px 0;font-size:12px;color:var(--sub);display:flex;justify-content:space-between}'
           '& .m{margin:10px 12px 0;padding:9px 12px;max-width:270px;background:var(--card);border:1px solid var(--hair);border-radius:var(--radius);font-size:15px}& .me{margin-left:auto;background:var(--ac);color:var(--onac);border-color:var(--ac)}'
           '& .sy{margin:14px 12px 0;text-align:center;font-size:12px;color:var(--sub)}'
           '& .in{position:absolute;left:12px;right:12px;bottom:30px;display:flex;gap:8px}& .in span{flex:1;border:1px solid var(--line);padding:12px;border-radius:var(--radius);color:var(--sub)}& .in b{background:var(--ac);color:var(--onac);padding:12px 14px;border-radius:var(--radius)}')
    body = (SB + f'<div class="r" style="padding:2px 12px;gap:8px">{I("zurueck", 22, 2)}{P(28, "50%")}<b>Mara</b><span class="s" style="margin-left:auto">{I("teilen", 20)}</span></div>'
            f'<div class="pin">{I("tasse", 26)}<div style="flex:1"><b>Flohmarkt Naschmarkt → Melange</b><small>Wieden · zugesagt</small></div><div style="text-align:right"><div class="n">15:00</div><small>Sa 19.</small></div></div>'
            '<div class="tm"><i></i></div><div class="tl"><span>Gespräch offen</span><span>schließt 48 Std. nach dem Treffen</span></div>'
            '<div class="sy">Mara hat zugesagt · Do 17.12.</div>'
            '<div class="m">Danke für deinen Satz mit den Kameras – das hat mich überzeugt.</div>'
            '<div class="m me">Freut mich! Ich bin ab 14:50 bei der U4.</div><div class="m">Ich trag eine grüne Mütze.</div>'
            '<div class="sy">Nach dem Treffen könnt ihr beide verlängern.</div>'
            '<div class="in"><span>Nachricht …</span><b>Senden</b></div>')
    return dict(name="Gespräch mit Termin-Kopf", marke="",
                text="Das Gespräch füllt den Bildschirm, oben angeheftet der Termin mit Uhrzeit und ein Ablaufbalken bis 48 Std. nach dem Treffen; Teilen oben rechts.",
                html=wrap(c, css, body))


def v_begleiter():
    c = "d4b"
    css = ('& h1{margin:6px 16px 4px;font-family:var(--font-head);font-size:28px;line-height:1.1}& .sub{margin:0 16px;font-size:14px;color:var(--sub)}'
           '& .pv{margin:14px 16px 0;border:1px dashed var(--line);padding:12px;font-size:14.5px;background:var(--card);border-radius:var(--radius)}'
           '& .lb{margin:16px 16px 6px;font-size:12px;font-weight:700;letter-spacing:.08em;color:var(--sub)}'
           '& .rw{display:flex;justify-content:space-between;align-items:center;margin:0 16px;padding:12px 0;border-bottom:1px solid var(--hair);font-size:15px}'
           '& .sw{width:46px;height:26px;border:2px solid var(--line);position:relative;border-radius:var(--radius)}& .sw i{position:absolute;right:2px;top:2px;width:18px;height:18px;background:var(--ac);border-radius:var(--radius)}'
           '& .bt{position:absolute;left:16px;right:16px;bottom:96px;background:var(--ac);color:var(--onac);padding:15px;text-align:center;font-weight:700;border-radius:var(--radius);display:flex;gap:8px;justify-content:center}'
           '& .b2{position:absolute;left:16px;right:16px;bottom:36px;border:1px solid var(--line);padding:14px;text-align:center;font-weight:700;border-radius:var(--radius)}')
    body = (SB + f'<div class="r" style="padding:2px 16px">{I("zurueck", 22, 2)}</div><h1>Jemand soll Bescheid wissen</h1>'
            '<div class="sub">Für Sa 19.12., 15:00 · Flohmarkt Naschmarkt</div>'
            '<div class="pv">„Ich treffe Mara (34) am Sa 19.12. um 15:00 am Naschmarkt, Wieden, danach Café Sperl. Ich melde mich bis 17:00.“</div>'
            '<div class="lb">ERINNERUNG AUF DIESEM IPHONE</div>'
            '<div class="rw"><span>Nachfragen, ob alles gut ist</span><span class="sw"><i></i></span></div>'
            '<div class="rw"><span>Um</span><b class="n">17:00</b></div>'
            '<div class="rw"><span>Vertrauensperson</span><span class="s">wählst du beim Teilen</span></div>'
            '<div class="s" style="margin:10px 16px;font-size:12.5px">Die Nachricht geht über das Teilen-Menü (z. B. Nachrichten, Signal). Deine Vertrauensperson braucht kein Konto.</div>'
            f'<div class="bt">{I("teilen", 18, 2)}Teilen …</div><div class="b2">Ich bin gut angekommen</div>')
    return dict(name="Treffen-Begleiter zuerst", marke="",
                text="Der Bildschirm „Jemand soll Bescheid wissen“: fertiger Text zum Teilen, Rückfrage-Erinnerung um 17:00 auf dem Gerät, großer Teilen-Knopf und „Ich bin gut angekommen“.",
                html=wrap(c, css, body))


def varianten():
    return [m(), v_naechstes(), v_tabelle(), v_chat(), v_begleiter()]
