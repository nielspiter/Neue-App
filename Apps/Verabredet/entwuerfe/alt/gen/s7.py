from common import *

# ---------- 7 Bezahlseite (ehrlich: gratis 1 Plan + 2 Bewerbungen/Woche; Plus 9,99 €/Monat oder 59,99 €/Jahr, kein Boost) ----------


def m():
    c = "g7m"
    css = ('& .tp{height:330px;background:var(--sub);color:var(--card);text-align:center;padding-top:60px;position:relative}& .tp .x{position:absolute;left:16px;top:52px}'
           '& .tp h1{font-size:30px;font-weight:800;margin-top:24px}& .tp p{margin:8px 40px 0;font-size:15px}& .dots{display:flex;justify-content:center;gap:6px;margin-top:18px}& .dots i{width:7px;height:7px;border-radius:50%;background:var(--hair)}& .dots i:first-child{background:var(--card)}'
           '& .tr{display:flex;gap:8px;margin:-20px 12px 0;position:relative}& .tr div{flex:1;background:var(--card);border:1px solid var(--hair);border-radius:10px;text-align:center;padding:20px 4px 14px}'
           '& .tr .on{border:3px solid var(--ac2);transform:scale(1.06)}& .tr b{display:block;font-size:30px}& .tr small{display:block;font-size:12px;color:var(--sub)}'
           '& .lb{display:block;margin:-30px auto 8px;width:80px;background:var(--ac2);color:var(--card);font-size:11px;font-weight:800;border-radius:10px;padding:2px}'
           '& .bt{position:absolute;left:24px;right:24px;bottom:84px;background:var(--ac2);color:var(--card);border-radius:30px;padding:17px;text-align:center;font-weight:800;font-size:17px}'
           '& .ft{position:absolute;left:20px;right:20px;bottom:20px;font-size:10px;color:var(--sub);text-align:center;line-height:1.3}')
    body = (f'<div class="tp"><span class="x">{I("kreuz", 24, 2)}</span><div style="width:64px;height:64px;border-radius:50%;background:var(--hair);margin:0 auto"></div>'
            '<h1>Hol dir Gold</h1><p>Sieh, wer dich geliked hat, bevor du wischst.</p><div class="dots"><i></i><i></i><i></i><i></i><i></i></div></div>'
            '<div class="tr"><div><b>1</b>Monat<small>29,99 €/Monat</small></div><div class="on"><span class="lb">BELIEBT</span><b>6</b>Monate<small>16,66 €/Monat</small><small style="color:var(--ac2);font-weight:700">Spare 44 %</small></div><div><b>12</b>Monate<small>12,49 €/Monat</small><small style="color:var(--ac2);font-weight:700">Spare 58 %</small></div></div>'
            '<div class="bt">Weiter</div><div class="ft">Mit Tippen auf Weiter wird dein Konto belastet. Das Abo verlängert sich automatisch zum gleichen Preis und für die gleiche Laufzeit, bis du in den Einstellungen kündigst …</div>')
    return dict(name="So macht es der Marktführer (Tinder)", marke="marktfuehrer",
                text="Nachzeichnung: dunkler Kopf mit Funktions-Karussell, drei Laufzeit-Kästen mit „Beliebt“ und „Spare %“, runder Knopf „Weiter“, Kleingedrucktes unten. Preise nur pro Monat umgerechnet.",
                html=wrap(c, css, body))


