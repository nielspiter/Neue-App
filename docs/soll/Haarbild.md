# Soll-Konzept (Vorab, Bauvorgabe): Haarbild

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (die App ist in diesem Zweig noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/03-koerper-aussehen.md`, Abschnitt „Haarbild“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 16. Gruppe der Messlatte: B3.

Dieses Papier ist die Vorgabe für den Bau. Sobald die App im Zweig liegt, zieht es nach `Apps/Haarbild/SOLL.md` um
und wird dort bewertet. Datenlage: App-Store-Seiten wurden geöffnet (nur US-Store); Nutzerstimmen sind wenige,
Reddit fehlt.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Haarbild.md` (14 Apps, 20 Funktionen). N5: 8 von 10 Muss-Funktionen ganz.

- **Neu aus dem Vergleich:** Hair Snap (9.161 Bewertungen USA, 321 DE) und Hair Scan haben 4,5 bis 4,7 Sterne, aber
  geschriebene Bewertungen von 2,0 bis 2,9: Ergebnis erst nach dem Bezahlen, Werte wirken zufällig. Ein Dutzend
  kleiner Tracker teilt sich in „Haar-Wert als Zahl“ und „Medikamente abhaken“.
- **Übernehmen (Muss):** deckungsgleiche Aufnahme fertig bauen, mit Neigungs-Hilfe (Vorbild HairKit);
  Vergleichbarkeit prüfen; Textreste „1 bis 10“ entfernen.
- **Übernehmen (Kür):** ältere Fotos mit Datum einlesen (Vorbild Hairly); Blatt für den Hautarzt; einzelne Fotos löschen.
- **Vorsprung:** ehrlich „kein Unterschied“, Takt von vier Wochen, Begründung am eigenen Foto, auch für Frauen,
  kein Wochenabo, erstes Ergebnis gratis.
- **Weglassen:** Haar-Wert als Zahl, tägliche Scans, Dosis-Erinnerung und Auskunft zu Medikamenten, Frisuren-Vorschau.

## 1. Für wen und wofür (ein Satz)

Für Erwachsene, die dünner werdendes Haar bemerken und ohne Panik wissen wollen, ob es über Wochen und Monate
wirklich besser, gleich oder schlechter wird, auch während einer Behandlung.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Hair Loss AI therapy & scanner (4,4 bei 236 Bewertungen, US, 18+) | Vollständigstes Paket: Scans mit Verlaufskurven, Pflegeroutine, Behandlungen mit Start und Ende | Teuer mit Wochenabo (9,99 $ pro Woche); Klinik-Verzeichnis wirkt wie Vermittlung |
| Regrow AI (4,3 bei 45 Bewertungen, US, 18+) | Zeitstrahl, Vergleich nebeneinander, Behandlungen protokollieren, Erinnerungen | „Extrem einfache Einschätzung“, allgemeine Tipps, „cash grab“; tägliche Scans ohne Sinn |
| HairHero / HairSnap (5,0 bei nur 2 Bewertungen, vorläufig) | Auf dem Papier unserem Konzept am nächsten: Norwood-Einschätzung, Begründung zu jedem Wert, Verlauf, Serien | Praktisch ohne Nutzer; Preise nicht gefunden |

HairCode (4,6 bei 35 Bewertungen) hat ein Vertrauensproblem („Random results“). Weitere Apps nur als Suchtreffer,
nicht bewertet; wird nachrecherchiert. Keine gefundene App wirbt mit einer festen Aufnahme-Schablone.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Feste Aufnahmepunkte (Stirnansatz, Scheitel, Hinterkopf, Geheimratsecken), jeder mit Rahmen und dem letzten Foto halb durchsichtig als Vorlage | Kamera zeigt je Punkt Rahmen und Vorlage; zweite Aufnahme liegt deckungsgleich | offen (noch nicht bewertet) |
| P2 | Vergleich nebeneinander und Zeitstrahl je Aufnahmepunkt | Zwei Daten wählen, Bilder nebeneinander; Zeitstrahl mit allen Terminen | offen (noch nicht bewertet) |
| P3 | Erinnerung alle 4 Wochen, kein Tagesscan | Nach der Aufnahme ist eine Mitteilung in 4 Wochen geplant; die App lädt nicht zu täglichen Scans ein und erklärt warum | offen (noch nicht bewertet) |
| P4 | Behandlungen protokollieren (was, seit wann, beendet wann), sichtbar im Zeitstrahl | Eintrag anlegen; Zeitstrahl zeigt Beginn und Dauer neben den Fotos | offen (noch nicht bewertet) |
| P5 | Begründung zu jeder Einschätzung, mit Bezug auf das eigene Foto | Je Aussage ein „weil …“, das eine Stelle im Foto nennt | offen (noch nicht bewertet) |
| P6 | Schutz: 18+, „keine medizinische Beratung“, bei plötzlichem oder fleckigem Ausfall zum Arzt | Altersabfrage; Sätze am Ergebnis; Fragebogen-Antwort „plötzlich“ führt zum Arzt-Hinweis | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Vergleichbarkeit wird geprüft: Licht, Winkel, trockenes Haar, ähnliche Haarlänge. Passen zwei Fotos nicht zusammen, warnt die App, statt zu vergleichen | Testpaar hell/dunkel oder nass/trocken ergibt „nicht vergleichbar“ mit Tipp | offen (noch nicht bewertet) |
| V2 | Ehrlich „kein Unterschied erkennbar“. Eine Veränderung wird erst gemeldet, wenn sie deutlich ist | Dasselbe Foto zweimal eingereicht ergibt „unverändert“, nie „besser“ oder „schlechter“ | offen (noch nicht bewertet) |
| V3 | Muster als Bereich mit Schaubild („ähnelt Stufe 2 bis 3“), für Männer (Norwood) und Frauen (Ludwig, Scheitelbreite, diffuse Ausdünnung) | Ergebnis zeigt Schaubild mit markiertem Bereich und „Schätzung nach Augenschein“; Fragebogen führt zu passender Skala | offen (noch nicht bewertet) |
| V4 | Preis passend zum 4-Wochen-Takt: Monat und Jahr, kein Wochenabo | Kein Wochen-Produkt angelegt | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Haar-Wert mit Scheingenauigkeit, der von Foto zu Foto springt | Keine einzelne Zahl („Haardichte 63“); nur Stufe, Bereich und Vergleich | offen (noch nicht bewertet) |
| F2 | Medikamente, Mittel oder Kliniken empfehlen | Texte und KI-Antworten ohne Wirkstoff- und Produktnamen als Empfehlung; stattdessen „mit Hautarzt besprechen“ | offen (noch nicht bewertet) |
| F3 | Vorhersagen („in 3 Jahren kahl“) und Angst als Verkaufsargument | Kein Satz über die Zukunft; ruhiger Ton auch auf der Bezahlseite | offen (noch nicht bewertet) |
| F4 | Allgemeine Tipps, die auch ohne Foto gelten | Jeder Hinweis im Pflegeplan nennt den Bezug (Foto, Fragebogen oder Protokoll) | offen (noch nicht bewertet) |
| F5 | Wochenabo, Tagesscans, niedrige Altersfreigabe | Siehe V4, P3, P6 | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 Erstes Ergebnis gratis:** die erste Aufnahme-Runde mit Einschätzung vor der Bezahlseite.
- **A7 Spanne und Sicherheitsstufe:** Musterstufe als Bereich, dazu „sicher / mittel / unsicher“.
- **A8 Begründung:** siehe P5.
- **A9 Gleiches Foto, gleiches Ergebnis:** Ergebnisse speichern; Testfotos zweimal auswerten; siehe V2.
- **A10 Schlechte Fotos ablehnen:** unscharf, zu dunkel, Blitz-Spiegelung, nasses Haar, kein Kopf im Bild: Absage mit Tipp, zählt nicht als Gratis-Auswertung.
- **A11 Korrigieren und neu auswerten:** Aufnahmepunkt, Haarlänge, „frisch gewaschen“ lassen sich nachtragen.
- **A12 Nicht mehr behaupten als das Foto hergibt:** keine Ursache des Haarausfalls, keine Diagnose; „unverändert“ heißt nicht „alles gut“.
- **A13 Geschätzt kennzeichnen:** Stufe und Vergleich tragen „Schätzung“.
- **A14 Nächster Schritt:** Datum der nächsten Aufnahme und ein konkreter Punkt aus dem Pflegeplan.
- **A15 Verlauf, Vergleich, Erinnerung:** das Herz der App (P1 bis P3).
- **A16 Mehr als ChatGPT:** Vergleichbarkeits-Prüfung und Verlauf auf dem Gerät; Bild-Bericht als PDF zum Mitnehmen zum Hautarzt, frei auch ohne Abo.
- **A17 Ehrlicher Datenschutz-Satz vor dem ersten Foto:** „Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert. Verlauf und alles andere bleiben auf dem iPhone.“ Nicht „Fotos nur lokal“.
- **A18 Fragebogen kurz:** Geschlecht bzw. Muster, seit wann, laufende Behandlung; jede Antwort wirkt im Ergebnis.
- **A20, B3.3, B3.4:** 18+, keine Note für den Menschen, Norwood/Ludwig klar als Schätzung, nie als Befund.
- **B3.1, B3.2:** Schablone, Vergleich, Zeitstrahl (P1, P2).
- **Kein Wochenabo im Vordergrund (A4), keine Zusatzkäufe (A5):** kein Wochen-Produkt, keine Scan-Pakete.

## 7. Kommt aus dem Kern, nicht selbst bauen

- Zustimmung vor dem ersten Foto an den KI-Dienst (A21). Fehlt im Kern noch; als Wunsch in `APP.md`.
- Bezahlseite (A3, A4), Abo verwalten und Kündigen im Profil (A6).
- Altersabfrage 18+, Hinweis-Bildschirm, Abzeichen und Serien, Fahrplan (`RoadmapView`) für den Pflegeplan, Menüleiste, Profil.
- Foto-Ablauf mit bis zu vier Fotos (`ScanFlowView`) passt zu den vier Aufnahmepunkten. Das halb durchsichtige Vorher-Foto in der Kamera steht schon als offener Kern-Wunsch bei Wandklar; hier dazuschreiben. Bis der Kern es kann, löst die App es in einer eigenen Ansicht, ohne den Kern zu ändern.

## 8. Die fünf wichtigsten Dinge für diese App

1. Die Aufnahme-Schablone mit halb durchsichtigem Vorher-Foto. Ohne vergleichbare Fotos ist der Verlauf wertlos; das ist die größte Lücke im Markt.
2. Ehrlicher Vergleich: „nicht vergleichbar“ und „kein Unterschied erkennbar“ sind erlaubte Ergebnisse.
3. Keine Zahl, die springt: Bereich mit Schaubild und Begründung am eigenen Foto.
4. Behandlungs-Protokoll im Zeitstrahl und 4-Wochen-Erinnerung als Grund, wiederzukommen.
5. Fairer Monats- und Jahrespreis, kein Wochenabo, keine Mittel- oder Klinik-Empfehlung.

## 9. Widersprüche zum Steckbrief

- **„Haardichte“ als Messwert:** Der Steckbrief nennt Haardichte als Ergebnis. Eine Dichte-Zahl aus einem Handyfoto wäre Scheingenauigkeit und nach Apple 1.4.1 heikel. Vorschlag: Dichte nur als grobe Stufe je Aufnahmepunkt und als Vergleich zum letzten Mal.
- **„Norwood/Ludwig-Stufe“:** bleibt, aber als Bereich mit Schaubild, nicht als einzelne Stufe.
- **„Pflegeplan“:** Der Markt straft allgemeine Tipps als Geldmacherei. Der Plan darf nur Punkte enthalten, die aus Foto, Fragebogen oder Protokoll folgen, und nennt keine Mittel.
- Sonst passt der Steckbrief zum Marktbericht (Rahmen, 4 Wochen, 18+).

## 10. Punktzahl und Verlauf

Noch keine Punktzahl. Erste Messung, sobald die App im Zweig liegt und Bildschirmfotos vorhanden sind.

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben |
