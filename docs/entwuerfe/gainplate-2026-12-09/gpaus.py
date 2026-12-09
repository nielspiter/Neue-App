import json, os, re
exec(open('/tmp/claude-0/s/077261698456/scratchpad/bin/gpvar.py').read())
V2 = json.load(open('/tmp/claude-0/s/077261698456/scratchpad/gpvar2/variants.json'))
H2 = {"Fortschritt": 668, "Profil": 688}

def chip(o):
    if o == "A": return ("Satz A · meine Entwürfe", "#E3F1E8", G)
    if o == "B": return ("Satz B · zweites Modell", "#EFE9DA", "#5A4A1E")
    return ("Neu · nach Ihrer Rückmeldung", "#E7EEF8", UNDER)

def frame(body, rank, name, origin, desc):
    t, bg, c = chip(origin)
    first = rank == 1
    return f'''<div style="width: 272px; display: flex; flex-direction: column; gap: 8px">
<div style="display: flex; align-items: center; gap: 8px; min-height: 36px"><div style="flex-shrink: 0; padding: 3px 9px; border-radius: 10px; background: {G if first else "#FFFFFF"}; border: 1px solid {G}; color: {"#FFFFFF" if first else TX}; font-size: 12px; font-weight: 800; white-space: nowrap">{rank if isinstance(rank,str) else "Platz "+str(rank)}</div><div style="font-size: 14px; font-weight: 700; color: {TX}">{name}</div></div>
<div style="align-self: flex-start; padding: 3px 8px; border-radius: 8px; background: {bg}; color: {c}; font-size: 11px; font-weight: 700">{t}</div>
{body}
<div style="font-size: 12px; color: {MU}; line-height: 1.45">{desc}</div>
</div>'''

def mine(p, rank, name, origin, desc):
    a = p.index('<div style="position: relative; width: 272px; height:')
    b = p.rindex('<div style="font-size: 12px; color: ')
    return frame(p[a:b], rank, name, origin, desc)

def theirs(key, idx, rank, desc, name=None):
    e = V2[key][idx]
    h = H2.get(key, 548)
    body = f'<div style="position: relative; width: 272px; height: {h+12}px; border-radius: 34px; border: 6px solid #1B1F1C; overflow: hidden; box-sizing: border-box; font-family: Inter, system-ui, sans-serif">{e["html"]}</div>'
    return frame(body, rank, name or e["name"], "B", desc)

def tri(left=True):
    d = "M15 5l-8 7 8 7z" if left else "M9 5l8 7-8 7z"
    return f'<div style="width: 30px; height: 30px; border-radius: 9px; border: 1px solid {LINE}; display: flex; align-items: center; justify-content: center"><svg width="14" height="14" viewBox="0 0 24 24" aria-hidden="true"><path d="{d}" fill="{G}"/></svg></div>'

# ---- Kalender neu: aufgeklappt nach Rückmeldung ----
PH = 790; ACTIVE = "home"
calbtn_on = f'<div style="width: 30px; height: 30px; border-radius: 9px; background: {G}; display: flex; align-items: center; justify-content: center">{icon("cal","#fff",16)}</div>'
head_open = row(f'<div><div style="font-size: 18px; font-weight: 800">Heute</div><div style="font-size: 11px; color: {MU}; white-space: nowrap">Mi, 9. Dezember</div></div>', row(calbtn_on, logo(), gap=8))
monthcard = card(row(tri(True), f'<div style="font-size: 14px; font-weight: 800">Dezember 2026</div>', tri(False)) + month() + small("Tag antippen: Der Monat klappt wieder zu, die Woche zeigt den gewählten Tag.",MU,10))
kcal_small = card(row(small("Kalorien heute",TX,12,700), delta_chip("Noch 1.940")) + f'<div style="font-size: 28px; font-weight: 800">900<span style="font-size: 13px; color: {MU}; font-weight: 500"> kcal gegessen</span></div>' + band_bar() + SOLLTXT)
K_OPEN = phone(head_open + monthcard + kcal_small + nut_field(), 1, "", "")

# ---- Profil neu + Ziel neu berechnen ----
PH = 745; ACTIVE = "user"
def kv(k, v, last=False, strong=False):
    return f'<div style="display: flex; justify-content: space-between; align-items: center; padding: 7px 0; {"" if last else "border-bottom: 1px solid " + LINE}"><div style="font-size: 11px; color: {MU}; font-weight: 600">{k}</div><div style="font-size: {13 if strong else 12}px; font-weight: {800 if strong else 700}; color: {TX}">{v}</div></div>'
