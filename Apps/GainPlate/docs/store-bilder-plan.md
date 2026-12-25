# GainPlate: Plan für die App-Store-Bilder (ENTWURF)

> **ENTWURF.** Nichts davon ist aufgenommen, hochgeladen oder vom Inhaber bestätigt. Reihenfolge, Überschriften und
> Auswahl brauchen das Ja des Inhabers. Hochladen erst nach der Freigaberegel der Messlatte (Nr. 11) und erst, wenn die
> Voraussetzungen in Abschnitt 3 erfüllt sind.

- Datum: 8.12.2026
- Grundlage: GainPlate · Masterplan Nr. 1 (8.12.2026, 00:55 Uhr; E2, E3, E10 bis E15, F1 bis F12)
- Code-Stand: `3258b81f` (Zweig `claude/gp-0254-store-bilder`)
- Stützt sich auf: Store-Texte-Entwurf `Apps/GainPlate/docs/store-texte-masterplan-1.md` (Zweig `claude/gp-0252-store-texte`,
  Belegtabelle Nr. 1 bis 32; „Nr.“ unten meint diese Tabelle)
- Gelesen: `Apps/GainPlate/screenshots.txt`, `Apps/GainPlate/STORE.md` (Abschnitte „Store-Bildschirmfotos“ und
  „Bildschirmfotos: ein Satz je Ziel“), `docs/qualitaet/GainPlate/LIESMICH.md`, `Resources/DemoPhotos/LIZENZEN.md`,
  `Sources/NewSurface.swift`, `Sources/Design/SurfaceStyle.swift`, `Sources/GoalModes.swift`, `Tests/NoLoseAdvertisingTests.swift`,
  `.github/workflows/screenshots.yml`
- Der alte Plan in `STORE.md` (Satz „Aufbauen“ mit `1-fragebogen`, `15d-training-oben-drauf`, `3e-wochenplan`,
  `16d-bezahlseite-14-tage` usw.) zeigt Stufe 1 und Dinge, die der Masterplan zurückbaut oder nicht mehr bewirbt. Er wird
  durch diesen Plan ersetzt, sobald der Inhaber zustimmt; `STORE.md` bleibt bis dahin unverändert.

## 1. Bilder in Reihenfolge (Vorschlag: 9, dazu ein dunkles als Tausch)

Für alle Bilder gilt: nur neue Oberfläche **und** Stufe 2 (`-newSurface YES -surfaceStage2 YES`), Beispieldaten
(`-seedDemo YES`), kein Schutzfall (kein `-seedED`), keine Bezahlseite (kein `-showPaywall`, kein `-npRow subscription`),
kein Abnehmen (kein `-seedLose lose|on|over|under|underdays|goal|fast`, kein `-shotLoseOffer`), hell.

**Heute gibt es keine einzige öffentliche Zeile mit Stufe 2.** Alle passenden Zeilen in `screenshots.txt` beginnen mit
`privat-` und landen verschlüsselt in `qa/privat/`. Die Spalte „Vorbild“ nennt darum die private Zeile mit denselben
Startargumenten; für den Store ist je Bild eine **neue, nicht-private Zeile** nötig (Spalte „Neue Zeile“, Namensanfang
`store-`, nur vorgeschlagen, nicht eingetragen). Wo ein Startargument fehlt, steht „fehlt“.

Überschriften: eigener Wortlaut, neutral für alle Ziele, keine Zahl, kein Preis, keine Testtage, kein Gesundheits- oder
Genauigkeitsversprechen, nichts von Cal AI. Alle DE- und EN-Überschriften wurden gegen die Wortliste aus
`NoLoseAdvertisingTests` gelesen (kein „abnehm“, „Diät“, „Defizit“, „schlank“, „lose weight“, „diet“, „deficit“ usw.).

