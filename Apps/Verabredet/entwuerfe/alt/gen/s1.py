from common import *

# ---------- 1 Start „Wochenblatt“ ----------

def m():
    c = "a1m"
    tc, th = mtab(c, 0)
    css = tc + ('& .top{display:flex;justify-content:space-between;align-items:center;padding:4px 18px 8px}& .lg{width:96px;height:22px;background:var(--hair);border-radius:4px}'
                '& .st{position:absolute;left:14px;right:14px;top:96px;bottom:178px}& .cd{position:absolute;inset:0;border-radius:12px;background:var(--sub);overflow:hidden}'
                '& .cd.b{transform:translateY(-8px) scale(.96);opacity:.55}& .bars{display:flex;gap:4px;padding:8px}& .bars i{flex:1;height:3px;border-radius:2px;background:var(--hair)}& .bars i:first-child{background:var(--card)}'
                '& .sil{position:absolute;left:50%;top:22%;transform:translateX(-50%);opacity:.35}'
                '& .tx{position:absolute;left:0;right:0;bottom:0;padding:0 16px 18px;color:var(--card)}& .tx h2{font-size:32px;font-weight:800}& .tx h2 span{font-weight:400}'
                '& .bt{position:absolute;left:0;right:0;bottom:96px;display:flex;justify-content:center;align-items:center;gap:14px}'
                '& .bt b{border-radius:50%;border:2px solid var(--hair);display:flex;align-items:center;justify-content:center;background:var(--bg)}')
    body = (SB + f'<div class="top"><div class="lg"></div><span class="s">{I("regler", 26)}</span></div>'
            '<div class="st"><div class="cd b"></div><div class="cd"><div class="bars"><i></i><i></i><i></i><i></i></div>'
            f'<div class="sil">{P(170, "50%")}</div><div class="tx"><h2>Lena <span>31</span></h2><div class="r" style="gap:6px">{I("ort", 16)} 3 km entfernt</div>'
            '<div style="margin-top:6px;font-size:14px">Kaffee, Kletterhalle und schlechte Wortwitze</div></div></div></div>'
            '<div class="bt">'
            f'<b style="width:48px;height:48px;color:var(--ac2)">{I("rueck", 22, 2.4)}</b>'
            f'<b style="width:64px;height:64px;color:var(--warn)">{I("kreuz", 30, 2.6)}</b>'
            f'<b style="width:48px;height:48px;color:var(--ac)">{I("stern", 22, 2.2)}</b>'
            f'<b style="width:64px;height:64px;color:var(--ok)">{I("herz", 30, 2.4)}</b>'
            f'<b style="width:48px;height:48px;color:var(--ac)">{I("blitz", 22, 2.2)}</b></div>' + th)
    return dict(name="So macht es der Marktführer (Tinder)", marke="marktfuehrer",
                text="Nachzeichnung: Vollbild-Foto-Karte im Stapel mit Name, Alter, Entfernung und einem Satz; fünf runde Knöpfe unten (Zurück, Nein, Super-Like, Like, Boost). Hauptobjekt ist die Person.",
                html=wrap(c, css, body))


