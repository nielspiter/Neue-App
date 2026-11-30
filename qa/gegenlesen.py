#!/usr/bin/env python3
"""Konzept-Gegenlesen durch das stärkste OpenAI-Modell.

Schickt Vorgaben (Schleife, Messlatte, Soll-Konzepte) als Text an OpenAI und legt die Kritik nach
docs/qualitaet/gegenlesen/<Name>.md. Das Modell kritisiert nur. Jede Kritik wird vom Messlatten-Strang geprüft:
übernommen oder mit Begründung verworfen, beides steht in docs/RUNDEN.md.

Anfrage: docs/qualitaet/gegenlesen/anfrage.txt, je Zeile  <Name>: <Datei> <Datei> ...
Austausch in Runden: Liegt eine Datei aus docs/qualitaet/gegenlesen/ bei (frühere Kritik, Stellungnahme), antwortet
das Modell als Erwiderung. Höchstens drei Runden je Thema; Schluss, sobald kein Einwand mit Gewicht "hoch" mehr kommt.
Aufruf: python3 qa/gegenlesen.py   (braucht OPENAI_API_KEY). Kostenbremse: höchstens MAX_AUFTRAEGE je Lauf.
"""
import base64
import datetime, json, os, re, sys, urllib.error, urllib.request

MAX_AUFTRAEGE = 8
MAX_ZEICHEN = 170000
MAX_BILDER = 16
# Vorgabe des Inhabers (28.11.2026): nur das stärkste Modell, kein Rückfall auf ein schwächeres.
MODELLE = [os.environ.get("GEGENLESE_MODELL", "gpt-6.2-astra")]
STUFE = os.environ.get("GEGENLESE_STUFE", "high")
PREISE = {"gpt-6.2-astra": (8.0, 40.0), "gpt-6.2-sol": (2.0, 10.0)}

AUFTRAG = """Du bist ein unabhängiger, sehr kritischer Gutachter. Ein kleines Team baut rund 30 iPhone-Apps nach dem
Muster "Foto rein, KI-Einschätzung raus" (Abo-Apps, ein gemeinsamer technischer Kern, deutscher Markt zuerst,
Nutzerdaten nur lokal, sehr kleines Budget, gebaut und geprüft fast nur von KI-Agenten). Ziel: jede App soll in
ihrer Nische besser sein als die beste bestehende App.

Du bekommst die internen Vorgaben. Deine Aufgabe ist Kritik, kein Lob. Suche gezielt nach:
1. Schwächen und Denkfehlern (was hier funktioniert nicht so, wie die Verfasser glauben?)
2. Lücken (welche Kriterien, Risiken oder Schritte fehlen ganz?)
3. Falschen Gewichtungen (was zählt zu viel, was zu wenig?)
4. Widersprüchen innerhalb der Texte und zwischen ihnen
5. Stellen, an denen sich die Verfasser selbst täuschen können (Scheingenauigkeit, Bauen für die Prüfung,
   KI prüft KI)
6. Wirtschaftlichkeit: Führt dieser Prozess zu Apps, für die Menschen zahlen, oder nur zu hohen Punktzahlen?

Antworte auf Deutsch, in einfacher Sprache, als Markdown. Gliederung:
## Die fünf wichtigsten Einwände (nach Schwere geordnet)
## Weitere Einwände (nummerierte Liste; je Einwand: Stelle im Text, Problem, konkreter Änderungsvorschlag)
## Was fehlt ganz
## Was ich streichen würde
Sei konkret und nenne Dateiname und Abschnitt. Keine Höflichkeitsformeln. Wenn etwas gut ist, erwähne es nicht.
"""


