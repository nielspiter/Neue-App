from common import *

# ---------- 3 Vorschlagen (Was · Wann · Stadtteil · Senden, höchstens 4 Tipps) ----------


def m():
    c = "c3m"
    css = ('& {background:var(--sub)}& .w{position:absolute;inset:0;color:var(--card);text-align:center}'
           '& .t{margin-top:170px;font-size:44px;font-weight:800;font-style:italic;color:var(--ok)}& .st{font-size:15px;margin-top:6px}'
           '& .pp{display:flex;justify-content:center;margin-top:34px}& .pp .pf{border:4px solid var(--card)}'
           '& .in{position:absolute;left:20px;right:20px;bottom:190px;background:var(--card);color:var(--sub);border-radius:26px;padding:14px 18px;text-align:left;display:flex;justify-content:space-between}'
           '& .b2{position:absolute;left:20px;right:20px;bottom:120px;border:2px solid var(--card);border-radius:30px;padding:14px;font-weight:700}')
    body = (SB + '<div class="w"><div class="t">It\'s a Match!</div><div class="st">Du und Lena habt euch gegenseitig geliked.</div>'
            f'<div class="pp">{P(130, "50%")}<span style="margin-left:-24px">{P(130, "50%")}</span></div>'
            f'<div class="in"><span>Sag etwas Nettes …</span><b style="color:var(--ok)">Senden</b></div>'
            '<div class="b2">Weiter wischen</div></div>')
    return dict(name="So macht es der Marktführer (Tinder)", marke="marktfuehrer",
                text="Nachzeichnung: Einen Treffen-Vorschlag gibt es dort nicht; der nächste Schritt nach dem Wischen ist der „It's a Match“-Bildschirm mit zwei runden Fotos, Nachrichtenfeld und „Weiter wischen“.",
                html=wrap(c, css, body))


def v_luecke():
    c = "c3l"
    css = ('& .nv{display:flex;justify-content:space-between;padding:2px 16px 0;font-size:14px}'
           '& .tp{display:flex;margin:10px 16px 0;border-top:var(--rule) solid var(--line);border-bottom:1px solid var(--line)}& .tp span{flex:1;font-size:12px;padding:6px 0;color:var(--sub)}& .tp b{font-family:var(--font-num);font-weight:400;margin-right:3px}'
           '& .tp .dn{color:var(--ink)}& .tp .on{color:var(--ink);font-weight:700;box-shadow:inset 0 -4px var(--ac)}'
           '& .sz{margin:22px 16px 0;font-family:var(--font-head);font-size:31px;line-height:1.28}'
           '& .sz u{text-decoration:none;border-bottom:2px solid var(--ac);color:var(--ac)}& .sz em{font-style:normal;background:var(--ac2);padding:0 4px}& .sz i{font-style:normal;color:var(--sub);border-bottom:2px dashed var(--hair)}'
           '& .lb{margin:20px 16px 6px;font-size:12px;font-weight:700;letter-spacing:.08em;color:var(--sub)}'
           '& .rw{display:flex;margin:0 16px;border:1px solid var(--line)}& .rw span{flex:1;text-align:center;padding:9px 0;border-right:1px solid var(--line);font-size:15px}& .rw span:last-child{border:0}'
           '& .rw .on{background:var(--ink);color:var(--bg);font-weight:700}& .rw small{display:block;font-size:11px;opacity:.75}'
           '& .go{position:absolute;left:16px;right:16px;bottom:58px;background:var(--ac);color:var(--onac);padding:15px;text-align:center;font-weight:700;font-size:16px;border-radius:var(--radius)}'
           '& .ft{position:absolute;left:16px;right:16px;bottom:22px;font-size:12px;color:var(--sub);text-align:center}')
    body = (SB + f'<div class="nv"><span class="r" style="gap:3px">{I("kreuz", 18, 2)}Abbrechen</span><span class="s">1 von 1 Plan frei</span></div>'
            '<div class="tp"><span class="dn"><b>1</b>Was ✓</span><span class="on"><b>2</b>Wann</span><span><b>3</b>Stadtteil</span><span><b>4</b>Senden</span></div>'
            '<div class="sz">Ich gehe <u>zum Flohmarkt am Naschmarkt, danach auf eine Melange</u> – am <em>Samstag um 15:00</em> in <i>Stadtteil</i>. Wer kommt mit?</div>'
            '<div class="lb">TAG</div><div class="rw"><span>Do<small>17.</small></span><span>Fr<small>18.</small></span><span class="on">Sa<small>19.</small></span><span>So<small>20.</small></span></div>'
            '<div class="lb">UHRZEIT</div><div class="rw n"><span>10:00</span><span>11:30</span><span class="on">15:00</span><span>18:00</span><span>19:30</span></div>'
            '<div class="go">Weiter zu Stadtteil</div><div class="ft">Andere sehen nur den Stadtteil, nie deinen genauen Ort.</div>')
    return dict(name="Lückensatz in vier Tipps", marke="empfehlung",
                text="Der Vorschlag ist ein einziger großer Satz mit Lücken („Ich gehe … am … in … Wer kommt mit?“). Oben die vier Schritte als Zeitungs-Leiste, unten nur die Auswahl für die aktuelle Lücke (Tag, Uhrzeit). Jeder Tipp füllt eine Lücke.",
                html=wrap(c, css, body))


