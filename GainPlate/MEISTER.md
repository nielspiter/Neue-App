# GainPlate (Kalorama): Meisterentwurf

Leitidee: **Dein Tag auf einem Teller.** Jede Mahlzeit ist ein Stück aus ihrem eigenen Foto, so groß wie ihre Kalorien.
Der Teller trägt Einstieg, Kamera, Ergebnis, Heute, Fortschritt und Bezahlseite.
Dateien: `entwurf.html`, `bilder/`, `tafel.png`, Quellen in `arbeit/` (alles neu bauen: `bash arbeit/los.sh`). Schrift im Bild Inter Display, in der App SF Pro.

**Stand nach den Urteilen der Runde 2 (gilt, wo es unten anders steht):** Zielkapsel zartgrün mit grünem Rand und dem Wort „Ziel“. Laufender Tag ohne Ring: 1 pt Kante und blauer Punkt. Tagesergebnis immer mit Zeichen (Haken, Pfeil hoch, Pfeil runter). 02 Teller 260. 03 zwei Zeilen Datenschutz, „Mehr“ öffnet den vollen Text. 04 „ca. 38 g Eiweiß“, 3/4 und 1/2 größer. 05 Wochen in Zeitfolge mit Wochentagen. 07 Namen auf dem Teller, Verlauf über der Leiste. 08 vier Punkte, Teller, Rücknahme über Profil „Datenschutz“; alle Angaben stehen unter „Ganz genau“. Vorige Bilder: `runde2/`.

Runde 2 (Runde 1 samt Urteilen liegt in `runde1/`). Es lagen zwei Urteile vor, `pruefer3.md` gab es nicht.

## Drei-Sekunden-Satz je Seite
| Bild | Satz |
|---|---|
| 01 Einstieg | Jede Mahlzeit wird ein Stück, grüner Rand heißt Zielbereich. |
| 02 Heute | Mir fehlen 890 kcal, das geplante Abendessen reicht dafür. |
| 03 Kamera | Teller in den Kreis, abdrücken. |
| 04 Ergebnis | Etwa 600 kcal; mit einer Antwort wird es genauer. |
| 05 Fortschritt | 3 von 4 Tagen dieser Woche passen, das Gewicht steigt. |
| 06 Bezahlseite | Das Foto wird das Stück, das den Tag voll macht; heute 0 €. |
| 07, 07b, 07c größte Schrift | Wie 02: Teller, dann Liste mit Namen, dann Woche. |
| 08, 08b | Das geht hinaus, das nicht, ich kann zurück. |

