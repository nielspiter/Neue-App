from common import *

# ---------- 2 Plan ansehen + Bewerben ----------
SATZ = "Ich bin fast jeden Samstag am Naschmarkt und kenne den Stand mit den alten Kameras – den zeig ich dir."


def m():
    c = "b2m"
    css = ('& .ph{height:470px;background:var(--sub);position:relative}& .bars{display:flex;gap:4px;padding:52px 10px 0}& .bars i{flex:1;height:3px;border-radius:2px;background:var(--hair)}& .bars i:first-child{background:var(--card)}'
           '& .sil{position:absolute;left:50%;top:110px;margin-left:-90px;opacity:.35}& .in{padding:14px 16px}& .in h2{font-size:30px;font-weight:800}& .in h2 span{font-weight:400}'
           '& .ln{display:flex;gap:6px;align-items:center;font-size:14px;color:var(--sub);margin-top:4px}& .ch{display:flex;flex-wrap:wrap;gap:6px;margin-top:12px}'
           '& .ch span{border:1px solid var(--hair);border-radius:20px;padding:5px 12px;font-size:13px}'
           '& .bt{position:absolute;left:0;right:0;bottom:28px;display:flex;justify-content:center;gap:22px}& .bt b{width:62px;height:62px;border-radius:50%;background:var(--bg);border:2px solid var(--hair);display:flex;align-items:center;justify-content:center}')
    body = (f'<div class="ph"><div class="bars"><i></i><i></i><i></i></div><div class="sil">{P(180, "50%")}</div></div>'
            f'<div class="in"><h2>Lena <span>31</span></h2><div class="ln">{I("ort", 16)} Wohnt in Wien · 3 km entfernt</div>'
            '<div style="margin-top:12px;font-weight:700">Über mich</div><div style="font-size:15px;margin-top:4px">Kaffee, Kletterhalle und schlechte Wortwitze. Swipe right, wenn du Hunde magst.</div>'
            '<div class="ch"><span>Reisen</span><span>Klettern</span><span>Hunde</span><span>Kaffee</span></div></div>'
            f'<div class="bt"><b style="color:var(--warn)">{I("kreuz", 28, 2.6)}</b><b style="color:var(--ac);width:50px;height:50px;margin-top:6px">{I("stern", 22, 2.2)}</b><b style="color:var(--ok)">{I("herz", 28, 2.4)}</b></div>')
    return dict(name="So macht es der Marktführer (Tinder)", marke="marktfuehrer",
                text="Nachzeichnung: Profil-Ansicht mit großem Foto oben, Name/Alter/Entfernung, „Über mich“, Interessen-Pillen und drei runden Knöpfen darüber. Es gibt keinen Plan, nur die Person.",
                html=wrap(c, css, body))


def v_aushang():
    c = "b2a"
    css = ('& .nv{display:flex;justify-content:space-between;align-items:center;padding:2px 14px 6px;font-size:14px}'
           '& .k{padding:6px 16px 0}& .k .d{font-size:12px;font-weight:700;letter-spacing:.08em;color:var(--sub)}& .k .t{font-size:52px;line-height:1}'
           '& .k h1{font-size:27px;line-height:1.12;font-weight:400;margin-top:4px}'
           '& .dl{margin:12px 16px 0;border-top:var(--rule) solid var(--line)}& .dl div{display:flex;gap:10px;padding:7px 0;border-bottom:1px solid var(--hair);font-size:14px}'
           '& .dl span{width:82px;flex:none;color:var(--sub);font-size:12.5px;padding-top:1px}'
           '& .ho{display:flex;gap:10px;align-items:center;margin:10px 16px 0;font-size:13.5px}& .ho b{font-size:14px}'
           '& .ok{color:var(--ac);font-weight:700;font-size:12px;display:inline-flex;gap:2px;align-items:center}'
           '& .lb{margin:14px 16px 4px;display:flex;justify-content:space-between;font-size:13px;font-weight:700}'
           '& .ta{margin:0 16px;border:var(--rule) solid var(--line);background:var(--card);padding:10px 12px;font-size:15.5px;min-height:84px;border-radius:var(--radius)}'
           '& .ta i{display:inline-block;width:2px;height:18px;background:var(--ac);vertical-align:-3px}'
           '& .go{position:absolute;left:16px;right:16px;bottom:62px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:14px;display:flex;justify-content:space-between;align-items:center;font-weight:700;font-size:16px}'
           '& .ft{position:absolute;left:16px;right:16px;bottom:18px;font-size:12px;color:var(--sub);line-height:1.35}')
    body = (SB + f'<div class="nv"><span class="r" style="gap:2px">{I("zurueck", 20, 2)}Wochenblatt</span><span class="r s" style="gap:4px">{I("flagge", 17)}Melden</span></div>'
            '<div class="k"><div class="d">SAMSTAG, 19. DEZEMBER</div><div class="t n">15:00</div>'
            '<h1 class="h">Flohmarkt am Naschmarkt, danach eine Melange im Café Sperl</h1></div>'
            '<div class="dl"><div><span>Stadtteil</span>Wieden, 4. Bezirk</div><div><span>Treffpunkt</span>Genauer Ort nach Zusage</div><div><span>Dauer</span>etwa 2 Stunden · jede/r zahlt selbst</div></div>'
            f'<div class="ho">{P(34)}<div><b>Mara, 34</b> · Grafikerin · ernst gemeint<br><span class="ok">{I("schild", 14)}echt geprüft 12.12.</span> <span class="s">· 3 Sätze lesen ›</span></div></div>'
            f'<div class="lb"><span>Dein Satz an Mara</span><span class="n s">{len(SATZ)} / 200</span></div>'
            f'<div class="ta">{SATZ}<i></i></div>'
            f'<div class="go"><span>Bewerbung senden</span><span style="font-weight:400;font-size:13px">noch 4 diese Woche</span></div>'
            '<div class="ft">Mara sieht deinen Satz und dein Profil. Ein Gespräch öffnet sich erst, wenn sie zusagt.</div>')
    return dict(name="Aushang mit einem Satz", marke="empfehlung",
                text="Oben der Plan wie ein Programmeintrag: Wochentag klein, Uhrzeit sehr groß, Titel in der Zeitungsschrift, darunter Stadtteil/Treffpunkt/Dauer als Haarlinien-Tabelle. Die Person nur als eine Zeile. Unten genau ein Satz mit Zähler 0/200 und ein breiter Knopf mit Kontingent.",
                html=wrap(c, css, body))