def v_zeilen():
    c = "c3z"
    css = ('& h1{margin:6px 16px 10px;font-family:var(--font-head);font-size:30px}'
           '& .rw{display:flex;gap:12px;margin:0 16px;border-top:1px solid var(--hair);padding:12px 0}& .rw .no{font-family:var(--font-num);font-size:30px;width:30px;line-height:1;color:var(--sub)}'
           '& .rw small{display:block;font-size:11px;letter-spacing:.1em;color:var(--sub);font-weight:700}& .rw b{font-size:18px}& .ok .no{color:var(--ok)}'
           '& .op{border:var(--rule) solid var(--line);background:var(--card);border-radius:var(--radius);margin-top:8px}'
           '& .op div{display:flex;justify-content:space-between;padding:10px 12px;border-bottom:1px solid var(--hair);font-size:15px}& .op .on{background:var(--tint);font-weight:700}'
           '& .sd{position:absolute;left:16px;right:16px;bottom:40px;display:flex;gap:10px;align-items:center}& .sd span{flex:1;text-align:center;padding:15px;border-radius:var(--radius);font-weight:700}')
    body = (SB + '<h1>Neuer Plan</h1>'
            f'<div class="rw ok"><div class="no">1</div><div><small>WAS</small><b>Ausstellung Hamburger Bahnhof, danach Kaffee</b></div></div>'
            f'<div class="rw ok"><div class="no">2</div><div><small>WANN</small><b>Sonntag, 20.12. · 14:00</b></div></div>'
            '<div class="rw"><div class="no" style="color:var(--ink)">3</div><div style="flex:1"><small>STADTTEIL</small><b>Wähle einen Bezirk</b>'
            '<div class="op"><div>Mitte<span class="s">nah</span></div><div class="on">Moabit<span>' + I("haken", 18, 2.4) + '</span></div><div>Wedding</div><div>Tiergarten</div></div></div></div>'
            '<div class="rw"><div class="no">4</div><div><small>SENDEN</small><b class="s">Aushängen bis So 14:00</b></div></div>'
            '<div class="sd"><span style="border:1px solid var(--line)">Entwurf</span><span style="background:var(--ac);color:var(--onac);flex:2">Plan aushängen</span></div>')
    return dict(name="Vier nummerierte Zeilen", marke="",
                text="Ein Formular aus vier großen Nummern-Zeilen (Was, Wann, Stadtteil, Senden); erledigte Zeilen mit grüner Nummer, die offene Zeile klappt ihre Auswahl direkt auf.",
                html=wrap(c, css, body))