def v_vergleich():
    c = "g7v"
    css = ('& .hd{padding:2px 16px 0;display:flex;justify-content:space-between}& h1{margin:6px 16px 0;font-family:var(--font-head);font-size:32px;font-weight:400;line-height:1.05}'
           '& .ld{margin:6px 16px 0;font-size:14px;color:var(--sub)}'
           '& table{margin:14px 16px 0;width:358px;border-collapse:collapse;font-size:14px}& th{text-align:left;font-size:11.5px;letter-spacing:.08em;color:var(--sub);padding:4px 0;border-bottom:var(--rule) solid var(--line)}'
           '& td{padding:8px 0;border-bottom:1px solid var(--hair)}& td.c{font-size:15px;text-align:center;width:76px;font-weight:700}& th.c{text-align:center}& .pl{background:var(--tint)}'
           '& .op{margin:16px 16px 0;border:1px solid var(--line)}& .op div{display:flex;align-items:center;gap:10px;padding:11px 12px;border-bottom:1px solid var(--hair)}& .op div:last-child{border:0}'
           '& .op i{width:18px;height:18px;border:2px solid var(--line);border-radius:50%}& .op .on i{border:6px solid var(--ac)}& .op b{flex:1}& .op small{color:var(--sub);font-size:12.5px}'
           '& .bt{position:absolute;left:16px;right:16px;bottom:74px;background:var(--ac);color:var(--onac);padding:15px;text-align:center;font-weight:700;border-radius:var(--radius)}'
           '& .ft{position:absolute;left:16px;right:16px;bottom:16px;font-size:11.5px;color:var(--sub);line-height:1.35;display:flex;justify-content:space-between;gap:12px}')
    body = (SB + f'<div class="hd">{I("kreuz", 22, 2)}<span class="s">Käufe wiederherstellen</span></div>'
            '<h1>Verabredet Plus</h1><div class="ld">Mehr Pläne und Bewerbungen. Niemand kann sich nach oben kaufen.</div>'
            '<table><tr><th></th><th class="c">GRATIS</th><th class="c pl">PLUS</th></tr>'
            '<tr><td>Eigene Pläne gleichzeitig</td><td class="c">1</td><td class="c pl">3</td></tr>'
            '<tr><td>Bewerbungen pro Woche</td><td class="c">2</td><td class="c pl">5</td></tr>'
            '<tr><td>Foto-Rat</td><td class="c">1× im Mon.</td><td class="c pl">immer</td></tr>'
            '<tr><td>Echtheits-Prüfung</td><td class="c">ja</td><td class="c pl">ja</td></tr>'
            '<tr><td>Weiter oben im Wochenblatt</td><td class="c">nein</td><td class="c pl">nein</td></tr></table>'
            '<div class="op"><div class="on"><i></i><b>Jahr · 59,99 €</b><small>= 5,00 € im Monat</small></div><div><i></i><b>Monat · 9,99 €</b><small>monatlich kündbar</small></div></div>'
            '<div class="bt">Plus für 59,99 € im Jahr</div>'
            '<div class="ft"><span>Verlängert sich automatisch, kündbar in den iPhone-Einstellungen bis 24 Std. vor Ablauf. Kein Wochenabo.</span><span style="white-space:nowrap">Bedingungen</span></div>')
    return dict(name="Gratis gegen Plus, Zeile für Zeile", marke="empfehlung",
                text="Eine ehrliche Vergleichstabelle Gratis | Plus mit echten Zahlen (1/3 Pläne, 2/5 Bewerbungen) und der Zeile „Weiter oben im Wochenblatt: nein / nein“. Zwei Preise als Liste mit Umrechnung, Knopf nennt den Jahrespreis, Kleingedrucktes in normaler Größe.",
                html=wrap(c, css, body))


