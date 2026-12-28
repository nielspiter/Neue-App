# Übergabe Hausrunde (Laufen & Rad) – Konto 2

Stand 14.12.2026 22:15 Wien. Zweig claude/laufen-leitbild (von claude/project-thread-hebc7k). Projekt-id laufen.

## Erledigt
- LEITBILD.md (Strava), SOLL.md (Hausrunden, Wochenband, privat, Kein KI-Look), APP.md (Steckbrief, Varianten-Vorschlag).
- cznay1: projekte/laufen.json (37 Aufgaben, Meilensteine), entscheidungen/laufen.md, HUERDEN.md (3 Zeilen), Video-Auftrag, Meldung an Steuerung.

- Sources/Track/RouteMath.swift (GeoPoint, Länge, Splits, Tempo, RouteMatcher.isSameRoute + Live-Abstand gap, WeekBand) + Tests/RouteMathTests.swift (ungeprüft, kein Mac; CI baut erst mit project.yml).
- entwuerfe/: 5 Stile (Empfehlung **Startnummer**: #2433E8 auf #E6E8EB, Reflexgelb #E4FF2E nur Zielfahne, Oswald/Jost, 2-px-Ecken, 3-px-Tuschekanten), 6 Bildschirme × 5 Varianten,
  bilder/, auswahl.html, bewertung.md (zwei Bewerter blind), abstimmung.md, frage.json (= cznay1 fragen/laufen-entwuerfe.json), Erzeuger werkzeug/ (node werkzeug/build.js alle; node werkzeug/ausgabe.js).
- **Platz 1 (freigegeben, sofort bauen):** Heute-5 „Drei Startfelder“ · Aufzeichnen-2 (größte Zahl +12 s, Bestzeit-Ich-Leiste, Pause-Block, Ende halten) ·
  Auswertung-4 „Heute gegen Bestzeit“ (Abweichungsbalken je km, Höhenprofil, Speichern-Block) · Runden-2 (Startnummer-Zeilen, Mini-Striche, Start aus Zeile) ·
  Verlauf-2 (gestapelte Wochenbänder, Liste mit Herkunft) · Ich-2 (Wochenziel −/+, Plus mit beiden Preisen, „Daten bleiben“). HTML in entwuerfe/quellen/.

## Bau (Teil 2, 14.12. abends) – Commit 27d607ed
- App-Gerüst nach Vorlage Pulsbuch (grün gebaut): project.yml (com.nielspiter.hausrunde, Standort im Hintergrund nur während Aufzeichnung, Schriften Oswald/Jost als feste Schnitte, OFL),
  Recipe.swift (keine KI, Abo hausrunde.premium.yearly/monthly 24,99/3,99, 7 Tage gratis), L10n.swift (Sprachauswahl Wie das iPhone + 8), Views/Style.swift (alle Stil-Werte zentral).
- Track/Recorder.swift (CoreLocation, Auto-Pause, Live-Erkennung ab 400 m, Live-Abstand), Track/RouteBook.swift (Zuordnung, Bestleistungen, Anstieg, Abschnitte), Library.swift (SwiftData, GPX/CSV), Demo.swift (-seedDemo).
- Bildschirme nach Platz 1: TodayView (drei Startnummern, Wochenband, Tafel), RecordView, SummaryView, RoutesView (+ RouteDetailView), HistoryView, MeView (+ BestsView), PlanView.
- Texte: texte/strings*.py → `python3 texte/gen.py Resources` erzeugt alle 8 Sprachen (156 Schlüssel, check_strings grün). Neue Texte nur dort eintragen.
- docs/hausrunde/privacy.html + support.html. scripts/aktive_apps.txt: Hausrunde ergänzt (sonst baut die CI nicht; Steuerung informiert).
- Prüflauf CI 49392460143 gestartet – Ergebnis prüfen, Fehler beheben.

## Stilwechsel 14.12. ca. 23:30 (SOLL 22:55/23:00)
- Style.swift neu: Grundstil „Leicht“ (Werte in SOLL.md 7d); Oswald entfernt, Jost Light ergänzt; neues App-Symbol (weiße Runde auf Blau, Minzpunkt).
- CI: Lauf 1 (27d607ed) kompilierte, 2 Tests scheiterten an Rundung → behoben (bdc12f0c). Lauf 49404645521 (412b9b75) prüft Stil + Tests.

## Stand 15.12. ca. 03:15
- CI grün (Lauf 49404645521, 412b9b75). „Apple einrichten“ (49443711052): App-ID com.nielspiter.hausrunde angelegt; App-Eintrag in App Store Connect fehlt → Frage laufen-appstore-eintrag.json (cznay1).

## Stand 15.12. (Teil 3)
- Name: Claude-Vorschläge marke/namen-claude.md (Platz 1 **Lapio**, dann Laprio, Orbilo) + 3 Symbole (SVG). Astra-Auftrag frage-name-laufen-1 auf cznay1 eingereicht
  (Ergebnis kommt als docs/qualitaet/gegenlesen/frage-name-laufen-1.md). Danach blinde gemeinsame Rangliste → Name übernehmen (texte/strings4.py INFO, Recipe.displayName).
- Akzent #2F5BFF zu nah an Kilovia-Kobalt #1F4FD8 → Astra schlägt mit dem Namen eine eigene Akzentfarbe vor; danach Style.swift + STILREGISTER.

- Entwürfe Fassung 2: Apps/Hausrunde/entwuerfe/v2/ (README). 6 Bildschirme leicht neu (werkzeug/v2_screens.js, `node werkzeug/v2.js`), Stile A Morgenlauf / B Reflex / C Tartan;
  alte Entwürfe in entwuerfe/alt/. Claude-Prüfer blind: **Reflex** vorn (79). Astra frage-prio-design-laufen-v2-1 offen → Ergebnis docs/qualitaet/gegenlesen/frage-prio-design-laufen-v2-1.md.
  Frage laufen-entwuerfe-v2.json (zum Ansehen) auf cznay1. Wenn Astra zustimmt (oder nach Runde 2/3): Sieger in Views/Style.swift einbauen + STILREGISTER + App-Symbol.

- 15.12. ~04:20 Wien: Grundstil **Reflex** vorläufig eingebaut (Style.swift, Graphics/RoutesView, icon_motif.py + icon.png) – Commit 2ba1be8a, **CI-Lauf 49452291395 prüfen**.
- OpenAI-Guthaben (Astra) seit 15.12. ~03:00 UTC wieder leer (HTTP 429 insufficient_quota) → beide Astra-Aufträge liegen; an Steuerung gemeldet. Nicht neu einreichen, sie laufen nach.
- Name-Entscheidung „Lapio“ erst nach Astra (oder wenn Guthaben lange fehlt: als Annahme übernehmen und in entscheidungen/laufen.md eintragen).

## Stand 18.12.2026 (Konto-1-Chat, besitzer) – Durcharbeiten bis TestFlight
- Name **Lapio** übernommen (Empfehlung, Astra-Ausfall ignoriert): Anzeigename, Ortungstext, Rezept, GPX, docs/hausrunde/*.html. Ordner/Bundle bleiben `Hausrunde`/`com.nielspiter.hausrunde`.
- Auswertung: Streckenumriss (ohne Kartendienst) + „Als Bild teilen“ mit 200-m-Schutzzone (`Views/ShareCard.swift`, Test `testPrivacyZoneTrimsStartAndEnd`).
- Neu: STORE.md (8 Sprachen, Datenblatt, Prüfnotiz), BEGRUENDUNG.md (je Bildschirm, Alternativen), VORSTELLUNG.md.
- TestFlight-Lauf 50254114382 + Foto-Lauf 50254111315 gestartet (auf 5d0734d7); CI 50254301798 auf 62b48843.
- Ergebnis: TestFlight 50254114382 (alter Stand) und **50283968528 (Lapio) erfolgreich**; CI 50254301798 grün; Fotos 50259481390 neu in docs/screenshots/.
- Für Zugang 2 (ab 19.12.): Offen: Live Activity (Sperrbildschirm), Apple Health, iCloud-Abgleich; Fotos nach neuem Stand nochmal (`6-`).

## Nächste Schritte (Teil 2/3)
1. Sobald die Frage „Erledigt“ hat (koordination/projektseite/antworten/) oder „Apple einrichten“ den Eintrag meldet:
2. TestFlight-Lauf (einmal am Tag): Workflow „TestFlight“ mit Ordner Hausrunde. Abo-IDs/App-ID in App Store Connect = Teil des Inhabers (docs/EINRICHTUNG.md).
3. Noch offen im Bau: Sperrbildschirm-Anzeige (Live Activity), Apple Health (braucht Berechtigung in der App-ID → Hürde), Teilen als Bild mit Wohnungs-Schutzzone, Karte in der Auswertung.
4. Marke (SOLL 19:40/19:50): internationaler Name + Logo mit Astra (Hürde Name), dann Anzeigename nur in texte/strings4.py INFO und Recipe.displayName ändern.
5. Varianten überarbeiten (Auftrag 23:05): alte Entwürfe nach entwuerfe/alt/, Claude ≥ 3 + Astra ≥ 3 leichte Grundstile, Bildschirme neu, Frage laufen-entwuerfe-v2.json; Astra-Läufe nachholen (Guthaben wieder da, SOLL 20:20) – nie parallel starten.
6. Übersetzungen gegenlesen lassen (zweites Modell).

## Meilensteine (Schätzung)
Entwürfe fertig 14.12. (erledigt) · TestFlight 22.12. · Rückmeldung/Sprachen 8.1.2027 · App Store 25.1.2027 (nach Ja des Inhabers).

## Wecker
„Wecker › Laufen & Rad (Teil 3) (stündlich)“ (trig_01TxCGrwAqtoqADXn7zjfAme, Minute 4) weckt Teil 3 (session_017o49zEAC5oGu8E13ppKja5).
Alter Wecker Teil 2 (trig_015zt4jhhn3sYSy5SGkX5xWf) konnte nicht gelöscht werden (Freigabe verweigert) → Steuerung bitte löschen; Teil 2 beendet Runden still.
Ältester Wecker Teil 1 (trig_01MjEYe1LXAUKADEAsBxz1ri) ebenfalls durch die Steuerung löschen. Keinen weiteren anlegen.

## Übernahme Zugang 2 (19.12.2026 ~09:10 Wien, Teil 3 → Teil 4)
Laut auftraege.md (18.12. 10:40) gehört Laufen ab 19.12. 9:00 ganz Zugang 2 (besitzer in projekte/laufen.json gesetzt). Teil 3 hatte das Kontext-Limit erreicht → Nachfolger „Laufen & Rad (Teil 4)“.
Stand: Name **Lapio**, Grundstil Reflex, Teilen-Bild mit 200-m-Schutzzone, Store-Texte 8 Sprachen, BEGRUENDUNG/VORSTELLUNG, TestFlight 50283968528 grün (18.12.).
Nächste Schritte (Teil 4, durchlaufend, keine Fragen an Niels – nur FUER_NIELS_AM_ENDE.md):
1. Zuerst koordination/zugang2-beitraege.md und koordination/pruefung-z2/laufen.md (falls vorhanden) lesen, Passendes übernehmen.
2. Sperrbildschirm-Anzeige (Live Activity: Zeit, km, Abstand zum Bestzeit-Ich) – Widget-Erweiterung in project.yml, nur App-Dateien.
3. Apple Health (Workouts schreiben/lesen; Berechtigung → Hürde, als Annahme bauen), danach iCloud-Abgleich (CloudKit privat).
4. Bildschirmfotos neu (Workflow „Bildschirmfotos“), dann TestFlight höchstens einmal am Tag.
5. Astra-Aufträge frage-name-laufen-1 / frage-prio-design-laufen-v2-1 sind durch die Entscheidung 18.12. erledigt – nur noch nachholen, falls Guthaben da und es Neues bringt.

Wecker: „Wecker › Laufen & Rad (Teil 4) (stündlich)“ trig_017NqR96bhiUmNaCgCmEmFhj (Minute 4) → Teil 4 (session_017o49zEZtN7TUcjoQkKMpDb). Alter Wecker Teil 3 trig_01TxCGrwAqtoqADXn7zjfAme: Löschen verweigert → Steuerung löscht; Teil 3 endet still.

## Teil 4 (19.12.2026, Zugang 2)
- **Sperrbildschirm-Anzeige** (Live-Aktivität + Dynamic Island): `Shared/RunActivity.swift`, `Widget/LapioWidget.swift` (Ziel `LapioWidget`, App-ID `com.nielspiter.hausrunde.widget`), `Sources/LiveRun.swift`; Aufrufe in `Recorder`. Uhr läuft auf dem Sperrbildschirm von selbst; neu gesetzt bei Pause/Weiter, neuer Runde, alle 50 m oder ≥ 3 s Änderung des Abstands. Alle Texte setzt die App (gewählte Sprache) → Widget ohne eigene Übersetzungen. Abstand zum Bestzeit-Ich nur mit Plus (wie in der App). Ab Werk an, Schalter „Auf dem Sperrbildschirm“ im Profil. Tests `LiveRunTests`.
- **Apple Health** (ab Werk aus, Schalter im Profil): `Sources/HealthLink.swift`. Schreibt jede gespeicherte Einheit als Training mit Strecke + Spur; übernimmt Läufe/Rad/Gehen/Wandern anderer Quellen (Apple Watch) mit Spur (erste Übernahme 90 Tage, dann ab letzter), ordnet sie Hausrunden zu. `Activity.healthID` (neu, optional) verhindert Doppelte; Quelle „Apple Health“. Fähigkeit HEALTHKIT per Workflow „App-IDs und Fähigkeiten“ eingeschaltet (Eintrag in `scripts/asc_faehigkeiten.json` auf diesem Zweig – beim Einmischen übernehmen). Tests `HealthLinkTests`.
- **iCloud-Abgleich: bewusst NICHT gebaut.** Projektregel „Nutzerdaten nur lokal“ (CLAUDE.md, GainPlate-Wächter GP-0169) – erst mit Niels' Ja; Zeile in FUER_NIELS_AM_ENDE.md. Vorbereitung bei Ja: `@Attribute(.unique)` an `Activity`/`HomeRoute` entfernen, Standardwerte für alle Felder, `ModelConfiguration(cloudKitDatabase: .private("iCloud.com.nielspiter.hausrunde"))` nur bei Schalter an, Berechtigung iCloud/CloudKit + Push.
- CI grün (Lauf 50463976565). TestFlight 19.12. angestoßen (einmal am Tag).
- **Kern-Texte in 8 Sprachen** (Befund Zugang 2, an-steuerung 19.12. 09:30): `Sources/CoreTexts.swift` gibt 41 sichtbare Kern-Texte (Bezahlseite, Fragebogen, Gratis-Test) über `AppConfig(texts:)` vor, Schlüssel `core.<kern>` in allen `Localizable.strings`; Abo heißt überall „Plus“. Gilt für die Sprache beim App-Start. Test `CoreTextsTests`. Datenschutz-Manifest: FileTimestamp C617.1 ergänzt (Kern ResultCache).
- Stand 19.12. ~11:30: CI grün, TestFlight 50464912515 grün (Build mit Sperrbildschirm + Health), Bildschirmfotos 50464893334 neu (docs/screenshots/Hausrunde-*). Nächste TestFlight frühestens 20.12. (enthält dann Kern-Texte + Health-Absicherung).
- Offen/Ideen: Rückmeldungen aus TestFlight einarbeiten (Workflow „Rückmeldungen“ läuft nur beim Einmischen in den Sammelzweig); iCloud nur mit Ja; Bildschirmfoto der Sperrbildschirm-Anzeige wäre schön (Simulator zeigt Live-Aktivitäten nicht im Workflow).
- 20.12. 00:10 Wien: TestFlight 50551508334 grün (enthält Kern-Texte 8 Sprachen + Health-Absicherung). Nächste frühestens 21.12., nur wenn es Neues gibt.
- 20.12. 14:24 Wien: Apple-Ablehnung wegen fehlendem Kamera-Hinweistext (Kern enthält Kamera-Code) von anderer Zugang-2-Sitzung behoben, TestFlight 50630882736 grün. Lapio selbst nutzt die Kamera nicht; Text am 20.12. ehrlich gefasst („verwendet die Kamera derzeit nicht“), kommt mit der nächsten TestFlight.
- 21.12. 00:10 Wien: TestFlight 50692354987 grün (Kamera-Hinweistext „derzeit ungenutzt“). Nächste nur, wenn es Neues gibt.

## 21.12.2026: Funktionsprüfung und Design umgesetzt
- Auto-Pause greift im Stand auch ohne neue Punkte; Punktzeiten stammen vom GPS, nicht vom Eintreffen. Tests: `Tests/RecorderTests.swift`.
- Zwischenstand `RunDraft` (alle 50 m/10 s): Nach einem Abbruch bietet Lapio „Fortsetzen“, „Speichern“, „Verwerfen“ an.
- Ohne genauen Standort startet keine Uhr. Wochen rechnen in der Zeitzone des iPhones. Health sucht mit 7 Tagen Überlappung, Gelöschtes kommt nicht wieder.
- TestFlight-Ablauf trägt die Health-Berechtigung ins Archiv ein (`Config/archiv_berechtigungen.txt`). Am Gerät noch nicht geprüft.
- Design: Rennen auf der Form der Runde mit Lupe, Wortlaut statt Vorzeichen, eine Hauptkarte auf Heute, Wochensäulen, Menüleiste „classic“ (Startknopf fehlt auf Heute).
- Offen: Feldtest (30 Min. gesperrt, Ampel, zweimal dieselbe Runde), einfache Trainingspläne (SOLL 2).

## 27.12.2026: Runde 11 und 12
- Abstand unterwegs rechnet `Track/Rival.swift`: am selben Ort, ohne Sprünge. Von A nach B wartet das Bestzeit-Ich am Ziel, auf dem Rundweg läuft es über den Start weiter.
- „Eine Runde“: Antippen oder waagrecht Ziehen auf den Ringen wählt einen Lauf (`RouteRings.chosen`); nur die letzten acht Läufe und die Bestzeit haben einen eigenen Ring. Die Zeile öffnet weiter den Lauf.
- „Verlauf“, Monat und Jahr: je Hausrunde ein Bild nur mit den Läufen dieser Zeit (`HistoryView.rounds`, `RingStyle.period`).

## 28.12.2026: Funktion
- Puls: `Sources/Pulse.swift` liest Schnitt und Höchstwert aus Apple Health, nur in der Auswertung gespeicherter Einheiten, ohne etwas zu speichern.
  Wer „Apple Health“ schon vorher eingeschaltet hatte, bekommt dort einmal den Knopf „Puls aus Apple Health zeigen“ (erst dann fragt iOS). Am Gerät ungeprüft.
- Eigene Aufzeichnungen merken sich ihr Ende (`Activity.ended`). Bei langen Pausen steht kein Puls da, weil der Schnitt sonst nicht der des Laufs wäre.
- Einstieg: nur noch Begrüßung und Sportart; Wochenziel beginnt mit 20 km und steht in „Ich“.

## 27.12.2026: Runde 14 (Lauf 12 der Prüfung)
- Menüleiste: eigene Ansicht `Views/PageTabs.swift` statt `TabShell` des Kerns (gleiche Zeichenfelder, Wörter auch bei größter Schrift, 6 pt Luft auf iPhones mit Home-Taste).
- Ring nach dem Speichern: „Bestzeit“ steht am grünen Ring (`RingPicture.bestPlace`), „gleich“ ist grau (`RouteVerdict.line`), „schneller“ eine volle Linie mit hohlem Punkt, Legende nur schneller und langsamer.
- `Rival`: Passt der erste Ort nicht zur Haustür, wird der Start aus dem Weg nach 8 s zurückgerechnet; je Ort zählt höchstens der Weg in doppeltem Bestzeit-Tempo. Tests: `Tests/Runde14Tests.swift`.
