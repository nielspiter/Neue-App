from common import *

BED = "Du musst Fahrzeugen auf der kreuzenden Straße Vorfahrt lassen. Anhalten nur, wenn jemand kommt."
FRAGEN = ["Wer darf zuerst fahren? (Kreuzung mit Zeichen 205)", "Wie verhalten Sie sich vor diesem Zeichen?", "Was gilt hier für Radfahrer auf dem Radweg?"]

def drei(n):
    return "".join(f'<i style="display:inline-block;width:22px;height:8px;margin-right:3px;background:{"var(--ok)" if i < n else "var(--line)"}"></i>' for i in range(3))

# ---------- V1 Marktführer: Verkehrszeichen-Ansicht (theorie24 hat keine Kamera) ----------
v1 = wrap(sb() +
    '<div style="display:flex;align-items:center;gap:10px;padding:4px 16px 12px;font-size:15px"><span style="color:var(--ac);font-weight:700">‹ Zeichen</span></div>'
    '<div style="margin:0 16px;display:flex;border:1px solid var(--ac);border-radius:8px;overflow:hidden;font-size:13px;font-weight:600">'
    '<div style="flex:1;text-align:center;padding:7px;color:var(--ac)">Gefahr</div><div style="flex:1;text-align:center;padding:7px;background:var(--ac);color:var(--onac)">Vorschrift</div>'
    '<div style="flex:1;text-align:center;padding:7px;color:var(--ac)">Richtzeichen</div></div>'
    '<div style="margin:24px 16px 0;padding:30px 0;background:var(--card);border-radius:var(--radius);border:1px solid var(--line);text-align:center">' + vg(150) + '</div>'
    '<div style="padding:18px 16px 0;font-size:13px;color:var(--mute)">Zeichen 205</div>'
    '<div style="padding:2px 16px 0;font-size:24px;font-weight:700">Vorfahrt gewähren!</div>'
    '<div style="padding:10px 16px 0;font-size:16px;line-height:1.5">Wer ein Fahrzeug führt, muss Vorfahrt gewähren. Das Zeichen steht vor der Kreuzung oder Einmündung.</div>'
    '<div style="padding:22px 16px 8px;font-size:15px;font-weight:700">Ähnliche Zeichen</div>'
    '<div style="display:flex;gap:12px;padding:0 16px">'
    + "".join(f'<div style="width:78px;height:78px;background:var(--card);border:1px solid var(--line);border-radius:var(--radius);display:flex;align-items:center;justify-content:center">{s}</div>' for s in (stopp(46), vstr(46), gefahr(46))) +
    '</div>' + tabs_mf("Lernen"))

# ---------- V2 Empfehlung: Foto mit Erkennungsrahmen, Ergebnis mit Sicherheit, passende Fragen ----------
v2 = wrap('<div style="position:relative">' + foto_schild(300) +
    '<div style="position:absolute;top:0;left:0;right:0">' + sb() + '</div>'
    '<div style="position:absolute;left:16px;bottom:12px;padding:4px 10px;background:var(--bg);font-size:12.5px;border-radius:var(--radius)">Foto wird nicht gespeichert</div></div>'
    '<div style="padding:16px 20px 0">'
    '<div style="font-size:13px;color:var(--mute)">Zeichen 205 · Vorschriftzeichen</div>'
    f'<div style="{H};font-size:38px;font-weight:700;line-height:1.05">Vorfahrt gewähren</div>'
    f'<div style="display:flex;align-items:center;gap:8px;margin-top:10px;font-size:14px"><span style="flex:none">{drei(3)}</span><span><b>Sicherheit hoch</b> · eindeutig</span></div>'
    f'<div style="font-size:16px;line-height:1.45;margin-top:12px">{BED}</div>'
    '<div style="margin-top:12px;padding:10px 12px;border-left:4px solid var(--ac);background:var(--card);font-size:14px;line-height:1.4">'
    '<b>Nicht verwechseln:</b> Bei „Stopp“ (Zeichen 206) musst du immer anhalten.</div>'
    '</div>'
    '<div style="position:absolute;left:20px;right:20px;bottom:100px">' + btn("3 passende Fragen üben") +
    '<div style="text-align:center;font-size:12.5px;color:var(--mute);margin-top:8px">Noch 2 von 3 Gratis-Fotos</div></div>'
    + tabs("Schilder"))