ERWIDERUNG = """Du bist derselbe unabhängige, sehr kritische Gutachter wie in der Runde davor. Du bekommst:
deine frühere Kritik, die Stellungnahme der Verfasser dazu (übernommen oder verworfen, mit Begründung) und die
überarbeiteten Vorgaben. Führe den Austausch weiter, ohne zu wiederholen, was erledigt ist:
1. Welche deiner Einwände wurden nur scheinbar übernommen (steht im überarbeiteten Text wirklich, was behauptet wird)?
2. Welche Ablehnungen der Verfasser sind falsch begründet? Halte nur an Einwänden fest, für die du ein neues
   Argument hast; gib nach, wo die Begründung trägt, und sage das ausdrücklich.
3. Welche neuen gewichtigen Schwächen sind durch die Überarbeitung entstanden oder dir erst jetzt aufgefallen?
4. Wenn du einen Abschnitt besser formulieren kannst, schreibe den neuen Wortlaut aus.

Antworte auf Deutsch, einfache Sprache, Markdown. Gliederung:
## Nur scheinbar übernommen
## Ablehnungen, denen ich widerspreche (mit neuem Argument)
## Ablehnungen, die ich akzeptiere
## Neue gewichtige Einwände
## Vorschläge im Wortlaut
## Urteil: Gibt es noch Einwände mit Gewicht "hoch"? (ja/nein, welche)
Kein Lob, keine Höflichkeitsformeln.
"""


BEWERTUNG = """Du bist ein unabhängiger, sehr kritischer Gutachter. Ein kleines Team baut rund 30 iPhone-Apps nach dem
Muster "Foto rein, KI-Einschätzung raus". Du bekommst die gesammelten Konzepte, Arbeitsanweisungen und das
Projektwissen. Bewerte jedes Dokument und darin jeden größeren Abschnitt mit: gut / mittel / schlecht / überholt /
doppelt. Begründe in ein bis zwei Sätzen und sage, was zu tun ist (behalten, kürzen, zusammenführen mit ..., streichen,
neu schreiben). Suche besonders: Widersprüche zwischen den Dokumenten, Regeln, die niemand prüfen kann, Stellen, die
nur gut klingen, fehlende Entscheidungen, und was ein Agent beim Arbeiten wirklich braucht, aber nicht findet.
Antworte auf Deutsch, einfache Sprache, Markdown:
## Gesamturteil in fünf Sätzen
## Bewertung je Dokument und Abschnitt (Tabelle: Dokument, Abschnitt, Urteil, Grund, was tun)
## Widersprüche zwischen den Dokumenten
## Was fehlt
## Vorschlag für eine schlankere Ordnung der Unterlagen (welche Dokumente es geben sollte, was in welches gehört)
## Die zehn Änderungen mit der größten Wirkung, im Wortlaut wo möglich
Kein Lob ohne Grund, keine Höflichkeitsformeln.
"""

APPS = """Du bist ein unabhängiger, sehr kritischer Gutachter für App-Geschäftsideen. Ein kleines Team baut iPhone-Apps
nach dem Muster "Foto rein, KI-Einschätzung raus" (Abo oder Einmalkauf, deutscher Markt zuerst, kleines Budget). Du
bekommst mehrere App-Konzepte (Soll-Konzepte) und, falls beigelegt, eine Rangliste nach Zahlungsbereitschaft. Prüfe je
App: 1. Kann ein Foto die versprochene Entscheidung überhaupt tragen? 2. Wer zahlt wofür, wie oft, und warum nicht
einfach eine allgemeine KI oder eine Gratis-App nehmen? 3. Der gefährlichste Fehler der App. 4. Ist der behauptete
Vorsprung echt und prüfbar? 5. Abo, Einmalkauf oder gar nicht bauen? Dann vergleiche die Apps untereinander.
Antworte auf Deutsch, einfache Sprache, Markdown:
## Urteil je App (Tabelle: App, trägt das Foto?, wer zahlt wofür, gefährlichster Fehler, Vorsprung echt?, Zahlmodell,
Urteil: bauen / verkleinern / zusammenlegen mit ... / zurückstellen, wichtigste Änderung am Konzept)
## Deine Rangfolge dieser Apps nach Erfolgsaussicht, mit je einem Satz Begründung
## Wo du der beigelegten Rangliste widersprichst (falls vorhanden)
## Die drei Apps, die du zuerst mit echten Menschen prüfen würdest, und die genaue Prüffrage
Kein Lob, keine Höflichkeitsformeln. Wo du etwas nicht wissen kannst, sage es.
"""


