# Soll-Konzept: Rotstift

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 55 von 100 (genau 55,4)

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · Bildschirmfotos in `docs/screenshots`

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 50,7 von 100** (bisher: 55) · Teil A 21,9 (23 von 42) · Teil B 12,5 (5 von 8) · Eigenes Soll 16,2 (13 von 32)

Nicht voll erfüllte Sperrpunkte: A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Falsche Datenschutz-Aussage: „Keine Namen nötig. Alles bleibt auf deinem iPhone.“ (Foto). Die Arbeit des Kindes mit Handschrift geht an die KI. A17 offen.
2. „14 von 20 Punkten, 3−“ ohne Hinweis, wie sicher die Handschrift gelesen wurde (A7, A12). Gut: Die Note rechnet das Gerät nach sichtbarem Notenschlüssel.
3. Fünf eigene Soll-Punkte offen (P2, P5, V3, F2, F5); Knopf verdeckt Inhalte; auf der Bezahlseite ist „Nochmal versuchen“ abgeschnitten.


Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Rotstift“.
Geprüft wurde nur am Code und an den neun Bildschirmfotos `docs/screenshots/Rotstift-*.jpg`. Es gab noch keinen
Rundgang im Simulator (Stufe 1) und keine Testfotos gegen die KI (Stufe 2). Was nur so zu prüfen wäre, ist höchstens
„teilweise“.

## Funktionsvergleich (Stand 2026-11-28)

