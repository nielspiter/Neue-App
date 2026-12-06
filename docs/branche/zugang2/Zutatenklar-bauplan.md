# Zutatenklar: Bauplan jetzt / später / nie (Paket ZK-0003)

- Datum: 6.12.2026
- Erstellt von: Zugang 2, Modell Opus 5.5
- Quellen-Stände: Leitbild und Inventar `docs/branche/zugang2/Zutatenklar-leitbild-inventar.md` (Zweig
  `claude/zugang2-zutatenklar-leitbild` @ `c4aba442`, PR 9); neue SOLL-Fassung `Apps/Zutatenklar/SOLL.md` (Zweig
  `claude/zugang2-zk-0002` @ `f3dc3861`, PR 24, ganz gelesen, 390 Zeilen); Format-Vorbild
  `docs/branche/zugang2/Wiederwert-bauplan.md` (`claude/zugang2-wiederwert-a5` @ `3c1afc30`); Code und Texte
  `Apps/Zutatenklar/` und `Packages/PhotoCore` (`claude/project-thread-hebc7k` @ `6847b757`).
- **Kein Bau vor dem 9.12.:** Zutatenklar ist bis etwa 9.12. pausiert (`koordination/aufgaben/offen/ZK-0001-teilwort-treffer.md`).
  Dieser Plan ist die Vorlage für danach. Nur Dokument, am Code ist nichts geändert.
- **Grenze:** Das Leitbild ist zum großen Teil nur aus Vorarbeit (28.11.) und Suchzusammenfassungen (5.12.) belegt; kein
  Store-Bild wurde gesehen (Inventar, „Wichtige Einschränkung“). Pakete, die sich auf das Leitbild stützen, nennen die
  Leitbild-Nummer; wo sie nur belegt ist als Menüname, steht das dabei.

## 1 Kurzfassung

Anders als bei Wiederwert liegt der Abstand zum Leitbild **nicht** im Aufbau eines Bildschirms, sondern an vier
kleinen, prüfbaren Stellen der SOLL-Fassung: ein Scan-Weg ohne Verdecken (P8), der Satz „nach deinen Einstellungen“ (P9),
ein ehrliches Ladebild (P10) und eine stimmige Bezahlseite (P11). Dazu kommt der Lexikon-Befund (P12, F11), der schon
als Paket **ZK-0001** vergeben ist und hier nur als Abhängigkeit vorkommt. Fast alles andere ist laut SOLL Abschnitt 11
„behalten“ (Lexikon-Detail, Regal, eigene Regeln, Herstellerfrage, Text berichtigen).

**Offene Leitbild-Frage (Niels):** TagHalal (Halal-Kern, SOLL Abschnitt 11) oder CodeCheck (falls „Allergene und
Zusatzstoffe“ der Hauptzweck sein sollen, SOLL Abschnitt 13 Nr. 3). Die Pakete ZK-1 bis ZK-6 sind so geschnitten, dass
sie **für beide** passen: Schalter, Scan-Weg, Einstellungs-Satz, Ladebild/Bezahlseite-Befund, Textprüfung und Vorzeigen
hängen nicht davon ab, welche App Vorbild ist. Nur ZK-8 (Sprachen) und ZK-9 (Markierung im Foto) stützen sich allein auf
TagHalal; bei CodeCheck wären sie neu zu bewerten. Allergene sind **kein** Paket: sie gehören laut Inventar zur
Schwester-App Spurenfrei; eine Aufnahme wäre eine Entscheidung von Niels und bräuchte einen eigenen Plan (Apple 4.3:
sichtbar anders als Spurenfrei, SOLL A20).

Regeln für alle Pakete: neue Oberfläche nur hinter Schalter `-newSurface` (ab Werk aus, wie GainPlate
`Apps/GainPlate/Sources/NewSurface.swift`); Kern unverändert, Kern-Wünsche nur markieren (Abschnitt 5); Profil verlässt
nie das iPhone (SOLL Abschnitt 8); keine Gesundheits-, Giftigkeits- oder Nährwert-Aussagen (SOLL F8); Texte DE + EN
(`scripts/check_strings.py`); keine Bilder der nahen Fassung in `screenshots.txt` (öffentliches Repo).

Reihenfolge „jetzt“ (je 30–120 Min, jedes einzeln prüfbar; „ZK-N“ = Vorschlag N, Datei
`koordination/aufgaben/offen/VORSCHLAG-Z2-ZK-<N>-….md`):

