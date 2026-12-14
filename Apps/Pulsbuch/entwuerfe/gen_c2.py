#!/usr/bin/env python3
"""Pulsbuch · Satz C, Runde 2 der Design-Abstimmung (nach Astra frage-design-pulsbuch-1 und zweitem Bewerter).
Verbesserte Platz-1-Bildschirme (Aufbau 2-2-4-2-2-2 nach Astra-Nummern), Marktführer jetzt im eigenen Aussehen
(Blau, Systemschrift, Ampelfarben) statt in unseren Stilfarben. Grundstil-Kandidaten: Praxisblatt (Astra) mit
Messziffern aus Quecksilbersäule, und Quecksilbersäule. Ausgabe c2/entwuerfe.json. Alle Zahlen sind Beispiele."""
import json, pathlib, copy
import gen_c as C
from gen_c import ph, h1, LBL, NUM, HEAD, etikett, saeule

HIER = pathlib.Path(__file__).parent / "c2"
HIER.mkdir(exist_ok=True)

# 14.12.2026 ist ein Montag: Woche Di 8.12. bis Mo 14.12.
WOCHE = [("Di", "8.12.", 131, 84, 124, 79), ("Mi", "9.12.", 138, 87, 126, 80), ("Do", "10.12.", 129, 83, 121, 77),
         ("Fr", "11.12.", 133, 85, 128, 81), ("Sa", "12.12.", 127, 82, 119, 76), ("So", "13.12.", 136, 86, 125, 80),
         ("Mo", "14.12.", 128, 82, None, None)]
werte = [(a, b) for _, _, a, b, _, _ in WOCHE] + [(c, e) for *_, c, e in WOCHE if c]
N = len(werte)
MS = round(sum(a for a, _ in werte) / N); MD = round(sum(b for _, b in werte) / N)
mo = [(a, b) for _, _, a, b, _, _ in WOCHE]; ab = [(c, e) for *_, c, e in WOCHE if c]
MO = f"{round(sum(a for a,_ in mo)/len(mo))}/{round(sum(b for _,b in mo)/len(mo))}"
AB = f"{round(sum(a for a,_ in ab)/len(ab))}/{round(sum(b for _,b in ab)/len(ab))}"
BTN = "font:700 21px var(--font-btn, var(--font))"

def knopf(t, bottom=104):
    return (f'<div style="position:absolute;left:18px;right:18px;bottom:{bottom}px;background:var(--ac2);color:var(--onac2);'
            f'border-radius:var(--radius);padding:17px 0;text-align:center;{BTN}">{t}</div>')

def leiste(on=0):
    out = ('<div style="position:absolute;left:0;right:0;bottom:0;height:88px;background:var(--card);border-top:2px solid var(--line);'
           'display:flex;justify-content:space-around;padding-top:12px;font:600 17px var(--font)">')
    for i, t in enumerate(["Heute", "Verlauf", "Bericht", "Ich"]):
        st = ("color:var(--fg);font-weight:800;border-top:4px solid var(--ac);padding-top:6px" if i == on
              else "color:var(--mute);border-top:4px solid transparent;padding-top:6px")
        out += f'<div style="{st}">{t}</div>'
    return out + "</div>"

def zeile(l, r, sub="", pfeil=False):
    return (f'<div style="display:flex;justify-content:space-between;align-items:center;min-height:50px;border-bottom:1px solid var(--soft)">'
            f'<span style="font-size:17px">{l}' + (f'<br><span style="font-size:15px;color:var(--mute)">{sub}</span>' if sub else "")
            + f'</span><span style="font-size:17px;font-weight:600">{r}{" &#8250;" if pfeil else ""}</span></div>')

