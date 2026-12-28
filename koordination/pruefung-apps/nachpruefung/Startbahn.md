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


# Startbahn (Avinota) – Funktionsprüfung Runde 9, 25.12.
`aa8acdbb0` gegen `32f3eb2b2` · Pfade ab `Apps/Startbahn/`, V = `Sources/Views/`. Nur Quelltext, Tests, Protokolle, Fotos und Rechtsquellen gelesen, nichts bedient. Q1–Q3 sind am Code durchgespielt, nicht ausgeführt.

**Urteil: NICHT BESTANDEN, wegen dreier mittlerer Punkte (Q1–Q3).** P1–P8 sind im Kern behoben, keine alte Funktion fehlt, Tests grün. Alle drei Punkte betreffen den verpassten Anschluss: Gerade dort führt die neue Oberfläche den Nutzer zu falschen Angaben.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| P1 Großbritannien | behoben | `Sources/Eu261.swift:214`, Bedingung steht im Text; Foto 58 |
| P2 Richtwert | behoben, auch für VoiceOver | `Sources/FlightData.swift:90-94`; Foto 15. Schon 5 min Verspätung machen einen knapp geplanten Umstieg rot: wie vorgeschlagen |
| P3 Geschätzte Ankunft | behoben, Nebenwirkung Q5 | `Sources/Models.swift:190-195` |
| P4 Schalter „Angekommen“ | behoben | Wischen übernimmt nichts, „Fertig“ gilt als Bestätigung des sichtbaren Werts (V`FlightDetailView.swift:247-252,422-439`): vertretbar |
| P5 Tag berichtigt | im Normalfall behoben, Rest Q4 | Dass eine reine Uhrzeit-Korrektur die Ankunft nicht verschiebt, ist richtig. Das Maß „Kalendertag“ ist es nicht ganz |
| P6, P7, P8 | behoben | `Sources/RightsCase.swift:87,96-97`; V`Bausteine.swift:516`. P7 hat eine Folge: Q3 |

## Mittel
- **Q1 (neu): „Neuen Anschluss eintragen“ löscht die Grundlage des Anspruchs und übernimmt altes Gate und Boarding.** V`Umstieg.swift:305,327-328` öffnet den verpassten Flug und überschreibt ihn (`Sources/FlightDraft.swift:172-199`). Ablauf: OS 111 gut 2 h zu spät, LH 400 (10:05) weg, neuer Flug um 17:00, eine Buchung, rund 7 h später in New York. Danach passt der Umstieg wieder, also entfällt bei OS 111 der Hinweis (`FlightData.swift:127-133`), und der neue Flug ist „pünktlich“: **beide Fälle zeigen „Voraussichtlich kein Anspruch“, obwohl bis zu 600 € möglich sind.** Zudem stehen Gate „Z 50“, Sitz und Boarding-Uhrzeit von LH 400 schon im Formular (`FlightDraft.swift:65-82`) und erscheinen ungeändert auf Start und Erinnerung. Hatte LH 400 einen neuen Abflug, bleibt der stehen (`:190`): Der neue Flug gilt dann als Stunden früher und „Anschluss weg“ bleibt. · **Lösung:** neuen Flug zusätzlich anlegen, nur Strecke und Tag vorbelegen. Den alten als „verpasst“ behalten: nicht auf dem Start, nicht im Logbuch, aber unter „Rechte“ mit seiner geplanten Ankunft. Text „Ersetzt …“ anpassen. Test mit Umbuchung und Ankunft 7 h später.
- **Q2 (alt, für „Anschluss weg“ nur halb gelöst): Nach der Landung behauptet der Start, man sitze im verpassten Flug.** Der verspätete Zubringer führt nur, solange er nicht gelandet ist (`Sources/Startseite.swift:23-25`). OS 111 landet laut Schätzung 12:15, LH 400 ging 10:05: Ab 12:15 steht da „Ankunft in …“, „Nach New York · laut Plan unterwegs“ (`:93`). „Anschluss weg“, „Nächste Schritte“ und „Ankunft eintragen“ sind genau dann verschwunden, wenn man am Schalter steht; auch der Zubringer fehlt in der Liste (`feeder` verlangt einen Abflug nach jetzt, `:54`). `testStartHasOneSubject` prüft nur bis 10:30. · **Lösung:** Ist der Zubringer gelandet und der Umstieg `.gone`, bleibt er bis zur geplanten Ankunft des Anschlusses das Thema: „Anschluss weg“, nächste Schritte, Ankunft eintragen. Den Anschluss nie „unterwegs“ nennen. Test um 12:20.
- **Q3 (Rechnung alt, der Weg dorthin neu): Bei einer Buchung rechnet der letzte Flug nur seine eigene Strecke.** Der neue Knopf „… öffnen“ (Foto 59) führt zum Anschluss und verspricht, dort zähle die Ankunft. (a) Wien–Istanbul–Bangkok: Istanbul–Bangkok zeigt „Die EU-Verordnung gilt für diesen Flug nicht“ (`Eu261.swift:155-157`), obwohl sie bei einer Buchung ab Wien gilt (EuGH C-537/17). (b) New York–Frankfurt–Wien mit Lufthansa: 250 € statt 600 €, weil nur 620 km zählen; maßgeblich ist erster Abflug bis letztes Ziel, 6.800 km (EuGH C-559/16). **Das Schreiben fordert dann 250 €.** Kein Hinweis auf der Seite. · **Lösung:** Hat der Flug laut Plan einen Zubringer, fragen „Beide Flüge in einer Buchung?“. Bei Ja mit dem ersten Abflugort rechnen (Geltung und Entfernung) und beide Flüge im Schreiben nennen. Kleinste Fassung: statt „gilt nicht“ oder Betrag der Satz „In einer Buchung ab Wien kann mehr zustehen“, und im Schreiben kein zu kleiner Betrag. Tests für (a) und (b).

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| Q4 Rest P5 | Abflug 23:50 auf 00:10 des Folgetags berichtigt: Die Ankunft springt einen ganzen Tag, rund 24 h Verspätung samt Betrag (`FlightDraft.swift:158-168`). Umgekehrt bleibt ein „Neuer Abflug“ am alten Tag, wenn der Reisetag um eins nach hinten rückt: „23 h früher“ (`:190`, alt) | Beide um gerundete ganze 24-h-Schritte zwischen altem und neuem geplantem Abflug verschieben |
| Q5 neu | Kommender Flug JFK–FRA, 4 h später: Zeile fragt „Welche Airline fliegt?“, öffnet aber „Wann kamen Sie an?“ (V`FlightDetailView.swift:169`, `RightsCase.swift:53`). „Fertig“ speichert dann eine Ankunft in der Zukunft als echt | Vor der Ankunft nicht nach ihr fragen, sondern nach der Airline |
| Q6 alt | Vorlauf bei Annullierung nicht angegeben: „Annulliert, 0 Tage vorher ✓“ und ein Betrag (`Eu261.swift:311-313`). Ab 14 Tagen stünde nichts zu | Ohne Angabe fragen, wie beim Ersatzflug |
| Q7 alt | Zeile „Voraussichtlich 250 € Entschädigung“ auch bei offenem Grund (V`FlightDetailView.swift:174`); der Fall selbst sagt „Der Grund ist noch offen“ | „je nach Grund“ dazu |
| Q8 neu | Umbuchungstext mit Buchungscode geht in die allgemeine Zwischenablage (V`Umstieg.swift:335`), also auch auf andere eigene Apple-Geräte; das Datenblatt sagt „Verlässt das iPhone: Nichts“ | Dieselben Regeln wie beim Schreiben (`LetterView.pasteOptions`) |
| Q9 neu | Wechselt man mit offenem Schreiben zum Browser, macht iOS ein Vorschaubild; Name und IBAN können darauf stehen | Lücken abdecken, sobald die App nicht aktiv ist |
| Q10 neu | Neuer Knopf „Ersatzflug eintragen“ plus Antwort „Ersatzflug: Ja“: Logbuch zählt beide Flüge (`Models.swift:143`) | Annullierten nicht zählen, wenn der Ersatz eingetragen ist |
| Q11 | Englisch „Landed as planned“, „under way as planned“ klingt nach pünktlich | „Scheduled to have landed“ |

## Sonst geprüft
- **Funktionen:** eigene Liste aus dem alten Code (Knöpfe, Menüs, Schalter, Blätter, Verweise aller 14 Ansichten): alle im neuen Code verdrahtet. Entfallen nur der leere Fragebogen und die ungenutzte Marke „von Hand“. Drei Behauptungen des Bauers tragen nicht: „bis er gelandet ist“ reicht nicht (Q2), „Neuer Anschluss“ ist nicht folgenlos (Q1), „Betrag immer mit Bedingung“ gilt nur im Fall (Q7).
- **Alte Daten:** nur ein neues freiwilliges Feld (`replyBy`), Test mit echtem altem Speicher grün.
- **Name und IBAN:** kein Feld, kein Protokoll, keine Übertragung; Zwischenablage 10 Minuten und nur dieses iPhone. Einziger Rest Q9. Texte in App, `STORE.md` und Datenschutzseite stimmen dazu.
- **Antwortdatum:** nur nach kopiertem Schreiben, 14 Tage wie im Text. Schreiben in 8 Sprachen gleich aufgebaut.
- **EU 261 je Einzelflug:** 250/400/600 €, 3 h, Hälfte bei 3 bis unter 4 h, Kürzung und Wegfall beim Ersatzflug, Nicht-EU-Airline: richtig. Nirgends eine feste Zusage.
- **Bahn** maßstäblich; Zeitzonen, Mitternacht, Datumsgrenze, Sommerzeit, mehrere Flüge am Tag: außer Q1, Q2, Q4 ohne Befund. Geplante, geschätzte und eingetragene Zeiten sind auf den gelesenen Seiten getrennt benannt.

## Tests und Lauf
Lauf 51727792788 selbst gelesen: grün, 101 Tests, 0 Fehler; App-Ordner (`63f4fefd8`) und `Packages` (`c7631cc2e`) gleich in Prüfstand, Programmstand und Fotostand. Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: OK. 83 → 101: 21 neue Namen, 3 entfallen (`testRunwayCountsTheHours`, `testRunwayProgress`, `testWideRunwayKeepsStopsAndThresholdFree`): berechtigt, ersetzt durch strengere Maßstab-Tests; Halte sind jetzt Randstriche, die das Flugzeug nicht verdeckt. `testBritishFlightsPointToUKRules`: berechtigt und schärfer. Q1 bis Q7 prüft kein Test.