def btn(t, filled=True):
    return f'<div style="display: flex; align-items: center; justify-content: center; height: 42px; border-radius: 12px; background: {G if filled else "#fff"}; border: 1px solid {G}; color: {"#fff" if filled else G}; font-size: 13px; font-weight: 700">{t}</div>'
plancard = card(row(small("Dein Plan",TX,12,700), delta_chip("Zunehmen",OK,"#E3F1E8")) + kv("Tagesbedarf","2.540 kcal") + kv("Sollbereich","2.840 bis 3.340 kcal",True,True) + btn("Ziel neu berechnen"))
P_NEW = phone(phead() + plancard
    + pgroups([("Über dich",["ang"]),("Du und die App",["eri","dar"]),("Deine Daten",["exp"]),("Hilfe und Rechtliches",["hil","rec"])])
    + f'<div style="text-align: center; font-size: 11px; font-weight: 700; color: #A3341F; padding: 4px 0">Alles löschen</div>', 1, "", "")

PH = 670
def field(k, v, last=False):
    return f'<div style="display: flex; justify-content: space-between; align-items: center; padding: 8px 0; {"" if last else "border-bottom: 1px solid " + LINE}"><div style="font-size: 11px; font-weight: 600; color: {TX}">{k}</div><div style="display: flex; align-items: center; gap: 4px"><div style="padding: 4px 9px; border-radius: 8px; background: #F2F5F0; border: 1px solid {LINE}; font-size: 12px; font-weight: 700; white-space: nowrap">{v}</div></div></div>'
def nhead(t): return row(f'<div style="font-size: 16px; font-weight: 800; white-space: nowrap">{t}</div>', logo(name=False, size=15))
N_MASK = phone(nhead("Ziel neu berechnen") + small("Schritt 1 von 2 · Deine Angaben",MU,11,600)
    + small("Was möchtest du erreichen?",TX,12,700) + goalseg("Zunehmen")
    + card(field("Geschlecht","Mann") + field("Alter","27 Jahre") + field("Größe","184 cm") + field("Gewicht","79,3 kg") + field("Alltag","überwiegend sitzend") + field("Sport","selten",True), pad=10)
    + small("Vorausgefüllt mit dem, was du schon angegeben hast. Ändere nur, was nicht mehr stimmt.",MU,10)
    + btn("Berechnen"), 1, "", "", tab="")
N_RES = phone(nhead("Ziel neu berechnen") + small("Schritt 2 von 2 · Dein Ergebnis",MU,11,600)
    + card(kv("Grundumsatz (in Ruhe)","1.810 kcal") + kv("Tagesbedarf (mit Alltag)","2.540 kcal",True,True) + small("So wird gerechnet",G,11,700))
    + card(row(small("Dein Sollbereich: Zunehmen",TX,12,700), delta_chip("Empfohlen",OK,"#E3F1E8")) + slider(300,800) + f'<div style="font-size: 18px; font-weight: 800">2.840 bis 3.340 kcal</div>' + small("Von uns empfohlen. Du kannst beide Griffe verschieben, aber nur bis zur Schutzgrenze.",MU,10))
    + small("Gilt ab heute. Frühere Tage behalten ihren alten Sollbereich. Bewegung wird zusätzlich erfasst und ändert das Ziel nicht.",MU,10)
    + btn("Übernehmen") + btn("Zurück zu den Angaben", False), 2, "", "", tab="")

