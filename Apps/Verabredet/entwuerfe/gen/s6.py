from common import *

# ---------- 6 Ich / Profil (Fotos, 3 Sätze, Absicht, Foto-Rat, Sprache) ----------


def m():
    c = "f6m"
    tc, th = mtab(c, 4)
    css = tc + ('& .av{margin:40px auto 0;width:150px;height:150px;border-radius:50%;border:5px solid var(--warn);padding:5px;position:relative}& .av .pf{width:130px;height:130px;border-radius:50%}'
                '& .pc{position:absolute;left:50%;bottom:-12px;margin-left:-58px;background:var(--warn);color:var(--onac);border-radius:12px;padding:3px 10px;font-size:11px;font-weight:800}'
                '& h2{text-align:center;font-size:26px;margin-top:22px}& .bt{display:flex;justify-content:center;gap:42px;margin-top:26px}& .bt div{text-align:center;font-size:12px;color:var(--sub)}'
                '& .bt b{width:56px;height:56px;border-radius:50%;background:var(--card);border:1px solid var(--hair);display:flex;align-items:center;justify-content:center;margin:0 auto 6px}'
                '& .up{position:absolute;left:16px;right:16px;bottom:110px;background:var(--card);border-radius:14px;padding:18px;text-align:center;border:1px solid var(--hair)}& .up b{font-size:18px}'
                '& .dots{display:flex;justify-content:center;gap:6px;margin-top:10px}& .dots i{width:7px;height:7px;border-radius:50%;background:var(--hair)}& .dots i:first-child{background:var(--ink)}'
                '& .gb{display:inline-block;margin-top:10px;background:var(--ink);color:var(--bg);border-radius:20px;padding:8px 22px;font-weight:700}')
    body = (SB + f'<div class="av"><i class="pf"></i><span class="pc">45 % VOLLSTÄNDIG</span></div><h2><b>Daniel</b>, 37</h2>'
            f'<div class="bt"><div><b>{I("regler", 22)}</b>Einstellungen</div><div><b style="background:var(--warn);color:var(--onac)">{I("kamera", 24)}</b>Medien</div><div><b>{I("stift", 22)}</b>Bearbeiten</div></div>'
            '<div class="up"><b>Hol dir Platinum</b><div class="s" style="font-size:14px;margin-top:4px">Sieh, wer dich geliked hat, und schreib vor dem Match.</div><span class="gb">Mehr erfahren</span><div class="dots"><i></i><i></i><i></i><i></i></div></div>' + th)
    return dict(name="So macht es der Marktführer (Tinder)", marke="marktfuehrer",
                text="Nachzeichnung: rundes Profilfoto in der Mitte mit Vollständigkeits-Ring, drei runde Knöpfe (Einstellungen, Medien, Bearbeiten) und eine Werbe-Karte für das teuerste Abo mit Punkten.",
                html=wrap(c, css, body))