| Nr. | Bildschirm | Überschrift DE | Überschrift EN | Belegt (Store-Text) | Vorbild (privat) | Neue Zeile (Vorschlag) |
|---|---|---|---|---|---|---|
| 1 | Foto-Ergebnis oben: Essensfoto, kcal mit „ca.“, Eiweiß, Kohlenhydrate, Fett | Essen fotografieren, Nährwerte sehen | Snap your meal, see the nutrients | Nr. 3, 9 („Foto rein, Kalorien und Nährwerte raus“) | `privat-s2-foto-ergebnis-s2-hell` | `store-01-foto-ergebnis -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES -shotScan YES` |
| 2 | Kamera aus der Mitte, Reihe Strichcode · Suchen · Gemerkte unter dem Auslöser | Kamera direkt aus der Mitte | The camera, right from the middle | Nr. 8, 13 („Mitte öffnet direkt die Kamera“, „Wege direkt unter dem Auslöser“) | `privat-s2-beleg-2-kamera` | `store-02-kamera -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES -shotScan YES -shotCameraPreview YES` |
| 3 | Blatt „Mahlzeit ergänzen“: Lebensmittel und Gramm anpassen | Geschätzt, nicht gewogen. Schnell angepasst. | Estimated, not weighed. Quick to adjust. | Nr. 10 (`{CA_HINWEIS}`: „Lebensmittel und Gramm passt du danach an“) | `privat-s2-beleg-4-korrigieren` | `store-03-anpassen -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES -shotScan YES -shotCorrect YES` |
| 4 | Heute: kcal übrig/gegessen, Eiweiß, Kohlenhydrate, Fett, Wochenstreifen | Dein Tag auf einen Blick | Your day at a glance | Nr. 16 | `privat-gp0121-heute-neu-hell` | `store-04-heute -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES` |
| 5 | Kalender auf Monat gezoomt | Woche, Monat, Jahr: einfach zurückblättern | Week, month, year: look back with ease | Nr. 17 (E11) | keins (`privat-xxl-kalender` ist größte Schrift, `-openCalendar` ist der alte Tagebuch-Kalender) | `store-05-kalender -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES -shotCalendarZoom month` (**Startargument fehlt**, müsste in `Z2CalendarZoom`/`NewTodayView` gebaut werden) |
| 6 | Fortschritt: Soll- und Ist-Kurve mit Abstand, Weg zum Ziel, Zähler bis zum ersten Wochen-Abgleich | Plan und Gewicht nebeneinander | Your plan and your weight, side by side | Nr. 18, 20 (E14, E15) | `privat-gp0121-fortschritt-neu-hell` | `store-06-fortschritt -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES -startTab progress` (am Bild prüfen, ob die Beispieldaten zwei Wiegungen seit Planstart haben, sonst zeigt die Karte „wartet“, `Z2PlanCourse.swift:86-89`) |
| 7 | Fortschritt: Körperwerte-Karte (Körperfett, Taille) | Körperfett und Taille, wenn du magst | Body fat and waist, if you like | Nr. 19 | keins | `store-07-koerperwerte -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES -startTab progress -scrollTo body` (**`-scrollTo body` fehlt**; heute kennt `NewProgressView` nur `-scrollTo energy`) |
| 8 | Suche mit Vorschlägen und eigenen Lebensmitteln (ohne Foto) | Auch ohne Foto: suchen oder scannen | No photo? Search or scan instead | Nr. 12, 14 | `privat-s2-suche-s2-hell` (oder `privat-gp0152-suche-vorschlaege-s2-hell` mit `-shotSearchTab all`) | `store-08-suche -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES -shotEntryChoice YES -shotSearch YES -shotSearchTab all` |
| 9 | Plan nach dem Fragebogen: Tagesziel für kcal, Eiweiß, Kohlenhydrate, Fett mit Rechnung | Dein Tagesziel, mit der Rechnung dahinter | Your daily goal, with the maths behind it | Nr. 2, 6, 7 | `privat-gp0152-plan-s2-hell` | `store-09-plan -shotStage 1 -seedDemo YES -newSurface YES -surfaceStage2 YES` (Beispieldaten sind ein Aufbau-Plan; Halten-Fassung mit `-seedLose maintain` möglich, am Bild prüfen) |
| 10 (Tausch, dunkel) | Heute in dunkel, ersetzt wahlweise Bild 4 oder 8 | Auch bei Nacht gut lesbar | Easy on the eyes at night | keine Aussage im Text (nur Darstellung) | `privat-gp0121-heute-neu-dunkel` | zwischen `dark` und `light`: `store-10-heute-dunkel -shotStage 2 -seedDemo YES -newSurface YES -surfaceStage2 YES` |

