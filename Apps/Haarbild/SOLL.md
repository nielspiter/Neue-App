# Soll-Konzept: Haarbild

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: **77,3 von 100** (Selbsteinschätzung beim Bau, noch ohne Zweitprüfung;
4 Sperrpunkte nicht voll erfüllt)

Quelle der Marktdaten: `docs/branche/03-koerper-aussehen.md`, Abschnitt „Haarbild“ und „Gruppenübergreifende Lehren“.
Zahlen stammen aus dem US-Store; der deutsche Store ist nicht geprüft.

Hinweis zum Ist-Stand: Bewertet am Code beim ersten Bau. Bildschirmfotos, Rundgang-Roboter (Stufe 1) und
KI-Testfotos (Stufe 2) stehen noch aus; eine unabhängige Zweitprüfung sollte die Punkte bestätigen.

## 1. Für wen und wofür (ein Satz)

Für Erwachsene, die lichter werdendes Haar oder ihre Kopfhaut ruhig beobachten wollen: alle 4 Wochen drei Fotos unter
gleichen Bedingungen, ehrlicher Vergleich je Zone, Stufe als Schätzung und eine kleine Pflege-Routine, ohne Medikamente
zu empfehlen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Hair Loss AI therapy & scanner (4,4 Sterne, 236 Bewertungen) | Verlaufskurven, Pflegeroutine, Behandlungen mit Start und Ende | Teuer, Wochen-Abo; Klinik-Verzeichnis wirkt wie Vermittlung |
| Regrow AI (4,3 Sterne, 45 Bewertungen) | Zeitstrahl, Vergleich nebeneinander, Erinnerungen | Dünne, allgemeine Einschätzung („cash grab“); tägliche Scans |
| HairHero / HairSnap (2 Bewertungen) | Norwood mit Begründung, Verlauf, Serien | Praktisch ohne Nutzer |

Größte Lücke laut Bericht: wirklich vergleichbare Aufnahmen und ehrliche Aussage, wenn sich nichts geändert hat.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Feste Aufnahmepunkte mit Vorlage vom letzten Mal | Vor der Kamera: drei Zonen (Ansatz, Oberkopf, Wirbel) mit den letzten Fotos und fünf Regeln | **teilweise.** Vorlage-Seite `CaptureGuideSheet.swift` mit letzten Fotos und Regeln; das letzte Foto liegt aber nicht halb durchsichtig im Kamerabild (Kern-Wunsch) |
| P2 | Vergleich nebeneinander und Zeitstrahl | Zeitreise: Überblenden und nebeneinander, Kurve je Zone | **erfüllt.** `TimelineScreen.swift`, `PlanScreen.swift` |
| P3 | Erinnerung im gewählten Takt (4/6/8 Wochen), nicht täglich | Mitteilung am Tag des nächsten Checks | **erfüllt.** Einmalige Erinnerung am Termin, nach jedem Check neu gesetzt (`ProfileScreen.swift`, `HairResultView.swift`); Hinweis bei Check nach weniger als 2 Wochen |
| P4 | Behandlungen festhalten (was, seit wann) | Fahrplan: Liste mit Start/Ende, Linie im Verlauf | **erfüllt.** `Treatment`, `PlanScreen.swift`; wird der KI als Kontext mitgegeben |
| P5 | Begründung zu jeder Einschätzung | Satz je Zone, Muster-Satz, Stufen-Erklärung | **erfüllt.** `hair.ts`, `HairResultView.swift` |
| P6 | Erstes Ergebnis kostenlos und vollständig, Bezahlseite erst danach | Rundgang bis zum Ergebnis ohne Bezahlseite | **erfüllt.** Einstieg „Plan, dann App“, 2 Gratis-Checks |

## 4. Vorsprung (zwei bis vier Punkte, sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Warnung, wenn zwei Fotos nicht vergleichbar sind (Licht, Winkel, nasses Haar) | Ergebnis zeigt „Nur bedingt vergleichbar“ mit Tipp | **erfüllt (Code), Test steht aus.** Feld `comparable` im Rezept |
| V2 | Norwood/Ludwig als „ähnelt Stufe 2–3“ mit Schaubild, nicht als Diagnose; auch Frauen-Muster | Stufen-Leiste mit Spanne, Ludwig I–III | **erfüllt.** `StageScale` |
| V3 | Ehrlich „gleich geblieben“, unter einem Punkt keine Veränderung behaupten | Trend-Anzeige „gleich“; Anweisung an die KI | **erfüllt.** `HairMath.trend`, `hair.ts` |
| V4 | Kein Wochen-Abo, Monats- oder Jahresabo passend zum 4-Wochen-Takt; Fotos nur lokal | Bezahlseite ohne Wochen-Abo | **erfüllt.** `Recipe.swift` (nur Jahr und Monat) |

