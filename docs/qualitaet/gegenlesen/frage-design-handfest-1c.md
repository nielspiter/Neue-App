# Gegenlesen: frage-design-handfest-1c

Stand: 2026-12-14 15:22 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-handfest-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-handfest/s7-v1.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s7-v2.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s7-v3.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s7-v4.jpg docs/qualitaet/gegenlesen/eingabe/design-handfest/s7-v5.jpg · geschätzte Kosten: 0.23 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Bildschirm 7 – Gesamtbild und Ablauf

**Bewertungsgrundlage:** Ausschließlich die fünf vorliegenden Ablaufentwürfe s7-v1 bis s7-v5. Bewertet wird die dargestellte Bedienlogik, nicht die Gestaltung der Präsentationsseite selbst.

- **[S] Sicher:** unmittelbar im Entwurf sichtbar oder ausdrücklich beschrieben.
- **[G] Gedächtniswissen:** bekannte UX- und SwiftUI-Grundsätze, hier nicht extern überprüft.
- **[E] Einschätzung:** mein fachliches Urteil, einschließlich Punktevergabe und erwarteter Bediengeschwindigkeit.

**Vorbehalt:** Die angegebenen 7–11 Tipps sind keine belastbaren Messwerte. Es fehlen ein einheitlicher Ausgangszustand, ein definierter Rechnungsfall und der tatsächliche Versandabschluss. Ich bewerte deshalb die erkennbaren Bedienwege, nicht die behaupteten Tippzahlen. Auch die Bezeichnung „Empfohlener Ablauf“ bei V2 bekommt keinen Bonus.

## 1. Bewertung V2–V5

### Punktetabelle [E]

| Variante | A Schnell 25 % | B Einsatz 20 % | C Ehrlich 15 % | D Bewährt 10 % | E Eigenständig 20 % | F SwiftUI 10 % | Summe /5 | Rang |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **V2 – Empfohlener Ablauf** | **4** | **4** | **3** | **5** | **4** | **4** | **3,95** | **1** |
| V3 – Foto zuerst | 2 | 3 | 3 | 2 | 3 | 2 | 2,55 | 4 |
| V4 – Geführt | 3 | 4 | 4 | 4 | 4 | 4 | 3,75 | 2 |
| V5 – Papier und Überblick | 3 | 2 | 4 | 4 | 5 | 2 | 3,35 | 3 |

Gewichtung: `A × 0,25 + B × 0,20 + C × 0,15 + D × 0,10 + E × 0,20 + F × 0,10`.

### Begründung je Kriterium

| Kriterium | V2 – Empfohlen | V3 – Foto zuerst | V4 – Geführt | V5 – Papier |
|---|---|---|---|---|
| **A** | Ein Formular, zentraler Einstieg, direkter Versand. Die zusätzliche Auswahl „Rechnung“ kostet allerdings einen Schritt. | Fotoaufnahme, Auswertung, Einzelübernahme und Korrekturen. Für normale Rechnungen unnötiger Umweg. | Verständlich, aber erzwungene Einzelschritte bremsen Wiederholungsnutzer. | Direktbearbeitung kann schnell sein, setzt aber voraus, dass bearbeitbare Stellen sofort erkannt werden. |
| **B** | Klare Hauptaktionen und starke Kontraste. Gefahr eines überladenen Formulars und kleiner Prüfelemente. | Kamera praktisch, aber visuelle Kontrolle vieler Vorschläge aufwendig. Der Ring liefert wenig konkrete Information. | Beste Aufmerksamkeitsführung. Weniger konkurrierende Eingaben, Betrag dauerhaft sichtbar. | Ein Rechnungsblatt auf einem iPhone ist kein gutes Eingabeformat für Sonne und Handschuhe. |
| **C** | „Aus Foto“ erklärt nicht ausreichend, was automatisch erkannt und was vorgeschlagen wird. Teilen ist nicht gleich erfolgreich versendet. | KI-Vorschläge und Einzelübernahme ausdrücklich beschrieben. Aber aus einem Baustellenfoto lassen sich tatsächliche Leistungen und Preise nicht zuverlässig ableiten. | Formatwahl mit Erklärung ist verständlich. Keine erkennbare automatische Leistungsbehauptung. | PDF und XML als getrennte Dateien sichtbar. Transparenter als ein abstrakter E-Rechnungs-Schalter. |
| **D** | Liste → Formular → Versand. Vertrauter und nachvollziehbarer Standardablauf. | Kamera als primärer Einstieg in die Rechnungserstellung ist für diese allgemeine Zielgruppe nicht überzeugend. | Bewährter Assistent, besonders für erstmalige Nutzer. | Dokumentorientiertes Arbeiten ist vertraut, die Direktbearbeitung auf dem Telefon weniger selbstverständlich. |
| **E** | Zentraler Erstellen-Knopf, kombinierter Statusbereich und Prüfliste ergeben eine eigene Handschrift. | Fotoansatz eigenständig, riesiger Fortschrittsring dagegen typisches generisches App-Muster. | Aufgabenorientierter Einstieg statt gewöhnlicher Rechnungsliste. Eigenständig, aber Assistentenlogik konventionell. | Stärkste konzeptionelle Eigenständigkeit: Das Dokument selbst ist die Arbeitsfläche. |
| **F** | Normale Listen, Formulare und Aktionsbereiche sind gut umsetzbar. Lange Texte benötigen flexible Zeilenhöhen. | Kamera, lokale Auswertung, Vorschlagszustände, Fehlerbehandlung und Fortschrittslogik erhöhen die Komplexität erheblich. | Einzelne Schritte sind gut beherrschbar. Zusätzlicher Aufwand durch Navigation und Zustandsverwaltung. | Konflikt zwischen festem Dokumentlayout, Tastatur, langen Texten, dynamischer Schriftgröße und ausreichend großen Trefferflächen. |