Tabelle von zwölf Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/Rotstift.md`.
Kennzahl N5 heute: 3 von 9 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.

- **Neu aus dem Vergleich:** Für Eltern gibt es im Store keine App, die eine fertig bearbeitete Arbeit prüft. Es gibt
  Löser für Schüler (Brainly, Answer.AI, Solvo), den Scanner GradeUp (DE 4,7 Sterne, 1.045 Bewertungen) und seit
  Herbst 2026 fünf neue deutsche Lehrer-Apps (Korektly, examundo, Notenwürfel, Rotfeder, teachify), alle winzig.
- **Übernehmen (Muss):** Punkte je Aufgabe ändern (Soll P5, wichtigste Lücke); unsichere Handschrift vor der Note
  bestätigen (Soll P2); Namen abdecken (Soll P4); Notenschlüssel erweitern; Wochenabo heraus.
- **Übernehmen (Kür):** Lösungsblatt freiwillig mitfotografieren; Fehlerstellen im Foto markiert; „Das kommt immer
  wieder“ über mehrere Arbeiten; Korrekturbogen als PDF.
- **Vorsprung, den keiner hat:** Erklärung fürs Kind mit drei Übungen; Fehlerart statt nur „falsch“; ehrliche Rolle
  als zweites Paar Augen; Schutz der Kinderdaten.
- **Weglassen:** Aufgaben lösen für Schüler, Klassenverwaltung und Tests, volle Note für Aufsätze, KI-Verdacht,
  Gebühr je Frage.

## 1. Für wen und wofür (ein Satz)

Für Eltern von Schulkindern in Deutschland und Österreich (in zweiter Linie Nachhilfe und Lehrkräfte), die eine
Hausaufgabe oder Arbeit fotografieren und wissen wollen: Wo sind die Fehler, welche Art Fehler ist es, wie erkläre
ich es meinem Kind, und was üben wir als Nächstes.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| CoGrader (4,6 bei 65 Bewertungen auf G2) | Bewertung nach festem Raster der Lehrkraft, liest Handschrift gut, spart Zeit | Nur Web und Englisch, US-Schulsystem; Ergebnisse schwanken, Nachprüfen bleibt nötig |
| SwiftGrade (4,9 bei 15 Bewertungen) | Scannt mit dem Handy, App gratis | Die App selbst kann nur eigene Ankreuzbögen; Handschrift nur über die Webseite |
| Gauth (4,8 laut Drittanbieter, vorläufig) | Lösungsweg Schritt für Schritt | Löst Aufgaben für Schüler, prüft keine Arbeit; falsche Antworten, Ärger über Abbuchung trotz Kündigung |

Dazu als Warnung: Die deutschen Schul-Werkzeuge (fobizz-Korrekturhilfe, laut netzpolitik.org im August 2026
abgeschaltet; FelloFish, Edaira) sind durch Studien angeschlagen: Die Note schwankt bei gleichem Text oft um mehr
als eine Note. Eine deutsche iPhone-App für Eltern wurde nicht gefunden. Der wahre Gegner im Alltag ist ChatGPT.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Fehler Aufgabe für Aufgabe, mit Fehlerart und kurzer Erklärung | Ergebnis zeigt je Aufgabe Zeichen (Haken, halber Haken, Kreuz), Punkte, Fehlerart, Erklärung | erfüllt. `CorrectionResultView.swift` (Aufgabenkarten), Foto `Rotstift-4-ergebnis.jpg` (Anfang der Liste sichtbar) |
| P2 | Handschrift mit Kontrolle: unsichere Wörter zeigen und bestätigen lassen, bevor bewertet wird | Vor der Note erscheint eine Liste „Das konnte ich schlecht lesen“ zum Bestätigen oder Ändern | offen. Es gibt nur einen allgemeinen Satz nach der Bewertung („Manches war schwer zu lesen“, `result.legibility`); die Note steht trotzdem schon da |
| P3 | Notenschlüssel einstellbar, Note wird auf dem Gerät gerechnet | Profil: Notensystem, Grenzen; Note ändert sich sofort mit dem Schlüssel | teilweise. Rechnen auf dem Gerät und Bestehensgrenze 40 bis 60 % vorhanden (`Grading.swift`, Foto `Rotstift-7-profil.jpg`). Es fehlen Bundesland, Schulart und eigene Grenzen je Note |
| P4 | Namen abdecken vor dem Senden | In der Kamera oder danach lässt sich ein Bereich schwärzen | teilweise. Nur ein Tipp in der Kamera (`scan.tip.2`) und eine Anweisung an die KI, Namen nicht zu übernehmen (`proxy/src/recipes/correction.ts`). Das Foto mit Namen geht trotzdem an den KI-Dienst |
| P5 | Punkte je Aufgabe ändern, Note rechnet neu | Im Ergebnis Punkte einer Aufgabe ändern, Note springt mit | offen. Keine Bearbeitung im Ergebnis oder in der Mappe |
| P6 | Erste Korrektur gratis, ehrliche Bezahlseite ohne Wochenabo | Rundgang ohne Kauf bis zum Ergebnis; Bezahlseite ohne Wochenpreis | teilweise. 3 Gratis-Korrekturen, unlesbare Fotos zählen nicht (`Recipe.swift`, `RootView.swift` Zeile 40). Aber ein Wochenabo ist eingerichtet (`rotstift.premium.weekly`) |
| P7 | Hinweis „Vorschlag, es gilt die Lehrkraft“ an jedem Ergebnis | Satz steht unter dem Ergebnis | erfüllt. `result.disclaimer` in `CorrectionResultView.swift` |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Die Note kommt aus Zählen und Rechnen. Gleiches Foto, gleiche Punkte. Wo die KI unsicher ist, steht „bitte selbst entscheiden“ | Dasselbe Foto zweimal: gleiche Punkte. Unsichere Aufgaben sind markiert und zählen erst nach Bestätigung | teilweise. Die Note wird gerechnet, aber die Punkte vergibt die KI ohne Schutz gegen Schwankung. Stehen keine Punkte auf dem Blatt, schätzt die KI auch die Höchstpunkte (Hinweis `result.points.estimated`), und daraus wird trotzdem eine Note mit Plus oder Minus |
| V2 | Eltern-Ansicht: kindgerechte Erklärung und drei passende Übungen | Umschalter „Fürs Kind“, keine Note, Sterne, drei Übungen mit Tipp und Lösung | erfüllt. `CorrectionResultView.swift` (`childSummary`), `CorrectionDetailView.swift`, Foto `Rotstift-4-ergebnis.jpg` |
| V3 | Lehrkraft-Ansicht: Punktevorschlag ändern, Korrekturbogen als PDF | Knopf „Korrekturbogen teilen“ erzeugt ein PDF | offen. Kein Teilen, kein PDF, kein Export in der ganzen App |
| V4 | Ehrliche Rolle: „zweites Paar Augen“, nicht „automatische Benotung“ | Begrüßung und Knöpfe versprechen Hilfe beim Prüfen, nicht fertiges Korrigieren | teilweise. Der Hinweis am Ergebnis stimmt. Aber die Begrüßung sagt „Korrigieren in einer Minute“, die Lehrkraft-Zeile „Schnell korrigieren, Punkte und Note vorschlagen“ (Fotos `Rotstift-1-begruessung.jpg`, `Rotstift-1-fragebogen-rolle.jpg`) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Werben mit „objektiv“ oder „spart die Korrektur“ | Suche in allen Texten | teilweise. „Objektiv“ kommt nicht vor. „Korrigieren in einer Minute“ und „Schnell korrigieren“ gehen aber in diese Richtung |
| F2 | Freitext-Aufsätze voll benoten | Aufsatz fotografieren: es kommen Hinweise, aber keine Note | offen. Die App unterscheidet nicht; der Noten-Stempel erscheint immer, sobald Punkte da sind |
| F3 | Als Hausaufgaben-Löser für Schüler auftreten | Leeres Aufgabenblatt: App löst es nicht einfach | erfüllt (laut Texten). Alles richtet sich an Erwachsene. Nicht mit Testfoto geprüft |
| F4 | Verdacht „von KI geschrieben“ aussprechen | Kein solches Feld, kein solcher Text | erfüllt. Im Antwortformat (`correction.ts`) gibt es dafür kein Feld |
| F5 | Lehrkräfte ohne Hinweis lassen, dass dienstliche Nutzung Regeln haben kann | Wer „Lehrkraft“ wählt, sieht einen kurzen Hinweis | offen. Kein Hinweis. Die Vorgaben der Länder sind laut Marktbericht auch noch nicht gelesen |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **22,9** (24 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B6, 20 Punkte): **12,5**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **20,0** (16 Punkte, je 2,5; erfüllt 5, teilweise 6, offen 5)
- **Summe: 55,4.** Ziel Grundniveau 70, Einreichen ab 85.
- Offene Pflichtpunkte: P2, P5 offen; P3, P4, P6 teilweise.

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19, A20, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | erfüllt | Nach drei Seiten Begrüßung direkt zur Kamera (`entry: .straightToScan`), 3 Gratis-Korrekturen. Bezahlseite erst, wenn sie verbraucht sind (`ScanFlow.swift`) |
| A2 Preis früh genannt | offen | Vor der Bezahlseite steht nirgends ein Preis |
| A3 ⛔ Bezahlseite vollständig | teilweise | Laut Code: Preis, Zeitraum, Testtage, Schließen oben links, Wiederherstellen (`PaywallView.swift`). Es fehlt der Abbuchungstag als Datum. Auf dem Foto `Rotstift-8-bezahlseite.jpg` sind keine Preise zu sehen (Abos im Simulator nicht geladen) |
| A4 ⛔ Preis ehrlich | teilweise | Jahresabo ist vorausgewählt, kein zweites Angebot nach dem Schließen. Aber: Wochenabo wird angeboten, und ohne Testphase zeigt die Jahreszeile „nur … pro Woche“ (`plan.perWeek`). Am Foto nicht prüfbar |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur die drei Abos, keine weiteren Kaufstellen im Code |
| A6 Kündigen im Profil erklärt | teilweise | „Abo verwalten“ erscheint nur bei aktivem Abo; keine Erklärung, wie man kündigt (`CoreSettingsView.swift`, Foto `Rotstift-7-profil.jpg`) |
| A7 Spanne und Sicherheitsstufe | teilweise | Eine einzelne Note „3−“ groß als Stempel. Nur Hinweise „Punkte geschätzt“ und „schwer zu lesen“, keine Stufe je Aufgabe |
| A8 Begründung je Aussage | erfüllt | Je Aufgabe Erklärung fürs Kind und Satz für Erwachsene |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Gespeichert wird nur, wenn man „Speichern und nachbereiten“ tippt. Stabilität nicht gemessen; im Proxy ist dafür nichts eingestellt |
| A10 Schlechte Fotos abgelehnt | teilweise | „Keine Schularbeit erkannt“ mit Tipp, zählt nicht. Unscharfe Arbeiten werden trotzdem benotet. Nicht mit Testfoto geprüft |
| A11 Ergänzen und korrigieren | offen | Nur ein Hinweisfeld vor dem Foto. Am Ergebnis lässt sich nichts ändern |
| A12 ⛔ Nicht mehr behaupten als das Foto hergibt | teilweise | Guter Hinweis am Ende, „Notenvorschlag“. Aber Note mit Plus/Minus auch bei geschätzten Punkten und bei Freitext; die Messlatte nennt Schulnoten ausdrücklich als Risiko. Fallen-Fotos nicht geprüft |
| A13 Quelle und Stand | teilweise | „Punkte geschätzt“ ist gekennzeichnet; der Schlüssel heißt „üblicher Vorschlag“. Kein Stand, keine Quelle |
| A14 Konkreter nächster Schritt | erfüllt | Nachbereitung in vier Schritten mit Datum für die Wiederholung, drei Übungen (Foto `Rotstift-3-heute.jpg` „Als Nächstes“) |
| A15 Verlauf, Vergleich, Erinnerung | teilweise | Mappe und Lernstand mit Kurve (Fotos 5 und 6). Keine Erinnerung: „nach einer Woche wiederholen“ meldet sich nicht |
| A16 Mehr als ChatGPT | erfüllt | Note wird auf dem Gerät gerechnet (`Grading.swift`, mit Tests). Ein fertiges Dokument fehlt |
| A17 Datenschutz-Satz, Export frei | teilweise | Satz in der Begrüßung („Alles bleibt auf deinem iPhone“; ungenau, denn das Foto wird gesendet). Es gibt gar keinen Export |
| A21 ⛔ Zustimmung vor dem ersten Foto | offen | Kein Zustimmungs-Bildschirm, weder im Kern noch in der App. Datenschutzseite nennt den Dienst (`docs/rotstift/privacy.html`) |
| A18 Fragebogen kurz und nützlich | erfüllt | Zwei Fragen; Rolle steuert Ton und Ansicht, Schulstufe den Schlüssel |
| A19 ⛔ Technik sauber | teilweise | Hell, dunkel, DE und EN vorhanden. Kein Stufe-1-Bericht, große Schrift ungeprüft. Sichtbar: Titel abgeschnitten („Schriftliche Su…“), Knopf „Arbeit korrigieren“ verdeckt Inhalt (Fotos 5 und 7), Trennung „Klas-senarbeit“ |
| A20 ⛔ Eigenständig, Schutz | teilweise | Eigener Nutzen klar, keine Note für den Menschen (Note gilt der Arbeit, Kind sieht keine). Aber Rotstift fehlt in `docs/VARIANTEN.md`, der Abgleich ist nicht möglich |

### Teil B (B6) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B6.1 Foto, deutsches Fachwissen und fertiges Schriftstück | teilweise | Foto und deutscher Notenschlüssel ja; kein Korrekturbogen |
| B6.2 Regeln aus geprüften Tabellen mit Stand und „bitte selbst prüfen“ | teilweise | Fester Schlüssel mit Hinweis „üblicher Vorschlag“; ohne Stand, ohne Bundesland |
| B6.3 Noten auf dem Gerät rechnen | erfüllt | `Grading.swift` |
| B6.4 Tägliche Gratis-Auswertungen statt harter Schranke | teilweise | 3 Gratis-Korrekturen insgesamt, danach Schranke; nichts Tägliches |

## 7. Nächste Runde: die fünf wirksamsten Änderungen

In der App:
1. Punkte je Aufgabe änderbar machen, Note rechnet sofort neu; dazu je Aufgabe „sicher / bitte selbst prüfen“ (P5, V1, A7, A11).
2. Lese-Kontrolle vor der Note: schlecht lesbare Antworten zeigen und bestätigen lassen; bei Freitext und geschätzten Punkten keine Note, nur Hinweise (P2, F2, A12).
3. Korrekturbogen als PDF zum Teilen, frei auch ohne Abo (V3, A16, A17, B6.1).
4. Texte ehrlich machen („Zweites Paar Augen“ statt „Korrigieren in einer Minute“), Hinweis für Lehrkräfte, Erinnerung zur Wiederholung nach einer Woche (V4, F1, F5, A15).

Wunsch an den Kern:
5. Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes, dazu ein Schwärzen-Werkzeug in der Kamera (A21, P4). Außerdem: kein Wochenabo, Abbuchungstag als Datum, „so kündigst du“ im Profil (A3, A4, A6).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 55,4 | Erste Messung, noch nichts geändert |