**Nur am iPhone:** Kaltstart, Wischen, Kamera, Kauf, Mitteilungen, VoiceOver, ob die Eingabe nach geschlossener Bezahlseite wieder aufgeht. **Braucht den Inhaber:** Kontaktangaben, Abo, Rechte-Texte rechtlich prüfen lassen, Ja zum Einreichen.
Quellen zu Q3 (Zusammenfassungen): [C-537/17, Otto Schmidt](https://www.otto-schmidt.de/news/wirtschaftsrecht/ausgleichsanspruch-wegen-grosser-verspatung-eines-fluges-bei-zwischenlandung-ausserhalb-der-eu-und-wechsel-des-fluggerates-2018-06-04.html), [C-559/16, Curia](https://curia.europa.eu/jcms/upload/docs/application/pdf/2017-09/cp170092de.pdf)

## Design Runde 9 (Mittel 9/9/9/8/8, einstimmig)

### Prüfer 1
Gesehen: Blatt und 28 Einzelbilder (Begrüßung, Flugtag, Umstieg, Annullierung, Eintragen, Scan, Rechte, Schreiben, Logbuch, Bezahlseite, Ich, dunkel, klein, größte Schrift, Polnisch).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Leicht 9: kühler heller Grund, dünne große Uhrzeit, Linien statt Karten, ein Hauptknopf.
- Menschlich 9: Bordkarte mit Kerbe, Rollfeld mit Schwelle, kurze Sätze; keine Symbolkästchen.
- Eigenständig 9: Die Startbahn mit rollendem Flugzeug hat keine andere App des Hauses.
- Klarheit 8: Bei zu kurzem Umstieg ist die wichtigste Handlung nur ein Textlink (10). Bei geplatztem Anschluss steht die Ursache klein in der Unterzeile (12).
- Handwerk 8: Bezahlseite sagt Verlängerung und Kündigung doppelt (63), auf kleinem iPhone angeschnittene Zeile (p25). Striche ohne Beschriftung bei größter Schrift (p47), leeres Logbuch zu gut zwei Dritteln leer (62).

Farben: Tinte #14213A, Grün #2A7D12, Rot #B3201B, Grau #C2CAD9 (vom Bild geschätzt; vorhandene Farbwerte der App verwenden).

#### Aufgaben nach Wirkung

**Startbahn-D1 · 10-verspaetet-umstieg-zu-kurz.** Stört: „Nächste Schritte ansehen“ ist ein grüner Textlink unter fünf kleinen Zeilen; bei 12 ist dieselbe Handlung ein Knopf.
Lösung: Vollen Hauptknopf wie in 12 setzen (gleiche Höhe und Breite, #2A7D12, Schrift weiß), 16 pt unter „Nach der Landung direkt zu Gate Z 50.“. Diesen Satz direkt unter „15 min zu wenig“ ziehen. Die Zeile „Richtwert: 45 min Weg + 20 min Gateschluss“ wandert ins Blatt „Nächste Schritte“. **Abnahme:** Genau ein gefüllter Knopf, ohne Rollen sichtbar, keine Richtwert-Erklärung mehr auf 10.

**Startbahn-D2 · 12-umstieg-geplatzt, p17, p03.** Stört: Titel „Boarding in 5 min“ klingt nach Alltag; „Anschluss weg“ steht nur mit etwa 15 pt daneben. Man weiß nicht, ob man einsteigen soll.
Lösung: Titel bleibt. Unterzeile nur noch „Heute, 4 h verspätet“. Abschnitt „Umstieg Frankfurt“ direkt unter die Startbahn-Beschriftung, 24 pt Abstand; „VIE → FRA / Sitz / Verspätung ändern“ darunter hinter den Knopf. Unter die rote Zeile ein Satz, 15 pt #14213A: „Vor dem Einsteigen die Airline nach Umbuchung fragen.“ **Abnahme:** Reihenfolge Startbahn, rote Zeile, Satz, Knopf, dann Flugdaten; „Anschluss weg“ steht nicht zusätzlich oben.

**Startbahn-D3 (Markenzeichen) · 16-im-flug, 18-gelandet-am-ziel.** Stört: Am Flugtag trägt die randlose Startbahn die App; nach dem Abheben schrumpft sie zu einem gewöhnlichen Fortschrittsbalken. Der schönste Moment fehlt.
Lösung: Ein durchgehendes Band für die ganze Reise, gleiche Höhe (64 pt) und Lage wie in 07. Im Flug: Randlinien entfallen, links die grüne Startschwelle, rechts die Zielschwelle (je 28 pt breit, #2A7D12), dazwischen ein flacher Bogen, 3 pt, geflogen #14213A, offen #C2CAD9 gestrichelt, Scheitel 24 pt; Flugzeug 36 pt liegt in Flugrichtung geneigt auf dem Bogen. Gelandet: Randlinien kehren zurück, Flugzeug steht hinter der Zielschwelle auf durchgezogener Linie. Beim Wechsel einmalig 0,8 s Abheben bzw. Aufsetzen; bei „Bewegung reduzieren“ nur überblenden. **Abnahme:** 16 zeigt Bogen und geneigtes Flugzeug zwischen zwei Schwellen, 18 die Landebahn; Uhrzeit und Text darunter unverändert.

**Startbahn-D4 · 63-bezahlseite, p25-klein-bezahlseite.** Stört: Automatische Verlängerung und 24-Stunden-Frist stehen zweimal, die erste Abbuchung ebenfalls zweimal; auf dem kleinen iPhone ragt eine halbe Zeile unter die Knopfleiste.
Lösung: Kurzen Absatz „Verlängert sich automatisch. Kündbar bis …“ über den Links streichen, nur den vollständigen Absatz behalten und vor die Links setzen. Auf dem kleinen iPhone Vergleichszeilen von etwa 54 auf 44 pt, „Erinnerungen“ statt „Erinnerungen vor Abflug“, damit keine Zeile angeschnitten ist. **Abnahme:** „Verlängert sich automatisch“ erscheint einmal; über der Knopfleiste auf p25 endet der Inhalt mit einer ganzen Zeile.

**Startbahn-D5 · 62-logbuch-leer.** Stört: Null, Strich, zwei Zeilen, dann rund 470 pt leer und keine Handlung.
Lösung: Unter dem Satz 24 pt Abstand, Hauptknopf „Vergangenen Flug eintragen“ in gleicher Form wie überall; öffnet das Eintragen mit gestrigem Datum. Darüber keine weitere Zeichnung. **Abnahme:** Ein grüner Knopf in der oberen Bildhälfte, sonst unverändert.

**Startbahn-D6 · p47-groesste-schrift-geplatzt.** Stört: Auf der Startbahn stehen zwei Striche ohne Namen, die Zeiten folgen erst weit unten; „Abflug 10:50“ ist am unteren Rand angeschnitten.
Lösung: Bei den größten Schriftstufen die Striche weglassen und direkt unter das Band eine einzige Zeile mit dem nächsten Schritt setzen: „Abflug 10:50“, volle Breite. Übrige Zeiten nach dem Umstieg untereinander. **Abnahme:** Kein unbeschrifteter Strich, „Abflug 10:50“ steht vollständig direkt unter der Startbahn.

### Prüfer 2
Gesehen: Blatt, Vergleichsblätter start-1/start-2, 29 Einzelbilder aus allen Bereichen (hell, dunkel, klein, größte Schrift).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht/modern 9:** kühl-heller Grund, eine große Uhrzeit, feine Linien, kaum Karten.
- **Menschlich 9:** knappe, konkrete Sätze („LH 400 fliegt, bevor Sie landen“), keine Symbolkästchen.
- **Eigenständig 9:** Die Startbahn mit Flugzeug, Schwelle und Pfeilen bei Verspätung ist im Haus einmalig und zieht sich bis zur 3-Stunden-Grenze der Rechte.
- **Klarheit 8:** Ein knapper Umstieg sieht grün aus wie ein sicherer (14). Bei „zu kurz“ ist der wichtigste Schritt nur ein Textlink unter fünf Zeilen Kleintext (10).
- **Handwerk 8:** Die Bezahlseite sagt Verlängerung und Kündigung doppelt (63, p58). Das leere Logbuch ist zu gut der Hälfte tote Fläche ohne Knopf (62).

#### Aufgaben nach Wirkung

**Startbahn-D1 · 10-verspaetet-umstieg-zu-kurz**
Stört: Der Umstieg ist in Gefahr, doch die Hilfe ist ein grüner Textlink; bei „Anschluss weg“ (p17) ist sie ein voller Knopf. Darüber stehen drei Uhrzeiten, die Richtwert-Rechnung und ein Hinweis.
Lösung: Reihenfolge Titel, rote Zeile „15 min zu wenig“, Balken, Zeiten, „Nach der Landung direkt zu Gate Z 50.“ (17 pt, #14213A), dann voller Knopf „Nächste Schritte ansehen“ (56 pt hoch, #2B7D12, Text weiß). Die Zeile „Richtwert: 45 min Weg + 20 min Gateschluss.“ entfällt hier und steht im Blatt der nächsten Schritte.
Abnahme: genau ein voller Knopf, ohne Rollen über der Menüleiste; zwischen Zeiten und Knopf nur ein Satz.

**Startbahn-D2 · 14-umstieg-knapp (ebenso 15)**
Stört: 10 Minuten Reserve erscheinen im selben Grün wie 45 Minuten; „Knapp“ geht in Schwarz unter.
Lösung: nur im Zustand knapp Reserve-Stück des Balkens, „Knapp: 10 min Reserve“ und „Umstieg knapp“ in der Kopfzeile in #A85A00 (dunkel: #FFB454). Der graue Teil bleibt. In 15 (laut Plan knapp) „Knapp geplant“ und den gestrichelten Teil ebenso färben. Sicher bleibt Grün, zu kurz bleibt Rot.
Abnahme: 06, 14 und 10 nebeneinander sind ohne Lesen als sicher, knapp und zu kurz unterscheidbar.

**Startbahn-D3 · 63-bezahlseite, p58-klein-bezahlseite-gerollt**
Stört: „Verlängert sich automatisch“ und die 24-Stunden-Frist stehen zweimal, die erste Abbuchung ebenfalls (Fließtext und unter dem Knopf).
Lösung: den Absatz unter den Links („7 Tage gratis. Erste Abbuchung …“) streichen. Es bleiben: ein Satz „Verlängert sich automatisch. Kündbar bis 24 Stunden vor Ablauf.“ (13 pt), die drei Links, unter dem Knopf „Erste Abbuchung 1. Jan. 2027: 19,99 € pro Jahr“.
Abnahme: jede Angabe genau einmal; auf dem großen iPhone endet der Inhalt mit den Links.

**Startbahn-D4 · 16-im-flug (Markenzeichen)**
Stört: Am Boden ist die Startbahn ein starkes Bild, in der Luft bleibt nur ein dünner Strich wie in jeder Flug-App. Gerade der längste Moment verliert das Markenzeichen.
Lösung: „Von Bahn zu Bahn“: randlose Fläche, 88 pt hoch. Links unten 48 pt Startbahn, rechts unten 48 pt Landebahn, je zwei Linien #C3CADB mit fünf Schwellenstrichen (Ziel #2B7D12, Start #C3CADB). Dazwischen ein flacher Bogen, 3 pt: geflogen #14213A durchgezogen, Rest gestrichelt; Flugzeug 32 pt auf dem Bogen, in Flugrichtung geneigt. Nach der Landung (18) steht es auf der Zielbahn. VIE/FRA mit Zeiten bleiben darunter.
Abnahme: 08, 16 und 18 lesen sich als eine Folge: Bahn, Bogen, Bahn. Kein Text kommt dazu, der Umstieg bleibt ohne Rollen sichtbar.

**Startbahn-D5 · 62-logbuch-leer**
Stört: Zwei Zeilen Erklärung, dann über die Hälfte leer, kein nächster Schritt. Frühere Flüge nachzutragen kommt einem nicht in den Sinn.
Lösung: 24 pt unter dem Satz voller Knopf „Früheren Flug eintragen“ (56 pt, #2B7D12); er öffnet „Flug eintragen“ mit der Tageswahl auf „Datum“.
Abnahme: genau ein voller Knopf in der oberen Bildhälfte.

**Startbahn-D6 · 06, 08, 16 (Startseite bei sicherem Umstieg)**
Stört: „Richtwert: 45 min Weg + 20 min Gateschluss.“ steht als dritte graue Kleinzeile dauerhaft da, obwohl alles gut ist und der Richtwert schon über dem Balken steht.
Lösung: Zeile entfernen; „Richtwert 65 min“ gepunktet unterstreichen und antippbar machen (Trefffläche 44 pt), die Rechnung öffnet als kleines Blatt.
Abnahme: unter dem Balken nur Ankunft und Anschluss, danach 24 pt Luft bis zur Trennlinie.

### Prüfer 3
Gesehen: Blatt, beide Vergleichsblätter und 39 Einzelbilder (Begrüßung, Flugtag, Umstieg, Flug, Eintragen, Rechte, Schreiben, Logbuch, Bezahlseite, Ich, dunkel, klein, größte Schrift, Polnisch).

| Note | Wert | Begründung |
|---|---|---|
| leicht/modern | 9 | Kühl-heller Grund, große dünne Uhrzeit, Linien statt Karten, eine Akzentfarbe. |
| menschlich statt KI | 9 | Bahn, Schwellenstreifen, Bordkarten-Abriss und Kreuze bei Annullierung sind aus dem Thema gedacht. |
| eigenständig | 9 | Keine andere App des Hauses sieht so aus; die Bahn trägt Flugtag, Rechte und Logbuch. |
| Klarheit | 8 | Mangel: `10-verspaetet-umstieg-zu-kurz`: Im wichtigsten Notfall steht der Richtwert dreimal da, der Ausweg nur als Textzeile. |
| Handwerk | 8 | Mängel: `63-bezahlseite` nennt Verlängerung und Kündigung zweimal, Abbuchung zweimal; `p46-groesste-schrift-verspaetet` zeigt zwei Striche ohne Beschriftung. |

#### Aufgaben nach Wirkung

**Startbahn-D1 · `10-verspaetet-umstieg-zu-kurz`** – Stört: „Richtwert 65 min“, rote „10:20 Richtwert“ und „Richtwert: 45 min Weg + 20 min Gateschluss“ konkurrieren; „Nächste Schritte ansehen“ ist nur grüner Text, bei `12-umstieg-geplatzt` dagegen der Hauptknopf.
Lösung: Reihenfolge Titelzeile → „15 min zu wenig“ (Outfit-Titelschrift wie in Bild 12, 22 pt, #B3261E) → Balken mit 09:15 und 10:05 → „Nach der Landung direkt zu Gate Z 50.“ (17 pt, #14213A) → Hauptknopf „Nächste Schritte ansehen“ (volle Breite, 56 pt hoch, #2A7D12, Schrift weiß). Beschriftung „10:20 Richtwert“ und graue Rechenzeile hier weglassen; die Rechnung steht als erste Zeile im Blatt „Nächste Schritte“.
Abnahme: Das Wort „Richtwert“ kommt höchstens einmal vor; ein gefüllter Knopf steht ohne Rollen über der Menüleiste, auch auf dem kleinen Gerät (`p16`).

**Startbahn-D2 · Markenzeichen · `06`, `10`, `14`, `16`** – Stört: Der Umstieg ist ein gewöhnlicher Fortschrittsbalken, direkt unter der einmaligen Bahn.
Lösung: „Die zweite Bahn“: Umstieg als schmale Bahn in derselben Sprache. Höhe 28 pt, zwei Randlinien 1 pt #C5CDDD, links Flugzeug 18 pt #14213A bei der Ankunft, rechts Schwelle aus 5 Streifen (20 × 2,5 pt) beim Anschlussabflug. Benötigter Weg = durchgezogene Linie 3 pt #14213A, Reserve = Linie 3 pt #2A7D12. Reicht es nicht, steht die Schwelle vor dem Ende des Wegs und der fehlende Teil läuft dahinter als gestrichelte Linie #B3261E weiter. Keine weitere Beschriftung; der 8-pt-Balken entfällt.
Abnahme: Ohne Text erkennbar: in `06` endet der Weg vor der Schwelle, in `10` ragt er rot darüber hinaus.

**Startbahn-D3 · `63-bezahlseite`, `p58-klein-bezahlseite-gerollt`** – Stört: Unter der Tabelle stehen zwei fast gleiche Absätze zur Verlängerung, die Abbuchung steht nochmals unter dem Knopf.
Lösung: Oberen Absatz („Verlängert sich automatisch. Kündbar bis …“) streichen. Unter der Tabelle nur ein Absatz, 13 pt, #55607A: „Verlängert sich automatisch. Kündbar bis 24 Stunden vor Ablauf.“, darunter die drei Links. „7 Tage gratis, danach 19,99 € pro Jahr. Erste Abbuchung 1. Jan. 2027.“ steht nur unter dem Knopf.
Abnahme: Jede Aussage genau einmal; auf dem großen Gerät endet der Inhalt mit mindestens 24 pt Luft über der Knopfleiste.

**Startbahn-D4 · `p46-groesste-schrift-verspaetet`** – Stört: Bei größter Schrift fehlen die Namen unter der Bahn, die Striche bedeuten nichts; „Verspätung ändern“ klebt an der Menüleiste.
Lösung: Direkt unter der Bahn eine Liste mit drei Zeilen, links Name, rechts Zeit: „Los 05:20“, „Boarding 07:10“ (fett), „Abflug 07:50“. Die beiden Striche in dieser Schriftgröße ausblenden. Inhalt am Ende mit 24 pt Abstand zur Menüleiste.
Abnahme: Keine unbeschrifteten Striche; alle drei Zeiten sind lesbar.

**Startbahn-D5 · `13-umstieg-geplatzt-schritte`** – Stört: Drei gleich leise Zeilen mit kleinen grünen Wörtern rechts; im Stress ist nicht klar, was zuerst kommt.
Lösung: „Um Umbuchung bitten“ als ersten Schritt hervorheben: Titel 20 pt, ein Satz „Fragen Sie zuerst die Airline.“, darunter Hauptknopf „Text kopieren“ (volle Breite, 52 pt, #2A7D12). Die beiden anderen als normale Zeilen mit 56 pt Höhe und Pfeil rechts, ganze Zeile tippbar. Hinweis zu gemeinsam/getrennt gebucht in die graue Fußzeile ziehen.
Abnahme: Genau ein gefüllter Knopf im Blatt, darunter zwei Zeilen ohne grüne Einzelwörter.


# Startbahn (Avinota) – Funktionsprüfung Runde 10, 26.12.
`20c0c7685` gegen `aa8acdbb0` · Pfade ab `Apps/Startbahn/`, S = `Sources/`, V = `Sources/Views/`. Quelltext, Tests, Protokolle, drei Fotos gelesen, nichts bedient. R1–R5 mit eigenem Nachbau gerechnet (`arbeit/Startbahn/reise.py`), nicht in der App ausgeführt.

**Urteil: NICHT BESTANDEN, wegen vier mittlerer Punkte (R1–R4).** Q1–Q11 sind in den gemeldeten Abläufen behoben, keine alte Funktion fehlt, Tests grün. Die neue Regel „ganze Reise“ rechnet den Grundfall richtig, fasst aber auch Hin- und Rückreise zusammen und lässt dann echte Fälle verschwinden.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| Q1 neuer Anschluss | behoben | eigener Flug, alter bleibt „verpasst“ (S`Startseite.swift:134-140`, S`Reise.swift:56-68`). Rest R7 |
| Q2 nach der Landung | behoben, wenn der Anschluss sicher weg ist | S`Startseite.swift:19`; Foto 72. Rest R6 |
| Q3 eine Buchung | Rechnung richtig: Wien–Istanbul–Bangkok gilt, New York–Frankfurt–Wien 600 €, Verspätung am letzten Ziel | S`Reise.swift:192-240`. Welche Flüge zusammengehören, stimmt nicht immer: R1–R3, R5 |
| Q4 Mitternacht | 23:50 → 00:10 behoben, dafür neuer Fehler R4 | S`FlightDraft.swift:170-175` |
| Q5, Q6, Q7 | behoben | V`FlightDetailView.swift:440-442`, S`Eu261.swift:362`, V`FlightDetailView.swift:175` |
| Q8, Q10, Q11 | behoben | V`LetterView.swift:167-171`, S`Reise.swift:90-97`; Q11 durch Test |
| Q9 Vorschaubild | im Code behoben, Wirkung nur am iPhone zu sehen | V`LetterView.swift:56-57,107-109` |

## Mittel
- **R1 (neu): Hin- und Rückreise unter 24 Stunden gelten als Anschluss; ein Fall verschwindet, wird verneint oder zählt doppelt.** `trip` verkettet alles unter 24 h und bricht nur ab, wenn genau der nächste Flug an einen schon besuchten Ort führt (S`Reise.swift:103-127`). Je nach geöffnetem Flug entsteht so eine andere Kette. Die Liste streicht außerdem alles, was denselben letzten Flug hat (V`RightsView.swift:20-24`).
  - (a) Morgens Wien–Hamburg 4 h zu spät, abends Hamburg–München–Wien pünktlich: Hamburg–München steht als eigener Flug in der Liste und verdrängt den verspäteten. **Der Fall (250 €) fehlt unter „Rechte“, dort kann „Gerade nichts offen“ stehen.** Öffnet man den Flug selbst, kommt die Buchungsfrage; ein ehrliches „Ja“ (Hin- und Rückflug, gleicher Code) ergibt „Voraussichtlich kein Anspruch“. Vorher standen richtig 250 € da.
  - (b) Wien–München–Hamburg, zweiter Flug 4 h zu spät, abends direkt zurück: zwei Fälle, einer „kein Anspruch“ bis Wien, einer 250 €.
  - (c) Wien–Frankfurt–Berlin–Wien, mittlerer Flug annulliert, kein Ersatz: derselbe Flug in zwei Fällen, Summe **500 statt 250 €** und zwei Schreiben.
  - Hin- und Rückflug sind auch bei gemeinsamer Buchung zwei Flüge (EuGH C-173/07). · **Lösung:** Jeder Flug gehört zu genau einer Kette, einmal für alle Flüge gebildet. Kommt die Folge zum Ausgangsort zurück oder liegt ein Aufenthalt dazwischen, nach dem Aufenthalt fragen statt zu raten: „Nur umgestiegen oder dort geblieben?“, die Antwort trennt die Kette. In der Liste nach dem Satz der Flüge entdoppeln, nie nach dem letzten allein. Tests (a)–(c).
- **R2 (neu): „Gefordert“ geht verloren, dieselbe Störung lässt sich noch einmal fordern.** Die Reise liest den Vermerk nur am letzten Flug (S`Reise.swift:285-286`). OS 111 4 h zu spät und schon gefordert (auch aus einer älteren Fassung), LH 400 deshalb verpasst: Statt „Gefordert am …“ steht jetzt die Buchungsfrage, auch das Antwortdatum fehlt. Nach „Ja“: „600 € fordern“, volle Summe, neues Schreiben, kein Hinweis auf die erste Forderung. Umgekehrt ebenso: als Reise gefordert, dann auf „getrennt“ gestellt, und OS 111 ist wieder offen. · **Lösung:** Vermerk an allen Flügen der Reise setzen, lesen und löschen. Ist schon ein Teil gefordert, das sagen („Für OS 111 am … gefordert“) und nicht zur Summe zählen. Test mit altem Vermerk und Wechsel der Antwort.
- **R3 (neu): Ein früh annullierter Zubringer löscht den Anspruch der ganzen Reise.** Der erste annullierte Flug bestimmt immer das Ergebnis (S`Reise.swift:196-199`). OS 111 wird 20 Tage vorher annulliert, der Ersatz OS 109 ist eingetragen und pünktlich, dann kommt LH 400 aus eigenem Grund 5 h zu spät: „Voraussichtlich kein Anspruch“, auch wenn man LH 400 öffnet. Für LH 400 allein wären es bis zu 600 €. · **Lösung:** Ist ein Ersatz eingetragen und lag die Mitteilung 14 Tage oder mehr zurück, tritt der Ersatz in die Kette, und die Verspätung wird normal geprüft. Test dafür.
- **R4 (neu, Rückschritt durch die von uns vorgeschlagene Rundung): Uhrzeit um 12 Stunden berichtigt, Ankunft springt einen Tag.** 07:00 statt 19:00 eingetragen, Ankunft 21:20 schon erfasst: Bei der Berichtigung auf 19:00 am selben Tag rundet 0,5 auf 1 (S`FlightDraft.swift:171`). Ergebnis rund 25 h Verspätung und 250 €; richtig sind 55 min und nichts. Vorher stimmte das. · **Lösung:** Bleibt der Kalendertag gleich, nie verschieben; wechselt er, aber um weniger als 12 h, auch nicht; sonst um die gerundeten Tage. Test 07:00 → 19:00.

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| R5 neu | „Unklar, ob EU-Recht gilt“, wo mehr feststeht (S`Reise.swift:224-229`): (a) Manchester–London–New York berührt die EU nicht; der frühere Hinweis auf die britische Regelung entfällt. (b) Los Angeles–New York–Frankfurt bleibt immer unklar, auch wenn beide Flüge eine EU-Airline flog, denn der Inlandsflug zählt stets als „gilt nicht“. Das widerspricht der eigenen Beschreibung (`:135`) | (a) Ohne EU-Ort normal prüfen, dann erscheint UK 261. (b) Je Abflug außerhalb nur fragen, wer flog; alle EU-Airline: wie Q3 rechnen |
| R6 alt | Umstieg „zu kurz“ (1–64 min) und verpasst: Nach der Landung fehlen „Nächste Schritte“, und nach Abflug heißt es „laut Plan unterwegs“ (S`Startseite.swift:19,89`). Von Hand eingetragener Ersatz wird nicht erkannt, das Logbuch zählt beide. Die Rechte bleiben über „Ankunft eintragen“ prüfbar | „Anschluss verpasst?“ auch nach der Landung anbieten |
| R7 neu | Erst neuen Flug unter „Neu“ eingetragen, danach die Verspätung: Er wird nicht mehr verknüpft, „Anschluss weg“ bleibt (V`AddFlightView.swift:315` prüft nur beim Speichern) | Auch nach Änderung von Abflug oder Ankunft prüfen |
| R8 neu | Schreiben ohne Code: „Buchungscode: —.“ (S`RightsCase.swift:243`, Foto 77; vom Bauer selbst genannt). Tabelle: verpasster Flug steht als „scheduled“ da wie ein geflogener (S`FlightData.swift:183`) | Satz weglassen; Stand „missed“ schreiben |

## Sonst geprüft
- **Funktionen:** eigene Liste aus beiden Ständen (Knöpfe, Menüs, Blätter, Kennungen): keine Kennung entfallen, vier neu. „… öffnen“ beim verpassten Anschluss ist durch Buchungsfrage und Flugzeilen ersetzt, Tagezähler durch drei Stufen; alte Tageswerte werden richtig eingeordnet.
- **Alte Daten:** zwei neue freiwillige Felder, Test mit altem Speicher grün. Ausnahme in der Wirkung: R2.
- **Umkehrfälle ab Nicht-EU:** New York–Frankfurt–Wien fragt erst, wer in die EU flog; EU-Airline 600 €, andere „unklar“. Start und Ziel außerhalb mit EU-Umstieg: „unklar“; der EuGH verneint dort (C-451/20), die App ist also nur vorsichtig, nicht falsch.
- **Keine Zusage von Geld:** Betrag nur „voraussichtlich“ oder mit Bedingung; vor der Landung keiner in der Summe. Der neue Flug nach verpasstem Anschluss zählt nur einmal (Foto 75).
- **Bewegung:** Bogen und Bahn zeigen das Flugzeug auch ohne `onAppear` an der richtigen Stelle (V`Bahn.swift`, `at ?? goal`).

## Tests und Lauf
Lauf 51819387915 selbst gelesen: grün, 122 Tests, 0 Fehler. App-Ordner (`96b31a68b`) und `Packages` (`c7631cc2e`) gleich in Prüfstand `2809eac87`, Programmstand und Fotostand. Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: OK. 101 → 122: 22 neue Namen, einer ersetzt (`testMissedConnectionPointsToTheLastFlight`), berechtigt. Geänderte Erwartungen in `WirkungTests.swift` sind berechtigt, nicht abgeschwächt. `testBookingIsOnlyAskedWhenItMatters` prüft nur Hin- und Rückflug ohne Umstieg; R1–R7 deckt kein Test ab.

**Nur am iPhone:** Kamera, Kauf, Mitteilungen, App-Umschalter (Q9), VoiceOver, Bewegung. **Braucht den Inhaber:** Rechte-Texte rechtlich prüfen lassen (auch ganze Strecke bei Annullierung), Ja zum Einreichen.
Quellen (nur Zusammenfassungen gelesen): [C-173/07](https://dejure.org/dienste/vernetzung/rechtsprechung?Text=C-173%2F07), [C-451/20](https://www.otto-schmidt.de/news/zivil-und-zivilverfahrensrecht/verspatete-ankunft-am-endziel-bei-flugverbindung-zwischen-drittstaaten-mit-zwischenlandung-in-der-eu-2022-02-24.html); C-537/17 und C-559/16 wie in Runde 9.

## Design Runde 10 (Mittel 9/9/9/9/9)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

Geprüft: Blatt + 27 Einzelbilder (hell, dunkel, klein, größte Schrift).
Eindruck: Die Startbahn, auf der das Flugzeug zum Abflug rollt, im Flug zum Bogen wird und bei Ausfall gekreuzt ist, trägt die ganze App. Uhrzeit, Gate und nächster Schritt stehen auf einen Blick da. Kein Mangel, der einen normalen Nutzer stört; die Punkte unten trennen von der 10.

#### Aufgaben nach Wirkung
**Startbahn-D1 – Gate bleibt bei größter Schrift oben** (p46-groesste-schrift-verspaetet, p47-groesste-schrift-geplatzt, p48-groesste-schrift-umstieg-gerollt)
- Stört: Fünf Minuten vor dem Boarding steht das Gate erst nach langem Rollen, unter dem Umstieg; der vergangene Punkt „Los 05:20“ hat dafür Platz.
- Lösung: „Gate F 27“ 34 pt direkt unter die große Uhrzeit, vor die Bahn. Vergangene Zeiten in der Liste weglassen (in p47 schon so). „Terminal 3“ bleibt unten.
- Abnahme: In p46 und p47 ist „Gate F 27“ ohne Rollen sichtbar.

**Startbahn-D2 – Markenzeichen: Die Bahn zeigt den Umstieg** (06, 14-umstieg-knapp, 12-umstieg-geplatzt)
- Stört: Der Umstieg ist ein gewöhnlicher Fortschrittsbalken; bei „Anschluss weg“ verschwindet das Bild ganz.
- Lösung: Balken durch eine kleine Rollbahn ersetzen: zwei Linien 1 pt #C3CAD8, Höhe 24 pt; links Flugzeug (Ankunft), rechts Schwelle aus vier Strichen (Abflug des Anschlusses). Strecke bis zum Richtwert gestrichelt, Reserve als durchgezogene Linie 4 pt (#2A7D12 reicht, #A85400 knapp). Bei „Anschluss weg“ steht das Flugzeug rechts hinter der Schwelle, Schwelle #B3211B.
- Abnahme: In 06, 14 und 12 ist derselbe Baustein in drei Zuständen zu sehen, ohne Text unterscheidbar.

**Startbahn-D3 – Schritte nach geplatztem Umstieg kürzen** (13-umstieg-geplatzt-schritte)
- Stört: Vier Zeilen kleiner Hinweistext in Grau, gerade wenn man in Eile ist; darin steckt die entscheidende Frage der Buchung.
- Lösung: Den Absatz ersetzen durch zwei Zeilen 17 pt: „Gemeinsam gebucht“ → „Airline hilft“ und „Getrennt gebucht“ → „oft selbst neu buchen“, Trennlinie 1 pt #DDE2EC. „Avinota kennt Ihre Buchung nicht.“ bleibt als eine Zeile 13 pt.
- Abnahme: Kein Absatz mit mehr als einer grauen Zeile am Ende des Blatts.

**Startbahn-D4 – Eintragen auf Wichtiges beschränken** (34-strecke-und-zeiten)
- Stört: Zehn gleich aussehende Zeilen in Grau; Pflicht und Freiwilliges unterscheiden sich kaum.
- Lösung: Von/Nach nebeneinander wie auf der Bordkarte in 21-flug: Kürzel 17 pt, Uhrzeit 34 pt, Ort 13 pt, jeweils antippbar. „Flugzeit“ als Zeile zwischen beiden (13 pt). Darunter nur Sitz; „Reisetag, freiwillig“ mit vier Feldern im Raster 2 × 2.
- Abnahme: Alle Felder passen ohne Rollen über den Knopf „Speichern“.

**Startbahn-D5 – Willkommen: Leerraum ordnen** (01-begruessung)
- Stört: Zwischen Satz und Beispiel klafft eine Lücke von etwa 160 pt, darunter noch eine; die Bahn schwebt.
- Lösung: „Beispiel“ und Uhrzeit 72 pt unter den Text rücken, Bahn auf 96 pt Höhe vergrößern, darunter zwei Zeilen aus dem echten Startbild: „Umstieg Frankfurt 1 h 50 min“ und „45 min Reserve“.
- Abnahme: Oberer Abstand höchstens 80 pt; Umstieg ist im Bild sichtbar.

### Prüfer 2
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 9 · Handwerk 8

Begründung
- Leicht, menschlich, eigenständig: Die Startbahn mit rollendem Flugzeug, Schwelle und Flugbogen (06-heute-los-in-30-min, 16-im-flug) ist ein starkes, aus dem Thema gewonnenes Bild. Drei Kreuze für die gesperrte Bahn (19-annulliert) sind klug.
- Klarheit: „Los in 30 min“, große Uhrzeit und Gate sagen alles; bei Störung führt genau ein Hauptknopf weiter (12-umstieg-geplatzt).
- Handwerk 8: In p54-groesste-schrift-fall klebt „Als gefordert markieren“ oben am grünen Knopf und unten an der Trennlinie; man trifft leicht den falschen Knopf.

Aufgaben nach Wirkung
**Startbahn-D1** · p54-groesste-schrift-fall, 41-fall-annulliert
- Stört: Zweitknopf ohne Luft zwischen Hauptknopf und Linie.
- Lösung: 16 pt unter dem Hauptknopf, 20 pt bis zur Linie, Tippfläche mindestens 48 pt hoch. Bei Großschrift „Schon gefordert“ statt „Als gefordert markieren“, damit es einzeilig bleibt.
- Abnahme: Über und unter dem Zweitknopf ist deutlich Hintergrund zu sehen, der Text steht in einer Zeile.

**Startbahn-D2** · 38-rechte, 76-ganze-reise-liste
- Stört: „250 € fordern“ klingt sicher, der Grund ist aber noch offen; die Einschränkung steht klein unter dem Knopf.
- Lösung: Ist der Grund offen, heißt der Knopf „Grund klären“, sonst „250 € fordern“. Den Satz „je nach Grund, pro Person“ (15 pt, #4A5270) direkt unter die große Summe setzen, unter dem Knopf fällt er weg.
- Abnahme: Bei „Grund noch offen“ steht kein Betrag im Knopf, unter 500 € steht die Bedingung.

**Startbahn-D3** · 06 bis 08, 16-im-flug (Markenzeichen)
- Stört: Alle Phasen des Reisetags sehen fast gleich aus; dass es ernst wird, merkt man nur am Text.
- Lösung: Die Bahn wächst mit der Nähe zum Abflug: Los 64 pt hoch, Boarding 84 pt, Abflug 104 pt, Flugzeug 38, 48 und 58 pt. Beim Abflug hebt das Flugzeug 12 pt von der Mittellinie ab, ein kurzer Schatten (#C9CEDC, 26 × 3 pt) bleibt auf der Bahn. Beim Phasenwechsel rollt es einmal vor.
- Abnahme: Nebeneinander sind 06, 07 und 08 ohne Lesen an Höhe und Flugzeug zu unterscheiden.

**Startbahn-D4** · 01-begruessung
- Stört: Zwischen Text und Uhr sowie zwischen Bahn und Knopf liegen zwei etwa gleich große Leerflächen; das Bild schwebt.
- Lösung: Uhr auf 112 pt vergrößern, Bahn 88 pt hoch, die Gruppe 50 pt nach oben. „Beispiel“ rechts neben die Uhr auf deren Grundlinie.
- Abnahme: Uhr und Bahn sind das klar größte Element, über der Uhr bleiben höchstens 110 pt frei.

**Startbahn-D5** · 34-strecke-und-zeiten
- Stört: Neun gleich aussehende Zeilen; Abflug und Ankunft verschwinden zwischen Sitz und Terminal.
- Lösung: Oben die Bordkarten-Form aus 21-flug als Eingabe: links VIE und 06:50, rechts FRA und 08:15, je 34 pt und antippbar, Flugzeit klein dazwischen. Darunter Sitz und die freiwilligen Zeilen wie bisher.
- Abnahme: Strecke und beide Zeiten stehen in einer Karte, darunter höchstens fünf Zeilen.

### Prüfer 3
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 |

Gesehen: Blatt und 26 Einzelbilder (hell, dunkel, klein, größte Schrift, Französisch, lange Namen).
Stark: Die Startbahn mit Flugzeug zeigt Tag, Flug, Landung, Annullierung und die 3-Stunden-Schwelle mit derselben Zeichnung. Je Bildschirm eine große Zahl und höchstens ein gefüllter Knopf.
Keine Note liegt unter 9. Die folgenden Punkte sind Feinschliff, kein Hindernis.

#### Aufgaben nach Wirkung
**Startbahn-D1 · p47-groesste-schrift-geplatzt**
- Stört: „Boarding in 5 min“, aber Terminal und Gate fehlen im sichtbaren Bereich. Das ist in diesem Moment die wichtigste Angabe.
- Lösung: Bei großen Schriftstufen direkt unter die Bahn als erste Zeile „Gate“ links, „F 27“ rechts, gleiche Schrift wie „Boarding 10:10“, fett, #14213A. Terminal in die Unterzeile oben („Heute ab Wien, Terminal 3“). Zeile „Los“ bleibt weg.
- Abnahme: „F 27“ steht auf p45, p46 und p47 ohne Rollen oberhalb des Umstiegs.

**Startbahn-D2 · 38-rechte**
- Stört: Oben „500 €“, im Knopf „250 € fordern“. Die Summe enthält einen Fall mit offenem Grund; man muss rechnen, warum die Zahlen abweichen.
- Lösung: Unterzeile „Aus 2 Fällen möglich, pro Person“ ersetzen durch „2 Fälle zu je 250 €, pro Person möglich“ (bei ungleichen Beträgen „250 € + 400 €, pro Person möglich“). Sonst nichts ändern.
- Abnahme: Die 250 € aus dem Knopf stehen schon in der Zeile über der großen Zahl.

**Startbahn-D3 · p54-groesste-schrift-fall**
- Stört: „Als gefordert markieren“ klebt am grünen Knopf und an der Trennlinie darunter; leicht falsch zu treffen.
- Lösung: 12 pt Abstand zwischen Knopf und Textknopf, 12 pt bis zur Linie, Trefferfläche mindestens 44 pt hoch.
- Abnahme: Über und unter dem Textknopf ist je mindestens eine halbe Zeile frei.

**Startbahn-D4 · 19-annulliert**
- Stört: „Anschluss gefährdet“ und „Nächste Schritte ansehen“ hängen als zwei bunte Zeilen in einer Zeile mit eigenem Pfeil: zwei Ziele in einem Feld.
- Lösung: Grüne Zeile streichen; Rot bleibt (#B3261E, 15 pt). Tippen auf die ganze Zeile öffnet die nächsten Schritte.
- Abnahme: Im Block „Weiter geplant“ steht kein grüner Text mehr.

**Startbahn-D5 · 18-gelandet-am-ziel (Markenzeichen weiterführen)**
- Lösung: Beim Eintragen der Ankunft rollt das Flugzeug auf derselben Bahn weiter zur 3-h-Schwelle: Bahn von „pünktlich“ bis „3 h“ wie in 38-rechte, das Flugzeug folgt dem gewählten Zeitwert, Schwelle #2A7F12, rechts daneben erscheint erst ab 3 h der Betrag in 34 pt. Ersetzt den bloßen Zeitwähler, kein zusätzlicher Kasten.
- Abnahme: Neues Bild „Ankunft eintragen“ zeigt Bahn, Schwelle, Flugzeug und Betrag zusammen über dem Zeitwähler.


# Startbahn – Funktionsprüfung Runde 11, 26.12. (zweite)
Avinota, `f890b1ec7` gegen `20c0c7685` · Pfade ab `Apps/Startbahn/`, S = `Sources/`, V = `Sources/Views/`. Quelltext, Tests, Protokoll, drei Fotos gelesen, nichts bedient. Swift läuft hier nicht: Die Regeln des Codes sind von mir nach Python übertragen (`arbeit/Startbahn/app.py`) und gegen meine eigene, vorher geschriebene Rechtsrechnung geprüft (`recht.py`, `zufall.py`, `gezielt.py`). Den Nachbau des Bauers habe ich nur am Ende nach „gemischt“ durchsucht.

**Urteil: NICHT BESTANDEN, wegen vier mittlerer Punkte (S1–S4).** R1–R8 sind in den gemeldeten Abläufen behoben, die neue Stelle rechnet eine Reise in EINER Buchung richtig. Die vier Punkte sind keine Rückschritte dieser Runde; sie fielen erst durch die zufälligen Reisen auf.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| R1 Hin/Rück | behoben; jeder Flug in genau einem Fall, auch in allen Zufallsreisen | S`Faelle.swift:22-43,134-162`, Foto 84 |
| R2 „Gefordert“ | behoben, Rest S6 | S`Faelle.swift:457-505`, Foto 86 |
| R3 früh annulliert | behoben | S`Faelle.swift:25,247` |
| R4 Berichtigung | 07:00 auf 19:00 behoben, Rest S3, S4 | S`FlightDraft.swift:170-199` |
| R5, R6, R8 | behoben, bei R5 Rest S7 | S`Faelle.swift:383-405`, S`Startseite.swift:50`, S`RightsCase.swift:278` |
| R7 spätere Verspätung | behoben, Rest S6 | S`Reise.swift:82`, V`FlightDetailView.swift:438` |

## Vergleich mit Zufallsreisen
Drei Läufe, 100.000 gewürfelte Reisen (1–4 Flüge, Hin/Rück am selben Tag, Umstieg, verpasst, annulliert, Ersatz, EU und außerhalb, Eingabe in wechselnder Reihenfolge); Abbrüche ohne Ersatz sind nicht ausgewertet.
- **Alles eine Buchung oder alles getrennt, neuer Flug über „Nächste Schritte“:** 51.727 von 51.982 gleich. 224 Abweichungen betreffen früh annullierte Zubringer; die drei nachgelesenen erklären sich aus meiner zu strengen Vorgabe. Die übrigen 31 sind echt (S2).
- **Gemischte Buchung:** 392 von 5.971 falsch, in beide Richtungen (S1). **Neuer Flug nicht eingetragen:** 684 von 17.361 zu viel, in den nachgelesenen Fällen S2.

## Mittel
- **S1 (alt, neu gefunden): Gemischte Buchungen lassen sich nicht angeben.** Bei drei Flügen fragt die App „Alle Flüge in einer Buchung?“; das ehrliche „Nein“ trennt alle (S`Faelle.swift:464`, V`RightsView.swift:252-260`). Lissabon–Berlin extra, Berlin–New York–Bangkok zusammen, letzter Flug 3 h 59 min zu spät: „kein Anspruch“ statt 300 €. Umgekehrt Madrid–Berlin–Wien zusammen, Wien–Lissabon extra, erster Flug 4 h zu spät, Anschluss pünktlich erreicht: 400 € statt nichts. Rechnen kann der Code das schon (`:172-179`), nur die Antwort fehlt. **Lösung:** Dritte Antwort „Teils“, dann je Umstieg „Eine Buchung mit dem Flug davor?“. Test mit beiden Beispielen; in der Tabelle des Bauers fehlt der Fall.
- **S2 (alt): Getrennt gebucht und Anschluss verpasst: Die App verspricht Geld für einen Flug, in dem man nicht saß.** OS 111 4 h zu spät, LH 400 weg, kein neuer Flug eingetragen, Antwort „getrennt gebucht“. LH 400 fragt dann „Wann kamen Sie an?“ (S`Models.swift:197-203` prüft nur `isMissed`). Wer die Ankunft mit dem anderen Flug nennt, bekommt „600 €“ und ein Schreiben dazu, Summe 850 statt 250 €. Dabei kennt die App den verlorenen Anschluss (`Plan.lost`). `testOldClaimSurvivesTheTrip` hält die 600 € sogar fest. Dasselbe, wenn ein sehr später Hinflug die Rückreise mit Umstieg platzen lässt: Sie zählt als zweiter Fall. **Lösung:** War der erste Flug eines Falls wegen eines Flugs davor weg, zuerst fragen: „Sind Sie mit LH 400 geflogen?“ Bei „Nein“ nichts, mit dem Satz `rights.missedAlone`. Test ändern.
- **S3 (alt, in Rest von R4): Tag des Flugs berichtigt, die richtige Ankunft wandert mit.** Flug am 24., versehentlich für den 23. eingetragen, Ankunft richtig mit „24., 10:30“. Die App zeigt 24 h Verspätung und Geld. Berichtigt man den Tag auf den 24., rückt die Ankunft auf den 25. (S`FlightDraft.swift:177,192-198`): **Es bleiben 24 h und 250–600 €**, richtig wäre nichts. `testCorrectionsNeverInventADelay` verlangt „kein Geld“ nur bei unter 60 min Verspätung nach altem Plan. **Lösung:** Passt die Ankunft unverschoben zum neuen Plan (über 3 h davor bis unter 12 h danach), bleibt sie stehen; nur sonst mitrücken. Test dafür.
- **S4 (alt): Ankunft und Tag im selben Blatt geändert.** Flug für den 25. statt 24. eingetragen. „Ankunft eintragen“, Uhrzeit ändern, dann „Strecke und Zeiten“ auf den 24., „Fertig“: Die noch nicht gesicherte Ankunft bleibt am 25. (V`FlightDetailView.swift:421-423,442-445`), also rund 24 h Verspätung und Geld. Das Datum steht im Feld, ein Hinweis fehlt. **Lösung:** Vor dem Übernehmen des neuen Plans `keepArrival()` aufrufen und danach `arrived` aus dem Flug lesen.

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| S5 | Eingetragene Ankunft wird ohne Hinweis gelöscht (S`FlightDraft.swift:217`). Neu fragen ist richtig, das Schweigen nicht: Der Schalter geht aus, der Betrag verschwindet | Satz im Blatt: „Die Ankunft passte nicht mehr zum Plan. Bitte neu eintragen.“ |
| S6 | Nicht umkehrbar: (a) LH 400 getrennt gefordert, dann „Eine Buchung: Ja“ und zurück auf „Nein“: OS 111 gilt auch als gefordert, 250 € fehlen in der Summe (S`Faelle.swift:458`). (b) Verspätung falsch getippt und berichtigt: Der Anschluss bleibt „verpasst“ und fehlt auf dem Start, bis man den neuen Flug löscht (S`Reise.swift:82-90`) | (a) Nur mitmarkieren, wenn als Reise gefordert wurde. (b) Selbst gesetzte Verknüpfung lösen, wenn der Umstieg wieder passt |
| S7 | London–Madrid allein mit Nicht-EU-Airline zeigt UK 261; Manchester–London–Madrid in einer Buchung nur „Unklar, ob EU-Recht gilt“ (S`Faelle.swift:401`) | Beginn in Großbritannien: denselben Hinweis zeigen |
| S8 | Grund je Flug: Zubringer 50 min zu spät (Technik), Anschluss erreicht und 5 h zu spät (Unwetter): „voraussichtlich 600 €“, weil ein knapper Umstieg als Ursache gilt (S`Faelle.swift:343`) | Nur ein wirklich verpasster Anschluss macht den Zubringer zur Ursache |
| S9 | Kreuze der gesperrten Bahn starten bei 0, das Flugzeug der Verspätungslinie am Anfang; beides stimmt erst nach `onAppear` (V`Bahn.swift:183-190,603-620`). Alt, kein Fehler gesehen | Endwert als Startwert, wie bei der Bahn |

## Bewusste Entscheidungen des Bauers
- **Test zu R3 geändert:** richtig, keine Abschwächung. Der Zubringer war 20 Tage vorher annulliert, LH 400 bleibt ein eigener Flug mit fehlender Ankunft.
- **Ankunft löschen und neu fragen:** richtig, der fehlende Hinweis ist ein kleiner Mangel (S5).
- **Zweite Zahlung für den Ersatzflug nicht genannt:** kleiner Mangel, aber kein falsches Versprechen. Nach meiner Kenntnis von C-832/18 ist sie möglich. Der Satz „gibt es den Betrag nur einmal“ (`rights.claimedPart`) ist dann zu bestimmt. Lösung: bei einem Ersatzflug ab 3 h eigener Verspätung „Eine zweite Zahlung kann möglich sein, bitte beraten lassen.“
- **Trennen ohne Frage ab 4 h am Ausgangsort, Frage ab 4 h Umstieg:** in Ordnung, in den Zufallsreisen kein falsches Ergebnis dadurch gesehen.

## Funktionen, Tests, Lauf
- Keine Kennung und kein Test entfallen; neu `perhapsMissed` und 15 Tests (122 → 137). Alte Daten: ein neues freiwilliges Feld (`stayed`). `testTripIsClaimedOnce`: nur anderer Aufruf.
- Lauf 51895543400 selbst gelesen: grün, 137 Tests, 0 Fehler. App-Ordner (`3c5c9cd9f`) und `Packages` (`c7631cc2e`) gleich in Prüfstand, Programmstand und Kopf. Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: OK.
- **Nur am iPhone:** Bedienung, VoiceOver, Kauf, Kamera, Mitteilungen. **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen (Urteile hier aus dem Gedächtnis), Ja zum Einreichen.

## Design Runde 11 (Mittel 9/9/9/8/8)

### Prüfer 1
Gesehen: Blatt und 41 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, Französisch).

| Maßstab | Note | Begründung |
|---|---|---|
| leicht/modern | 9 | Kühler heller Grund, eine große Uhrzeit, fast keine Kästen, ein Hauptknopf. |
| menschlich statt KI | 9 | Startbahn, Flugbogen und Abriss-Karte kommen aus dem Thema; knappe Sprache. |
| eigenständig | 9 | Randlose Startbahn mit Schwelle hat keine andere App des Hauses. |
| Klarheit | 8 | `25-aendern`, `34-strecke-und-zeiten`: änderbare Werte sehen wie reine Anzeige aus. `04`, `p26`: Zielort nur als Kürzel. |
| Handwerk | 8 | `p47`: Knopf klebt an Menüleiste und roter Zeile. `04`, `62`: untere Bildhälfte weitgehend leer. `01`: große Löcher über und unter dem Beispiel. |

#### Aufgaben nach Wirkung
- **Startbahn-D1 · Markenzeichen: das Jahr als Flugbögen** (`61-logbuch`, `62-logbuch-leer`)
- Stört: Das Logbuch zeigt nur Balken; der schöne Bogen aus `16-im-flug` fehlt, darunter bleibt Fläche leer. **Lösung:** Fortschrittslinie „Einmal um die Erde“ durch ein randloses Bild von 180 pt Höhe ersetzen. Unten eine Bahn (zwei Linien 1 pt #C5CBD8), links bei 20 pt die Schwelle in #2A7D12. Von dort je Flug ein Bogen, 2,5 pt, #14213A, Breite und Höhe nach Kilometern (längster Flug = volle Breite, 140 pt hoch). Neuester Flug mit Flugzeug am Ende, ältere mit 35 % Deckkraft. Ab 13 Flügen Linien 1,5 pt. Darunter eine Zeile 13 pt: „9 % einmal um die Erde“. Die Balken in den Flugzeilen entfallen. Leer: ein gestrichelter Bogen in #C5CBD8. Dunkel: Linien #FFFFFF, Schwelle #8FDF6B.
- Abnahme: `61` zeigt zwei verschieden große Bögen aus derselben Schwelle und keine Balken in der Liste; `62` zeigt den gestrichelten Bogen.
- **Startbahn-D2 · Änderbares erkennbar machen** (`25-aendern`, `34-strecke-und-zeiten`)
- Stört: Sitz, Gate, Terminal und Uhrzeiten stehen schwarz wie Anzeigen, „Losfahren“ ist grün. Leere Felder zeigen nur „–“. **Lösung:** Jeder antippbare Wert in #2A7D12, 17 pt; nur Anzeige (Geplanter Abflug in `25`, Flugzeit) in #55607A. Statt „–“ das Wort „Eintragen“ in #2A7D12. Beschriftungen links in #14213A statt Grau. Dunkel #8FDF6B.
- Abnahme: Kein „–“ mehr; alle änderbaren Werte grün, „Flugzeit 1 h 25 min“ grau.
- **Startbahn-D3 · Zielort ausschreiben** (`04`, `05` bis `09`, `14`, `16`, `18`, `p26`)
- Stört: „JFK → VIE“ und „PMI → DUS“ verlangen Kürzelwissen; der Zielort des Flugs steht in `04` nirgends als Wort. **Lösung:** Zeile wird „Wien → Frankfurt“, 22 pt, #14213A, mit Pfeil rechts. Kürzel in die Zeile darunter: „VIE–FRA · OS 111 · Sitz 14A · 1 h 25 min“, 15 pt, #55607A. „Verspätung eintragen“ rutscht als eigene Textzeile darunter, linksbündig, Tippfläche 44 pt. Lange Orte dürfen auf zwei Zeilen, nie kürzen. Anschluss ebenso: „LH 400 nach New York“.
- Abnahme: In `04` und `p26` ist das Ziel als Ortsname lesbar, nichts abgeschnitten.
- **Startbahn-D4 · Größte Schrift: Luft um den Hauptknopf** (`p47-groesste-schrift-geplatzt`)
- Stört: Roter Hinweis, Knopf und Menüleiste stoßen fast aneinander; der Knopf wirkt eingeklemmt. **Lösung:** Bei Bedienungshilfen-Größen „Heute ab Wien“ und „4 h verspätet“ zu einer Zeile „Heute, 4 h verspätet“ zusammenziehen (spart etwa 38 pt). Abstand roter Text zu Knopf 16 pt. Knopftext „Nächste Schritte“ einzeilig, Höhe 64 pt.
- Abnahme: Knopf einzeilig, mindestens 16 pt Luft darüber und 24 pt bis zur Menüleiste.
- **Startbahn-D5 · Begrüßung ohne Löcher** (`01-begruessung`, `p13-klein-begruessung`)
- Stört: Etwa 165 pt leer über und unter dem Beispiel; die große 06:10 hat keine Aussage, man muss sie sich über die kleinen Marken erklären. **Lösung:** Über der Zahl „Boarding in 5 min“, 22 pt halbfett, #14213A; „Beispiel“ in 13 pt daneben rechts. Zahl 112 pt statt etwa 96 pt, Bahn 80 pt statt 64 pt hoch. Block so setzen, dass der Abstand zum Untertitel 72 pt beträgt (klein 40 pt). Restraum nur unten.
- Abnahme: Aussage, Zahl und Bahn lesen sich als ein Block; oben höchstens 72 pt leer.
- **Startbahn-D6 · Einzelner Flug füllt den Start sinnvoll** (`04-fluege-in-6-tagen`)
- Stört: Eine leere Linie mit nur einer Marke und danach etwa 280 pt nichts. **Lösung:** Bei nur einem kommenden Flug die Abriss-Karte aus `21-flug` unter der Bahn zeigen: links Abflug, rechts Ankunft, unten Gate, Sitz, Terminal; leere Felder „Eintragen“ in #2A7D12. Dafür entfallen die Streckenzeile, die Detailzeile und „Sitz, Boarding und Losfahren ergänzen“. Bei zwei oder mehr Flügen bleibt alles wie heute.
- Abnahme: `04` zeigt genau eine weiße Karte (#FFFFFF, Rand 1 pt #DDE2EC, Radius 20 pt); freie Fläche darunter höchstens 180 pt.

### Prüfer 2
Angesehen: Blatt, 2 Vergleichsblätter, 57 Einzelbilder (klein, dunkel, größte Schrift, Französisch, alle Bereiche). Hexwerte nach Augenmaß; vorhandene App-Farben haben Vorrang.

| Leicht/modern | Menschlich statt KI | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Leicht 9: kühl-heller Grund, eine große Zahl, eine Bahn, ein Knopf. Hält auch dunkel und auf dem kleinen iPhone.
- Menschlich 9: Landebahn, Flugbogen, Abriss-Bordkarte und die drei Kreuze bei „annulliert“ (19) erzählen das Thema statt zu schmücken.
- Eigenständig 9: keine andere App des Hauses hat diese Bahn. Große dünne Zahl und Linienlisten kommen im Haus mehrfach vor.
- Klarheit 8: Verspätung melden heißt im Formular „Neuer Abflug“ und ist ein ausgeschalteter Schalter über acht weiteren Zeilen (25). „Ihre Rechte · Welche Airline fliegt?“ (04) erklärt nicht, was zu tun ist.
- Handwerk 8: leeres Fach zwischen zwei Linien (p76, p79), bei größter Schrift Preise kleiner als der Hinweistext (p55), Knopf klebt an der Menüleiste (p47), lose Angaben ohne Bezug (p48).

#### Aufgaben nach Wirkung (Maße in pt)
**Startbahn-D1 · 25-aendern, p50-groesste-schrift-aendern.** Stört: Wer eine Verspätung melden will, muss „Neuer Abflug“ deuten, einschalten und dann erst die Zeit setzen.
Lösung: Schalterzeile entfällt. Unter „Geplanter Abflug 06:50“ steht der Titel „Verspätung“ (17, halbfett) und eine Reihe mit vier gleich breiten Feldern: „+15 min“, „+30 min“, „+1 h“, „Uhrzeit“. Höhe 48, Abstand 8, Ecken 12, Rand 1 #DDE3EC, gewählt Rand 1,5 #2A7D12 und Fläche #EDF5E9. Tippen setzt die Zeit sofort, erneutes Tippen nimmt sie zurück; „Uhrzeit“ öffnet die Auswahl von Tag und Zeit. Darunter bleibt der Ergebnissatz aus Bild 26. Größte Schrift: vier Zeilen untereinander.
Abnahme: Kein Schalter „Neuer Abflug“; vier Felder ohne Rollen sichtbar; nach „+1 h“ steht „1 h später. Ankunft geschätzt 09:15“.

**Startbahn-D2 (Markenzeichen) · p01, p03 dunkel.** Kein Mangel, sondern Chance: Dunkel ist die Bahn bisher nur umgefärbt.
Lösung: Nachtbefeuerung. Nur dunkel und nur am Reisetag werden die zwei durchgehenden Randlinien zu Lichtpunkten: Durchmesser 3, Abstand 16, #FFFFFF vor dem Flugzeug, #3A4456 dahinter, die letzten 5 je Seite vor der Schwelle #FFC44D. Schwelle bleibt grün. Kein Leuchtschein, kein Verlauf. Beim Öffnen gehen die Punkte einmal von links nach rechts an (0,6 s), bei „Bewegung reduzieren“ sofort. Hell bleibt unverändert.
Abnahme: p01 zeigt oben und unten je eine Punktreihe statt Linien, vor dem Flugzeug hell, dahinter dunkel, am Ende gelb.

**Startbahn-D3 · p79-klein-aufenthalt, p76-groesste-schrift-aufenthalt.** Stört: Nach „Weiß nicht“ folgen zwei Linien mit leerem Streifen, wirkt wie eine fehlende Zeile; die Flugliste beginnt ohne Titel.
Lösung: Obere Linie beendet die Antworten. Danach 28 Abstand, Titel „Flüge dieser Reise“ (17, halbfett, #14213A), 10 Abstand, eine Linie, dann die Flüge.
Abnahme: Nirgends zwei Linien ohne Inhalt dazwischen; Titel steht über „OS 171 Wien → Hamburg“.
**Startbahn-D4 · p55-groesste-schrift-bezahlseite.** Stört: Bei größter Schrift sind Preis und „7 Tage gratis testen“ kleiner als der graue Hinweis darunter. Das Wichtigste ist am schlechtesten lesbar.
Lösung: Preis 34, „7 Tage gratis testen“ 26 in #2A7D12, Karten wachsen in der Höhe (innen 16). „Der Rechte-Prüfer bleibt immer gratis“ und der Mitteilungshinweis rücken unverkleinert unter die Vergleichsliste.
Abnahme: In p55 ist in den Karten keine Schrift kleiner als im Hinweistext; „Kommende Flüge“ folgt direkt auf die Karten.
**Startbahn-D5 · p47-groesste-schrift-geplatzt, p48-groesste-schrift-umstieg-gerollt.** Stört: Hauptknopf endet 3 über der Menüleiste und wirkt abgeklemmt; „geplant 06:50“ und „Terminal 3“ stehen lose zwischen Umstieg und Flug.
Lösung: Nur bei größter Schrift Knopftext „Nächste Schritte“ (einzeilig, Höhe 64). „Terminal 3“ und „geplant 06:50“ als letzte graue Zeilen unter „1 h 25 min“.
Abnahme: In p47 mindestens 16 Luft unter dem Knopf; in p48 folgt auf den Umstieg sofort „VIE → FRA“.
**Startbahn-D6 · 04-fluege-in-6-tagen.** Stört: „Ihre Rechte · Welche Airline fliegt?“ liest sich wie eine Frage ohne Antwortfeld. Lösung: Titel „Durchführende Airline“, rechts „Wählen“ in #2A7D12 statt Pfeil, darunter grau „Nötig, um Ihre Rechte zu prüfen“ (15). Nach der Wahl wieder „Ihre Rechte“ mit Ergebnis. Abnahme: In Bild 04 steht rechts „Wählen“, keine Zeile endet mit Fragezeichen.

### Prüfer 3
Geprüft: 57 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, Französisch, Polnisch): 45 in Nutzerreihenfolge, dann das Blatt und die beiden Vergleichsblätter, danach 12 weitere zur Kontrolle. Nur Standbilder, Bewegung nicht beurteilt.

| Kriterium | Note | Begründung |
|---|---|---|
| leicht/modern | 9 | Kühl-heller Grund, eine große Uhrzeit, feine Linien, fast keine Karten (06, 38, 61). |
| menschlich statt KI | 9 | Startbahn, Flugbogen, Bordkarte und drei Kreuze bei Annullierung (19) kommen alle aus dem Thema. |
| eigenständig | 9 | Die Startbahn trägt Start, Flug, Rechte und Logbuch; keine andere App des Hauses sieht so aus. |
| Klarheit | 9 | „Los in 30 min“, Uhrzeit und Gate sind sofort erfasst; auch der geplatzte Umstieg (12) ist eindeutig. Ausnahme ist ein seltener Fall (85, D2). |
| Handwerk | 8 | Größte Schrift: „geplant 06:50 / Terminal 3“ steht verwaist unter dem Umstieg (p48); Text und Knöpfe kleben aneinander (p47, p78). |

#### Aufgaben nach Wirkung
**Startbahn-D1 · p48-groesste-schrift-umstieg-gerollt (auch p47)**
Stört: Direkt nach „… direkt zu Gate Z 50.“ folgt „geplant 06:50 / Terminal 3“. Das liest sich wie das Terminal des Anschlusses, gehört aber zum ersten Flug.
Lösung: „Terminal 3“ als Zeile links/rechts direkt unter „Gate F 27“ in die Tabelle unter der Startbahn. „geplant 06:50“ unter „1 h 25 min“ im Block VIE → FRA, Farbe wie dort. Die lose Gruppe entfällt.
Abnahme: Zwischen Umstiegstext und „VIE → FRA“ steht nichts mehr; das Terminal steht beim Gate.

**Startbahn-D2 · 85-zum-teil-gefordert-frage**
Stört: Der Titel meldet „Für OS 111 am 25. Dez. gefordert“, die eigentliche Frage steckt im Fließtext darunter. Man sieht drei Antworten ohne erkennbare Frage.
Lösung: Titel wie in Bild 59: „Alle Flüge in einer Buchung?“. Darunter die Zeile „Für OS 111 gefordert · Antwort bis 8. Jan.“ in 15 pt halbfett, #14213A. Erklärung auf „Dann zählt die ganze Reise bis New York JFK, sonst jeder Flug für sich.“ kürzen.
Abnahme: Die Frage ist der Titel und steht einzeilig; Bild 85 und 59 haben denselben Aufbau.

**Startbahn-D3 · p78-groesste-schrift-zum-teil-gefordert, p47-groesste-schrift-geplatzt**
Stört: In p78 berühren sich „Antwort erbeten bis 8. Jan.“, „Schreiben ansehen“ und „Doch nicht gefordert“ fast. In p47 klebt der Hauptknopf an der roten Meldung und an der Menüleiste.
Lösung: 20 pt über der ersten Aktion, jede Textaktion mindestens 48 pt hoch, 16 pt zwischen Meldung und Hauptknopf. In p47 „4 h verspätet“ mit „Heute“ zu „Heute, 4 h verspätet“ in eine Zeile ziehen und „ab Wien“ weglassen; das gewinnt rund 38 pt.
Abnahme: Knopf in p47 mit mindestens 12 pt Luft oben und unten ganz sichtbar; in p78 drei klar getrennte Zeilen.

**Startbahn-D4 · 59-fall-eine-buchung-frage, 85**
Stört: Zwischen „Weiß nicht“ und dem ersten Flug liegen zwei Trennlinien mit leerem Streifen; das wirkt wie eine leere Zeile.
Lösung: Untere Linie der Antworten weglassen, 28 pt Abstand, dann „Flüge dieser Reise“ in 17 pt halbfett, #14213A, darunter eine Linie.
Abnahme: Keine zwei Linien ohne Inhalt dazwischen; Antworten und Flüge sind zwei benannte Gruppen.

**Startbahn-D5 · 61-logbuch (Markenzeichen, macht außergewöhnlich)**
Chance, kein Mangel: Die Flüge erscheinen als Balken, die wie Fortschritt aussehen. Der schöne Flugbogen aus Bild 16 und 18 fehlt gerade im Rückblick.
Lösung: „Jahresbild“ statt der Balken: eine Bodenlinie (1 pt, #C3CAD8) über die volle Breite, 120 pt hoch, darauf je Flug ein Bogen ab demselben Startpunkt links. Spannweite = Kilometer, längster Flug = volle Breite, Linie 2,5 pt #14213A, Höhe 30 % der Spannweite. Der neueste Flug ist grün (#2A7D11) und trägt das Flugzeug am Ende. Dafür entfallen die Balken und Flugzeuge in den Zeilen; „Einmal um die Erde“ bleibt als Textzeile. Ab 12 Flügen ältere Bögen in #C3CAD8.
Abnahme: Unter „3.763 km“ stehen zwei ineinanderliegende Bögen, der von Palma grün; die Zeilen darunter bestehen nur aus Text.


# Startbahn – Funktionsprüfung Runde 12, 26.12. (dritte)
Avinota, `0a562fc7e` (Kopf `936bd3151`) gegen `f890b1ec7` · Pfade ab `Apps/Startbahn/`, S = `Sources/`, V = `Sources/Views/`. Diesmal liefen die **echten** Regeldateien der App unter Linux (`Faelle`, `Reise`, `Eu261`, `RightsCase`, `FlightDraft`, `Models` und andere; nur SwiftData, Textausgabe und Flughafensuche angepasst), gegen meine eigene Rechtsrechnung, erweitert um Unwetter und „Nicht mitgenommen“. Dateien: `arbeit/Startbahn/`. Oberfläche nur gelesen, neun Fotos angesehen, nichts bedient.

**Urteil: NICHT BESTANDEN, wegen eines mittleren Punkts (T1).** S1 bis S9 sind behoben. Bei Verspätung und Annullierung hält die neue Grundregel in allen gewöhnlichen Fällen. „Nicht mitgenommen“ (überbucht) mit Umstieg bricht sie. Der Fehler steckt schon im alten Stand und fehlte auch in meinen früheren Reisen.

## Alte Punkte
| ID | Stand | Beleg |
|---|---|---|
| S1 gemischte Buchung | behoben: 60.000 gemischte Reisen, kein falscher Betrag außer T1 | S`Faelle.swift:193-206`, Fotos 89, 91 |
| S2 nicht mitgeflogen | behoben, erst die Frage, dann Geld | S`Faelle.swift:641-655`, Foto 92 |
| S3, S4 Tag und Ankunft | behoben: 200.000 berichtigte Flüge (davon 49.205 mit vorher unmöglicher Ankunft übersprungen), 0 falsch | S`FlightDraft.swift:192`, V`FlightDetailView.swift:488` |
| S5–S9 | behoben; Bahn, Kreuze und Verspätungslinie zeigen sofort den Endstand | V`FlightDetailView.swift:367`, S`Reise.swift:92`, S`Faelle.swift:540,575`, V`Bahn.swift:146,182` |

## Mittel
- **T1 (alt, neu gefunden): Erster Flug überbucht, Ersatzflug als Flug eingetragen: falscher Betrag, ohne dass nach der Buchung gefragt wird.** Wien–Frankfurt–New York in einer Buchung, OS 111 „Nicht mitgenommen“, Ersatz eine Stunde später, Anschluss erreicht, New York pünktlich. Die App fragt nur nach dem Ersatz und seiner Ankunft (die beim Ersatzflug schon steht) und nennt samt Schreiben **125 €, richtig sind 300 €**. Umgekehrt München–New York–Madrid: 600 statt 125 €. Istanbul–Chicago–Berlin: „kein Anspruch“ statt 200 €. Kommt der Ersatz zu spät für den Anschluss, heißt es „prüfen lassen“ statt 600 €. Von 1.745 solchen Reisen in einer Buchung (Ersatz eingetragen) waren 252 zu hoch, 82 zu niedrig, 409 „prüfen lassen“. Ohne eingetragenen Ersatzflug und bei einem einzelnen Flug stimmt alles; beim zweiten Flug stimmte der nachgerechnete Fall.
  **Ursache:** Nur ein annullierter Flug behält seinen Platz in der Reise und bekommt seinen Ersatz zugeordnet (S`Faelle.swift:106,114,230`, S`Reise.swift:28`). Beim nicht mitgenommenen rückt der Ersatz in die Reise, der alte steht allein. **Lösung:** An diesen vier Stellen „Nicht mitgenommen“ wie „annulliert“ behandeln (ohne die Frage nach dem Vorlauf). Tests mit 300, 600 und 125 €. In der Zufallstabelle des Bauers fehlt diese Störung.

## Klein
| ID | Befund und Beleg | Lösung |
|---|---|---|
| T2 (alt) | Logbuch: Ein nicht mitgenommener Flug zählt als geflogen, mit eingetragenem Ersatz also doppelt (Wien–Barcelona: 2 Flüge, 2.738 statt 1.369 km); auch bei „Ersatzflug: Nein“ (S`Models.swift:170`, S`Reise.swift:129`) | Wie annulliert behandeln |
| T3 | Drei Flüge in einer Buchung, erster wegen Unwetter zu spät, beide Anschlüsse weg, neue Flüge nicht eingetragen: „Der Grund ist noch offen, 600 €“, obwohl der Grund bei Flug 1 steht. Die App hält den letzten Flug für die Ursache (S`Faelle.swift:540-544`). Nur 68 von rund 16.000 Reisen mit Verspätung, Bedingung steht dabei | Riss die Kette einmal, gelten auch alle Flüge danach als verloren |
| T4 | Wegen Unwetter annulliert, der Ersatzflug selbst über 3 h zu spät, Anschluss weg, neuer Flug nicht eingetragen: „kein Anspruch“, ohne nach der Ankunft zu fragen (S`Faelle.swift:490,629,650`). Selten | Bei Ersatz ab 3 h Verspätung zuerst nach der Ankunft fragen |
| T5 | Nur die Ankunft mit dem Ersatz genannt, Ersatz selbst über 3 h zu spät: „kein Anspruch“ bei früher Umbuchung. Das kann die App nicht wissen, sagt es aber nicht | Dort ein Satz: „Kam der Ersatzflug selbst 3 h zu spät, tragen Sie ihn als eigenen Flug ein.“ |
| T6 (alt) | „Uhrzeit“ über Mitternacht: 23:50 geplant, 00:20 gewählt, Tag nicht mitgeändert: „23 h 30 min früher“, der Flug gilt als gelandet und als vorverlegt (V`FlightDetailView.swift:295,444`). Es steht sofort da, „+30 min“ rechnet richtig | Liegt die Zeit über 12 h vor dem Plan, den nächsten Tag nehmen |
| T7 (neu) | 45 min eingetragen, „Uhrzeit“ leuchtet. Wer es antippt, um die Zeit zu ändern, löscht die Verspätung (V`:287-291`) | „Uhrzeit“ nur beim ersten Mal öffnen, zum Löschen ein eigenes „Keine“ |

## Zu viele Fragen? Nein
Fragen bis zum Betrag, dazu „(+1)“ für eine verlangte Ankunft. Der Grund ist immer freiwillig.
| Fall | Fragen | Fall | Fragen |
|---|---|---|---|
| Ein Flug zu spät | 0 | Umstieg verpasst, neuer Flug eingetragen | 1 |
| Aus den USA zurück, zu spät | 1 (wer flog) | Umstieg verpasst, neuer Flug fehlt | 1 (+1) |
| Hin und Rück, ein Flug zu spät | 0 | Umstieg erreicht, zweiter Flug spät | 1 |
| Annulliert, Ersatz eingetragen oder keiner | 2 | Zubringer annulliert | 2–3 (+1) |
| Überbucht, ein Flug | 0–1 (+1) | Pendler, 20 Flüge, einer gestört | 0–3 |
- In 52.000 Zufallsreisen mit Störung reichten 84 % höchstens zwei Schritte, 1,5 % brauchten fünf oder mehr (höchstens neun, Ankünfte mitgezählt). Die Fragen sind verständlich; „Weiß nicht“ gibt es bei den meisten, danach steht „Bitte prüfen lassen“.

## Weitere Prüfungen
- **Zufallsreisen:** 6 × 60.000 (neuer Flug über „Nächste Schritte“, von Hand, gar nicht; gemischte Buchung), nach jeder Antwort geprüft. Außer T1, T3–T5 kein falscher Betrag. „Prüfen lassen“ ohne „Nicht mitgenommen“ nur bei früher Umbuchung oder langen Ketten.
- **Falsch geantwortet, später über die Zeilen der Seite berichtigt:** 60.000 Reisen, dadurch kein weiterer falscher Betrag. 43 frühe Umbuchungen endeten danach zusätzlich bei „prüfen lassen“; einzeln nicht nachverfolgt.
- **Alte Forderungen:** bleiben mit Datum stehen, zählen nicht zur Summe. LH 400 in Runde 11 zu Unrecht mit 600 € gefordert: jetzt die Frage, „Gefordert am …“ bleibt. **Zweite Zahlung:** nur Hinweis, richtig (Foto 94).
- **Verspätung melden:** +15, +30, +1 h in jeder Reihenfolge addieren sich nicht; zurück stellt Boarding und Losfahren genau wieder her; Vergangenes bleibt stehen.
- **Logbuch:** 12 Flüge nachgerechnet, Kilometer, Stunden, Länder, Airlines richtig. Gleich weite Flüge teilen den Bogen, die Zahlen zählen alle (12 und 60 Flüge gleiches Bild, Foto 97, 98).

## Funktionen, Tests, Lauf
- Alle Knöpfe noch da; „Neuer Abflug“ ist durch vier Verspätungsfelder ersetzt, die Linien im Logbuch durch Bögen. Alte Flüge: nur neue freiwillige Felder.
- 137 → 154 Tests, einer ersetzt (`testRunwayScales`). Die umgestellten Tests sind berechtigt, keine Abschwächung: Sie verlangten Geld ohne die nötige Frage. Die Tabelle nimmt „prüfen lassen“ vom genauen Betrag aus, hält das Endbild aber fest.
- Lauf 51969286850 selbst gelesen: grün, 154 Tests, 0 Fehler; App-Ordner (`5be53a27b`) und `Packages` (`c7631cc2e`) gleich in Lauf, Programmstand und Kopf. Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: OK.
- **Nur am iPhone:** Bedienung, VoiceOver, Kauf, Kamera, Mitteilungen. **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen (Urteile hier aus dem Gedächtnis), Ja zum Einreichen.

## Design Runde 12 (Mittel 9/9/9/8/8)

### Prüfer 1
Gesehen: Blatt plus 43 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, Polnisch).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **leicht/modern 9:** kühl-heller Grund, eine große dünne Zahl, fast keine Kästen, ein Hauptknopf.
- **menschlich 9:** Piste, Schwellenstreifen, Sperrkreuze (19) und Abriss-Karte sind echte Einfälle aus dem Thema.
- **eigenständig 9:** Die Piste trägt Start, Flug, Rechte und Logbuch; keine andere App des Hauses sieht so aus.
- **Klarheit 8:** `39-rechte-leer` ist eine Sackgasse ohne Knopf; im Logbuch zeigt das Bild etwas anderes als die Zeile darunter (`98`, `p89`).
- **Handwerk 8:** Im Logbuch verklumpen kurze Flüge zu einem Knäuel unter dem Flugzeug (`98`, `p89`, `p90`).

#### Aufgaben nach Wirkung

**Startbahn-D1 · Markenzeichen: das Logbuch als Weltumrundung** · `61`, `97`, `98`, `p88`, `p89`, `p90`
- Stört: Das Flugzeug steht am Ende des letzten Flugs, darunter steht „Einmal um die Erde". Man liest es als Fortschritt: bei 152.278 km scheint erst ein Fünftel geschafft. Kurze Flüge überdecken sich, kein Bogen ist beschriftet.
- Lösung: Bögen ganz weglassen. Stattdessen EIN Bogen über die volle Breite (Form wie in `62`, Höhe 110 pt) = 40.075 km. Zurückgelegter Teil durchgezogen 3 pt `#2A7D11` (dunkel `#8FDE6B`), Rest gestrichelt 2 pt `#A9B1C6`. Flugzeug 24 pt sitzt genau am Fortschritt auf dem Bogen, in Flugrichtung gedreht. Jeder Flug ist ein Teilstück mit 2 pt Lücke; ab 25 Flügen ohne Lücken. Schwellenstreifen links = Start, rechts = Ziel, Piste bleibt.
- Nach jeder vollen Runde beginnt der Bogen neu. Text links: „4. Runde um die Erde", rechts „noch 8.022 km" (152.278 km = 3 volle Runden). „geschafft +112.203 km" entfällt.
- Abnahme: `98` zeigt das Flugzeug bei etwa 80 % des Bogens und „4. Runde"; `61` bei etwa 9 %; `p89` bei etwa 68 %. Keine sich kreuzenden Linien.

**Startbahn-D2 · Leere Rechte-Seite ohne nächsten Schritt** · `39-rechte-leer`
- Stört: Wer wegen eines alten Flugs kommt, findet nur Text und 450 pt leere Fläche.
- Lösung: Unter die Piste ein Satz, 17 pt `#14203A`: „Ab 3 Stunden Verspätung, bei Annullierung oder Nichtmitnahme kann Ihnen Geld zustehen." Den grauen zweiten Absatz streichen. 20 pt darunter Hauptknopf „Früheren Flug prüfen" (56 pt hoch, `#2A7D11`, wie in `62`), führt zu „Früheren Flug eintragen".
- Abnahme: genau ein grüner Knopf in der oberen Bildschirmhälfte, nur ein Textabsatz.

**Startbahn-D3 · Begrüßung wirkt auseinandergerissen** · `01-begruessung`
- Stört: Je rund 160 pt Leere über „Beispiel" und unter der Piste; Überschrift, Uhr und Knopf wirken wie drei getrennte Teile. Umstieg und Entschädigung stehen nur im Text.
- Lösung: „Beispiel" 56 pt unter den Untertitel rücken. 40 pt unter den Pistenzeiten die Umstiegszeile aus `05` zeigen: „Umstieg Frankfurt · 1 h 50 min", „45 min Reserve" in Grün, Balken 8 pt. Kein Kasten, nicht antippbar. Auf dem kleinen iPhone entfällt sie, wenn der Platz fehlt.
- Abnahme: keine leere Fläche über 90 pt; Piste und Umstieg gemeinsam sichtbar, Knopf unverändert unten.

**Startbahn-D4 · Zwei gleich starke Aussagen bei Störung** · `10`, `p03`, `p17`, `p46`
- Stört: „Boarding in 5 min" führt, das Problem steht oben klein (15 pt) und unten noch einmal in Rot. Die Doppelung kostet Platz und verteilt die Warnung.
- Lösung: Roten Zusatz aus der Unterzeile streichen („Heute, 1 h verspätet" bleibt). Rote Umstiegszeile auf 24 pt `#B3201B` (dunkel `#FF8A80`). „Verspätung ändern" immer unter die Flugdaten, linksbündig, wie auf dem kleinen iPhone (`p17`).
- Abnahme: genau eine rote Textzeile je Bild, direkt über dem Hauptknopf.

**Startbahn-D5 · Fall-Seite: Abstände am Hauptknopf zu eng** · `41`, `42`, `75`, `p10`, `p23`
- Stört: „Als gefordert markieren" klebt an der Trennlinie darunter; in `42` steht „Schreiben ansehen" ebenso dicht unter der Pistenbeschriftung.
- Lösung: 24 pt zwischen Pistenbeschriftung und erstem Knopf oder Textknopf, 24 pt zwischen letztem Textknopf und erster Linie. In `42` „Doch nicht gefordert" ans Seitenende unter den Hinweis verschieben, 15 pt `#56607A`.
- Abnahme: sichtbarer Absatz vor der Liste; `42` hat oben nur noch einen Textknopf.

### Prüfer 2
Geöffnet: Blatt, start-1/2 und 53 Einzelbilder, zuerst klein, dunkel und größte Schrift, auch Polnisch.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Leicht 9: kühl-heller Grund, eine große Zahl, ein Hauptknopf, kaum Kästen. Dunkel gleichwertig.
- Menschlich 9: Bordkarten-Abriss, Pistenschwelle und X auf der gesperrten Bahn (19) kommen aus dem Thema.
- Eigenständig 9: Die Startbahn trägt Reisetag, Flug, Rechte und Logbuch. Keine andere App des Hauses sieht so aus.
- Klarheit 9: „Boarding in 5 min“, Uhrzeit und Gate sind sofort erfasst; bei Störungen steht ein klarer nächster Schritt da.
- Handwerk 8: Im Logbuch widerspricht das Bild seiner Beschriftung. In `96-logbuch-ein-flug` steht das Flugzeug am Ziel, darunter „Einmal um die Erde, noch 39.454 km“. In `98-logbuch-sechzig-fluege` steht es weit links, darunter „geschafft“. Nichts abgeschnitten oder überlappend, abgesehen von normal rollendem Inhalt.

#### Aufgaben nach Wirkung

**Startbahn-D1, Markenzeichen: die Erdumrundung als Startbahn** (`96`, `98`, `p88`, `p89`, `p90`)
- Stört: Bögen zeigen einzelne Strecken, die Zeile direkt darunter meint die Erdumrundung. Das Flugzeug passt nur zu den Bögen.
- Lösung: Bögen behalten, aber ohne Flugzeug und Bahnlinien; sie enden auf einer 1-pt-Linie #C3CAD8. 24 pt darunter eine eigene Bahn über die volle Breite, 32 pt hoch: links und rechts je eine Schwelle, zurückgelegter Teil als 3-pt-Linie #14213A (dunkel #FFFFFF), Rest gestrichelt, Flugzeug 24 pt genau beim Anteil Kilometer geteilt durch 40.075. Darunter wie heute „Einmal um die Erde“ und „noch … km“. Ab der zweiten Runde links „3 Runden geschafft“, rechts „Runde 4: noch 8.022 km“, das Flugzeug zeigt den Stand der laufenden Runde.
- Abnahme: 621 km = Flugzeug an der linken Schwelle; 27.275 km = bei 68 %; 152.278 km = Runde 4 bei 80 %. Auf dem kleinen iPhone bleibt die erste Flugzeile sichtbar.

**Startbahn-D2, Flugzeug nach dem Boarding** (`08-heute-abflug-in-30-min`)
- Stört: Es ist 6:20, Boarding war 6:10, das Flugzeug steht aber noch auf der Boarding-Marke.
- Lösung: Flugzeugmitte zwischen den Marken genau nach Uhrzeit setzen, hier ein Viertel des Wegs von Boarding zu Abflug. Rechts mindestens 6 pt Abstand zur Schwelle.
- Abnahme: Um 6:20 steht die Mitte etwa 24 pt rechts der Marke „Boarding“; um 6:05 (`07`) bleibt sie links davon.

**Startbahn-D3, Flugangaben bei größter Schrift** (`p45`, `p63`, `p77`)
- Stört: Fünf graue Einzelzeilen (VIE–FRA, OS 111, Sitz, Dauer, Terminal) schieben den Umstieg aus dem Bild.
- Lösung: „VIE–FRA“ entfällt, weil die Städte darüber stehen. Zwei Zeilen: „OS 111 · Sitz 14A“ und „1 h 25 min“. Terminal kommt in die Gate-Zeile: „Gate, Terminal 3“ links, „F 27“ rechts; bei Platzmangel umbrechen, nicht kürzen.
- Abnahme: In `p77` und `p63` sind „Umstieg Frankfurt“ und die Umstiegszeit ohne Rollen vollständig lesbar.

**Startbahn-D4, zwei gleich wirkende Textknöpfe trennen** (`42-fall-gefordert`)
- Stört: Nach dem Fordern steht „Doch nicht gefordert“ mittig zwischen Schreiben und Angaben, obwohl es nur eine Korrektur ist.
- Lösung: „Doch nicht gefordert“ als letzte Zeile unter „Strecke“, 17 pt, #56607A, linksbündig, 52 pt hoch. Oben bleibt nur „Schreiben ansehen“.
- Abnahme: Zwischen Verspätungsbahn und „Grund laut Airline“ steht genau eine Aktion.

Mehr Aufgaben wären reine Geschmacksfragen.

### Prüfer 3
Gesehen: 68 Bilder in Nutzer-Reihenfolge, davon 48 normal hell, 5 dunkel, 6 kleines iPhone, 7 größte Schrift, 2 Sonderfälle (p26, p31); dazu Blatt, start-1 und start-2. Nicht alle 189 Einzelbilder geöffnet.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht 9:** kühl-heller Grund, eine große Zahl, ein Hauptknopf, Linien statt Kartenstapel.
- **Menschlich 9:** kurze, konkrete Sätze ("15 min zu wenig"), keine Symbol-Kästchen, Bordkarten-Abriss sinnvoll eingesetzt.
- **Eigenständig 9:** Piste mit Flugzeug und grüner Schwelle trägt Start, Flug, Rechte und Logbuch; keine andere App des Hauses sieht so aus.
- **Klarheit 8:** 96-logbuch-ein-flug zeigt einen fertigen Bogen von Rand zu Rand, darunter "Einmal um die Erde", geflogen sind aber 621 km. Das Bild sagt "geschafft", der Text "noch 39.454 km".
- **Handwerk 8:** 97-logbuch-zwoelf-fluege, 98-logbuch-sechzig-fluege: kurze Strecken verknäueln sich links auf rund 90 pt, Flugzeug steht darin. Beide Bilder sind trotz 12 und 60 Flügen gleich. 39-rechte-leer: untere Hälfte tot, kein Knopf.

#### Aufgaben nach Wirkung

**Startbahn-D1 (Markenzeichen) · 61, 96, 97, 98, p88, p89, p90**
Stört: Bögen (Einzelstrecken) und Zeile "Einmal um die Erde" (Summe) haben verschiedene Maßstäbe, wirken aber wie eine Grafik.
Lösung: Die Bögen durch EINE Erdumrundung ersetzen. Flacher Bogen über die volle Breite, Höhe 110 pt, Start an der Schwelle links, Ziel an einer zweiten Schwelle rechts. Geflogener Anteil durchgezogen #2A7D12, 3 pt; Rest gestrichelt #A9B1C6, 2 pt; Flugzeug 26 pt genau an der Stelle Summe/40.075 km. Unter 3 % steht es direkt an der linken Schwelle. Nach jeder vollen Runde beginnt der Bogen neu. Text links "Runde 1 um die Erde", rechts "noch 12.800 km"; bei 152.278 km "Runde 4 um die Erde", "noch 8.022 km". "geschafft +112.203 km" entfällt.
Dunkel: Anteil #8EDD6A, Rest #5A6580.
Abnahme: 96 Flugzeug ganz links, 97 bei rund 68 %, 98 bei rund 80 % der vierten Runde; kein Bogen kreuzt einen anderen.

**Startbahn-D2 · 39-rechte-leer**
Stört: Nur Text, dann rund 450 pt leer; wer einen alten verspäteten Flug hat, findet hier keinen Weg.
Lösung: 24 pt unter dem Text Hauptknopf "Früheren Flug prüfen", 57 pt hoch, volle Breite, #2A7D12, führt zum Eintragen eines früheren Flugs. Zweiten grauen Absatz auf "Gestörte Flüge erscheinen hier von selbst." kürzen, unter den Knopf, 15 pt, #5A6380.
Abnahme: genau ein grüner Knopf in der oberen Bildschirmhälfte.

**Startbahn-D3 · 12-umstieg-geplatzt, 10-verspaetet-umstieg-zu-kurz**
Stört: Das Wichtigste ("LH 400 fliegt, bevor Sie landen") steht erst unter Uhr und Piste; oben nur als 16-pt-Zusatz am Zeilenende. Feinschliff, kein Notengrund.
Lösung: Rote Aussage oben als eigene Zeile, 20 pt halbfett, #B3201B, direkt unter "Heute, 4 h verspätet"; der Trennpunkt entfällt. Uhr und Piste rücken 26 pt nach unten, dafür entfällt "geplant 06:50" weiter unten und steht in der grauen Zeile: "4 h verspätet, geplant 06:50".
Abnahme: Rot ist nach der Überschrift das Zweite, was man liest; Hauptknopf bleibt auch auf dem kleinen iPhone ohne Rollen sichtbar.

**Startbahn-D4 · 35-von-der-bordkarte-gelesen, 36-eingabe-unvollstaendig**
Stört: Die zwei fehlenden Uhrzeiten liegen zwischen fünf fertigen Zeilen, alles rechts ist grün. Feinschliff, kein Notengrund.
Lösung: Offene Pflichtzeilen zuerst, unter der Zwischenzeile "Noch nötig" (17 pt halbfett): "Abflug in Wien", "Ankunft in Frankfurt", je mit Feld "Eintragen" 36 pt hoch, Radius 10, Fläche #ECF5E8, Schrift #2A7D12. Darunter "Von der Bordkarte" mit gelesenen Werten in #14213A statt Grün. Satz über dem Speichern-Knopf bleibt.
Abnahme: Genau zwei grün hinterlegte Felder, beide oben, gelesene Werte dunkel.

# Startbahn – Lauf 13, 27.12., Funktion
Avinota, Zweigkopf `dad480e2e` gegen `936bd3151` (Lauf 12) · Pfade ab `Apps/Startbahn/`, S = `Sources/`, V = `Sources/Views/`. Die **echten** Regeldateien der App (alter und neuer Stand) liefen unter Linux (Swift 6.0.3; SwiftData-Markierung entfernt, eine Zeile der Flughafensuche umgeschrieben), verglichen mit einer neu geschriebenen eigenen Rechtsrechnung. Oberfläche am Quelltext und auf acht Fotos geprüft, nichts bedient.

**Urteil: NICHT BESTANDEN, wegen eines mittleren Punkts (U1, alt).** T1 bis T7, die Erdumrundung und die leere Rechte-Seite sind in den gemeldeten Abläufen behoben. Unter „Rechte“ stimmt „Nicht mitgenommen“ jetzt; auf dem Start, bei den Gratis-Plätzen und beim Umstieg wird es weiter wie ein normaler Flug behandelt.

## Alte Punkte
| ID | Ergebnis | Beleg |
|---|---|---|
| T1 überbucht mit Umstieg und Ersatzflug | bestanden | S`Models.swift:156`, S`Faelle.swift:233-248`, S`Reise.swift:27`; `testDeniedFeederCountsForTheWholeTrip` (300, getrennt 125), `testDeniedFeederWithLostConnectionAndShortTrip` (600, 125), `testDeniedOutsideTheEUIsAsked` (200); Foto 99 |
| T2 Logbuch zählt doppelt | bestanden für den gemeldeten Fall, Nebenfall U2 | S`Reise.swift:163`; alle drei Antworten zum Ersatz nachgerechnet; `testDeniedFlightIsNotFlown` |
| T3 Grund bei Flug 1, beide Anschlüsse weg | bestanden: „kein Anspruch“; ohne Grund 600 € mit Bedingung | S`Faelle.swift:574` |
| T4 Ersatz über 3 h zu spät, Anschluss weg | bestanden: „Wann kamen Sie an?“, auch ohne Antwort zum Ersatz | S`Faelle.swift:513-517` |
| T5 Ersatz nicht eingetragen | bestanden, Satz steht da; Lücke U5 | S`Faelle.swift:719`, S`RightsCase.swift:60`; Foto p92 |
| T6 Uhrzeit über Mitternacht | bestanden, auch in der Nacht der Zeitumstellung; Nebenfall U6 | V`FlightDetailView.swift`, `nearPlan`; `testClockAcrossMidnight` |
| T7 „Uhrzeit“ löscht Verspätung | bestanden (Quelltext): zweiter Tipp ändert nichts, „Wieder wie geplant“ ist eigener Knopf | V`FlightDetailView.swift`, `onTime: { picksTime = true }`; Foto 95; kein Test für den Tipp |
| Eine Erdumrundung im Logbuch | bestanden: 621 → noch 39.454; 27.275 → 12.800; 152.278 → Runde 4, noch 8.022 km | S`Views/Bahn.swift`, `EarthLap`; `testLogbookShowsOneLapAroundTheEarth`; Fotos 96–98 |
| Leere Rechte-Seite | bestanden (Quelltext): „Früheren Flug prüfen“ öffnet „Neu“ mit dem Vortag; derselbe Weg wie im Logbuch | V`RightsView.swift:73`, V`AddFlightView.swift:71`; Foto 39 |

## Vergleich mit Zufallsreisen
96.832 Reisen, ein bis drei Flüge, eine Buchung oder getrennt, verspätet, annulliert oder überbucht. Ersatz auf gleicher Strecke, über einen Umweg, direkt weiter oder keiner; Flüge und Angaben in zufälliger Reihenfolge; zum Teil knappe Umstiege und zweite Störungen. Geprüft nach jeder Antwort, darum kann eine Reise mehrere Meldungen geben. Alt und neu mit denselben Reisen:
| | Lauf 12 | Lauf 13 |
|---|---|---|
| Ende genau richtig (Reisen) | 87.676 | 95.272 |
| Zu hoch, überbucht (Meldungen) | 3.421 | 10 |
| Zu hoch, annulliert / verspätet (Meldungen) | 515 / 61 | 9 / 0 |
| Überbucht, eine Buchung: „prüfen lassen“ trotz Anspruch (Reisen) | 3.232 | 0 |
- Fünf der Reisen mit zu hohem Betrag angesehen: vier sind U3, bei einer war meine Antwort falsch (Umweg als getrennt gebucht angegeben).
- „Falsch verneint“ und „zu niedrig“: Die angesehenen Fälle sind U4, U5 oder Fehler meiner Rechnung (etwa eine zweite Störung an einem Flug, in dem man gar nicht saß). Nicht jede Meldung einzeln gelesen. War der Ersatz selbst zu spät und nicht eingetragen, stand der Satz aus T5 311-mal da.
- „Prüfen lassen“ bleibt bei zwei Störungen (rund 1.100 Reisen) und früher Umbuchung, wie in der Grundregel angekündigt.
- **Reihenfolge der Flüge:** nie ein anderes Ergebnis. **Falsch gesetzt und zurückgenommen:** nie ein falscher Betrag. In 67 Reisen stand danach ein anderes Bild da; drei angesehen, dort nur zusätzliche Fragen, Ergebnis gleich.

## Mittel
- **U1 (alt, neu gefunden): „Nicht mitgenommen“ gilt am Reisetag weiter als eigener Flug.** Ablauf: OS 111 um 6:50 überbucht und so eingetragen, Ersatz OS 113 um 7:50 eingetragen. Der Start zeigt bis 8:15 OS 111, nach 6:51 als „Ankunft in …“, und nicht OS 113, der um 7:50 abfliegt. Die Flugseite sagt zugleich in Rot „Nicht mitgenommen“. Ohne Plus und mit drei kommenden Flügen lässt sich der Ersatz bis dahin **nicht speichern**, weil OS 111 seinen Gratis-Platz behält. Für LH 400 meldet die App keinen gefährdeten Anschluss, und wird vor dem Abflug eingetragen, bleiben die Erinnerungen an OS 111. Bei „Annulliert“ ist alles richtig (mit den echten Regeln nebeneinander gerechnet).
  **Ursache:** S`Models.swift:171`, S`FlightData.swift:125-141`, S`Startseite.swift` (`cancellations`, `lastLanded`, `feeder`), S`StartbahnApp.swift:128` und der Start in V`FlightsView.swift` fragen noch `isCancelled`. **Lösung:** dort `isGrounded`, auf dem Start mit dem Wort „Nicht mitgenommen“ statt „annulliert“. **Test:** OS 111 überbucht, OS 113 und LH 400 eingetragen, 7:00 Uhr: `StartPage.of` ist OS 113; `Plan.used` zählt OS 111 nicht; `Plan.canSave` erlaubt den Ersatz; ohne Ersatz ist `Plan.risk(for: LH 400)` OS 111; `plans` enthält nichts zu OS 111.

## Klein
| ID | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| U2 (alt) | Logbuch: OS 111 annulliert oder überbucht, Ersatz kommt nach dem Abflug von LH 400 an, LH 402 eingetragen: LH 400 zählt mit (12.998 statt 6.810 km). Ebenso ganz ohne Ersatz („Nein“): 6.188 km, obwohl man nie flog. Unter „Rechte“ weiß die App es richtig (S`Reise.swift:163-171`) | Flüge, für die in `Instead.ways` ein anderer steht oder deren Zubringer ohne Ersatz ausfiel, nicht zählen, solange keine Ankunft und kein „geflogen“ dasteht | `Plan.flown` = OS 115, LH 402; ohne Ersatz leer |
| U3 (alt) | Getrennt gebucht, Ersatz landet nur 30 bis 64 min vor dem nächsten Flug, dieser verpasst: Die App fragt nicht „mitgeflogen?“, sondern nach der Ankunft und nennt dann auch für ihn einen Betrag (Barcelona–Madrid–München: 2 × 250 statt 250 €). Selten. Ursache: Der knappe Umstieg gilt als so geplant (S`FlightData.swift:112`, S`Faelle.swift:319`) | Beim Ersatz den Plan des ausgefallenen Flugs zugrunde legen | OS 2 an 23:34, OS 3 ab 0:07: Frage „mitgeflogen?“ |
| U4 | Unwetter-Annullierung, Ersatz als Umweg mit weiterem Anschluss eingetragen, dessen zweiter Flug über 3 h zu spät: zweimal „kein Anspruch“, die Frage nach dem Ersatz fehlt (S`Faelle.swift:685`). Zwei Reisen dieser Art angesehen; ob dort Geld zusteht, ist rechtlich nicht sicher | Vor dem frühen „kein Anspruch“ `undecided` prüfen, wenn ein möglicher Ersatz mindestens 3 h zu spät war | VIE–ARN–DXB über Madrid: Frage nach dem Ersatz |
| U5 | Der Satz aus T5 fehlt, wenn der annullierte Flug allein außerhalb der EU liegt (Frankfurt–Istanbul–Dubai, zweiter Flug, Unwetter): Dort steht „Verordnung gilt nicht“, ohne nach der Buchung zu fragen. Sehr selten | Satz auch zeigen, wenn die ganze Reise unter die Verordnung fiele | FRA–IST–DXB: Satz in `note` |
| U6 (neu) | 23:50 geplant, erst 00:20 gewählt, dann auf 23:40 berichtigt: bleibt beim nächsten Tag, „23 h 50 min später“. Steht sofort da (`nearPlan`, Grenze 24 h) | Rückweg ab 12 h statt 24 h, wenn die App den Tag selbst gesetzt hat | 00:20 → 23:40 ergibt den geplanten Tag |
| U7 (neu) | Eine Ankunft vor dem Abflug des Anschlusses (neu erlaubt) geht verloren, sobald man „Strecke und Zeiten“ speichert, auch wenn sich dort nur der Sitz ändert. Der Hinweis dazu erscheint (V`FlightDetailView.swift:508`, S`FlightDraft.swift`, `arrival`) | `earliest` auch in `replan` und `apply` durchreichen | Ankunft 9:00, Sitz ändern: Ankunft bleibt |

## Funktionen, Tests, Lauf
- Keine Funktion verloren. „Umstieg zu kurz“ und „Anschluss weg“ stehen auf dem Start nur noch beim Umstieg statt zusätzlich in der Unterzeile; „Doch nicht gefordert“ ist ans Seitenende gerückt, unter derselben Bedingung.
- 154 → 167 Tests. `testLogArcsFitWithAnyNumberOfFlights` ist mit den Bögen ersetzt, die übrigen Änderungen folgen der Oberfläche; keine Abschwächung. Kein Test prüft Start, Gratis-Platz oder Erinnerung bei „Nicht mitgenommen“ (U1).
- CI 52022098701 selbst gelesen: grün, 167 Tests, 0 Fehler, `TEST SUCCEEDED`. Gebaut wurde `8ab8f1de3`; App-Ordner (`9e48cd73a`) und `Packages` (`c7631cc2e`) gleichen dem Zweigkopf, abweichend sind nur Lauf-Dateien (`.github`, `scripts`). Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: OK.
- Fotolauf 52022262913 grün, kein leeres Bild, aber nur sechs Bilder. Die übrigen neuen stammen aus dem Lauf zu `dd1fc2859`; seither änderte sich nur `RightsView.swift` (Fristzeile, Hilfe für Fotos). **Achtung beim Einsammeln:** Am Kopf von `claude/pruef-startbahn` liegen alte Bilder (39, 95–98 noch aus Lauf 12; 99, p92, p93, p95 und p96 fehlen). Die richtigen sind in `02861847f`.
- **Nicht prüfbar:** Bedienung, VoiceOver, Kauf, Kamera und Mitteilungen am iPhone. **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen (Urteile auch hier aus dem Gedächtnis).

# Startbahn – Lauf 14, 27.12., Funktion
Avinota, `425a86c38` gegen `dad480e2e` (Lauf 13) · Pfade ab `Apps/Startbahn/`, S = `Sources/`, V = `Sources/Views/`. Die echten Regeldateien der App (alter und neuer Stand) liefen unter Linux (Swift 6.0.3, SwiftData-Markierung entfernt) mit eigenen Abläufen und mit der Zufallsrechnung aus Lauf 13. Oberfläche nur am Quelltext geprüft, nichts bedient, neue Fotos noch nicht da.

**Urteil: NICHT BESTANDEN, wegen eines mittleren Punkts (V1).** U1 ist im gemeldeten Ablauf an allen Stellen behoben, U2 bis U7 ebenso. Bei einem Ersatz **über einen anderen Ort** springt der Start aber nach der ersten Landung zum ausgefallenen Flug zurück.

## Alte Punkte
| ID | Ergebnis | Beleg |
|---|---|---|
| U1 Start | bestanden für gleiche Strecke und ohne Ersatz; Umweg nur bis zur ersten Landung: V1 | S`Startseite.swift:18,36`, S`Models.swift:172`; `testDeniedFlightLeavesTheStart` |
| U1 Flugliste, Flugseite | bestanden: OS 111 in Rot mit „Nicht mitgenommen“, Weg zu den Rechten, keine gesperrte Bahn | V`FlightsView.swift:284-287,399,440`, V`FlightDetailView.swift:84,102` |
| U1 Sperrbildschirm | entfällt: Die App hat dort keine Anzeige | `testNoLockScreenActivityIsShipped` |
| U1 Mitteilungen | bestanden; jede Änderung des Status plant neu | S`StartbahnApp.swift:128`, V`RootView.swift:39`; `testDeniedFlightIsNotRemindedOf` |
| U1 Gratis-Plätze | bestanden | S`FlightData.swift:39-48`; `testDeniedFlightFreesItsPlace` |
| U1 Anschlüsse | bestanden: LH 400 „Anschluss gefährdet“, mit rechtzeitigem Ersatz nicht mehr | S`FlightData.swift:125-143`; `testDeniedFeederPutsTheConnectionAtRisk` |
| U1 Logbuch, Rechte | bestanden: OS 113 und LH 400 je einmal; Fälle bei beiden Arten gleich gebildet | S`Reise.swift:163`; eigene Rechnung |
| U1 Status geändert und zurückgenommen | bestanden: gesetzt → Ersatz „Ja“ → andere Art → „Verspätung“ → zurück, mit Ersatzflug. Thema, Plätze (3, 2, 2, 2, 3, 3), Mitteilungen (6, 4, 4, 4, 6, 6) und Rechte stimmen jedes Mal und sind am Ende wie vorher | eigene Rechnung, beide Arten |
| U2 Logbuch | bestanden; geht aber zu weit: V2 | S`Reise.swift:163-187`; `testLogbookSkipsTheLostConnection`, `testLogbookWithoutReplacementIsEmpty` |
| U3 knapper Umstieg nach Ersatz | bestanden | S`Faelle.swift:321-329`; `testShortStopAfterTheReplacementIsAsked` |
| U4 später Umweg | bestanden | S`Faelle.swift:699`; `testLateDetourAsksForTheReplacement` |
| U5 Satz außerhalb der EU | bestanden | S`Faelle.swift:202-207,736`; `testUnknownReplacementOutsideTheEUIsMentioned` |
| U6 00:20 → 23:40 | bestanden im selben Blatt; nach erneutem Öffnen nicht: V5 | V`FlightDetailView.swift`, `ClockChoice`; `testClockBackBeforeThePlan` |
| U7 Ankunft beim Sitzwechsel | bestanden, auch aus „Rechte“ heraus | S`FlightDraft.swift:192-228`, V`RightsView.swift:495`; `testEarlyArrivalSurvivesASeatChange` |

## Vergleich mit Zufallsreisen
38.720 Reisen, dieselben für beide Stände (Rechtsrechnung aus Lauf 13, andere Startzahl; Meldungen, eine Reise kann mehrere geben):
| | Lauf 13 | Lauf 14 |
|---|---|---|
| Logbuch falsch | 2.248 | 40 |
| Zu hoher Betrag, annulliert / überbucht | 9 / 3 | 0 / 0 |
| Falsch verneint, eine Störung | 1 | 0 |
| Ende genau richtig (Reisen) | 38.077 | 38.085 |

Unverändert: falsch verneint oder zu niedrig bei zwei Störungen (12 und 39 Meldungen), „prüfen lassen“ bei zwei Störungen. Die angesehenen Reste im Logbuch sind knapp erreichbare alte Anschlüsse oder von der Probe absichtlich verstellte Antworten. Die Rechnung prüft nur Rechte und Logbuch, **nicht den Start**; darum fiel V1 dort nicht auf.

## Mittel
- **V1 (U1 unvollständig): Beim Umstieg auf dem Umweg zeigt der Start wieder den ausgefallenen Flug.** Ablauf: OS 87 Wien–New York (9:30–19:30) nicht mitgenommen, Ersatz über London eingetragen: BA 1 11:00–13:30, BA 2 15:30–23:30 (alles eine Uhr). Bis 13:30 richtig „BA 1“. Ab der Landung in London bis 19:30 heißt die Seite „Nicht mitgenommen, OS 87“ mit „Ersatzflug eintragen“. BA 2, der als Nächstes geht, steht nur klein unter „Weiter geplant“, ohne Countdown, Gate und Bahn, auch noch, wenn man schon darin sitzt. Eine eingetragene Ankunft von BA 1 ändert nichts. Bei „Annulliert“ genauso (dort war es vorher die ganze Zeit so). Auch kurz: Frankfurt–Athen über München. In 832 von 1.665 durchgespielten Umwegen (Tabelle aus elf Flughäfen, Abflug 0,7 bis 4 Stunden später) sprang der Start zurück.
  **Ursache:** S`Startseite.swift:18` sucht den Umweg nur in den noch kommenden Flügen (`Plan.detour(for: c, in: coming)`). Ist BA 1 gelandet, fehlt der Anfang des Wegs. **Lösung:** dort `Plan.detour(for: c, in: flights)`, also mit den schon gelandeten Flügen (nachgerechnet: BA 2 ab 13:36, 0 von 1.665 springen zurück). **Test:** OS 87, BA 1, BA 2 wie oben, beide Arten: um 13:36, 15:24 und 16:00 ist `StartPage.of` jeweils `.next(BA 2)`. `testReplacementByAnotherRouteLeadsTheStart` prüft nur 7:00 Uhr, vor dem ersten Abflug.

## Klein
| ID | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| V2 (neu durch U2) | **Logbuch verliert geflogene Flüge.** Abends Frankfurt–Wien annulliert, überbucht oder „nicht mitgeflogen“, mit der Bahn heim; am nächsten Morgen Wien–London und einen Tag später zurück. Beide zählen nicht mehr (vorher ja), solange keine Ankunft eingetragen ist, ohne Hinweis. Es hängt nur an „gleicher Flughafen, unter 24 Stunden“; selbst die Antwort „Aufenthalt“ (`stayed == true`) hilft nicht. Ebenso mit dem Zug zum Anschluss (München–Frankfurt aus, LH 400 geflogen). S`Reise.swift:171-177` | Zubringer nur zählen, wenn der Flug zur selben Reise gehört: nicht bei `stayed == true` und nicht bei einer langen Pause ohne Antwort, dieselbe Grenze wie `Trips.stay` | LH 9 an 20:30 überbucht ohne Ersatz, OS 451 ab 8:00, OS 452 am Folgetag: `flown` = OS 451, OS 452; mit `stayed = true` auch bei kurzer Pause |
| V3 (alt, bei „Annulliert“ jetzt früher sichtbar) | Ersatz fliegt **direkt bis ans Endziel**, aber später als der Anschluss: OS 111 aus, OS 87 Wien–New York 10:00 eingetragen, LH 400 ab Frankfurt 9:00. Der Start zeigt LH 400 (mit „Anschluss gefährdet“) und bleibt dabei, auch wenn man in OS 87 sitzt; die Erinnerungen an LH 400 kommen. Das Logbuch weiß es richtig (nur OS 87). S`Startseite.swift:15-24`, S`StartbahnApp.swift:128`. Ausweg für den Nutzer: „Nächste Schritte“ bei LH 400, bevor OS 87 eingetragen ist | Flüge, die `Plan.detour` als `skipped` nennt, auf dem Start, bei Plätzen und Erinnerungen wie verpasst behandeln | Start um 5:00, 9:30 und 11:00 = OS 87; keine Erinnerung an LH 400 |
| V4 (alt bei „Annulliert“, neu bei „Nicht mitgenommen“) | Flug erst 4 Stunden verspätet, dann ausgefallen oder ohne einen weg: Wird das nach der **ursprünglich** geplanten Ankunft eingetragen, verschwindet er sofort vom Start (ohne andere Flüge: leere Seite), ohne Weg zu Rechten oder Ersatzflug. Unter „Rechte“ steht er. S`Startseite.swift:37` nimmt `scheduledArrival` | bis zur späteren von geplanter und erwarteter Ankunft zeigen | OS 111 +4 h, um 9:36 `deniedBoarding`: `.cancelled(OS 111)` |
| V5 (Rest von U6) | 00:20 gespeichert, Blatt geschlossen, später wieder geöffnet und 23:40 gewählt: wieder „23 h 50 min später“, weil der Merker nur im offenen Blatt lebt. Steht sofort da, Tag lässt sich ändern | beim Öffnen den Merker setzen, wenn der neue Abflug am Folgetag und unter 12 h nach dem Plan liegt | neues `ClockChoice`, Abflug 00:20, Wahl 23:40: geplanter Tag |
| V6 (alt bei „Annulliert“, neu bei „Nicht mitgenommen“) | Früherer Ersatz ist schon gelandet (OS 109 an 7:30, OS 111 8:00–9:30): Der Start sagt bis 9:30 wieder „Nicht mitgenommen“ und bietet „Ersatzflug eintragen“ an. Gleiche Ursache wie V1. Bei Überbuchung selten, bei Annullierung häufiger | gelandeten Ersatz mitzählen, wenn er am selben Tag für diesen Flug eingetragen ist | um 7:48: `.landed(OS 109)` |

## Funktionen, Tests, Lauf
- Keine Seite und kein Knopf verloren. Verlorene Wirkung: V2.
- 167 → 182 Tests. Nur `Tests/Runde14Tests.swift` (15 Tests) kam dazu, keine alte Testdatei wurde geändert: nichts abgeschwächt.
- CI 52117372896 selbst gelesen: grün, 182 Tests, 0 Fehler, `TEST SUCCEEDED`. Gebaut wurde `c32b06723`; App-Ordner (`2f0c7ee40`) und `Packages` (`c7631cc2e`) gleichen `425a86c38` genau, abweichend sind nur vier Lauf-Dateien (`.github`, `scripts`). Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: OK, die drei neuen Texte stehen in allen acht Sprachen.
- **Wartet auf Fotos (Lauf 52117734058, noch in der Schlange):** 100 bis 102, p98, p99: die neue Seite „Nicht mitgenommen“ (passt alles, auch bei größter Schrift, auf dem kleinen iPhone und auf Polnisch), das Blatt „Nächste Schritte“ mit neuem Satz und die Zeile von OS 111 unter dem Ersatz.
- **Nicht prüfbar:** Bedienung, VoiceOver, Kauf, Kamera und Mitteilungen am iPhone. **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen, darunter die Frage aus U4.

---

# Startbahn – Lauf 15, 27.12., Funktion
Avinota, `58648305b` gegen `425a86c38` (Lauf 14) · Pfade ab `Apps/Startbahn/`, S = `Sources/`, V = `Sources/Views/`. Die echten Regeldateien der App (alter und neuer Stand) liefen unter Linux (Swift 6.0.3, SwiftData-Markierung entfernt) mit eigenen Reisetagen, Minute für Minute, beide Arten („annulliert“, „nicht mitgenommen“, überall gleiches Ergebnis). Oberfläche am Quelltext und auf den 30 neuen Fotos geprüft, nichts bedient. Alle Uhrzeiten in den Abläufen sind Wiener Zeit.

**Urteil: NICHT BESTANDEN.** V1 bis V6 sind in den gemeldeten Abläufen behoben. Die neue gemeinsame Regel und die neue Uhr-Regel bringen aber je einen neuen mittleren Fehler (W1, W2). Dazu zwei alte mittlere am Reisetag (W3, W4), die auch in Lauf 14 schon da waren und dort nicht gefunden wurden.

## Alte Punkte
| ID | Ergebnis | Beleg |
|---|---|---|
| V1 Umweg | bestanden: 0:00 bis zur Landung immer der richtige Flug, auch mit eingetragener Ankunft; 0 von 1.665 Umwegen springen zurück (vorher 832). Drei Flüge über Mitternacht und Zeitzonen (Wien–Istanbul–Dubai–Singapur) richtig, ebenso erster oder zweiter Umweg-Flug aus und ersetzt, auch weiter über Boston | S`Startseite.swift:18`, S`Reise.swift:65-84`; `testDetourLeadsTheWholeDay`, `testDetourOverNight`; Foto 103 |
| V2 Logbuch | bestanden, auch mit „Aufenthalt“ und „nicht mitgeflogen“; Kehrseite W6 | S`Reise.swift:128,248`; `testLogbookKeepsTheNextTrip` |
| V3 Direktflug | bestanden bei Start, Plätzen, Erinnerungen, „gefährdet“ und Logbuch; bei „getrennt gebucht“ nicht: W7 | S`Reise.swift:89-122`, S`StartbahnApp.swift:129`; `testDirectReplacementCoversTheConnection` |
| V4 | bestanden: bis zur erwarteten Ankunft | S`Startseite.swift:38`; `testDelayedFlightStaysUntilItsExpectedArrival` |
| V5 | bestanden im gemeldeten Ablauf (00:20 → 23:40); neuer Fehler daneben: W2 | V`FlightDetailView.swift:461,493`; `testClockRemembersMidnightAfterReopening` |
| V6 | bestanden am selben Tag; Rest am Vorabend: W8 | S`Reise.swift:79-84`; `testLandedEarlierReplacementCounts` |

## Mittel
- **W1 (neu): Ein Anschluss, den man erreicht, verschwindet aus der ganzen App, wenn dieselbe Strecke in den nächsten Tagen noch einmal eingetragen ist.** Ablauf: Wien–Frankfurt–Hamburg morgens hin und abends zurück, zwei Tage später dasselbe. Der erste Flug (an 8:00) fällt aus, Ersatz an 9:00, Anschluss 10:00, also 60 Minuten Umstieg. Der Start springt nach der Landung zum Rückflug um 18:00. Der Flug nach Hamburg fehlt auf dem Start, bei den Plätzen, bei den Erinnerungen **und später im Logbuch**; nur unter „Rechte“ steht er noch, als Teil des Falls. In Lauf 14 war alles richtig. Gerechnet mit 30, 40, 50 und 60 Minuten Umstieg: weg, wenn die Wiederholung 1 bis 4 Tage später liegt; ab 65 Minuten nicht.
  Verwandt: gar kein Ersatz, aber **morgen** dieselbe Tagesreise. Dann gilt der Flug von morgen als Ersatz, und alle übrigen Flüge von heute samt Rückflug sind weg, sogar mit der Antwort „Ersatzflug: Nein“.
  **Ursache:** S`Reise.swift:112-114`. „Nicht erreicht“ heißt dort schon „unter dem Richtwert von 65 Minuten“, und als neuer Anschluss zählt jeder spätere Flug derselben Strecke bis fünf Tage danach, auch wenn er zu einer eigenen Reise gehört. **Lösung:** Flüge mit eigenem Zubringer, der nicht selbst Ersatz ist, nicht als neuen Anschluss nehmen; `rerouted == false` heißt: kein Ersatz. Der erste Teil ist nachgerechnet: alle Fälle oben wieder wie in Lauf 14, auch die Flüge von heute sind wieder da, die 39 Tests der Runden 13 bis 15 bleiben grün. **Test:** die Reise oben: um 9:30 ist `StartPage.of` = Flug nach Hamburg, er steht in `Plan.taken` und `Plan.flown`; dasselbe mit Wiederholung am nächsten Tag und ohne Ersatz (Rückflug bleibt).
- **W2 (neu durch V5): Beim zweiten Ändern legt die Uhr einen auf morgen verschobenen Flug auf heute früh.** Ablauf: Abflug 20:00, auf morgen 7:00 verschoben, Blatt geschlossen. Später wieder geöffnet und 9:00 gewählt: Eingetragen wird **heute 9:00, elf Stunden vor dem Plan**. Um 22:00 heißt der Start dann „gelandet“, die Erinnerung ist weg, und unter „Rechte“ steht eine Vorverlegung statt einer Verspätung. In Lauf 14 kam nach erneutem Öffnen richtig morgen 9:00 heraus. Der falsche Tag steht im Blatt und lässt sich ändern, aber wer nur die Uhrzeit dreht, rechnet nicht damit.
  **Ursache:** V`FlightDetailView.swift:461,493-496` setzt den Merker „Tag kam von der App“ bei jedem neuen Abflug am Folgetag unter zwölf Stunden; `nearPlan` (Zeile 324) zieht dann alles ab zwölf Stunden Verspätung einen Tag zurück. **Lösung:** nur zurückziehen, wenn das Ergebnis höchstens drei Stunden vor dem Plan liegt (nachgerechnet: 7:00 → 9:00 bleibt morgen, 00:20 → 23:40 führt weiter zurück, Tests grün). **Test:** Plan 20:00, `set` mit 7:00 am Folgetag, `pick` 9:00: Folgetag.
- **W3 (alt): Landet der Ersatz erst nach dem Abflug des Anschlusses, sagt der Start, man sitze darin.** OS 111 aus, OS 113 an 10:30, LH 400 ab 10:00: Von 10:30 bis 19:00 zeigt der Start LH 400 als laufenden Flug nach New York, danach „gelandet LH 400“ mit der Frage nach der Ankunft, auch wenn alle Ankünfte eingetragen sind. Man steht aber in Frankfurt und braucht „Nächste Schritte“. Bei einem nur verspäteten OS 111 zeigt dieselbe Lage richtig „gestrandet“. Erst ein eingetragener neuer Anschluss auf derselben Strecke behebt es; bei einem Weg über London steht weiter LH 400 da. **Ursache:** `Plan.lost` (S`Reise.swift:218`) kennt nur Zubringer, die nach Plan vor dem Anschluss landen, nicht den Ersatz. **Lösung:** dort die Ankunft des Ersatzes aus `Plan.onward` mitzählen. **Test:** um 11:00 und 15:00 `.stranded(OS 113, next: LH 400)`, um 19:30 nie `.landed(LH 400)`.
- **W4 (alt, dieselbe Wirkung wie V1): Ersatz mit Zug oder Bus dazwischen gilt nicht.** OS 87 Wien–New York JFK (9:30–19:30) aus. Drei Fälle: mit dem Zug nach München und LH ab dort um 15:00; BA nach Heathrow, Bus, weiter ab Gatwick; Direktflug nach Newark. In allen dreien steht bis 19:30 „annulliert“ oder „Nicht mitgenommen“ mit „Ersatzflug eintragen“, obwohl er eingetragen ist und man darin sitzt. Der echte Flug steht nur klein darunter, ohne Countdown, Gate und Bahn. Auch „Ersatzflug: Ja“ hilft nicht. **Ursache:** `replacement` und `detour` verlangen denselben Flughafen (S`Reise.swift:30,46,50`). **Lösung:** für den Start (nicht für Geld) auch gelten lassen, was am selben Tag nach dem Ausfall eingetragen ist und näher ans Ziel führt; mindestens bei „Ersatzflug: Ja“ und immer, solange ein eigener Flug gerade in der Luft ist. **Test:** die drei Fälle um 8:00, 14:00 und 17:00: nie `.cancelled(OS 87)`.

## Klein
| ID | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| W5 (vom Bauer genannt) | **Zweiter Umweg-Flug fällt aus:** Der Start nennt OS 87 statt BA 2, und zwar schon ab 8:00, also auch vor und während BA 1. „Rechte prüfen“ öffnet OS 87. Dass etwas fehlt, stimmt, und BA 1 steht darunter: klein | den letzten ausgefallenen Teil des Wegs nennen, und erst, wenn BA 1 gelandet ist | BA 2 aus: 12:00 `.next(BA 1)`, 14:00 `.cancelled(BA 2)` |
| W6 (neu durch V2) | **Logbuch zählt Flüge, zu denen man nicht kam:** OS 111 aus, kein Ersatz, LH 400 verpasst, JFK–Chicago neun Stunden nach dessen Landung: Chicago zählt. Auch ohne Ausfall, wenn der Anschluss durch Verspätung weg ist und kein neuer eingetragen wurde. S`Reise.swift:128,248`. Seltener als der Verlust in V2, darum klein | nach einem Flug, der sicher nicht stattfand, nur zählen, wenn der Abflugort nicht erst durch ihn erreicht wurde | OS 111 aus, LH 400 ab 10:00, AA 1 neun Stunden nach Landung: `flown` leer |
| W7 (Rest von V3) | Wie V3, aber LH 400 „getrennt gebucht“: Start zeigt wieder OS 111, dann LH 400 bis 19:00, auch während man in OS 87 sitzt; Erinnerungen an LH 400 kommen. `detour` bricht bei `bookedTogether == false` ab (S`Reise.swift:44`) | diese Bedingung nur für die Rechte, nicht für `onward` | V3-Test mit `bookedTogether = false` |
| W8 (Rest von V6) | Abflug 00:30 aus, Ersatz am Vorabend 20:00–21:30: Ohne Antwort steht von 21:30 bis 2:00 wieder „annulliert“ mit „Ersatzflug eintragen“. Mit „Ja“ richtig. S`Reise.swift:83` | statt der Tagesgrenze zwölf Stunden vor dem Plan nehmen | um 22:00 `.landed` |
| W9 (vom Bauer genannt) | **Zug zum Anschluss, Umstieg unter 4 Stunden:** LH 400 geflogen, zählt im Logbuch erst mit eingetragener Ankunft; ab 4 Stunden sofort. Start und Erinnerungen stimmen. Nicht zu unterscheiden von „nie weitergeflogen“, mit einer Angabe behoben, darum klein | auf der Flugseite fragen „Sind Sie mit LH 400 geflogen?“ (Frage gibt es schon) | – |

## Test umgestellt: zu Recht
`testLogbookWithoutReplacementIsEmpty` verlangte, dass ein dritter Flug nach sieben Stunden Pause ohne Antwort nicht zählt. Das widerspricht der Regel aus V2 (ab vier Stunden kann es ein Aufenthalt sein), die der Prüfbericht zu Lauf 14 selbst verlangt hat. Die Kette wird weiter geprüft, jetzt mit zwei Stunden Umstieg. Folge: Für die lange Pause nach einem sicher nicht geflogenen Anschluss gibt es keinen Test mehr, genau dort liegt W6.

## Gewöhnliche Reisen, Tests, Lauf, Fotos
- **Ohne Ausfall und ohne verpassten Anschluss gibt `Plan.taken` alle Flüge unverändert zurück** (S`Reise.swift:91`): Start, Plätze und Erinnerungen wie vorher. Geändert ist dort nur das Logbuch (V2, W6). Verspätung mit verpasstem und neuem Anschluss sowie ein fremder Ausfall daneben: richtig. Keine Seite und kein Knopf verloren; verlorene Wirkung: W1.
- 182 → 193 Tests (11 neu in `Tests/Runde15Tests.swift`), eine Zeile in Runde 14 geändert. CI 52131516328 selbst gelesen: grün, 193 Tests, 0 Fehler, `TEST SUCCEEDED`. App-Ordner (`fd553259d`) und `Packages` (`c7631cc2e`) des gebauten Stands `3e1101e81` gleichen `58648305b` genau; abweichend sind nur vier Lauf-Dateien (`.github`, `scripts`). Kern-Tests übersprungen, Kern unverändert. `check_strings.py`: OK.
- **Fotos:** Lauf 52131698942 grün, die 30 neuen Bilder liegen unverändert im Fotosatz `bd1b4786b` (202 Bilder). Alle 30 angesehen: richtige Seite, richtiger Inhalt, keines leer. 103 zeigt um 14:00 BA 117 ab London mit Boarding, Gate und Bahn, OS 87 steht rot darunter (V1). 100, 101, 102, p98 und p99 („Nicht mitgenommen“, auf die Lauf 14 wartete): Texte vollständig, auch auf kleinem iPhone und Polnisch.
- **Nicht prüfbar:** Bedienung, VoiceOver, Kauf, Kamera, Mitteilungen am iPhone. W2 ist mit der echten Regel gerechnet, das Drehen am Rad im Blatt nicht. **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen.

# Startbahn – Lauf 16, 27.12., Funktion
Avinota, `3d287cbf9` gegen `58648305b` (Lauf 15) · Pfade ab `Apps/Startbahn/`, S = `Sources/`, V = `Sources/Views/`. Die echten Regeldateien beider Stände liefen unter Linux (Swift 6.0.3, SwiftData-Markierung entfernt) mit einem eigenen Vergleichsmodell und mit festen Reisetagen, Minute für Minute. Oberfläche am Quelltext geprüft, nichts bedient. Uhrzeiten in den Abläufen sind Wiener Zeit.

**Urteil: NICHT BESTANDEN.** W1 bis W9 sind in den gemeldeten Abläufen behoben, und die neue Regel ist deutlich besser als die alte. Sie bringt aber einen neuen mittleren Fehler (X1). Dazu zwei alte mittlere, die bisher niemand fand (X2 mit falschem Geldbetrag, X3). Alle drei treffen Reisen mit Umstieg, die am selben oder nächsten Tag zurückführen oder sich wiederholen.

## Alte Punkte
| ID | Ergebnis | Beleg |
|---|---|---|
| W1 Wiederholung | bestanden bei Ausfall; dieselbe Verwechslung bei bloßer Verspätung: X2 | S`Reise.swift` `returned`; `testNextTripOnTheSameRouteIsNoReplacement`, `testTomorrowsTripIsNoReplacement` |
| W2 Uhrzeit | bestanden: 533.952 Kombinationen aus Plan, eingetragenem und gewähltem Abflug, nie mehr als eine Stunde vor den Plan zurückgezogen | V`FlightDetailView.swift` `nearPlan`; `testClockKeepsTomorrow` |
| W3 Ersatz zu spät | bestanden, auch weiter über London; Rest bei Newark: X4 | S`Startseite.swift:23`; `testLateReplacementStrands` |
| W4 anderer Flughafen | die drei gemeldeten Fälle bestanden; neuer Fehler daneben: X1, Rest: X5 | S`Reise.swift` `overland`; `testReplacementFromAnotherAirport` |
| W5 zweiter Teil aus | bestanden | `testSecondPartOfTheDetourFails` |
| W6 Kette | bestanden | S`Reise.swift` `seat`, `brought`; `testLogbookStopsWhereTheChainBroke` |
| W7 getrennt gebucht | bestanden | `testSeparateBookingIsCoveredToo` |
| W8 Vorabend | bestanden | `testReplacementOnTheEveningBefore` |
| W9 Zug zum Anschluss | bestanden nach der Landung; während des Flugs: X6 | V`FlightDetailView.swift:115`, V`LogbookView.swift:161` |

## Mittel
- **X1 (neu durch W4): Nach einem Ersatz zu einem Nachbarflughafen verschwindet der erreichbare Anschluss, weil die App den Rückflug für einen Teil des Ersatzwegs hält.** Ablauf: Wien–Frankfurt 6:42 fällt aus, Ersatz Wien–Köln (an 9:00) und Bahn, Frankfurt–Hamburg um 13:00, abends Hamburg–Frankfurt–Wien. Von 9:00 bis 22:24 nennt der Start den **letzten** Flug (21:00 nach Wien). Der Flug nach Hamburg und der Rückflug nach Frankfurt haben keine Erinnerung und fehlen im Logbuch, der Flug nach Hamburg gilt als „weg“. In Lauf 15 war ab 9:00 alles richtig. Ebenso Zürich–Heathrow aus, Ersatz nach Gatwick, weiter nach Dublin, am nächsten Tag zurück. Ohne Rückflug stimmt alles.
  **Wie oft:** selten, aber alltäglich gebaut: Tagesreise oder eine Nacht, mit Umstieg, und Ersatz zu einem Nachbarflughafen (Gatwick statt Heathrow, Köln statt Frankfurt). **Ursache:** S`Reise.swift`, `overland`: Ab dem zweiten Teil des Wegs wird aus `free` gewählt. Der Rückflug zum Umsteigeort führt „näher ans Ziel“ und wird angehängt, obwohl er einen eigenen Zubringer hat. **Lösung:** Auch ab dem zweiten Teil keinen Flug nehmen, dessen planmäßiger Zubringer nicht selbst zum Ersatzweg gehört. Nachgerechnet: beide Fälle richtig, 50 Tests der Runden 13 bis 16 bleiben grün. **Test:** die Reise oben: um 9:30 `.next` = Flug nach Hamburg, vier Flüge außer dem ausgefallenen in `Plan.flown` und in den Erinnerungen.
- **X2 (alt, dieselbe Verwechslung wie W1, mit falschem Betrag): Schon 30 Minuten Verspätung lassen den erreichten Anschluss verschwinden, wenn morgen dieselbe Verbindung eingetragen ist, und „Rechte“ nennt 250 €.** Ablauf: Wien–Frankfurt–Hamburg und abends zurück, morgen dasselbe. Der erste Flug kommt 8:30 statt 8:00 an, der Anschluss geht 9:30, also 60 Minuten Umstieg. Wer die Verspätung einträgt und das Blatt schließt, bei dem verknüpft die App den Flug nach Hamburg von heute mit dem **von morgen**. Der Start springt um 8:30 zum letzten Rückflug um 19:30, beide Flüge dazwischen fehlen auf dem Start. Sind die übrigen Flüge als pünktlich eingetragen und die Buchung als gemeinsam bestätigt, steht unter „Rechte“ „250 €“, weil die Ankunft von morgen gilt. Der Reisende war pünktlich in Hamburg. Gerechnet mit 30, 45 und 120 Minuten Verspätung, mit neuem Abflug wie mit Ankunft: immer. Dieselbe falsche Verknüpfung entsteht mit „Mitgeflogen: Nein“.
  **Wie oft:** nur bei derselben Umsteigeverbindung an zwei Tagen hintereinander (Pendler, Messe); ab zwei Tagen Abstand nicht. Dort genügt aber eine gewöhnliche Verspätung. Mittel, weil es Geld verspricht, das nicht belegt ist. **Ursache:** S`Reise.swift`, `relink` und `lostFlight`, S`Faelle.swift:821-826` (`answerFlew`): Als neuer Anschluss zählt jeder Flug derselben Strecke unter zwei Tagen. Regel 4 der `REISEREGEL.md` gilt dort nicht. **Lösung:** An beiden Stellen keinen Flug nehmen, der an seinem Tag einen eigenen Zubringer auf derselben Strecke hat. Nachgerechnet: alle acht Flüge bleiben, statt des Betrags kommt die Frage, 50 Tests grün. **Test:** die Reise oben mit `Plan.relink` nach der Eintragung: `replacedBy == nil`, `StartPage.of` um 8:45 = Flug nach Hamburg, Betrag 0; ebenso nach `answerFlew(false)`.
- **X3 (alt): Tagesreise mit Umstieg, der Rückflug kommt zu spät, und die App sagt, man sitze im verpassten Anschluss.** Ablauf: morgens Wien–Frankfurt–Hamburg, zurück 17:00 ab Hamburg, zwei Stunden verspätet, an 20:06; der Flug nach Wien ging um 19:30. Der Start zeigt von 20:06 bis 20:54 diesen Flug als laufend, danach „gelandet“ mit der Frage nach der Ankunft, statt „gelandet, Anschluss weg“ mit den nächsten Schritten. Die Erinnerung kommt, und im Logbuch zählt er. Trägt man den neuen Flug um 21:30 ein, gelten **beide**: zwei Gratis-Plätze, zwei Flüge im Logbuch. Ist nur die Rückreise eingetragen oder liegt mehr als ein Tag dazwischen, stimmt alles.
  **Wie oft:** jede Reise, die innerhalb von 24 Stunden wieder über denselben Umsteigeort führt, sobald der Anschluss auf dem Rückweg reißt; bei Geschäftsreisen nicht ungewöhnlich. **Ursache:** `Plan.lost` und `Plan.tooShort` (S`Reise.swift`) zählen auch den Flug vom Morgen als Zubringer, obwohl man von dort längst weitergeflogen ist. `Journey` kennt diese Regel schon (`left`, `feeders`). **Lösung:** dieselbe Bedingung in `lost` und `tooShort`. Nachgerechnet, 50 Tests grün. **Test:** um 20:30 `.stranded(Hamburg–Frankfurt, next: Frankfurt–Wien)`; mit neuem Flug `replacedBy` gesetzt, `Plan.used` um 5:00 = 4.

## Klein
| ID | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| X4 (alt, Rest von W3/W4) | Ersatz landet nach dem Abflug von LH 400, umgebucht nach **Newark** statt JFK: Der Start zeigt „gestrandet“, auch während man acht Stunden im neuen Flug sitzt. War der erste Flug nur verspätet, stimmt es. Drei Bedingungen zugleich, darum klein. `overland`: `loose` schließt Flüge aus, deren Zubringer der verspätete Ersatz ist | Zubringer, die selbst Ersatz sind, dort nicht mitzählen (nachgerechnet) | um 15:00 `.next` = Flug nach Newark |
| X5 (alt, Rest von W4) | Ersatz nach Köln landet erst **nach** dem Abflug des Anschlusses ab Frankfurt: Der Start nennt trotzdem diesen Anschluss, das Logbuch zählt ihn, auch neben einem neu eingetragenen. `arrivals` gibt über 100 km „unbekannt“ zurück | endet der Ersatz am Nachbarflughafen und landet nach dem Abflug, ist der Anschluss sicher weg | an 10:24, Anschluss 9:30: nicht in `Plan.flown`, nie `.next` |
| X6 (Rest von W9) | Mit dem Zug zum Anschluss: Während des ganzen Flugs steht rot „Anschluss gefährdet“ (vorher „unterwegs“). „Mitgeflogen: Ja“ lässt sich erst nach der Landung sagen, und auch ein schon gesetztes Ja nimmt den Hinweis nicht weg (`Plan.risk`, S`FlightData.swift:132`, fragt nicht nach `flew`) | `risk` bei `flew == true` leer; Zeile „Mit … geflogen“ ab dem Abflug zeigen | `flew = true`: `risk` = nil |

## Eigenes Vergleichsmodell
Ein Reisender wird Schritt für Schritt simuliert (Ort und Uhr); eingetragen wird nur, was ein Nutzer einträgt, auf dem Weg der App (`lostFlight`, `replace`, `relink`). 16 Strecken, auch über die Datumsgrenze (Los Angeles–Sydney, Wien–Tokio–Honolulu); Ausfall, Verspätung oder Vorverlegung auf jedem Teil, auch auf dem Rückweg und beim Ersatz; Ersatz auf der Strecke, über andere Orte, ab oder zu Nachbarflughäfen, gleich ans Ziel, Zug; Wiederholung nach 1 bis 7 Tagen.
| 5.375 Reisen, betroffene Reisen | Lauf 15 | Lauf 16 | mit den Lösungen zu X1, X3, X4 |
|---|---|---|---|
| Start falsch, während man fliegt | 530 | 68 | 50 |
| Start falsch am Boden | 885 | 104 | 81 |
| Erinnerung an fremden Flug / fehlt | 669 / 4 | 154 / 8 | 146 / 1 |
| Logbuch zu viel / fehlt | 319 / 18 | 103 / 10 | 108 / 0 |
| Plätze falsch (ohne Zug) | 532 | 158 | 99 |

Das Modell stört viel öfter als der Alltag; die Zahlen vergleichen die Stände und sagen nicht, wie oft es vorkommt. Der Rest danach: angesehen wurden rund 27 Reisen, fast alle mit Nachbarflughafen und verpasstem Anschluss zugleich (X5) oder mit zwei bis vier Störungen hintereinander; kein weiterer alltäglicher Fall. Reisen mit Zug sind beim Start am Boden nicht bewertet, weil die App davon nichts weiß.
**Warum das Modell des Bauers X1 bis X3 nicht fand:** Es ist richtig gerechnet (878 weitere Reisen mit anderer Startzahl: 0 Abweichungen), kennt aber keinen Nachbarflughafen mit Weiterflug und Rückreise am selben Tag, verspätet nur den Hinweg und ruft nach einer Verspätung `relink` nicht auf, wie es das Blatt tut. Seine vier Lockerungen sind vertretbar und verdecken keinen dieser Fehler.

## Gewöhnliche Reisen, Rechte, „Offen“, Tests, Lauf
- **Gewöhnliche Reisen unverändert:** 5.414 Reisen ohne jede Störung und 3.224 mit Verspätung ohne verpassten Anschluss: Start, Plätze, Erinnerungen, Liste und Logbuch Zeichen für Zeichen wie in Lauf 15.
- **Fluggastrechte unverändert:** 3.995 gestörte Reisen, Betrag, Frage und zugehörige Flüge je Flug gleich wie in Lauf 15. Zu viel verspricht nur X2, und das schon vorher.
- **„Offen“ bestanden:** Die Frage „Mitflug angeben“ kommt nur nach einem Ausfall oder gerissenen Anschluss ohne Ersatz. Tagesreise: drei Zeilen, ein Ja genügt für alle. Rückflug eine Woche später: nur eine Frage. Ankunft oder „Ersatzflug: Ja“ eingetragen: keine. Texte in allen 8 Sprachen vorhanden, vorher schon im Gebrauch.
- **Gleiche Aussage überall:** Start, Plätze, Erinnerungen, Logbuch und Flugseite lesen `Journey`. Einen Sperrbildschirm und ein Widget hat diese Fassung nicht (kein ActivityKit, kein WidgetKit im App-Ordner), dort gibt es nichts zu vergleichen.
- **8 Sprachen:** je 480 Texte, gleiche Schlüssel, keiner fehlt; `check_strings.py` OK. `C617.1` steht in `Resources/PrivacyInfo.xcprivacy`.
- **Tests:** 193 → 204 (10 in `Runde16Tests`, 1 in `ReisemodellTests`), keiner entfernt, keine alte Testdatei geändert. Schwach ist nur die erste Prüfung in `testNextTripOnTheSameRouteIsNoReplacement`: Außer bei 30 Minuten vergleicht sie einen Wert der App mit einem anderen Wert der App; die Zeile danach prüft richtig.
- **Lauf:** CI 52163255593 selbst gelesen: grün, 204 Tests, 0 Fehler, `TEST SUCCEEDED`. App-Ordner (`27855b902`) und `Packages` (`c7631cc2e`) des gebauten Stands `d1e4fcf26` gleichen `3d287cbf9` genau; abweichend sind nur vier Lauf-Dateien (`.github`, `scripts`). Kern-Tests übersprungen, Kern unverändert. Tempo unter Linux: 500 Flüge, Start und Logbuch je rund 1 ms; auf einem iPhone nicht gemessen.
- **Wartet auf Fotos (Lauf 52169958691, noch in der Warteschlange):** 104 „Anschluss weg“ trotz Ersatz, 105 zweiter Umweg-Flug annulliert, 106 Ersatz ab München mit OS 87 darunter, 107 Logbuch mit „Mitflug angeben“, 108 Flugseite mit „Mit LH 400 geflogen“. Dort auch zu sehen: ob „Mitflug angeben“ in langen Sprachen und bei größter Schrift passt; dafür gibt es bisher kein eigenes Foto.
- **Nicht prüfbar:** Bedienung, VoiceOver, Kauf, Kamera, Mitteilungen am iPhone. **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen.

# Startbahn – 28.12., Funktion nach Lauf 17
Avinota, `6f7595e9c` gegen `3d287cbf9` (Lauf 16) · Pfade ab `Apps/Startbahn/`, S = `Sources/`, V = `Sources/Views/`. Die echten Regeldateien beider Stände liefen unter Linux (Swift 6.0.3, SwiftData-Markierung entfernt) mit eigenen festen Reisen, dem Vergleichsmodell aus Lauf 16 und einer neuen Geldprobe. Oberfläche am Quelltext gelesen, nichts bedient. Uhrzeiten sind Wiener Zeit.

**Urteil: NICHT BESTANDEN, nur wegen Y1 (mittel, Geld).** X1 bis X6 sind behoben, gewöhnliche Reisen sind unverändert. Y1 ist alt und das Spiegelbild von X2: Diesmal nimmt „Rechte“ den Flug von **gestern** als Ersatz und nennt nur die Hälfte. Die Regel aus `REISEREGEL.md` gilt also noch nicht überall. Außerdem steht der Mac-Bau aus.

## X1 bis X6
| Punkt | Ergebnis | Eigene Reisen |
|---|---|---|
| X1 Rückflug im Ersatzweg | bestanden | München–Heathrow aus, Ersatz nach Gatwick oder Stansted, weiter nach Edinburgh, am nächsten Tag zurück; ebenso New York mit kurzer Rückkehr: alle vier Flüge, Erinnerungen und Logbuch richtig. Rest: Y5 |
| X2 Flug von morgen | bestanden, wenn beide Reisen schon eingetragen sind | 30 Minuten bis 5 Stunden Verspätung, Rückweg mit Umstieg und direkt: nichts verknüpft, statt 250 € die Frage „Mitgeflogen?“. Reste: Y2, Y3 |
| X3 Rückweg verpasst | bestanden | Anschluss abends weg, neuer am selben Abend oder nächsten Morgen; beide Anschlüsse am selben Tag weg; Rückflug aus und Ersatz zu spät: Start, Plätze, Logbuch richtig |
| X4 Newark statt JFK | bestanden | mit Rückreise ab Newark: während des Flugs steht der neue Flug da |
| X5 Nachbarflughafen zu spät | bestanden | Stuttgart statt Frankfurt; Köln an 8:00: Anschluss 9:00 sicher weg, 9:36 Frage, ab 10:12 zählt er |
| X6 „gefährdet“ im Flug | Regel bestanden, Zeile nur gelesen | S`FlightData.swift:133`, V`FlightDetailView.swift:115`. Kein Übersetzungsfehler zu sehen |

## Mittel
- **Y1 (alt): Fällt heute ein Flug aus, den man gestern schon einmal flog, nennt „Rechte“ sofort die Hälfte, gerechnet mit dem Flug von gestern.** Ablauf: gestern Wien–Frankfurt und zurück, heute dasselbe. Der Flug um 7:00 fällt aus (am selben Tag erfahren, Grund Airline). Man antwortet auf „Gab es einen Ersatzflug?“ mit „Ja, ich trage die Ankunft ein“. Das Blatt für die Ankunft öffnet sich **nicht**, stattdessen steht da „125 €, halbiert (Ersatz kam bald an)“. Kam man fünf Stunden später an, stehen 250 € zu. Der Fall enthält den Flug von gestern, und dessen Seite nennt auch 125 €. Ebenso beim Rückflug, bei „nicht mitgenommen“, und wenn der Ersatz nach Köln ging und eingetragen ist. Wien–Madrid: 200 statt 400 €, Frankfurt–New York: 300 statt 600 €.
  **Richtig ist es**, wenn der Ersatz auf derselben Strecke eingetragen ist, wenn man die Ankunft selbst über „Ändern“ einträgt (dann 250 €) oder wenn die Reise einen Umstieg hat (dann fragt die App).
  **Wie oft:** nur bei derselben Strecke an zwei Tagen hintereinander (Pendler, Messe), dort aber bei jedem Ausfall mit Ersatz auf dem normalen Weg der App, sogar ohne Umstieg. So häufig wie X2. Mittel, weil ein berechtigter Betrag still halbiert wird. **Ursache:** `Plan.replacement` (S`Reise.swift`) sucht zwei Tage vor **und** nach dem Ausfall; `Plan.startsAnew` prüft nur Flüge danach. S`Faelle.swift:270-281` übernimmt das ungeprüft. `Journey.returned` kennt den Fall davor schon, darum stimmt der Start. Weil damit eine Ankunft „bekannt“ ist (minus 24 Stunden), öffnet V`RightsView.swift:604` das Blatt nicht. **Lösung:** in `standIn` und `detour` keinen früheren Flug nehmen, wenn man danach und vor dem Ausfall wieder am Abflugort ankam, oder wenn er lange vorher landete. Nachgerechnet: überall die Frage statt des Betrags, 71 Tests grün, in der Geldprobe kein fremder Flug mehr. Achtung bei der Grenze: Mit zwölf Stunden wird auch ein echter Ersatz vom Vorabend (17:00 statt 7:00) zur Frage; die Rückkehr zuerst prüfen und die Grenze etwas weiter ziehen. **Test:** Reise oben, `rerouted = true`: Betrag 0, `input.arrivalDelayMinutes == nil`, Fall ohne den Flug von gestern; mit Ankunft fünf Stunden später 250 €; Ersatz vom Vorabend bleibt Teil des Falls.

## Klein
| ID | Ablauf und Beleg | Lösung | Test |
|---|---|---|---|
| Y2 (Rest von X2) | Erst die Verspätung von heute eintragen (45 Minuten, Umstieg knapp geschafft), **danach** die Reise von morgen, und davon den Anschlussflug zuerst oder nur ihn: Er gilt als neuer Anschluss von heute, „Rechte“ nennt 250 €. In der richtigen Reihenfolge stimmt es. Es löst sich, sobald man an einem der Flüge etwas ändert oder die Ankunft über „Ändern“ einträgt. `lostFlight` ohne `known` kennt den Kalendertag nicht, obwohl Regel 7 ihn nennt. Klein, weil ein einzelner Flug am nächsten Tag meist wirklich der neue ist | nach jedem Eintragen `relink` aufrufen (V`AddFlightView.swift:315`); bei knappem Umstieg und anderem Tag nur fragen | Verspätung, dann Anschluss von morgen, dann Zubringer von morgen: `replacedBy == nil` |
| Y3 (Rest von X2) | Zubringer heute aus, „Mitgeflogen: Nein“ beim Anschluss, Rückflug heute **direkt** (Hamburg–Wien), morgen dieselbe Reise: Der Anschluss wird mit dem von morgen verknüpft, nach der Antwort zum Aufenthalt 250 € mit dessen Ankunft. `startsAnew` lässt bei ausgefallenem Zubringer nur einen Flug vom Ziel zum Abflugort gelten, nicht den direkten Heimflug. Vier Bedingungen zugleich, und bei Ausfall am selben Tag ist der Betrag meist trotzdem richtig | jeder Abflug vom Ziel, den man antrat, beweist die Ankunft dort | `answerFlew(false)`: `replacedBy == nil` |
| Y4 (neu) | Tagesreise ganz ausgefallen (hin **und** zurück), beides auf morgen verschoben und eingetragen, „Ersatzflug: Ja“: Bisher standen 250 € da, jetzt fragt die App noch einmal nach Ersatz oder Ankunft. Trägt man die Ankunft ein, stimmt der Betrag. `startsAnew` zählt auch einen ausgefallenen Rückflug als Rückkehr, gegen den eigenen Satz „Fiel der Flug dazwischen aus, ist man noch dort“ | ausgefallene und verpasste Flüge in `startsAnew` nicht als Rückkehr zählen | beide aus, beide morgen: Fall = Ausfall und Flug von morgen, 250 € |
| Y5 (alt) | Wien–Paris CDG aus, Ersatz nach Orly, weiter nach Nizza und abends über Orly zurück: Der Start springt zum letzten Flug, zwei Flüge ohne Erinnerung. `Plan.ways` hält Orly für das „spätere Ziel“. Braucht Hin- und Rückweg über zwei Flughäfen derselben Stadt | ein späteres Ziel nur, wenn es weiter weg liegt als das erste | Start um 11:00 = Flug nach Nizza |

## Die eine Regel gegen den Quelltext
Sie gilt bei Anschluss weg, Umstieg zu kurz, Verknüpfen, „Mitgeflogen“, „gefährdet“ und in `Journey`. **Sie gilt nicht:** rückwärts bei „Rechte“ (Y1); beim Eintragen ohne Kalendertag (Y2); für ausgefallene Rückflüge (Y4); und in der zweiten Schleife von `Instead` (S`Faelle.swift:255-267`, Ersatz kam nach dem Anschluss an): Dort zählt ein Flug derselben Strecke bis zu zwei Tage später ohne Prüfung, auch nach einem Flug vom Ziel zurück. Der Betrag stimmte in allen gerechneten Reisen, nur der falsche Flug steht im Fall; klein, mit Y1 beheben. `undecided`, `doubted` und `landing` fragen die Regel ebenfalls nicht, lösen aber nur Fragen aus. Der Satz „bei Rechte überall dort, wo die App selbst einen Ersatz sucht“ stimmt darum noch nicht.

## Reste des Bauers, eingeordnet
- **Drei lange Störungsketten im Logbuch (Nr. 1719, 3389, 6197):** klein. Vier und mehr Störungen hintereinander, änderbar, ohne Geld.
- **Wien–Graz aus, Ersatz nach Klagenfurt:** klein. Bis zur geplanten Ankunft steht der ausgefallene Flug da, danach der neue; mit „Ersatzflug: Ja“ sofort der neue. Erinnerung, Plätze und Logbuch stimmen durchgehend. Keine falsche Aussage.
- **Mehr Fragen nach Bahnfahrten:** kein Mangel. In meiner Stichprobe 285 statt 113 von 40.598 stark gestörten Reisen, dafür 62 statt 787 falsche Logbuch-Einträge. Die Frage kommt nur nach einem Ausfall ohne eingetragenen Ersatz und ist mit einem Tippen beantwortet.

## Zahlen
| 40.598 Reisen (Startzahl 23), betroffen | Lauf 16 | Lauf 17 |
|---|---|---|
| Start falsch im Flug / am Boden | 550 / 847 | 50 / 124 |
| Erinnerung fremd / fehlt | 1.259 / 52 | 478 / 7 |
| Logbuch zu viel / fehlt | 787 / 84 | 62 / 25 |
| Plätze falsch, ohne Zug / mit Zug | 1.231 / 1.050 | 116 / 938 |

- **Gewöhnliche Reisen:** 17.931 ohne Störung Zeichen für Zeichen gleich, auch bei „Rechte“. Nur verspätet: 387 von 15.278 anders, alle mit verpasstem Anschluss.
- **Geldprobe (neu):** 13.529 gestörte Reisen, alle Fragen der App wahrheitsgemäß beantwortet, Betrag mit der wirklichen Ankunft verglichen. Kein berechtigter Betrag fiel gegenüber Lauf 16 weg, neu zu hoch ist keiner. Beträge mit einem Flug aus einer fremden Reise: 23 → 15 Fälle, mit der Lösung zu Y1 keiner. Die übrigen Abweichungen kommen vom Vergleich: Ersatz flog mehr als eine Stunde früher ab (dann steht die Hälfte zu), der Ersatz war selbst drei Stunden zu spät, oder der Flug ging wegen einer anderen Reise verloren.
- **„Kein Betrag geändert“ (Bericht des Bauers) stimmt am Ende der Fragen, nicht davor:** In 28 meiner Zwischenstände wird aus einem Betrag erst eine Frage, in 10 umgekehrt.

## Tests, Sprachen, Lauf
- 204 → 225 Tests (21 neu in `Tests/Runde17Tests.swift`), keiner entfernt. Einzige geänderte alte Zeile (`Runde16Tests.swift:47`) ist strenger. Unter Linux 71 Tests der Runden 13 bis 17 und des Modells grün; am alten Stand sind 19 der 21 neuen rot, wie berichtet. Y1 deckt kein Test ab.
- `check_strings.py`: Übersetzungen OK, keine neuen Texte. `C617.1` vorhanden. Kern unverändert.
- **CI 52194586572 (`4e6f45eb7`, App-Ordner und Kern gleich `6f7595e9c`): noch kein Ergebnis.** Übersetzungen und Proxy grün, der App-Bau wartet auf einen Mac. Bis dahin ist die Übersetzung für das iPhone nicht belegt.
- **Wartet auf Fotos:** Lauf 52194585496 in der Warteschlange; 104 bis 108 und die Zeile „Mit … geflogen“ während des Flugs.
- **Nicht prüfbar:** Bedienung, VoiceOver, Kauf, Kamera, Mitteilungen am iPhone. **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen.

# Startbahn – 28.12., Funktion nach Lauf 18
Stand `095fd29aa` gegen `6f7595e9c`. Umfang: nur Y1 bis Y5 und neue Fehler darin. Gerechnet unter Linux mit den echten Quelldateien, die Oberfläche nur gelesen.

**Urteil: BESTANDEN bei der Funktion, kein Mangel ab mittel.** Vier kleine Punkte, davon N1 neu durch Lauf 18 und zuerst zu beheben. Der App-Bau in der CI hat noch kein Ergebnis.

## Y1 bis Y5
| Punkt | Ergebnis | Beleg (eigene Reisen) |
|---|---|---|
| Y1 Flug von gestern als Ersatz | behoben | Hin und zurück gestern, heute Ausfall, „Ja“: kein Betrag mehr, das Ankunftsblatt darf öffnen (`arrivalDelayMinutes == nil`), fünf Stunden später 250 €. Auch Madrid, New York, Ersatz nach Köln. Echter Vorabend-Ersatz bleibt im Fall |
| Y2 Flug von morgen nach der Verspätung eingetragen | behoben | Anschluss von morgen zuerst eingetragen, dann der Zubringer: nichts verknüpft, statt 250 € die Frage „Mitgeflogen?“ |
| Y3 „Nein“ und direkter Heimflug | behoben | kein Flug von morgen im Fall |
| Y4 ganze Tagesreise verschoben | behoben beim Hinflug | 250 € nach der Ankunft. Nebenwirkung: N1 |
| Y5 CDG/ORY | behoben | Start zeigt alle vier Flüge, 4 statt 2 Erinnerungen und Plätze |
| Zweite Schleife in `Instead` | behoben | gelesen, Regel steht jetzt dort |

## Die Fragen des Koordinators
- **„Kein Anspruch“ beim Rückflug (Nr. 7500, 18768): vertretbar, nicht mittel.** Beide Male fiel der Hinflug aus, der Ersatz kam erst nach dem Abflug des Rückflugs an. Dieser flog planmäßig, der Gast war nicht am Flughafen. Hin- und Rückflug zählen auch in einer Buchung getrennt (EuGH C-173/07); ein so verpasster Flug ist keine Nichtbeförderung (BGH Xa ZR 78/08). Das Geld für den Hinflug steht daneben (250 und 400 €). Die Überschrift sagt „Voraussichtlich“. Einen Anspruch gäbe es, wenn die Airline den Rückflug strich oder die Mitnahme ablehnte (EuGH C-238/22); dafür hat die App eigene Angaben. Vorher stand bei einer Buchung „kein Anspruch“ für den ersten und „prüfen lassen“ für den zweiten Teil desselben Rückflugs. Die Urteile kenne ich nur aus Zusammenfassungen, nicht im Volltext: gehört in die juristische Prüfung der Texte. Der Text dazu ist falsch gewählt: N3.
- **18 Stunden:** im Alltag richtig, sobald der Rückflug von gestern eingetragen ist. Rest: N2.
- **Unter 6 Stunden:** kein falscher Betrag gefunden. Neuer Flug 1 Stunde nach dem knappen Anschluss, über Mitternacht: kein Geld; 5,5 Stunden: 250 € („Grund offen“), wie bei 7 Stunden. Zwei eigene Flüge derselben Strecke so dicht hintereinander kommen praktisch nicht vor.
- **100 km:** kein falscher Betrag, höchstens eine Frage mehr. Echte Umstiege zwischen so nahen Orten gibt es kaum (Lanzarote–Fuerteventura 60 km: Ersatz direkt nach Fuerteventura wird nicht erkannt, die App fragt).
- **Y4, Hinflug 250 € und Rückflug mit Frage: vertretbar.** Der Rückflug nennt nie einen falschen Betrag. Der Bericht ist hier ungenau: Sind die Ankünfte der neuen Flüge eingetragen, steht beim alten Rückflug dauerhaft „prüfen lassen“, keine Frage. Wie in Lauf 17.
- **Neu genannter Betrag bei 2:24 Stunden Verspätung:** richtig. Bis 1.500 km wird nur bis 2 Stunden halbiert.

## Klein
| ID | Ablauf und Beleg | Häufigkeit | Lösung | Test |
|---|---|---|---|---|
| N1 (neu) | Heute fallen Hin- **und** Rückflug aus (Streik), man kommt noch heute mit einem Ersatz an, der nicht eingetragen ist. Morgen ist dieselbe Reise geplant und schon eingetragen. Nach „Ja, ich trage die Ankunft ein“ öffnet sich das Blatt für den Flug von **morgen**; die Ankunft von heute passt dort nicht und wird nicht übernommen. Ist der Flug von morgen geflogen, stehen 250 € da (Madrid 400 €), auch wenn der Ersatz heute nur eine Stunde später kam und nichts zusteht. Lauf 17 fragte richtig nach der Ankunft von heute. Abhilfe für den Nutzer: Ankunft beim ausgefallenen Flug über „Ändern“. Gleiche Ursache: Ein Ersatz über Amsterdam ist eingetragen, trotzdem nimmt die App den Flug von morgen (Startzahl 101, Nr. 19154) | selten: beide Flüge eines Tages weg, am selben Tag ersetzt, Ersatz nicht eingetragen, morgen dieselbe Strecke. Darum nicht mittel | Liegt ein ausgefallener Rückflug dazwischen und ist der Flug von morgen an einem anderen Kalendertag, nicht annehmen, sondern nach der Ankunft beim ausgefallenen Flug fragen (V`RightsView.swift:604` mit `subject`). Kostet bei Y4 eine Antwort, dafür nie ein falscher Betrag | beide aus, morgen dieselbe Reise, „Ja“: Blatt für den ausgefallenen Flug, Ankunft +1 Stunde: kein Betrag |
| N2 (alt) | Gestern 17 oder 18 Uhr Wien–Frankfurt, mit dem Zug zurück, heute 7 Uhr dieselbe Strecke fällt aus: 125 € **ohne eine Frage**, gerechnet mit dem Flug von gestern; 250 € können zustehen. Bei 17 Stunden Abstand kommt zuerst die Frage, nach „Ja“ wieder 125 € | sehr selten: Rückweg ohne Flug und über Nacht | bei einem Flug vom Vortag ohne Antwort immer erst fragen | 13 und 14 Stunden vorher, `rerouted == nil`: Betrag 0 |
| N3 (alt, jetzt öfter sichtbar) | Verpasster Rückflug mit Umstieg in einer Buchung: „Bei getrennter Buchung zählt nur der Flug davor“ und darunter „laut Ihrer Angabe eine Buchung“. Widerspricht sich (S`RightsCase.swift:165`) | bei jedem so verpassten Rückflug mit Umstieg | eigener Satz: Rückflug zählt getrennt vom Hinflug, das Geld steht beim Hinflug | Fall mit zwei Flügen, erster verpasst: nicht `rights.missedAlone` |
| N4 (neu) | Rückflug abends aus, zwei Tage später fällt auch der Hinflug aus, der Rückflug von dort gilt als Ersatz: 250 €. Dieselbe Ursache wie N1 | sehr selten | mit N1 | wie N1 |

## Zahlen
| | Lauf 17 | Lauf 18 |
|---|---|---|
| Geldprobe Startzahl 7 (13.529 Reisen): Betrag mit fremdem Flug / zu hoch / fehlt still | 15 / 254 / 133 | 0 / 248 / 135 |
| Startzahl 101, neu (16.838): zu hoch / fehlt still | 287 / 154 | 283 / 154 |
| Startzahl 2027, neu (16.835): zu hoch / fehlt still | 282 / 167 | 280 / 166 |
| **Neue Pendlerprobe** (zwei bis vier Tage dieselbe Strecke, 10 % der Wege gestört): falsche Beträge und still fehlende | 3.652 | 449 |
| davon in Lauf 18 neu dazugekommen, fast alle N1/N4 | – | 219 |
| Vergleichsmodell, Startzahl 77, neu (8.043 Reisen) | – | gleich, nur Logbuchfrage nach Zug 52 → 53 |

- In den Zeilen „zu hoch“ stecken weiter die bekannten Abweichungen des Vergleichs (Ersatz flog über eine Stunde früher ab). Die in Lauf 18 neu still fehlenden Beträge (Startzahlen 101 und 2027) sind alle verpasste Rückflüge wie Nr. 7500.
- Der Zufall in der Pendlerprobe stört weit öfter als das Leben; sie vergleicht zwei Stände und ist keine Häufigkeit im Alltag.
- Zahlen des Bauers zur Geldprobe bestätigt (15 → 0, 248, 133 → 135).

## Tests, Sprachen, Lauf
- 225 → 239 Tests, 14 neu, keiner entfernt oder abgeschwächt (`ReisemodellTests` trägt nur über `Plan.add` ein). 85 Tests der Runden 13 bis 18 und des Modells unter Linux grün; am alten Stand sind 12 der 14 neuen rot, wie berichtet. N1 deckt kein Test ab.
- `check_strings.py`: Übersetzungen OK, keine neuen Texte. Kern unverändert.
- **CI 52202255281 (`d232c899d`, App-Ordner und Kern gleich `095fd29aa`): noch kein Ergebnis.** Übersetzungen und Proxy grün, „App bauen (Startbahn)“ wartet auf einen Mac. Bis dahin ist die Übersetzung für das iPhone nicht belegt; an der einen geänderten Zeile in V`AddFlightView.swift` ist kein Fehler zu sehen.
- **Nicht prüfbar:** Bedienung am iPhone, auch das Blatt aus N1 (nur aus dem Quelltext abgeleitet). **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen.

# Startbahn – 28.12., Nachprüfung Lauf 19
Stand `a14a8a6c5e4cc99a8e49875ce407de8295ad87b9` gegen `095fd29aa`. Umfang: N1 bis N4, die geänderte Erwartung zu Y4, die Logik von E5 und E6. Gerechnet unter Linux mit den echten Quelldateien; Ansichten nur gelesen, Aussehen nicht bewertet.

**Urteil: BESTANDEN bei der Funktion, kein Mangel ab mittel.** N1, N3 und N4 sind behoben, N2 zum Teil. Der App-Bau in der CI hat noch kein Ergebnis.

## N1 bis N4
| Punkt | Ergebnis | Beleg (eigene Reisen) |
|---|---|---|
| N1 Ankunft beim Flug von morgen | behoben | Hin- und Rückflug heute aus, morgen dieselbe Reise, „Ja“: Das Blatt gilt jetzt dem ausgefallenen Flug von heute. Ersatz +1 Stunde: kein Betrag, +5 Stunden: 250 €. Der Flug von morgen bleibt ohne Betrag, und der Start zeigt ihn weiter. Umweg über Amsterdam (Nr. 19154) stimmt |
| N2 Flug von gestern, zurück mit dem Zug | zum Teil | 9, 13 und 14 Stunden vorher ohne Antwort: jetzt die Frage statt 125 €. Nach „Ja“ weiter 125 € mit dem Flug von gestern, ohne Frage nach der Ankunft. Der Bauer nennt das selbst |
| N3 widersprüchlicher Text | behoben | eigener Satz bei mehreren Flügen, in 8 Sprachen vorhanden |
| N4 Rückflug zwei Tage später | behoben | gelesen und durch den neuen Test belegt; in der Pendlerprobe nicht mehr aufgetreten |

## Die Fragen des Koordinators
- **`testWholeDayTripMovedToTomorrow`: berechtigt geändert, nicht abgeschwächt.** Der alte Test verlangte 250 € bei genau den Einträgen, die auch N1 hat. Ob morgen der Ersatz oder die nächste Reise ist, steht nirgends. Der neue prüft mehr: erst 0 € und keine Ankunft, dann mit eingetragener Ankunft derselbe Fall und dieselben 250 €. Preis: eine Antwort mehr, wenn wirklich verschoben wurde.
- **Verlorene Fragen: keine gefunden. Zu viele: nein.** In der Pendlerprobe sinkt „prüfen lassen“ von 125 auf 60, „Gab es einen Ersatzflug?“ bleibt bei 70 → 67. Ein echter Ersatz am nächsten Tag ohne eingetragenen Rückflug wird weiter ohne Zusatzfrage erkannt.
- **E5, Rat nach der Landung: richtig.** Frankfurt, Tokio–Los Angeles, Istanbul über Mitternacht: erscheint erst nach der Landung, nennt die richtigen Minuten und endet mit dem Abflug. Neuer Abflug des Anschlusses zählt in beide Richtungen: später (Zeit reicht) nichts, 12 Minuten früher entsprechend weniger. Die eingetragene wirkliche Landung zählt. Nichts bei „Mitgeflogen: Ja“, bei ausgefallenem Anschluss und bei einem Umstieg, der schon im Plan so kurz war.
- **E6, nie eine vergangene Losfahrzeit: richtig.** 30 Minuten vorverlegt, um 4:00: kein „Losfahren rückt auf 03:48“ mehr, um 3:00 steht es da. Ebenso Boarding. Verspätung unterwegs, über Mitternacht später und auf den Vortag vorverlegt stimmen; New York rechnet in Ortszeit. Das Blatt bekommt die Uhr der Seite, die jede Minute nachrückt.

## Klein
| ID | Ablauf und Beleg | Häufigkeit | Lösung | Test |
|---|---|---|---|---|
| N2 (Rest) | gestern 17 Uhr hin, mit dem Zug zurück, heute 7 Uhr aus, „Ja“: 125 €, 250 € können zustehen | sehr selten | bei einem Flug vom Vortag nach „Ja“ die Ankunft erfragen | `rerouted = true`, Flug 14 Stunden vorher: Ankunft offen |
| N5 (alt, seit Lauf 18) | Rückweg mit Umstieg an zwei Tagen hintereinander gestört, der Ersatz fliegt direkt nach Hause: Der gestrichene Anschluss von morgen gerät in den Fall von heute. Je nach Antworten 250 oder 400 € zu viel oder „kein Anspruch“ zu Unrecht (Pendlerprobe Startzahl 99: Nr. 586, 769, 19474). Einfacher Nachbau mit zwei Störungen rechnet richtig | 12 falsche Beträge und 11 fehlende in zwei Pendlerproben mit je 60.000 Versuchen, bei 10 % gestörten Wegen | in `Plan.detour` nur die Anschlüsse derselben Reise als „übersprungen“ zählen | Nr. 586: Fall ohne den Flug von morgen |

## Zahlen
| | Lauf 18 | Lauf 19 |
|---|---|---|
| Startzahl 7: zu hoch / fehlt still | 248 / 135 | gleich, Reise für Reise |
| Startzahl 101: zu hoch / fehlt still / fremder Flug bei richtigem Betrag | 283 / 154 / 2 | 283 / 153 / 0 |
| Startzahl 2027: zu hoch / fehlt still | 280 / 166 | gleich, Reise für Reise |
| Pendlerprobe Startzahl 99: falsche und still fehlende Beträge | 449 | 267 |
| Pendlerprobe Startzahl 5151, neu | 476 | 277 |

- Rest der Pendlerprobe: 521 von 533 zu hohen Beträgen sind Reisen, bei denen am ersten Tag **kein Rückflug eingetragen** ist (zurück mit dem Zug). Dann sieht der Flug vom nächsten Tag aus wie der Ersatz, und meist ist er es. Das kann die App nicht wissen; kein Mangel. Die übrigen 12 sind Ketten mit Störungen an zwei Tagen hintereinander, meist nach dem Muster N5.
- Neu zu hoch gegenüber Lauf 18 ist in den fünf Proben genau eine Reise (Startzahl 99, Nr. 3190: Flüge von zwei Tagen in einem Fall, 250 € auch beim zweiten Tag, sechs Ausfälle in drei Tagen). Eine weitere fragt jetzt, statt den Betrag zu nennen (Startzahl 5151, Nr. 36914). Beides kein Alltag, mit N5 mitprüfen.
- Die Pendlerprobe des Bauers (0 zu hoch) ist eine andere und enthält diese Zugfahrten offenbar nicht; seine Zahlen zu Startzahl 101 und 2027 stammen aus kleineren Läufen. Kein Widerspruch.

## Tests, Ansichten, Lauf
- 239 → 249 Tests, 10 neu, keiner entfernt. 94 Tests der Runden 13 bis 19 und des Modells unter Linux grün; am alten Stand sind 7 der neuen rot, der achte (`testShiftNeverRecommendsThePast`) lief dort mit der neuen Funktion und zählt nicht. Der Bordkarten-Test braucht das iPhone. Die Anpassungen in `WirkungTests` (Knopftexte, Uhr) sind berechtigt.
- Ansichten gelesen: kein Typfehler zu sehen, Schreibweise der geänderten Dateien maschinell geprüft. Keine entfernten Texte mehr in Gebrauch. `check_strings.py`: Übersetzungen OK. Kern unverändert.
- Schreiben mit Lücken: „Als gefordert markieren“ gibt es dort erst nach dem Kopieren des vollständigen Textes, wie berichtet; auf der Fallseite bleibt der Knopf.
- **CI 52208071722 (`d977efac6`, App-Ordner und Kern gleich `a14a8a6c5`): noch kein Ergebnis.** Übersetzungen und Proxy grün, „App bauen (Startbahn)“ wartet auf einen Mac. Bis dahin ist die Übersetzung für das iPhone nicht belegt.
- **Nicht prüfbar:** Bedienung am iPhone. **Braucht den Inhaber:** Rechte-Texte juristisch prüfen lassen, auch den neuen Satz zu N3.