S1 = [
 mine(R[0], 1, "Leiste mit Sollband", "A", "Erfüllt Ihre Rückmeldung am besten: Woche ganz oben, Kalender-Symbol neben GainPlate, der Sollbereich als grünes Band, Nährwerte getrennt. Das zweite Modell hat unabhängig davon dieselbe Form vorgeschlagen (eine waagerechte Bahn mit Zone)."),
 theirs("Heute", 1, 2, "Sehr schnell zu lesen: große Zahl, ein dicker Balken. Vor Ihrer Rückmeldung gezeichnet, darum fehlt der Sollbereich noch. Er ließe sich als Band auf dem Balken ergänzen. Schrift und Abstände wirken hier am feinsten."),
 mine(R[1], 3, "Zonen um den Tagesbedarf", "A", "Zeigt am deutlichsten, in welchem Bereich man landet (Abnehmen, Halten, Zunehmen). Dafür etwas mehr zu lesen als bei Platz 1."),
 theirs("Heute", 0, 4, "Ziel minus gegessen gleich offen, als Rechenzeile. Sehr eigen und klar anders als Cal AI. Zeigt aber nur eine Zielzahl statt eines Bereichs, und die Nährwerte stehen im selben Feld."),
]
S2 = [
 mine(K_OPEN, 1, "Monat klappt an Ort und Stelle auf", "N", "So wie Sie es beschrieben haben: Tippen auf das Kalender-Symbol neben GainPlate, die Woche wird zum Monat, mit Dreiecken links und rechts für den Monat. Die Startseite rutscht nur nach unten, kein eigenes Fenster."),
 theirs("Kalender", 0, 2, "Dieselbe Idee vom zweiten Modell: Der Monat klappt auf, Pfeile wechseln den Monat. Hat zusätzlich den Umschalter Woche, Monat, Jahr. Ohne Jahr wäre der Umschalter überflüssig."),
 theirs("Kalender", 1, 3, "Falls Sie das Jahr doch wollen: zwölf kleine Monate wie im iPhone-Kalender, Tage mit Eintrag grün. Ein Tipp auf einen Monat klappt ihn auf. Beide Modelle raten aber, das Jahr erst einmal wegzulassen."),
 theirs("Kalender", 2, 4, "Die Woche als sieben hohe Kapseln mit Haken an erledigten Tagen. Hübsch und eigen, braucht aber mehr Höhe als die schlichte Woche."),
]
S3 = [
 mine(M[0], 1, "Erhöhter Foto-Knopf in der Mitte", "A", "Beide Modelle setzen dasselbe auf Platz 1: vier Bereiche, in der Mitte ein runder Foto-Knopf, der etwas über die Leiste ragt. So ist es auch schon gebaut."),
 theirs("Leiste", 1, 2, "Die Leiste schwebt als runde Insel über dem Inhalt. Sehr modern und am weitesten weg von Cal AI. Kostet etwas Platz am unteren Rand."),
 theirs("Leiste", 4, 3, "Der Foto-Knopf trägt das Wort „Foto“. Am verständlichsten für neue Nutzer, aber weniger elegant."),
 theirs("Leiste", 2, 4, "Flache Leiste, gewählter Bereich mit Strich oben, Foto-Knopf sitzt in der Leiste. Ruhig, aber der Foto-Knopf fällt weniger auf."),
]
S4 = [
 mine(MV[0], 1, MV_NAMES[0] if 'MV_NAMES' in globals() else "Verbund: Passt noch + Zuletzt", "A", "Ihre beiden Favoriten zusammen. Oben, was noch in den Tag passt, darunter das zuletzt Gegessene. Beim Eintragen sinkt der Rest sofort."),
 theirs("Mahlzeiten", 2, 2, "Dieselbe Idee vom zweiten Modell, mit einem Zusatz, den ich gut finde: Ein kleiner Balken je Mahlzeit zeigt, wie viel vom Rest sie deckt. Den Balken würde ich in Platz 1 übernehmen."),
 mine(MV[1], 3, "Verbund nach Tageszeit", "A", "Reiter für Früh, Mittag, Abend, Snack, darunter was passt. Ordentlich, aber ein Tipp mehr."),
 theirs("Mahlzeiten", 0, 4, "Suche, drei Reiter (Zuletzt, Gemerkt, Alle) und ein Plus je Zeile. Sehr aufgeräumt, zeigt aber nicht, was noch in den Tag passt."),
]
S5 = [
 mine(FN[0], "Platz 1 · oben", "Fortschritt neu: oberer Teil", "A", "Nach Ihrer Rückmeldung gebaut: Ziel und Sollbereich oben, Tageskalorien gegen das grüne Band, Kalorien im Monat mit Ihrer Farbfolge."),
 mine(FN[1], "Platz 1 · unten", "Fortschritt neu: unterer Teil", "A", "Dieselbe Seite weiter unten: Energiebilanz der Woche, Weg zum Zielgewicht und am Ende alle Zahlen."),
 theirs("Fortschritt", 0, 2, "Vom zweiten Modell, vor Ihrer Rückmeldung: Gewicht mit Start, Jetzt und Ziel auf einer Strecke, darunter Kalorien, BMI und Veränderung. Sehr sauber. Die Gewichts-Strecke oben würde ich in Platz 1 übernehmen."),
 theirs("Fortschritt", 2, 3, "Fünf Messstreifen untereinander, alles in einer Karte. Ruhig und leicht zu lesen, aber ohne Ihren Monat in Farben."),
]
S6 = [
 mine(P_NEW, 1, "Plan-Karte oben mit „Ziel neu berechnen“", "N", "Neu nach Ihrer Nachricht: Oben steht der Plan mit Ziel, Tagesbedarf und Sollbereich und der Knopf zum Neu-Berechnen. Darunter das, was man oft braucht, unten abgesetzt „Alles löschen“. Die Reihenfolge stammt vom zweiten Modell: oben das Häufige, unten das Gefährliche."),
 theirs("Profil", 0, 2, "Plan-Karte mit großen Zahlen und drei Gruppen darunter. Vorlage für Platz 1, noch ohne Sollbereich und ohne Neu-Berechnen."),
 mine(PR[2], 3, "Häufiges zuerst", "A", "Ohne Plan-Karte, nur sortiert danach, wie oft man etwas braucht."),
 theirs("Profil", 2, 4, "Schalter für Hell und Dunkel, kg und kcal direkt im Profil, ohne Unterseite. Spart Tipps, macht die Seite aber voller."),
]
S7 = [
 mine(N_MASK, "Schritt 1", "Angaben prüfen", "N", "Eine Maske mit allem, was die Rechnung braucht. Vorausgefüllt aus der ersten Befragung. Die Beispielwerte sind erfunden, nur zur Ansicht."),
 mine(N_RES, "Schritt 2", "Ergebnis und Sollbereich", "N", "Die App rechnet im Handy mit einer festen, anerkannten Formel (keine KI, nichts wird übertragen). Sie zeigt Tagesbedarf und den empfohlenen Sollbereich. Verschieben geht, aber nur bis zur Schutzgrenze."),
 mine(Z[1], "Schutz", "Schutzgrenze beim Abnehmen", "A", "Zu wenig lässt sich nicht einstellen: Der Griff bleibt an der Grenze stehen. Wo sie genau liegt, lege ich Ihnen mit Quellen vor."),
]
S8 = [
 theirs("Gesamtbild", 0, 1, "Warmer, heller Grund in Hafer und ein dunkles Tannengrün. Am weitesten weg vom Weiß-Schwarz von Cal AI und trotzdem leicht. Ehrlich gesagt gefällt mir dieser Satz im Gesamtbild besser als meiner."),
 mine(S[0], 2, "Tiefgrün und Salbei", "A", "Mein Entwurf, gebaut, aber noch nicht in Ihrer Testfassung (dort sehen Sie noch das bisherige Aussehen): kühler grünlicher Grund, tiefgrüne Knöpfe. Sauber, aber näher am üblichen App-Look als Platz 1."),
 theirs("Gesamtbild", 2, 3, "Salbei-Grund, sehr runde Karten ohne Rand. Weich und freundlich, wirkt aber etwas blasser."),
 theirs("Gesamtbild", 1, 4, "Kühles Weiß mit kräftigem Blau. Sachlich und modern, aber Blau ist bei Gesundheits-Apps sehr verbreitet."),
]
HS = json.load(open("/tmp/claude-0/s/077261698456/scratchpad/gpvar-prev/h.json"))
ha = make_page("Auswahl.dc.html", "GainPlate: Auswahl aus beiden Entwurfs-Sätzen",
    "Zwei Sätze mit je 70 Entwürfen: Satz A von mir, Satz B unabhängig vom zweiten Modell gezeichnet. Hier steht je Bildschirm nur die engere Auswahl, in gemeinsamer Rangfolge. Blau markiert ist, was nach Ihrer Rückmeldung neu gezeichnet wurde. Alle Zahlen sind Beispiele.",
    [("a-heute","1 · Startseite","Woche oben, Kalorien gegen den Sollbereich, Nährwerte getrennt.",S1),
     ("a-kal","2 · Kalender","Nur zum Wählen des Tages. Woche und Monat, Jahr höchstens später.",S2),
     ("a-leiste","3 · Menüleiste","Vier Bereiche und der Foto-Knopf in der Mitte.",S3),
     ("a-mahl","4 · Mahlzeiten","Verbund aus „Passt noch in den Tag“ und „Zuletzt gegessen“.",S4),
     ("a-fort","5 · Fortschritt","Ziel und Sollbereich sichtbar, Monat in Farben, am Ende die Zahlen.",S5),
     ("a-profil","6 · Profil","Reihenfolge und der neue Zugang zum Neu-Berechnen.",S6),
     ("a-ziel","7 · Ziel neu berechnen","Neu: aus dem Profil heraus die Angaben prüfen, rechnen lassen und den Sollbereich übernehmen.",S7),
     ("a-bild","8 · Gesamtbild","Farben und Formen für die ganze App.",S8)])
canvas["boards"]["Auswahl.dc.html"] = {"x": 5920, "y": 0, "w": 1280, "h": ha, "title": "Auswahl aus beiden Sätzen", "expand": "fill", "is_interactive": True}
canvas["order"].append("Auswahl.dc.html")
canvas["launch"] = {"view": "focused", "file": "Auswahl.dc.html"}
json.dump(canvas, open(os.path.join(ROOT, "canvas.json"), "w"), ensure_ascii=False, indent=1)
print("Auswahl", os.path.getsize(os.path.join(ROOT,"Auswahl.dc.html")), ha)
