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