Bewusst **nicht** als Store-Bild:
- Zustimmung vor dem ersten Foto (`privat-s2-beleg-1-zustimmung`) und Datenschutz: Der Datenschutz-Absatz (Nr. 26) bleibt
  im Text; als Bild-Überschrift würde „ohne Konto“ schnell zu einem pauschalen Satz, den Messlatte A17 verbietet. Wenn der
  Inhaber ein Datenschutz-Bild will: Überschrift „Kein Konto nötig“ / „No account needed“ (Nr. 4) auf Bild 4, ohne
  Aussage zum Speicherort.
- Training (`privat-gp0152-training-s2-hell`): Richtwert in kcal liegt nahe an „verbrannte Kalorien“ (E10); ohne Ja nicht.
- Wasser, Gesundheitswert je Mahlzeit, Nutri-Score, Serie, zahlenarme Ansicht: offen (F1, F7, E10) und nicht im Store-Text.
- Fragebogen mit Zielwahl (`1-fragebogen`, `privat-n02-fragebogen-ziel`): zeigt die Zielliste; ob Abnehmen darin steht,
  hängt an `LoseRules.released` (heute `false`, `Sources/GoalModes.swift:111`), und Abnehmen wird nicht beworben.
- Fehlerseiten, leere Zustände, größte Schrift, Bezahlseite, Abo-Zeile, alle `privat-schutz-…`, `24…`-Bilder.

## 2. Regeln für die Bilder

1. **Nichts von Cal AI** (E2): keine Bildschirmfotos, Logos, Farben-Vorlagen, Rahmen, Texte oder Überschriften von Cal AI
   oder anderen Apps, kein Vergleich, kein Name einer fremden App im Bild oder in der Überschrift.
2. **Eigene Beispielfotos nur gemeinfrei** (E16): Essensfotos im Bild nur aus `Resources/DemoPhotos/` mit Eintrag in
   `LIZENZEN.md` (heute `demo-oats.jpg`, `demo-chicken.jpg`, `demo-scan.jpg`, CC0/Public Domain). Neues Foto nur nach
   Eintrag dort (Lizenz, Urheber, Quelle) und Sichtprüfung: keine Marken, keine Gesichter.
3. **Keine echten Personen**: keine Gesichter, Hände mit Ringen/Tattoos, Fortschrittsfotos von Menschen, keine echten
   Namen, Geburtsdaten oder Gewichte von echten Menschen. Nur `-seedDemo`. Fortschrittsfotos (`5c-fortschrittsfotos`,
   `privat-s2-fotoseite-…`) nicht verwenden.
4. Keine privaten Fotos des Inhabers (E16), keine Bilder aus `qa/privat/` oder `qa/testfotos/` (verdeckte KI-Prüffotos).
5. Neutraler Ton (E3), kein Abnehmen (Entscheidung 4.12.; `STORE.md` „ausgeschlossen“), keine Gesundheits- oder
   Heilversprechen, keine Genauigkeits- oder Tempozahlen, keine Lebensmittel-Anzahl, keine Preise und Testtage im Bild.
6. Zahlen im Bild stammen aus den Beispieldaten und tragen dort, wo die App es tut, „ca.“ (F4). Überschriften nennen keine Zahl.
7. Arbeitsname: Die Bilder zeigen „GainPlate“, wo die App ihren Namen zeigt. Steht `{APPNAME}` fest, alle neu aufnehmen.

## 3. Voraussetzungen vor den echten Store-Bildern

**Im Code (ausgelieferte App-Store-Fassung, nicht TestFlight):**
- `NewSurface.released = true` (`Sources/NewSurface.swift:10`, heute `false`).
- Stufe 2 ab Werk an: `SurfaceStyle.stage2Default` (`Sources/Design/SurfaceStyle.swift:194`) folgt heute nur
  `NewSurface.testDefault` (TestFlight-Beleg `sandboxReceipt`). `released = true` allein schaltet Stufe 2 **nicht** ein;
  `stage2Default` muss zusätzlich `released` folgen. Sonst zeigen die Bilder eine Oberfläche, die Käufer nicht bekommen.
- Rückbau aus dem Masterplan erledigt, damit die Bilder ihn nicht zeigen: Tageswertung 1–10, verbrannte kcal aufs Tagesziel,
  Natrium auf den Kacheln (E10, E12), Training und Gewicht im Plus-Blatt (E13); neue Kachel-Gestaltung Heute (E12).