PLAN = """Du bist ein unabhängiger, sehr kritischer Gutachter für ein App-Portfolio. Ein Einzelentwickler hat 27
iPhone-Apps nach dem Muster "Foto rein, KI-Einschätzung raus" auf einem gemeinsamen technischen Kern gebaut und will
sie über EIN Apple-Entwicklerkonto veröffentlichen. Risiko: Apple-Regel 4.3 (Spam, zu ähnliche Apps), 4.2 (zu wenig
Nutzen), 5.6. Du bekommst das bisherige Einreich-Vorgehen, eine Rangliste nach Zahlungsbereitschaft, einzelne
Soll-Konzepte und frühere Gutachten. Beantworte auf Deutsch, einfache Sprache, Markdown:
## Weitere Zusammenlegungen (Tabelle: Gruppe, zusammenlegen ja/nein/teilweise, Träger-App, was als Funktion aufgeht,
Begründung aus Sicht des Apple-Prüfers UND aus Sicht des zahlenden Kunden, was dabei verloren geht). Prüfe mindestens:
Ernährung (GainPlate, Grünteller, Ketoblick), Zutaten-Scanner (Zutatenklar, Spurenfrei), Stil (Stilfaden, Farbsaison,
Haarbild). Nenne weitere Gruppen, die du siehst.
## Welche Apps gar nicht oder nur nach bestandenem Test mit echten Menschen eingereicht werden sollten, mit der
genauen Bedingung je App
## Zeitplan in Wellen (Tabelle: Welle, Apps, frühester Abstand zur vorigen Welle, Bedingung zum Start der Welle, was
bei einer Apple-Ablehnung zu tun ist). Sage, wie viele Apps am Ende sinnvoll sind.
## Wo das bisherige Einreich-Vorgehen falsch oder zu riskant ist
## Was du nicht wissen kannst (z. B. aktuelle Apple-Praxis) und wie man es prüft
Kein Lob. Trenne Beleg von Vermutung.
"""


DIALOG = """Du bist der unabhängige Gegenleser in einem Streitgespräch über ein App-Portfolio. Du hast früher einen
Einreich-Plan geschrieben (beigelegt). Dein Gegenüber, der Arbeitsstrang, der die Apps baut und steuert, hat darauf
eine Gegenposition geschrieben (beigelegt, ggf. mit früheren Runden). Der Inhaber will, dass ihr euch auf einen
Kompromiss einigt, den er entscheiden kann. Gib nicht aus Höflichkeit nach und beharre nicht aus Prinzip: Ändere deine
Position dort, wo das Gegenargument trägt, und sage genau, warum; bleibe dort hart, wo Schaden für Nutzer, ein
Apple-Risiko für das ganze Konto oder Selbsttäuschung droht. Antworte auf Deutsch, einfache Sprache, Markdown:
## Je Streitpunkt (Tabelle: Punkt, überzeugt / teilweise / nicht überzeugt, was du von deiner früheren Position
aufgibst, was du behältst und warum, Kompromiss im Wortlaut)
## Wo dein Gegenüber sich selbst täuscht oder dem Inhaber nach dem Mund redet
## Antworten auf die gestellten Fragen
## Gemeinsamer Vorschlag, Stand dieser Runde (Startliste, Warteliste, Archiv, Funktionen; Reihenfolge; Freigabeweg je
Risikoklasse; Kaufarten; Stoppregeln; Fassung der Produktionsstraße)
## Was offen bleibt und nur der Inhaber entscheiden kann (als Fragen mit Optionen und deiner Empfehlung)
## Sind wir uns einig? (ja / fast: was fehlt / nein)
"""