def start():
    return ph(h1("Heute", "Montag, 14. Dezember")
        + '<div style="position:relative;height:330px">' + saeule(128, 82, x=22, top=6, h=310, label=False)
        + f'<div style="position:absolute;left:142px;top:6px;right:18px"><div style="{LBL};font-size:14px">Zuletzt · 7:12</div>'
          f'<div style="display:flex;align-items:baseline;gap:10px"><span style="font:600 16px var(--font);width:54px">Oben</span><span style="{NUM};font-size:62px;font-weight:700;line-height:1.05">128</span></div>'
          f'<div style="display:flex;align-items:baseline;gap:10px"><span style="font:600 16px var(--font);width:54px">Unten</span><span style="{NUM};font-size:62px;font-weight:700;line-height:1.05">82</span></div>'
          f'<div style="display:flex;align-items:baseline;gap:10px"><span style="font:600 16px var(--font);width:54px">Puls</span><span style="{NUM};font-size:34px;font-weight:700">64</span></div>'
          f'<div style="font-size:15px;color:var(--mute);margin-top:6px">mmHg · Ihr eingetragenes Ziel: unter 135/85</div></div></div>'
        + '<div style="margin:4px 18px;border-top:2px solid var(--line)">'
        + zeile("Morgens", "Eingetragen 7:12") + zeile("Abends", "Erinnerung 20:00") + '</div>'
        + knopf("Wert eintragen") + leiste(0))

def eintragen():
    keys = "".join(f'<div style="background:var(--card);border:2px solid var(--soft);border-radius:var(--radius);padding:12px 0;text-align:center;{NUM};font-size:28px">{k}</div>' for k in "123456789")
    keys += f'<div style="padding:14px 0;text-align:center;font:600 17px var(--font)">Weiter</div><div style="background:var(--card);border:2px solid var(--soft);border-radius:var(--radius);padding:12px 0;text-align:center;{NUM};font-size:28px">0</div><div style="padding:12px 0;text-align:center;font-size:24px">&#9003;</div>'
    def feld(l, w, on):
        rand = "3px solid var(--ac)" if on else "2px solid var(--line)"
        return (f'<div style="flex:1;border:{rand};border-radius:var(--radius);padding:6px 8px;background:var(--card)">'
                f'<div style="font:700 15px var(--font)">{l}</div><div style="{NUM};font-size:40px;font-weight:700">{w}</div></div>')
    return ph('<div style="display:flex;justify-content:space-between;padding:8px 22px;font:600 17px var(--font)"><span style="color:var(--ac)">Abbrechen</span><span>Heute, 7:12 · <u>Ändern</u></span></div>'
        + h1("Wert eintragen")
        + '<div style="display:flex;gap:10px;padding:4px 18px">' + feld("Oben", "128", False) + feld("Unten", "82", False) + feld("Puls", "6&#9474;", True) + '</div>'
        + '<div style="padding:12px 18px 0"><div style="font:700 15px var(--font);margin-bottom:6px">Tageszeit</div>' + etikett("Morgens", True) + etikett("Abends")
        + '<div style="font:600 17px var(--font);color:var(--ac);margin:6px 0 4px">+ Stichwort hinzufügen</div></div>'
        + f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;padding:6px 18px">{keys}</div>'
        + knopf("Speichern", 22))

def verlauf():
    rows = ""
    for d, dt, a, b, c, e in WOCHE[::-1]:
        rows += (f'<div style="border-bottom:1px solid var(--soft);padding:7px 0"><div style="font:700 16px var(--font)">{d} {dt}</div>'
                 f'<div style="display:flex"><span style="flex:1;font-size:15px;color:var(--mute)">Morgens <b style="{NUM};font-size:20px;color:var(--fg)">{a}/{b}</b></span>'
                 f'<span style="flex:1;font-size:15px;color:var(--mute)">Abends <b style="{NUM};font-size:20px;color:var(--fg)">{(str(c)+"/"+str(e)) if c else "–"}</b></span></div></div>')
    return ph(h1("Verlauf") + '<div style="padding:0 18px">' + etikett("7 Tage", True) + etikett("30 Tage") + etikett("Alle") + etikett("Stichwort &#9662;") + '</div>'
        + f'<div style="margin:4px 18px;border:2px solid var(--line);border-radius:var(--radius);padding:8px 12px;display:flex;justify-content:space-between;align-items:center"><span style="font:600 16px var(--font)">Durchschnitt · {N} Messungen</span><span style="{NUM};font-size:24px;font-weight:700">{MS}/{MD}</span></div>'
        + f'<div style="padding:0 18px">{rows}</div>' + knopf("Wert eintragen") + leiste(1))

