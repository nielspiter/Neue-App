# Soll-Konzept: Formwerk

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: **61,5 von 100** (Grundniveau 70 nicht erreicht, 7 Sperrpunkte nicht voll erfüllt)

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · Bildschirmfotos in `docs/screenshots`

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 55,9 von 100** (bisher: 61,5) · Teil A 21,9 (23 von 42) · Teil B 10,0 (übernommen/angepasst) · Eigenes Soll 24,0 (18 von 30)

Nicht voll erfüllte Sperrpunkte: A1, A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Falsche Datenschutz-Aussage: „Fotos bleiben auf deinem iPhone“ auf der Bezahlseite und in der Begrüßung (Fotos). Körperfotos, Gewicht und Größe gehen an die KI. A17 offen.
2. Fotos zeigen Zahlen, die das Soll verbietet: „6,5/10“ je Muskelgruppe, „+1,0“ Form-Index, „−3,0 %“ Körperfett in 42 Tagen aus zwei Schätz-Spannen (B3.3, B3.4).
3. Einstieg führt nach dem Fragebogen zur Bezahlseite, Wochenabo angelegt; Menüleiste verdeckt Inhalte (Vergleich, Fortschritt, Schalter im Profil).


Quelle der Marktdaten: `docs/branche/03-koerper-aussehen.md`, Abschnitt „Formwerk“ und „Gruppenübergreifende Lehren“.
Die Zahlen dort stammen aus dem US- und UK-Store; der deutsche Store ist nicht geprüft.

Hinweis zum Ist-Stand: Bewertet wurden Code und die zehn Bildschirmfotos `docs/screenshots/Formwerk-*.jpg`. Die Fotos
zeigen ein Beispiel-Ergebnis. Echte KI-Qualität (Stufe 2) und Rundgang-Roboter (Stufe 1) sind noch nicht gelaufen.

## Funktionsvergleich (Stand 2026-11-28)