def v_karte():
    c = "b2k"
    css = ('& .tk{margin:10px 14px 0;display:flex;background:var(--card);border-radius:var(--radius);position:relative;border:1px solid var(--hair)}'
           '& .stb{width:92px;flex:none;padding:14px 8px;text-align:center;border-right:2px dotted var(--hair)}& .stb b{font-family:var(--font-num);font-size:44px;line-height:1;display:block}'
           '& .stb small{font-size:11px;color:var(--sub);letter-spacing:.1em}& .mn{padding:14px 12px;flex:1}& .mn h2{font-family:var(--font-head);font-size:24px;line-height:1.1;text-transform:uppercase}'
           '& .fs{display:flex;margin-top:10px;border-top:1px solid var(--hair)}& .fs div{flex:1;padding:6px 0 0;font-size:13px}& .fs small{display:block;font-size:10px;color:var(--sub);letter-spacing:.1em}'
           '& .cut{position:absolute;left:84px;width:16px;height:16px;border-radius:50%;background:var(--bg)}'
           '& .who{margin:10px 14px;display:flex;gap:8px;align-items:center;font-size:13px;color:var(--sub)}'
           '& .fld{margin:4px 14px 0;border-bottom:2px solid var(--ac);padding:8px 0;font-size:16px}& .cnt{margin:4px 14px;font-size:12px;color:var(--sub);display:flex;justify-content:space-between}'
           '& .snd{display:inline-block;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:7px 14px;font-weight:700;font-size:14px}'
           '& .kb{position:absolute;left:0;right:0;bottom:0;height:290px;background:var(--hair);padding:8px 3px}& .kr{display:flex;gap:6px;justify-content:center;margin-bottom:11px}& .kr i{width:31px;height:42px;background:var(--card);border-radius:5px;opacity:.85}')
    rows = [10, 9, 7]
    kb = "".join('<div class="kr">' + "<i></i>" * n + '</div>' for n in rows) + '<div class="kr"><i style="width:220px"></i></div>'
    body = (SB + f'<div class="r" style="padding:2px 14px;gap:4px">{I("zurueck", 20, 2)}<b>Plan</b></div>'
            '<div class="tk"><span class="cut" style="top:-9px"></span><span class="cut" style="bottom:-9px"></span><div class="stb"><small>SA</small><b>19</b><small>DEZ</small><div class="n" style="font-size:22px;margin-top:10px">15:00</div></div>'
            '<div class="mn"><h2>Flohmarkt Naschmarkt + Melange</h2><div class="fs"><div><small>BEZIRK</small>Wieden</div><div><small>DAUER</small>2 Std.</div><div><small>PLÄTZE</small>1</div></div></div></div>'
            f'<div class="who">{P(24, "50%")}Ausgehängt von Mara, 34 · echt geprüft</div>'
            f'<div class="fld">{SATZ[:62]}…</div><div class="cnt"><span>{len(SATZ)} / 200 · ein Satz</span><span class="snd">Bewerben</span></div>'
            f'<div class="kb">{kb}</div>')
    return dict(name="Eintrittskarte mit Abriss", marke="",
                text="Der Plan als Karte mit Abschnitt (Tag, Datum, Uhrzeit) und Feldern Bezirk · Dauer · Plätze. Darunter die Gastgeberin klein, dann direkt das Eingabefeld mit Tastatur und kleinem Knopf „Bewerben“.",
                html=wrap(c, css, body))


