# Soll-Konzept: Grünteller

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: **ca. 74 von 100** (Grundniveau 70 erreicht; 2 Sperrpunkte offen: A21 Zustimmung fehlt im Kern, A19 noch ohne Rundgang-Roboter)

Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „Grünteller“ und „Gruppenübergreifende Lehren“.

Hinweis zum Ist-Stand: Bewertet wurde der Code. Bildschirmfotos und Rundgang-Roboter (Stufe 1) sowie Testfotos
gegen das Rezept (Stufe 2) stehen für diese App noch aus.

## 1. Für wen und wofür (ein Satz)

Für Menschen ab 16, die vegan leben oder umsteigen: Teller fotografieren und jede Woche sehen, ob Protein, Eisen,
Calcium, Jod, B12 und Omega-3 reichen, und mit konkreten Lebensmitteln die Lücken schließen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Cronometer | 84 Nährstoffe, vertrauenswürdige Daten, sauberes Abo | Kein Foto-Logging, überladen, Video-Werbung, man muss selbst rechnen, was fehlt |
| Allgemeine Foto-Nährstoff-Apps (NutriCam, Intake; ungeprüft) | Foto statt Suchen | Keine vegane Sicht, keine Ergänzungen, keine Wochen-Sicht |
| Vegane Spezial-Apps (Tofu, Plantevo, VegUp; ungeprüft) | Richtige Zielgruppe | Qualität unbekannt; nach Suchbild kein Foto mit Wochen-Lücken |

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Die sechs kritischen Nährstoffe je Teller verständlich, Zahlen auf Wunsch | Ergebnis: Blüte und Balken mit Prozent vom Tagesziel | **erfüllt** (`Views/PlateResultView.swift`, `Views/Components.swift`) |
| P2 | Wochen-Ampel mit klarem „fehlt noch“ | Start: Zahl grüner Lichter, größte Lücke als nächster Schritt | **erfüllt** (`Views/WeekView.swift`, `WeekStatus` in `Nutrition.swift`) |
| P3 | Ergänzungen eintragen (B12 täglich oder wöchentlich, Jod, Algenöl) | Start: Abhaken; Ampel wird grün | **erfüllt** (Tests `testSupplementsCoverTheirNutrient`) |
| P4 | Angereicherte Produkte berücksichtigen | Ergebnis: „Was das Foto nicht sieht“ (Jodsalz, Drink mit Calcium/B12, Leinöl), Beschreibungsfeld vor der Analyse | **erfüllt** (`PlateExtra`) |
| P5 | Korrektur der erkannten Zutaten | Ergebnis: einzelne Zutat ändern oder löschen | **erfüllt.** Falsche Zutat mit Minus entfernen, Werte werden auf dem Gerät neu gerechnet (`PlateMath`); Menge und Angereichertes änderbar. Zutat umbenennen mit Neu-Auswertung fehlt noch |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Konkrete Lücken-Schließer aus einer geprüften Tabelle und aus dem Foto | Einkaufsliste mit Vorschlägen je Lücke; Tausch-Ideen mit „+ x mg“ | **erfüllt** (`GapFoods`, `Views/ShoppingView.swift`) |
| V2 | Eisen klug erklärt (Vitamin C, Kaffee/Tee Abstand) | Ergebnis-Karte „Besser aufnehmen“ | **erfüllt** (Proxy-Rezept `vegan.ts`, `absorption_tip`) |
| V3 | Ruhig und aufgeräumt statt Zahlenwüste | Start zeigt nur sechs Lichter und einen Schritt | **erfüllt** |
| V4 | Wochen-Sicht statt Tages-Hektik, Ausreißer gedeckelt | Ampel = Schnitt der erfassten Tage, Tageswert max. 150 % | **erfüllt** (Test `testDayCapPreventsOneBigDayFromMaskingGaps`) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Scheingenauigkeit bei Jod und B12 | Ergebnis sagt „Schätzung aus den erkannten Zutaten, Jod und B12 kann ein Foto nicht messen“ | **erfüllt** |
| F2 | Diagnose-Sprache („Mangel“) | Texte: „wenig erfasst“, Hinweis auf Blutwerte | **erfüllt** (`light.red` = „Wenig erfasst“, Fahrplan-Schritt Blutwerte) |
| F3 | Belehrender Ton, Vegan-Polizei | Vegan-Check neutral, „bitte prüfen“ | **erfüllt** |
| F4 | Verbindungen versprechen, die brechen (Apple Health) | keine | **erfüllt** |
| F5 | Algen als Jodquelle (zu viel Jod möglich) | KI-Anleitung und Tabelle ohne Algen | **erfüllt** |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **26,7** (28 von 42). Voll: A1, A3, A4, A5, A14, A15, A16, A18, A20.
  Teilweise: A6, A7 (Sicherheitsstufe ja, keine Spanne), A8, A9, A10, A11, A12, A13, A17, A19. Offen: A2 (Preis erst
  auf der Bezahlseite), A21 (Kern).
- Nische (Teil B1, 20 Punkte): **15** (6 von 8). Voll: Nachtragen ohne Foto („Heute nochmal gegessen“), Essstörungs-Hilfe.
  Teilweise: verstecktes Fett (nur Leinöl/Jodsalz/Drink, keine Öl-Frage), Mischgerichte unsicherer (nur über KI-Stufe).
- Eigenes Soll (40 Punkte): **ca. 32** (Ist erst an drei Bildschirmfotos geprüft).
- Offene Pflicht- und Sperrpunkte: A21 (Zustimmung vor erstem Foto, Kern), A19 (Rundgang-Roboter).

## 7. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | ca. 72 | Erste Fassung; Einstieg auf „erst Ergebnis, dann Bezahlseite“, Angereichertes antippen, Teller ohne Foto wiederholen, Datenschutz-Satz vor dem Foto |
| 1 | 2026-11-28 | ca. 74 | Falsche Zutaten entfernen mit Neuberechnung auf dem Gerät (P5, A11) |
