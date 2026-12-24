# Startbahn (Avinota): Nachprüfung
**Lauf 3, 23.12.** · Zweig `claude/flugtracker-leitbild` @ 713d02e8f · Pfade ab `Apps/Startbahn/`. Nur Quelltext, Läufe und Fotos gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 51155334531: grün im fünften Anlauf, 44 Tests, 0 Fehler, Commit cfb37fe28 (Prüf-Zweig), samt Baustein für den Sperrbildschirm. Unterschied zum Endstand nur `scripts/aktive_apps.txt`. Der Satz „nie übersetzt, nie getestet“ im Bauer-Bericht gilt nicht mehr. Fotos vom Endstand: Lauf 51225092934 wartet noch, **Aussehen ungeprüft**.

Ergebnis: 3 bestanden, 0 durchgefallen; P3, P7 und N6 offen (Inhaber). Trotzdem **Funktion: NICHT BESTANDEN**: Die neue Sperrbildschirm-Anzeige kann ein altes Gate, eine alte Abflugzeit oder einen annullierten Flug zeigen (O1, O2).

| ID | Ergebnis | Beleg |
|---|---|---|
| P3, P7 | offen (Inhaber) | unverändert |
| N6 Großbritannien | offen (Inhaber) | Rechtstext nicht freigegeben |
| M1 Ferienziele | bestanden | `Sources/Airports.swift` `SearchWords`, `spelledOut`; Test mit 15 Wörtern unter den ersten 3, im Mac-Lauf grün |
| M2 Ersatzflug | bestanden | `Sources/Eu261.swift` gegen Art. 5 Abs. 1 c und Art. 7 Abs. 2 nachgerechnet: 7.680 Fälle mit und ohne Ersatzflug, 0 Abweichungen. Ohne Angabe kein Betrag, „kein Ersatzflug“ → 250 €. Frage im Rechte-Reiter und im Bearbeiten-Blatt. Vor dem Abflug fehlt der Weg dorthin, siehe O2 |
| M3 Einstellungen löschen | bestanden | `ProfileView.erase` → `Prefs.reset`, beendet auch die Anzeige; Test echt |

Sperrbildschirm-Anzeige gelesen: Ohne Erlaubnis startet sie nicht und nichts bricht (`areActivitiesEnabled`, `try?`); keine doppelte Anzeige; kein Netz. Der einzige Test prüft nur die Auswahl des Flugs, nicht Start, Änderung oder Ende.

## Neue Aufgaben
- **Startbahn-O1** (schwer, neu) Der Sperrbildschirm zeigt in den letzten 3 Stunden alte Angaben. Abgeglichen wird nur, wenn sich die geplanten Erinnerungen ändern (`Views/RootView.swift:37`) oder die App wieder nach vorn kommt. Ab 3 Stunden vor Abflug gibt es für den Flug keine Erinnerung mehr (`ReminderPlanner.plans`), also löst dort nichts aus: Wer dann Gate oder Abflugzeit ändert und das iPhone sperrt, sieht das alte Gate und die alte Zeit; ein gelöschter Flug zählt weiter herunter; ein neu eingetragener erscheint nicht. Ebenso bleibt die Anzeige stehen, wenn man die Erinnerungen ausschaltet (`ProfileView` ruft nur den Planer auf). Änderung: auf den Inhalt der Anzeige selbst reagieren (Flug, Zeit, Gate, Strecke, Nummer, Stand) und auf den Schalter. Abnahme: Test: Flug in 2 h, Gate F27 → B12 löst einen Abgleich mit B12 aus; Löschen und Schalter aus → keine Anzeige.
- **Startbahn-O2** (schwer) Eine vom Nutzer eingetragene Annullierung wirkt vor dem Abflug nicht. „Was ist passiert? Annulliert“ setzt nur `disruptionRaw`; Anzeige, Erinnerungen, Detailseite und Rechte-Liste fragen aber `status == .cancelled`, und den setzt die App nirgends außer beim Beispiel. Folge: Der annullierte Flug zählt auf dem Sperrbildschirm herunter, die Erinnerung „Abflug in 3 Stunden“ kommt, und in „Rechte“ fehlt er bis nach der geplanten Ankunft. Bei den Erinnerungen war das schon so; neu ist die Anzeige und dass die Zeile zu den Rechten auf der Detailseite verschwindet, solange die Ersatzflug-Frage offen ist (`FlightDetailView.swift`, nur bei Betrag > 0). Der Test ist grün, weil er `status` direkt setzt. Änderung: eine gemeinsame Regel „annulliert“ aus Stand oder Nutzerangabe überall verwenden; Zeile zu den Rechten auch bei offener Frage. Abnahme: Test: `disruption = .cancellation`, Abflug in 2 h → keine Anzeige, keine Erinnerung, Flug in der Rechte-Liste.
- **Startbahn-O3** (mittel, neu) Nach dem Abflug bleibt die Anzeige mit 0:00 und voller Bahn stehen, bis die App wieder geöffnet wird oder iOS sie nach Stunden entfernt. Nichts beendet sie zum Abflug, das Verfallsdatum (`staleDate`) wertet `Widget/FlightLiveWidget.swift` nicht aus. Änderung: bei verfallener Anzeige statt 0:00 „Planmäßig abgeflogen“ zeigen und das Ende zum Abflug vorsehen, soweit iOS es ohne Server zulässt. Abnahme: am iPhone, App nach dem Start der Anzeige nicht mehr öffnen: nach dem Abflug kein 0:00.


---

# Startbahn (Avinota): Nachprüfung
**Lauf 2, 22.12.** · Zweig `claude/flugtracker-leitbild` @ 929b94401 · Pfade ab `Apps/Startbahn/`. Nur Quelltext gelesen und nachgerechnet, nichts auf einem iPhone gesehen.

Mac-Lauf 50988052679: grün, 39 Tests, 0 Fehler, Commit 94300b9d7 (Prüf-Zweig). Unterschied zum Endstand nur `scripts/aktive_apps.txt`.

In Lauf 1 war keine P-Aufgabe durchgefallen. Ergebnis: 6 bestanden, 0 durchgefallen; P3 und P7 bleiben offen (Inhaber). **Funktion: BESTANDEN**, soweit ohne Flugdaten-Quelle möglich; der Rechtstext zu Großbritannien braucht vor dem Einreichen das Ja des Inhabers.

| ID | Ergebnis | Beleg |
|---|---|---|
| P3, P7 | offen (Inhaber) | unverändert, kein Netzaufruf |
| N1 Flugtag | bestanden | `Sources/L10n.swift` `day(_:in:)`; alle Aufrufe geben die Zone des Abflughafens mit (Liste, Detail, Rechte, Logbuch, Teilen, CSV), Schreiben mit Jahr `Views/RightsView.swift` `letter`. Test JFK 14.12. 18:40 wäre beim alten Stand rot |
| N2 Suche | bestanden | Suche in Python nachgebaut: alle 120 Städtezeilen gültig, 7.964 Kürzel ohne Doppelte; Vienna, Munich, Rome, Tokyo, Cape Town, Monachium, Ginevra richtig auf Platz 1. Lücke bei Ferienzielen siehe M1 |
| N3 Ersatzflug | bestanden | `Sources/Eu261.swift` `asksForReroute`, Grenzen 1 h/2 h und 2 h/4 h stimmen mit Art. 5 Abs. 1 c; Frage in `RightsView.swift`. Tests decken 3 Tage/90 min und 10 Tage/3 h. Lücke ohne Ankunftsangabe siehe M2 |
| N4 Airline | bestanden | Tabelle zuerst (`Eu261.applies`), Antwort wird bei neuer Airline gelöscht (`FlightDraft.apply`), Frage nur bei unbekanntem Kürzel; Test mit genau dem Ablauf |
| N5 Erinnerung | bestanden | `Views/RootView.swift:36` vergleicht jetzt die Pläne selbst; Test prüft nur den Planer, die Verknüpfung ist gelesen |
| N6 Großbritannien | bestanden, Freigabe offen (Inhaber) | LHR–JFK und LHR–VIE mit BA → eigener Hinweis ohne Betrag; EU-Airline in die EU bleibt EU-Recht. Rechtstext nicht freigegeben |

Umbau: Der vierte Flug wartet weiter auf Plus und wird nach dem Kauf gespeichert (`AddFlightView.swift`), die neue Bezahlseite nennt Preis und Abbuchungstag.

## Neue Aufgaben
- **Startbahn-M1** Ferieninseln sind nicht zu finden. „Mallorca“, „Majorca“, „Kreta“, „Zypern“ liefern 0 Treffer, „Crete“ nur Sitia; ebenso „Kiew“, „Cracow“ sowie „Muenchen“, „Koeln“, „Zuerich“ ohne Umlaut-Taste. Änderung: Suchwörter (Insel, Region, zweite Schreibweise, ae/oe/ue) zu `citynames.tsv` ergänzen, nur für die Suche. Abnahme: Test: Mallorca → PMI, Kreta → HER, Zypern → LCA, Muenchen → MUC unter den ersten 3.
- **Startbahn-M2** Rest von N3: Wer nur „annulliert“ einträgt und die Ankunft mit dem Ersatzflug nicht angibt, bekommt sofort den vollen Betrag und das fertige Schreiben, ohne Frage nach einem Ersatzflug (`Eu261.asksForReroute` endet ohne Ankunft; der Hinweis steht nur klein im Bearbeiten-Blatt). ZRH–VIE, 3 Tage vorher, Ursache Airline → „Ihnen stehen voraussichtlich zu: 250 €“, auch wenn der Ersatzflug 30 min später ankam. Änderung: bei Annullierung unter 14 Tagen „Gab es einen Ersatzflug?“ fragen (nein / ja mit Ankunft); bis dahin „hängt vom Ersatzflug ab“. Abnahme: Test: Annullierung ohne Angabe → kein fester Betrag; „kein Ersatzflug“ → 250 €.
- **Startbahn-M3** „Alle Daten löschen“ verspricht auch „Einstellungen“ (`ich.delete.message`, 8 Sprachen); Sprache, Aussehen und Erinnerungs-Schalter bleiben aber gespeichert (`Views/ProfileView.swift` `deleteAll` löscht nur Flüge). Gilt genauso für Preiswacht und Paketlotse. Änderung: Schlüssel aus `Prefs` und `AppLang.key` mit löschen oder „und Einstellungen“ streichen. Abnahme: Test: Löschen → Schlüssel leer, oder Text angepasst.