def v_vorlage():
    c = "c3v"
    css = ('& .hd{padding:4px 16px 8px;display:flex;justify-content:space-between;align-items:baseline}& .hd b{font-family:var(--font-head);font-size:26px}'
           '& .li div{display:flex;gap:12px;align-items:center;margin:0 16px;padding:11px 0;border-bottom:1px solid var(--hair)}& .li p{flex:1;font-size:16px;font-weight:600}& .li small{display:block;font-weight:400;font-size:12.5px;color:var(--sub)}'
           '& .li .on{border:var(--rule) solid var(--ac);padding:11px 10px;margin:0 6px;background:var(--tint)}'
           '& .qw{margin:16px 16px 0;font-size:12px;font-weight:700;color:var(--sub);letter-spacing:.08em}& .ch{display:flex;gap:6px;margin:6px 16px 0;flex-wrap:wrap}'
           '& .ch span{border:1px solid var(--line);border-radius:var(--radius);padding:7px 10px;font-size:14px}& .ch .on{background:var(--ac);color:var(--onac);border-color:var(--ac)}'
           '& .go{position:absolute;left:16px;right:16px;bottom:36px;border:var(--rule) solid var(--line);padding:14px;text-align:center;font-weight:700;border-radius:var(--radius)}')
    def it(ic, t, s, on=False):
        return f'<div class="{"on" if on else ""}">{I(ic, 26)}<p>{t}<small>{s}</small></p></div>'
    body = (SB + '<div class="hd"><b>Was machst du gern?</b><span class="s" style="font-size:13px">Tipp 1 / 4</span></div><div class="li">'
            + it("tasse", "Kaffee und ein Spaziergang", "z. B. Donaukanal, 1 Std.")
            + it("ort", "Markt oder Flohmarkt", "z. B. Naschmarkt, danach Melange", True)
            + it("blatt", "Ausstellung oder Lesung", "z. B. Albertina, 1½ Std.")
            + it("uhr", "Abends etwas trinken", "z. B. Spittelberg, ab 19 Uhr")
            + it("stift", "Eigenen Plan schreiben", "frei, bis 80 Zeichen") + '</div>'
            '<div class="qw">WANN · DANN WO</div><div class="ch"><span>Fr 18:00</span><span class="on">Sa 15:00</span><span>So 11:00</span><span>anderer Tag</span></div>'
            '<div class="ch" style="margin-top:8px"><span>Wieden</span><span>Mariahilf</span><span>Neubau</span><span>+ Bezirk</span></div>'
            '<div class="go">Vorschau ansehen</div>')
    return dict(name="Aus Vorlagen wählen", marke="",
                text="Fünf Vorlagen mit eigenen Strich-Symbolen (Tasse, Ort, Blatt, Uhr, Stift) und Beispiel; darunter Zeit- und Bezirk-Knöpfe in einer Reihe. Schnell, aber weniger eigen.",
                html=wrap(c, css, body))


def v_stempel():
    c = "c3s"
    css = ('& .tk{margin:16px 14px 0;border:var(--rule) solid var(--line);background:var(--card);border-radius:var(--radius)}'
           '& .tk>div{display:flex;border-bottom:1px dashed var(--line);min-height:92px}& .tk>div:last-child{border:0}'
           '& .tk .l{width:44px;flex:none;border-right:1px dashed var(--line);display:flex;align-items:center;justify-content:center;font-family:var(--font-num);font-size:26px}'
           '& .tk .v{padding:12px;flex:1}& .tk small{font-size:11px;letter-spacing:.12em;color:var(--sub);font-weight:700;display:block}& .tk b{font-size:20px;display:block;margin-top:4px;line-height:1.2}'
           '& .st{position:absolute;right:36px;top:400px;transform:rotate(-12deg);border:3px solid var(--ac);color:var(--ac);padding:4px 10px;font-weight:800;font-size:15px;letter-spacing:.06em}'
           '& .em{position:absolute;right:14px;bottom:36px;width:150px;height:150px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;flex-direction:column;justify-content:flex-end;padding:14px;font-weight:800;font-size:20px;line-height:1.1}'
           '& .hn{position:absolute;left:14px;bottom:40px;width:190px;font-size:13px;color:var(--sub)}')
    body = (SB + f'<div class="r" style="padding:2px 14px;justify-content:space-between"><b class="h" style="font-size:24px">Plan ausstellen</b>{I("kreuz", 22, 2)}</div>'
            '<div class="tk"><div><div class="l">1</div><div class="v"><small>WAS</small><b>Flohmarkt Naschmarkt, danach Melange</b></div></div>'
            '<div><div class="l">2</div><div class="v"><small>WANN</small><b class="n">Sa 19.12. · 15:00</b></div></div>'
            '<div><div class="l">3</div><div class="v"><small>STADTTEIL</small><b>Wieden</b></div></div></div>'
            '<div class="st">GEPRÜFT</div>'
            '<div class="hn">Tipp 4: Entwerten heißt aushängen. Sichtbar bis Sa 15:00, dann verschwindet der Plan.</div>'
            f'<div class="em">{I("haken", 34, 2.6)}<span style="margin-top:8px">Entwerten &amp; aushängen</span></div>')
    return dict(name="Fahrschein entwerten", marke="",
                text="Die drei Angaben stehen auf einem Schein mit Nummern-Abschnitten; der vierte Tipp ist ein großes quadratisches Entwerter-Feld rechts unten (Daumenbereich).",
                html=wrap(c, css, body))


def varianten():
    return [m(), v_luecke(), v_zeilen(), v_vorlage(), v_stempel()]