# ---------- V3 Schild als Held, Foto klein, Fragen direkt antippbar ----------
v3 = wrap(sb() +
    '<div style="display:flex;gap:16px;align-items:center;padding:6px 20px 0">' + vg(120) +
    f'<div><div style="font-size:12px;letter-spacing:.08em;font-weight:800;color:var(--ac)">ERKANNT</div><div style="{H};font-size:28px;font-weight:700;line-height:1.05">Vorfahrt<br>gewähren</div>'
    '<div style="font-size:13px;color:var(--mute);margin-top:4px">Zeichen 205</div></div></div>'
    '<div style="display:flex;gap:12px;align-items:center;margin:16px 20px 0;padding:10px;border:1.5px solid var(--line);border-radius:var(--radius)">'
    '<div style="width:64px;height:48px;overflow:hidden;border-radius:var(--radius)">' + foto_schild(48) + '</div>'
    '<div style="font-size:13.5px;line-height:1.35"><b>Sicher erkannt</b> (hoch)<br><span style="color:var(--mute)">Dein Foto · nicht gespeichert</span></div></div>'
    f'<div style="padding:18px 20px 0;{H};font-size:18px;font-weight:700">Das sagt das Schild</div>'
    '<div style="padding:0 20px;font-size:15.5px;line-height:1.4">'
    + "".join(f'<div style="display:flex;gap:12px;padding:9px 0;border-bottom:1px dashed var(--line)"><b style="{H};width:16px">{i}</b><span>{t}</span></div>'
              for i, t in enumerate(["Die kreuzende Straße hat Vorfahrt.", "Langsam ran, schauen, nur bei Verkehr anhalten.", "Steht oft mit Haltlinie oder Zusatzzeichen."], 1)) +
    f'</div><div style="padding:18px 20px 4px;{H};font-size:18px;font-weight:700">Gleich üben</div><div style="padding:0 20px">'
    + "".join(f'<div style="display:flex;justify-content:space-between;align-items:center;padding:11px 0;border-bottom:1px solid var(--line);font-size:15px"><span>{q}</span>'
              f'<svg width="18" height="14" viewBox="0 0 22 16" style="fill:none;stroke:var(--ac);stroke-width:2.6;flex:none"><path d="M0 8h19M13 2l6 6-6 6"/></svg></div>' for q in FRAGEN) +
    '</div>' + tabs("Schilder"))

# ---------- V4 Vergleich: erkannt gegen die zwei häufigsten Verwechslungen ----------
def spalte(svg, name, regel, hl=False):
    return (f'<div style="flex:1;padding:14px 8px;text-align:center;border:{"3px solid var(--ac)" if hl else "1.5px solid var(--line)"};border-radius:var(--radius)">'
            f'<div style="height:64px;display:flex;align-items:center;justify-content:center">{svg}</div>'
            f'<div style="font-size:14px;font-weight:800;margin-top:8px;line-height:1.2">{name}</div><div style="font-size:12.5px;color:var(--mute);margin-top:6px;line-height:1.3">{regel}</div></div>')

v4 = wrap(sb() +
    '<div style="display:flex;gap:14px;padding:6px 20px 0;align-items:center"><div style="width:110px;height:82px;overflow:hidden;border-radius:var(--radius);flex:none">' + foto_schild(82) + '</div>'
    f'<div><div style="font-size:13px;color:var(--mute)">Dein Foto zeigt</div><div style="{H};font-size:26px;font-weight:700;line-height:1.05">Vorfahrt gewähren</div>'
    f'<div style="margin-top:6px;font-size:13px">{drei(3)} hoch</div></div></div>'
    f'<div style="padding:22px 20px 10px;{H};font-size:18px;font-weight:700">Leicht zu verwechseln</div>'
    '<div style="display:flex;gap:8px;padding:0 20px">' + spalte(vg(62), "Vorfahrt gewähren", "anhalten nur bei Verkehr", True)
    + spalte(stopp(58), "Stopp", "immer anhalten, an der Haltlinie") + spalte(vstr(58), "Vorfahrtstraße", "du hast Vorfahrt") + '</div>'
    f'<div style="margin:18px 20px 0;font-size:15.5px;line-height:1.45">{BED}</div>'
    '<div style="position:absolute;left:20px;right:20px;bottom:100px">' + btn("Fragen zu Zeichen 205") + '</div>'
    + tabs("Schilder"))