- Fehlende Startargumente für Bild 5 (`-shotCalendarZoom`) und Bild 7 (`-scrollTo body`), oder andere Wahl dieser Bilder.

**Offene Entscheidungen, die Bilder verändern:**
- **F9** (Preise, was gratis bleibt): bestimmt, ob Foto-Bilder ohne Hinweis „Premium“ stehen dürfen (Schätzen per Foto ist
  nur im Test und mit Premium, Nr. 3).
- **E5** (Testzeit 7 statt 14 Tage, Bezahlseite erst nach dem Einstieg): heute `trialDays: 14` (`Sources/Recipe.swift:42`);
  kein Bild nennt Testtage, aber Bild 9 (Plan) liegt direkt vor der Bezahlseite und muss nach dem Umbau neu aufgenommen werden.
- **F10** (Abnehmen einschalten): solange nicht ausdrücklich für Werbung freigegeben, bleibt kein Bild mit Abnehmen.
- **F1** (Gesundheitswert je Mahlzeit ausbauen): sitzt im Foto-Ergebnis (Bilder 1 und 3); erst nach der Antwort aufnehmen.
- **F13**: im Auftrag genannt, im Masterplan Nr. 1 nicht vorhanden (dort F1 bis F12). Inhalt klären, bevor er als
  Voraussetzung gilt.
- F4 („ca.“ bleibt oder weg) und F11 (Körperfett als Spanne) verändern Bild 1, 3 und 7.

**Eigener, nicht-privater Fotolauf:** Alle heutigen Stufe-2-Bilder sind `privat-` und liegen verschlüsselt in
`qa/privat/GainPlate*.enc` (`.github/workflows/screenshots.yml:206-240`). Für den Store braucht es eigene Zeilen ohne
`privat-` (Abschnitt 1) und einen eigenen Lauf, **erst nachdem** Stufe 2 veröffentlicht ist, denn nicht-private Bilder
landen offen in `docs/screenshots/`. Dort liegen sie verkleinert; für App Store Connect die volle Größe aus dem
Download „screenshots-…“ des Laufs nehmen. Neue `store-`-Namen müssen eindeutig sein (`Z2Gp0072ShotListTests`).

**Bildgröße:** Im Repo steht keine Angabe zu Apples Pflichtgrößen (gesucht mit `git grep -il "6.9\|6,9\|1320" -- docs`:
nur Preis- und Prüfstand-Treffer). **Von Apple prüfen**: welche iPhone-Displaygröße Pflicht ist und welche Pixelmaße.
Der Fotolauf nimmt den ersten verfügbaren iPhone-Simulator (`scripts/pick_simulator.sh`), nicht ein bestimmtes Modell;
für den Store-Lauf muss das Gerät fest auf die von Apple verlangte Größe gestellt werden.

## 4. Offene Punkte

1. Ja des Inhabers zu Auswahl, Reihenfolge und Überschriften (DE und EN); ob Bild 10 (dunkel) eines ersetzt.
2. Rahmen und Hintergrund der Bilder (eigene Farbe, eigene Schrift, Überschrift über oder auf dem Bild) sind nicht entworfen.
3. Ein Satz für alle Ziele (Vorschlag) oder eigene Sätze für Halten und Körperumbau (`25a-…`, `27a-…` sind Stufe 1;
   Stufe-2-Fassungen mit `-seedLose maintain|recomp` fehlen).
4. Startargumente für Bild 5 und 7 bauen oder Bilder tauschen (Ersatz: `privat-s2-strichcode-s2-hell` als Strichcode-Bild).
5. Am Bild nachsehen, nach dem ersten nicht-privaten Lauf: Bild 2 zeigt die Reihe unter dem Auslöser und ein Foto aus
   `LIZENZEN.md` in der Vorschau; Bild 6 zeigt die Soll-/Ist-Kurve statt „wartet“; kein Natrium, keine Tageswertung.
6. Apple-Pflichtgrößen und Gerät für den Store-Lauf (Abschnitt 3, von Apple prüfen).
7. F13 klären (siehe Abschnitt 3).
8. `STORE.md` „Bildschirmfotos“ nach dem Ja durch diesen Plan ersetzen; die Liste „erlaubt/ausgeschlossen“ dort ist
   Prüfgrundlage vor dem Einreichen.