---
# Design neu benotet (blind), Lauf 2

# Startbahn (Avinota) – Design-Blindprüfung
Geprüft: alle 19 Bilder, einschließlich Dunkel (Flüge), Englisch, Polnisch und größter Schrift (Flüge, Ich, Rechte, Bezahlseite). Hinweis: 9-leer-groesste-schrift.jpg zeigt nicht den leeren Zustand, sondern einen Flug. Der leere Zustand in größter Schrift ist damit ungeprüft.

| Note | Wert | Bilddetail |
|---|---|---|
| Leicht/modern | 8 | 2-fluege: große dünne 06:50, viel Luft, nur eine Karte. Unten verdichtet es sich: Reservebalken, vier Uhrzeiten und Liste. |
| Menschlich statt KI | 9 | Bordkarte mit Abriss und die Startbahn, auf der das Flugzeug von 20 h auf 3 h vorrückt, sind durchdacht, kein Zierrat. |
| Eigenständig | 9 | Startbahnlinie kehrt im Logbuch als „Einmal um die Erde“ wieder; keine Vergleichs-App des Hauses hat Ähnliches. |
| Klarheit | 8 | Zeit, Gate und Rest in 2 Sekunden da. Es fehlt aber der Tag: „06:50 · noch 20 h“ ohne „Morgen“; 08:15 in der Karte ohne Beschriftung. |
| Handwerk | 7 | 9-ich-groesste-schrift: „Wie das“ ist oben sichtbar abgeschnitten, vom Pfeil fehlt eine Hälfte. 2b-detail: rechte Kartenhälfte leer, „Löschen“ klebt an der Leiste. |