def v_steckbrief():
    c = "f6s"
    tc, th = tab(c, 4)
    css = tc + ('& .hd{display:flex;justify-content:space-between;align-items:baseline;padding:2px 16px 0}& .hd h1{font-family:var(--font-head);font-size:34px;font-weight:400}'
                '& .ph{display:flex;gap:6px;margin:8px 16px 0}& .gr{display:grid;grid-template-columns:1fr 1fr;gap:6px;flex:1}& .sl{position:relative}'
                '& .nr{position:absolute;left:4px;top:4px;background:var(--ac2);color:var(--ink);font-family:var(--font-num);font-size:12px;padding:0 5px}'
                '& .em{border:1.5px dashed var(--line);display:flex;align-items:center;justify-content:center;height:77px;color:var(--sub)}'
                '& .nm{margin:8px 16px 0;display:flex;justify-content:space-between;align-items:center;font-size:14px}& .nm b{font-size:18px}'
                '& .ok{color:var(--ac);font-weight:700;font-size:12.5px;display:flex;gap:3px;align-items:center}'
                '& .lb{margin:10px 16px 2px;font-size:11.5px;font-weight:700;letter-spacing:.08em;color:var(--sub)}'
                '& ol{margin:0 16px;list-style:none;border-top:var(--rule) solid var(--line)}& li{display:flex;gap:8px;padding:5px 0;border-bottom:1px solid var(--hair);font-size:14px;line-height:1.3}& li b{font-family:var(--font-num);font-weight:400}'
                '& .sg{display:flex;margin:0 16px;border:1px solid var(--line)}& .sg span{flex:1;text-align:center;padding:6px;font-size:13.5px}& .sg .on{background:var(--ink);color:var(--bg);font-weight:700}'
                '& .fr{margin:10px 16px 0;border-left:4px solid var(--ac2);padding:2px 0 2px 10px;font-size:13px}& .fr b{font-size:13.5px}'
                '& .rw{margin:8px 16px 0;display:flex;justify-content:space-between;font-size:14px;border-top:1px solid var(--hair);padding-top:7px}')
    body = (SB + '<div class="hd"><h1>Ich</h1><span class="s" style="font-size:13px">So sehen dich andere ›</span></div>'
            f'<div class="ph"><span class="sl">{P(158)}<span class="nr">1</span></span><div class="gr"><span class="sl">{P(77)}<span class="nr">2</span></span><span class="sl">{P(77)}<span class="nr">3</span></span>'
            f'<span class="sl" style="outline:2px solid var(--ac2)">{P(77)}<span class="nr">4 !</span></span><span class="em">{I("plus", 22)}</span></div></div>'
            f'<div class="nm"><span><b>Daniel, 37</b> · Wien</span><span class="ok">{I("schild", 15)}echt geprüft 14.12.</span></div>'
            '<div class="lb">SO BIN ICH · 3 SÄTZE</div><ol><li><b>1</b>Ich koche sonntags für zu viele Leute.</li><li><b>2</b>Am liebsten gehe ich durch Märkte und Antiquariate.</li><li><b>3</b>Ich suche etwas Ernstes, aber ohne Eile.</li></ol>'
            '<div class="lb">ABSICHT</div><div class="sg"><span class="on">ernst gemeint</span><span>offen</span></div>'
            '<div class="fr"><b>Foto-Rat zu Foto 4:</b> Gruppenbild – man sieht nicht sicher, wer du bist. Ein Bild allein bei Tageslicht hilft mehr.</div>'
            f'<div class="rw"><span class="r" style="gap:6px">{I("sprache", 17)}Sprache</span><span>Deutsch ›</span></div>' + th)
    return dict(name="Steckbrief mit Foto-Rat", marke="empfehlung",
                text="Ein Bild groß, vier klein mit Nummern (ein freier Platz), Name/Stadt und Echt-Zeichen in einer Zeile, drei nummerierte Sätze auf Haarlinien, Absicht als Zweier-Schalter, Foto-Rat mit Leuchtmarker-Kante und Begründung, Sprache als letzte Zeile.",
                html=wrap(c, css, body))


def v_vorschau():
    c = "f6v"
    tc, th = tab(c, 4)
    css = tc + ('& .sw{display:flex;margin:6px 16px 0;border:1px solid var(--line)}& .sw span{flex:1;text-align:center;padding:7px;font-size:13px}& .sw .on{background:var(--ac);color:var(--onac);font-weight:700}'
                '& .pv{margin:14px 16px 0;border:var(--rule) solid var(--line);background:var(--card);padding:14px;border-radius:var(--radius)}'
                '& .pv .n{font-size:30px;line-height:1}& .pv h3{font-family:var(--font-head);font-size:20px;margin:4px 0 10px;line-height:1.15}'
                '& .who{display:flex;gap:10px;border-top:1px solid var(--hair);padding-top:10px}& .who p{font-size:13.5px}& .who b{font-size:15px}'
                '& .nt{margin:14px 16px 0;font-size:13px;color:var(--sub)}& .rw{display:flex;justify-content:space-between;margin:0 16px;padding:11px 0;border-bottom:1px solid var(--hair);font-size:15px}')
    body = (SB + '<div class="r" style="padding:2px 16px;justify-content:space-between"><b class="h" style="font-size:26px">Ich</b><span class="s">Bearbeiten</span></div>'
            '<div class="sw"><span class="on">Wie andere mich sehen</span><span>Bearbeiten</span></div>'
            f'<div class="pv"><div class="s" style="font-size:12px;font-weight:700">DEIN PLAN · SO 20.12.</div><div class="n">14:00</div><h3>Hamburger Bahnhof, danach Kaffee</h3>'
            f'<div class="who">{P(64)}<p><b>Daniel, 37</b> · Wien · ernst gemeint<br>„Ich koche sonntags für zu viele Leute.“<br><span style="color:var(--ac);font-weight:700">echt geprüft</span></p></div></div>'
            '<div class="nt">Die Person steht unter dem Plan, nicht darüber. Andere sehen erst nach dem Antippen alle Fotos.</div><div style="height:10px"></div>'
            '<div class="rw"><span>Fotos</span><span class="s">4 von 6 ›</span></div><div class="rw"><span>Foto-Rat</span><span class="s">1 Hinweis ›</span></div>'
            '<div class="rw"><span>Sprache</span><span class="s">Deutsch ›</span></div><div class="rw"><span>Verabredet Plus</span><span class="s">Gratis ›</span></div>' + th)
    return dict(name="Vorschau „wie andere mich sehen“", marke="",
                text="Das Profil wird so gezeigt, wie es unter einem eigenen Plan erscheint (Plan groß, Person klein); darunter schlichte Zeilen zu Fotos, Foto-Rat, Sprache, Plus.",
                html=wrap(c, css, body))