def v_programm():
    c = "a1p"
    tc, th = tab(c, 0)
    css = tc + ('& .hd{padding:4px 16px 0;display:flex;justify-content:space-between;align-items:flex-end}'
                '& .hd h1{font-size:38px;line-height:1;font-weight:400}& .k{border:var(--rule) solid var(--line);padding:4px 8px;text-align:center;transform:rotate(-3deg);line-height:1.05;font-size:11px;font-weight:700}'
                '& .k b{display:block;font-family:var(--font-num);font-size:30px;font-weight:400}'
                '& .dl{margin:8px 16px 0;border-top:var(--rule) solid var(--line);border-bottom:1px solid var(--line);height:5px}'
                '& .fl{display:flex;justify-content:space-between;padding:6px 16px;font-size:12.5px}'
                '& .day{display:flex;border-top:1px solid var(--hair);margin:0 16px}& .dn{width:52px;flex:none;padding-top:8px}'
                '& .dn b{display:block;font-family:var(--font-head);font-size:24px;font-weight:400;line-height:1}& .dn i{font-style:normal;font-size:12px;color:var(--sub)}'
                '& .mk .dn b{display:inline-block;box-shadow:inset 0 -9px var(--ac2)}'
                '& .pl{flex:1;padding:8px 0 9px;border-bottom:1px solid var(--hair);display:flex;gap:10px}& .pl:last-child{border-bottom:0}'
                '& .t{font-family:var(--font-num);font-size:21px;width:64px;flex:none;line-height:1.1}'
                '& .ti{font-weight:700;font-size:16px;line-height:1.2}& .me{display:flex;gap:3px;font-size:12.5px;color:var(--sub);margin-top:4px;align-items:center}& .ps{display:flex;gap:6px;align-items:center;font-size:12px;margin-top:5px}'
                '& .ok{color:var(--ac);font-weight:700;font-size:12px;display:flex;gap:2px;align-items:center}')

    def pl(t, ti, ort, ex, who, ok=False, chk=False):
        return (f'<div class="pl"><div class="t">{t}</div><div style="flex:1"><div class="ti">{ti}</div>'
                f'<div class="me">{I("ort", 14)}{ort} · {ex[1]}</div>'
                f'<div class="ps">{P(18)}<span>{who}</span>{"<span class=ok>" + I("schild", 14) + "echt</span>" if ok else ""}'
                f'{"<span class=ok style=margin-left:auto>" + I("haken", 14, 2.4) + "beworben</span>" if chk else ""}</div></div></div>')
    body = (SB + '<div class="hd"><div><div class="s" style="font-size:12px;font-weight:700;letter-spacing:.06em">KW 51 · 17.–20. DEZ · WIEN</div><h1 class="h">Wochenblatt</h1></div>'
            '<div class="k">noch<b>4</b>Bewerbungen</div></div><div class="dl"></div>'
            '<div class="fl"><span><b>Alle Bezirke</b> · 28–42 · ernst gemeint</span><span class="s">14 Pläne</span></div>'
            '<div class="day"><div class="dn"><b>Do</b><i>17.</i></div><div style="flex:1">'
            + pl("19:30", "Lesung im Literaturhaus, danach ein Glas", "Neubau", ("tasse", "Wein"), "Jonas, 36", True) +
            '</div></div><div class="day"><div class="dn"><b>Fr</b><i>18.</i></div><div style="flex:1">'
            + pl("18:00", "Eislaufen am Rathausplatz", "Innere Stadt", ("uhr", "1½ Std."), "Sophie, 29", True, True) +
            '</div></div><div class="day mk"><div class="dn"><b>Sa</b><i>19.</i></div><div style="flex:1">'
            + pl("15:00", "Flohmarkt Naschmarkt, danach Melange", "Wieden", ("tasse", "Café Sperl"), "Mara, 34", True)
            + pl("19:00", "Bruegel-Saal im KHM, eine Stunde", "Innere Stadt", ("uhr", "1 Std."), "Lukas, 41") +
            '</div></div><div class="day"><div class="dn"><b>So</b><i>20.</i></div><div style="flex:1">'
            + pl("11:00", "Prater Hauptallee bis zum Lusthaus", "Leopoldstadt", ("uhr", "2 Std."), "Nina, 38", True) +
            '</div></div>' + th)
    return dict(name="Programmspalte (Wochenblatt wie Stadtzeitung)", marke="empfehlung",
                text="Kopf wie eine Zeitung mit Kalenderwoche und schrägem Kontingent-Stempel „noch 4 Bewerbungen“; darunter Do–So als linke Randspalte, Uhrzeit groß in Festbreite, Plan als Titel, Person nur klein mit Silhouette und Echt-Zeichen. Samstag mit Leuchtmarker.",
                html=wrap(c, css, body))


