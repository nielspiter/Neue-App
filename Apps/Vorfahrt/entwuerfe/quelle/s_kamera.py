from common import *

BED = "Du musst Fahrzeugen auf der kreuzenden Straße Vorfahrt lassen. Anhalten nur, wenn jemand kommt."
FRAGEN = ["Wer darf zuerst fahren? (Kreuzung mit Zeichen 205)", "Wie verhalten Sie sich vor diesem Zeichen?", "Was gilt hier für Radfahrer auf dem Radweg?"]
X = '<svg width="16" height="16" viewBox="0 0 18 18" style="fill:none;stroke:var(--fg);stroke-width:1.6;stroke-linecap:round"><path d="M3 3l12 12M15 3L3 15"/></svg>'

def drei(n):
    return "".join(f'<i style="display:inline-block;width:18px;height:4px;border-radius:2px;margin-right:3px;background:{"var(--fg)" if i < n else "var(--line)"}"></i>' for i in range(3))

# ---------- V1 Marktführer (grau): Verkehrszeichen-Ansicht (theorie24 hat keine Kamera) ----------
v1 = wrap_mf(sb() +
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

# ---------- V2 Empfehlung: eigenes Foto gerundet, Name leicht und groß, Sicherheit, Verwechslung ----------
v2 = wrap(sb() +
    '<div style="margin:6px 20px 0;border-radius:24px;overflow:hidden;position:relative">' + foto_schild(250) +
    '<div style="position:absolute;left:12px;top:12px;width:32px;height:32px;border-radius:50%;background:var(--bg);display:flex;align-items:center;justify-content:center">' + X + '</div>'
    '<div style="position:absolute;left:12px;bottom:12px;padding:5px 11px;background:var(--bg);font-size:12px;border-radius:14px">Foto wird nicht gespeichert</div></div>'
    '<div style="padding:22px 24px 0">'
    + label("Zeichen 205 · Vorschriftzeichen") +
    big("Vorfahrt gewähren", 34, 300, "margin-top:8px;letter-spacing:-.015em") +
    f'<div style="display:flex;align-items:center;gap:8px;margin-top:12px;font-size:13.5px"><span style="display:flex">{drei(3)}</span><span>Sicherheit hoch · eindeutig erkannt</span></div>'
    f'<div style="font-size:16px;line-height:1.5;margin-top:16px">{BED}</div>'
    '<div style="display:flex;gap:14px;align-items:center;margin-top:18px;padding-top:16px;border-top:1px solid var(--line)">' + stopp(30) +
    '<div style="font-size:14px;line-height:1.45"><b style="font-weight:600">Nicht verwechseln:</b> Bei „Stopp“ musst du immer anhalten.</div></div>'
    '</div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:100px">' + btn("3 passende Fragen üben") +
    '<div style="text-align:center;font-size:12px;color:var(--mute);margin-top:8px">Noch 2 von 3 Gratis-Fotos heute</div></div>'
    + tabs("Schilder"))

# ---------- V3 Schild groß gezeichnet, Foto klein als Beleg, Fragen als Liste ----------
v3 = wrap(sb() +
    '<div style="display:flex;justify-content:space-between;align-items:center;padding:6px 24px 0">' + X +
    '<div style="width:64px;height:64px;border-radius:14px;overflow:hidden">' + foto_schild(64) + '</div></div>'
    '<div style="text-align:center;margin-top:8px">' + vg(132) + '</div>'
    '<div style="text-align:center;padding:16px 24px 0">' + label("Zeichen 205 · sicher erkannt") +
    big("Vorfahrt gewähren", 32, 300, "margin-top:6px") + '</div>'
    '<div style="padding:24px 24px 0;font-size:15px;line-height:1.5">'
    + "".join(f'<div style="display:flex;gap:14px;padding:6px 0"><span style="color:var(--mute);font-weight:300;font-size:18px;width:14px">{i}</span><span>{t}</span></div>'
              for i, t in enumerate(["Du lässt die Querstraße zuerst fahren.", "Anhalten nur, wenn dort jemand kommt.", "Oft zusammen mit Zeichen 306 auf der anderen Straße."], 1)) +
    '<div style="font-size:15px;font-weight:600;margin-top:20px">Passende Fragen</div>'
    + "".join(f'<div style="display:flex;justify-content:space-between;align-items:center;gap:10px;padding:13px 0;border-bottom:1px solid var(--line);font-size:14.5px"><span>{q}</span>{CHEV}</div>' for q in FRAGEN[:2]) +
    '</div>' + tabs("Schilder"))

# ---------- V4 Verwechslungs-Vergleich nebeneinander ----------
def spalte(sign, name, satz, on):
    return (f'<div style="flex:1;padding:20px 14px;border-radius:var(--radius);{"box-shadow:inset 0 0 0 1.5px var(--fg)" if on else "background:var(--card)"};text-align:center">'
            f'<div style="height:76px;display:flex;align-items:center;justify-content:center">{sign}</div>'
            f'<div style="font-size:15px;{"font-weight:600" if on else ""};margin-top:12px">{name}</div>'
            f'<div style="font-size:13px;color:var(--mute);margin-top:6px;line-height:1.4">{satz}</div></div>')

v4 = wrap(sb() +
    '<div style="display:flex;gap:14px;align-items:center;padding:6px 24px 0"><div style="width:56px;height:56px;border-radius:14px;overflow:hidden;flex:none">' + foto_schild(56) + '</div>'
    '<div>' + label("Dein Foto zeigt") + '<div style="font-size:20px;font-weight:400">Vorfahrt gewähren</div></div></div>'
    '<div style="padding:34px 24px 0">'
    '<div style="font-size:28px;font-weight:300;line-height:1.2;letter-spacing:-.01em">Der Unterschied,<br>den die Prüfung abfragt:</div>'
    '<div style="display:flex;gap:12px;margin-top:24px">'
    + spalte(vg(76), "Vorfahrt gewähren", "Anhalten nur, wenn jemand kommt.", True)
    + spalte(stopp(70), "Stopp", "Immer anhalten, an der Haltlinie.", False) + '</div>'
    '<div style="display:flex;gap:8px;align-items:center;margin-top:22px;font-size:13.5px;color:var(--mute)"><span style="display:flex">' + drei(3) + '</span>Sicherheit hoch</div>'
    '</div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:100px;display:flex;gap:10px"><div style="width:64px">'
    '<div style="height:54px;border-radius:27px;box-shadow:inset 0 0 0 1px var(--line);display:flex;align-items:center;justify-content:center">'
    '<svg width="22" height="20" viewBox="0 0 22 20" style="fill:none;stroke:var(--fg);stroke-width:1.5;stroke-linejoin:round"><path d="M2 6h4l2-3h6l2 3h4v12H2Z"/><circle cx="11" cy="11" r="4"/></svg></div></div>'
    '<div style="flex:1">' + btn("Beide im Quiz üben") + '</div></div>'
    + tabs("Schilder"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Verkehrszeichen-Lexikon", marke="marktfuehrer", html=v1,
         text="theorie24 hat keine Schild-Kamera; nachgezeichnet (grau) ist die Verkehrszeichen-Ansicht: Reiter nach Zeichenart, großes Schild, Nummer, Text, ähnliche Zeichen."),
    dict(name="Foto und Ergebnis", marke="", html=v2,
         text="Das eigene Foto gerundet oben, darunter der Name groß und leicht, Sicherheit als drei feine Striche, Bedeutung in einem Satz, eine Verwechslungs-Zeile und direkt „3 passende Fragen üben“."),
    dict(name="Schild groß, Foto als Beleg", marke="", html=v3,
         text="Das erkannte Schild gezeichnet in der Mitte, das Foto nur klein oben rechts; Bedeutung in drei nummerierten Sätzen und die passenden Fragen als Liste."),
    dict(name="Verwechslungs-Vergleich", marke="", html=v4,
         text="Ergebnis neben dem Schild, mit dem es am häufigsten verwechselt wird – lernt den Unterschied statt nur den Namen; Kamera-Knopf und „Beide üben“ unten."),
]