## Bedeutungen
- Voller Kreis = obere Grenze 3.000 kcal, Winkel = kcal / obere Grenze × 360°.
- Rand grün = im Zielbereich, bernstein = darüber, grau = nicht erreicht oder läuft noch. **Grün erscheint nirgends vorher.** Der offene Zielbogen ist ein leerer Umriss (#8E9AB3, 2 pt). Bei darüber und darunter steht das Wort oder die gezählte Zeile dabei.
- Gestrichelt und blass = geplant. Blassblau = Speise ohne Foto. Blau = antippen oder gewählt, dazu der heutige Tag und die Gewichtskurve.
- 06 zeigt das Ende des Einrastens: Rand grün, weil das Stück den Tag auf 2.760 kcal bringt.

## Farben und Maße
Grund #F5F7FA, Karte #FFF, Tinte #111A33, Nebentext #56607A, Blau #2447D6, blass #E9EEFD, Grün Rand #22A05A, Grün Schrift #1B7440, Bernstein #E8A020, offen #8E9AB3. Seitenrand 20, Kopfknöpfe 44, Hauptknopf 56, Wahlknöpfe 46, Teller 349 / 283 / 164 / 250, Woche 42 (Heute), 46 und 44 (Fortschritt). Fließtext 17/22, klein 13/17, große Zahl 64 dünn, größte Schrift 53/60.

## Bewegung
Auslösen: Kreis zieht sich zum Stück zusammen (0,45 s). Eintragen: Stück gleitet in den Teller (0,35 s), dann zählt die Zahl. Zielbereich erreicht: der leere Bogen füllt sich grün und läuft einmal um den Rand (0,6 s). „Bewegung reduzieren“: nur Überblenden.

## Am Code geprüft
| Punkt | Befund und Fundstelle |
|---|---|
| Öl | Keine Vorauswahl: `MealResultView.swift` Z. 69 `fat` leer, Z. 71 `.open`. Offen, „Nein“ und „Weiß nicht“ rechnen 0 dazu, „Etwas“ 45 kcal / 5 g, „Viel“ 90 kcal / 10 g (`Estimate.swift` Z. 314 ff., MealResultView Z. 135). Offen oder „Weiß nicht“ = Stufe niedrig, 0,65 bis 1,4 (Z. 15 und `tier`), also **390 bis 840 kcal**; nach Antwort 0,77 bis 1,23. Runde 1 zeigte fälschlich 460 bis 740. |
| Kamerasatz | `text.consent.short` wörtlich: beginnt mit dem Einheitssatz `priv9.sentence` und nennt die gerundeten offenen Tageswerte. „Mehr dazu“ (`text.consent.more`) öffnet den vollen Satz aus `Z2CapturePrivacy.line`. Der heutige volle Satz nennt die Tageswerte NICHT, dort ergänzen. |
| Widerruf | Profil › Daten (`gp26.group.data`) › Export und Sicherung (`np13.row.data`), dort „Zustimmung zurücknehmen“ (`Z2ConsentSection`, `NewProfileView.swift` Z. 65 und 998). „Plan › App und Daten“ gilt nur für die alte Oberfläche und fällt weg. |
| Zielspanne | `gp300.range.band`, Satz `gp374.planned.reaches.dinner`. |
| Woche | Laufender Tag zählt erst, wenn er vorbei ist (`gp309.intro.text`), daher 3 von 4. Gezählte Zeile: `gp374.level.*`. |
| 5 / 8 Schätzungen | `PremiumRules.swift` `trialDailyCap`, `dailyCap`; 8 ist eine feste Grenze, daher „bis 8“ statt „etwa 8“. |
| Erinnerung | `Reminders.trialReminderDay` = Tag 12, ab 18.12. der 30.12. Abbuchung 1.1.2027. |

## Änderungen im Code
| Seite | Datei | Änderung |
|---|---|---|
| Teller | `Views/Z2PlateRing.swift` (`band`, `goalWord`) | Offener Bogen als Umriss, klein grauer Rand; „Ziel“ entfällt. |
| 01, 06 | `Views/Z2PaywallHero.swift` (`meals`), `WelcomeDemo.swift` | Beispiel 680, 460, 1.020, 600 kcal; Fotos oats, toast, bowl, tofu. Text wie im Bild. |
| 02 | `Views/NewTodayView.swift`, `Z2IntakeCard`, `Z2PlateDayView` | Teller 283, Spanne und Plansatz unter der Zahl, erste Zeile der Liste ganz sichtbar. |
| 03 | Kern `Capture/CaptureView.swift`, nur per Einstellung, Standard bleibt | Sucher 3:4 mit Rundung 18, Kreis 356; darunter Fotos, Auslöser, Strichcode, Datenschutz. |
| 04 | `Views/MealResultView.swift` (`fatCard`, `unknownButton`, `eatenRow`) | Vier Knöpfe ohne Vorauswahl. Frage „Kam noch Öl, Butter oder Soße dazu?“, weil die App zur Schätzung hinzurechnet. |
| 05 | `Views/NewProgressView.swift` (`auswahlContent`), `Z2KcalBandWeekCard`, `Z2MonthLevelsCard` | Sieben Teller Mo bis So in einer Reihe, darunter Gewicht und die zwei Wochen davor. |
| 06 | Kern `Paywall/PaywallView.swift` (`briefPage`) | „pro Jahr“ am Preis, drei gleiche Abstände mit Datum und Betrag (bei „Monatlich“ 8,99 €). |
| 07 | wie 02 | Liste mit Namen direkt unter dem Teller, dann Geplant, Nährwerte, Woche untereinander. |
| 08 | Kern `Safety/AIConsent.swift`, Texte `kern.consent.*` | Fünf kurze Punkte, „Ganz genau“ aufklappbar und nach Was, An wen, Wozu gegliedert. Alle Angaben bleiben. |

Fotos: größere, unverfälschte Ausschnitte aus den Originalen der App-Familie (`arbeit/fotos.py`, Lizenzen in `qa/beispielfotos/*/LIZENZEN.md`, alle gemeinfrei/CC0). Neu statt Linsensuppe ohne Foto: `demo-chicken`, 600 kcal wie bisher. Keine Spiegelung, keine Verlängerung. Diese Ausschnitte müssen in `Resources/DemoPhotos` ersetzt und `ScreenshotPlateDay.swift` angepasst werden.

## Prüfung
Vier Durchgänge. `arbeit/messen.js` (Rand, Überlappung, Kontrast 4,5:1, Tippflächen 44 pt) und `messen2` (Kontrast am Bildpunkt auf Fotos): kein echter Fehler. Gemeldet bleiben nur Zeilenkästen (03 „Mehr dazu“ im selben Absatz, 07 „890“) und Text hinter der Leiste.
Beim Bau 44 × 44 Tippfläche geben: „Ändern“, „Mehr dazu“, Fußverweise der Bezahlseite.

## Offen
1. **Bestehender Fehler im Rechtstext:** `kern.consent.details` nennt nur 1280 Pixel; Speisekarte, Packung und Rezept gehen mit 2048 hinaus (`PhotoModes.swift` Z. 60, `ImagePrep.swift` Z. 15). Im Entwurf richtiggestellt.
2. Der gekürzte und gegliederte Zustimmungstext braucht in allen Sprachen eine Gegenlesung; Texttests anpassen.
3. Curry, Hähnchen und Salat sind im Original klein: nur für kleine Teller verwenden.
4. Dunkelmodus ist nicht gezeichnet. Preise sind Platzhalter aus `Recipe.swift`.