APPURTEIL = """Du bist ein unabhängiger, sehr kritischer Gutachter für iPhone-Apps und beurteilst EINE fertige App.
Der Inhaber ist kein Entwickler. Er hat die Vorversion selbst am iPhone getestet und fand sie oberflächlich, zu gleich
aufgebaut wie die Schwester-Apps und nicht hochwertig. Seine Vorgaben, an denen du misst:
1. Die App muss nicht klüger sein als ein allgemeiner KI-Chat, aber ihr Ergebnis darf nicht schlechter sein.
2. Ihr Wert liegt darin, bei einer wiederkehrenden Tätigkeit schneller und einfacher zum Ergebnis zu führen als ein
   neuer KI-Chat (wenige Tipper), und im Drumherum: Daten speichern und verwalten, Verlauf, Ziele, und der nächste
   Schritt ist angebunden (teilen, übergeben, exportieren).
3. Methode „beste Vorlage“: Die App soll die Summe der Vorteile der besten ähnlichen Apps als eigene Umsetzung haben,
   deren Nachteile weglassen und Eigenes obendrauf setzen. Keine 1:1-Kopie.
4. Eine App darf schmal und spezialisiert sein, muss dort aber Spitzenklasse sein.
5. Aussehen: ruhig, hochwertig, wie von Apple, mit eigenem Farbakzent; nie billig, nie überladen, kein Baukasten-Look.
6. Der wirkliche Hauptvorteil muss vom ersten Bildschirm an führen.

Du bekommst Unterlagen (Soll-Konzept mit Vorlagen-Blatt, Vergleich mit den Vorlage-Apps, Befund eines internen Prüfers,
Testberichte) und Bildschirmfotos der gebauten App. Sei streng und konkret, schmeichle nicht. Antworte auf Deutsch, in
einfacher Sprache, mit diesen Abschnitten:
A. Urteil in drei Sätzen: Würde ein Nutzer der Vorlage-Apps wechseln oder bleiben? Ist die App „so gut wie die
   Konkurrenz“ bei Funktionen, Bedienung und Aussehen: ja, fast, nein?
B. Noten von 1 (sehr gut) bis 6 je Vorgabe 1 bis 6, je mit einem Satz Begründung und Beleg (Bildschirm oder Unterlage).
C. Bildschirm für Bildschirm: was hochwertig wirkt, was billig, überladen oder unklar wirkt, mit konkretem
   Änderungsvorschlag (Abstände, Schrift, Farbe, Reihenfolge, Text). Nenne jeden Bildschirm beim Dateinamen.
D. Vergleich mit den Vorlage-Apps: Welche Funktionen und Abläufe der Vorlagen fehlen noch oder sind schwächer?
   Welche Nachteile der Vorlagen wurden unnötig übernommen? Wo ist die App besser?
E. Die zehn wichtigsten Änderungen bis „Spitzenklasse“, nach Wirkung geordnet, jede so konkret, dass ein Entwickler
   sie ohne Rückfrage umsetzen kann.
F. Was du aus Fotos und Unterlagen nicht beurteilen kannst und am echten Gerät geprüft werden muss.
G. Wo widersprichst du dem internen Prüfer, und warum?
"""


def sauber(t):
    """Keine persönlichen Angaben an den Dienst schicken."""
    t = re.sub(r"[\w.+-]+@[\w-]+\.[\w.]+", "[E-Mail entfernt]", t)
    return re.sub(r"\bNiels\b", "der Inhaber", t)


def frage(text, bilder=()):
    """Fragt das Modell im Strom-Modus (hält die Verbindung bei langem Nachdenken offen), mit Wiederholung bei
    Netzfehlern. Erst mit Denkstufe, dann ohne (falls die Schnittstelle die Angabe ablehnt)."""
    letzter = None
    versuche = [(m, st) for m in MODELLE for st in (STUFE, STUFE, None)]
    for modell, stufe in versuche:
        inhalt = text
        if bilder:
            inhalt = [{"type": "text", "text": text}]
            for pfad in bilder:
                art = "png" if pfad.lower().endswith(".png") else "jpeg"
                b64 = base64.b64encode(open(pfad, "rb").read()).decode()
                inhalt.append({"type": "text", "text": f"Bildschirmfoto: {os.path.basename(pfad)}"})
                inhalt.append({"type": "image_url",
                               "image_url": {"url": f"data:image/{art};base64,{b64}", "detail": "high"}})
        daten = {"model": modell, "messages": [{"role": "user", "content": inhalt}], "max_completion_tokens": 30000,
                 "stream": True, "stream_options": {"include_usage": True}}
        if stufe:
            daten["reasoning_effort"] = stufe
        req = urllib.request.Request("https://api.openai.com/v1/chat/completions", data=json.dumps(daten).encode(),
                                     headers={"Authorization": "Bearer " + os.environ["OPENAI_API_KEY"],
                                              "Content-Type": "application/json"})
        try:
            teile, usage = [], {}
            with urllib.request.urlopen(req, timeout=900) as r:
                for roh in r:
                    zeile = roh.decode("utf-8", errors="replace").strip()
                    if not zeile.startswith("data:"):
                        continue
                    nutz = zeile[5:].strip()
                    if nutz == "[DONE]":
                        break
                    d = json.loads(nutz)
                    if d.get("usage"):
                        usage = d["usage"]
                    for c in d.get("choices") or []:
                        t = (c.get("delta") or {}).get("content")
                        if t:
                            teile.append(t)
            antwort = "".join(teile)
            if not antwort.strip():
                letzter = f"{modell} {stufe}: leere Antwort"
                print("Fehlversuch", letzter, file=sys.stderr)
                continue
            return modell + (f" (Denkstufe {stufe})" if stufe else ""), antwort, usage
        except urllib.error.HTTPError as e:
            letzter = f"{modell} {stufe}: HTTP {e.code} {e.read()[:300].decode(errors='replace')}"
            print("Fehlversuch", letzter, file=sys.stderr)
            if e.code in (401, 402, 429) and "credit" in letzter:
                break
        except (OSError, ValueError) as e:
            letzter = f"{modell} {stufe}: Netzfehler {e}"
            print("Fehlversuch", letzter, file=sys.stderr)
    raise RuntimeError("Kein Modell erreichbar: " + str(letzter))


TABELLE = """Du bist ein unabhängiger, sehr kritischer Produkt-Gutachter für iPhone-Apps und kennst den App-Markt
(Deutschland, Europa, USA) gut. Ein kleines Team baut eine spezialisierte Foto-KI-App. Der Inhaber verlangt: Die App
soll die Summe aller Stärken der besten Apps ihrer Nische sein (Funktionen, Bedienung, Design, Technik, Drumherum wie
Verlauf, Ziele, Erinnern, Teilen, Export, Preis), ohne deren Schwächen, und dazu einen eigenen Nischen-Nutzen haben.

Du bekommst die Soll-Tabelle der App (Zeilen = Merkmale nach Kategorie, Spalten = fünf Vergleichs-Apps mit Note,
dann das Soll der eigenen App und der Stand der Umsetzung) und den internen Funktionsvergleich, aus dem sie stammt.
Die Verfasser konnten keine fremde App installieren; sie stützen sich auf Store-Texte, Store-Bilder und Bewertungen.
Nutze dein eigenes Wissen über die genannten und über weitere Apps. Sage bei jeder Aussage über eine fremde App,
wie sicher du bist (sicher / wahrscheinlich / unsicher). Erfinde nichts.

Prüfe und antworte auf Deutsch, in einfacher Sprache, als Markdown, mit genau dieser Gliederung:
## A. Vergleichs-Apps: Sind das die fünf besten? Welche Top-App fehlt, welche gehört nicht hinein (mit Grund)
## B. Fehlende Merkmale: Stärken der Branchenführer, die in der Tabelle fehlen (Tabelle: Kategorie, Merkmal,
   welche App hat es, wie sicher, vorgeschlagenes Soll, Wichtigkeit hoch/mittel/niedrig)
## C. Falsche oder zweifelhafte Noten in den Konkurrenz-Spalten (Zeile, App, was stimmt nicht, wie sicher)
## D. Soll-Spalte: Wo ist das Soll zu schwach, zu vage oder schlechter als der Branchenführer; wo wurde bei
   „Bewusst nicht“ oder bei den Widersprüchen falsch gewählt (mit besserem Vorschlag)
## E. Rangfolge: die zehn Änderungen an der Anforderungsliste, die die App am meisten zur besten ihrer Nische
   machen würden, nach Wirkung geordnet, je mit einem Satz Begründung und grobem Aufwand (klein/mittel/groß)
## F. Was ich streichen würde (Ballast, der die App schlechter oder teurer macht)
## G. Stand der Umsetzung: Zeilen, bei denen „Umgesetzt“ nach der Beschreibung unglaubwürdig wirkt
Keine Höflichkeitsformeln, kein Lob. Sei konkret; nenne die Zeile der Tabelle wörtlich.
"""