1. **ZK-1 Schalter und Gestaltungswerte (60–90 Min).** `Sources/NewSurface.swift` und `Sources/Design/SurfaceStyle.swift`
   nach GainPlate-Vorbild, ab Werk aus. Test `NewSurfaceTests`.
2. **ZK-2 Ein Scan-Weg, nichts verdeckt (P8, 60–90 Min).** Hinter dem Schalter Menüleiste mit Kamera-Knopf in der Mitte
   statt schwebendem Knopf. Heute steht in `Sources/Views/RootView.swift` `hidesScanButtonOn: ["check", "shelf"]`, der
   Knopf schwebt also in Lexikon und Profil; das Rezept setzt `shell: .classic` (`Sources/Recipe.swift`), der Kern kennt
   schon `.dock` („großer Kamera-Knopf in der Mitte“, `Packages/PhotoCore/Sources/PhotoCore/Design/Theme.swift`).
3. **ZK-3 Satz „nach deinen Einstellungen“ (P9, 60–90 Min).** Eine Zeile oben im Ergebnis, sobald Strenge „streng“, eine
   eigene Wahl bei strittigen Punkten (`Topic`/`TopicChoice` in `Sources/Models.swift`) oder eine eigene Wahl je Zutat
   (`check.overrides`, `OverrideSheet`) das Ergebnis beeinflusst. Heute steht das nur je Zutat im Grund
   (`topic.applied.*`, `Sources/Rules.swift` Zeile 160) und im Lexikon (`lex.rules.footer`).
4. **ZK-4 Ladebild und Bezahlseite am Foto prüfen (P10, P11, 45–60 Min).** Nur Befund, keine Änderung an Preisen oder
   Modell. Abgleich Fotos gegen Rezept (`trialDays: 7`, `freeScans = 10`, Texte `paywall.*`, `plan.price.*`,
   `scan.step.1` bis `.4`). Was geändert werden soll, geht als Frage an Niels (Abschnitt 4).
5. **ZK-5 Textprüfung „nie ähnlich“ als Test (F7, F8, 30–45 Min).** `testNoReligiousRulingInTexts`
   (`Tests/ZutatenklarTests.swift`, Zeile 280) prüft heute „ist halal“, „ist koscher“, „haram“, „verboten“ u. a., aber
   nicht „Mushbooh“ und keine Gesundheits-/Nährwert-Wörter. Ergänzen.
6. **ZK-6 Prüfen und vorzeigen (60–90 Min).** CI grün, privater Fotolauf mit `-newSurface YES`, Liste „Das bitte ansehen“
   für Niels, P8 bis P11 im SOLL mit Bildbeleg nachtragen (nur Stand-Spalte).

Summe „jetzt“ etwa 5,5–8 Stunden. ZK-1 zuerst; ZK-2 und ZK-3 danach (verschiedene Dateien, parallel möglich);
ZK-4 und ZK-5 unabhängig, schon vor ZK-1 machbar; ZK-6 zuletzt.

### Pakete im Überblick

Ausführlich je Paket (Ziel, Abnahme, Eingaben) in `koordination/aufgaben/offen/VORSCHLAG-Z2-ZK-<N>-….md`.

