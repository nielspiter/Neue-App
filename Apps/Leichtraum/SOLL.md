# Soll-Konzept: Leichtraum

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: **76,9 von 100** (Grundniveau 70 erreicht; Sperrpunkte A19
noch ungeprüft, A3/A4 hängen an der Bezahlseite des Kerns und sind nicht am Foto geprüft)

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Leichtraum“.

**Die Marktdaten sind dünn** (nur Clutterfree geöffnet). Konkurrenz und Nutzerwünsche sind vorläufig und müssen in
der nächsten Runde nachrecherchiert werden (deutsche Store-Seiten, Reddit, ADHS-Putz-Apps).

Ist-Stand bewertet am Code (Commit nach Einmischen von Messlatte 1.1). Bildschirmfotos und Rundgang-Roboter folgen.

## 1. Für wen und wofür (ein Satz)

Für Menschen, denen ihr Zuhause zu voll ist, die aber keine Zeit oder Kraft für ein Ausmist-Wochenende haben: eine
Ecke fotografieren, für jedes sichtbare Ding eine von vier Kisten bekommen und in kurzen Blöcken mit Uhr leichter werden.

## 2. Die drei stärksten Konkurrenten (vorläufig)

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Clutterfree (3,4 Sterne, 108 Bewertungen, US) | Plan Raum für Raum, Abzeichen, Spenden-Protokoll | Listen statt Fotos; Pflicht-Abo ohne Gratis-Stufe; Testphase läuft ungenutzt ab; Foto-Galerie hakelig |
| Neue KI-Ausmist-Apps (Decluttify, Declutter: AI Home Organizer, Clean my Room AI) | Foto vom Zimmer zu Schritt-Plan | Nicht geprüft (nur Suchtreffer) |
| Putz-Planer mit ADHS-Fokus (Tody, Sweepy, Nudge, Peachy) | Kleine Routinen, Gewohnheit | Kein Ausmisten per Foto, keine Entscheidung je Gegenstand |

Vermutete Lücke: Plan aus dem Foto des eigenen Zimmers, in sehr kleine Schritte zerlegt, mit verlässlichem Vorher/Nachher.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Aufgaben beziehen sich auf sichtbare Dinge im Foto | Ergebnis nennt Zonen und Gegenstände aus dem Bild | **erfüllt.** Zonen, 4 bis 14 Gegenstände, Aufgaben je Zone (`proxy/src/recipes/declutter.ts`, `PlanResultView.swift`) |
| P2 | Kleine Schritte mit Zeitangabe und Abhaken | Block mit Uhr, Schritte zum Abhaken | **erfüllt.** `FocusTimerView.swift`, Länge 5/15/30 Minuten aus dem Fragebogen |
| P3 | Vorher/Nachher zuverlässig gespeichert und löschbar | Vergleich mit Schieberegler; Raum löschen entfernt beide Fotos | **erfüllt.** Vergleich mit Schieberegler; ganzer Raum oder nur das Nachher-Foto löschbar (`SpacesView.swift`) |
| P4 | Fortschritt und Serie | Wochen-Leiste, Serie, Erfolge | **erfüllt.** `HomeView.swift`, `OtherViews.swift` |

## 4. Vorsprung

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ein Foto genügt für die erste Aufgabe, ohne Grundriss einrichten | Rundgang: Fragebogen, Plan, Foto, erster Block | **erfüllt.** |
| V2 | Erinnerung an das eigene Warum, Belohnung je fertigem Raum | „Dein Warum“ auf der Startseite; Konfetti, Punkte und Abzeichen beim Nachher-Foto | **erfüllt.** |
| V3 | Entscheidung je Gegenstand mit Grund; Hinweis auf Fachhandel/Gutachter bei hohem Wert | Vier Kisten mit „weil …“, änderbar; Hinweis ab 150 € | **erfüllt.** |
| V4 | Freundlicher Ton, sehr kurze Blöcke für schnell Überforderte | 5-Minuten-Option, keine wertenden Texte | **erfüllt** (Texte), KI-Ton noch nicht mit Testfotos geprüft |

## 5. Vermeiden

„Erfüllt“ heißt: Der Fehler wird vermieden.

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Testphase läuft ungenutzt ab und sperrt Eingerichtetes | Räume bleiben ohne Abo sichtbar und bearbeitbar | **erfüllt.** Nur neue Analysen brauchen das Abo; Gratis-Analysen verfallen nicht |
| F2 | Unterschiedliche Angaben zur Testdauer | Store und App zeigen dieselbe Dauer | **teilweise.** App zeigt, was bei Apple eingestellt ist; Store-Text noch nicht geschrieben |
| F3 | Personen oder private Dokumente ungefragt auswerten | KI-Anweisung ignoriert Personen; Hinweis vor dem ersten Foto | **teilweise.** Anweisung und Zustimmungs-Seite vorhanden; nicht mit Testfotos geprüft |
| F4 | Wertende Kommentare über Unordnung | Testfotos chaotischer Räume, Texte prüfen | **teilweise.** Anweisung „ohne Urteil“; nicht mit Testfotos geprüft |

## 6. Punktzahl

Rechenweg wie in `docs/MESSLATTE.md`.

- Allgemeine Messlatte (Teil A, 40 Punkte): **28,6** (30 von 42 Rohpunkten). Offen: A2 (Preis früh nennen, Kern),
  A19 (Technik-Rundgang fehlt). Teilweise: A3, A4, A6 (Kern-Bezahlseite und Profil, nicht am Foto geprüft), A7
  (Leichtigkeit ist eine Zahl mit Sicherheitsstufe, keine Spanne), A9, A11 (Kisten änderbar, aber keine neue Auswertung
  mit Korrekturen), A12, A13 (keine Quelle/Stand bei Verkaufswerten).
- Nische (Teil B5, 20 Punkte; Punkt 3 Inventar passt nicht): **13,3** (4 von 6). Teilweise: B5.1 (Spanne und
  Sicherheit, aber keine Preisquelle), B5.2 (Beschreibungsfeld vor dem Foto, kein Neu-Auswerten).
- Eigenes Soll (40 Punkte): **35,0** (21 von 24).
- Offene Sperrpunkte: A19 (Rundgang-Roboter), A3/A4 am Foto bestätigen.

## 7. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 1 | 2026-11-28 | 76,9 | Erste Fassung: vier Kisten, Blöcke mit Uhr, Vorher/Nachher (auch Nachher-Foto einzeln löschbar), Zustimmung vor dem ersten Foto (A21), ehrlicher Datenschutz-Satz (A17), Sicherheitsstufe (A7), Kisten-Liste teilen (B5.4), „Dein Warum“ |

Nächste Runde: Nachrecherche Konkurrenz; Korrekturen neu auswerten lassen (A11/B5.2); Testfotos für KI-Ton und Personen; Bildschirmfotos gegen dieses Soll prüfen.