def v_spalten():
    c = "a1s"
    tc, th = tab(c, 0)
    css = tc + ('& .hd{padding:4px 14px 10px;display:flex;justify-content:space-between;align-items:baseline}& .hd h1{font-size:26px}'
                '& .cols{display:flex;margin:0 8px;height:572px;border-top:var(--rule) solid var(--line)}& .col{flex:1;border-right:1px solid var(--hair);padding:0 4px}& .col:last-child{border:0}'
                '& .dh{text-align:center;padding:8px 0 6px}& .dh b{font-family:var(--font-head);font-size:30px;display:block;line-height:1}& .dh i{font-style:normal;font-size:11px;color:var(--sub)}'
                '& .sl{border:1px solid var(--line);border-radius:var(--radius);padding:6px 5px;margin-bottom:6px;background:var(--card)}'
                '& .sl .n{font-size:17px}& .sl p{font-size:11.5px;line-height:1.25;font-weight:600;margin:2px 0 4px}& .sl small{font-size:10px;color:var(--sub);display:block}'
                '& .hi{background:var(--tint)}& .kq{position:absolute;left:14px;right:14px;bottom:96px;display:flex;gap:6px;align-items:center;font-size:13px}& .kq i{width:22px;height:22px;border:1.5px solid var(--line)}& .kq i.u{background:var(--ac)}')

    def sl(t, ti, w, on=False):
        return f'<div class="sl{" hi" if on else ""}"><div class="n">{t}</div><p>{ti}</p><small>{w}</small></div>'
    body = (SB + '<div class="hd"><h1 class="h">Diese Woche</h1><span class="s" style="font-size:13px">Berlin · 17.–20.12.</span></div><div class="cols">'
            '<div class="col"><div class="dh"><b>Do</b><i>17.</i></div>' + sl("19:00", "Kino Babylon, Stummfilm mit Orgel", "Mitte · Tom, 37") + sl("20:30", "Tischtennis im Park, dann Späti", "Neukölln · Ada, 30") + '</div>'
            '<div class="col"><div class="dh"><b>Fr</b><i>18.</i></div>' + sl("18:30", "Glühwein Gendarmenmarkt", "Mitte · Lea, 33") + '</div>'
            '<div class="col"><div class="dh"><b>Sa</b><i>19.</i></div>' + sl("11:00", "Flohmarkt Mauerpark", "Prenzl. Berg · Ben, 35", True) + sl("15:00", "Hamburger Bahnhof, danach Kaffee", "Moabit · Iris, 39") + sl("20:00", "Jazz im A-Trane", "Charlottenburg · Kai, 44") + '</div>'
            '<div class="col"><div class="dh"><b>So</b><i>20.</i></div>' + sl("10:30", "Tempelhofer Feld, einmal rum", "Tempelhof · Mia, 31") + sl("16:00", "Kochkurs Pasta", "Kreuzberg · Jan, 34") + '</div>'
            '</div><div class="kq"><span style="margin-right:4px"><b>Bewerbungen</b></span><i class="u"></i><i></i><i></i><i></i><i></i><span class="s">noch 4 von 5</span></div>' + th)
    return dict(name="Vier Tagesspalten (Wochenplaner)", marke="",
                text="Do, Fr, Sa, So als vier gleich breite Spalten wie ein Wandplaner; jeder Plan ist ein kleiner Zettel mit Uhrzeit, drei Worten und Ort · Vorname. Kontingent unten als fünf Kästchen (1 verbraucht).",
                html=wrap(c, css, body))


def v_abriss():
    c = "a1z"
    tc, th = tab(c, 0)
    css = tc + ('& .dt{display:flex;gap:0;margin:6px 14px 0;border-bottom:var(--rule) solid var(--line)}& .dt div{flex:1;text-align:center;padding:4px 0 8px;color:var(--sub)}'
                '& .dt b{display:block;font-family:var(--font-num);font-size:28px;line-height:1.05}& .dt .on{color:var(--ink);border-bottom:5px solid var(--ac)}'
                '& .no{margin:14px 14px 0;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);position:relative}'
                '& .no .pn{position:absolute;top:-9px;left:50%;margin-left:-9px;color:var(--ac2)}'
                '& .bd{padding:14px 14px 10px}& .bd h3{font-family:var(--font-head);font-size:22px;line-height:1.15}&.bd p{font-size:13px}'
                '& .fr{display:flex;border-top:1px dashed var(--line)}&.fr span{}&.fr i{}'
                '& .fr span{flex:1;border-right:1px dashed var(--line);font-size:10px;text-align:center;padding:5px 0;writing-mode:vertical-rl;height:58px;transform:rotate(180deg)}&.fr span:last-child{border:0}'
                '&.fr .x{opacity:.25}')
    def no(tm, ti, meta, who, used=2):
        fr = "".join(f'<span class="{"x" if k < used else ""}">bewerben · {tm}</span>' for k in range(7))
        return (f'<div class="no"><span class="pn">{I("pin", 20, 2.2)}</span><div class="bd"><div class="r" style="justify-content:space-between"><b class="n" style="font-size:20px">{tm}</b>'
                f'<span class="r s" style="gap:6px;font-size:12px">{P(20)}{who}</span></div><h3 class="h">{ti}</h3><p class="s" style="font-size:13px;margin-top:4px">{meta}</p></div>'
                f'<div class="fr">{fr}</div></div>')
    body = (SB + '<div class="r" style="justify-content:space-between;padding:2px 14px"><b class="h" style="font-size:24px">Aushang</b><span style="font-size:13px;font-weight:700">4 Zettel übrig</span></div>'
            '<div class="dt"><div><b>17</b>Do</div><div><b>18</b>Fr</div><div class="on"><b>19</b>Sa</div><div><b>20</b>So</div></div>'
            + no("15:00", "Flohmarkt am Naschmarkt, danach Melange", "Wieden · Treffpunkt U4 Kettenbrückengasse", "Mara, 34", 3)
            + no("19:00", "Bruegel-Saal im KHM, eine Stunde", "Innere Stadt · Eingang Maria-Theresien-Platz", "Lukas, 41", 1)
            + th)
    return dict(name="Abreißzettel (Aushang)", marke="",
                text="Tag wird oben als große Datumszahl gewählt; jeder Plan ist ein angepinnter Aushang mit Abreiß-Streifen – abgerissene Streifen zeigen, wie viele sich schon beworben haben. Kontingent als „4 Zettel übrig“.",
                html=wrap(c, css, body))