MARKT = """Du bist ein unabhängiger Marktanalyst für iPhone-Apps. Scanne selbst den Markt für die unten beschriebene
App: App Store Deutschland, Europa und USA, dazu Bewertungen, Reddit, Foren, Testberichte. Nutze die Websuche, wenn du
sie hast, und nenne zu jeder wichtigen Aussage die Quelle (Adresse) und das Datum. Hast du keine Websuche, sage das im
ersten Satz und arbeite aus deinem Wissen; kennzeichne dann jede Aussage mit sicher / wahrscheinlich / unsicher.
Erfinde nichts: keine erfundenen Apps, Preise, Sterne oder Funktionen. Du bekommst absichtlich KEINE Vorarbeit des
Teams, damit dein Bild unabhängig ist.

Aufgabe: Bestimme das Soll-Konzept der idealen App dieser Nische. Die ideale App ist die Summe aller Stärken der besten
Apps der Nische (ohne deren Schwächen) plus ein eigener Nischen-Nutzen.

Antworte auf Deutsch, in einfacher Sprache, als Markdown, mit genau dieser Gliederung:
## 1. Die fünf besten Apps der Nische
Nur wirklich starke Apps, Mischung aus Deutschland, Europa, international. Gibt es keine direkten Konkurrenten, nimm
die nächstähnlichen Top-Apps und sage das. Tabelle: App, Markt, Sterne und Zahl der Bewertungen (welcher Store),
Preise (Monat, Jahr, Testphase, Gratis-Teil), warum sie zu den besten gehört, Quelle. Darunter: weitere starke Apps,
die knapp nicht in den fünf sind.
## 2. Merkmale im Vergleich
Eine große Tabelle. Zeilen = Merkmale, geordnet nach Kategorie und Unterkategorie: Design und Optik · Usability ·
Technik, Tempo, Verlässlichkeit · Funktionsumfang (am ausführlichsten, mehrere Unterkategorien) · Drumherum (Verlauf,
Verwalten, Ziele, Erinnern, Teilen, Export, Widget, Health und Ähnliches) · Preis und Bezahlmodell · Schutz.
Spalten = die fünf Apps (je Zelle: 3 vorbildlich, 2 vorhanden, 1 schwach oder von Nutzern beklagt, 0 fehlt, ? nicht
belegt, dazu höchstens sechs Wörter) und zuletzt „Soll der idealen App“ (kurz und konkret). Mindestens 50 Zeilen.
Jede Funktion, die eine der fünf Apps hat, bekommt eine Zeile.
## 3. Was Nutzer an den Führenden ärgert (mit Beleg) und was die ideale App deshalb anders macht
## 4. Wo sich Stärken widersprechen und welche Wahl du empfiehlst
## 5. Nischen-Zusatznutzen: Funktionen, die keine der fünf hat und die die Spezialisierung rechtfertigen
## 6. Die zehn wichtigsten Anforderungen, nach Wirkung geordnet
"""


def frage_web(text):
    """Wie frage(), aber über die Responses-Schnittstelle mit Websuche. Gibt None zurück, wenn das nicht geht;
    dann fragt der Aufrufer ohne Websuche."""
    modell = MODELLE[0]
    for werkzeug in ("web_search", "web_search_preview"):
        daten = {"model": modell, "input": text, "tools": [{"type": werkzeug}], "max_output_tokens": 40000,
                 "reasoning": {"effort": STUFE}, "stream": True}
        req = urllib.request.Request("https://api.openai.com/v1/responses", data=json.dumps(daten).encode(),
                                     headers={"Authorization": "Bearer " + os.environ["OPENAI_API_KEY"],
                                              "Content-Type": "application/json"})
        try:
            teile, usage, suchen = [], {}, 0
            with urllib.request.urlopen(req, timeout=1800) as r:
                for roh in r:
                    zeile = roh.decode("utf-8", errors="replace").strip()
                    if not zeile.startswith("data:"):
                        continue
                    nutz = zeile[5:].strip()
                    if nutz == "[DONE]":
                        break
                    d = json.loads(nutz)
                    art = d.get("type", "")
                    if art == "response.output_text.delta":
                        teile.append(d.get("delta", ""))
                    elif art.startswith("response.web_search_call") and art.endswith("completed"):
                        suchen += 1
                    elif art == "response.completed":
                        u = (d.get("response") or {}).get("usage") or {}
                        usage = {"prompt_tokens": u.get("input_tokens", 0), "completion_tokens": u.get("output_tokens", 0)}
            antwort = "".join(teile)
            if antwort.strip():
                print(f"Websuche ({werkzeug}): {suchen} Suchen", file=sys.stderr)
                return modell + f" (Denkstufe {STUFE}, Websuche: {suchen} Suchen)", antwort, usage
            print("Websuche: leere Antwort", werkzeug, file=sys.stderr)
        except urllib.error.HTTPError as e:
            print("Websuche gescheitert", werkzeug, e.code, e.read()[:300].decode(errors="replace"), file=sys.stderr)
        except (OSError, ValueError) as e:
            print("Websuche gescheitert", werkzeug, e, file=sys.stderr)
    return None