Tabelle von dreizehn Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/Formwerk.md`.
Kennzahl N5 heute: 5 von 12 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.

- **Neu aus dem Vergleich:** Häufigste Klage der ganzen Nische ist „alles eingegeben, Fotos gemacht, dann erst
  Bezahlseite“ (Vscale, trackBod, Rate My Physique, Recomp AI; geschriebene Bewertungen 1,5 bis 1,6 Sterne).
  Neuer direkter Vergleich: GainFrame (seit 03/2026, Pose-Vorlagen, Vergleich, Muskelgruppen).
- **Übernehmen (Muss):** Bezahlseite erst nach dem ersten Ergebnis (wichtigste Lücke, Soll P6); Worte statt
  Kommazahlen; Kamera mit durchscheinendem letzten Foto und Selbstauslöser; Mitteilung am eigenen Termin.
- **Übernehmen (Kür):** Körperfigur mit eingefärbten Muskelgruppen (eigene Zeichnung); Fotos nachträglich angleichen;
  ein Satz „Das hat sich verändert“; ältere Fotos als Startpunkt einlesen.
- **Vorsprung, den keiner hat:** erst sehen, dann zahlen und nie Geld pro Scan; Körperfett als Spanne; Foto wird
  geprüft statt geraten; gleiches Foto, gleiches Ergebnis (noch messen); Fotos nur auf dem iPhone, ab 18.
- **Weglassen:** Note für den ganzen Körper (auch unser Form-Index), Zentimeter-Maße aus dem Foto, Zukunftskörper-Bild,
  Ranglisten, Essen und Schlaf, Wochenabo.

## 1. Für wen und wofür (ein Satz)

Für Erwachsene, die Krafttraining machen und sehen wollen, ob es wirkt: alle paar Wochen ein Foto in gleicher Pose,
ehrlicher Vergleich mit vorher und zwei bis drei klare Trainings-Schwerpunkte, ohne Note für den Körper.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| MuscleMax AI (4,5 Sterne, 635 Bewertungen, UK) | Muskelgruppen mit Stärken und Schwächen, Trainingsplan, 90-Tage-Reise mit Fortschrittsfotos | Scan-Pakete zusätzlich zum Abo; Vorwurf unglaubwürdiger Ergebnisse; Freigabe ab 9 bei Körperfotos |
| Rate My Physique (4,6 Sterne, 208 Bewertungen) | Bester Vergleich nebeneinander, Gewohnheiten, Teilen | Harte Bezahlschranke kommt überraschend; „Zukunftskörper“-Bild weckt falsche Erwartungen |
| Umax (4,6 Sterne, 52.000 Bewertungen, US) | Stärkste Marke der Gattung, klare Tipps | Gesicht statt Körper; Kosten pro Scan trotz Abo, Abstürze, verletzende Werbung, Tracking |

Größte Lücke laut Bericht: eine seriöse App für Erwachsene ohne Note für den Menschen, ohne Scan-Pakete, mit Spannen,
streng vergleichbaren Verlaufsfotos und Fotos, die das Gerät nur zur Auswertung verlassen.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Einschätzung je Muskelgruppe in Worten (stark, ausgeglichen, Nachholbedarf) mit Begründung am Foto | Ergebnis zeigt je Muskelgruppe eine Stufe in Worten und einen Satz „weil …“ | **teilweise.** Sieben Muskelgruppen mit Satz; aber als Zahl 1 bis 10 mit Kommastelle statt in Worten (`Views/CheckInResultView.swift`, `Formwerk-5-vergleich.jpg`: „6,5/10“) |
| P2 | Verlauf mit Vergleich nebeneinander und fester Pose (Schablone auf dem Kamerabild) | Kamera zeigt Körper-Umriss oder das letzte Foto durchscheinend; Vergleich-Foto | **teilweise.** Vergleich mit Schieberegler und nebeneinander (`Formwerk-5-vergleich.jpg`); Kamera hat nur einen Hochformat-Rahmen und Tipps, keine Pose-Schablone (`Recipe.swift`, Kern `CaptureView.swift`) |
| P3 | Fahrplan, der direkt aus den schwächeren Bereichen folgt | Start zeigt Fokus aus dem letzten Check-in, Einheiten abhakbar | **erfüllt.** `Formwerk-3-start.jpg` („Dein Fokus“, „Training diese Woche“), `Formwerk-6-fortschritt.jpg` (12 Wochen) |
| P4 | Erinnerung für das nächste Foto im gewählten Abstand (2 bis 4 Wochen) | Mitteilung kommt am Tag des nächsten Termins | **teilweise.** Termin und Countdown auf der Startseite; die Mitteilung kommt aber jeden Sonntag, nicht im gewählten Rhythmus, und ist anfangs aus (`Views/ProfileScreen.swift`) |
| P5 | Alterstor 18+, Hinweis, Hilfe bei Essstörungen | Fragebogen, Profil, Ergebnis | **erfüllt.** `Recipe.swift` (18+), Frage zum Körperbild (`Formwerk-1b-koerperbild.jpg`), Hilfe-Karte und kein Abnehm-Rat bei niedrigen Werten (`CheckInResultView.swift`, `proxy/src/recipes/physique.ts`) |
| P6 | Erstes Ergebnis kostenlos und vollständig, bevor eine Bezahlseite kommt | Rundgang bis zum Ergebnis ohne Bezahlseite | **teilweise.** 2 Gratis-Check-ins, aber die Bezahlseite kommt direkt nach dem Plan vor dem ersten Foto (Einstieg „Plan, dann Bezahlseite“); schließbar |

## 4. Vorsprung (zwei bis vier Punkte, sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Preis schon vor dem ersten Foto genannt | Fragebogen-Ende oder Plan nennt Preis und Zahl der Gratis-Check-ins | **offen.** Kein Preis vor der Bezahlseite; nur „2 gratis“ auf der Startseite |
| V2 | Körperfett nur als Spanne mit „Schätzung“, auf Wunsch ganz ausgeblendet | Ergebnis-Foto zeigt Spanne; Schalter im Profil | **erfüllt.** „16–20 %, Körperfett (Schätzung)“ (`Formwerk-4-ergebnis.jpg`), Schalter (`Formwerk-7-profil.jpg`) |
| V3 | Foto wird geprüft (Licht, Pose, Kleidung) und sonst abgelehnt, statt zu raten | Testfoto zu dunkel oder mit zwei Personen wird abgelehnt und zählt nicht | **erfüllt (am Code belegt, Test steht aus).** Sechs Ablehnungsgründe (`physique.ts`), „zählt nicht als Check-in“ (`CheckInResultView.swift`) |
| V4 | Klares Versprechen: Fotos nur lokal, kein Tracking, keine Werbung; sachlicher Ton | Texte in Fragebogen und Bezahlseite | **teilweise.** „Fotos bleiben auf deinem iPhone“ und „werden zur Auswertung übertragen und dort nicht gespeichert“ stehen im Fragebogen; „kein Tracking, keine Werbung“ fehlt; die Bezahlseite sagt nur „Fotos bleiben auf deinem iPhone“ ohne den Zusatz zur Übertragung |

## 5. Vermeiden (bekannte Fehler der Nische)

„Erfüllt“ heißt hier: Der Fehler wird vermieden.

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Gesamtnote für den Körper, Ranglisten | Nirgends eine einzelne Zahl für den ganzen Körper | **teilweise.** Keine Rangliste, keine Attraktivität; aber der „Form-Index … von 10“ ist ein Durchschnitt über den ganzen Körper und steht groß im Ergebnis, wenn Körperfett ausgeblendet ist, dazu im Verlauf und im Vergleich (`Models.swift`, `CheckInResultView.swift`, `ProgressScreen.swift`) |
| F2 | Scan-Pakete oder Guthaben neben dem Abo | Durchsicht aller Kaufstellen | **erfüllt.** Nur drei Abos (`Recipe.swift`) |
| F3 | Erzeugte „So siehst du in 6 Monaten aus“-Bilder | Keine Bild-Erzeugung | **erfüllt.** Nicht vorhanden |
| F4 | Wochen-Abo als Standard; beschämende Sprache | Foto der Bezahlseite mit Preisen; Texte | **teilweise.** Sprache sachlich; Jahresabo im Code vorausgewählt, Wochen-Abo wird aber angeboten und das Foto `Formwerk-8-bezahlseite.jpg` zeigt keine Preise |
| F5 | Freigabe unter 18+ | Einstufung im Store | **teilweise.** Alterstor in der App ja; Einstufung im Store laut `APP.md` noch offen |

## 6. Punktzahl

Rechenweg wie in `docs/MESSLATTE.md`: erfüllt 2, teilweise 1, offen oder nicht prüfbar 0; je Teil auf seine Höchstpunktzahl umgerechnet.

- Allgemeine Messlatte (Teil A, 40 Punkte): **24,8** (26 von 42 Rohpunkten)
- Nische (Teil B3, 20 Punkte): **10,0**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **26,7** (20 von 30 Rohpunkten)
- **Summe: 61,5**
- Offene Pflichtpunkte (Sperrpunkte, nicht voll erfüllt): **A1, A3, A4, A12, A19, A20 (teilweise), A21 (offen)**

### Teil A im Einzelnen

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | teilweise | 2 Gratis-Check-ins, aber Bezahlseite nach dem Plan vor dem ersten Foto (`Recipe.swift`: Einstieg „planThenPaywall“) |
| A2 Preis früh genannt | offen | Kein Preis in Fragebogen oder Plan (`Formwerk-2-plan.jpg`) |
| A3 ⛔ Bezahlseite vollständig | teilweise | Schließen und Wiederherstellen sichtbar (`Formwerk-8-bezahlseite.jpg`); Preis, Zeitraum, Testphase nur im Code, kein Abbuchungsdatum; Kauf-Knopf „Jetzt starten“ ohne Preis |
| A4 ⛔ Echter Betrag, kein Wochenabo voraus, kein zweites Angebot | teilweise | Im Code erfüllt (`PaywallView.swift`), am Foto nicht belegbar |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur drei Abos |
| A6 Kündigen im Profil erklärt | teilweise | Nur „Premium freischalten“ und „Wiederherstellen“ (`Formwerk-7-profil.jpg`) |
| A7 Spanne und Sicherheitsstufe | erfüllt | „16–20 %“ und „Ordentliche Schätzung“ (`Formwerk-4-ergebnis.jpg`) |
| A8 Begründung je Aussage | erfüllt | Satz je Muskelgruppe, „warum“ je Schwerpunkt (`CheckInResultView.swift`, `physique.ts`) |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Check-ins werden gespeichert; Stabilität nicht gemessen |
| A10 Schlechte Fotos abgelehnt | erfüllt | Sechs Ablehnungsgründe mit Tipp, zählt nicht (Code); Testfotos stehen aus |
| A11 Ergänzen und korrigieren | teilweise | Textfeld vor dem Foto, Gewicht; Ergebnis nicht korrigierbar, kein neues Auswerten |
| A12 ⛔ Nie mehr behaupten als das Foto hergibt | teilweise | „Schätzung“ überall; aber Noten mit Kommastelle je Muskelgruppe und „−3,0 %“ Körperfett-Unterschied als genaue Zahl im Vergleich (`Formwerk-5-vergleich.jpg`); Fotos mit Fallen nicht getestet |
| A13 Quelle und Stand | teilweise | Als Schätzung gekennzeichnet; Eiweiß-Regel „1,6–2 g je kg“ ohne Quelle (`Formwerk-2-plan.jpg`) |
| A14 Konkreter nächster Schritt | erfüllt | Schwerpunkt mit Übungen, nächster Termin mit Datum (`Formwerk-3-start.jpg`) |
| A15 Verlauf, Vergleich, Erinnerung | erfüllt | Vergleich, Verlauf, Erinnerung (`Formwerk-5-vergleich.jpg`, `Formwerk-6-fortschritt.jpg`) |
| A16 Mehr als ChatGPT | erfüllt | 12-Wochen-Plan, Termine und Eiweiß-Spanne werden auf dem Gerät gerechnet (`Plan.swift`, mit Tests); Vergleichsbild zum Teilen |
| A17 Datenschutz-Satz vor erstem Foto, Export frei | teilweise | Sätze im Fragebogen, nicht vor der Kamera; kein Export aller Fotos und Werte |
| A21 ⛔ Zustimmung vor erstem Foto an die KI | offen | Fehlt im Kern. Hier besonders wichtig: Körperfotos sind Gesundheitsdaten (`APP.md`, offene Punkte) |
| A18 Fragebogen kurz, jede Frage nützt | teilweise | 11 Fragen und 2 Info-Seiten; die Antworten werden genutzt, der Weg ist aber lang |
| A19 ⛔ Technik sauber | teilweise | Dunkel in Ordnung (`Formwerk-9-start-dunkel.jpg`); schwebende Menüleiste verdeckt Werte und Schalter (`Formwerk-5-vergleich.jpg`, `Formwerk-6-fortschritt.jpg`, `Formwerk-7-profil.jpg`); große Schrift und Stufe 1 nicht geprüft |
| A20 ⛔ Eigenständig, Altersfreigabe, Schutz, keine Gesamtnote | teilweise | Eigene Variante, 18+, starker Schutz; aber „Form-Index von 10“ wirkt als Gesamtnote für den Körper |

### Teil B3 im Einzelnen

Punkt 5 der Gruppe ist eine Konzeptfrage nur für Haltungscheck und Farbsaison. Für Formwerk werden deshalb die vier
zutreffenden Punkte gewertet, je 5 Punkte.

| Punkt | Stand | Beleg |
| --- | --- | --- |
| 1 Feste Aufnahme-Schablone | teilweise | Hochformat-Rahmen und Tipps „gleicher Ort, gleiches Licht“; keine Pose-Schablone |
| 2 Vergleich nebeneinander, Zeitstrahl, Erinnerung alle paar Wochen | teilweise | Vergleich und Zeitstrahl ja; Erinnerung wöchentlich statt im Rhythmus, anfangs aus |
| 3 Keine Gesamtnote, nur Merkmale und Verlauf, 18+ | teilweise | 18+ ja; Form-Index als Gesamtzahl |
| 4 Keine medizinisch klingenden Messwerte ohne Einordnung | teilweise | Körperfett als Spanne mit „Schätzung“; Verlaufslinie durch die Mitte der Spanne und „−3,0 %“ wirken wie Messwerte |

## Nächste Runde: die 5 wirksamsten Änderungen

**In der App**
1. Form-Index und Noten 1 bis 10 ersetzen: je Muskelgruppe drei Stufen in Worten mit Pfeil für die Veränderung; keine Zahl für den ganzen Körper; im Vergleich „etwas niedriger“ statt „−3,0 %“ (löst A20, A12, B3.3, B3.4, F1, P1).
2. Einstieg umstellen: nach dem Plan direkt das Startbild, Bezahlseite erst nach den Gratis-Check-ins; auf der Plan-Seite Preis und „2 Check-ins gratis“ nennen (A1, A2, P6, V1).
3. Erinnerung an den gewählten Rhythmus koppeln (Mitteilung am Tag des nächsten Termins, beim ersten Speichern anbieten) und das letzte Foto beim Aufnehmen als Vorlage zeigen, soweit die App das ohne Kern kann (P2, P4, B3.1, B3.2).

**Wunsch an den Kern**
4. Zustimmungs-Seite vor dem ersten Foto mit Namen des KI-Dienstes, für Formwerk mit Zusatz zu Gesundheitsdaten (A21; steht schon in `APP.md` als Wunsch).
5. Kamera mit Pose-Schablone oder durchscheinendem letzten Foto; schwebende Menüleiste darf keinen Inhalt verdecken; Bezahlseite mit Abbuchungsdatum, Preis am Kauf-Knopf und Kündigungs-Erklärung im Profil (B3.1, A19, A3, A4, A6).

## 7. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (erste Messung) | 2026-11-28 | 61,5 | Ausgangsstand, noch nichts geändert |