## Aufgaben nach Wirkung
### Startbahn-D1 · 9-ich-groesste-schrift.jpg · Abgeschnittene Auswahl
- Stört: Bei größter Schrift werden die Auswahlwerte in eine feste Höhe gezwängt und oben gekappt, außerdem eingerückt.
- Lösung: Ab Bedienungshilfen-Größen Beschriftung und Wert untereinander, beide linksbündig am Rand (18 pt), Wert ohne feste Höhe, mehrzeilig, Pfeil 20 pt rechts daneben, 12 pt Abstand oben und unten. Gilt für Sprache und Aussehen.
- Abnahme: „Wie das iPhone“ ist vollständig lesbar und beginnt an derselben Kante wie „Sprache“.
### Startbahn-D2 · 2-fluege.jpg (auch EN, PL, dunkel) · Tag fehlt
- Stört: Wer um 9:41 „06:50“ liest, muss den Tag aus „noch 20 h“ errechnen. „20 h 00 min“ ist unnötig genau.
- Lösung: Titel „Nächster Abflug“ durch „Morgen ab Wien“ ersetzen (28 pt; sonst „Heute ab …“ oder „Mi. 23. Dez. ab …“), darunter 06:50. Rechts unter der Bahn „Wien“ streichen. Rest über 12 h auf volle Stunden: „noch 20 h“. Unter 08:15 in der Karte „Ankunft“ (12 pt #666D73). Gate auf die Grundlinie der 06:50 setzen.
- Abnahme: Tag und Ort stehen in der ersten Zeile, F 27 und 06:50 haben dieselbe Grundlinie.
### Startbahn-D3 · 2-fluege-3-stunden.jpg · Markenzeichen: die Bahn wird lebendig
- Stört: Die Startbahn ist ein starkes Zeichen, sagt aber zwischen 20 h und 3 h nur „mehr Striche“; nichts passiert am Reisetag.
- Lösung: Die letzten 24 h in einer Bahn von 40 pt Höhe statt 20 pt. Ab 3 h drei beschriftete Marken als 2 × 12 pt Striche: „Los“, „Boarding“, „Start“, Uhrzeiten 12 pt darunter, nur soweit eingetragen. Flugzeug 28 pt. Beim Abflug hebt es in 0,8 s mit 12 Grad Neigung über die grünen Schwellenstriche ab, danach wird die Bahn zur Strecke VIE–FRA. Dieselbe Bahn auf Sperrbildschirm und Dynamic Island. Bei „Bewegung reduzieren“ nur Überblenden.
- Abnahme: Das 3-Stunden-Bild unterscheidet sich klar vom 20-Stunden-Bild; mindestens zwei Marken mit Uhrzeit sind lesbar.
### Startbahn-D4 · 2b-detail.jpg · Bordkarte verloren
- Stört: Das Detail zeigt einen gewöhnlichen Schattenkasten statt der Bordkarte, 06:50 und 08:15 links gestapelt, rechts Leere. „Teilen“ und „Ändern“ wirken ungleich, „Löschen“ sitzt 15 pt über der Leiste.
- Lösung: Dieselbe Bordkarte mit Abriss, 180 pt hoch, ohne Schatten: links VIE 06:50, rechts FRA 08:15 (je 34 pt), Bahn dazwischen, Abriss mit Gate, Sitz, Terminal. „Teilen“ als Symbol oben rechts, „Ändern“ als Textknopf daneben. „Löschen“ ans Ende, 24 pt Abstand, #B3261E. Der grüne Großknopf entfällt.
- Abnahme: Karte in 2b hat Kerben und Abriss wie in 2-fluege, kein leeres Viertel, „Löschen“ frei über der Leiste.
### Startbahn-D5 · 4-rechte.jpg, 9-rechte-groesste-schrift.jpg · Erst Geld, dann Recht
- Stört: Drei Zeilen Verordnungstext vor dem Knopf; in größter Schrift liegen neun Zeilen davor, der Knopf ist außer Sicht. Nicht klar, welchen Flug „Jetzt fordern“ meint.
- Lösung: Reihenfolge: 500 €, „offen aus 2 Flügen“, Knopf „250 € für EW 9581 fordern“, Flugliste, danach der Rechtstext (13 pt) mit dem Hinweis zusammengefasst. In der Liste „nicht gefordert“ durch „offen“ ersetzen, Betrag rechts 17 pt.
- Abnahme: In größter Schrift ist der Knopf ohne Scrollen zu sehen, sein Text nennt den Flug.
### Startbahn-D6 · 3-neu.jpg · Toter Knopf, tote Fläche
- Lösung: „Weiter“ erst zeigen, wenn eine Flugnummer eingetippt ist, dann direkt über der Tastatur. Scan-Karte 160 pt statt 123 pt hoch, Symbol 44 pt. Tagesauswahl linksbündig mit dem Rand, „25. Dez.“ mit 18 pt Abstand zum rechten Rand.
- Abnahme: Kein grauer Großknopf im Anfangszustand; die Scan-Karte ist eindeutig der erste Schritt.


---

# Lauf 4, nachgeprüft 23.12.2026: Funktion bestanden, Noten 9/8/8/8/8, noch nicht fertig

## Funktion
# Startbahn (Avinota): Nachprüfung
**Lauf 4, 23.12.** · Zweig `claude/flugtracker-leitbild` @ fd18ea4a6 · Pfade ab `Apps/Startbahn/`. Nur Quelltext, Läufe und Fotos gelesen, nichts auf einem iPhone gesehen.

**Funktion: BESTANDEN.** Mac-Lauf 51236844372 (dritter Anlauf): grün, 48 Tests, 0 Fehler. Unterschied zum Endstand nur `scripts/aktive_apps.txt`.

| ID | Ergebnis | Beleg |
|---|---|---|
| O1 alte Angaben auf dem Sperrbildschirm | behoben durch Entfernen | `FlightLive.swift`, `Shared/`, `Widget/`, Ziel `AvinotaWidget` und `NSSupportsLiveActivities` sind weg |
| O2 Annullierung vor dem Abflug | behoben | Eine Regel `Sources/Models.swift:119` `isCancelled`; benutzt in Erinnerungen (`StartbahnApp.swift:114`), Start (`Views/FlightsView.swift:37`, `:78`), Rechte (`isRightsCase`, `Models.swift:127`), Logbuch und Tabelle. Zeile zu den Rechten auch bei offener Frage (`Views/FlightDetailView.swift:41`) |
| O3 0:00 nach dem Abflug | behoben durch Entfernen | siehe O1 |
| P3, P7, N6 | offen (Inhaber) | unverändert |

**Reste und Werbung:** In App, Texten (8 Sprachen), `STORE.md`, `project.yml` und Arbeitsabläufen steht nichts mehr von der Sperrbildschirm-Anzeige. Die Wörter kommen nur noch in Marktnotizen und alten Entwürfen vor (`LEITBILD.md`, `UEBERGABE.md`: „später“, `entwuerfe/`), das sieht kein Kunde.

**Verloren gegangen ist nichts:** Annullierte Flüge verschwinden vom Start, sind aber unter „Rechte“ zu öffnen, zu ändern und zu löschen. Flüge im Logbuch sind jetzt antippbar. Alle 288 Texte liegen in 8 Sprachen vor, die Platzhalter stimmen.

**Tests:** `testUserCancellationCountsBeforeDeparture` setzt genau das Feld, das das Bearbeiten-Blatt speichert, und wäre beim alten Stand rot. Die Flüge sind im Test gebaut, die Regeln sind die echten der App. Dass der Knopf auf dem Start zum richtigen Fall führt, prüft kein Test (im Quelltext richtig verbunden).

## Neue Aufgaben
- **Startbahn-O4** (klein) Die Bahn als Maß widerspricht der Rechnung im Bild. `Views/RightsView.swift:111` endet bei drei Stunden; auf Foto 4-rechte steht das Flugzeug bei +3 h 41 min **vor** der grünen Schwelle, obwohl 250 € zustehen. 2 h 59 min und 3 h 41 min sehen gleich aus. Lösung: Ab 180 Minuten das Flugzeug hinter der Schwelle zeichnen. Abnahme: Foto 4-rechte, Flugzeug rechts der grünen Striche; Test mit 179 und 180 Minuten.

## Nur am iPhone prüfbar
- Flug in wenigen Stunden eintragen, „Annulliert“ wählen: keine Mitteilung kommt, der Hinweis steht oben auf dem Start (auf keinem Foto) und öffnet den richtigen Fall.
- Bordkarte scannen, Löschen aus „Rechte“, neue Karte „Neu“ mit VoiceOver.

## Design (blind)
# Startbahn (Avinota) – Design-Blindprüfung
Noten: leicht/modern 9 · menschlich 8 · eigenständig 8 · Klarheit 8 · Handwerk 8

Stark: dünne Abflugzeit mit grünem Doppelpunkt, Bordkarte mit Riss-Kante, Umstiegsbalken mit „45 min Reserve“ (2-fluege). Das trägt eine Marke.
Schwach: Die Pistenlinie steht auf fast jedem Bild und bedeutet jedes Mal etwas anderes. Kleine graue Beschriftungen und ein Rechtstext in Grau drücken die Klarheit.

**Startbahn-D1 – Markenzeichen: die Piste zählt wirklich** (2-fluege, 2-fluege-3-stunden, 1-begruessung, 7-bezahlseite)
Stört: Bei „noch 20 h“ und „noch 3 h“ sieht die Linie fast gleich aus. Strichzahl und zwei grüne Balken erklären sich nicht. Auf Begrüßung und Bezahlseite ist sie Schmuck.
Lösung: Ein Strich = eine Stunde. Über 12 h nur die 12 letzten Stunden zeigen, Flugzeug parkt links davor. Ab 12 h rollt es Strich für Strich vor, verbrauchte Striche verschwinden. In der letzten Stunde wechselt die Linie auf 12 Striche zu je 5 min. Linie volle Breite, Strich 4 pt hoch, 6 pt Lücke, #14213D, Flugzeug 28 pt. Rechts statt der zwei Balken die Schwelle: 4 kurze Längsstreifen 3×16 pt, #2A7D10. Auf der Bezahlseite entfällt sie.
Abnahme: Bei 3 h liegen genau 3 Striche vor dem Flugzeug, bei 20 h genau 12; auf 7-bezahlseite keine Linie.

**Startbahn-D2 – Uhrzeiten unter der Piste** (2-fluege-3-stunden)
Stört: „Boarding 06:10“ und „Start 06:50“ stehen eng, „Start“ sitzt links vom Bahnende, ihm fehlt der grüne Strich. Schrift winzig.
Lösung: „Start 06:50“ weglassen (steht 90 pt darüber riesig). Nur „Los 04:20“ und „Boarding 06:10“, je 13 pt, Zeit halbfett #14213D, Wort #55617A, mittig unter dem Strich. „noch 3 h“ statt „noch 3 h 00 min“, 16 pt Abstand darüber.
Abnahme: zwei Marken, mindestens 40 pt Luft dazwischen, 06:50 nur einmal im oberen Drittel.

**Startbahn-D3 – Rechte ohne Textblock** (4-rechte)
Stört: Sechs Zeilen kleiner grauer Rechtstext, unten tote Fläche. Oben „500 €“, der Knopf fordert aber nur 250 €; der zweite offene Fall hat keinen Weg.
Lösung: Jede offene Zeile bekommt rechts unter dem Betrag „Fordern“ (15 pt halbfett, #2A7D10, Tippfläche 44 pt) statt „offen“. Hauptknopf bleibt für den ersten Fall. Text auf eine Zeile kürzen: „Schätzung nach EU 261, keine Rechtsberatung“ 13 pt, dahinter „Mehr“ für den Rest. Spaltenwort „Flug“ entfällt.
Abnahme: höchstens zwei Zeilen Fußtext; zwei „Fordern“ in der Liste.

**Startbahn-D4 – Flugdetail füllen und ordnen** (2b-detail)
Stört: Gate, Sitz, Terminal gequetscht im schmalen Abriss, links daneben Leerraum mit bedeutungsloser Pistenlinie. In der oberen Kapsel große Lücke zwischen Teilen-Zeichen und „Ändern“. „Löschen“ schwebt frei.
Lösung: Karte: Zeiten 34 pt, darunter „1 h 25 min · A320“ 13 pt; Pistenlinie raus. Abriss als unterer Streifen über volle Breite mit drei Spalten Gate | Sitz | Terminal, Wert 22 pt, Wort 13 pt. Flugzeit/Flugzeug aus der Liste streichen. Kapsel: 12 pt Abstand. „Löschen“ in „Ändern“ verschieben.
Abnahme: drei Werte nebeneinander unter der Riss-Kante, kein Rot auf der Seite.

**Startbahn-D5 – Leer- und Startbild als echter Moment** (2c-leer, 1-begruessung)
Stört: 2c-leer: blasses Gerippe mitten in viel Leere, Text klebt links darunter. 1-begruessung: vier Absätze grau/schwarz statt eines Versprechens, darunter tote Fläche.
Lösung: Leer: Karte direkt 24 pt unter den Titel, 180 pt hoch, darin „___ → ___“ als Kürzel in 44 pt dünn #A9B4C6; Satz auf „Bordkarte scannen. Fertig.“ kürzen. Begrüßung: Karte auf 200 pt vergrößern, nur ein Satz 17 pt „Scannen, Umstieg sehen, Geld zurückholen.“ und „Ohne Konto.“
Abnahme: Begrüßung höchstens zwei Textzeilen zwischen Karte und Preishinweis.

**Startbahn-D6 – Kleinteiliges lesbar, Angebot konkret** (2-fluege, 5-logbuch, 7-bezahlseite)
Stört: „Gate“, „Sitz“, „Ankunft“, „Einmal um die Erde“ um 11 pt. „Günstiger pro Monat“ sagt nichts.
Lösung: Kleinste Schrift im Inhalt 13 pt, #55617A. Bezahlseite: „1,67 € im Monat“ statt „Günstiger pro Monat“.
Abnahme: nichts außer Menüleiste unter 13 pt; Zahl steht im Jahresfeld.

# Lauf 5, Design blind benotet 23.12.2026: 9/8/9/8/7, noch nicht fertig (Funktion folgt)

# Startbahn (Avinota) – Design-Blindprüfung

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 8 | 9 | 8 | 7 |

**Muss bleiben:** große dünne Abflugzeit mit grünem Doppelpunkt; Startbahn mit Flugzeug und grüner Schwelle; Bordkarte mit Abriss; Umstiegsbalken „45 min Reserve“ (bestes Element der App); „250 € für EW 9581 fordern“ als konkreter Knopf; kühler Grund #F7FBFE ohne Symbolkästchen; dunkle Fassung (`10-fluege-dunkel`) ist gleichwertig.

## Aufgaben nach Wirkung (Maße in pt)
**Startbahn-D1 · Markenzeichen: die Bahn muss stimmen** (`2-fluege`, `2-fluege-3-stunden`, `2-fluege-letzte-stunde`, `8-fluege-groesste-schrift`)
Stört: 20 h = 12 Striche, 3 h = 3, 45 min = 9. Näher am Abflug heißt mal weniger, mal mehr Striche; das Flugzeug steht immer ganz links. Ohne Erklärung bleibt das Schmuck.
Lösung: immer 12 Striche, 3 pt hoch, volle Breite. Drei feste Maßstäbe: über 3 h = 24 h (Strich 2 h), 1–3 h = 3 h (15 min), letzte Stunde = 60 min (5 min). Vergangene Striche #C9D0DB, kommende #13202F; das Flugzeug (22) sitzt an der Grenze und rollt mit der Zeit zur Schwelle. Über 24 h: ganz links, alles dunkel. Rechts unter der Schwelle „Abflug“ 13 #535C70. „Los“ und „Boarding“ liegen maßstäblich auf derselben Bahn.
Abnahme: bei 20 h sind 2 Striche grau, bei 45 min 3, bei 3 h keiner; das Flugzeug steht auf dem 20-h- und dem 45-min-Bild sichtbar an anderer Stelle.
**Startbahn-D2 · Start entlasten** (`2-fluege*`, `11-en-fluege`, `11-pl-fluege`)
Stört: 08:15 „Ankunft“ steht zweimal im Abstand von rund 150, „10:05“ ebenfalls zweimal; „noch 20 h“ ist kleiner als der Titel, obwohl es die wichtigste Auskunft ist. Mit den Marken rutscht „Wien 18:40“ bis an die Menüleiste (`2-fluege-3-stunden`).
Lösung: „noch 20 h“ 28 halbfett, 12 unter der Bahn. Bei Umstieg in der Bordkarte 08:15/Ankunft weglassen und Karte von 117 auf 92 kürzen. Unter „Danach“ den Anschlussflug mit 13-Zeile „Anschluss“ statt des Datums zeigen; das Datum des ersten Flugs neben den Titel („Do. 24. Dez.“, 15, #535C70).
Abnahme: „Ankunft“ kommt einmal vor; die letzte Zeile endet mindestens 16 über der Menüleiste; das Flugdatum ist ohne Antippen lesbar.
**Startbahn-D3 · Rechte: eine Handlung statt drei** (`4-rechte`, `9-rechte-groesste-schrift`)
Stört: „fordern“ steht dreimal, der Knopf wiederholt die erste Zeile. Die Bahn erscheint nur in einer von drei Zeilen und ist mit 145 winzig, „3 h“ bleibt auch bei größter Schrift klein. Betrag (48) klebt unter dem Titel, untere 40 % leer.
Lösung: Betrag 64 wie die Abflugzeit, 24 Abstand zum Titel. Den ersten Fall oben auf voller Breite zeigen: Name, dann Bahn über die ganze Breite mit Schwelle „3 h“ und Flugzeug bei „3 h 41 min“, direkt darunter der Knopf. Darunter „Weitere“ mit LX 1571 (rechts „250 €“ und Pfeil) und TP 1271. Das grüne „Fordern“ in den Zeilen entfällt; „3 h“ wächst mit bis 28.
Abnahme: genau ein grünes „fordern“; die Bahn ist mindestens 340 breit; EW 9581 steht nur im Hauptfall.
**Startbahn-D4 · Bezahlseite aufräumen** (`7-bezahlseite`, `bezahlseite-groesste-schrift`)
Stört: „Beispielpreise, nur für Bildschirmfotos“ ist sichtbar und die nächste Zeile läuft halb durchsichtig in den Knopf. „Gratis: 3 kommende Flüge …“ wiederholt die Tabelle. Das Thema Fliegen fehlt; bei größter Schrift ist „Monatlich“ halb verdeckt.
Lösung: Beispielhinweis aus Bildern entfernen, den Gratis-Satz streichen, Rechtstext komplett unter die Tabelle mit 24 Abstand zur Knopfleiste (Grund #F7FBFE deckend, Haarlinie #DCE3EC). Auswahl als Bordkarte: Preis rechts hinter dem Abriss. Bei größter Schrift „19,99 € pro Jahr“ in eine Zeile und den Monatspreis auf dieselbe Zeile ziehen.
Abnahme: keine halbe Textzeile über dem Knopf; beide Preise sind auch bei größter Schrift ohne Schieben sichtbar.
**Startbahn-D5 · Detail füllt sich nicht** (`2b-detail`, `9-detail-groesste-schrift`)
Stört: Wiederholt die Bordkarte vom Start; „Angaben“ hat eine einzige Zeile, darunter rund 270 leer. Bei größter Schrift stehen drei graue Zeilen vor dem Titel, der Teilen-Knopf fehlt.
Lösung: Titel zuerst, Datum darunter. „Angaben“ und Linie weg, „621 km · A320“ in die Karte. Darunter die Bahn aus D1 mit „Los 04:20“ und „Boarding 06:10“, dann „Ihre Rechte: ab 3 h Verspätung 250 €“ (17, Pfeil). Bei größter Schrift Teilen ans Seitenende.
Abnahme: unter der Karte stehen zwei nützliche Zeilen; Titel steht über dem Datum; Teilen ist überall erreichbar.
**Startbahn-D6 · Handwerk** (`3-neu`, `2-fluege`, `9-leer-groesste-schrift`, `11-pl-fluege`, `6-ich`)
Lösung: Feld „Heute“ beginnt bündig bei der Textkante (steht jetzt 9 zu weit links); neben „Sa“ ein „Datum“ für spätere Flüge. „z. B. LH 400“ heller (#8A93A3), wirkt sonst ausgefüllt. Senkrechter Abriss auf Start als dieselbe 1-pt-Strichlinie wie waagerecht, jetzt schraffiert und verschmiert. Leere Ansicht behält bei größter Schrift eine 96 hohe Bordkarte. Polnisch „Jutro: Wiedeń“ lässt Abflug oder Ziel offen: „Jutro z Wiednia“. „Ich“: „Flüge gespeichert“ und „Davon kommend“ in eine Zeile „6 Flüge, 3 kommend“.
Abnahme: linke Kanten liegen auf einer Linie; jeder Abriss sieht gleich aus.
**Stand der Bilder:** kein klarer Fremdkörper. Auffällig, aber wohl nachgestellt: die Uhr zeigt überall 9:41, auch bei „noch 3 h“ und „noch 45 min“ vor 06:50.


# Startbahn (Avinota): Funktionsprüfung Runde 6
24.12. · `5d6d7fb32` gegen `fd18ea4a6` (Runde 5 und 6) · Pfade ab `Apps/Startbahn/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und Fotos gelesen, nichts bedient.

**Urteil: NICHT BESTANDEN, wegen eines einzigen mittleren Punkts (O5): ein Satz stellt Geld in Aussicht, wo die Verordnung gar nicht gilt.** Das ist eine kleine Änderung an zwei Stellen. O4 ist behoben, die Beträge selbst rechnet die App richtig.

## Alter Punkt
- **O4 behoben:** `Sources/TravelDay.swift:117-125`. 179 Minuten: Nase 6 pt vor der Schwelle; 180 Minuten: ganzes Flugzeug 10 pt dahinter. Test für beide Werte und 221; Fotos 4-rechte und 4b-fall stimmen.

## Mittel
- **O5 (neu) „Geld gibt es erst ab 3 Stunden Verspätung bei der Ankunft“ steht auch bei Flügen, für die es nie Geld gibt.** V`RightsView.swift:292` prüft nur Art der Störung und Minuten, nicht, ob die Verordnung gilt. Beispiel New York nach Los Angeles mit United, 20 Minuten später: Der Satz lässt glauben, ab 3 Stunden gäbe es Geld. Bei 4 Stunden fährt das Flugzeug hinter die grüne Schwelle, und VoiceOver sagt „ab 3 Stunden gibt es Geld“ (V`Bahn.swift:206`), obwohl „Voraussichtlich kein Anspruch“ darüber steht; ebenso bei Unwetter. Jeder vergangene Flug landet in dieser Liste, also trifft es jeden mit einem Flug außerhalb Europas. Überschrift und Häkchenliste sind richtig, darum nicht schwerer. · **Lösung:** Beides nur zeigen, wenn die Verordnung gilt (`Eu261.applies(...) == true`). Sonst statt des Satzes „Die EU-Verordnung gilt für diesen Flug nicht.“ und keine Bahn (`:232`). Gilt sie, aber der Grund ist außergewöhnlich: keine Bahn, Satz „Bei außergewöhnlichen Umständen gibt es keine Entschädigung.“ Tests: JFK–LAX mit 20 und 240 Minuten, VIE–FRA mit 240 Minuten und Unwetter.

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| O6, alt | **Ohne eingetragene Ankunft heißt es „kein Anspruch“,** auch wenn „Verspätet“ gewählt ist (`Models.swift:140`: 0 Minuten). Wer nur „Verspätet“ wählt, könnte aufgeben | Fehlt die Ankunft: „Ankunft eintragen“ statt „kein Anspruch“, mit Weg zu „Angaben korrigieren“ |
| O7, alt | **Verspäteter Abflug lässt sich nicht eintragen.** Titel und Bahn rechnen zwar damit, aber `estimatedDeparture` setzt nur der Test. Am Boden steht nach der Planzeit „laut Plan unterwegs“. Ändert man stattdessen „Strecke und Zeiten“, gilt die neue Zeit als geplant, und die Verspätung zählt danach nicht mehr | Feld „Neuer Abflug“ im Blatt „Ändern“ (Datenfeld gibt es schon); bis dahin Hinweis: „Bei Verspätung hier nichts ändern“ |
| O8, alt | **Über 3.500 km bei 3 bis 4 h steht „halbiert von 600 € (Ersatz kam bald an)“** (`rights.reduced`, V`RightsView.swift:303`). Betrag 300 € stimmt, die Begründung nicht: Es gab keinen Ersatzflug | Bei Verspätung: „halbiert von 600 € (unter 4 Stunden)“ |
| O9, alt | **Frist nur für Deutschland.** Sie heißt ehrlich „Richtwert Deutschland“, der Satz nennt andere Fristen, aber nicht, dass sie viel kürzer sein können (nach meinem Kenntnisstand z. B. Polen 1 Jahr). In der polnischen App steht so ein Datum drei Jahre voraus. Außerdem zählt das Jahr in der Zeitzone des iPhones (`Eu261.swift:168`) | Zusatz „in manchen Ländern nur 1 Jahr“, Fristen je Land rechtlich prüfen lassen; Jahr am Abflugort rechnen |
| O10, neu | **Neues EU-Recht:** Laut Suche ist die Reform der Verordnung im Oktober 2026 veröffentlicht und gilt ab 23.10.2027; 3 Stunden und Beträge sollen bleiben. Den Gesetzestext konnte ich nicht öffnen, Fristen und Ausnahmen sind ungeprüft. Heute rechnet die App nach geltendem Recht | Vor dem Stichtag Rechner prüfen, Stichtag am Flugdatum festmachen; in `SOLL.md` vermerken |
| O11, teils neu | **Texte außerhalb der App:** `STORE.md` verspricht 7 Tage Test für „Jahr oder Monat“ (`:41,77,113,151,189,227,265,303`), vorgesehen ist er nur fürs Jahr. „Darunter Ihre Bordkarte“ (`:25` und Übersetzungen) stimmt für den Start nicht mehr, dort steht nur eine Flugzeile. `docs/avinota/support.html` nennt den Reiter „Suche“, `privacy.html:9` eine Suche in Beispieldaten; beides gibt es nicht | „Jahr (7 Tage gratis testen) oder Monat“; „darunter Strecke, Sitz, Gate und Terminal“; Hilfe und Datenschutz angleichen, vor dem Einreichen |

## Fluggastrechte nachgerechnet (`Sources/Eu261.swift`)
Stufen 250 bis 1.500 km, 400 bis 3.500 km und innerhalb der EU auch darüber, sonst 600: richtig, auch für französische Überseegebiete, Norwegen, Island, Schweiz. Ab genau 180 Minuten; über 3.500 km bei 3 bis unter 4 h die Hälfte, innerhalb der EU nicht. Kürzung mit Ersatzflug bei höchstens 2, 3, 4 h. Annullierung: 14 Tage; 7 bis 13 Tage (2 h früher, unter 4 h später); unter 7 Tagen (1 h, unter 2 h). Nichtbeförderung unabhängig vom Grund. Unwetter ergibt nichts, unbekannter Grund „je nach Grund“. Abflug außerhalb nur mit EU-Airline. Die neue Zeile „Ab 3 h … 250 €“ (über 3.500 km „Ab 4 h … 600 €“) stimmt und fehlt, wo die Verordnung nicht gilt. „Voraussichtlich“ steht bei jeder Summe.

## Nächster Termin, jede Grenze nachgerechnet (`TravelDay.swift:52-65`)
Los, Boarding, Abflug gelten jeweils bis zum Ende ihrer Minute, dann der nächste; in der Luft die Ankunft in Ortszeit des Ziels; nach der Ankunft verlässt der Flug den Start. Annullierte stehen oben als Hinweis, nicht als nächster Flug. Nachtflug, New York und Tokio, fehlende oder unsinnige Zeiten: richtig. Die Anzeige kann bis zu 59 s nachgehen, weil die Uhr nicht zur vollen Minute tickt; unkritisch.

## Sonst ohne Befund
- **Funktionen, selbst verglichen:** nichts verloren. Löschen sitzt jetzt im Blatt „Ändern“, auch vom Rechte-Fall aus; Gestern über „Datum“; Strecke in km auf der Bordkarte. Datenfelder unverändert.
- **„Nur das Foto“:** steht nirgends. Avinota schickt kein Foto; die Auswertung des Kerns wird nicht aufgerufen. „Verlässt das iPhone: Nichts“ und „Wird nur auf diesem iPhone gelesen“ stimmen.
- **Bezahlseite:** Preis, Test, erste Abbuchung, Erinnerung an Tag 5, Weg zum Kündigen ehrlich. 289 Texte in 8 Sprachen, Platzhalter gleich. „Bewegung reduzieren“ und größte Schrift beachtet.

## Tests und Lauf
- Lauf 51357532993 selbst gelesen (7. Anlauf): grün, 61 Tests, 0 Fehler. App-Ordner und `Packages` von `2343fe2ca` und `5d6d7fb32` haben dieselbe Git-Kennung. Kern-Tests hier „skipped“, für denselben Kern grün im Lauf 51381189771 (106 Tests).
- 48 → 61. **Seit Runde 4 fehlt ein Name: `testRunwayProgress`,** ersetzt durch `testRunwayCountsTheHours` (strenger: jede Minute, vier Breiten). Der Erbauer zählt ab Runde 5, daher „keiner fehlt“. Umgeschrieben zur neuen Bahn: `testCountdown`, `testRunwayMarks`, `testRunwayScales`, `testDepartureTitleNamesDayAndCity`; nicht schwächer. Echte Regeln; O5 bis O8 prüft keiner.

**Nur am iPhone:** Bordkarte scannen, Abheben, VoiceOver, Erinnerungen, Kauf, ob kein Lesegerät die Zeichnung erkennt.
**Braucht den Inhaber:** Kontaktangaben auf den Webseiten; Test nur beim Jahresabo einrichten; Fristen und Schreiben rechtlich prüfen lassen; Ja zum Einreichen.

## Design Runde 6
Noten: leicht/modern 9 · menschlich 8 · eigenständig 9 · Klarheit 9 · Handwerk 8

**Muss bleiben:** große Uhrzeit mit grünem Doppelpunkt; Kopfzeile „Boarding in 5 min“ (der nächste Schritt, nicht nur Abflug); Flugzeug auf der Bahn mit grüner Schwelle, auch als 3-Stunden-Grenze bei den Rechten (4, 4b) und als Strecke im Logbuch (5); Umstiegsbalken mit Reserve; Bordkarte mit Lochkante (2b, 3); Dunkelansicht; Bezahlseite (7).

**D1 – Bahn am Reisetag groß: das Markenzeichen** (2-fluege-3-stunden, -45-minuten, -30-minuten gegen 2-fluege-22-stunden)
- Stört: 22 Stunden und 30 Minuten vor Abflug sehen fast gleich aus; die Bahn ist nur ein 4-pt-Strich. Der spannendste Moment der App bleibt leise, während unten rund 190 pt frei sind.
- Lösung: Ab 3 h vor dem ersten Schritt bis Abflug wird aus dem Strich eine echte Startbahn von oben: volle Bildschirmbreite, 64 pt hoch, nur zwei Randlinien 1,5 pt #C3CADB, Mittellinie gestrichelt 3 pt #14233A, grüne Schwelle #2B7D12 (5 Streifen, 40 pt hoch) rechts mit 18 pt Rand. Flugzeug 40 pt statt 26 pt; zurückgelegte Mittellinie durchgezogen. Stationen als Querstriche, Beschriftung wie bisher darunter. Keine Füllfläche. Alles darunter rückt rund 50 pt tiefer. Bei über 3 h bleibt der feine Strich. Dunkel: Linien #4A536B, Schwelle #8FE070. Kleines Gerät: 48 pt hoch.
- Abnahme: 22-stunden und 30-minuten sind auf Briefmarkengröße sofort zu unterscheiden; New York JFK → Wien bleibt über der Leiste sichtbar.

**D2 – Schwelle in der Begrüßung abgeschnitten** (1-begruessung, 11-pl-begruessung, 12-begruessung-klein, 9-begruessung-groesste-schrift)
- Stört: Die grünen Streifen laufen aus dem Bild, während „Abflug 06:50“ am normalen Rand endet; wirkt wie ein Fehler, zumal 2-fluege es richtig zeigt.
- Lösung: Dieselbe Bahn wie in 2-fluege, Schwelle endet 18 pt vor dem Bildrand, bündig über „06:50“.
- Abnahme: Alle Streifen vollständig, rechte Kante gleich Knopfkante.

**D3 – In der Luft: doppelt und ohne Zeiten** (2-in-der-luft)
- Stört: VIE und FRA stehen zweimal untereinander, an der Strecke fehlen die Zeiten, beim Umstieg fehlt links „08:15 Ankunft“, sodass der Balken einseitig beschriftet ist.
- Lösung: Unter der Strecke links „VIE“ / „06:50“, rechts „FRA“ / „08:15“ (13 pt, zweite Zeile fett). Große Zeile „VIE → FRA“ entfällt; dafür eine Zeile „OS 111 · 1 h 25 min“ links, „Sitz 14A“ rechts. Beim Umstieg „08:15 Ankunft“ wie in 2-fluege.
- Abnahme: Jeder Flughafencode höchstens einmal im oberen Teil; Umstiegsbalken an beiden Enden beschriftet.

**D4 – „Kein Anspruch“ nennt den Grund nicht in der Prüfliste** (4c-kein-anspruch)
- Stört: Die Liste zeigt nur Erfülltes (grüner Haken bei „Abflug in der EU“), der entscheidende Punkt fehlt. Das widerspricht der Überschrift.
- Lösung: Erste Zeile „Ankunft 12 min später“, rechts fett „unter 3 h“ in #14233A (kein Rot). Danach EU und Strecke. Grauer Satz unter der Überschrift entfällt.
- Abnahme: Zeilenfolge wie in 4b lesbar, Ausschlussgrund steht oben.

**D5 – Beschriftung stößt zusammen** (11-en-fluege)
- Stört: „Boarding Departure“ liest sich als ein Wortpaar (rund 4 pt Abstand).
- Lösung: Mindestabstand 12 pt; auf Englisch „Departs“; reicht das nicht, rückt die mittlere Beschriftung nach links, ihr Punkt bleibt.
- Abnahme: Sichtbare Lücke in EN, DE, FR, PL, auch auf kleinem Gerät.

**D6 – Detail in größter Schrift reißt Paare auseinander** (9-detail-groesste-schrift)
- Stört: „621 / km“ getrennt; Karte ist ein Turm aus sechs Einzelzeilen, dazu fehlt der Teilen-Knopf aus 2b.
- Lösung: „VIE 06:50“ und „FRA 08:15“ je in einer Zeile (Code links grau, Zeit rechts), ebenso Gate, Sitz, Terminal; „Abflug“/„Ankunft“ nur für die Sprachausgabe. Geschütztes Leerzeichen vor „km“. Teilen als letzte Zeile der Seite.
- Abnahme: Strecke, Gate und Sitz ohne Scrollen sichtbar, keine getrennte Einheit.


# Startbahn (Avinota): Funktionsprüfung Runde 7
24.12. · `3a36a665e` gegen `5d6d7fb32` · Pfade ab `Apps/Startbahn/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokoll und Fotos gelesen, nichts bedient.

**Urteil: NICHT BESTANDEN, wegen eines mittleren Punkts (O12): Führt eine andere Airline den Flug durch, sagt die App bei Flügen in die EU das Falsche, in beide Richtungen.** Das war schon vorher so und wurde bisher übersehen. O5 bis O9 sind behoben, O10 ist vermerkt.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| O5 Geld-Satz ohne Verordnung | behoben | Eine Regel `Sources/Eu261.swift:153-160`; Bahn und Vorlesetext nur über `Models.swift:151`, Satz V`RightsView.swift:311`. Foto 4d stimmt |
| O6 Ankunft fehlt | behoben, Rest in O14 | `Eu261.swift:231,257`; Foto 4e. Außerhalb der EU und bei Unwetter wird richtig nicht gefragt |
| O7 Neuer Abflug | behoben, Reste O13 bis O15 | V`FlightDetailView.swift:279`, `Models.swift:164`. Wirkt auf Start, Detail, Erinnerungen, Rechte, Umstieg, Teilen |
| O8 Grund der Hälfte | behoben | V`RightsView.swift:327` |
| O9 Frist | behoben | `Eu261.swift:209-211`, Jahr am Abflugort; Hinweis „auch deutlich kürzer“ in 8 Sprachen |
| O10 neues EU-Recht | vermerkt | `SOLL.md`, Nachtrag; weiter offen bis zum Stichtag 23.10.2027 |
| O11 Ladentext, Webseiten | behoben | `STORE.md` 8-mal „Jahr mit Test, oder Monat“; `support.html` und `privacy.html` passen zur App |

## Mittel
- **O12 (alt, neu gefunden) Entscheidend ist die Airline, die fliegt, nicht die auf dem Ticket.** Bei Abflug außerhalb der EU und Ankunft in der EU gilt die Verordnung nur, wenn die *ausführende* Airline aus der EU kommt. Die App nimmt die ersten zwei Zeichen der Flugnummer (`Models.swift:103`), die Tabelle schlägt jede Antwort (`Eu261.swift:128`), und nirgends steht ein Hinweis. New York nach Frankfurt mit LH-Nummer, geflogen von United, 4 h später: „600 €“ samt Schreiben, zu Unrecht. Umgekehrt, UA-Nummer, geflogen von Lufthansa: „Die EU-Verordnung gilt für diesen Flug nicht“, obwohl 600 € zustehen; dieser Satz ist seit dieser Runde eindeutig. Solche Gemeinschaftsflüge sind auf der Langstrecke üblich. Gescannte Bordkarten sind weniger betroffen, dort steht nach dem Standard die ausführende Airline. · **Lösung:** neues freiwilliges Feld `operatorInEU: Bool?`; in `applies` gilt `operatorInEU ?? Tabelle ?? airlineInEU`. Im Rechte-Fall bei Abflug außerhalb und Ankunft in der EU immer fragen: „Wer hat den Flug durchgeführt?“ (diese Airline / andere aus der EU, Norwegen, Island, Schweiz / andere von außerhalb), bei neuer Nummer zurücksetzen. Auch `promise` und `delayRule` daraus lesen. Bis dahin mindestens der Satz „Es zählt die Airline, die den Flug durchführt“ unter dem Ergebnis. Tests: JFK–FRA mit LH von außerhalb = kein Anspruch, mit UA von EU-Airline = 600 €, VIE–JFK unverändert.

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| O13, neu | **Vorverlegung gilt als „Ankunft pünktlich, voraussichtlich kein Anspruch“** (`Eu261.swift:258`, `hm` macht aus minus null). Mehr als 1 Stunde früher zählt nach dem EuGH (C-146/20) wie eine Annullierung. Auf dem Start fehlt dann auch „geplant …“ (V`FlightsView.swift:298`) | Neuer Abflug über 60 min früher: Satz „Vorverlegt um mehr als 1 Stunde zählt wie eine Annullierung“ mit Weg zu „Was ist passiert?“ statt „kein Anspruch“; „geplant“ auch bei früher |
| O14, neu | **Geschätzte Ankunft sieht in der Rechte-Liste fertig aus.** Unter 3 h steht dort „kein Anspruch“, obwohl niemand die Ankunft eingetragen hat (V`RightsView.swift:157`); ab 3 h zählt die Schätzung in die große Summe, auch vor dem Abflug (`:21,49`). Der Fall selbst sagt „Geschätzt“ | In der Zeile bei `arrivalIsEstimate` „Ankunft eintragen“, solche Fälle nicht in die Summe |
| O15, neu | **Je größer die Verspätung, desto stiller der Umstieg.** Kommt der erste Flug 3 h oder mehr nach dem Abflug des zweiten an, verschwindet der ganze Umstieg samt „kaum zu schaffen“ (`FlightData.swift:74`), der verpasste Flug steht da wie jeder andere. Davor zeigt der Kasten „0 min“ | Untere Grenze entfernen, wenn der geplante Umstieg passte; statt „0 min“ nur „Umstieg nicht mehr zu schaffen“ |
| O16, teils alt | **Blatt „Ändern“:** Nur die Ankunft wird erst mit „Fertig“ gespeichert, Wischen nach unten verwirft sie ohne Frage (V`FlightDetailView.swift:191`). Nach „Neuer Abflug“ steht im Ankunftsfeld noch die alte Zeit, also womöglich vor dem Abflug (`:201`). Nimmt man „Neuer Abflug“ zurück, bleibt ein angepasstes Boarding hinter dem Abflug und fehlt auf dem Start | Ankunft auch in `onDisappear` sichern; beim Einschalten `arrived = flight.arrival`; Ankunft vor dem Abflug nicht annehmen; Boarding nach dem Abflug im Blatt anmerken |
| O17, alt | **`PrivacyInfo.xcprivacy`:** Es fehlt der Grund für Datei-Zeitstempel (Kern `ResultCache.swift:62`, auch in dieser App enthalten). Apple kann das beim Hochladen bemängeln | `NSPrivacyAccessedAPICategoryFileTimestamp`, Grund `C617.1` ergänzen |
| O18, alt | **„Alle Daten löschen“** lässt nur Zähler stehen: `flug.seeded`, `flug.samplesCleaned`, `core.positiveMoments`, `core.reviewAskedVersion`. Keine persönlichen Angaben | Mitlöschen oder in den Text aufnehmen |

## Fluggastrechte nachgerechnet
Abflug EU, Norwegen, Island, Schweiz mit jeder Airline: gilt. Ankunft dort: nach Airline (siehe O12). Großbritannien: Abflug dort mit britischer Airline kein EU-Betrag, sondern Hinweis; mit EU-Airline in die EU gilt die Verordnung. 179 Minuten nichts, 180 der Betrag; über 3.500 km 180 bis 239 Minuten 300 €, ab 240 Minuten 600 €, innerhalb der EU 400 € ohne Kürzung. Annullierung (14 Tage; 7 bis 13; unter 7), Ersatzflug mit 2, 3, 4 h, Unwetter und Nichtbeförderung stimmen.

## Sonst ohne Befund
- „Neuer Abflug“ über Mitternacht und zwischen zwei Zeitzonen: richtig, weil Datum und Ortszeit des Abflugs gelten und um dieselbe Dauer verschoben wird. Zurücknehmen stellt Abflug und Ankunft her. Alte Daten: keine Felder geändert.
- Nichts verloren gegangen. 301 Texte in 8 Sprachen, Platzhalter gleich. Größte Schrift, kleines iPhone, „Bewegung reduzieren“, Tippflächen: im Quelltext und auf den Fotos in Ordnung.
- Bezahlseite ehrlich: Preis, Test nur beim Jahr, Tag der ersten Abbuchung, Erinnerung, Kündigung. Datenschutz stimmt: Die App schickt nichts, das Kamerabild bleibt am iPhone.

## Tests und Lauf
Lauf 51496270622 selbst gelesen: grün im ersten Anlauf, 72 Tests, 0 Fehler. App-Ordner und `Packages` von `3a5e639dd` und `3a36a665e` haben dieselbe Git-Kennung. 61 → 72, kein Name verschwunden, auch gegen Runde 4 (48) nicht; `testRunwayProgress` ist zurück. `testUnknownArrivalIsNotCalledOnTime` prüft dieselben Werte an der neuen Regel, nicht schwächer. Echte Regeln; O12 bis O16 prüft keiner. Kern-Tests „skipped“, Kern unverändert.

**Nur am iPhone:** Bordkarte scannen, Übergang zur großen Bahn und Abheben, VoiceOver, Erinnerungen, Kauf, Blatt „Ändern“ in größter Schrift.
**Braucht den Inhaber:** Kontaktangaben auf den Webseiten; Test nur beim Jahresabo einrichten; Fristen, Schreiben und neues EU-Recht rechtlich prüfen lassen; Ja zum Einreichen.

## Design Runde 7
Noten: leicht/modern 9 · menschlich statt KI 9 · eigenständig 9 · Klarheit 8 · Handwerk 8

Gesamteindruck: sehr ruhig und eigen. Eine Uhrzeit, eine Startbahn, ein grüner Akzent. Der Normalfall ist stark, der Ernstfall (Verspätung, Umstieg geplatzt) ist noch zu leise.

## Muss bleiben
- Große Uhrzeit mit grünem Doppelpunkt und darüber, was als Nächstes ansteht (2-fluege-45-minuten).
- Die Startbahn als Markenzeichen: am Reisetag breites Band mit Flugzeug, vorher feine Linie; dieselbe Form in Rechte (3-h-Schwelle) und Logbuch (Erdumrundung).
- Bordkarte mit Abriss und Kerben (2b-detail, 3-neu, 7-bezahlseite), Dunkelfassung, kleines Gerät, Bezahlseite.

## Aufgaben nach Wirkung
**Startbahn-D1 (Markenzeichen im Ernstfall)** · 2-verspaetet
- Stört: „Umstieg kaum zu schaffen“ ist der wichtigste Satz des Tages, sieht aber ruhiger aus als der gute Fall. Der Balken ist durchgehend grau (wie leer), und wie viel fehlt, muss man selbst rechnen (50 statt 65 min).
- Lösung: Zeile 15 pt: „15 min zu kurz“ halbfett in #B3261E (dunkel #FF8A80), dahinter normal „für 65 min Mindestumstieg“. Der Balken wird zur zu kurzen Bahn: Gesamtbreite = 65 min; die ersten 50 min grau #C3CBD9, 6 pt hoch; dort senkrechter Strich 2 x 18 pt in #14213A (Abflug); die letzten 15 min gestrichelt in #B3261E. „10:05“ und die Flugzeile bleiben rechtsbündig darunter. Keine rote Fläche, kein Warnsymbol. Der gute Fall bleibt unverändert.
- Abnahme: Auf 2-verspaetet stehen fehlende Minuten in Rot, und der rote gestrichelte Rest liegt sichtbar hinter dem Strich.

**Startbahn-D2** · 2d-aendern
- Stört: grauer Standard-Grund mit weißen Kästen, grauen Zeit-Kapseln und Erklärtext in Grau. Direkt daneben zeigt 3c-strecke dieselbe Aufgabe im eigenen, feinen Zeilenstil: wirkt wie eine andere App.
- Lösung: Aufbau von 3c-strecke übernehmen: Grund wie dort (#F8FAFE), keine Kästen, Haarlinien, Zeilen 54 pt, Text 17 pt, Seitenrand 18 pt. Titel „OS 111“ links 28 pt, Datum darunter 15 pt. „Neuer Abflug“ mit Schalter, darunter eine Zeile „Neue Zeit“ mit Datum und Uhrzeit rechts, ohne graue Kapseln. Hinweis auf zwei Zeilen kürzen: „Ankunft, Losfahren und Boarding rücken mit. Die Verspätung zählt für Ihre Rechte.“ „Fertig“ bleibt oben rechts.
- Abnahme: 2d-aendern und 3c-strecke nebeneinander zeigen gleichen Grund, gleiche Zeilen und gleichen Titel.

**Startbahn-D3** · 4c-kein-anspruch, 4d-ausserhalb-eu, 4e-ankunft-fehlt
- Stört: Strecke und Ergebnis stehen als zwei gleich große, gleich fette Überschriften übereinander; in 4d sind das drei Titelzeilen am Stück. Das Ergebnis geht unter, in 4b-fall löst die große Zahl das gut.
- Lösung: Strecke auf 17 pt halbfett, Flugzeile 14 pt grau darunter, 24 pt Abstand, dann Ergebnis bzw. Frage allein in 28 pt. In 4d die Zeile „Strecke 3.974 km > 3.500 km“ weglassen, sie ist ohne EU-Bezug bedeutungslos.
- Abnahme: je Bild nur eine große Zeile, und zwar das Ergebnis oder die Frage.

**Startbahn-D4** · 9-detail-groesste-schrift
- Stört: Die Startbahn hat zwei Kreise ohne jede Beschriftung; Losfahren und Boarding fehlen dort. Dazu endet „OS 111 · 1 h 25 min ·“ mit losem Punkt.
- Lösung: unter der Bahn wie in 8-fluege-groesste-schrift Zeilen „Los 04:20“, „Boarding 06:10“; Flugangaben als „OS 111 · 1 h 25 min“ und „621 km · A320“ ohne Punkt am Zeilenende.
- Abnahme: Beide Kreise sind im Text darunter wiederzufinden, keine Zeile endet mit „·“.

Sonst nichts Nötiges: Freie Fläche unten auf Flüge und Willkommen ist Ruhe, kein Fehler. Weitere Zeichen oder Karten wären Schmuck.


# Startbahn (Avinota): Funktionsprüfung Runde 8
24.12. · `32f3eb2b2` gegen `3a36a665e` · Pfade ab `Apps/Startbahn/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokolle und Fotos gelesen, nichts bedient.

**Urteil: NICHT BESTANDEN, wegen zweier mittlerer Punkte (P1, P2).** O12 ist für die EU sauber gelöst, für Flüge nach Großbritannien aber noch derselbe Fehler. Und „65 min Mindestumstieg“ ist eine Annahme der App, wird aber wie eine Tatsache in Rot gezeigt. Beides steckt im Kern schon länger drin und wurde bisher übersehen.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| O12 Wer fliegt | EU behoben, Großbritannien offen (P1) | `Sources/Eu261.swift:151-161`, eine Stelle für alles; Rücksetzen `FlightDraft.swift:128`; Fotos 4f, 9-, 12-wer-flog |
| O13 Vorverlegung | behoben, Rest P6 | `Eu261.swift:289-300`; ohne Betrag. Regel in mehreren Zusammenfassungen bestätigt (Beck, LTO, Otto Schmidt); Volltext war auch für mich gesperrt. Laut ihnen steht bei Anspruch der volle Betrag zu; die App sagt nichts Falsches |
| O14 Geschätzte Ankunft | teilweise (P3) | Summe stimmt, V`RightsView.swift:24` |
| O15 Verpasster Umstieg | behoben | `FlightData.swift:78-84`; Foto 2-umstieg-geplatzt |
| O16 Blatt „Ändern“ | behoben, Reste P4, P5 | V`FlightDetailView.swift:234,442-462` |
| O17, O18 | behoben | `PrivacyInfo.xcprivacy:21-28`; `StartbahnApp.swift:42-51`, gegen alle Schlüssel im Kern verglichen. Zugestellte und geplante Flug-Mitteilungen gehen mit |

**O12 durchgespielt:** JFK–FRA, LH-Nummer, von United geflogen: kein Anspruch. UA-Nummer, von Lufthansa: 600 €. Unbekannte Airline selbst: fragt nach dem Sitz. Ziel Schweiz oder Norwegen: wird gefragt. Abflug EU, Schweiz, Norwegen: keine Frage. London–Wien: wird gefragt, danach EU-Betrag oder britischer Hinweis. Neue Nummer oder Strecke: Antwort wieder offen. Bordkarte: fragt trotzdem, harmlos. Umstieg: jeder Flug für sich (P7).

## Mittel
- **P1 (alt, Rest von O12): Flug nach Großbritannien unter fremder Nummer: „Voraussichtlich kein Anspruch“, obwohl die britische Regelung gilt.** New York–London mit AA-Nummer, geflogen von British Airways, oder mit DL-Nummer von Virgin Atlantic, 5 h später. `ukMayApply` liest nur die Flugnummer (`Eu261.swift:212-215`), `asksCarrier` fragt nur bei Ziel EU (`:144-147`), also `.none` (`:275`) mit „Die EU-Verordnung gilt für diesen Flug nicht“. Ohne Hinweis auf UK 261 gibt der Nutzer auf. Solche gemeinsamen Nummern sind dort üblich. Laut Suchauszug der Tabelle der britischen Behörde CAA gilt UK 261 bei Ankunft aus einem Drittland mit britischer Airline; das PDF selbst war gesperrt. `testBritishFlightsPointToUKRules` prüft den Fall nicht und hält für JFK–LHR mit UA-Nummer „kein Anspruch“ fest; das muss mit angepasst werden. · **Lösung:** Ziel GB bei Abflug außerhalb von EU und GB: ab 3 h, bei Annullierung oder Nichtbeförderung immer `.ukRules`, außer der Nutzer sagt, dass eine Airline von außerhalb Großbritanniens und der EU flog. Einfachste Fassung ohne neue Frage: immer den Hinweis zeigen, ergänzt um „wenn eine britische oder EU-Airline flog“. Tests: AA, DL und unbekanntes Kürzel nach LHR = Hinweis, 60 min = keiner.
- **P2 (alt, in dieser Runde verschärft): „15 min zu kurz für 65 min Mindestumstieg“ ist oft falsch.** Die 65 sind fest 45 Weg + 20 Gateschluss (`FlightData.swift:53-56,68`), für jeden Flughafen. Fluggesellschaften verkaufen kürzere Umstiege: München ab 30 min (Suchauszug der Lufthansa-Seite), Wien 25, Zürich 40 (Aviation Week, undatiert); Frankfurt inzwischen 60. Wer pünktlich mit gebuchten 45 min in München umsteigt, liest schon Tage vorher in Rot „20 min zu kurz“, VoiceOver sagt „kaum zu schaffen“ (V`Brand.swift:189,198`). Dass es eine Annahme ist, erfährt nur VoiceOver (`:164`). Vorher stand dort in Schwarz „Umstieg kaum zu schaffen“. · **Lösung:** überall „Richtwert 65 min“ statt „Mindestumstieg“, die Annahme (`conn.assume`) sichtbar unter die Linie. Rot nur, wenn eine Verspätung den geplanten Umstieg verkürzt hat oder der Anschluss weg ist; ein nach Plan kurzer Umstieg heißt neutral „knapp, die Airline kann kürzer planen“. Alle 8 Sprachen, Test mit planmäßig 45 min.

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| P3, Rest O14 | Neuer Abflug +100 min, New York–Frankfurt, noch nicht beantwortet, wer flog, oder Flug ab London: Liste sagt „kein Anspruch“, Knopf „Ankunft eintragen“ fehlt, obwohl alles geschätzt ist. `awaitsArrival` verlangt `.counts` (`Models.swift:180`) | Auch bei `.unclear` und möglicher britischer Regelung fragen |
| P4, neu | Schalter „Tatsächliche Ankunft bekannt“ an und wegwischen: Der vorgeschlagene Wert gilt als eingetragen, auch eine Schätzung ab 3 h, die dann zur Summe zählt. Das widerspricht dem eigenen Kommentar (V`FlightDetailView.swift:454,458`) | `touched` erst beim Ändern der Zeit setzen; Ausschalten weiter sofort sichern |
| P5, alt | Tag in „Strecke und Zeiten“ berichtigt: Eine schon eingetragene Ankunft bleibt am alten Tag (`FlightDraft.swift:123-144`). Einen Tag früher heißt 24 h Verspätung und Betrag | Ankunft um dieselbe Zeit mitverschieben |
| P6, neu | Vorverlegt: „Was ist passiert?“, Annulliert, Ersatzflug Ja führt zur selben Seite mit demselben Knopf (V`RightsView.swift:502`) | Knopf nur, solange nichts gewählt ist |
| P7, alt | Umstieg mit einer Buchung: Erster Flug 40 min spät, Anschluss weg, 6 h später am Ziel: Der erste Flug zeigt „kein Anspruch“. Der zweite fragt nach der Ankunft und rechnet dann | Bei verpasstem Umstieg: „Bei einer Buchung zählt die Ankunft am letzten Ziel“ |
| P8, alt | Sprache und Aussehen unter „Ich“: Tippfläche 40 statt 44 pt (V`IchBausteine.swift:134`) | 44 |

## Leere Fotos
Im Quelltext kein Weg, auf dem ein Nutzer das sieht. Die Menüleiste hängt an keinen Daten (V`RootView.swift:15-27`), fehlende Flüge gäben die Seite „Noch kein Flug“; das absichtliche Ausblenden greift nur mit Foto-Schaltern. Das Protokoll zeigt eine ruhende App ohne Absturz oder Hänger, auf stark ausgelasteten Intel-Macs (Bildschirmfotos dauern bis 10 s). Wahrscheinlich hat der Simulator das Fenster nicht gezeichnet. Sicherheit etwa 80 %, die Ursache ist nicht bewiesen. Am iPhone: 20-mal kalt starten.

## Sonst ohne Befund
- Summe und Liste (bis auf P3), Mitternacht, zwei Zeitzonen, Zurücknehmen, Erinnerungen, Gratisgrenze, alte Daten (Test mit echtem altem Speicher). Verlorene Funktionen: keine. Bei drei Flügen steht wie bisher nur der erste Umstieg da. Bahn maßstäblich; nur ein Rest unter 18 pt wird größer gezeichnet, damit er sichtbar bleibt.
- Bezahlseite unverändert und ehrlich. `STORE.md`, Datenschutzseite und `PrivacyInfo` passen zum Code; Widget oder Teilen-Erweiterung gibt es nicht. Größte Schrift, kleines iPhone, „Bewegung reduzieren“, 8 Sprachen (`check_strings.py`: OK): in Ordnung.

## Tests und Lauf
Lauf 51622781364 selbst gelesen: grün, 83 Tests, 0 Fehler. App-Ordner und `Packages` von `9c8ccb3cf` und `32f3eb2b2` haben dieselbe Git-Kennung. 72 → 83, kein Name verschwunden. Die vier angepassten Tests sind berechtigt und nicht schwächer: drei nennen jetzt, wer flog, der vierte erwartet das mitrückende Boarding. Die neuen prüfen echte Regeln; P1 bis P7 prüft keiner. Kern-Tests übersprungen, Kern unverändert.

**Nur am iPhone:** Kaltstart, Wischen und Zeitauswahl im Blatt „Ändern“ (Auswahl liegt unsichtbar über dem Text), VoiceOver, Bordkarte scannen, Mitteilungen, Kauf.
**Braucht den Inhaber:** Kontaktangaben auf den Webseiten; Abo einrichten; Rechte-Texte rechtlich prüfen lassen (Vorverlegung, Großbritannien, eine Buchung, neues EU-Recht); Ja zum Einreichen.

## Design Runde 8
Noten: leicht/modern **9** · menschlich statt KI **9** · eigenständig **9** · Klarheit **8** · Handwerk **8**
- Leicht 9: kühl-heller Grund, eine große Zeit, dünne Linien, ein Knopf (2-fluege, 4-rechte, 3-neu). Dunkel gleichwertig (10-verspaetet-dunkel).
- Menschlich 9: kaum Karten, kurze Sätze, keine Schmucksymbole; Bordkarte mit Abriss nur dort, wo es um Karten geht.
- Eigenständig 9: Die Startbahn trägt Reisetag, Verspätung und Logbuch. Keine andere App des Hauses sieht so aus.
- Klarheit 8: Beim geplatzten Umstieg bleibt der Nutzer ohne nächsten Schritt (2-umstieg-geplatzt); wo man eine Verspätung einträgt, zeigt der Start nicht (2-fluege).
- Handwerk 8: Umstiegsbalken setzt die Abflugzeit an die falsche Stelle (2-verspaetet); Zahlen reißen auseinander, „1 2 min“ (4c-kein-anspruch).
## Muss bleiben
Große Zeit mit grünem Doppelpunkt; Bahn, die am Reisetag über die volle Breite wächst; dieselbe Bahn als 3-Stunden-Schwelle (4-rechte, 4b-fall); „45 min Reserve nach 65 min Mindestumstieg“; Punktcode mit Scanlinie; Preis als Abriss (7-bezahlseite); Dunkel-Fassung; gestapelte Anordnung bei größter Schrift (9-detail, 9-rechte).
## Aufgaben nach Wirkung
**Startbahn-D1 · Geplatzter Umstieg braucht einen Ausweg** (2-umstieg-geplatzt)
Stört: Der schlimmste Moment der Reise ist eine rote Zeile von 16 pt; danach kommt nichts. Links steht 12:15, rechts 10:05, die Zeitachse läuft also rückwärts.
Lösung: Balken und beide Zeitspalten in diesem Fall weglassen. Unter „Umstieg Frankfurt“ in 22 pt halbfett, #B3201C (dunkel: heutiges Hellrot) „Anschluss weg“, darunter 16 pt #14213A „LH 400 fliegt 10:05, Sie landen 12:15“. 16 pt darunter Hauptknopf, volle Breite, 56 pt hoch, #2A7D12: „Was jetzt?“. Er öffnet ein Blatt mit drei Zeilen: Airline um Umbuchung bitten (Text kopieren), neuen Anschluss eintragen, Rechte prüfen. Keine Zusage zur Umbuchung, weil getrennte Buchungen anders zählen.
Abnahme: Kein Balken mit rückläufigen Zeiten; Rot und Knopf stehen ohne Scrollen auf dem Bild, auch auf dem kleinen Gerät.

**Startbahn-D2 · Verspätung direkt am Start eintragen** (2-fluege, 2-fluege-3-stunden, 2-verspaetet)
Stört: Die Angaben stammen vom Nutzer, doch am Start ist nichts als änderbar erkennbar. „Ändern“ steht erst in 2b-detail; auch der Folgeflug zeigt nicht, dass er antippbar ist.
Lösung: In der Zeile „OS 111 · 1 h 25 min“ rechtsbündig Textknopf „Neue Zeit“, 15 pt halbfett #2A7D12, Tippfläche 44 pt; öffnet 2d-aendern mit eingeschaltetem „Neuer Abflug“. Nur ab 24 h vor Abflug bis zum Abflug. Folgeflug „New York JFK → Wien“ erhält rechts den kleinen Pfeil aus 4-rechte (#56617A). Bei größter Schrift steht der Textknopf in eigener Zeile darunter.
Abnahme: 2-fluege zeigt genau einen grünen Textknopf unter „Sitz 14A“ und einen Pfeil am Folgeflug; sonst nichts Neues.

**Startbahn-D3 · Markenzeichen: die versetzte Schwelle** (2-verspaetet, 10-verspaetet-dunkel, 12-verspaetet-klein, 9-verspaetet-groesste-schrift)
Stört: Eine Stunde Verspätung sieht fast aus wie pünktlich (Vergleich 2-fluege-45-minuten); einziger Hinweis ist „geplant 06:50“ in 13 pt Grau.
Lösung: Auf echten Bahnen kündigen Pfeilwinkel eine versetzte Schwelle an. Bei Verspätung ersetzen drei Winkel „›››“ (14 pt hoch, Strich 2,5 pt, Abstand 8 pt, #14213A, dunkel #FFFFFF) die Striche direkt vor den grünen Balken; was das Flugzeug überrollt hat, verschwindet. Beschriftung rechts: „Abflug +1 h“ halbfett, darunter „07:50“; „geplant 06:50“ bleibt in der Flugzeile. Beim Speichern schieben sich die Balken einmal in 0,5 s nach rechts und die Winkel erscheinen; bei „Bewegung reduzieren“ sofort. Pünktlich: nie Winkel.
Abnahme: 2-verspaetet und 2-fluege-45-minuten sind nebeneinander in einer Sekunde unterscheidbar, ohne Rot und ohne weiteren Kasten.

**Startbahn-D4 · Umstiegsbalken maßstäblich beschriften** (2-verspaetet, 10-verspaetet-dunkel, 12-verspaetet-klein)
Stört: Der Balken stellt 65 min dar, der Strich bei 50 min ist der Abflug. „10:05“ steht aber am roten Ende; dort wäre es 10:20. So sieht es aus, als reiche der rote Teil bis zum Abflug.
Lösung: „10:05“ endet rechtsbündig am schwarzen Strich, darunter „LH 400 nach New York JFK“ ebenso; am roten Ende 13 pt #B3201C „10:20 nötig“. Passt es nicht nebeneinander, rutscht „10:20 nötig“ über das rote Ende. Der grüne Fall bleibt unverändert.
Abnahme: Unter dem schwarzen Strich steht 10:05, am roten Ende 10:20.

**Startbahn-D5 · Zahlen im Fließtext schließen** (4-rechte, 4c-kein-anspruch, 5-logbuch, 2-nur-ein-flug)
Stört: „1 2 min“, „TP 1 271“, „1 8:40“, „1 .458 km“: Die 1 steht frei. In 4c-kein-anspruch steht direkt darunter das richtig gesetzte „12 min“.
Lösung: Gleich breite Ziffern nur dort, wo Zeiten live laufen oder untereinander stehen (große Uhr, Eingabespalten). Alle übrigen Zeilen, Daten, Flugnummern, Kilometer und Fristen mit normal breiten Ziffern, Zeichenabstand 0.
Abnahme: „12 min“ über der Bahn und „Ankunft 12 min später“ zeigen dieselbe Lücke zwischen 1 und 2.
