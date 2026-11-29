# Soll-Konzept: Wandklar

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 72 von 100 (genau 72,3, nur am Code gemessen)

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · kein Bildschirmfoto vorhanden

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 50,9 von 100** (bisher: 72) · Teil A 17,1 (18 von 42) · Teil B 12,5 (5 von 8) · Eigenes Soll 21,2 (17 von 32)

Nicht voll erfüllte Sperrpunkte: A1, A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Es gibt kein einziges Bildschirmfoto. Alles, was nur „laut Code“ erfüllt war, zählt deshalb als teilweise; A19 ist offen.
2. Falsche Datenschutz-Aussage: „Fotos und Messwerte bleiben auf deinem iPhone“ (`home.privacy`). Das Foto geht an die KI, dazu Angaben zu Wohnung und Empfindlichkeit. A17 offen.
3. Wochenabo angelegt (`wandklar.premium.weekly`).


Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Wandklar“.

**Wichtig:** Für Wandklar gibt es noch **keine Bildschirmfotos** in `docs/screenshots/` (die Liste
`Apps/Wandklar/screenshots.txt` ist vorbereitet, die Fotos fehlen). Alles hier ist nur am Code geprüft. Es gab
keinen Rundgang im Simulator (Stufe 1) und keine Testfotos gegen die KI (Stufe 2). Was nur am Bild zu prüfen wäre,
ist „nicht prüfbar“ und zählt 0. Die Punktzahl ist deshalb unsicherer als bei Apps mit Fotos.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Wandklar.md` (13 Apps, 21 Funktionen). N5: 7 von 9 Muss-Funktionen ganz.

- **Neu aus dem Vergleich:** Rund ein Dutzend fast gleicher Schimmel-Erkenner (Artname, „giftig“, Wochenabo), alle
  winzig. Zwei kleine deutsche Apps machen je einen unserer Bausteine sehr gut: „Soll ich lüften?“ und
  „Luftfeuchtigkeit - Taupunkt“.
- **Übernehmen (Muss):** immer eine zweite mögliche Erklärung (P2); Wochenabo streichen; „Black mould“ aus der
  KI-Anweisung nehmen; falschen Datenschutz-Satz berichtigen.
- **Übernehmen (Kür):** Messgerät fotografieren statt abtippen; Zeile „Jetzt lüften bringt etwas / nichts“; Satz
  „Bleib in diesem Raum unter … %“; fehlendes Foto gezielt erbitten (Vorbild RepairLens); Mängelanzeige als ein Dokument.
- **Vorsprung:** Ursache statt Art, Verlauf mit Wachstum, feste Grenze zum Fachbetrieb, Mängelanzeige, Erinnerung.
- **Weglassen:** Artname und Giftigkeit, Trefferquote in Prozent, KI-Gespräch, Werbung, Produkt-Tipps.

## 1. Für wen und wofür (ein Satz)

Für Mieter und Eigentümer in Deutschland, Österreich und der Schweiz, die einen Fleck an Wand oder Decke entdeckt
haben und wissen wollen: Was ist das wahrscheinlich, woher kommt die Feuchte, was tue ich jetzt, und wie melde ich
es dem Vermieter richtig.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Mold Finder AI (4,8 bei 112 Bewertungen, US) | Tägliche Gratis-Scans, Verlauf, PDF-Bericht für Versicherung oder Vermieter | Wochenabo (4,99 $), Werbung, nur Englisch und US-Sicht; rät die Schimmelart |
| tado° Schimmelindex (Bewertung nicht geöffnet, vorläufig) | Warnt vor dem Schimmel, Ampel je Raum, seriös | Braucht tado-Heizkörperregler; misst Raumluft, nicht die Wand; kein Foto |
| Mold Identifier, Allegro (5,0 bei nur 3 Bewertungen, vorläufig) | Risiko-Ampel, Schutzkleidung, Sammlungen je Raum | Praktisch keine Nutzer, Wochenabo |

Eine deutsche App mit „Fleck fotografieren und Mängelanzeige an den Vermieter“ wurde nicht gefunden. Kritische
Nutzerstimmen und Reddit fehlen im Marktbericht; die Schwächen stammen vor allem aus einem Fachratgeber.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Fotoverlauf je Stelle mit Datum und Vorher-Nachher-Vergleich | Stelle öffnen: Fotos mit Datum, Vergleich, Kurve der Fläche | erfüllt (laut Code). `SpotDetailView.swift`, `Rules.swift` (`Growth`, erst ab 20 % Unterschied) |
| P2 | Klare Ampel plus „so sicher bin ich“ plus „das könnte es stattdessen sein“ | Befund zeigt Dringlichkeit, Sicherheitsstufe und mindestens eine andere mögliche Erklärung (z. B. Salzausblühung statt Schimmel) | teilweise. Dringlichkeit in drei Stufen und Sicherheits-Marke vorhanden (`FindingResultView.swift` Zeile 142). Für die Art des Flecks nennt die App nur eine Antwort, keine Alternative |
| P3 | Sofort-Schritte mit Schutz (Handschuhe, Maske, was man lassen soll) | Karte „Heute tun“, Anleitung mit Schutz, Liste „Bitte nicht“ | erfüllt (laut Code). `proxy/src/recipes/mold.ts`, `FindingResultView.swift` |
| P4 | Klare Grenze zum Fachbetrieb: ab 0,5 m², bei empfindlichen Personen, bei Leck | Die App entscheidet das selbst, auch gegen die KI | erfüllt. `Rules.swift`, 14 Tests in `WandklarTests.swift` |
| P5 | Erste Einschätzung gratis, vor jeder Bezahlseite | Rundgang ohne Kauf bis zum Befund | erfüllt (laut Code). 3 Gratis-Befunde, direkt zur Kamera (`Recipe.swift`) |
| P6 | Erinnerung zur Nachkontrolle | Nach dem Speichern ist eine Mitteilung zum Wieder-Fotografieren geplant | erfüllt (laut Code). `FindingResultView.swift` Zeilen 277 bis 279 |
| P7 | „Keine medizinische Beratung, keine Rechtsberatung“ am Befund und an der Mängelanzeige | Sätze stehen an beiden Stellen | erfüllt. `result.health.legal`, `result.tenant.legal`, `letter.legal` |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ursache statt Art: Fragen zur Lage führen zur wahrscheinlichen Feuchtequelle | Neun Ja/Nein-Fragen, Ergebnis verschiebt sich auf dem Gerät | erfüllt. `CauseCheck.swift`, `CauseCheckView.swift` |
| V2 | Mängelanzeige als fertiges Schreiben mit Fotos, Datum und Fristsetzung | Ein Dokument (PDF) mit Text, Datum, Frist und den Fotos aus dem Verlauf | teilweise. Text mit erstem Datum, Zahl der Fotos, Größe, Entwicklung und Frist 7/14/21 Tage, in der App änderbar, zum Teilen. Fotos nur einzeln (letztes Foto), kein PDF, kein Briefkopf |
| V3 | Lüftungsplan passend zu Haushalt und Jahreszeit, dazu eigene Hygrometer-Werte | Plan mit Erinnerungen; Messwert ergibt Taupunkt und Feuchte an kalter Ecke | erfüllt (laut Code). `Planner.swift`, `Climate.swift`, `AirView.swift` |
| V4 | Deutsch, Monats- und Jahrespreis ohne Wochenabo | Bezahlseite ohne Wochenpreis | offen. Wochenabo ist eingerichtet (`wandklar.premium.weekly`, 2,49 €). Genau das nennt der Marktbericht das Erkennungszeichen der Billig-Klone |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Schimmelart oder Giftigkeit aus dem Foto behaupten | Kein Artname, kein „schwarzer Schimmel“ im Titel | teilweise. Im Antwortformat gibt es kein Feld für die Art. Aber die KI-Anweisung gibt als Beispiel-Titel selbst „Black mould in the outer wall corner“ vor (`mold.ts`). Nicht mit Testfotos geprüft |
| F2 | Angst als Verkaufsargument | Ton des Befunds und der Bezahlseite | erfüllt. Anweisung „calm and honest“, Bezahlseite sachlich („Alles andere bleibt auch ohne Abo frei“) |
| F3 | Vermittlung von Sanierern oder Testkits als versteckte Einnahme | Keine Links zu Firmen oder Produkten | erfüllt. Nichts dergleichen im Code |
| F4 | Rechtsberatung vortäuschen | Mängelanzeige heißt Muster, Verweis auf Mieterverein | erfüllt. `letter.legal` |
| F5 | Falsche Genauigkeit | Fläche und Ursachen als Bereich oder grobe Stufe, nicht als genaue Zahl | teilweise. Fläche ist als „geschätzt“ markiert und hat einen Alltagsvergleich. Aber Ursachen stehen in genauen Prozent, und die höchste Sicherheitsstufe heißt „Sehr sicher“ |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **24,8** (26 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B6, 20 Punkte): **15,0**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **32,5** (16 Punkte, je 2,5; erfüllt 11, teilweise 4, offen 1)
- **Summe: 72,3.** Grundniveau 70 knapp erreicht, Einreichen ab 85.
- Offene Pflichtpunkte: P2 teilweise.

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | erfüllt | Nach drei Seiten direkt zur Kamera (`entry: .straightToScan`), 3 Gratis-Befunde (`ScanFlow.swift`). Rundgang steht aus |
| A2 Preis früh genannt | offen | Vor der Bezahlseite steht nirgends ein Preis |
| A3 ⛔ Bezahlseite vollständig | teilweise | Laut Code: Preis, Zeitraum, Testtage, Schließen oben links, Wiederherstellen (`PaywallView.swift`). Kein Abbuchungstag als Datum. Kein Foto der Bezahlseite |
| A4 ⛔ Preis ehrlich | teilweise | Jahresabo vorausgewählt, kein zweites Angebot. Aber Wochenabo wird angeboten, und ohne Testphase zeigt die Jahreszeile „nur … pro Woche“. Kein Foto |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur die drei Abos |
| A6 Kündigen im Profil erklärt | teilweise | „Abo verwalten“ nur bei aktivem Abo, keine Erklärung (`CoreSettingsView.swift`) |
| A7 Spanne und Sicherheitsstufe | teilweise | Sicherheitsstufe ja. Fläche als eine Zahl, Ursachen in genauen Prozent |
| A8 Begründung je Aussage | erfüllt | „Woran erkannt“ (`finding.look`), Grund der wichtigsten Ursache, Grund für „Fachleute nötig“ |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Befunde werden je Stelle gespeichert; Schwankung wird beim Vergleich abgefangen (20 %). Stabilität der KI nicht gemessen |
| A10 Schlechte Fotos abgelehnt | teilweise | „Hier ist keine Wandstelle zu sehen“, zählt nicht. Unscharfe Fotos nicht geprüft |
| A11 Ergänzen und korrigieren | teilweise | Ursachen-Check, Beschreibung vor dem Foto, Text der Mängelanzeige änderbar. Art und Fläche lassen sich nicht berichtigen |
| A12 ⛔ Nicht mehr behaupten als das Foto hergibt | teilweise | Starke Regeln und Hinweise („keine Garantie und kein Gutachten“). Aber „Sehr sicher“ als Stufe, Beispiel „Black mould“ in der KI-Anweisung. Fallen-Fotos (Salzausblühung, Schatten) nicht geprüft |
| A13 Quelle und Stand | teilweise | Umweltbundesamt wird bei der 0,5-m²-Grenze genannt, „geschätzt“ ist markiert. Kein Stand, kein Link |
| A14 Konkreter nächster Schritt | erfüllt | „Heute tun“, Datum der Nachkontrolle, Fahrplan je Stelle |
| A15 Verlauf, Vergleich, Erinnerung | erfüllt (laut Code) | Fotoverlauf, Vorher/Jetzt, Kurve, Erinnerung |
| A16 Mehr als ChatGPT | erfüllt | Regeln, Ursachen-Check, Taupunkt und Lüftungsplan rechnet das Gerät; Mängelanzeige wird in der App gebaut (`CauseCheckView.swift`, `LetterView`) |
| A17 Datenschutz-Satz, Export frei | teilweise | Mängelanzeige und Foto frei teilbar. Aber kein Datenschutz-Satz vor dem ersten Foto (Begrüßung ohne; der Satz steht erst auf der Startseite und sagt „Fotos bleiben auf deinem iPhone“, obwohl sie zur Auswertung gesendet werden) |
| A21 ⛔ Zustimmung vor dem ersten Foto | offen | Kein Zustimmungs-Bildschirm. Datenschutzseite nennt den Dienst (`docs/wandklar/privacy.html`) |
| A18 Fragebogen kurz und nützlich | erfüllt | Zwei Fragen (Miete oder Eigentum, empfindliche Personen), beide steuern Regeln und Hinweise |
| A19 ⛔ Technik sauber | nicht prüfbar (0) | Keine Bildschirmfotos, kein Stufe-1-Bericht. DE und EN sind als Dateien vorhanden |
| A20 ⛔ Eigenständig, Schutz | erfüllt | Eigene Zeile in `docs/VARIANTEN.md`, Abgrenzung zu Handfest in `APP.md`, Gesundheits-Hinweis eingeschaltet, keine Bewertung von Menschen |

### Teil B (B6) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B6.1 Foto, deutsches Fachwissen und fertiges Schriftstück | erfüllt | Foto, Regeln nach Umweltbundesamt, Mängelanzeige |
| B6.2 Regeln aus geprüften Tabellen mit Stand und „bitte selbst prüfen“ | teilweise | Feste Regeln in `Rules.swift` mit Quelle; ohne Stand-Datum, und die Fristen der Mängelanzeige ohne Hinweis zum Selbst-Prüfen |
| B6.3 Fristen und Werte auf dem Gerät rechnen | erfüllt | Grenze, Dringlichkeit, Frist der Mängelanzeige, Taupunkt: alles auf dem Gerät |
| B6.4 Tägliche Gratis-Auswertungen statt harter Schranke | teilweise | 3 Gratis-Befunde insgesamt; Nachkontrollen zählen mit. Der gratis versprochene Fotoverlauf endet damit praktisch nach drei Fotos |

## 7. Nächste Runde: die fünf wirksamsten Änderungen

In der App:
1. Bildschirmfotos erzeugen und Stufe 1 laufen lassen; vorher ist A19 nicht zu bewerten (A19, alle „laut Code“-Punkte).
2. Befund ehrlicher machen: „Das könnte es stattdessen sein“ mit Unterscheidungsmerkmal, Ursachen als „wahrscheinlich / möglich / eher nicht“ statt Prozent, „Sehr sicher“ streichen, Beispiel „Black mould“ aus der KI-Anweisung nehmen (P2, F1, F5, A7, A12).
3. Mängelanzeige als PDF mit allen Fotos, Daten und Briefkopf; frei auch ohne Abo (V2, B6.1).
4. Nachkontrollen einer gespeicherten Stelle nicht auf die Gratis-Zahl anrechnen oder täglich eine Auswertung frei geben; Datenschutz-Satz in die Begrüßung und richtig formulieren; Stand-Datum der Regeln zeigen (B6.4, A17, A13, B6.2).

Wunsch an den Kern:
5. Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (A21). Außerdem: kein Wochenabo, Abbuchungstag als Datum, „so kündigst du“ im Profil, Preis schon in der Begrüßung (A2, A3, A4, A6, V4). Weiter offen aus `APP.md`: Vorher-Foto halb durchsichtig in der Kamera.

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 72,3 | Erste Messung, nur am Code, noch nichts geändert |