### Entscheidende Einwände

**V2 – Der bequemste Irrtum ist die behauptete Geschwindigkeit.**  
[S] Der Nutzer muss „Neu“ und anschließend „Rechnung“ wählen. V1 beschreibt dagegen einen direkten Plus-Einstieg. V2 gewinnt seine behaupteten zwei Tipps also nicht offensichtlich beim Einstieg. Wo genau sie eingespart werden, bleibt unbelegt.

**V3 – Die falsche Hauptaufgabe.**  
[E] Ein Handwerker möchte eine Rechnung schreiben, nicht zwangsläufig eine Baustelle fotografieren. Arbeitsstunden, vereinbarte Preise, verdeckte Arbeiten oder bereits geleistete Anzahlungen sind aus einem Foto nicht zuverlässig ersichtlich. Die Kamera ist eine mögliche Eingabehilfe, aber kein überzeugendes Fundament der App.

**V4 – Der ernsthafte Gegenkandidat.**  
[E] Für unerfahrene Selbstständige möglicherweise sogar besser als V2. Für eine regelmäßig genutzte Abo-App würde ich den Wiederholungsnutzer jedoch stärker gewichten. Ein Assistent, der auch bei der hundertsten Rechnung jeden Schritt erzwingt, wird zum dauerhaften Bedienhindernis.

**V5 – Der schönste Konzeptentwurf, nicht das beste Werkzeug.**  
[G/E] Die visuelle Metapher eines Papierdokuments ist attraktiv. Sie kollidiert aber mit den Anforderungen eines kleinen, mobil bedienten Eingabegeräts. Ich würde diese Gestaltung als Vorschau weiterverwenden, nicht als primären Editor.

## 2. Abstand zum Marktführer V1 – Favorit V2

Verglichen werden ausschließlich die dargestellten Abläufe innerhalb der drei Miniaturen. Die identische Präsentationsschablone zählt nicht als Produktmerkmal.

### 2.1 Sichtbarer Abstand

| Merkmal | V1 | V2 | Urteil |
|---|---|---|---|
| Farbe | Schwarz, Weiß, Gelb | Gleiche Grundpalette, zusätzliche Statusakzente | **Gleich** |
| Schrift | Schmale, kräftige Überschriften | Gleiche typografische Grundsprache | **Gleich** |
| Formen | Runder gelber Erstellen-Knopf, überwiegend lineare Liste | Eckiger gelber Erstellen-Knopf, rechteckige Statusfelder | **Anders** |
| Symbole | Keine erkennbare Prüfzeichenfolge in der Vorschau | Sichtbare Häkchen und Warnzeichen im Versandbereich | **Anders** |
| Startanordnung | Rechnungsliste, Erstellen unten rechts | Statusübersicht vor der Liste, Erstellen mittig | **Anders** |
| Wortwahl | „Rechnung“, „Vorschau“ | „Neue Rechnung“, „Aus Foto“, „Senden“, „XRechnung“ | **Anders** |

**Ergebnis: 4/6 anders – Pflicht knapp erfüllt.**

[S/E] Die Symbolabweichung ist der schwächste Punkt. Die Miniaturen zeigen Prüfzeichen, aber noch kein durchgängig eigenständiges Symbolsystem. Ohne diese Abweichung wären es lediglich 3/6.