def v_fotorat():
    c = "f6f"
    css = ('& h1{margin:4px 16px 2px;font-family:var(--font-head);font-size:26px}& .sb2{margin:0 16px 8px;font-size:13px;color:var(--sub)}'
           '& .it{display:flex;gap:12px;margin:0 16px;padding:10px 0;border-top:1px solid var(--hair)}& .it p{font-size:13.5px;flex:1}& .it b{display:block;font-size:15px;margin-bottom:2px}'
           '& .tg{display:inline-block;font-size:11px;font-weight:700;padding:1px 6px;border:1px solid currentColor;margin-bottom:4px}'
           '& .bt{position:absolute;left:16px;right:16px;bottom:34px;border:var(--rule) solid var(--line);padding:14px;text-align:center;font-weight:700;border-radius:var(--radius)}')
    def it(n, tg, col, t, w):
        return f'<div class="it">{P(84)}<p><span class="tg" style="color:{col}">{tg}</span><b>Foto {n}: {t}</b>{w}</p></div>'
    body = (SB + f'<div class="r" style="padding:2px 16px">{I("zurueck", 22, 2)}</div><h1>Foto-Rat</h1>'
            '<div class="sb2">Nur Licht, Erkennbarkeit und Bildaufbau – nie Aussehen oder Körper.</div>'
            + it(1, "passt", "var(--ok)", "Gesicht gut erkennbar", "Tageslicht von vorn, du schaust in die Kamera.")
            + it(2, "passt", "var(--ok)", "Beim Kochen", "Zeigt etwas, das du gern machst – gut als zweites Foto.")
            + it(3, "Hinweis", "var(--warn)", "Sonnenbrille", "Augen nicht sichtbar. Als Zusatzfoto ok, nicht als erstes.")
            + it(4, "Hinweis", "var(--warn)", "Gruppenbild", "Man weiß nicht, wer du bist. Besser ein Bild allein.")
            + '<div class="bt">Fotos neu ordnen</div>')
    return dict(name="Foto-Rat als Liste", marke="",
                text="Jedes eigene Foto mit Etikett „passt“/„Hinweis“ und einem Satz Begründung; oben die Grenze des Rats (nie Aussehen oder Körper).",
                html=wrap(c, css, body))


def v_kartei():
    c = "f6k"
    tc, th = tab(c, 4)
    css = tc + ('& .tabs{display:flex;gap:4px;margin:8px 16px 0}& .tabs span{padding:6px 12px;border:1px solid var(--line);border-bottom:0;font-size:13px;border-radius:var(--radius) var(--radius) 0 0}& .tabs .on{background:var(--card);font-weight:700}'
                '& .cd{margin:0 16px;border:1px solid var(--line);background:var(--card);padding:14px;height:540px}'
                '& .cd h2{font-family:var(--font-head);font-size:28px;line-height:1}& .row{display:flex;padding:8px 0;border-bottom:1px solid var(--hair);font-size:14.5px}& .row span{width:96px;color:var(--sub);font-size:12.5px;flex:none;padding-top:2px}'
                '& .ph{display:flex;gap:5px;margin:10px 0}')
    body = (SB + '<div class="r" style="padding:2px 16px;justify-content:space-between"><b style="font-size:17px">Mein Profil</b><span class="s">Fertig</span></div>'
            '<div class="tabs"><span class="on">Steckbrief</span><span>Fotos</span><span>Konto</span></div>'
            f'<div class="cd"><h2>Daniel, 37</h2><div class="ph">{P(64)}{P(64)}{P(64)}{P(64)}</div>'
            '<div class="row"><span>Geboren</span>03.05.1989 (nur Alter sichtbar)</div><div class="row"><span>Stadt</span>Wien</div><div class="row"><span>Absicht</span>ernst gemeint</div>'
            '<div class="row"><span>Satz 1</span>Ich koche sonntags für zu viele Leute.</div><div class="row"><span>Satz 2</span>Am liebsten gehe ich durch Märkte.</div><div class="row"><span>Satz 3</span>Ich suche etwas Ernstes, ohne Eile.</div>'
            '<div class="row"><span>Echtheit</span><b style="color:var(--ok)">geprüft 14.12.</b></div><div class="row"><span>Sprache</span>Deutsch</div></div>' + th)
    return dict(name="Karteikarte mit Reitern", marke="",
                text="Profil als Karteikarte mit drei Reitern (Steckbrief, Fotos, Konto); Feldname links, Wert rechts, Fotos als Reihe.",
                html=wrap(c, css, body))


def varianten():
    return [m(), v_steckbrief(), v_vorschau(), v_fotorat(), v_kartei()]
