# PlanDuo: Meisterentwurf
Vorlage `entwurf.html` (alle Werte aus dem einen Objekt `D`, heute = Do, 28. Januar 2027, 9:41), `bilder/` (sieben Seiten), `zusatz/` (leeres Anfragefeld, Treffen), Ausgabe: `quelle/szenen.py`, dann `node quelle/render.js` (misst Abschneiden, Überlappung, Kontrast 4,5, Tippflächen 44; zuletzt ohne Befund).

## Die Regel, die alle Seiten trägt
Ein Platz ist frei. **Gestrichelt = frei, halb gefüllt = angefragt (beim Schreiben halb und noch gestrichelt), voll = zugesagt.** Der rechte Kreis sind immer Sie. Das gilt jetzt auch im Bild: Das zweite Ding ist nur Linie, solange der Platz frei ist, und wird bei der Zusage farbig (Kamera in 04). Jade = Bedienung und Ihr Platz.

## Satz je Seite
| Seite | Satz | die eine große Stelle |
|---|---|---|
| 01 Einstieg | Jemand hat etwas vor, der zweite Stuhl ist frei. | Tisch mit leerem Stuhl, Kreise 150 |
| 02 Woche | Heute Abend können Sie mitkommen. | nächster Plan, Uhrzeit 40 |
| 03 Anfrage | Ein Satz, und Ihr Platz füllt sich. | Kreise 120, halb gefüllt |
| 04 Zusage | Samstag mit Mara. | beide Gesichter, Kreise 170, beide Kameras farbig |
| 05 Anfragen | Zwei möchten mit in den Park. | zwei Porträts 168 nebeneinander |
| 06 Plus | Statt bei zwei bei allen fünf Plänen anfragen, aber noch nicht zu kaufen. | die fünf Pläne dieser Woche |
| 07 größte Schrift | Heute 19:30 Lesung, mitkommen. | Knopf im ersten Blick |

## Maße (Rand 20, 393 breit)
- 01: Bild 0 bis 440 randlos, auch hinter der Statusleiste. Kreise 150, 58 % über der Bildkante. Titel 38/43 ab 526, Text 19/27, Knopf 54 ab 733.
- 02: Titel 60, Beispielzeile 96, Tagesleiste 126 (74 hoch), Bild 216 bis 402 (Ecken 20), Kreise 96 ab links 34, Uhrzeit 40/300 rechtsbündig, Titel 22, Knopf 48 ab 519, Zeilen ab 589 und 680: Bild 112×72 (Ecken 18), mein Kreis 36 bei (4, 42), Text ab 148.
- 03: Bild 252 randlos, runde Knöpfe 44 weiß bei 20 und 329, Titel 28 ab 320, Feld 74 (Linie 1,5 Jade, Ecken 22), 14 Abstand, Knopf 54 ab 706.
- 04: Bild 410, Kreise 170, Titel 38, Zeile 19, Knopf 683, zweiter Knopf ohne Fläche 44 hoch.
- 05: Planzeile 104×76, Zwischentitel 24, zwei Spalten 168 mit 17 Abstand, Porträt 168 ab 302, Knöpfe 48 ab 664, darunter „Nein, danke“ 44. Ab drei Anfragen rollt die Reihe waagrecht (Spalte 168, dritte sichtbar angeschnitten); eine Anfrage: Porträt 168, Text daneben.
- 06: Titel 34/39, fünf Streifen 66×156, Abstand 6, Kreise 52 halb gefüllt, Klammerlinien 2 pt (ink = gratis, Jade = dazu), Knopf 728, Fußlinks 44 hoch.
- 07: Fließtext 53/62, Titel 53/60, Knopf 88 hoch, Kreise 96. Reihenfolge: Titel, Kreise mit Zeit, Plan, Knopf, Person, Beispielhinweis, Ort, danach Tagesleiste und weitere Pläne. Rollt; der Anschnitt unten zeigt das.
- Farben unverändert (`Palette`). Neu: Text im halb gefüllten Kreis #005448 (Kontrast über 4,5).

## Bewegung
- 03: Der Kreis füllt sich beim Schreiben bis zur Hälfte (gibt es: `DuoCircles.draft`).
- 04: Rechter Kreis gleitet heran und füllt sich, 0,5 s (gibt es). Neu: Gleichzeitig blendet das Bild von „ein Ding leer“ auf „beide voll“ über, danach einmal `Haptics.success()`. „Bewegung reduzieren“: sofort Endbild.