Wichtig: V1 ist bereits eine Nachzeichnung im Zollstock-Stil. Deshalb dürfen Schwarz/Gelb und die Saira-Schriften hier ausdrücklich **nicht** als Abstand zum Marktführer gutgeschrieben werden.

### 2.2 Abstand im Aufbau

| Merkmal | V1 | V2 | Urteil |
|---|---|---|---|
| **a Hauptelement** | Dokumentvorschau vor dem Versand | Rechnungsprüfung mit Formatsteuerung vor dem Versand | **Anders** |
| **b Anordnung** | Liste beginnt unmittelbar unter dem Kopfbereich | Vorgelagerte Statusübersicht, darunter Liste | **Anders** |
| **c Diagrammart** | Kein Diagramm sichtbar | Kein Diagramm sichtbar | **Gleich** |
| **d Lage/Form Hauptknöpfe** | Runder Erstellen-Knopf unten rechts | Eckiger Erstellen-Knopf mittig in der Leiste | **Anders** |
| **e Gruppierung/Menge** | Vorschau mit mehreren einzelnen Versandwegen | Prüfliste, Formatwahl und eine gebündelte Teilen-Aktion | **Anders** |
| **f Aufteilung der Bildschirme** | Liste → Formular → Vorschau/Versand | Liste → Formular → Prüfung/Versand | **Gleich** |

**Ergebnis: 4/6 anders – Pflicht erfüllt.**

### Gesamturteil zum Abstand

| Prüfung | Mindestwert | V2 | Ergebnis |
|---|---:|---:|---|
| Sichtbar | 4/6 | 4/6 | **Bestanden, knapp** |
| Aufbau | 3/6 | 4/6 | **Bestanden** |

[E] V2 ist hinreichend eigenständig für die vorgegebene interne Prüfung. Ich würde den Abstand trotzdem nicht als komfortabel bezeichnen.

[G] Die interne 4/6- beziehungsweise 3/6-Regel ist zudem kein rechtlicher oder App-Store-seitiger Freibrief. Sie ist eine Designheuristik, keine mir bekannte offizielle Apple-Prüfregel.

## 3. Mein Platz 1 und die drei wichtigsten Verbesserungen

### Platz 1: V2 – Empfohlener Ablauf · 3,95/5

**Start 2 → Rechnung 2 → Senden 2**

V2 gewinnt, weil der Ablauf die wenigsten grundlegenden Produktwetten verlangt. Er setzt weder zuverlässige Fotoerkennung noch einen verpflichtenden Assistenten noch eine neuartige Dokumentbedienung voraus.

Ich würde V2 bauen, allerdings nicht unverändert.

### Verbesserung 1 – Rechnung direkt beginnen, kein obligatorisches Auswahlmenü

**Priorität: hoch**

Der zentrale Erstellen-Knopf soll im Bereich „Rechnungen“ unmittelbar eine Rechnung anlegen. Im Bereich „Angebote“ entsprechend ein Angebot.

| Situation | Aktion | Ergebnis |
|---|---|---|
| Rechnungen geöffnet | Zentralen Knopf „+ Rechnung“ tippen | Neue Rechnung |
| Angebote geöffnet | Zentralen Knopf „+ Angebot“ tippen | Neues Angebot |
| Anderer Bereich geöffnet | „+ Neu“ tippen | Auswahl Rechnung / Angebot |

Keine zweite Pflichtauswahl, wenn der aktuelle Kontext den gewünschten Dokumenttyp bereits nahelegt.

Der Knopf bleibt gelb, mittig und eckig. Keine versteckte Langdruckbedienung als Voraussetzung.

**Wirkung auf A: 4 → voraussichtlich 5.** [E]

### Verbesserung 2 – Das Formular auf den häufigsten Rechnungsfall reduzieren

**Priorität: hoch**

V2 droht durch die Vielzahl der Funktionen aus einem schnellen Formular eine vertikale Abhakliste zu machen.

Ich würde folgende Reihenfolge verwenden:

| Reihenfolge | Element | Verhalten |
|---|---|---|
| 1 | Kunde | Direkt auswählbar |
| 2 | Positionen | Große Aktion „+ Position“ |
| 3 | Gesamtbetrag | Ständig gut sichtbar, automatisch aktualisiert |
| 4 | Leistungsdatum und Zahlungsziel | Sinnvoll vorbelegt, sichtbar und unmittelbar änderbar |
| 5 | Weitere Angaben | Zusatztexte, ergänzende Angaben und optionale Inhalte |
| 6 | Fotos und Unterschrift | Optional, nicht im primären Arbeitsweg |
| 7 | „Rechnung prüfen“ | Feste, gut erreichbare Hauptaktion |

