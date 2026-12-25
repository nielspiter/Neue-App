# GainPlate Neuaufbau: Aufgabenliste (Weg B, Start 4.12.2026 19:50 UTC)

Stand 4.12.2026. Grundlage: Plan https://claude.ai/artifact/C8PTozusPngDPEdjQNzAM7, Cal-AI-Inventar
`calai-bildschirm-inventar.md`, Niels' 17 Punkte `niels-durchklick-4-12.md`, Bestand `logik-bestand.md`.
Fassung 1 = 454eb830 (rszyxa) bzw. ba12e584 (hebc7k). Regeln: docs/UEBERGABE.md Abschnitt 2, Weg B.
Z1 = erster Zugang (Kern, gemeinsame Dateien, Zusammenführen). Z2 = zweiter Zugang (eigene Dateien, eigener Zweig je Paket).

Reihenfolge: P0–P2 zuerst (Tag 1–3), danach laufen die Pakete beider Zugänge parallel.

## Kritischer Pfad (Z1)
- [x] P0 Fassung 1 sichern (Zweig), Schalter „neue Oberfläche“ im Rezept, alte Bereiche abschalten statt löschen | Z1
- [x] P1 Speicher-Dienst: die 21 selbst speichernden Ansichten auf einen Eintrags-Dienst umstellen (Voraussetzung für alles) | Z1
- [x] P2 Gestaltung festlegen: eigene Farben (Makros üblich, aber nicht Cal-AI-Rot/Orange/Blau), eigene Symbole, Kartenform; im Kern-Theme. Zusatz Niels 4.12. 19:56 UTC: bewusst eigene kleine Abweichungen, wo die Bedienbarkeit kaum leidet (Knopfform rund/eckig, Anordnung waagerecht/senkrecht, Kachelform und -reihenfolge); Bedienbarkeit hat Vorrang, zeigen Tests die Cal-AI-Art klar besser, wird sie übernommen. Tests ohne Tracking in der App (kein Google Analytics, Zusage „keine Daten erfasst“) | Z1
- [x] P3 Durchstich Foto → Ergebnis mit Korrektur (Gramm/Portion) → Speichern → Tageswert → Neustart | Z1
  - Stand: NewTodayView + NewTodaySummary, Tests NewTodayTests; Foto-Ergebnis-Seite unverändert (Neugestaltung P4)
- [x] P4 Heute-Seite neu (Kalorien übrig/gegessen, 3 Makros, Wochenleiste, Eintragsliste, Hintergrund-Schätzung) | Z1 — Hintergrund-Schätzung mit Kern-Haken handOff/resuming (hebc7k), Karte auf Heute (PendingMeals, PendingCardTests), 1a8f5fb6
  - Stand: Wochenleiste (NewTodayWeek, Tageswechsel) fertig; Hintergrund-Schätzung offen: die Foto-Schätzung läuft im Vollbild-Ablauf des Kerns, die App sieht keinen laufenden Zustand (kein sauberer Haken)
- [x] P5 Plus-Knopf mit Foto · Strichcode · Suchen · Training · Gewicht; drei Reiter Heute/Fortschritt/Profil | Z1
  - Stand: Blatt „Eintragen“ (NewEntrySheet, NewEntryChoice) nur bei neuer Oberfläche, nutzt vorhandene Abläufe; Tests NewSurfaceP4P5Tests
- [x] P6 Fragebogen + fertiger Plan nach Cal-AI-Inhalt (Ziel ab/halten/zu, Tempo mit Sofort-Folge), eigene Texte | Z1 (Kern)
  - Stand: Fragebogen der neuen Oberfläche (NewQuestionnaire.swift, Recipe.questionsNewSurface) mit Tests angelegt; Tempo-Folge je Stufe als feste Zeile (kcal pro Tag, ca. kg im Monat); in der CI noch nicht gebaut, Häkchen erst danach
- [x] P7 (Teil 1 fertig, grün) Bezahlseite: PremiumGate entflechten (Regeln von Ansichten trennen), Gratis-Teil unverändert | Z1
  - Stand Teil 1: Regeln (PremiumRules.swift) von Ansichten (Views/PremiumViews.swift) getrennt, ohne Verhaltensänderung
- [x] P8 Texte für alle drei Ziele, DE/EN, „ca.“ nur einmal, Zunehm-Reste raus | Z1 (gemeinsame Texte)
  - Prüfer-Auflage ca./Kennzeichen: Stand 5.12. – `one.today.note.ns` sagt „ungefähr“; in „Heute eingetragen“ trägt jede Foto-/Text-Schätzung ein ruhiges Symbol (sparkles, Vorlesetext „geschätzt“, `NewTodayRows.isEstimated`); Tests ergänzt. Grün mit 6ac3936d.
  - Stand: geprüft Heute, Eintragen-Blatt, Plan nach dem Fragebogen, Foto-Ergebnis; geändert nur auf der neuen Oberfläche (`NewSurfaceWording`, Schlüssel `.ns` / `nt8.*`, Tests `NewSurfaceWordingTests`): Rest-Beschriftung „noch offen“ nur beim Aufbauen, sonst „übrig“; „ca.“ höchstens einmal je Bildschirm (Heute: nur an „gegessen“, Foto-Ergebnis: nur an der großen Zahl, Kacheln ohne); Plan-Quelle ohne „Überschuss“ beim Halten/Körperumbau; „Tipp für mehr“ und „Teller aufwerten“ nur beim Aufbauen. Noch offen: Zeilen im Tagebuch/Detail der Mahlzeit und Wasser („ca. 0 ml“) nicht geprüft, Häkchen daher nicht gesetzt.

## Planänderung 4.12. 20:00 UTC (Niels): zwei Stufen
- **Stufe 1 „nahe Fassung“** (Ziel 7.–9.12.): Aufbau, Anordnung, Kachel- und Knopfstil bewusst nah an Cal AI, nur zur Kontrolle für Niels über interne TestFlight-Tester.
- **Stufe 2 „Verfremdung“** (einreichbar 13.–17.12.): schrittweise eigene Farben, Knopfformen, Kacheln, Anordnungen; Bedienbarkeit hat Vorrang.
- Harte Regeln Stufe 1: keine Cal-AI-Bilder, Logos, Symbole, Illustrationen, keine wörtlichen Texte (eigene Texte); alles Aussehen über zentrale Design-Werte der App (`Sources/Design/`, Kern bleibt unverändert: Farben, Eckenradius, Knopfform, Kartenstil, Abstände, Anordnungsvariante als Schalter), damit Stufe 2 überwiegend Umstellen ist; nahe Fassung nie an externe Tester; keine Bildschirmfotos mit `-newSurface` in `screenshots.txt` (öffentliches Repo).
- Ergänzung Niels 20:02 UTC: Stufe 1 fertig und vom Prüfer-Strang durchgeklickt → Commit als „Fassung 2: nahe Fassung“ in docs/gainplate-fassungen.md sichern, Niels präsentieren (TestFlight intern + Liste „Das bitte ansehen“). **Stufe 2 erst nach seiner ausdrücklichen Freigabe**, bis dahin nur Vorschlagsliste. Stufe 2 ist kreativ: angenehme eigene Farben, bessere Abläufe, Cal-AI-Schwächen ausmerzen (englische Reste, US-Datenbank, Bezahlschranke, Tracking), ausgewählte Zusatzfunktionen aus Fassung 1 zurückholen, je mit benanntem Nutzen.
- **P2 neu:** Design-Werte zentral anlegen, Stufe-1-Werte setzen.
  - Stand: SurfaceStyle angelegt (Stufe-1-Werte), noch nicht verdrahtet