def v_karten():
    c = "g7k"
    css = ('& h1{margin:8px 16px 0;font-family:var(--font-head);font-size:30px}& .ld{margin:4px 16px 12px;font-size:14px;color:var(--sub)}'
           '& .tk{margin:0 16px 12px;display:flex;border:var(--rule) solid var(--line);background:var(--card);border-radius:var(--radius)}& .tk.on{border-color:var(--ac);box-shadow:inset 0 0 0 2px var(--ac)}'
           '& .st{width:110px;flex:none;border-right:2px dotted var(--hair);padding:14px 10px;text-align:center}& .st b{font-family:var(--font-num);font-size:30px;display:block;line-height:1}& .st small{font-size:12px;color:var(--sub)}'
           '& .mn{padding:12px;font-size:13.5px}& .mn b{font-size:16px;display:block;margin-bottom:4px}'
           '& .no{margin:4px 16px;font-size:13px;display:flex;gap:6px;align-items:center}'
           '& .bt{position:absolute;left:16px;right:16px;bottom:40px;background:var(--ac);color:var(--onac);padding:15px;text-align:center;font-weight:700;border-radius:var(--radius)}')
    body = (SB + f'<div class="r" style="padding:2px 16px">{I("kreuz", 22, 2)}</div><h1>Gratis oder Plus, kein Trick</h1><div class="ld">Gratis bleibt gratis. Plus gibt dir mehr Pläne, nicht mehr Sichtbarkeit.</div>'
            '<div class="tk"><div class="st"><small>GRATIS</small><b>0 €</b></div><div class="mn"><b>Jede Woche</b>1 eigener Plan · 2 Bewerbungen · Echtheits-Prüfung</div></div>'
            '<div class="tk on"><div class="st"><small>PLUS · JAHR</small><b>59,99</b><small>5,00 €/Monat</small></div><div class="mn"><b>Jede Woche</b>3 eigene Pläne · 5 Bewerbungen · Foto-Rat immer</div></div>'
            '<div class="tk"><div class="st"><small>PLUS · MONAT</small><b>9,99</b><small>monatlich kündbar</small></div><div class="mn"><b>Wie Jahr</b>jederzeit in den iPhone-Einstellungen kündbar</div></div>'
            f'<div class="no">{I("kreuz", 15, 2)}Kein Boost, kein Vorrang, keine Werbung</div><div class="no">{I("kreuz", 15, 2)}Kein Wochenabo</div>'
            '<div class="bt">Jahreskarte nehmen · 59,99 €</div>')
    return dict(name="Drei Karten mit Abschnitt", marke="",
                text="Gratis, Plus Jahr und Plus Monat als drei Karten mit Preis im Abschnitt; darunter, was es nicht gibt (Boost, Vorrang, Wochenabo).",
                html=wrap(c, css, body))


def v_rechnung():
    c = "g7r"
    css = ('& .pa{margin:12px 16px 0;background:var(--card);border:1px solid var(--line);padding:16px;border-radius:var(--radius);font-size:14.5px}'
           '& h1{font-family:var(--font-head);font-size:24px;margin-bottom:10px}& .ln{display:flex;justify-content:space-between;padding:5px 0;border-bottom:1px dotted var(--hair)}'
           '& .sum{display:flex;justify-content:space-between;border-top:var(--rule) solid var(--line);margin-top:8px;padding-top:8px;font-weight:700;font-size:17px}& .sum .n{font-size:22px}'
           '& .hd{font-size:11.5px;font-weight:700;letter-spacing:.08em;color:var(--sub);margin-top:14px}'
           '& .bt{position:absolute;left:16px;right:16px;bottom:96px;background:var(--ac);color:var(--onac);padding:15px;text-align:center;font-weight:700;border-radius:var(--radius)}'
           '& .b2{position:absolute;left:16px;right:16px;bottom:40px;text-align:center;font-weight:700;color:var(--ac)}')
    body = (SB + f'<div class="r" style="padding:2px 16px;justify-content:space-between">{I("kreuz", 22, 2)}<span class="s" style="font-size:13px">Wiederherstellen</span></div>'
            '<div class="pa"><h1>Was Plus kostet</h1>'
            '<div class="ln"><span>12 Monate Plus</span><span class="n">59,99 €</span></div><div class="ln"><span>entspricht pro Monat</span><span class="n">5,00 €</span></div><div class="ln"><span>statt monatlich</span><span class="n">9,99 €</span></div>'
            '<div class="sum"><span>Du sparst im Jahr</span><span class="n">59,89 €</span></div>'
            '<div class="hd">DU BEKOMMST</div><div class="ln"><span>Pläne gleichzeitig</span><span>3 statt 1</span></div><div class="ln"><span>Bewerbungen pro Woche</span><span>5 statt 2</span></div><div class="ln"><span>Foto-Rat</span><span>unbegrenzt</span></div>'
            '<div class="hd">DU BEKOMMST NICHT</div><div class="ln"><span>Vorrang, Boost, Hervorhebung</span><span>gibt es nicht</span></div><div class="ln"><span>Sehen, wer dich mag</span><span>gibt es nicht</span></div></div>'
            '<div class="bt">Jahr für 59,99 € abschließen</div><div class="b2">Lieber monatlich (9,99 €)</div>')
    return dict(name="Rechnung zum Nachrechnen", marke="",
                text="Eine Quittung: Jahrespreis, Monatspreis, Ersparnis als Summe; darunter „Du bekommst“ und „Du bekommst nicht“ (Vorrang, Boost). Monatsabo als zweite Zeile.",
                html=wrap(c, css, body))