def v_zeit():
    c = "a1t"
    tc, th = tab(c, 0)
    css = tc + ('& .q{margin:4px 14px 8px;font-size:13px;display:flex;justify-content:space-between;border-bottom:1px solid var(--hair);padding-bottom:6px}'
                '& .dd{display:flex;gap:6px;padding:0 14px}&.dd span{flex:1;border:1px solid var(--line);border-radius:var(--radius);padding:6px 0;text-align:center;font-size:13px}'
                '&.dd .on{background:var(--ac);color:var(--onac);border-color:var(--ac)}&.dd small{display:block;font-size:10.5px;opacity:.8}'
                '&.ax{position:absolute;left:14px;right:14px;top:176px;height:560px}&.hr{position:absolute;left:0;right:0;border-top:1px solid var(--hair);font-size:11px;color:var(--sub)}'
                '&.bl{position:absolute;left:44px;right:0;border-left:4px solid var(--ac);background:var(--card);padding:6px 10px}&.bl b{font-size:15px}&.bl .s{font-size:12px}')
    hrs = "".join(f'<div class="hr n" style="top:{(h-10)*43}px">{h}:00</div>' for h in range(10, 23))
    body = (SB + '<div class="q"><b class="h" style="font-size:22px">Samstag, 19.</b><span class="r" style="gap:4px">noch <b class="n" style="font-size:18px">4</b> Bewerbungen</span></div>'
            '<div class="dd"><span>Do<small>2 Pläne</small></span><span>Fr<small>3 Pläne</small></span><span class="on">Sa<small>5 Pläne</small></span><span>So<small>4 Pläne</small></span></div>'
            f'<div class="ax">{hrs}'
            f'<div class="bl" style="top:24px;height:58px"><b>Schwimmen Amalienbad</b><div class="s">10:30 · Favoriten · Eva, 32</div></div>'
            f'<div class="bl" style="top:216px;height:84px"><b>Flohmarkt Naschmarkt, danach Melange</b><div class="s">15:00 · Wieden · Mara, 34 · echt</div></div>'
            f'<div class="bl" style="top:322px;height:46px;left:150px"><b>Punsch Spittelberg</b><div class="s">17:30 · Neubau</div></div>'
            f'<div class="bl" style="top:388px;height:58px"><b>Bruegel-Saal im KHM</b><div class="s">19:00 · Innere Stadt · Lukas, 41</div></div>'
            f'<div class="bl" style="top:474px;height:58px"><b>Kabarett Simpl</b><div class="s">21:00 · Innere Stadt · Paul, 45</div></div>'
            '</div>' + th)
    return dict(name="Tages-Zeitstrahl", marke="",
                text="Ein Tag als senkrechte Stundenleiste 10–22 Uhr; Pläne stehen dort, wo sie stattfinden (Länge = Dauer). Oben Kontingent als Satz und vier Tages-Schalter mit Anzahl.",
                html=wrap(c, css, body))


def varianten():
    return [m(), v_programm(), v_spalten(), v_abriss(), v_zeit()]