| Paket | Stufe | Ziel | Prüfbare Abnahme | Dateien | Klasse | Abhängigkeiten |
|---|---|---|---|---|---|---|
| ZK-1 | jetzt | Schalter `-newSurface` und Gestaltungswerte an einer Stelle | Test `NewSurfaceTests`; ohne Schalter unverändert; Kern unverändert; CI grün | `Sources/NewSurface.swift`, `Sources/Design/SurfaceStyle.swift`, `Recipe.swift` | S | Pause bis ca. 9.12. |
| ZK-2 | jetzt | Kamera-Knopf in der Menüleiste, nichts verdeckt (P8) | Test Schalter → `.dock`; private Fotos aller Reiter hell/dunkel/große Schrift; ≤ 2 Tipper bis zur Kamera | `Sources/Views/RootView.swift`, `Recipe.swift` | S | ZK-1 |
| ZK-3 | jetzt | Satz „nach deinen Einstellungen“ oben im Ergebnis (P9) | Tests der reinen Funktion (üblich = keine Zeile; streng / eigene Wahl = Zeile); DE + EN; `DataSheetTests` grün | `Sources/Views/ResultViews.swift`, ggf. `Rules.swift`, `Models.swift`, `Localizable.strings` | S | ZK-1; ZK-0001 (gleiche Datei `Rules.swift`) |
| ZK-4 | jetzt | Befund Ladebild und Bezahlseite (P10, P11), keine Änderung | Fotos plus Tabelle Soll/Ist (7 Tage, 10 gratis, Kündigen, Ladeschritte); Abweichungen als Fragen an Niels | nur lesen: `Recipe.swift`, `PlanView.swift`, Texte | S | keine |
| ZK-5 | jetzt | Test gegen Leitbild-Stufenwörter und Gesundheits-/Nährwert-Urteile (F7, F8) | erweiterter `testNoReligiousRulingInTexts` grün oder Fund gemeldet | `Tests/ZutatenklarTests.swift` | R | keine |
| ZK-6 | jetzt | Prüfen und vorzeigen | CI grün; privater Fotolauf; Liste „Das bitte ansehen“; SOLL-Stand P8–P11 mit Bildbeleg | `Apps/Zutatenklar/SOLL.md` (nur Stand-Spalte) | S | ZK-1 bis ZK-5; PR 24 |
| ZK-7 | später | Lexikon ausbauen, gegengelesen | neue Einträge mit Quelle und Stand; Tests für ≥ 10 neue Einträge; bestehende Tests grün | `tools/make_lexicon.py`, `Resources/Lexicon.json` | M | ZK-0001; Niels' Ja (Frage 5) |
| ZK-8 | später | Türkisch und Indonesisch | alle Schlüssel vorhanden; Textprüfung ZK-5 auch dafür; Gegenlesen vermerkt | `Resources/tr.lproj`, `id.lproj`, `tools/make_strings.py`, `project.yml` | M | ZK-5; Niels (Frage 7); Arabisch: Kern-Wunsch |
| ZK-9 | später | Funde im Foto markieren, erst Machbarkeit | Bericht mit 5 Testfotos; Schritt 2 nur nach Ja | `proxy/src/recipes/`, `Models.swift` | X | ZK-6; Niels' Ja; Kern-Wunsch |