def bericht():
    H, lo = 260, 60
    y = lambda v: H - (v - lo) / (150 - lo) * H
    s = f'<div style="position:relative;height:{H+30}px;margin:6px 0">'
    for v in (60, 80, 100, 120, 140):
        s += f'<div style="position:absolute;left:14px;top:{y(v)-9}px;width:34px;text-align:right;{NUM};font-size:13px">{v}</div><div style="position:absolute;left:54px;right:18px;top:{y(v)}px;border-top:1px solid var(--soft)"></div>'
    for v, t in ((135, "Ihr Ziel oben 135"), (85, "Ihr Ziel unten 85")):
        s += f'<div style="position:absolute;left:54px;right:18px;top:{y(v)}px;border-top:2px dashed var(--fg)"></div>'
    for i, (d, dt, a, b, c, e) in enumerate(WOCHE):
        x = 66 + i * 44
        s += f'<div style="position:absolute;left:{x}px;top:{y(a)}px;width:12px;height:{y(b)-y(a)}px;background:var(--ac)"></div>'
        if c:
            s += f'<div style="position:absolute;left:{x+15}px;top:{y(c)}px;width:12px;height:{y(e)-y(c)}px;border:2px solid var(--ac);box-sizing:border-box"></div>'
        s += f'<div style="position:absolute;left:{x}px;top:{H+8}px;font:600 14px var(--font)">{d}</div>'
    s += '</div>'
    return ph(h1("Bericht", "8. bis 14. Dezember · 13 Messungen") + '<div style="padding:0 18px">' + etikett("7 Tage", True) + etikett("30 Tage") + etikett("90 Tage") + '</div>'
        + '<div style="padding:4px 18px;font:600 15px var(--font)"><span style="display:inline-block;width:12px;height:14px;background:var(--ac);vertical-align:-2px"></span> morgens &nbsp; <span style="display:inline-block;width:12px;height:14px;border:2px solid var(--ac);box-sizing:border-box;vertical-align:-2px"></span> abends &nbsp; - - - Ihre Ziele 135 und 85<br>Säule = unterer bis oberer Wert (mmHg)</div>'
        + s + '<div style="padding:0 18px">' + zeile("Durchschnitt morgens", MO) + zeile("Durchschnitt abends", AB) + '</div>'
        + knopf("PDF für die Praxis · Vorschau", 160) + '<div style="position:absolute;left:0;right:0;bottom:118px;text-align:center;font:600 17px var(--font);color:var(--ac)">CSV exportieren</div>' + leiste(2))

def ich():
    sw = '<span style="display:inline-block;width:50px;height:30px;border-radius:15px;background:var(--ac);position:relative;vertical-align:middle"><span style="position:absolute;right:3px;top:3px;width:24px;height:24px;border-radius:50%;background:#fff"></span></span>'
    return ph(h1("Ich") + '<div style="margin:4px 18px;border:2px solid var(--line);border-radius:var(--radius);padding:4px 14px;background:var(--card)">'
        + '<div style="font:700 17px var(--font);padding-top:8px">Ihre Messvorgaben</div><div style="font-size:15px;color:var(--mute)">selbst eingetragen, wie mit der Praxis vereinbart</div>'
        + zeile("Ziel", "unter 135/85 · Ändern") + zeile("Messzeiten", "7:00 und 20:00 · Ändern") + zeile("Erinnerung", sw) + '</div>'
        + '<div style="padding:6px 22px">' + zeile("Daten exportieren (PDF, CSV)", "", pfeil=True) + zeile("Sprache", "Wie das iPhone", pfeil=True) + zeile("Abo verwalten oder kündigen", "", pfeil=True) + zeile("Hilfe und Datenschutz", "", pfeil=True) + '</div>'
        + '<div style="padding:6px 22px;font-size:16px;line-height:1.4">Pulsbuch misst keinen Blutdruck.<br>Ihre Einträge werden auf diesem iPhone gespeichert.</div>' + leiste(3))