## 5. Vermeiden (bekannte Fehler der Nische)

„Erfüllt“ heißt: Der Fehler wird vermieden.

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Medikamente, Kliniken, Transplantationen empfehlen | Texte und KI-Antworten | **erfüllt (Anweisung), Test steht aus.** Verbot in `hair.ts`, Hautarzt-Hinweis |
| F2 | Vorhersagen („in 3 Jahren kahl“) | Keine Vorhersage im Ergebnis | **erfüllt.** Nicht vorhanden |
| F3 | Scheingenauer Haar-Wert, der springt | Werte als Schätzung, Trend erst ab 1 Punkt | **teilweise.** Index mit Kommastelle bleibt sichtbar; Stabilität (A9) nicht gemessen |
| F4 | Tägliche Scans, Wochen-Abo | Takt 4/6/8 Wochen, Hinweis bei zu früh | **erfüllt** |
| F5 | Freigabe unter 18+ | Alterstor, Store-Einstufung | **teilweise.** Alterstor 18+ in der App; Store-Einstufung offen |

## 6. Punktzahl

Rechenweg wie in `docs/MESSLATTE.md`: erfüllt 2, teilweise 1, offen 0.

- Allgemeine Messlatte (Teil A, 40 Punkte): **27,6** (29 von 42 Rohpunkten)
- Nische (Teil B3, 20 Punkte): **15,0** (6 von 8)
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **34,7** (26 von 30)
- **Summe: 77,3** (Selbsteinschätzung; Zweitprüfung und Tests können sie senken)
- Offene Sperrpunkte: **A3, A4 (Bezahlseite im Kern, am Foto nicht belegt), A19 (Stufe 1 fehlt), A21 (Zustimmung fehlt im Kern)**

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | 2 Gratis-Checks vor jeder Bezahlseite |
| A2 | erfüllt | Plan-Seite nennt „2 Checks gratis, dann Monats- oder Jahresabo“ (ohne Betrag, der kommt von Apple) |
| A3 ⛔ | teilweise | Kern-Bezahlseite; Abbuchungstag nicht belegt |
| A4 ⛔ | teilweise | Kein Wochen-Abo; am Foto nicht belegt |
| A5 | erfüllt | Nur zwei Abos |
| A6 | teilweise | Kern-Profil |
| A7 | erfüllt | Stufen-Spanne und Sicherheitsstufe |
| A8 | erfüllt | Satz je Zone, Muster, Kopfhaut |
| A9 | teilweise | Gespeichert; Stabilität nicht gemessen |
| A10 | erfüllt | Sieben Ablehnungsgründe, zählt nicht |
| A11 | teilweise | Beschreibungsfeld vor dem Foto; Ergebnis nicht korrigierbar |
| A12 ⛔ | erfüllt | Schätzung, „gleich“ unter 1 Punkt, Vergleichbarkeits-Warnung |
| A13 | teilweise | Als Schätzung gekennzeichnet; Stufen-Texte ohne Quellenangabe |
| A14 | erfüllt | Nächster Termin mit Datum, Routine zum Abhaken |
| A15 | erfüllt | Zeitreise, Kurve, Erinnerung |
| A16 | erfüllt | Termine, Wochen-Routine, Trends und Behandlungs-Zeitraum auf dem Gerät gerechnet |
| A17 | teilweise | Satz vor der Kamera stimmt; kein Export |
| A21 ⛔ | offen | Fehlt im Kern |
| A18 | teilweise | 10 Fragen plus 2 Info-Seiten, alle genutzt |
| A19 ⛔ | teilweise | Nicht geprüft |
| A20 ⛔ | erfüllt | Eigene Variante, 18+, keine Note für den Menschen (nur Haardichte je Zone) |

## Nächste Runde

1. Export aller Checks (PDF für Hautarzt-Termin) ohne Abo (A17, A16).
2. Ergebnis korrigieren („Haar war nass“) und neu einordnen (A11).
3. Kern: Geisterbild im Kamerabild, Zustimmungs-Seite (A21), Bezahlseite mit Abbuchungstag.

## 7. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (Bau) | 2026-11-28 | 77,3 | Erster Bau nach Messlatte 1.1: Behandlungen, Vergleichbarkeits-Warnung, kein Wochen-Abo |