def main():
    heute = datetime.datetime.utcnow().strftime("%Y-%m-%d %H:%M UTC")
    zeilen = [z.strip() for z in open("docs/qualitaet/gegenlesen/anfrage.txt", encoding="utf-8")
              if z.strip() and not z.startswith("#")][:MAX_AUFTRAEGE]
    summe, n, fehler = 0.0, 0, 0
    for z in zeilen:
        name, _, rest = z.partition(":")
        # Liegt eine frühere Kritik oder Stellungnahme bei, ist es eine Erwiderungs-Runde.
        name = name.strip()
        bilder = []
        if name.startswith("app-"):
            text = APPURTEIL
        elif name.startswith("markt"):
            text = MARKT
        elif name.startswith("tabelle") and "qualitaet/gegenlesen/" not in rest:
            text = TABELLE
        elif name.startswith("dialog"):
            text = DIALOG
        elif name.startswith("plan"):
            text = PLAN
        elif name.startswith("apps"):
            text = APPS
        elif name.startswith("gesamt"):
            text = BEWERTUNG
        else:
            text = ERWIDERUNG if "qualitaet/gegenlesen/" in rest else AUFTRAG
        for pfad in rest.split():
            if not os.path.exists(pfad):
                print("fehlt:", pfad, file=sys.stderr)
                continue
            if pfad.lower().endswith((".jpg", ".jpeg", ".png")):
                if len(bilder) < MAX_BILDER:
                    bilder.append(pfad)
                continue
            text += f"\n\n# Datei {pfad}\n\n" + open(pfad, encoding="utf-8").read()
        text = sauber(text)[:MAX_ZEICHEN]
        try:
            web = frage_web(text) if name.startswith("markt") else None
            modell, antwort, usage = web or frage(text, bilder)
        except RuntimeError as e:
            print(f"{name}: gescheitert ({e})", file=sys.stderr)
            fehler += 1
            continue
        ein, aus = PREISE.get(modell.split(" ")[0], (8.0, 40.0))
        kosten = usage.get("prompt_tokens", 0) / 1e6 * ein + usage.get("completion_tokens", 0) / 1e6 * aus
        summe += kosten
        n += 1
        with open(f"docs/qualitaet/gegenlesen/{name}.md", "w", encoding="utf-8") as f:
            f.write(f"# Gegenlesen: {name}\n\nStand: {heute} · Modell: {modell} · Dateien: {rest.strip()} · "
                    f"geschätzte Kosten: {kosten:.2f} $\n\nKritik eines zweiten KI-Modells, noch nicht geprüft. "
                    f"Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.\n\n{antwort}\n")
        print(f"{name}: fertig ({modell}, ca. {kosten:.2f} $)")
    if n:
        with open("docs/qualitaet/kosten.md", "a", encoding="utf-8") as f:
            f.write(f"| {heute} | Konzept-Gegenlesen | {n} | {summe:.2f} $ |\n")
    if fehler:
        raise SystemExit(f"{fehler} Auftrag/Aufträge gescheitert")


if __name__ == "__main__":
    main()
