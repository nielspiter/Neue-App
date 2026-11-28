# Soll-Konzept: Rasenrat

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 71 von 100 (nur am Code geschätzt)

Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Rasenrat“.

**Wichtig:** Noch keine Bildschirmfotos, kein Rundgang im Simulator (Stufe 1) und keine Testfotos gegen die KI
(Stufe 2). Alles ist am Code geprüft; was nur am Bild prüfbar ist, zählt höchstens „teilweise“.

## 1. Für wen und wofür (ein Satz)

Für Hausbesitzer in Deutschland und anderen Ländern ohne Rasen-Fachwissen, die wissen wollen, wie es ihrem Rasen
geht, welches Unkraut das ist und was sie wann tun sollen, ohne Gift und ohne an einen Dünger-Hersteller gebunden zu sein.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Sunday Yard & Lawn Care (4,8, US) | Plan mit Terminen nach Adresse und Wetter, Erinnerungen | Nur USA, an Dünger-Lieferabo gebunden |
| PictureThis (4,8) | Sehr gute Pflanzen- und Unkrauterkennung | Kein Rasenplan, verstecktes Schließen, ungewolltes Probeabo |
| YardSense (4,6 bei 95) | Foto-Check mit Teilwerten, Rechner für Dünger/Saat/Wasser, Verlauf | Wochenabo 6,99 $, kaum Nutzer, nur Englisch |

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Jahresplan mit Terminen und Erinnerungen, passend zur Region | Kalender-Reiter, Erinnerungen an, Monate auf der Südhalbkugel verschoben | teilweise. `CareCalendar` (Halbkugel, Profil, Probleme), `CareReminders`. Wetter und Bodentemperatur fehlen |
| P2 | Foto-Diagnose mit zwei bis drei möglichen Ursachen statt einem Etikett | Problemkarte zeigt Ursache mit Begründung und „Kann auch sein“ | erfüllt (laut Code). `lawn.ts` `other_causes`, `CheckResultView` |
| P3 | Mengenrechner für Fläche, Dünger, Saat, Wasser, ohne Abo | Kalenderkarte zeigt Gramm/Kilogramm/Liter für die eigene Fläche | erfüllt (laut Code). `CareCalendar.total`, Tests `testAmounts` |
| P4 | Verlauf der Rasen-Note | Startseite: Linie, Veränderung seit letztem Mal | erfüllt (laut Code). `ScoreTrendLine`, `LawnGrade.trend` |
| P5 | Foto-Verlauf derselben Stelle | Stelle wählen, Fotos nebeneinander | offen. Verlauf ist je Prüfung, nicht je Stelle |
| P6 | Erste Prüfung gratis vor jeder Bezahlseite | Rundgang ohne Kauf bis zum Ergebnis | erfüllt. Einstieg `planThenMain`, 3 Gratis-Prüfungen, unbrauchbare Fotos zählen nicht |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ohne Gift, fest eingebaut: Lösungsweg biologisch → von Hand → Pflege, keine Mittel, kein Essig/Salz | Unkraut-Karte zeigt Reihenfolge; KI-Anweisung verbietet Mittel | erfüllt (laut Code). `WeedMethod.ordered` sortiert auf dem Gerät, `lawn.ts`. Mit Testfotos nicht geprüft |
| V2 | Rasen-Note auf dem Gerät gerechnet, aus fünf Teilnoten, mit „größtem Hebel“ | Ergebnis: Grashalme, Note, Hebel-Satz | erfüllt (laut Code). `LawnGrade`, Tests |
| V3 | Zeigerpflanzen: was das Unkraut über Boden und Pflege verrät | Unkraut-Karte mit Glühbirnen-Satz | erfüllt (laut Code) |
| V4 | Herstellerneutral, Monats- und Jahresabo ohne Wochenpreis | Bezahlseite ohne Wochenabo, keine Produktlinks | erfüllt (laut Code). Kein `weeklyID` |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Allgemeinplätze („Captain Obvious“) | Nächste Schritte konkret, Mengen in Gramm, Monat | teilweise. Mengen und Monate im Kalender konkret; KI-Schritte nicht mit Testfotos geprüft |
| F2 | Schaden durch falsche Anwendung | Mengen als Richtwert mit „Packung beachten“, Kalk nur nach Bodentest | erfüllt (laut Code) |
| F3 | Verstecktes Schließen, ungewolltes Probeabo | Bezahlseite des Kerns | teilweise. Kern-Bezahlseite, Prüfung am Foto fehlt |
| F4 | Falsche Sicherheit bei der Bestimmung | Sicherheitsstufe je Unkraut und für die ganze Einschätzung | erfüllt (laut Code) |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **24** (geschätzt; offen u. a. A11 Korrigieren und neu auswerten,
  A21 Zustimmung vor dem ersten Foto, fehlt im Kern; A19 erst nach Rundgang prüfbar)
- Nische (Teil B, Gruppe B6, 20 Punkte): **13** (B6.1 teilweise: Plan, aber kein fertiges Schriftstück; B6.2 teilweise:
  Richtwerte mit „Packung beachten“; B6.3 erfüllt: Note und Mengen auf dem Gerät; B6.4 offen: tägliche Gratis-Prüfung
  braucht den Kern)
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **34** (16 Punkte je 2,5; erfüllt 11, teilweise 4, offen 1)
- **Summe: etwa 71.** Grundniveau knapp erreicht.
- Offene Pflichtpunkte: P5 (Stelle wiederfinden), P1 teilweise (Wetter).

## 7. Nächste Runde

1. Stelle merken: Prüfung einer „Stelle“ zuordnen (Zaun, Schatten unter Baum) und Fotos nebeneinander zeigen (P5).
2. Ergebnis korrigieren: Unkraut-Name ändern oder Problem verwerfen und neu auswerten lassen (A11).
3. Jahresplan als PDF/Liste zum Teilen (B6.1, A16).
4. Testfotos (Moos, Klee, Löwenzahn, Hundeurin, Trockenheit, kein Rasen) gegen `lawn.ts` (Stufe 2).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | ca. 71 | Erste Fassung; nach Messlatte: kein Wochenabo, Sicherheitsstufe, „Kann auch sein“, Datenschutz-Satz vor der Kamera |