„Aus Foto“ gehört als alternative Eingabe **zu den Positionen**, nicht als konkurrierende Hauptaktion in den Rechnungskopf.

Bei automatischer Erkennung:

> **Positionen vorschlagen**  
> Angaben und Preise vor dem Übernehmen prüfen.

Vorschläge nicht ungefragt in die endgültige Rechnung übernehmen. Bei fehlender verlässlicher Information keine Preise erfinden.

[G] Für SwiftUI: flexible Zeilenhöhen, umbrechende Bezeichnungen, keine fest verdrahteten Höhen für Eingabeblöcke. Den unteren Aktionsbereich mit Tastatur, vergrößerter Schrift und langen polnischen Texten prüfen.

**Wirkung auf A: mindestens 4, voraussichtlich 5.** [E]

### Verbesserung 3 – Versand fachlich ehrlich und trotzdem mit einer Hauptaktion

**Priorität: hoch**

Der derzeitige Ansatz „Prüfliste ansehen, XRechnung einschalten, teilen“ ist zu bequem formuliert. Gerade an dieser Stelle entscheidet sich, ob die App als verlässliches Geschäftswerkzeug wahrgenommen wird.

Ich würde den letzten Bildschirm so aufbauen:

```text
RECHNUNG PRÜFEN

RE-2026-118                1.469,42 €
Malerbetrieb Lindner

✓ Rechnungsangaben vollständig
✓ Beträge geprüft
! Eine Angabe für XRechnung fehlt    >

DATEIEN

✓ PDF-Rechnung
□ XRechnung (XML)

Vorschau ansehen                     >

[          DATEIEN TEILEN          ]
```

Darstellungsbeispiel: Die fehlende XRechnungs-Angabe blockiert nicht automatisch eine zulässige reine PDF-Ausgabe. Bei gewählter XRechnung muss der entsprechende Fehler vor deren Erstellung behoben werden.

Vier verbindliche Produktentscheidungen innerhalb dieser Verbesserung:

- Prüfergebnisse als verständliche Aussagen statt einer dekorativen Häkchenreihe.
- Fehlende Angaben direkt aus der Prüfung heraus korrigierbar.
- XRechnung nur dann als erfolgreich geprüft bezeichnen, wenn tatsächlich die entsprechenden technischen Prüfungen erfolgreich durchgeführt wurden. Vollständigkeit ist nicht automatisch EN-16931-Konformität.
- Nach Öffnen des iOS-Teilen-Menüs nicht automatisch „Rechnung gesendet“ behaupten. Versandstatus nur entsprechend dem tatsächlich feststellbaren Ergebnis setzen.

[G] Das bloße Erstellen oder Teilen einer Datei belegt keine Zustellung beim Rechnungsempfänger.

Die letzte Hauptaktion soll bei vollständigen Angaben ohne zusätzliche Bestätigungsseite erreichbar bleiben.

**Wirkung auf A: mindestens 4. Wirkung auf C: deutliche Verbesserung.** [E]

### Kontrolle der A-Vorgabe

| Zustand | Erwartetes A |
|---|---:|
| V2 unverändert | 4 |
| Nach Verbesserung 1 | 5 |
| Nach Verbesserung 1 und 2 | 5 |
| Nach allen drei Verbesserungen | 4–5 |

[E] Die Vorgabe ist konzeptionell eingehalten. Ob tatsächlich eine 5 erreicht wird, muss ein Bedienversuch zeigen. Ich würde insbesondere Erstnutzer und Wiederholungsnutzer getrennt prüfen.

## 4. Blindprüfung: KI-Standard oder Design-Agentur?

### Urteil: **Eher Design-Agentur – mit erkennbaren Schwachstellen.**

[E] V2 vermittelt eine bewusst entwickelte visuelle Produktidentität. Der Entwurf wirkt nicht wie eine gewöhnliche, mit Standardkomponenten zusammengestellte KI-App. Die Ablauflogik ist allerdings konventioneller als die visuelle Gestaltung.

### Prüfung der typischen KI-Muster