## Änderungen gegenüber dem Code
| Datei | Änderung |
|---|---|
| `PlaceScene.swift` | `PlaceScene`/`DuoPicture` bekommen `agreed` (lädt `ort-<ort>-<licht>-voll`) und `bleed` (randlos, hinter der Statusleiste). `WelcomeHero`: Bild 440 statt 150, drei Zeilen mit Trennlinien entfallen, dafür ein Satz. |
| Assets | Neue Fassungen „hoch“ und „voll“ aus `quelle/szenen.py`; vor dem Bau für alle zehn Orte und drei Lichter ausgeben. Gezeichnet sind hier nur die gezeigten Ausschnitte. |
| Kern, Begrüßung | `onboardingHero` steht im Kern innerhalb des Rands und vor dem Titel. Randloses Bild braucht einen Einhänger für eine ganze eigene Seite; ohne ihn Bild 353 breit mit Ecken 20, sonst gleich. |
| `WeekView.swift` | `DayBar.dots`: je Plan ein Kreis 14 (mein Platz) statt Kreispaar mit „+1“; ab vier Plänen drei Kreise und „+n“. `PlanRow`: Ortsbild mit meinem Kreis statt zwei Porträtkreisen, „mit Sophie, 29“. Zeile „noch … frei“ nur noch auf 03; ohne freie Anfrage steht `apply.none` weiter unter dem Knopf. Größte Schrift: Titel „Woche“ (`tab.plans`), Tagesleiste nach dem ersten Plan. |
| `PlanDetailView.swift` | Bild randlos, Feld und Knopf getrennt statt in einem Rahmen. Hausregeln, Pause und Melden bleiben. |
| `AgreedView.swift` | Bild und Kreise groß, „Mara schreiben“ öffnet `meetPath = [meeting.id]`, „Zum Treffen“ als zweiter Knopf. |
| `RequestsView.swift` | `RequestBlock` als Spalte, Porträt weiter antippbar (Steckbrief). „Ihre Anfragen“ mit Zählung folgt darunter, wenn es welche gibt (rollt). |
| `PlusView.swift` | nur Zweig `!sells`: Aufbau wie 06, Knopf schließt die Seite. Beim Verkaufsstart ersetzt die Preiswahl mit Kaufknopf Zeile, Preise und diesen Knopf. Zahl der Streifen = `Quota.plusApplications`; Orte aus den Plänen der Woche, bei weniger als fünf Plänen Titel „Fünf Anfragen pro Woche.“ und Beispielorte. |
| `Typo`/`TextRole.cap` | Obergrenzen body 44, title 50 auf 53; `Typo.fitting` verkleinert nur, wenn das längste Wort nicht passt. |
| `SampleContent.seedScreenshots` | Eigenes Foto ist da (`-shotPhotos`). Anfrage an Sophie erst nach dem Senden, deshalb 2 frei. Anfrage an Mara ist neun Tage alt und zählt nicht. |
Neue Texte in allen acht Sprachen: Einstiegssatz, „Mara hat zugesagt. Schreiben Sie kurz, woran man Sie erkennt.“, „Sie sagen einer Person zu, der anderen wird abgesagt.“ (ab drei: „allen anderen“), Texte auf 06.

## Geprüft am Code
- Verkauf aus: `Recipe.swift` `plusIsForSale = false`; deshalb kein Kaufknopf, „Noch nicht zu kaufen“ gleich unter dem Titel, „Geplante Preise“.
- Gratis 2 Anfragen je Woche und 1 Plan, Plus 5 und 3, Foto-Rat gratis 1 im Monat: `Rules.swift`, `Quota`. Anfragen nur an Beispiele: `SampleContent.swift`.
- Preise 59,99 € und 9,99 €: `Recipe.swift`, `SubscriptionConfig`; 59,99 / 12 = 5,00 €. Keine Probezeit (`trialDays: 0`), deshalb keine gezeichnet.
- Foto-Rat prüft nur Licht, Schärfe, Erkennbarkeit: `advice.footer`. Rückfrage 2 Std. nach Beginn: `CheckIn.after`.
- Eigener Plan Sonntag 14:00: `seedScreenshots` (BAU.md nennt noch 17:00, veraltet).

## Befunde aus geraet4.md
1. Zusage als Höhepunkt, Flohmarkt groß, „Mara schreiben“ als Hauptknopf: 04.
2. Wochenleiste, klare Anzahl: 02, ein Kreis je Plan, kein „+1“.
3. Grauer Knopf und Feld verschmelzen: getrennt, zwei Satzanfänge antippbar: `zusatz/03b`. Satzanfänge stehen dort ohne Tipp ins Feld; sie weichen, sobald Text da ist.
4. Lampenschirm oben abgeschnitten: Bild 01 zeigt Lampe samt Kabel. Titel, Grau und Rand im Einstieg auf `Palette` und 20 pt ziehen.
5. 32, Trennpunkt am Zeilenende: Bei größter Schrift Plan und Zeit als zwei Zeilen, nie mit „·“ verbunden.
6. Markise endet knapp unter der Bildkante: Dach hat jetzt einen Holm und Himmel darüber. Alle Markt-Bilder neu ausgeben.
7. Maras Nachricht mit Treffpunkt ist zurück: `zusatz/05b-treffen`.