def v_streifen():
    c = "g7s"
    css = ('& h1{margin:8px 16px 0;font-family:var(--font-head);font-size:28px;line-height:1.1}& .gp{margin:18px 16px 0}& .gp .lb{font-size:12px;font-weight:700;letter-spacing:.08em;color:var(--sub);margin-bottom:6px}'
           '& .rw{display:flex;align-items:center;gap:8px;margin-bottom:8px;font-size:13.5px}& .rw span{width:56px;flex:none}& .bx{display:flex;gap:4px}& .bx i{width:30px;height:30px;border:2px solid var(--line)}& .bx i.f{background:var(--ac);border-color:var(--ac)}'
           '& .pr{position:absolute;left:16px;right:16px;bottom:88px;display:flex;gap:8px}& .pr div{flex:1;border:var(--rule) solid var(--line);padding:12px;border-radius:var(--radius)}& .pr .on{background:var(--ac);color:var(--onac);border-color:var(--ac)}'
           '& .pr b{font-family:var(--font-num);font-size:24px;display:block}& .pr small{font-size:12px}& .ft{position:absolute;left:16px;right:16px;bottom:30px;font-size:12px;color:var(--sub)}')
    def bx(n, f):
        return '<div class="bx">' + "".join(f'<i class="{"f" if k < f else ""}"></i>' for k in range(n)) + '</div>'
    body = (SB + f'<div class="r" style="padding:2px 16px">{I("kreuz", 22, 2)}</div><h1>Mehr Pläne pro Woche</h1>'
            f'<div class="gp"><div class="lb">BEWERBUNGEN PRO WOCHE</div><div class="rw"><span>Gratis</span>{bx(5, 2)}</div><div class="rw"><span>Plus</span>{bx(5, 5)}</div></div>'
            f'<div class="gp"><div class="lb">EIGENE PLÄNE GLEICHZEITIG</div><div class="rw"><span>Gratis</span>{bx(3, 1)}</div><div class="rw"><span>Plus</span>{bx(3, 3)}</div></div>'
            '<div class="gp" style="font-size:14px">Alle stehen gleich im Wochenblatt. Kein Boost.</div>'
            '<div class="pr"><div class="on"><small>Jahr</small><b>59,99 €</b><small>5,00 € / Monat</small></div><div><small>Monat</small><b>9,99 €</b><small>kündbar</small></div></div>'
            '<div class="ft">Abo über Apple, kündbar in den iPhone-Einstellungen.</div>')
    return dict(name="Kästchen statt Versprechen", marke="",
                text="Was Plus ändert, als gefüllte Kästchen (2 von 5 Bewerbungen, 1 von 3 Plänen gegen alle); zwei Preis-Felder nebeneinander unten.",
                html=wrap(c, css, body))


def varianten():
    return [m(), v_vergleich(), v_karten(), v_rechnung(), v_streifen()]