| KI-Muster | Befund bei V2 | Bewertung |
|---|---|---|
| Gleich runde Karten mit weichem Schatten | Harte Konturen, keine erkennbare Schattenlandschaft | **Nein** |
| 2×2-Kacheln mit Zahl und grauem Untertitel | Zwei Statusfelder nebeneinander, kein 2×2-Raster | **Teilweise** |
| Symbol im farbigen Kreis vor jeder Zeile | Nicht erkennbar | **Nein** |
| Begrüßungskopf | Sachlicher Einstieg über „Rechnungen“ | **Nein** |
| Fortschrittsring als Hauptelement | Prüfliste statt Ring | **Nein** |
| Verläufe und Glas | Flächige Farben und klare Konturen | **Nein** |
| Emoji | Keine sichtbar | **Nein** |
| Funkel-Symbole | Keine sichtbar | **Nein** |
| Systemschrift ohne Rangordnung | Deutlich charakterisierte Überschriften und Textrollen | **Nein** |
| Überall Titel plus grauer Untertitel | In den eigentlichen Produktminiaturen nicht durchgängig erkennbar | **Eher nein** |
| Gleiche Abstände überall | Regelmäßige Formular- und Listenstruktur; Detailabstände nicht ausreichend beurteilbar | **Offen** |
| Zentrierte Leer-Zustände | Keine Leer-Zustände dargestellt | **Nicht prüfbar** |
| Jede Seite nach derselben Schablone | Gemeinsamer Kopf, aber unterschiedliche funktionale Arbeitsflächen | **Teilweise** |

### Was für eine Design-Agentur spricht

- **Eine nachvollziehbare gestalterische Idee:** Zollstock statt beliebiger „Produktivitäts-App“.
- **Konsequente Materialanmutung:** harte Kanten, Striche, Flächen und verdichtete Überschriften.
- **Eine funktionale Hauptfarbe:** Gelb kennzeichnet insbesondere zentrale Handlungen.
- **Zurückhaltung bei Zusatzfunktionen:** Fotoeingabe bleibt bei V2 eine Ergänzung, nicht die gesamte Produktidentität.
- **Unterschiedliche Arbeitsflächen:** Übersicht, Eingabe und Prüfung besitzen unterschiedliche Aufgaben.

### Was noch nach KI-Standard kippen könnte

**1. Der Zollstock wird zur Dekoration.**  
Wenn auf jedem Bildschirm ein gelber Messstreifen sitzt, ohne Orientierung oder Struktur zu liefern, wird aus einer guten Markenidee ein aufgeklebtes Thema. Auch eine Agentur kann diesen Fehler machen.

**2. Die Startseite wird ein gewöhnliches Kennzahlen-Dashboard.**  
Zwei Statusfelder sind vertretbar. Vier gleich große Kennzahlenkarten, jeweils mit Symbol, Zahl und Untertitel, würden den Entwurf deutlich generischer machen.

**3. Die Prüfliste wird zur Scheinsicherheit.**  
Eine Reihe von sieben Häkchen und einem Ausrufezeichen sieht nach automatisch erzeugter Fortschrittsvisualisierung aus. Konkrete Angaben wie „Leistungsdatum fehlt“ sind wesentlich hilfreicher.

**4. Schwarz/Gelb wird mit guter Ergonomie verwechselt.**  
[G] Hoher visueller Kontrast hilft, garantiert aber weder ausreichende Trefferflächen noch Lesbarkeit bei direkter Sonneneinstrahlung. Auch ein Handschuh wird nicht durch größere Knöpfe automatisch touchscreenfähig.

**Mein Blindurteil:** Agentur, aber noch kein Nachweis einer ausgereiften Bediengestaltung. Die eigenständige visuelle Sprache ist stärker als die bislang demonstrierte Interaktionsqualität.

## 5. Schluss

| Bildschirm | Mein Platz 1 | Summe | Abstand sichtbar | Aufbau | KI-Standard/Agentur | Einwand mit Gewicht „hoch“ |
|---|---|---:|---:|---:|---|---|
| **7 – Gesamtbild** | **V2 – Start 2 → Rechnung 2 → Senden 2** | **3,95/5** | **4/6** | **4/6** | **Agentur** | **Ja – Versand- und Prüfstatus fachlich nicht ausreichend abgesichert; Geschwindigkeitsversprechen unbelegt.** |

**Endentscheidung: V2 zur Weiterentwicklung freigeben, nicht unverändert zur Umsetzung.**

Von V4 würde ich die dauerhaft sichtbare Rechnungssumme übernehmen, von V5 die klare Unterscheidung zwischen PDF und XML. Von V3 ausschließlich die optionale, ausdrücklich als Vorschlag gekennzeichnete Fotoeingabe.

Den Fortschrittsring, den verpflichtenden Assistenten und die direkte Bearbeitung eines verkleinerten Rechnungsblatts würde ich verwerfen.

**Der entscheidende Produktvorteil sollte nicht „Rechnung in sieben Tipps“ heißen, sondern „Eine korrekte Rechnung ohne unnötige Schritte“.** Das ist für ein regelmäßig bezahltes Geschäftswerkzeug die wesentlich belastbarere Leitidee.