„Später“ (erst nach Bedingung): **ZK-7** Lexikon ausbauen (nach ZK-0001 und fachkundigem Gegenlesen, Niels' Ja),
**ZK-8** weitere Sprachen Türkisch und Indonesisch (Arabisch erst mit Kern-Wunsch Rechts-nach-links), **ZK-9**
Markierung der Funde im Foto (nur wenn die KI Positionen liefern kann; heute nicht belegt).

„Nie“: keine Pakete, nur die Liste in Abschnitt 2 (Strichcode, Produktdatenbank, Toxizität, Nährwert-Noten, Konto,
Werbung, Urteil „halal/haram“).

## 2 Tabelle je Bildschirm des Leitbilds

Aufwand: S bis 45 Min, M bis 2 Std, L mehr als ein Paket. Nummern = Inventar Anhang A / SOLL Abschnitt 11.

| Nr. | Leitbild TagHalal zeigt (Belegstufe) | Zutatenklar heute (Beleg) | Lücke | Aufw. | Vorschlag, Paket |
|---|---|---|---|---|---|
| 1 | Menü unten, großer Scan-Knopf Mitte (belegt) | vier Reiter, schwebender Knopf, auf Prüfen und Regal ausgeblendet (`RootView.swift`) | Knopf schwebt über Lexikon und Profil; Gegenprüfung 29.11. sah ihn über der Lexikon-Liste (SOLL P8) | M | **jetzt** ZK-2 |
| 2 | Einwilligung (Menüname) | Zustimmung mit Namen des KI-Dienstes (`consentNote` in `Recipe.swift`; SOLL A21) | keine | – | **behalten** |
| 3 | Einführung (nicht belegt) | Begrüßung mit Beispiel, Fragebogen = Prüfprofil (`Recipe.questions`) | keine | – | **behalten** |
| 4 | Rechtsschule (belegt als Funktion) | Strenge plus eigene Wahl bei strittigen Punkten (`ProfileScreen.swift`, `Models.swift` `Topic`) | keine; Schul-Namen bewusst nicht | – | **behalten**, **nie** Schul-Namen |
| 5 | Barcode-Kamera (belegt) | nicht vorhanden | gewollt | – | **nie** (SOLL F10) |
| 6 | Zutaten-Kamera, Funde im Bild eingekreist (belegt) | bis 3 Fotos (`extraShots` in `Recipe.swift`), Funde im gelesenen Text markiert (SOLL P2) | Markierung im Foto | L | **später** ZK-9 |
| 7 | Ladebild (nicht belegt) | Kern `ScanFlowView` mit vier Schritten `scan.step.1–4` | am Foto nicht geprüft (SOLL P10) | S | **jetzt** ZK-4 (Befund) |
| 8 | Urteilskasten, Liste der Funde (belegt) | `DietVerdictCard` je Profil, `IngredientCard` mit „Weil …“ (`ResultViews.swift`) | keine | – | **behalten**; Wortwahl **nie** ähnlich, Test ZK-5 |
| 9 | Banner „beeinflusst durch deine Einstellungen“, Nährwert-Noten (belegt) | Einfluss nur je Zutat im Grund (`topic.applied.*`) | Satz oben im Ergebnis fehlt (SOLL P9) | M | **jetzt** ZK-3; Nährwert-Noten **nie** |
| 10 | Zusatzstoff-Detail (Menüname) | `LexiconDetailView`, `CheckDetailView` mit Stand und Quelle | keine | – | **behalten** |
| 11 | Toxizitätsstufe (Menüname) | nicht vorhanden | gewollt | – | **nie** (SOLL F8), Test ZK-5 |
| 12 | Verlauf (belegt) | Regal mit Suche, Merken, Einkaufsliste (`ShelfView.swift`) | keine | – | **behalten** |
| 13 | eigene Regeln je Zusatzstoff, für alle Scans (belegt) | Wahl je strittigem Thema im Profil, gilt für alle; Wahl je Zutat am Ergebnis (`OverrideSheet`) | keine | – | **behalten** |
| 14 | Lexikon „über 500“ (belegt) | 96 Einträge (SOLL P3, `Resources/Lexicon.json`); Teilwort-Befund (SOLL P12) | Umfang; Befund | L | Befund: **ZK-0001** (vergeben); Umfang **später** ZK-7 |
| 15 | E-Nummern-Suche (belegt) | Schnellsuche auf dem Start (`HomeView`, `onLookup` in `RootView.swift`) | keine | – | **behalten** |
| 16 | Produkt melden (nur Vorarbeit) | `ReportSheet`, `AskMakerSheet` | Datenbank-Meldung gewollt nicht | – | **behalten**; Datenbank **nie** |
| 17 | Zertifizierte Produkte (Menüname) | Siegel „gesehen, nicht geprüft“ (`SealRow`) | bräuchte Produktdatenbank | L | **nie** ohne Niels' ausdrücklichen Wunsch (SOLL: „später, nur wenn Niels will“, bis dahin F10); als Frage geführt |
| 18 | Bezahlseite (Menüname; Preise belegt) | Bezahlseite `.timeline`, Jahr/Monat, 7 Tage gratis, 10 Gratis-Prüfungen (`Recipe.swift`) | Bildbeleg für 7 Tage und Kündigen fehlt (SOLL P11) | S | **jetzt** ZK-4 nur Befund; Preise und Modell **Frage an Niels** |
| 19 | Scan-Grenze mit Werbung (Menüname, widersprüchlich) | keine Werbung, feste 10 Gratis-Prüfungen | tägliche Gratis-Prüfungen bräuchten den Kern (`APP.md`, Wünsche an den Kern) | – | Werbung **nie**; Gratis-Modell **Frage an Niels** + Kern-Wunsch |
| 20 | 15 Sprachen (belegt) | DE + EN | weitere Sprachen | L | **später** ZK-8 |
| 21 | Konto (nicht belegt) | kein Konto | gewollt | – | **nie** (Nutzerdaten nur lokal) |

**Falls CodeCheck Leitbild wird:** Nr. 1, 7, 9, 18 bleiben gültig (die Pakete ZK-2 bis ZK-4 begründen sich aus der
SOLL-Pflicht P8 bis P11, nicht nur aus TagHalal). Nr. 5 (Barcode) bliebe **nie**, weil der Vorsprung V3 „kein Strichcode
nötig“ ist (SOLL Abschnitt 6). Für Allergen-Profil, Nährwert-Ampel und Punkteskala von CodeCheck/Yuka gilt **nie**
bzw. Entscheidung Niels (SOLL F8, Abschnitt 12).

## 3 Behalten: was Zutatenklar hat und das Leitbild nicht belegt

| Ablauf | Ansicht heute | Grund |
|---|---|---|
| Fertige Herstellerfrage mit Erinnerung nach 7 Tagen, Antwort eintragen | `AskMakerSheet`, `MakerQuestion` (`Rules.swift`) | Vorsprung V1 |
| Einstufung aus der Tabelle auf dem Gerät, KI liest nur; Tabelle mit Stand und Ablauf | `Lexicon.swift`, `result.source`, `note.expired` | Vorsprung V2 |
| „Nicht in der Tabelle, von der KI vermutet“ getrennt gezeigt | Texte `basis.ai`, `why.ai` | SOLL A13; deckt den zweiten Teil von P12 schon ab |
| Text berichtigen und sofort neu abgleichen | `EditTextSheet` | SOLL P2 |
| Nachfragen zu einer Zutat ohne Foto und Profil | `AskIngredientSheet`, Rezept `halal-frage` | eigener Nutzen |
| Einkaufsliste, Teilen-Karte mit Stand | `ShoppingListView`, `ShareCard` | Apple-Regel 4.3 |
| Zustand „nicht vollständig gelesen“ überall | `CheckStatus` (`Rules.swift`), Test `testPartialListIsNeverFits` | Sperrfehler 1 |

## 4 Fragen an den Inhaber (Niels), nicht entschieden

1. **Leitbild:** TagHalal oder CodeCheck? (SOLL Abschnitt 11 und 13 Nr. 3.) Die Pakete „jetzt“ passen für beide.
2. **Allergene:** Sollen sie überhaupt in Zutatenklar kommen, obwohl sie zu Spurenfrei gehören? Ohne Ja kein Paket.
3. **Bezahlseite (nur Frage):** Bleiben Jahr 19,99 € mit 7 Tagen gratis und Monat 2,99 € (`Recipe.swift`,
   Beispielpreise)? Einmalkauf neben dem Abo? Familienfreigabe? (SOLL Abschnitt 2 und 13 Nr. 8.)
4. **Gratis-Teil (nur Frage):** feste 10 Prüfungen oder tägliche Gratis-Prüfungen (bräuchte den Kern)? (SOLL V4, 13 Nr. 5.)
5. **Lexikon:** fachkundiges Gegenlesen (halal, koscher) bezahlen? Davon hängt ZK-7 ab. (SOLL Abschnitt 8.)
6. **Zertifizierte Produkte** (Leitbild Nr. 17): wirklich nie, oder später mit geprüfter Datenbank?
7. **Sprachen:** Welche zuerst (Türkisch, Indonesisch; Arabisch nur mit Kern-Umbau)?

## 5 Kern-Wünsche an Zugang 1 (markiert, keiner blockiert ZK-1 bis ZK-6)

- Tägliche Gratis-Prüfungen statt fester Zahl (`APP.md`, Wünsche an den Kern) — nur falls Frage 4 so entschieden wird.
- Schreibrichtung rechts nach links für Arabisch (`APP.md`) — nur für ZK-8 Arabisch.
- Für ZK-9: Positionsangaben der gelesenen Wörter aus der Auswertung und Anzeige über dem Foto (heute nicht belegt,
  ob KI-Anbieter und Proxy-Schema `proxy/src/recipes/` das liefern).
- Kein Kern-Wunsch für ZK-2: `.dock` gibt es im Kern schon; für ZK-3: alles im App-Ordner.

## 6 Offene Punkte

1. **Pause:** Baubeginn nicht vor dem 9.12.; ZK-0001 (Teilwort-Treffer) läuft zuerst.
2. **PR 24 (SOLL-Fassung):** noch nicht zusammengeführt; die Pakete zitieren P8 bis P12 aus dieser Fassung.
3. **Verdeckter Freigabe-Satz und Nachfragen mit echter KI** (SOLL 13 Nr. 2) brauchen Guthaben und Niels' Ja; nicht
   Teil dieses Plans.
4. **Gerätetest:** Tipper bis zum Ergebnis sind weder bei uns noch beim Leitbild gemessen (SOLL Abschnitt 13); ZK-6
   ersetzt das nicht.

---

Zusammenfassung:
Zutatenklar braucht keinen Umbau nach dem Leitbild, sondern vier kleine Nacharbeiten aus dem SOLL (Scan-Weg, Einstellungs-Satz, Ladebild, Bezahlseite).
Sechs Pakete „jetzt“ (ZK-1 bis ZK-6, etwa 5,5–8 Stunden) hinter Schalter `-newSurface`, Kern unverändert; drei „später“ (ZK-7 bis ZK-9).
Nie: Strichcode, Produktdatenbank, Toxizität, Nährwert-Noten, Konto, Werbung, Urteil „halal/haram“.
Lexikon-Befund ist ZK-0001 (nicht gedoppelt); Leitbild-Wahl, Allergene, Preise und Gratis-Teil sind Fragen an Niels.