# ---------- V5 Karteikarte: Schild als Karte, ab in den Lernkasten ----------
v5 = wrap(sb() +
    f'<div style="padding:6px 20px 0;display:flex;justify-content:space-between;align-items:baseline"><div style="{H};font-size:26px;font-weight:700">Schild-Foto</div><div style="font-size:13px;color:var(--mute)">2 von 3 gratis übrig</div></div>'
    '<div style="margin:16px 20px 0;border:2px solid var(--fg);border-radius:var(--radius);background:var(--card);overflow:hidden">'
    '<div style="height:6px;background:var(--ac)"></div>'
    '<div style="display:flex;justify-content:space-between;padding:10px 14px;font-size:12px;font-weight:800;letter-spacing:.06em"><span>ZEICHEN 205</span><span style="color:var(--ok)">SICHER ERKANNT</span></div>'
    '<div style="text-align:center;padding:8px 0 6px">' + vg(150) + '</div>'
    f'<div style="text-align:center;{H};font-size:30px;font-weight:700;padding-bottom:14px">Vorfahrt gewähren</div>'
    f'<div style="border-top:1.5px dashed var(--line);padding:14px;font-size:15.5px;line-height:1.45">{BED}</div></div>'
    '<div style="margin:16px 20px 0;font-size:14px;line-height:1.4;color:var(--mute)">Die Karte landet im Fach <b style="color:var(--fg)">neu</b> und kommt in deiner nächsten Etappe mit 3 Fragen dran.</div>'
    '<div style="position:absolute;left:20px;right:20px;bottom:100px;display:flex;gap:10px">'
    '<div style="flex:1">' + btn("In den Lernkasten", "font-size:16px") + '</div>'
    '<div style="width:60px;height:58px;border:2px solid var(--fg);border-radius:var(--radius);display:flex;align-items:center;justify-content:center">'
    '<svg width="26" height="22" viewBox="0 0 26 22" style="fill:none;stroke:var(--fg);stroke-width:2"><path d="M2 6h5l2-3h8l2 3h5v14H2Z"/><circle cx="13" cy="12" r="4.5"/></svg></div></div>'
    + tabs("Schilder"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Verkehrszeichen-Lexikon", marke="marktfuehrer", html=v1,
         text="theorie24 hat keine Schild-Kamera; nachgezeichnet ist die Verkehrszeichen-Ansicht: Reiter nach Zeichenart, großes Schild, Nummer, Text, ähnliche Zeichen."),
    dict(name="Foto mit Erkennungsrahmen", marke="empfehlung", html=v2,
         text="Das eigene Foto bleibt oben sichtbar, darunter Name, Sicherheitsstufe mit Grund, Bedeutung in einem Satz, eine Verwechslungs-Warnung und direkt „3 passende Fragen üben“."),
    dict(name="Schild groß, Fragen in der Liste", marke="", html=v3,
         text="Das erkannte Schild steht groß, das Foto nur als Beleg klein; Bedeutung in drei nummerierten Sätzen und die passenden Fragen direkt zum Antippen."),
    dict(name="Verwechslungs-Vergleich", marke="", html=v4,
         text="Ergebnis neben den zwei Schildern, mit denen es am häufigsten verwechselt wird – lernt den Unterschied statt nur den Namen."),
    dict(name="Schild als Karteikarte", marke="", html=v5,
         text="Das Ergebnis wird zur Karteikarte, die mit einem Tipp in den Lernkasten wandert; Kamera-Knopf für das nächste Schild daneben."),
]