# Marktführer im eigenen Aussehen (keine Stilfarben)
SBP = {"var(--ac2)": "#E53935", "var(--onac2)": "#FFFFFF", "var(--onac)": "#FFFFFF", "var(--ac)": "#1E63C6", "var(--bg)": "#F2F2F7",
       "var(--card)": "#FFFFFF", "var(--fg)": "#111111", "var(--mute)": "#6B6B70", "var(--soft)": "#E5E5EA", "var(--line)": "#C7C7CC",
       "var(--font-head)": "-apple-system,'Helvetica Neue',Arial,sans-serif", "var(--font-num)": "-apple-system,'Helvetica Neue',Arial,sans-serif",
       "var(--font)": "-apple-system,'Helvetica Neue',Arial,sans-serif", "var(--radius)": "10px", "var(--bw)": "1px", "var(--tt)": "none", "var(--hw)": "700"}
def eigen(h):
    for k, v in SBP.items():
        h = h.replace(k, v)
    return h

R1 = {b["titel"]: b for b in C.BILDSCHIRME}
NEU = [("Startseite „Heute“", "Säule und Tageszeiten (Runde 2)", start), ("Wert eintragen", "Drei Felder mit Rahmen, Datum änderbar (Runde 2)", eintragen),
       ("Menüleiste", "Vier Wortreiter, Eintragen als Knopf auf der Seite (Runde 2)", None), ("Verlauf", "Tage mit Morgens/Abends untereinander (Runde 2)", verlauf),
       ("Bericht und Diagramm", "Spannen mit getrennten Zielen, Achse, Legende (Runde 2)", bericht), ("Profil „Ich“", "Ihre Messvorgaben + Liste (Runde 2)", ich)]

STILE = copy.deepcopy(C.STILE)
for s in STILE:
    s["vars"]["--font-btn"] = s["vars"]["--font"]
    if s["id"] == "praxis":
        s["marke"] = "empfehlung"
        s["fonts"] = s["fonts"].replace("&display", "&family=Azeret+Mono:wght@500;700&display")
        s["vars"]["--font-num"] = "'Azeret Mono', ui-monospace, monospace"
        s["text"] += " Runde 2 (Astra-Vorschlag übernommen): Messziffern in Azeret Mono statt Courier, Knöpfe und Fließtext in Public Sans, Senf nur als Handlungsfarbe, keine Unterstreichung von Werten."
    elif s["id"] == "saeule":
        s["marke"] = ""

if __name__ == "__main__":
    out = []
    for titel, name, fn in NEU:
        m = next(v for v in R1[titel]["varianten"] if v["marke"] == "marktfuehrer")
        if fn is None:  # Menüleiste: auf jedem Bildschirm sichtbar, kein eigenes Bild
            continue
        html = fn()
        out.append({"titel": titel, "varianten": [
            {"name": m["name"], "marke": "marktfuehrer", "text": m["text"] + " Runde 2: im eigenen Aussehen des Marktführers gezeichnet.", "html": eigen(m["html"])},
            {"name": name, "marke": "empfehlung", "text": "Platz 1 nach Runde 1, verbessert nach Astra und zweitem Bewerter.", "html": html}]})
    (HIER / "entwuerfe.json").write_text(json.dumps({"stile": STILE, "bildschirme": out}, ensure_ascii=False, indent=1))
    print("ok", N, "Messungen, Mittel", MS, MD, "morgens", MO, "abends", AB)