## Parallel möglich (Z2, eigene Dateien)
- [x] P9 (5.12. 11:40 UTC von Z2 an Z1 zurück, Z2 ohne Lieferung; Z1: Format, Skript, Suchlogik mit Tests, keine BLS-Daten) Deutsche Lebensmittel-Datenbank: BLS 4.0 (7.140 Lebensmittel, kostenlos, laut FAQ für Apps freigegeben, siehe bls-pruefung.md; Quellenangabe; Mitgabe im App-Paket per Anfrage beim MRI klären, nur mit Niels' Ja) aufbereiten, deutsche Reihenfolge der Treffer, englische Treffer raus; als Daten + Suchlogik mit Tests | Z1
- [x] P10 Suchen-Blatt: Suche, „Gespeichert“ (Lesezeichen), „Zuletzt“, Text beschreiben → KI; ersetzt Favoriten/Meine Gerichte/Bibliothek/Verwalten | Z1 (5.12. von Z2 zurück)
- [x] P11 (belegt Z1, 5.12. 04:31 UTC) Strichcode-Ablauf neu (ein Weg, Ergebnis wie P3) | Z2
  - Stand: gebaut, noch nicht von der CI geprüft (kein Mac): `NewBarcodeFlowView` (Kamera, Ergebnis-Karte mit Name, kcal, drei Nährwerten, Menge in g/Portion, Mahlzeit, „Eintragen“ über `Booking.commit`; unbekannter Code: Etikett lesen oder von Hand anlegen; ohne Netz: Hinweis, nochmal oder von Hand), `NewBarcodeLogic` ohne Oberfläche, Texte `np11.*`, Tests `NewBarcodeTests`. „Strichcode“ im Blatt „Eintragen“ (`NewEntrySheet`) öffnet den Ablauf direkt, `RootView` unverändert. Abhaken nach grüner CI.
- [x] P12 (belegt Z1, 5.12. 04:00 UTC, weil Z2 erst 7:23 Wien startet) Fortschritt-Seite: Gewichtskurve mit Zieldatum, Wochen-Kalorien, Serie; Wochen-Vorschlag des lernenden Verbrauchs | Z2
  - Stand: NewProgressView + NewProgressSummary (Gewicht mit Kurve 90 Tage und Zielmonat, Wochen-Balken gegen Tagesziel, Serie, Wochen-Vorschlag nur wenn heute einer da ist), Reiter Fortschritt in RootView nur bei neuer Oberfläche; Tests NewProgressTests; nicht kompiliert (kein Mac), CI-Lauf offen
- [x] P13 (belegt Z1, 5.12. 04:00 UTC) Profil schlank: Angaben, Ziele, Erinnerungen, Apple Health, Abo, Export/Sicherung, Hilfe, Rechtliches | Z2
  - Prüfer-Auflage Angaben: Stand 5.12. – `NewPersonalDataView` (Geschlecht, Geburtsjahr ab 18, Größe), Neurechnung in `PersonalDataUpdate.apply` über `GainPlan.make` + Schutzprüfung, „Fragen neu beantworten“ mit Rückfrage, Name von dort erreichbar; Tests `PersonalDataUpdateTests`. Grün mit 6ac3936d.
  - Stand: gebaut, noch nicht von der CI geprüft (kein Mac): `NewProfileView.swift` (neun Zeilen in Karten, `NewProfileRows` ohne Oberfläche), Reiter in `RootView` bei `NewSurface.isOn`, Texte `np13.*`, Tests `NewProfileTests`. Offen: Geburtsjahr, Größe und Geschlecht haben keine bestehende Änderungsseite (Zeile „Angaben“ öffnet vorerst den Profilnamen). Abhaken nach grüner CI.
- [x] P14 (belegt Z1, 5.12. 04:31 UTC) Training- und Gewicht-Blätter | Z2
  - Stand: gebaut, noch nicht von der CI geprüft (kein Mac): `NewQuickSheets.swift` (`NewTrainingSheet`, `NewWeightSheet`), Rechenlogik `NewQuickSheetsLogic`, Verdrahtung in `performEntryChoice` bei `NewSurface.isOn`, Texte `np14.*`, Tests `NewQuickSheetsTests`. Abhaken nach grüner CI.
- [ ] P15 (erster Teil 5.12. 11:40 UTC von Z2 an Z1 zurück: PRUEFLISTE.md aus docs/durchklick-2026-12-04.md, UI-Rundgang-Gerüst) Tests: UI-Rundgang Hauptablauf in der CI, Bildschirmfotos aller neuen Seiten, Prüfliste Niels' 17 Punkte | Z1

## Schluss (Z1)
- [ ] P16 Zusammenführen, Gesamtprüfung (Prüfer-Strang), Abgleich Cal-AI-„nicht übernehmen“-Liste, TestFlight | Z1
- [ ] P17 Gerätetest durch Niels als nummerierte Liste, Fehler beheben | Z1 + Z2

## Zeit (Schätzung, Kalendertage ab Freigabe 5.12.)
- Plan (eigenes Aussehen), nur Z1: Testfassung 14.–20.12.
- Plan mit Z2 parallel: Testfassung ca. 11.–16.12. (P1 bleibt Engpass; Zusammenführen kostet etwa 1 Tag).
- „Näher an Cal AI“: erste Ansicht 1–2 Tage früher, aber vor dem Einreichen 3–5 Tage Umgestaltung; insgesamt später fertig.

## Messung des Testlaufs (je Paket)
Spalten: Beginn (UTC) · zusammengeführt (Commit, UTC) · Nacharbeit ja/nein · Konflikte · Rückfragen an Niels.

| Paket | Zugang | Beginn | Zusammengeführt | Nacharbeit | Konflikte | Rückfragen |
|---|---|---|---|---|---|---|
| Fehler aus Durchklick (5 Punkte) | Z1 | 4.12. 19:38 | 5b930d63, 19:41 (grün) | nein | keine | keine |
| P0 Schalter neue Oberfläche | Z1 | 4.12. 19:52 | 1241f5b7, grün mit 82f7f7f2 | nein | keine | keine |
| P1 Speicher-Dienst | Z1 | 4.12. 19:52 | f9f7f249, grün mit 82f7f7f2 | ja (Test-Kompilierfehler @MainActor, 1 Zeile) | keine | keine |
| P9 Datenbank-Format | Z2 → Z1 | 5.12. (Z2 still ab 06:23 UTC, Z1 ab 11:40 UTC) | 8df0f8be, grün mit 044d94b4 | | keine | Spaltennamen BLS offen (MRI-Doku) |
| P15 Prüfliste, Gerüst | Z2 → Z1 | 5.12. (Z2 still ab 06:23 UTC, Z1 ab 11:40 UTC) | 6a6d515e, 5.12. 11:46 | | keine | UI-Test-Ziel fehlt in project.yml |
| P10 Suchen-Blatt | Z2 → Z1 | 5.12. 11:40 UTC | df4459ea, grün mit 044d94b4 | | 1 (Strings-Ende) | keine |
| P2 Gestaltungswerte | Z1 | 4.12. 20:35 | daf87d1f, grün mit 8881d910 | nein | keine | keine |
| P3 Durchstich (Heute neu) | Z1 | 4.12. 20:38 | 8881d910, grün | nein | keine | keine |
| P4+P5 Heute fertig, Plus-Knopf | Z1 | 5.12. 03:00 | 3380205a, grün mit 0f327e59 | nein | 1 (Strings-Ende) | keine |
| P6 Fragebogen | Z1 | 5.12. 03:05 | 7c43b6c2, grün mit 0f327e59 | ja (Test verglich ganzen Plan) | 1 (Strings-Ende) | keine |
| P7 Teil 1 Bezahl-Regeln | Z1 | 5.12. 03:00 | d830c1c2, grün mit 0f327e59 | nein | keine | keine |
| P8 Texte | Z1 | 5.12. 03:46 | 6e15e701, grün mit fad67726 | nein | keine | keine |
| P12 Fortschritt | Z1 | 5.12. 04:00 | d59d2608 + cea4e7de (Serie aus wie Fassung 4.1), grün mit c6302b84 | ja (fehlender Import PhotoCore) | keine | keine |
| P11 Strichcode | Z1 | 5.12. 04:31 | beec8030, grün mit c6302b84 | nein | 1 (Strings-Ende) | keine |
| P14 Training/Gewicht | Z1 | 5.12. 04:31 | 6954e94a, grün mit c6302b84 | nein | keine | keine |
| P13 Profil | Z1 | 5.12. 04:00 | b3aa1b63, grün mit c6302b84 | nein | 1 (Strings-Ende) | später an Niels: eigene Angaben-Seite (Größe, Geburtsjahr, Geschlecht) gibt es nicht |

P0-Stand: `Sources/NewSurface.swift`, ab Werk aus; Ansehen mit Startargument `-newSurface YES`. Neue Oberfläche zeigt Heute, Fortschritt, Profil; Tagebuch abgeschaltet (nicht gelöscht), Sprünge dorthin landen auf Heute. Test `NewSurfaceTests`.

## Dauer-Vorrat (Aufgaben ohne Ja, nie leer lassen; Stand 5.12. 14:00 UTC)

- [x] D1 P4-Sicherung einmischen, sobald `PendingScan.restored` in hebc7k ist (lokaler Zweig p4-restore, 15e6f2db)
- [x] D2 (Haken -shotPending und -showTargets fertig, Fotolauf nach grünem Bau) Fotolauf P4: Kartenzustände (fertig nach Neustart), Fortschritt mit Gewichtsveränderung und im Schutzfall ohne (Prüfer Punkt 5); Bild-Haken `-shotPending`
- [x] D3 Datenblatt-Text (auf p4-restore) prüfen: lokale Sicherung fertiger Foto-Auswertungen (7 Tage, nicht in iCloud) erwähnen, falls das Datenblatt Speicherorte nennt
- [x] D4 Tests ergänzen: NewTodaySummary mit Wechsel des Tages, NewSearchLogic Randfälle (leere Eingabe, Umlaute)
- [x] D5 P8 Wortprüfung: Mahlzeit-Detail und Wasser-Karte auf „ca.“ ohne „ungefähr“ (PRUEFLISTE P3)
- [x] D6 P15 Teil 2: UI-Test-Ziel in project.yml vorbereiten (nur App-Datei, Kern unberührt)
- [x] D7 (9.12.: GP-0291 Bilanz-Karte mit Schritten aus Apple Health und Verbrauch neben der Tagesbilanz) Cal-AI-Lücken hinter dem Schalter: Schritte-Karte auf Heute aus Apple Health (nur Anzeige), Verbrauch neben Tagesbilanz (PRUEFLISTE P17)
- [~] D8 (5.12.: Liste um Abschnitt E ergänzt; Bilder folgen nach dem nächsten Fotolauf) Stufe-2-Vorschlagsliste mit Bildern der nahen Fassung ergänzen (nur Liste, kein Bau)
- [x] D10 Foto-Ergebnis: nach dem Eintragen gleich „Merken“ (neue Oberfläche)
- [x] D11 Englische ns.*-Texte gegenlesen (natürlich, kurz), Sonnet-Helfer
- [x] D12 Prüfer-Paket: Bilder n11b, n16b plus Fortschritt nach Fotolauf ablegen und melden
- [x] D13 VoiceOver: Ringe und Makro-Kacheln auf Heute und Tagesziele mit einer gesprochenen Zeile („Eiweiß, 80 von 150 Gramm“) (geprüft 5.12.: Ringe sind ausgeblendet, Kachel und Zeile werden als eine Zeile mit Wert, Ziel und Name gelesen; nichts zu ändern)
- [x] D14 Leere Zustände der neuen Oberfläche prüfen (kein Plan, keine Mahlzeit, kein Gewicht) und Tests dazu (Heute hatte schon testEmptyDayShowsFullTarget; Fortschritt: zwei neue Tests)
- [x] D15 Test: geänderte Tagesziele (NutritionGoalEdit.apply) wirken sofort auf Heute (NewTodaySummary-Ziele) und Fortschritt (Wochenbalken-Ziel) (Test testSavedGoalsReachToday; Fortschritt nutzt denselben Plan-Weg)
- [x] D16 Tagesziel-Blatt: Eingabe außerhalb der Grenzen zeigt vor dem Speichern, auf welchen Wert gekappt wird (kein stilles Ändern) (Hinweis „Wird als … gesichert.“ unter der Eingabe)
- [x] D17 Heute: Wisch-Aktionen (Merken, Noch einmal eintragen, Löschen) zusätzlich per langem Drücken (Kontextmenü), für Leute, die das Wischen nicht kennen
- [x] D18 (5.12.: Diagramm liest je Tag eine Zeile, leere Tage „nichts eingetragen“) Fortschritt: Wochenbalken für VoiceOver als eine Zeile je Tag („Montag, 2.100 von 2.800 kcal“)
- [x] D19 Suche umfangreich (Inhaber 5.12.): neue Open-Food-Facts-Suche (search.openfoodfacts.org, Land zuerst, alte Suche als Rückfall), USDA-Grundlebensmittel in TestFlight an, 10 statt 5 Grundtreffer
- [ ] D20 BLS 4.0 (7.140 deutsche Lebensmittel und Gerichte) einspielen, sobald Niels Ja sagt (Fragebogen-Karte: Download über Chrome + Anfrage MRI); GermanFoodSearch ist fertig
- [x] D21 (5.12.: „N weitere Treffer zeigen“ statt fester 20, Reiter da) Suche: „Mehr laden“ (zweite Seite der Open-Food-Facts-Treffer) und Reiter wie im Vorbild (Alle / Meine Mahlzeiten / Meine Lebensmittel / Gespeichert) prüfen
Lücken aus dem Cal-AI-Abgleich 5.12. (/mnt/project-files/gainplate/neuaufbau/abgleich-calai-5-12.md), Reihenfolge = Bauplan, eigenes Ersetztes kommt hinter einen Schalter (FASSUNGEN.md):
- [x] D22 Heute als Wisch-Karten (3 Seiten mit Punkten): Kalorien + Makros / Ballaststoffe, Zucker, Natrium / Schritte, Verbrannt, Wasser (Schritte folgen mit Training D26)
- [x] D23 Umschalter „übrig / gegessen“ beim Antippen der Kalorienzahl
- [x] D24 Wasser-Blatt (Schnellknöpfe Glas, Flasche, große Flasche, Zahlfeld) auf der neuen Oberfläche (als Schnellknöpfe auf der Wasser-Karte)
- [x] D25 Suche mit Reitern Alle / Meine Mahlzeiten / Meine Lebensmittel / Gespeichert; „Lebensmittel anlegen“ und „Mahlzeit erstellen“ (mit Strichcode-Bestandteil) direkt erreichbar
- [x] D26 Training erfassen (Art, Intensität, Dauer, Ergebnis) mit Eintrag in der Heute-Liste (Eintragen gab es schon; Tagesziel bleibt unverändert bis Niels zu D7 entscheidet)
- [~] D27 Foto-Ergebnis, Mahlzeit-Detail und Mengen-Blatt im Aufbau der neuen Oberfläche (Mahlzeit-Ansicht: Kopf mit großer Zahl und Nährwerten; Foto-Ergebnis und Mengen-Blatt offen)
- [x] D28 Fortschritt: Tageskalorien als Makro-Stapel mit Durchschnitt und Wochen-Umschalter, Wöchentliche Energie, BMI (im Schutzfall aus) (Wöchentliche Energie und Verbrauchsänderung folgen mit D7)
- [~] D29 Serie und Abzeichen-Blatt, Fortschrittsfotos auf der neuen Oberfläche (Schutzregeln bleiben) (Fortschrittsfotos drin; Serie bleibt aus, „Serien offen“ ist eine Entscheidung von Niels, Frage im Fragebogen)
- [x] D30 Tagesscore-Blatt mit Erklärseite (eigene Texte) (als Tagesübersicht ohne Punktzahl und ohne Rot, Schutz vor Druck; Punktzahl wäre Stufe-2-Frage)
- [x] D31 (5.12.: Einstellungen, Sprache, Gewichtsverlauf, Farben-Seite, Fragebogen-Seiten Ernährungsform und Wünsche fertig; Vorname geht im Kern nicht) Profil-Unterseiten (Einstellungen, Gewichtsverlauf, Ringfarben erklärt) und fehlende Fragebogen-Seiten (Zeile Einstellungen im Profil; Gewichtsverlauf, Ringfarben und Fragebogen-Seiten offen)
- [x] D32 (5.12.: Knopf „Alle Wiegungen“ auf Fortschritt öffnet die vorhandene Liste mit Berichtigen, Löschen, Nachtragen) Gewichtsverlauf als eigene Profil-Unterseite (Liste aller Wiegungen mit Datum, Wischen zum Löschen, Trend daneben)
- [x] D33 (5.12.: Seite fertig, erreichbar aus der Tagesübersicht beim Antippen des Rings) Seite „Ringfarben erklärt“ (eigene Texte, was jede Farbe auf Heute bedeutet), erreichbar aus dem Profil und per Info-Knopf auf Heute
- [x] D34 (5.12.: Mengen-Blatt zeigt oben große Zahl und drei Nährwerte, rechnet beim Tippen mit; Knöpfe und Haushaltsmaße bleiben) Mengen-Blatt im Aufbau der neuen Oberfläche (große Zahl, Schnellwahl ½ / 1 / 1½ / 2, Gramm-Feld)
- [x] D35 (5.12.: leere Zustände da, Test testMoreOnlineCount) Leere Zustände und VoiceOver der neuen Suche-Reiter (Meine Mahlzeiten, Meine Lebensmittel, Gespeichert) prüfen, Tests für NewSearchLogic ergänzen
- [-] D36 (5.12. zurückgestellt: neue Profil-Seite hängt an Suchindex und Wegekarte, zu viel Umbau für eine Info-Seite; erreichbar über die Tagesübersicht) „Was die Farben bedeuten“ zusätzlich im Profil (Zeile Hilfe oder Einstellungen) erreichbar machen
- [x] D37 (5.12. geprüft: Strichcode-Ergebnis und Foto-Ergebnis haben schon große Zahl und Nährwerte; Feinschliff gehört zu Stufe 2) Strichcode-Ergebnis und Foto-Ergebnis: gleicher Kopf (große Zahl, drei Nährwerte) wie Mahlzeit und Mengen-Blatt (Rest von D27)
- [x] D38 (5.12. 18:00 UTC Lauf 47549611634 fertig, aber Bilder zeigen die alte Oberfläche: Startargument wurde seit 259454da nicht erkannt, behoben in D95) (5.12. 17:45 UTC Lauf 47549611634 gestartet, Kopf aedd23a1) Fotolauf (privat) der neuen Oberfläche nach dem nächsten grünen Kopf; Bilder Heute-Karten, Tagesübersicht, Farben-Seite, Suche-Reiter, Mengen-Blatt in pruefer-bilder ablegen und zu D8 verlinken
- [x] D39 (5.12. geprüft: Gespeichert folgt der eigenen Reihenfolge, sonst neueste zuerst; bleibt so) Gespeichert-Reiter der Suche: Lebensmittel und Gerichte gemischt nach zuletzt benutzt sortieren (wie Leitbild), Test dazu
- [x] D40 (5.12. geprüft: Uhrzeit steht schon unter jedem Eintrag) Heute-Liste: Uhrzeit je Eintrag klein rechts (wie Leitbild), nur wo Zahlen gezeigt werden
- [x] D41 (5.12.: Seiten „Wie isst du?“ und „Was möchtest du noch erreichen?“ vor der Gesundheitsfrage; Anzeige unter Meine Angaben offen) Fragebogen: Seiten „Was möchtest du erreichen?“ (Mehrfachwahl) und „Ernährungsform“ (Auswahl) wie Leitbild Nr. 19/20; Antworten nur auf dem iPhone, sichtbar unter Meine Angaben, ändern den Plan nicht (Vorname geht nicht: Kern hat keine Texteingabe-Frage)
- [x] D42 (5.12.: Knopf „Werte jetzt anpassen“ öffnet die Tagesziel-Seite, nicht im Schutzfall) Fertiger Plan: Werte antippen zum Ändern (Leitbild Nr. 30), falls PlanRevealView in der App liegt; sonst Knopf „Ziele anpassen“ zur Tagesziel-Seite
- [x] D43 (5.12.: Zeile „Sprache“ unter Profil → Einstellungen) Profil: Zeile „Sprache“ öffnet die iPhone-Einstellungen der App (Sprache je App, Leitbild Nr. 95), ohne eigene Sprachwahl
- [x] D44 (5.12.: Karte unter Meine Angaben, speichert sofort) Meine Angaben: Ernährungsform und Wünsche aus D41 anzeigen und ändern können
- [x] D45 (5.12.: Grundlebensmittel passend zur Ernährungsform zuerst, nichts ausgeblendet) Vegetarisch/vegan aus D41 nutzen: in der Suche passende Grundlebensmittel zuerst (nur Reihenfolge, nichts ausblenden), Test
- [x] D46 (5.12.: Feld labels_tags, vegan/vegetarisch Gekennzeichnetes zuerst) Online-Treffer (Open Food Facts) ebenfalls nach Ernährungsform ordnen, über die Kennzeichen vegan/vegetarisch der Produkte (labels_tags), nur Reihenfolge
- [ ] D47 Fragebogen-Seite „Verbrannte Kalorien zum Tagesziel?“ (Leitbild Nr. 23) vorbereiten, aber aus, bis Niels Frage 7 beantwortet
- [x] D48 (5.12.: Vorschau-Kachel über der Erinnerungsfrage nach dem ersten Foto, neue Oberfläche) Mitteilungen: eigene kurze Vorschau-Karte („So sieht eine Erinnerung aus“) vor der iPhone-Abfrage (Leitbild Nr. 25), nur wo die App heute schon fragt
- [x] D49 (5.12.: Selbstprüfung gemacht, Typangabe bei FoodGroup ergänzt; bleibt Regel vor jedem Push) Selbstprüfung ohne Mac: alle heute neuen Swift-Stellen gegen typische Kompilierfehler lesen (Optional-Bindungen, fehlende Importe, ViewBuilder-let), vor jedem Push
- [x] D50 (5.12.: Karte unter dem Gewicht, nur Zeiträume mit zwei Wiegungen, Test) Fortschritt: Gewichtsveränderungen als Liste 3 / 7 / 14 / 30 / 90 Tage / gesamt am Trend (Leitbild Nr. 77), nicht im Schutzfall, Test
- [x] D51 (5.12.: Zeile unter „Gewicht eintragen“, Wiegetag aus den Erinnerungen, Test) Fortschritt: Zeile „Nächstes Wiegen in N Tagen“ nach dem Wiege-Rhythmus der Erinnerungen (Leitbild Nr. 75), nicht im Schutzfall
- [x] D52 (5.12.: Feld „Eigener Wert“, höchstens 1.500 kcal, Ziel unverändert, Test) Training: Weg „kcal selbst eintragen“ neben dem Richtwert (Leitbild Nr. 51/53), mit Obergrenze wie Stufe-2-Punkt 10, Ziel bleibt unverändert
- [x] D53 (5.12.: Knöpfe ½ / 1 / 1½ / 2 bei jeder Einheit, Gramm bleibt) Mengen-Blatt: Anzahl Portionen mit ½-Schritten, wenn eine Portion bekannt ist (Leitbild Nr. 62), Gramm bleibt daneben
- [x] D54 Kurzanleitung beim ersten Foto (3 kurze Seiten, eigene Texte und SF-Symbole, „Verstanden“), danach nie wieder (Leitbild Nr. 68)
- [x] D55 (5.12.: Antippen des Kopfs springt zu „Werte“; „Zurücksetzen“ geht nicht, der Ursprungswert wird nicht gespeichert) Mahlzeit-Detail: kcal-Zahl im Kopf antippen öffnet das Werte-Feld, mit „Zurücksetzen“ auf den Ursprungswert (Leitbild Nr. 63)
- [x] D56 (5.12.: Plakette „+38“ / „−38“ neben der großen Zahl, Test) Mengen-Blatt: kleine Plakette mit der Änderung gegenüber der Ausgangsmenge („−38 kcal“) an der großen Zahl (Leitbild Nr. 62)
- [x] D57 (5.12. geprüft: leerer Zustand mit Satz und Knopf „Eintragen“ ist schon da) Heute: leere Karte am ersten Tag mit einem Satz und einem Knopf („Erste Mahlzeit eintragen“), Stufe-2-Punkt 12, nur neue Oberfläche
- [x] D58 (5.12.: Heute zeigt bei leerem Namen die Mahlzeit nach Tageszeit, Test) Mahlzeit bekommt immer einen Namen nach Tageszeit, wenn keiner da ist (Stufe-2-Punkt 11), Test
- [x] D60 (5.12.: Prozentzahl im Ring, Häkchen bei 30/60/90 %, nur neue Oberfläche) „Plan wird erstellt“: Prozentzahl, die mit den drei Häkchen mitläuft (Leitbild Nr. 28), ohne künstliche Wartezeit zu verlängern
- [x] D61 (5.12.: Themen Eintragen, Ziele, Abo, Daten füllen die Suche, Test) Hilfe-Zentrum: Themen-Knöpfe oben (Erfassen, Ziele, Abo, Daten) statt nur Artikelliste (Leitbild Nr. 44), nur neue Oberfläche
- [x] D62 (5.12.: Lesezeichen-Symbol über dem Satz) Suche, Reiter Gespeichert: leerer Zustand mit Symbol und Satz, wie man etwas speichert (Lesezeichen), Leitbild Nr. 56
- [x] D63 (5.12.: Umschalter Diese / Letzte / Vor 2 / Vor 3, Test) Fortschritt: Wochen-Umschalter für Tageskalorien prüfen (Diese / Letzte / vor 2 / vor 3 Wochen, Leitbild Nr. 80); fehlt er, bauen mit Test
- [x] D64 (5.12.: Karte „So scannst du“ mit „Alles klar“, danach Hinweis klein) Barcode: einmalige Einweisung mit „Alles klar“ statt dauerhaftem Hinweistext (Leitbild Nr. 70), Hinweis danach klein
- [x] D66 (5.12.: NewSurfacePrefs.allKeys in „Alles löschen“; Ernährungsform liegt in den Fragebogen-Antworten und geht mit ihnen) „Alles löschen“ und „Fragen neu beantworten“: neue Merker der neuen Oberfläche (ns.barcodeIntroSeen, ns.kcalShowsEaten, Ernährungsform) mit zurücksetzen, Test über die Schlüsselliste
- [x] D67 Fortschritt: VoiceOver-Zeilen für Gewichtsveränderungen und Wochen-Umschalter prüfen (eine Zeile je Eintrag), Test der Texte
- [x] D65 Apple Health: kurze Anleitung „So gibst du Zugriff frei“ mit Knopf zu den iPhone-Einstellungen, falls abgelehnt (Leitbild Nr. 98)
- [x] D59 Wiederwert: Stand lesen (Zweig, APP.md, SOLL.md) und Dauer-Vorrat für den Strang ab 9.12. als Liste in /mnt/project-files/wiederwert/vorrat-entwurf.md vorbereiten (kein Repo, kein Bau; dieser Strang ändert nur GainPlate)
- [x] D68 Fortschritt: Karte „Änderungen im Energieverbrauch“ (3 bis 90 Tage, aus dem lernenden Verbrauch, nur Anzeige), im Schutzfall aus (Leitbild Nr. 82)
- [x] D69 Foto-Ergebnis (MealResultView) auf der neuen Oberfläche über SurfaceStyle: Karten, Abstände, Knöpfe (nur Aussehen, Abläufe gleich)
- [x] D70 Mahlzeit-Detail (MealDetailView) auf der neuen Oberfläche über SurfaceStyle (nur Aussehen)
- [x] D71 Plan nach dem Fragebogen (PlanRevealView): Karten auf der neuen Oberfläche über SurfaceOrCard (nur Aussehen)
- [x] D72 Fortschritt: Energie-Karte (D68) im Fotolauf prüfen und Wochen-Umschalter-Abstand angleichen | Z2
  - Stand 5.12. (Z2, Zweig claude/zugang2-gainplate-D72): Umschalter der Tageskalorien steht jetzt wie der Zeitraum-Umschalter der Gewichtskarte direkt über dem Diagramm (Erklärsatz unter den Titel). Am Code: mit den Beispieldaten (`-seedDemo`) erscheint die Energie-Karte nie (Essen nur an 6 Tagen, die Rechnung braucht mindestens 11), daher fehlte sie in n14/n28. Neu: Bild `privat-n32-fortschritt-energie` mit `-shotEnergy YES` (Beispieltage nur im Speicher, nie gespeichert) und `-scrollTo energy`; Test `testEnergySampleIntake`. Offen: Fotolauf mit n32 ansehen (Zugang 1, Leser-Schlüssel), dann abhaken.
- [x] D73 (5.12.: Health und Hilfe angeglichen; Meine Angaben hatte es schon; Mengen-Blatt bleibt Blatt) Formular-Seiten der alten Oberfläche (Health-Einstellungen, Hilfe, Mengen-Blatt, Meine Angaben) mit surfaceFormBackground angleichen (nur Aussehen)
- [x] D74 Training-Ergebnis (Leitbild Nr. 53): nach „Speichern“ kurze Bestätigung mit Ring-Symbol und kcal-Richtwert, kcal dort änderbar (eigene Gestaltung, Schutzregeln)
- [x] D75 (5.12.: Ballaststoffe, Zucker, Salz waren schon da; neu: großer Kopf mit Plakette im Mengen-Blatt der Datenbank, alte Kacheln aus) Lebensmittel-Detail (Leitbild Nr. 61): im Mengen-Blatt auf der neuen Oberfläche Ballaststoffe, Zucker, Salz zeigen, wenn bekannt (nur Anzeige)
- [x] D76 Gewicht-Blatt: nach dem Speichern kurze Bestätigung im gleichen Stil wie D74 (ohne Zahl im Schutzfall)
- [x] D77 Gewichtsverlauf, Erinnerungen, Export-Seite: surfaceFormBackground auf der neuen Oberfläche (nur Aussehen)
- [x] D78 Plus-Blatt (Leitbild Nr. 49): Zeile „Gespeichert“ öffnet die Suche direkt im Reiter Gespeichert
- [x] D79 (5.12.: kein Wischen in der Kartenliste, stattdessen Entfernen mit „Rückgängig“ 5 s) Suche-Reiter „Gespeichert“: Wischen zum Entfernen eines Lesezeichens mit „Rückgängig“ (eigene Gestaltung)
- [x] D80 (5.12.: vorhandene Artikel Energie und Eigene Lebensmittel um neue Orte ergänzt statt neuer Artikel) Hilfe-Zentrum: kurze Artikel zu Energieverbrauch-Karte (D68) und Gespeichert (D78/D79), eigene Texte DE/EN
- [x] D81 (5.12. ersetzt: Ansichts-Typen ohne UI-Lauf nicht sinnvoll prüfbar; geprüft wird über den Fotolauf D98, Schalter-Lesen hat seit D95 einen Test)
- [x] D82 (5.12.: über den vorhandenen Knopf „Hinweise wieder zeigen“) Hilfe: Knopf „Foto-Kurzanleitung noch einmal zeigen“ (setzt den Merker aus D54 zurück), nur neue Oberfläche
- [x] D83 (5.12.: Satz und Knopf gab es; jetzt als Karte mit Symbol) Heute: leerer Tag auf der neuen Oberfläche mit kurzem Hinweis und Pfeil zum Plus-Knopf (eigene Gestaltung, Leitbild leerer Zustand)
- [x] D84 Fortschritt: leere Karten (keine Wiegung, keine Woche) als Karte mit Symbol und einem Satz, wie D83
- [x] D85 Einstellungen › Einheiten: Vorschau-Zeile unter der Wahl (Beispielgewicht in kg bzw. lb), mit Test der Umrechnung
- [x] D86 (5.12. umgedeutet: Springen nicht nötig, Detail öffnet man aus der Tagesliste; stattdessen Zeile „Eingetragen für …“ bei Einträgen von anderen Tagen) Mahlzeit-Detail: Tag des Eintrags zeigen
- [x] D87 Suche: Treffer „Zuletzt“ zeigen bei Einträgen von gestern oder älter den Tag klein mit (eine Zeile)
- [x] D88 Gewichtsverlauf: Einheit aus den Einstellungen (vorher fest „kg“), auf der neuen Oberfläche Wochentag und Veränderung zur Wiegung davor
- [x] D89 Erinnerungen-Seite: Vorschau der Mitteilung wie im Foto-Ergebnis (D48) über den Schaltern, nur neue Oberfläche
- [x] D90 Fest geschriebenes „kg“ an drei Stellen (Plan-Ziel, Trend-Kopf in Einsichten und Detail) auf die gewählte Einheit umgestellt; Gramm bei Lebensmitteln bleiben
- [x] D91 Plan-Weg und Jahresrückblick: Gewichtsachse und Tempo-Satz in der gewählten Einheit
- [x] D92 Plan-Seite (PlanScreen Zeile 179) und Wochen-Hinweis „weekly.loss.d“: Tempo in der gewählten Einheit wie D91
- [x] D93 Geprüft: T() rechnet „N kg“ im fertigen Text schon selbst um (Units.localize, L10n.swift); keine Änderung nötig. D90–D92 bleiben richtig, weil sie nur Stellen ohne T() oder mit fertiger Einheit betreffen
- [x] D94 Test: Units.localize lässt Texte mit „lb“ unverändert und rechnet „0,3 kg/Woche“ um (Schutz gegen doppelte Umrechnung)
- [x] D95 (5.12.: Auswertung ergab Fehler: `-newSurface YES` kam als Text an, `as? Bool` schlug fehl; behoben mit bool(forKey:) und Test) Fotolauf D38 auswerten: Bilder entschlüsseln, je Seite eine Zeile Befund in pruefer-bilder, Abweichungen als neue D-Aufgaben
- [x] D96 Erinnerungen: Vorschau-Text passt sich an, wenn nur die Wiege-Erinnerung an ist (eigener Text, Schutzfall ohne Wiegen)
- [x] D97 Erinnerungen: Zeile „Nächste Erinnerung: …“ (Tag und Uhrzeit aus ReminderTimes), nur Anzeige
- [x] D98 Privaten Fotolauf nach grünem Kopf mit dem Fix aus D95 wiederholen und neue Oberfläche Seite für Seite auswerten
- [x] D99 Profil: Fassung und Bau-Nummer klein unten (für Rückmeldungen aus TestFlight)
- [x] D100 Mengen-Blatt eigener Lebensmittel: Portions-Knöpfe aus D53 (½, 1, 1½, 2) auch dort, wenn eine Portion bekannt ist
- [x] D101 Fortschritt: Gewichtskarte zeigt Ziel und „noch X“ in einer Zeile, Schutzfall unverändert (prüfen gegen Leitbild Nr. 75)
- [x] D102 Mengen-Blatt eigener Gerichte: ½ Portion als Knopf (neue Oberfläche), wie D100
- [x] D103 Fortschritt: Gewichtsdiagramm mit Zeitraum-Umschalter auf VoiceOver prüfen (Wert je Zeitraum vorlesen)
- [x] D104 Heute: Wochenleiste, jeder Tag mindestens 44 Punkte breit und hoch antippbar (contentShape/frame prüfen), VoiceOver-Name je Tag
- [x] D105 Fortschritt: Wochenbalken (Kalorien je Tag) mit Vorlesetext je Balken (Tag + Wert in Worten) (war schon durch D18 erledigt)
- [x] D106 Suche: Leerer Suchtreffer zeigt Knopf „Eigenes Lebensmittel anlegen“ mit übernommenem Suchwort
- [x] D107 Profil: Zeile „Daten exportieren“ zeigt vorab, was in der Datei steht (Mahlzeiten, Gewicht, Einstellungen) | Paket GP-0007 (Z2), vor Zusammenführen Schlussprüfung Klasse X | übernommen 6.12. (GP-0007, nach XP-0001)
- [x] D108 Heute: nach Löschen einer Mahlzeit 5 Sekunden „Rückgängig“ (wie D79 in der Suche)
- [x] D109 Eigene Lebensmittel: Liste mit Suchfeld ab 10 Einträgen (Suchfeld gibt es schon in „Eigene Lebensmittel und Gerichte“)
- [x] D110 Heute: Training löschen ebenfalls mit 5 Sekunden „Rückgängig“
- [x] D111 Gewicht-Verlauf: Eintrag löschen mit 5 Sekunden „Rückgängig“
- [x] D112 Eigene Gerichte: Gericht löschen mit 5 Sekunden „Rückgängig“
- [x] D113 Heute bei größter Schrift: Wischkarten abgeschnitten („ca. 1.60…“, Fotolauf D98 n18) → Höhe wächst mit Schrift, Obergrenze Bedienungshilfen 1
- [x] D114 Fotolauf nach D113 wiederholen: n18 ohne abgeschnittene Texte prüfen
- [x] D115 Eintragen-Blatt: Reihenfolge der Kacheln wie Leitbild prüfen (Foto, Strichcode, Suchen, Gespeichert, Training, Gewicht) und VoiceOver-Reihenfolge (Fotolauf n12: Reihenfolge stimmt)
- [x] D116 Profil: Zeile „Hilfe“ steht im Fotolauf mal oben, mal nicht (n16 vs n17) – Reihenfolge vereinheitlichen (bewusst: im Schutz-Zustand steht Hilfe oben, Essstörungs-Hilfe)
- [x] D117 Foto-Ergebnis: Knopf „Ins Tagebuch eintragen“ war orange (Kern-Stil), auf neuer Oberfläche jetzt schwarz wie alle Hauptknöpfe (Fotolauf n08)
- [x] D118 Weitere Kern-Knöpfe (.buttonStyle(.primary)) in GainPlate-Ansichten auf der neuen Oberfläche suchen und auf surfacePrimaryButton umstellen (Bezahlseite bewusst ausgenommen bis 12.12.)
- [x] D119 Foto-Ergebnis: grauer Hilfetext unter „ca. 750 kcal“ sehr klein und blass; Lesbarkeit (Kontrast mind. 4,5:1) prüfen
- [ ] D120 Nach 12.12.: Bezahlseite (PremiumViews) Knöpfe auf surfacePrimaryButton umstellen | Z2
- [x] D121 Fotolauf D114 auswerten: schwarze Hauptknöpfe überall, Foto-Ergebnis, größte Schrift (Fotolauf 42ef4b22 ausgewertet)
- [x] D122 Übrige `.foregroundStyle(.secondary)` in neuen-Oberflächen-Ansichten (Suche, Portionen, Detail) auf style.secondaryText prüfen (Kontrast) (neue Ansichten nutzen schon style; Erinnerungs-Vorschau angepasst)
- [x] D123 Mahlzeit-Detail (DiaryView/MealDetailView) auf neuer Oberfläche: Grautexte auf style.secondaryText (Kontrast)
- [x] D124 Portionsblatt (FoodLookupSection) auf neuer Oberfläche: Grautexte auf style.secondaryText
- [x] D125 Eigene Lebensmittel/Gerichte-Ansichten (OwnFoodViews, OwnDishViews): Grautexte auf Color.surfaceSecondary
- [x] D126 Gewicht-Verlauf und Hilfe: Grautexte auf Color.surfaceSecondary
- [x] D127 Erinnerungen-, Einstellungen- und Apple-Health-Seiten: Grautexte auf Color.surfaceSecondary
- [x] D128 Fotolauf: Bild „Alle Wiegungen“ (Gewicht-Verlauf) in die private Fotoliste aufnehmen, falls es fehlt (nur GainPlate-Dateien)
- [x] D129 Fotoliste: „Eigene Lebensmittel“ auf der neuen Oberfläche (Suche, Reiter Lebensmittel) als privates Bild
- [x] D130 Fotoliste: Erinnerungen-Seite auf der neuen Oberfläche als privates Bild (Vorschau-Karte D89 prüfen)
- [x] D131 Fotolauf D114 (mit n20–n22) auswerten: Wiegungen-Liste, Reiter Lebensmittel, Erinnerungen-Vorschau (Fotolauf 42ef4b22 ausgewertet)
- [x] D132 Fotoliste: Apple-Health-Seite neue Oberfläche (-adPage health) als privates Bild
- [x] D133 Fotoliste: Einstellungen-Seite (Einheiten-Vorschau D85) auf neuer Oberfläche als privates Bild
- [x] D134 Fotoliste: Hilfe-Center neue Oberfläche (-showHelpCenter) als privates Bild
- [x] D135 Fotoliste: Mahlzeit-Detail neue Oberfläche (-shotDetail) als privates Bild, Tageszeile D86 prüfen
- [x] D136 Fotoliste: Portionsblatt neue Oberfläche (-shotPortion) als privates Bild, Delta-Kopf D75 prüfen
- [x] D137 Fotoliste: Gewicht-eintragen-Blatt (neue Oberfläche) als privates Bild
- [x] D138 Fotoliste: Training-eintragen-Blatt (neue Oberfläche) als privates Bild
- [x] D139 Fotoliste: Fortschritt in dunkler Darstellung als privates Bild
- [x] D140 Fotoliste: Profil in dunkler Darstellung als privates Bild
- [x] D141 Fotolauf D114 (n20–n30) Seite für Seite auswerten und Funde als neue D-Aufgaben eintragen (Fotolauf 42ef4b22 ausgewertet)
- [x] D142 Hilfe-Artikel zur neuen Oberfläche: „Rückgängig nach Löschen“ (5 Sekunden) kurz erklären (DE+EN)
- [x] D143 Hilfe: Artikel „Wochenleiste“ (Ring = Ziel erreicht, Punkt = Einträge) für die neue Oberfläche
- [x] D144 Hilfe: Artikel-Suche findet „Rückgängig“, „Wochenleiste“, „Lesezeichen“ (Suchwörter prüfen, nur GainPlate-Hilfe) (Suche liest den Artikeltext, der die Wörter auf der neuen Oberfläche enthält)
- [x] D145 Portionsblatt: Schnellwahl-Knöpfe (½, 1, 2 Portionen) mindestens 44 pt hoch und mit Vorlesetext
- [x] D146 Mengen-Blatt eigener Lebensmittel (AmountSheet): Schnellwahl-Knöpfe 44 pt und „ausgewählt“ für VoiceOver
- [x] D147 Fotolauf: Bild n31 Portionsblatt prüfen (gewählter Knopf dunkel, Kopf mit Delta) (Fotolauf 42ef4b22 ausgewertet)
- [x] D148 Foto-Ergebnis: Knöpfe „Alles / Etwa die Hälfte / Menge ändern“ auf neuer Oberfläche: gewählt dunkel (wie D145), 44 pt (schon erfüllt: 44 pt, gewählt dunkel über gpChoice, Fotolauf n08)
- [x] D149 Fotolauf n29: Training-Blatt prüfen (Ring nach Speichern D74, Knopf schwarz) (Fotolauf 42ef4b22 ausgewertet)
- [ ] D150 UI-Rundgang (Schema GainPlateUITests) einmal über screenshots.yml-ähnlichen Weg oder Mac laufen lassen; bis dahin nur vorbereitet | Z2 | Paket GP-0014 (nur vorbereiten)
  - Stand 5.12. (Z2, Zweig claude/zugang2-gainplate-D150): Beschriftungen im Test am Code geprüft, alle vorhanden. Ohne CI-Änderung kein Lauf möglich (kein Ablauf startet das Schema). Vorschlag an Z1 (neuer Ablauf `ui-rundgang.yml`, nur von Hand) in `docs/D150-ui-rundgang.md`. Offen: Lauf.
- [x] D151 Tests: NewSearchTab-Werte (all, dishes, foods, saved) und WeightLogLogic.delta mit ausgeblendeten Einträgen (Rückgängig D111) | Z1 begonnen, erledigt 5.12. (NewSurfaceLogicTests)
- [x] D152 Tests: ReminderTimes.nextMeal um Mitternacht und nach dem Abendessen (nächster Tag) | Z1 begonnen, erledigt 5.12. (NewSurfaceLogicTests)
- [x] D153 FASSUNGEN.md: Änderungen D103–D146 der nahen Fassung kurz nachtragen (was, Schalter, alte Fassung bleibt) | Z1 begonnen, erledigt 5.12.
- [x] D154 Englische ns.*-Texte von heute (D104–D146) gegenlesen: natürlich, kurz, gleiche Bedeutung | Z1 begonnen, erledigt 5.12. (gegengelesen; Knopfnamen in Hilfe-Texten wie auf den Knöpfen)
- [x] D155 Stufe-2-Vorschlagsliste (nur Liste, kein Bau): Rückgängig-Leiste, Kontrast-Grau, Schnellwahl-Knöpfe als Vorschläge mit Begründung | Z2
- [x] D156 Neue Oberfläche bei größter Schrift: feste Breiten/Höhen in New*-Ansichten suchen und mit ScaledMetric oder Obergrenze lösen (wie D113) | Z1 begonnen, erledigt 5.12. (Eingabefelder Strichcode-Menge und Training-kcal mit ScaledMetric; übrige feste Größen sind Symbole/Ringe)
- [x] D157 Heute: Makro-Kacheln mit einem Vorlesetext je Kachel („Eiweiß, 98 von 119 Gramm“) prüfen und ergänzen | Z1 begonnen, erledigt 5.12.
- [x] D114 Fotolauf nach D113 (42ef4b22, n01–n31): größte Schrift Kalorienkarte jetzt ganz lesbar; Funde D158–D161
- [x] D121 schwarze Hauptknöpfe (n08 Ergebnis, n27, n29) bestätigt
- [x] D161 Portionsblatt-Bild (n31) öffnete nicht: zweites Blatt zu früh; jetzt 1 s nach dem Suchblatt
- [x] D158 Heute bei größter Schrift: Makro-Kacheln abgeschnitten („98 von…“, n18): bei Bedienungshilfen-Größen untereinander statt nebeneinander | Z1 begonnen, erledigt 5.12. (ab Bedienungshilfen-Größe untereinander)
- [x] D159 Neue Oberfläche: orange Kern-Akzent in Blättern (Schließen/Abbrechen, +/−, Lesezeichen, Hilfe-Themen; n20, n25, n26, n27) auf Oberflächen-Farbe (schwarz) umstellen, nur hinter dem Schalter | Z1 begonnen, erledigt 5.12. (Farbe für die ganze neue Oberfläche, Fotolauf prüft)
- [x] D160 Hilfe „So hängt GainPlate zusammen“ (n25) nennt Tagebuch und Plan, die es auf der neuen Oberfläche nicht gibt: eigene Fassung für Heute / Fortschritt / Profil (DE+EN) | Z1 begonnen, erledigt 5.12. (neue Oberfläche: 4 Bereiche, eigene Texte, Reihen Tagebuch/Plan ausgeblendet)
- [x] D162 Fotolauf nach D157–D160 (3a0070c8) auswerten: n18 Kacheln untereinander, n20/n25–n27 ohne Orange, n25 Hilfe-Karte mit vier Bereichen | Z2 | Z1 erledigt 5.12.: n18 Kacheln untereinander, n25 vier Bereiche, n26 ohne Orange; Fund D166
- [x] D163 Hilfe-Suche: „Profil“ und „Ziel ändern“ finden auf der neuen Oberfläche den Karten-Artikel (Suchwörter in ns.help3.map.body prüfen) | Z1 begonnen, erledigt 5.12. (Kartentext „Ziel ändern“, Test)
- [x] D164 Tabbar-Farbe nach D159: gewählter Reiter schwarz, Foto-Knopf behält seine Farbe? Im Fotolauf prüfen, bei Bedarf Foto-Knopf ausdrücklich färben | Z2 | Z1 erledigt 5.12.: Fotolauf 02b99b39 zeigt gewählten Reiter schwarz, Foto-Knopf bleibt farbig, Lesezeichen schwarz
- [x] D165 Weitere Hilfe-Artikel auf „Tagebuch“/„Plan“-Wörter durchsuchen und für die neue Oberfläche eigene Fassung anlegen (wie D160) | Z1 begonnen, erledigt 5.12. („wo“-Zeilen range, logging, diary, weekly, expenditure)
- [x] D166 Hilfe-Karte neue Oberfläche: Profil-Symbol Person statt Zielscheibe, Fortschritt-Zeile ohne „Einblicke“ (Fund D162) | Z1 5.12.
- [x] D167 Hilfe-Artikeltexte (help3.*.body: diary, weekly, data, subscription, tips.footer) nennen Tagebuch/Plan: eigene ns.-Fassung für die neue Oberfläche (wie D165) | Z1 begonnen, erledigt 5.12. (diary Titel+Text, logging Text; weekly passt schon)
- [x] D168 Hilfe-Karte: Einstellungs-Zeile unter Profil ist sehr lang (n25); auf der neuen Oberfläche kürzen oder weglassen (Profil hat eigene Zeilen) | Z1 begonnen, erledigt 5.12. (Zeilen auf neuer Oberfläche ausgeblendet)
- [x] D169 Tests: AppMapView-Reiterliste der neuen Oberfläche (vier Bereiche) und neue Hilfe-„wo“-Zeilen ohne „Tagebuch“/„Plan“ (DE+EN) | Z1 begonnen, erledigt 5.12. (HelpMapNewSurfaceTests)
- [x] D170 Fotolauf nach D166–D168 (Hilfe-Karte n25, Artikel „Einträge ändern“) auswerten; Hilfe-Artikel-Bild der neuen Oberfläche in die private Liste, falls es fehlt | Z1 erledigt 5.12.: Fotolauf f342d95c-Vorstand, n25 zeigt vier Bereiche mit Person-Symbol, kurze Zeilen; Foto-Symbol bleibt farbig wie der Foto-Knopf
- [x] D171 Hilfe-Artikel „Abkürzungen“ (shortcuts) und „Daten“ (data) auf der neuen Oberfläche gegen die echten Wege prüfen (Profil › Export und Sicherung) | Z1 begonnen, erledigt 5.12. (wo-Zeilen data, shortcuts, subscription)
- [x] D172 Hilfe „Schutz“ (protection.where „Plan: Hinweis ganz oben“) auf der neuen Oberfläche: echte Stelle des Hinweises suchen und eigene wo-Zeile anlegen | Z1 begonnen, erledigt 5.12.
- [ ] D173 Nach 12.12.: Hilfe „Abo“ (subscription.body) nennt „Plan › App und Daten › Premium und Gutschein“; eigene Fassung für die neue Oberfläche (Bezahl-Nähe, darum erst nach 12.12.) | Z2
- [x] D174 Neue Oberfläche bei größter Schrift: Fortschritt-Diagramme (Höhe 140/160) und Foto-Schnellblätter (150×150) im Fotolauf mit größter Schrift prüfen | Z2 | Paket GP-0004 (Z2), übernommen 6.12. 00:25 UTC
- [x] D175 Deutsche ns.-Texte von heute (D157–D172) gegenlesen: einfach, kurz, gleiche Knopfnamen wie in der App | Z1 begonnen, erledigt 5.12. (gegengelesen, keine Änderung nötig)
- [x] D176 Hilfe-Themen-Knöpfe (Eintragen, Ziele, Abo, Daten) auf der neuen Oberfläche: findet jeder Knopf zuerst einen passenden Artikel der neuen Fassung? Reihenfolge prüfen, Test ergänzen | Z1 begonnen, erledigt 5.12. (Test auf neuer Oberfläche; Reihenfolge im nächsten Fotolauf ansehen)
- [x] D177 Fotolauf: Hilfe mit Suchwort „Foto“ auf der neuen Oberfläche als privates Bild (Reihenfolge der Treffer prüfen, D176) | Z2 | übernommen 6.12.
- [x] D178 Hilfe-Text „Schutz“ (protection.body) nennt „Vorplanen und Notizen“, die es auf der neuen Oberfläche nicht gibt: eigene Fassung | Z1 begonnen, erledigt 5.12.
- [x] D179 Hilfe P8-Artikel (HelpArticlesP8.swift) auf „Tagebuch“/„Plan“-Wege durchsehen und für die neue Oberfläche eigene wo-Zeilen anlegen (wie D165) | Z2 | belegt Z2 06.12. 01:34 UTC | geliefert PR 38 (CI grün): 17 P8-Artikel mit eigener wo-Zeile für die neue Oberfläche, Verpasste Tage eigener Text. Offen: training/programStyles/weekBudget/weekPlan haben dort keine Seite – ausblenden? (Entscheidung Z1) (Z2 übernommen 6.12.)
- [x] D180 Hilfe „Abkürzungen“ (shortcuts.body) und „Grundlagen ansehen“ auf der neuen Oberfläche gegen die echten Schnellaktionen prüfen (Namen der drei Wege) | Z2 | belegt Z2 06.12. 01:34 UTC | geliefert PR 38 (CI grün): shortcuts.body stimmt (nur Test ergänzt); Grundlagen-Lernseite verweist auf neuer Oberfläche auf „Profil › Hilfe“ (Z2 übernommen 6.12.)
- [ ] D181 Fotolauf nach Übernahme GP-0003/GP-0004/D72 (Kopf nach 00dde5b3): Kontrast-Grau, größte Schrift Fortschritt und Schnellblätter, Wochen-Umschalter auswerten | Z2
- [x] D182 Grundlebensmittel-Liste (GP-0008, grundlebensmittel.json) in der Suche der neuen Oberfläche nutzen, falls noch nicht eingebunden; Test mit 10 Alltagsbegriffen | Z2 | Paket GP-0044 (Z2) | geliefert PR 114 (CI grün): war nicht eingebunden (die Suche der neuen Oberfläche nutzte BasicFoods.search ohne Liste, GermanFoodSearch lief nur in Tests); jetzt NewSearchLogic.basicSearch mit der Liste, 10 Alltagsbegriffe auf Platz 1 (Z2SucheAlltagsbegriffeTests)
- [x] D183 Suche-Prüfsatz (docs/suche-pruefsatz.json, 250 Begriffe) als Test gegen die Suche laufen lassen; Trefferquote in AUFGABEN.md festhalten | Z2 | belegt Z2 06.12. 01:34 UTC | geliefert PR 39 (CI grün): Platz 1 115/250 = 46,0 %, Top 3 50,4 %; gemessen an BasicFoods.search (BLS-Daten fehlen, D20). Größte Lücken: ae/oe/ue nicht als Umlaut, Tippfehler, Wortanfang vor Grundlebensmittel, Mehrzahl (Z2 übernommen 6.12.)
- [x] D184 Hilfe-Artikel der neuen Oberfläche (ns.help3.*) auf Länge prüfen: höchstens 4 kurze Sätze, sonst kürzen (DE+EN) | Z2 | Paket GP-0011 (Z2) | übernommen 6.12.
- [x] D185 Tests: Profil-Zeilen der neuen Oberfläche (NewProfileRows.order) und Schutz-Fall „Hilfe oben“ mit Hilfe-Text D172 abgleichen | Z2 | Paket GP-0012 (Z2) | übernommen 6.12.
- [x] D186 FASSUNGEN.md: Übernahmen von Zugang 2 (GP-0003/0004/0008, D72, D179/D180, D183) kurz nachtragen | Z2 | Paket GP-0013 (Z2) | übernommen 6.12. (PR 60)
- [x] D187 PRUEFLISTE.md an die neue Oberfläche angleichen (Entscheid Z1 6.12.: der Code gilt): P3 Wasser-Karte auf Heute, P5 sechs Kacheln mit „Gespeichert“, P6 Suchen-Blatt mit Reitern, P7 „Gericht anlegen“ in der neuen Suche (Gegenlese-Bericht docs/abstimmung/gegenlesen-z1-2026-12-06.md auf cznay1) | Z2 | Paket GP-0009 (Z2) | übernommen 6.12. (PR 63)
- [x] D188 Schnellwahl-Knöpfe in FoodLookupSection und OwnFoodViews auf der neuen Oberfläche mindestens 44 pt hoch (jetzt 36, Gegenlese-Bericht); Test oder Fotolauf n31 | Z2 | Paket GP-0010 (Z2) | übernommen 6.12.
- [x] D189 Wasser-Karte auf Heute (NewTodayView, showsWater) zusätzlich an EverydaySettings.waterOn binden; Knöpfe buchen in Glasgröße und zeigen dieselbe Menge (Befund PR 63, P3); Test dazu | Z2 | Paket GP-0015 (Z2) | übernommen 6.12.

## Stufe 2 „eigenes Aussehen“ (Niels 6.12. 04:21 UTC freigegeben)
Bedingungen des Inhabers: mindestens die gleichen Funktionen (nichts fällt weg) und das Aussehen muss besser sein, auf keinen Fall schlechter.
Regeln: Stufe 1 bleibt als Fassung 3 erhalten (FASSUNGEN.md). Aussehen nur über `SurfaceStyle.stage2` und Schalter `surfaceStage2` (Startargument `-surfaceStage2 YES`, ab Werk AUS). Wo Stufe 2 im Vergleich nicht klar gewinnt, bleibt der Stufe-1-Wert. Grundlage: docs/stufe2-vorschlaege.md (Nr. 1–24), docs/D155-stufe2-liste.md. Kein Kern, keine Bezahlseite vor 12.12., kein Estimate.swift.
- [x] D190 Schalter Stufe 2 (`SurfaceStyle.current(defaults:)`, Test-Schalter auf Profil, Test) | Z1 6.12.
- [x] D191 Werte in `stage2`: Nr. 1 Nährwert-Farben, Nr. 2 Grundfläche „Papier“ und Hauptknopf Tiefgrün, dunkles Design Anthrazit, Nr. 3 Formen (abgerundet-eckig, Rand statt Schatten), D155 Nr. 2 Kontrast-Grau; SurfaceContrastTests müssen für stage2 bestehen | Z2 | Paket GP-0016 (Z2) | übernommen 6.12.
- [ ] D192 Vorher-Nachher-Bilder: Fotolauf je Hauptbildschirm (Heute, Eintragen-Blatt, Foto-Ergebnis, Suche, Strichcode, Fortschritt, Profil) einmal Stufe 1 und einmal mit `-surfaceStage2 YES`, hell und dunkel, als Paare nebeneinander (privat, nicht offen ins Repo) | Z2 | Paket GP-0017 (Z2)
- [x] D193 Unabhängiges Urteil je Bildschirm-Paar (Prüfer bzw. Astra, im Kostenrahmen): Lesbarkeit, Bedienbarkeit, Ruhe, Eigenständigkeit; Ergebnis „Stufe 2 besser / gleich / schlechter“ mit Grund. Bei „schlechter“ Wert zurück auf Stufe 1 | Z2 | Paket GP-0018 (Z2) | erledigt 6.12.
- [x] D194 Funktions-Gleichstand: Liste aller Funktionen der nahen Fassung gegen Stufe 2 (PRUEFLISTE, Tests); nichts darf fehlen | Z2 | Paket GP-0019 (Z2) | übernommen 6.12.
- [x] D195 Nr. 7 Wochenleiste (Montag zuerst, deutsche Kürzel, Punkt für Tage mit Einträgen) und Nr. 23 Zahlen in gerundeter Schrift, nur bei Stufe 2 | Z2 | Paket GP-0020 (Z2) | übernommen 6.12.
- [x] D196 Nr. 17 „Tage mit Einträgen: 5 von 7“ statt Serie, ohne Kauf; schließt zugleich Inventar Nr. 45 | Z2 | Paket GP-0021 (Z2) | übernommen 6.12.
- [x] D197 (gebaut in GP-0022, `Z2PhotoRange`) Nr. 9 Spanne und Herkunft im Foto-Ergebnis (nur Anzeige aus vorhandenen Werten, Estimate.swift nicht anfassen) | Z2 | Paket GP-0022 (Z2)
- [x] D198 Nr. 12 Herkunfts-Etikett je Suchtreffer (Grundlebensmittel, Packung, eigene Werte, geschätzt) | Z2 | Paket GP-0023 (Z2) | erledigt 6.12.
- [x] D199 D155 Nr. 1 eine Rückgängig-Leiste für alles, 8 Sekunden, auch beim Ändern; Hilfe-Text D142 mitziehen | Z2 | Paket GP-0024 (Z2) | übernommen 6.12.
- [x] D200 Nr. 11 und 13: Wortwahl im Eintragen-Blatt als Tätigkeit, überall „Merken/Gemerkt“ | Z2 | Paket GP-0025 (Z2) | erledigt 6.12.
- [x] D201 Nr. 21 Profil in Gruppen (Ich, Ziele, Daten, Hilfe) mit einheitlicher Symbolfamilie; Nr. 20 Datenkarte nur mit ehrlichem Satz (Fotos gehen zur Auswertung, Einträge bleiben auf dem iPhone) | Z2 | Paket GP-0026 (Z2) | erledigt 6.12.
- [x] D202 Stufe 2 in TestFlight ab Werk an, sobald D193 keinen Bildschirm „schlechter“ meldet und D194 vollständig ist | Z1 | erledigt 6.12.
- Später (nach D193): Nr. 4, 5, 6, 8, 10, 14, 15, 16, 18, 19, 24 einzeln prüfen und als Pakete geben.
  - D193 Ergebnis (6.12. 06:40 UTC, Blindvergleich durch eigenen Prüfer, Fassungen nur als A/B gezeigt): Stufe 2 in 12 von 14 Bildpaaren besser, 2 gleich (Profil), keins schlechter; Bericht /mnt/project-files/gainplate/neuaufbau/stufe2-urteil-6-12.md. Darauf D202: Stufe 2 in TestFlight ab Werk an.
- [x] D203 Foto-Ergebnis Stufe 2: Kopfzeile „Für den ganzen Teller“, große kcal-Zahl und Erklärtext kräftiger (mind. 4,5:1, Zahl am stärksten, hell und dunkel); Karte „War Öl, Butter …“ darf mit der neuen Spanne nicht unter der unteren Leiste verschwinden („Weiß ich nicht“ abgeschnitten); Knöpfe „Etwa die Hälfte“/„Menge ändern“ luftiger. Estimate.swift nicht anfassen | Z2 | Paket GP-0031 (Z2) | übernommen 6.12.
- [x] D204 Heute Stufe 2: Fett-Ring (Oliv) kräftiger bzw. Restspur deutlicher, hell und besonders dunkel; Kontrast-Test für Ringfarbe gegen Spur | Z2 | Paket GP-0032 (Z2) | übernommen 6.12.

## Nachschub Z2 (6.12. 07:35 UTC, Z1): Stufe 2 Teil 2 und fehlende Bildschirme
Regeln wie oben: nur hinter `surfaceStage2` bzw. nur neue Oberfläche, Stufe-1-Weg bleibt, jede Änderung mit Bildpaar s1/s2 (privat) und Test; kein Kern (Fragebogen liegt im Kern: dort nur Vorschlag mit Begründung, kein Bau). D7, D20, D47 warten weiter auf Niels.
- [x] D205 Nr. 8 „Heute eingetragen“ nach Tageszeit gruppiert (Frühstück, Mittag, Abend, Zwischendurch) mit Summe je Gruppe | Z2 | Paket GP-0034 (Z2) | übernommen 6.12.
- [x] D206 Nr. 24 Training-Blatt: Ergebnis in einer Zeile („etwa 250 kcal, dein Tagesziel bleibt gleich“), häufige Arten als große Knöpfe oben; dazu D155 Nr. 3 Schnellwahl für Dauer (15/30/45/60/90) | Z2 | Paket GP-0035 (Z2) | übernommen 6.12.
- [x] D207 Nr. 14 Strichcode-Ergebnis: „je 100 g“ und „deine Menge“ nebeneinander; bei bekanntem Produkt „Wie letztes Mal: 150 g“ | Z2 | Paket GP-0036 (Z2) | übernommen 6.12.
- [x] D208 Nr. 18 Gewichtskurve: geglätteter Wochenwert mit hellem Band für Tagesschwankung und ein Satz zur Richtung (ohne Versprechen) | Z2 | Paket GP-0037 (Z2) | übernommen 6.12.
- [x] D209 Nr. 15 Plan als kurzer Satz oben (Ziel-kcal, Eiweiß, Richtung), Zahlen darunter; nur Anzeige aus vorhandenen Werten | Z2 | Paket GP-0038 (Z2) | übernommen 6.12.
- [x] D210 Nr. 6 Wisch-Karten auf Heute als eine Karte mit „Mehr Nährwerte“ zum Aufklappen – erst als Bildpaar-Vorschlag, Bau nur wenn klar besser (Blindurteil wie D193) | Z2 | Paket GP-0039 (Z2) | übernommen 6.12.
- [x] D211 Nr. 19 Wochenrückblick-Karte auf Fortschritt (Ø kcal, Tage mit Einträgen, Gewichtsänderung, ein Satz), ohne Mitteilung, im Schutzfall ohne Zahlen | Z2 | Paket GP-0040 (Z2) | übernommen 6.12.
- [x] D212 Inventar Nr. 104 „Funktion vorschlagen“ im Profil unter Hilfe: öffnet die Mail-App mit vorausgefülltem Betreff, ohne Daten mitzuschicken | Z2 | Paket GP-0041 (Z2) | übernommen 6.12.
- [x] D213 Fehlende Fragebogen-Seiten (Inventar Nr. 3, 8, 12, 15, 18): prüfen, was das App-Rezept ohne Kern-Änderung kann; Ergebnis als kurzer Vorschlag in docs/, kein Kern-Bau | Z2 | Paket GP-0042 (Z2) | übernommen 6.12.
- [ ] D214 Zweites Blindurteil nach D203/D204/D205–D211: neue Bildpaare, Prüfer ohne Wissen über die Fassungen; „schlechter“ → zurück | Z2 | Paket GP-0043 (Z2)

## Nachschub Z2 (6.12. 08:25 UTC, Z1): „anders“ gezählte Bildschirme an das Leitbild heranführen (abgleich-calai-6-12.md)
Gleiche Regeln wie D205 ff.: nur neue Oberfläche, Stufe-1-Weg bleibt, Bildpaar s1/s2 privat, Test; kein Kern, kein Estimate.swift.
- [x] D215 Inventar Nr. 61–63 Mengen-Blatt im Stil der neuen Oberfläche (Bestandteile als Liste mit Gramm-Feld, Schnellwahl weniger/passt/mehr = Stufe-2-Nr. 10), Summe rechnet mit | Z2 | Paket GP-0045 (Z2) | übernommen 6.12.
- [x] D216 Inventar Nr. 74 Eintrag-Detail (Antippen eines Eintrags auf Heute) im Stil der neuen Oberfläche: Kopf mit kcal und Makros, Bestandteile, Ändern/Löschen mit der einen Rückgängig-Leiste | Z2 | Paket GP-0046 (Z2) | übernommen 6.12.
- [x] D217 Inventar Nr. 64 und 67: „Eigene Mahlzeit“ und „Eigenes Lebensmittel“ als Formulare der neuen Oberfläche (Karten, Felder mit Einheit, Hauptknopf unten) statt des alten Formulars | Z2 | Paket GP-0047 (Z2) | übernommen 6.12.
- [x] D218 Inventar Nr. 44 Hilfe/FAQ: häufige Fragen aufklappbar unter den Themen-Knöpfen (Texte aus vorhandenen Hilfe-Artikeln, keine neuen Versprechen) | Z2 | Paket GP-0048 (Z2) | übernommen 6.12.
- [x] D219 Inventar Nr. 46 Weitere Nährwerte: drei kleine Ringe (Ballaststoffe, Zucker, Natrium) statt reiner Zahlen; im Schutzfall ohne Zielwerte | Z2 | Paket GP-0049 (Z2) | übernommen 6.12.
- [x] D220 Stufe-2-Nr. 16 Tagesübersicht (Antippen des Kalorienbereichs): je Nährwert „erreicht“/„noch offen“ mit Haken, ohne Punktzahl | Z2 | Paket GP-0050 (Z2) | übernommen 6.12.
- [x] D221 Stufe-2-Nr. 5 „Teller“ statt Ring als Bildpaar-Vorschlag hinter Startargument (ab Werk aus); Bau nur, wenn Blindurteil klar besser | Z2 | Paket GP-0051 (Z2) | übernommen 6.12.
- [x] D222 Abgleich neu zählen (Methode wie abgleich-calai-6-12.md) nach D215–D221, Ergebnis als abgleich-calai-7-12.md in /mnt/project-files/gainplate/neuaufbau/ (Z2 schreibt es als docs/abgleich-z2.md, Z1 legt es ab) | Z2 | Paket GP-0052 (Z2) | erledigt 6.12. (abgleich-calai-6-12b.md; Befund B behoben)

## Nachschub Z2 (6.12. 08:45 UTC, Z1): Stufe 2 gegen Randfälle absichern
- [x] D223 Große Schrift: Bildpaare s1/s2 der 7 Hauptbildschirme mit Schriftgröße „AX3“ (privat); abgeschnittene oder überlappende Stellen in Stufe 2 beheben | Z2 | übernommen 6.12.
- [x] D224 VoiceOver: alle neuen Stufe-2-Elemente (Herkunfts-Etikett, Tage mit Einträgen, Wochenrückblick, Tagesübersicht, Gruppen im Profil) mit sinnvoller Beschriftung; Test, der die Beschriftungs-Schlüssel prüft (DE+EN) | Z2 | übernommen 6.12.
- [x] D225 Leere Zustände in Stufe 2 (erster Start ohne Einträge): Heute, Fortschritt, Suche „Gemerkt“, Wochenrückblick; Bildpaare und freundliche Hinweise ohne Druck | Z2 | übernommen 6.12.
- [x] D226 Fehlerzustände in Stufe 2 (kein Netz, Foto-Auswertung fehlgeschlagen, Strichcode unbekannt) im Stil der neuen Oberfläche, mit klarem nächsten Schritt; Bildpaare | Z2 | übernommen 6.12.
- [x] D227 (9.12.: GP-0310 Schutzfall gegen GP-0289–0309, Tests `Z2Gp0310ProtectionTests`) Schutzfall in Stufe 2: Bildpaare mit eingeschaltetem Schutz (keine Restzahlen, keine Serie, keine Ziel-Ringe); jede Stufe-2-Neuerung (D196, D211, D219, D220) auf Schutz prüfen; Test | Z2
- [x] D228 Hilfe-Texte an Stufe-2-Wortwahl angleichen („Merken/Gemerkt“, Tätigkeitswörter, Profil-Gruppen), DE+EN, wo-Zeilen stimmen mit dem Weg überein | Z2 | übernommen 6.12.

## Nachschub Z2 (6.12. 09:35 UTC, Z1): weitere „anders“-Bildschirme (abgleich-calai-6-12.md)
Gleiche Regeln wie D205 ff. (neue Oberfläche, Stufe-1-Weg bleibt, Bildpaar privat, Test, kein Kern, nichts was D7/D20/D47 vorgreift).
- [x] D229 Inventar Nr. 48 Wasser: eigenes kleines Blatt „Wasser eintragen“ (Menge wählen, Glasgröße, heutige Summe) zusätzlich zu den Schnellknöpfen auf der Karte | Z2 | Paket GP-0059 (Z2) | übernommen 6.12.
- [x] D230 Inventar Nr. 84 BMI-Erklärung als eigene kleine Seite (Bereiche mit Farbleiste, Hinweis auf Grenzen des BMI), im Schutzfall aus | Z2 | Paket GP-0060 (Z2)
- [x] D231 Inventar Nr. 79 eigene kurze Seite vor dem ersten Fortschrittsfoto (wo die Fotos liegen, wer sie sieht, wie man löscht) – ehrlich und ohne Pauschalsatz (MESSLATTE A17) | Z2 | Paket GP-0061 (Z2)
- [x] D232 Inventar Nr. 101 „Ringfarben erklärt“ zusätzlich im Profil unter Hilfe erreichbar | Z2 | Paket GP-0062 (Z2) | übernommen 6.12.
- [x] D233 Inventar Nr. 94 Einstellungen: Erscheinungsbild Hell/Dunkel/System als eigene Wahl (nur App, Systemwert bleibt Standard) | Z2 | Paket GP-0063 (Z2) | übernommen 6.12.
- [x] D234 Inventar Nr. 1 Willkommen: ruhige Vorführ-Animation aus eigenen Elementen (Teller-Foto → Zahl), „Bewegung reduzieren“ beachtet; nur App-Dateien, sonst Vorschlag | Z2 | Paket GP-0064 (Z2) | übernommen 6.12.
- [x] D235 Inventar Nr. 16 Wöchentliches Tempo: Zahl mit Schieber und Kasten „erreichst du etwa am …“ als Bildpaar-Vorschlag (ohne Versprechen, Abnehmen bleibt aus); nur wenn im App-Rezept möglich, sonst Vorschlag | Z2 | Paket GP-0065 (Z2)
- [x] D236 Inventar Nr. 30 Fertiger Plan: kurze Zusammenfassung „Deine Angaben“ unter den Zielwerten (nur Anzeige) | Z2 | Paket GP-0066 (Z2) | übernommen 6.12.

## Nachschub Z2 (6.12. 10:20 UTC, Z1): Qualität und Einheitlichkeit nach dem Stufe-2-Ausbau
Regel neu: Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)` abfragen, nie den Schlüssel roh.
- [x] D237 Prüf-Test: kein Quelltext außer SurfaceStyle.swift liest `surfaceStage2` roh (Test durchsucht Sources nach dem Schlüssel; @AppStorage nur mit `stage2Default`) | Z2 | übernommen 6.12.
- [ ] D238 Einheitliche Abstände/Radien: alle New*- und Z2*-Ansichten nutzen `style.spacing`/`style.cardRadius` statt fester Zahlen; Liste der Ausreißer und Angleichung | Z2
- [x] D239 Einheitliche Knöpfe: Hauptknöpfe der neuen Oberfläche über eine gemeinsame Knopf-Ansicht (Form, Höhe ≥ 44 pt, Farbe aus `style`), Ausreißer angleichen | Z2
- [x] D240 Texte Stufe 2 Gegenlesen: alle neuen DE/EN-Texte seit 6.12. auf Länge (≤ 2 Zeilen auf iPhone SE), Ton (du, ruhig), keine Versprechen, „ca.“-Regel (DA-0028) | Z2
- [x] D241 Leistung: Heute-Seite mit 60 Einträgen und 90 Tagen Verlauf – Test, der die Berechnungen (Summen, Tage mit Einträgen, Wochenrückblick) unter 50 ms hält | Z2
- [ ] D242 Fotoliste aufräumen: screenshots.txt-Blöcke der Stufe-2-Pakete zu einem Satz „privat-s2-*“ zusammenführen, doppelte Zeilen raus, Auswahl-Präfixe dokumentiert | Z2
- [ ] D243 Gesamt-Bildpaare für D214 vorbereiten: eine Fotoliste mit allen Hauptbildschirmen und den neuen Stufe-2-Seiten (Wasser, BMI, Fotos-Datenschutz, Wochenrückblick, Tagesübersicht, Eintrag-Detail, eigene Formulare), hell/dunkel | Z2

### Nachschub Z2 (6.12. 11:15 UTC, Stufe 2, ohne Niels' Ja; Grundlage abgleich-calai-6-12b „Größte Lücken“)
- [x] D244 Inventar Nr. 61 Lebensmittel-Detail aus der Suche: Mengen-Blatt wie D215 (Gramm-Feld, Weniger/Passt/Mehr, Summenzeile), nur Stufe 2 über `SurfaceStyle.isStage2` | Z2
- [x] D245 Inventar Nr. 63 Mahlzeit-Detail: „Auf Ursprungswert zurücksetzen“ (Ursprungswerte beim ersten Ändern lokal am Eintrag merken, D55), nur Stufe 2, mit Test | Z2
- [x] D246 Inventar Nr. 74 Eintrag-Detail: prüfen, dass die eine Rückgängig-Leiste (D199/D216) nach Befund-B-Fix in Stufe 2 ab Werk erscheint, auch beim Löschen; Test mit `fallback: true` | Z2
- [x] D247 (gebaut: Karte „Tage mit Einträgen“ im Fortschritt) Inventar Nr. 45 Fortschritt: „Tage mit Einträgen“ in Stufe 2 als neutrale Zahl zeigen (ohne Serie, ohne Druck, im Schutzfall aus), Test | Z2
- [x] D248 Leere Zustände Stufe 2: Heute ohne Eintrag, Suche ohne Treffer, Fortschritt ohne Gewicht, Verlauf leer – je ein ruhiger Satz plus ein Knopf, DE/EN | Z2
- [x] D249 Kontrast-Test Stufe 2: alle Text-/Hintergrund-Paare aus `SurfaceStyle.stage2` hell und dunkel ≥ 4,5:1 (große Zahlen ≥ 3:1), Ausreißer nur in Apps/GainPlate angleichen | Z2
- [x] D250 Größte Schrift Stufe 2: Heute, Eintragen-Blatt, Fortschritt, Profil, BMI, Wasser ohne abgeschnittene Zahlen; Fotoliste „privat-s2-xxl-*“ und Anpassungen | Z2
- [x] D251 VoiceOver Stufe 2: Beschriftungen für Ringe, Tempo-Schieber, BMI-Farbleiste, Wasser-Knöpfe, Makro-Kacheln (DE/EN, Zahlen mit „ca.“-Regel) | Z2

### Nachschub Z2 (6.12. 12:30 UTC, Stufe 2, ohne Niels' Ja)
- [x] D252 Strichcode-Ergebnis Stufe 2: gleiche Karte wie Foto-Ergebnis (Kopf mit kcal/Makros, Mengen-Blatt D215/D244), nur über `SurfaceStyle.isStage2`, Test | Z2
- [x] D253 Gewicht eintragen Stufe 2: großes Feld mit −/+ 0,1-Knöpfen, letzter Wert vorbelegt, Einheit aus Profil, Rückgängig über die eine Leiste, Test | Z2
- [x] D254 Wochenstreifen auf Heute (Stufe 2): sieben Tage mit kleinem Ring je Tag, antippbar zum Tag, ohne Serie und ohne Wertung, im Schutzfall ohne Ziel-Ring | Z2
- [x] D255 Bestätigungen Stufe 2: leichte Haptik bei Speichern/Rückgängig/Löschen, nur wenn System-Haptik an; zentral in einer Hilfsfunktion, Test der Zuordnung | Z2
- [x] D256 Bewegung Stufe 2: Ringe und Balken füllen weich; bei „Bewegung reduzieren“ ohne Animation; Test, dass alle Stufe-2-Animationen über eine Stelle laufen | Z2
- [x] D257 Suche Stufe 2: „Zuletzt“ und „Gespeichert“ als Chips über der Liste (vorhandene Daten), leerer Zustand aus D248 wiederverwenden, Test | Z2
- [x] D258 Ziele bearbeiten Stufe 2: Ziel-Zahlen im Profil als Karten mit Einheit und Hinweis „ca.“, Speichern unten, Rückgängig; Abnehmen/Definieren bleiben aus | Z2
- [x] D259 Funktions-Gleichstand als Test (zu D194): Liste aller Stufe-1-Aktionen (Eintragen, Ändern, Löschen, Suchen, Strichcode, Foto, Gewicht, Ziele, Export, Hilfe) und je Aktion der Weg in Stufe 2; Test schlägt fehl, wenn ein Weg fehlt | Z2

### Nachschub Z2 (6.12. 13:55 UTC, Stufe 2, ohne Niels' Ja)
- [x] D260 Schutzfall-Sammeltest Stufe 2: im Schutzfall auf allen neuen Seiten (Heute, Wochenstreifen, Tempo, BMI, Ziele, Fortschritt, Wasser) keine Ziel-Ringe, keine Prognose, keine Wertung; ein Test über alle Seiten-Modelle | Z2
- [x] D261 Texte-Prüftest zu D240: jeder Stufe-2-Schlüssel (ns.*, z2.*) in DE und EN vorhanden, nicht leer, höchstens 90 Zeichen je Zeile, kein „garantiert“/„guaranteed“ | Z2
- [x] D262 Profil-Übersicht Stufe 2: Kopf mit kurzer Ziel-Zusammenfassung (ca.-Werte), Abschnitte als Karten, Abstände aus `style`; nur über `SurfaceStyle.isStage2`, Test | Z2
- [x] D263 Hilfe Stufe 2: kurze Artikel zu neuen Funktionen (Wochenstreifen, Ursprungswert, Tempo, BMI, Fotos-Datenschutz) aus vorhandener Hilfe-Struktur, DE/EN, ehrlich ohne Versprechen | Z2
- [x] D264 Daten-Export Stufe 2: Export-Seite als Karte mit Liste, was genau in der Datei steht, und Hinweis, dass sie auf dem Gerät erstellt wird (ohne Pauschalsatz, MESSLATTE A17), DE/EN | Z2
- [x] D265 Aufräumen ohne Verhaltensänderung: Z2*-Hilfsdateien, die dasselbe berechnen (z. B. Tages-Summen, Wochentage), auf eine Stelle zusammenführen; alle Tests bleiben grün | Z2
- [x] D266 Eintrag kopieren Stufe 2: „Auf anderen Tag kopieren“ und „Gestern wiederholen“ (falls in Stufe 1 vorhanden) in Stufe 2 sichtbar machen, Rückgängig über die eine Leiste, Funktions-Gleichstand-Test D259 ergänzen | Z2
- [x] D267 Fotoliste für D214 ergänzen: alle seit D244 neuen Stufe-2-Seiten (Mengen-Blatt Suche, Ursprungswert, Gewicht, Wochenstreifen, Strichcode-Karte, Ziele-Karten, leere Zustände) als s1/s2-Paare hell/dunkel, privat | Z2

### Nachschub Z2 (6.12. 14:49 UTC, Stufe 2, ohne Niels' Ja; Grundlage abgleich-calai-6-12b, fehlende/„anders“-Bildschirme)
- [x] D268 Inventar Nr. 61 Lebensmittel-Detail aus der Suche (Stufe 2): Kopf wie Foto-Ergebnis, zweite wischbare Karte Ballaststoffe/Zucker/Natrium (Z2MicroRings wiederverwenden), im Schutzfall ohne Richtwerte; nur über `SurfaceStyle.isStage2`, Test | Z2
- [x] D269 Inventar Nr. 2 Sprache (Stufe 2): Profil-Zeile „Sprache“ zeigt die aktuelle App-Sprache und öffnet die App-Einstellungen von iOS (`openSettingsURLString`), kein Eingriff in den Kern, DE/EN, Test der Zeile | Z2
- [x] D270 Inventar Nr. 104 Funktion vorschlagen (Stufe 2): Profil → Hilfe → „Wunsch schicken“ öffnet einen Mail-Entwurf an die schon in der App hinterlegte Support-Adresse (keine fremde Seite, keine Daten angehängt außer App-Version); ohne Adresse ausgeblendet; DE/EN, Test | Z2
- [x] D271 Plus-Blatt Stufe 2: eigene Kachelform für Foto, Strichcode, Suche, Gespeichert plus Zeile „Zuletzt“; jeder Weg aus Stufe 1 bleibt erreichbar, Funktions-Gleichstand-Test D259 ergänzen | Z2
- [x] D272 Foto-Analyse läuft (Stufe 2): ruhige Schrittanzeige (Erkennen, Mengen, Nährwerte) ohne erfundene Prozentzahl, Abbrechen-Knopf, bei „Bewegung reduzieren“ ohne Animation (D256-Stelle), DE/EN, Test | Z2
- [x] D273 Fehlerzustände Stufe 2: kein Netz, Foto unklar, Tagesgrenze erreicht – je Karte mit einem ehrlichen Satz und einem nächsten Schritt (nochmal, suchen, von Hand), keine Wertung, DE/EN, Test je Fall | Z2
- [x] D274 Dunkler Modus Feinschliff Stufe 2: Kartenrand und Trennlinien im Dunkeln sichtbar, aber ruhig; Prüftest, dass jede Farbe aus `SurfaceStyle.stage2` eine eigene Dunkel-Fassung hat; Fotoliste ergänzen (privat) | Z2
- [x] D275 Eintrag-Detail Stufe 2: „Als Mahlzeit speichern“ und „Zu Gespeichert“ (falls in Stufe 1 vorhanden) gleich sichtbar wie Ändern/Löschen, Rückgängig über die eine Leiste, D259 ergänzen | Z2

### Nachschub Z2 (6.12. 15:49 UTC, Stufe 2, ohne Niels' Ja)
- [x] D276 Einheitlichkeitstest Stufe 2: alle Z2*/New*-Seiten nutzen nur Farben, Abstände, Radien und Schriften aus `SurfaceStyle.stage2` (keine festen Werte im Code); Test sucht feste Werte, Ausreißer angleichen | Z2
- [x] D277 Verlauf/Kalender Stufe 2: Monatsansicht mit einem ruhigen Punkt je Tag mit Eintrag (vorhandene Daten), antippbar zum Tag, ohne Serie und ohne Wertung; im Schutzfall ohne Ziel-Bezug; DE/EN, Test | Z2
- [x] D278 Gespeichert Stufe 2: gespeicherte Mahlzeiten und eigene Lebensmittel als Karten mit kcal/Makros, Bearbeiten und Löschen, Rückgängig über die eine Leiste; D259 ergänzen | Z2
- [x] D279 Schnell-Eintrag von Hand Stufe 2 (falls in Stufe 1 vorhanden): Karte mit großem kcal-Feld, Makros optional aufklappbar, Mahlzeit-Wahl als Chips, Speichern unten; Test | Z2
- [x] D280 Erinnerungen Stufe 2 (falls in Stufe 1 vorhanden): vorhandene Erinnerungen als Karten mit Uhrzeit und Schalter, ruhige Texte ohne Druck, DE/EN, Test | Z2
- [x] D281 Einheiten Stufe 2: Profil-Karte für vorhandene Einheiten-Wahl (z. B. kg/lb), Werte auf allen Stufe-2-Seiten folgen der Wahl; Test über Heute, Gewicht, Fortschritt, Export-Karte | Z2
- [x] D282 Funktions-Gleichstand D259 und Fotoliste D214 um alle Wege aus D268–D281 ergänzen (s1/s2-Paare hell/dunkel, privat) | Z2
- [x] D283 Übergänge Stufe 2: Blätter und Karten öffnen mit einer gemeinsamen, kurzen Bewegung (D256-Stelle), bei „Bewegung reduzieren“ ohne; Test, dass keine Stufe-2-Seite eigene Animationswerte hat | Z2

### Nachschub Z2 (6.12. 16:50 UTC, Stufe 2, ohne Niels' Ja)
- [x] D284 Einstieg Rest (zu GP-0114): Inventar Nr. 3, 8, 12, 15, 18 prüfen; was ohne Kern-Änderung in der App geht, nach dem Muster von GP-0114 umsetzen (nur neue Oberfläche, Antworten nur auf dem iPhone, Schutzfall beachten); Rest mit Grund in AUFGABEN.md | Z2
- [x] D285 Gewichtsverlauf Stufe 2: Diagramm mit geglättetem Trend, Zeitraum-Chips Woche/Monat/Jahr/Alles, im Schutzfall ohne Ziel-Linie und ohne Prognose; Werte folgen D281-Einheit; Test | Z2
- [x] D286 Suche Treffer Stufe 2: Zeile mit Portion und kcal, Antippen öffnet das D268-Detail, Plus-Knopf fügt direkt hinzu mit Rückgängig über die eine Leiste; D259 ergänzen | Z2
- [x] D287 Mahlzeiten auf Heute Stufe 2 (falls in Stufe 1 vorhanden): Frühstück/Mittag/Abend/Snack als ruhige Kopfzeilen mit Summe, leere Mahlzeit mit kleinem Plus; Test | Z2
- [x] D288 Leistungstest Stufe 2: Heute, Verlauf (D277) und Fortschritt mit 1 Jahr Einträgen; Berechnung der Seiten-Modelle unter großzügiger Summen-Grenze (Lehre 6.12.: nie knapp messen) | Z2
- [x] D289 Englische Texte Stufe 2 gegenlesen: alle z2.*/ns.*-Schlüssel EN natürlich, kurz, gleicher Inhalt wie DE; keine Pauschal-Datenschutzsätze (A17); Änderungsliste im PR | Z2
- [x] D290 Speichern schlägt fehl (Stufe 2): ehrliche Karte „Konnte nicht gespeichert werden“ mit „Nochmal“, Eingaben bleiben erhalten; zentral in einer Hilfsfunktion; DE/EN, Test | Z2
- [x] D291 Fotoliste D214 um D276–D290 und GP-0114 ergänzen (s1/s2-Paare hell/dunkel, privat), damit das zweite Blindurteil alles sieht | Z2

> Hinweis (6.12. 17:50 UTC): Seit Niels' Entscheidung 6.12. 16:45 UTC gilt das Zwischenziel „Cal AI zu 100 %“ (`koordination/zugang2/apps/GainPlate.md` auf cznay1). Offene Z2-Zeilen D276–D291 nur so umsetzen, dass das Aussehen Cal AI nah bleibt (keine eigene Farbwelt, keine eckigen Formen, kein „Teller“); Funktionen, Tests, Lesbarkeit, Haptik, ruhige Bewegung bleiben erwünscht. D276 prüft dann die Stil-Werte der nahen Fassung statt `SurfaceStyle.stage2`.

### Nachschub Z2 (6.12. 20:50 UTC, Zwischenziel „Cal AI zu 100 %“, ohne Niels' Ja; Datei-übergreifende Prüftests D237, D276, D283 beachten)
- [x] D292 Abgleich neu zählen: `docs/calai-test-2026-12-06.md` (cznay1) nach GP-0114–GP-0137 fortschreiben (ganz/teilweise/fehlt je Funktion mit Code-Beleg), neue Datei `Apps/GainPlate/docs/calai-test-<Datum>.md` auf rszyxa | Z2
- [x] D293 (schon mit GP-0120/PR 243 erledigt, gestrichen) Inventar A11 „Woher kennst du uns?“ im Einstieg der neuen Oberfläche: Auswahl wie im Leitbild, überspringbar, Antwort nur auf dem iPhone, wird nirgends übertragen, mit „Fragen neu beantworten“ zurücksetzbar; Test | Z2
- [ ] D294 (zurückgestellt bis nach Mi 9.12.: braucht Kern-Baustein `reviewPromptOnce`, Vorschlag in PR 243; Kern pflegt Zugang 1) Inventar A19 Bitte um Bewertung: einmal nach dem fertigen Plan über Apples Bewertungs-Abfrage (vorhandene CoreServices-Stelle), nie im Schutzfall, nie öfter als Apple erlaubt; Test der Bedingungen | Kern
- [x] D295 Kontrast nach GP-0121 (Stil zurück zu Cal AI): Kontrast-Test D249 auf die heutigen Stil-Werte hell und dunkel anwenden (≥ 4,5:1, große Zahlen ≥ 3:1), Ausreißer nur in Apps/GainPlate angleichen | Z2
- [x] D296 Einheitliche Begriffe: Prüftest, dass DE/EN-Texte der neuen Oberfläche je Begriff nur eine Benennung nutzen (z. B. Eiweiß/Protein, Kohlenhydrate/Carbs, Mahlzeit/Essen), Abweichungen angleichen | Z2
- [x] D297 Leere Zustände und Fehlerkarten (D248, D273) an den Cal-AI-nahen Stil nach GP-0121 angleichen, Verhalten gleich; Test | Z2
- [x] D298 Funktions-Gleichstand D259 um alle neuen Wege aus GP-0114–GP-0134 ergänzen (Einstieg, Plus-Menü, Training beschreiben, Gespeichert, Kalender, Vorschläge, Einstellungen) | Z2
- [x] D299 Leistungstest Start: Aufbau der Seiten-Modelle von „Heute“ mit allen neuen Karten bei 1 Jahr Daten unter großzügiger Summen-Grenze (Lehre 6.12.) | Z2

### Nachschub Z2 (6.12. 21:50 UTC, Cal AI 100 %, Qualität der neuen Seiten aus GP-0114–GP-0145, ohne Niels' Ja; Prüftests D237, D276, D283 beachten)
- [x] D300 Schutzfall-Sammeltest D260 um die neuen Seiten erweitern (Einstieg-Extras, Kalender, Gewichtsverlauf, Essensvorschläge, Training beschreiben, Einstellungen): keine Zielwerte, keine Prognose, keine Wertung | Z2
- [x] D301 Rückgängig-Sammeltest: jeder Lösch- und Änderungsweg der neuen Seiten nutzt die eine Leiste (UndoBar) und stellt den alten Stand vollständig her; Test je Weg | Z2
- [x] D302 VoiceOver für die neuen Seiten (Einstieg-Extras, Plus-Menü-Kacheln, Kalender, Gewichtsverlauf, Vorschläge): Beschriftungen DE/EN, Zahlen mit „ca.“-Regel; Test der Beschriftungen | Z2
- [x] D303 Größte Schrift für die neuen Seiten: nichts abgeschnitten (Kacheln, Kalender, Diagramm-Achsen, Einstieg); Anpassungen und private Fotoliste „privat-xxl-*“ | Z2
- [x] D304 Englische Texte der Schlüssel aus GP-0114–GP-0145 gegenlesen: natürlich, kurz, gleicher Inhalt wie DE, keine Pauschal-Datenschutzsätze (A17); Änderungsliste im PR | Z2
- [x] D305 Fotoliste D214 um alle Seiten aus GP-0114–GP-0145 ergänzen (hell/dunkel, privat), damit Niels' Durchklick und das zweite Urteil alles sehen | Z2

### Nachschub Z2 (6.12. 23:50 UTC, Cal AI 100 %, ohne Niels' Ja; Prüftests D237, D276, D283 beachten)
- [x] D306 Inventar Nr. 102 Profil-Seite „Widgets“ (neue Oberfläche): Vorschau der vorhandenen Widgets (ohne Serie), „Wie hinzufügen?“ in kurzen Schritten, DE/EN; D298 ergänzen | Z2
- [x] D307 Live-Aktivität (GP-0132 b) und Widgets im Schutzfall und in der zahlenarmen Ansicht: keine Zielzahlen, keine Wertung; Test, sonst angleichen | Z2
- [x] D308 Gesundheitswert je Mahlzeit (DA-Z2-0016) in die Sammeltests aufnehmen (Schutzfall D300, VoiceOver D302) und kurzen Hilfe-Artikel „Wie entsteht der Gesundheitswert?“ (ehrlich, grobe Orientierung), DE/EN | Z2 (PR 306, von anderer Stelle zusammengeführt; Gesundheitswert-Frage an Niels offen)
- [x] D309 PDF-Bericht (Inventar Profil): vorhandenen Bericht (SummaryReport/DoctorReport) in der neuen Oberfläche im Profil erreichbar machen, Inhalt unverändert; D298 ergänzen | Z2
- [x] D310 Eintrag teilen (Inventar „Teilen“): im Eintrag-Detail der neuen Oberfläche Teilen über das iOS-Teilen-Blatt (Name, kcal, Makros als Text; nichts wird automatisch gesendet); D298 ergänzen | Z2
- [x] D311 Einträge auf „Heute“ (neue Oberfläche): Wischen zum Löschen und Bearbeiten wie im Leitbild, Rückgängig über die eine Leiste; Test, falls schon vorhanden nur Test ergänzen | Z2
- [ ] D312 Zweites Blindurteil (D214): Fotolauf screenshots.yml auf rszyxa (privat) mit der Liste aus D305, Paare alt/neu, blinder Sonnet-Prüfer (besser/gleich/schlechter, Cal-AI-Nähe gegen Inventar-Texte); Ergebnis als `Apps/GainPlate/docs/blindurteil-2.md`, „schlechter“ als neue Z2-Zeilen | Z2

### Erkenntnisse 7.12. übertragen (Niels 7.12. abends „beides weitertreiben“; Z1 trägt GainPlate, Z2 nimmt Pakete, wenn Wiederwert wartet; Schätzung: `MARKTSTART.md`)
- [ ] D313 Mac-Werkstatt für GainPlate: jedes GainPlate-Paket zuerst am Mac bauen und die betroffenen Bildschirme im Simulator ansehen (Wiederwert: 33 s statt 9 Min. CI); CI bleibt Pflichtprüfung vor dem Übernehmen und Ausweg, wenn der Mac aus ist. Bau-Rezept GainPlate (Schema, Startargumente `-surfaceStage2`, Testfotos) in `docs/MAC_WERKSTATT.md` | Z2 | Paket GP-0167
- [x] D314 Kaskade (wie Cal AI, Wunsch Niels für Wiederwert): Liste aller Funktionen der neuen Oberfläche mit „immer sichtbar / erst wenn gebraucht / nur im Profil“; Ziel: Heute zeigt nur Tagesziel, Makros, Einträge und das Plus; seltene Funktionen (Wasser, Rezepte, PDF, Export, Widgets, Fasten) erscheinen erst bei Bedarf. Nur Liste und Vorschlag, nichts entfernen (Regel „keine Funktion fällt weg“) | Z2 | Paket GP-0168 (PR 303)
- [x] D315 Linie „nur Apple, iPad/Mac über iCloud“ für GainPlate prüfen: was darf in die iCloud des Nutzers (eigene Einträge, Ziele) und was nie (Werte aus Apple Health, Apple-Regel 5.1.3); iPad-Ansicht der neuen Oberfläche (Tabellen breiter, kein Zoom-iPhone); Mac über „Designed for iPad“. Nur Bericht mit Aufwand, Bau erst nach Niels' Ja (ändert „Nutzerdaten nur lokal“) | Z2 | Paket GP-0169 (PR 304)
- [ ] D316 Rechtstexte aus dem Abo vorbereiten: Liste der echten Datenflüsse von GainPlate (Foto an den Proxy, nichts gespeichert, Apple Health nur lesen/schreiben lokal, kein Konto, kein Tracking) als Eingabe für den Generator; Datenblatt der App (APP.md) dagegen prüfen. Abo-Wahl und Kosten (10–30 €/Monat ab Einreichung) bleiben bei Niels | Z1
- [ ] D317 Preismodell umsetzen (nach 12.12., zusammen mit D120): 29,99 €/Jahr, 8,99 €/Monat, Testzeit vor dem Bezahlen, Bezahlseite nicht vor dem Einstieg, kein Abbuchen ohne klare Erinnerung; Gratis-Umfang offen bei Niels (Fragebogen, 1–3 Wochen Vorlauf) | Z2 | Paket GP-0170