def v_tabelle():
    c = "b2t"
    css = ('& .tb2{margin:8px 14px 0;border-top:var(--rule) solid var(--line)}& .tb2 div{display:flex;border-bottom:1px solid var(--hair);padding:10px 0;align-items:baseline}'
           '& .tb2 span{width:62px;flex:none;font-size:11px;font-weight:700;letter-spacing:.1em;color:var(--sub)}& .tb2 b{font-size:20px;line-height:1.2}'
           '& .tp{margin:16px 14px 6px;font-size:13px;font-weight:700}& .sg{display:flex;flex-wrap:wrap;gap:6px;margin:0 14px}'
           '& .sg span{border:1px solid var(--line);border-radius:var(--radius);padding:6px 9px;font-size:13px}'
           '& .ed{margin:12px 14px 0;background:var(--card);border-left:4px solid var(--ac);padding:12px;font-size:16px;min-height:96px}'
           '& .bt{position:absolute;left:14px;right:14px;bottom:30px;display:flex;gap:10px}& .bt span{flex:1;text-align:center;padding:14px;border-radius:var(--radius);font-weight:700}')
    body = (SB + f'<div class="r" style="padding:2px 14px;justify-content:space-between">{I("zurueck", 22, 2)}<span class="s" style="font-size:13px">2 von 14 · Wochenblatt</span>{I("flagge", 18)}</div>'
            '<div class="tb2"><div><span>WAS</span><b class="h">Flohmarkt Naschmarkt, danach Melange</b></div>'
            '<div><span>WANN</span><b class="n">Sa 19.12. · 15:00</b></div><div><span>WO</span><b>Wieden</b></div>'
            f'<div><span>WER</span><b class="r" style="gap:8px;font-size:16px">{P(26)}Mara, 34 · echt geprüft</b></div></div>'
            '<div class="tp">Satzanfänge (antippen)</div><div class="sg"><span>Ich kenne …</span><span>Ich bringe …</span><span>Danach zeig ich dir …</span><span>Ich war noch nie …</span></div>'
            f'<div class="ed">Ich war noch nie am Flohmarkt und würde mir von dir einen Stand zeigen lassen.<div class="s n" style="font-size:12px;margin-top:8px;text-align:right">83 / 200</div></div>'
            '<div class="bt"><span style="border:1px solid var(--line)">Merken</span><span style="background:var(--ac);color:var(--onac);flex:2">Satz senden (noch 4)</span></div>')
    return dict(name="Was · Wann · Wo · Wer", marke="",
                text="Der Plan als vierzeilige Steckbrief-Tabelle (Was groß, Wer klein), darunter Satzanfänge zum Antippen und das Satzfeld; unten Merken und „Satz senden (noch 4)“ nebeneinander.",
                html=wrap(c, css, body))


def v_brief():
    c = "b2b"
    css = ('& .pc{margin:12px 14px 0;background:var(--card);border:var(--rule) solid var(--line);border-radius:var(--radius);padding:14px;position:relative;height:560px}'
           '& .mk{position:absolute;right:12px;top:12px;width:86px;height:84px;border:2px dashed var(--line);padding:6px;text-align:center;font-size:10px}'
           '& .mk b{display:block;font-family:var(--font-num);font-size:21px;margin:4px 0}& .q{width:220px;font-size:14px;color:var(--sub)}& .q b{display:block;color:var(--ink);font-family:var(--font-head);font-size:21px;line-height:1.15;margin-top:4px}'
           '& .ln{border-bottom:1px solid var(--hair);min-height:34px;font-size:15.5px;padding-top:9px}& .to{margin-top:22px;font-family:var(--font-head);font-size:22px}'
           '& .bt{position:absolute;left:14px;right:14px;bottom:30px;background:var(--ac);color:var(--onac);text-align:center;padding:15px;border-radius:var(--radius);font-weight:700}')
    body = (SB + f'<div class="r" style="padding:2px 14px;justify-content:space-between">{I("kreuz", 22, 2)}<b>Antwort auf einen Plan</b><span class="s" style="font-size:13px">4 übrig</span></div>'
            '<div class="pc"><div class="mk">SAMSTAG<b>15:00</b>19.12.</div>'
            '<div class="q">Mara (34) hat ausgehängt:<b>„Flohmarkt am Naschmarkt, danach eine Melange.“</b></div>'
            '<div class="to">Liebe Mara,</div><div class="ln">ich bin fast jeden Samstag am Naschmarkt</div><div class="ln">und kenne den Stand mit den alten Kameras –</div>'
            '<div class="ln">den zeig ich dir.</div><div class="ln"></div><div class="ln s" style="text-align:right;font-size:14px">Daniel, 37 · 104/200</div>'
            '<div class="s" style="font-size:12.5px;margin-top:14px">Ein Satz, kein Gespräch. Mara antwortet mit Ja oder Nein.</div></div>'
            '<div class="bt">Karte abschicken</div>')
    return dict(name="Antwort als Postkarte", marke="",
                text="Die Bewerbung als Karte: oben das Markenfeld mit Tag und Uhrzeit, das Zitat des Plans, darunter auf Schreiblinien „Liebe Mara, …“ mit Zeichenzähler. Unten „Karte abschicken“.",
                html=wrap(c, css, body))


def varianten():
    return [m(), v_aushang(), v_karte(), v_tabelle(), v_brief()]
