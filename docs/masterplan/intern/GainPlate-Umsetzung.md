# GainPlate: interner Umsetzungsplan (nur für Claude, nicht für Niels)

Gilt für: **GainPlate · Masterplan Nr. 1 · 8.12.2026 00:55** (`docs/masterplan/GainPlate-Masterplan.html`).
Bei jeder neuen Masterplan-Nummer wird diese Datei im selben Zug angepasst; die Nummer oben muss immer der neuesten entsprechen.
Mit Niels wird nie über diese Datei gesprochen, nur über Masterplan und Fragebogen.
Bauzweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`, Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`.

## Reihenfolge
1. **Rückbau (widerspricht E10, E12, E13)** – zuerst, je ein kleines Paket:
   - GP-0177 Tageswertung 1–10 weg (E10): `NewDayScore` (GP-0118) aus der Tagesübersicht entfernen, Texte und Tests mit; Hilfe/FAQ-Verweise prüfen.
   - GP-0178 Verbrannte Kalorien nicht aufs Tagesziel (E10): Option aus GP-0116 (`Z2Activity`, Frage „Verbrannte Kalorien zum Tagesziel?“, D47) entfernen bzw. fest aus; Anzeige „Verbrannt“ getrennt darf bleiben.
   - GP-0179 Natrium von den Kacheln (E12): Seite 2 der Wisch-Karten ohne Natrium (`Z2MicroRings`), Werte im Eintrag-Detail bleiben.
   - GP-0180 Plus-Blatt nur Mahlzeiten (E13): `Z2PlusSheet` Kacheln Foto, Strichcode, Suchen, Gemerkte; Training und Gewicht an anderen Ort (Vorschlag: Fortschritt › Gewicht-Karte „Eintragen“, Training als Zeile auf Heute/Fortschritt „Bewegung“), Zielgewicht unter Ziele.
   - Gesundheitswert je Mahlzeit (DA-Z2-0016 + Hilfe-Artikel GP-0156): **erst nach F1**, Rückbau-PR vorbereiten, aber zurückhalten (Eintrag in STATUS „Zurückhalten“).
2. **Neubau nach E11, E12, E14, E15**:
   - Kalender Woche ↔ Monat ↔ Jahr auf Heute, zoombar (E11); baut auf `Z2WeekRings`, `Z2MonthDots`.
   - Kacheln neu: Varianten als Artefakt für Block 1 (E12, F7), danach Bau der gewählten Variante.
   - Fortschritt Soll/Ist mit schraffiertem Abstand und Zukunft, Phasen (E14); Körperfett freiwillig (F11), baut auf GP-0171/GP-0176.
   - Wochen-Anpassung schlank mit Zähler bis zum ersten Abgleich (E15); Art nach F2.
3. **Einstieg und Bezahlen (E3–E6)**: Einstieg kürzen, Ziel zuerst, neutraler Ton, Probe-Foto raus, Testzeit 7 Tage; Bezahlseite ist Kern → nur über Kern-Strang, Preise nach F9 (nicht vor 12.12.).
4. **Foto und Genauigkeit (E7, E8)**: KI-Rückfragen auf das Nötigste (Proxy-Rezept), öffentlicher Foto-Satz für den Prüflauf (Lizenz prüfen), F5 Öl-Knopf.
5. **Lebensmittel (E9)**: BLS-Einspielung (D20) mit Niels' Ja.

## Zuordnung bisheriger Pakete
| Paket | Stand zum Masterplan |
|---|---|
| GP-0156 Hilfe-Artikel Gesundheitswert (PR 306, eingemischt) | widerspricht vermutlich (F1); Rückbau nach Antwort |
| GP-0168 Kaskade (Liste) | passt |
| GP-0169 iCloud-Bericht | passt zu F8 |
| GP-0171 Körperwerte, GP-0176 Taille ÷ Größe | passt zu E14/F11 |
| GP-0172 Erfassungsstand vergangener Tage | passt (kein Fasten als Kategorie: Wort „Fastentag“ taucht nicht auf, nur „nichts gegessen“) |
| GP-0173 Weitere Auswertungen | passt |
| GP-0174 Zahlenarme Ansicht | passt (Schutz) |
| GP-0175 Serie abschaltbar | passt |
| GP-0115 / PR 222 Abnehmen | E3 + F10, zurückgehalten |
| GP-0170 Preismodell | F9, nicht vor 12.12.; dabei E5 umsetzen: Testzeit heute 14 Tage (`Recipe.swift:42` `trialDays: 14`, `Config/Store.storekit` `P2W`, Tests `CareStateTests:194`, `PremiumGateTests:109`) → 7 Tage, auch in App Store Connect |
| E6 Probe-Foto | nichts zu tun: es gibt keinen Probe-Foto-Ablauf im Code (geprüft 8.12.) |
| GP-0177–0182 | Rückbau E10/E12/E13 und Neubau E11/E14 (Kalender, Soll/Ist), gebaut 8.12., in CI-Reihenfolge |

## Vorbereitung der Blöcke
- Block 1 (9.–13.12.): Fragebogen Durchlauf 1 mit F1–F12 (fertig: `docs/masterplan/fragebogen/GainPlate-Durchlauf-01.html`, Artefakt https://claude.ai/artifact/4kK17HVWn9vEr9CagcZR5m, Antworten in Sammlung `antworten`), Kachel-Varianten (E12, fertig: `docs/masterplan/fragebogen/GainPlate-Heute-Varianten.html`, Artefakt https://claude.ai/artifact/DLu5sL4BGxTZSMDay2ScLv, im Fragebogen als F7 A/B/C), Vorschlag Wochen-Anpassung (F2), Preis-Vorschlag (F9), Hinweis Guthaben KI-Prüflauf.
- Block 2 (19.–23.12.): Test-Fassung (TestFlight), Modellvergleich für F3.
- Block 4 (15.–20.1.): Ergebnis KI-Prüflauf auf einer Seite.

## Ablauf Fragebogen → neuer Masterplan
Wie Wiederwert: Antworten lesen, beantwortete Fragen als neue E-Nummern, Nummer +1 mit Zeitstempel, Verlauf-Kopie, Artefakt am selben Link, diese Datei anpassen, Niels Nummer und Änderung in einem Satz nennen.

## Prüfung 8.12.2026 (Konto 1 Dauerlauf GainPlate): was ohne Antwort von Niels noch geht
- E3 „Ziel gleich am Anfang“: erfüllt. Im Fragebogen der neuen Oberfläche (`NewQuestionnaire.questions`) steht `goal` direkt nach `welcome`. Der neutrale Titel kam mit GP-0184.
- E4 „etwas kürzer als Cal AI“: nicht gebaut. Für einen Vergleich fehlt eine belegte Fragenzahl von Cal AI; eine erfundene Zahl wäre gegen die Regel. Mit dem Marktbericht nachholen.
- E10 „keine Vitaminlisten“: nicht zurückgebaut. Der Rückbau in Abschnitt 3 nennt es nicht, und der Umfang ist offen. Vitamine stehen in der Nährstoff-Übersicht (`NutrientOverviewView`, Tagebuch und Fortschritt › Nährstoffe), im Lebensmittel-Detail (`FoodLookupSection`) und mit einer Zeile (Vitamin D) in den Mikronährstoffen auf „Plan fertig“ (`Z2PlanMicros`). **Vorschlag neue Frage F13** für den nächsten Fragebogen: „Vitamine: ganz raus oder nur keine langen Listen auf Heute und Fortschritt (Detail eines Lebensmittels bleibt)?“ Vorschlag: nur Listen raus, Detail bleibt.
- EN-Texte: 5055 Schlüssel je Sprache. Keine deutschen Wörter in EN; 64 gleiche Werte sind Eigennamen oder Einheiten (Vitamin A, Apple Health, kcal).
- `STORE.md`: kein Rückbau-Thema erwähnt (Tageswertung, verbrannt, Natrium, Plus). Offen bleiben dort nur Testzeit (14 statt 7 Tage, zusammen mit GP-0170/F9) und Abnehmen (F10).
- Bedienungshilfen: Die neuen Karten aus GP-0171 bis GP-0183 haben VoiceOver-Beschriftungen.

## Vorgebaute Antworten je Frage (Auftrag Koordinator 8.12.2026 03:03 UTC)
Nach Niels' Antwort nur den passenden Zweig einmischen; die anderen Zweige schließen. PR-Titel „[ZURÜCKHALTEN F<n>-<Option>] …“, nicht zum Einmischen gemeldet.

| Frage | Antwort | Zweig | PR | Stand |
|---|---|---|---|---|
| F1 Gesundheitswert | ja, ausbauen | `claude/gp-0185-gesundheitswert-aus` | 365 grün | zurückhalten |
| F1 | nein, behalten | – (nichts zu tun) | – | – |
| F7 Kacheln | Grundlage (ab Werk aus) | `claude/gp-0189-kachel-varianten` | 345 | zusammengeführt 8.12. |
| F7 | Variante A | `claude/gp-0189-f7-a` | 357 | grün, zurückhalten |
| F7 | Variante B | `claude/gp-0189-f7-b` | 359 | grün, zurückhalten |
| F7 | Variante C | `claude/gp-0189-f7-c` | 361 | grün, zurückhalten |
| F11 Körperfett/Taille | ja | `claude/gp-0176-taille-groesse` | 367 grün | zurückhalten |
| F10 Abnehmen | ja | PR 222 (GP-0115, nicht von mir) | 222 | wartet |
| E5 Testzeit (zu F9/GP-0170) | 7 Tage | `claude/gp-0170-testzeit-7` | 390 grün | gebaut; nicht vor 12.12.; App Store Connect: Einführungsangebot 1 Woche |
| F9 Preis | ja: 29,99 €/Jahr, 8,99 €/Monat | `claude/gp-0170-f9-preis-2999-899` | 403 grün, zurückhalten | gebaut; nicht vor 12.12.; Preise in App Store Connect |
| F9 | anderer Preis | – | – | Zahl von Niels nötig, dann eine Zeile wie oben |
| F9 Gratis-Umfang | „Vorschlag folgt in Block 1“ | – | – | erst nach dem Vorschlag; heute gratis: Tagebuch, Hand, Suche, Strichcode, Gewicht, Verlauf (STORE.md) |
| F13 Vitamine | nur Listen weg, Detail bleibt | `claude/gp-0193-f13-listen-weg` | 363 grün, zurückhalten | gebaut (Liste „Mikronährstoffe“ auf Plan fertig aus) |
| F13 | ganz weg (auch Lebensmittel-Detail, Stufe 2) | `claude/gp-0193-f13-ganz-weg` | 364 grün, zurückhalten | gebaut, baut auf „Listen weg“ auf |
| F13 | bleibt | – | – | nichts zu tun |
| F2 Wochen-Anpassung | heute (28 Tage, +250/−200) | – | – | nichts zu tun |
| F2 | laufend wie MacroFactor / beide nebeneinander | – | – | nicht vorgebaut: neue Rechenregel, ohne belegte Formel würden Zahlen erfunden; nach Antwort als eigenes Paket mit Quelle |
| F3 Gratis-Phase KI | ja/nein | – | – | Kern/Bezahlseite/Proxy, nicht im App-Zweig; Koordinator bzw. Kern-Strang |
| F4 „ca.“ | bleibt | – | – | nichts zu tun |
| F4 | höchstens einmal je Seite / weg | – | – | nicht vorgebaut: die Anzeige hängt an `Estimate.swift`/`ApproxDisplay` (Kern-nah, gesperrt) und an Messlatte 38a; nach Antwort mit dem Kern-Strang |
| F4 | bleibt, höchstens einmal je Seite (Vorschlag) | `claude/gp-0197-f4-ohne-spanne` | 392 grün, zurückhalten | gebaut: Spanne „Meist zwischen … kcal“ unter der ca.-Zahl entfällt (Stufe 2, Messlatte 38a/A12) |
| F5 Öl | freiwilliger Knopf / ganz ohne Frage | – | – | nicht vorgebaut: die Rückfrage kommt aus dem Proxy-Rezept (`proxy/`), außerhalb `Apps/GainPlate`; Knopf bräuchte eine Öl-Menge mit Quelle |
| F6 Abo verwalten | ja | – | – | schon da (`NewProfileView` `manageSubscriptionsSheet`) |
| F8 nur iPhone + Datei | ja | – | – | Stand heute, Prüftest GP-0169 |
| F8 | iCloud später | – | – | großes Paket, nach Antwort |
| F12 Block 2 nur ansehen | ja/nein | – | – | kein Code |
| F14 Apple-Test = Gratis | ja | – | – | nichts zu tun (`freeScans: 0`) |
| F14 | nein (Gratis-Foto ohne Test) | – | – | nicht vorgebaut: Anzahl der Gratis-Fotos fehlt (keine Zahl erfinden); berührt `PremiumGate` und Bezahlseiten-Ablauf |

## Selbstbewertung Messlatte 8.12.2026 (vorläufig, `GainPlate-Messlatte-2026-12-08.md`)
- Vorläufig 46,9: Teil A 18,1, Teil B 10,0, Soll 18,8. Das Soll ist veraltet, für den neuen Stand gibt es keine Belegfotos, darum zählt fast alles nur als „teilweise“. Mit aktuellen Fotos käme Teil A auf 28,6 und Teil B auf 17,5. Der größte Hebel ist ein Fotolauf der Stufe 2.
- Vorschlag **F14** (A1, Sperrpunkt): „Zählt der kostenlose Apple-Test als Gratis-Auswertung, oder braucht es ein Gratis-Foto ohne Test?“ Heute gilt `freeScans: 0`, ein Foto-Ergebnis gibt es nur im Test oder mit Abo.
- Allein in der App lösbar, gebaut: GP-0190 (Zustimmung zurücknehmen).
- Allein in der App lösbar, in Arbeit: GP-0191 (Frage „Verbrannte Kalorien zum Tagesziel?“ ausblenden, E10).
- Allein in der App lösbar, offen: „Plan ›“-Wege in Texten der Stufe 2, Fragebogen-Seiten ohne Wirkung (A18).
- Spanne „Meist zwischen“ im Ergebnis: hängt an F4.
- `docs/VARIANTEN.md`, Zeile GainPlate, ist veraltet: Meldung an den Strang „Apps zum Branchenführer optimieren“.

## Durchgang Barrierefreiheit 8.12.2026 (Auftrag Koordinator Nr. 3), Stand rszyxa-Kopf
- VoiceOver: In allen Z2*/New*-Dateien kein Knopf, der nur ein Symbol und keinen vorlesbaren Namen hat (Suchlauf über `Button { … } label:` mit `Image(systemName:)` ohne Text, Label oder `accessibilityLabel`: 0 Treffer). Die neuen Karten GP-0171 bis GP-0190 haben Überschrift-Merkmale und zusammengefasste Elemente.
- Dynamic Type: Alle 7 Stellen mit `lineLimit(1)` haben `minimumScaleFactor`. Feste Höhen gibt es nur bei Grafiken (BMI-Balken) und beim Kamera-Ausschnitt (Strichcode). Größte Schrift ist schon durch GP-0053, GP-0080 und GP-0150 (`Z2XxlLayout`) abgedeckt. Die Kachel-Varianten GP-0189 stehen bei größter Schrift untereinander.
- Kontrast: Abgedeckt durch `SurfaceContrastTests`, `Z2Gp0079ContrastTests`, `Z2Gp0141ContrastTests` und `Z2PhotoContrastTests`.
- Ergebnis: kein neues Paket nötig. Offen bleibt der Nachweis mit Fotos (XXL-Fotolauf der Stufe 2) nach dem Fotolauf des Koordinators (GP-0165/PR 347).
- Lehre 8.12. (teurer Fehler, klein): PRs werden beim Einmischen zu einem Stand zusammengefasst. Zweige, die auf einem noch offenen PR aufbauen (hier F7-A/B/C auf GP-0189), haben danach add/add-Konflikte. Abhilfe: nach dem Einmischen rszyxa mit `-X theirs` einmischen und die eigene kleine Änderung neu setzen; vor jedem Push `git diff origin/claude/project-thread-rszyxa --stat` prüfen.
- Lehre 8.12. (Prüfzeit): In der GainPlate-CI zeigt das Log nur die letzten 120 Zeilen; rote Testnamen fehlen. Bei PR 380 war 1 von 2169 Tests rot und die Wiederholung grün, der wacklige Test ist unbekannt. Vorschlag an den CI-Zuständigen: vor `tail -n 120` die Zeilen mit „error:“/„failed (“ ausgeben.
- Befund 8.12. (für das Handbuch): `Store.storekit` mit Einführungsangebot `P1W` → im CI-Simulator zweimal genau 2 rote Tests (vermutlich `qa/StoreTests/StoreFlowTests`, Gratis-Tage Monat/Jahr); mit `P2W` grün. Darum PR 390: App 7 Tage, Test-Store-Datei vorerst `P2W`. Offen für Mac-Werkstatt: Verhalten von `SKTestSession` bei 1 Woche prüfen.

## Prüfung Masterplan gegen Code (8.12.2026 11:20 UTC, Konto 1 Dauerlauf, Stand rszyxa `7581756f`)

- E14 Phasen: Soll-Kurve rechnete beim Halten/Definieren weiter mit Aufbau-Tempo → GP-0210 (PR 437).
- E10 „keine Noten fürs Essen“: Der Nutri-Score (A–E, Open Food Facts) steht in Stufe 2 noch im Mengen-Blatt
  (`Views/FoodLookupSection.swift:326-327`, `Views/P2FoodViews.swift:105-117`) und als Abzeichen in Trefferzeilen
  (`Views/QuickAddView.swift:793`). Ob eine fremde Kennzeichnung unter E10 fällt, ist eine Auslegung; nicht gebaut,
  dem Koordinator gemeldet (Kandidat für den nächsten Fragebogen, Bau wäre wie GP-0177 mit Schalter).
- Ohne Befund: E11, E12 (Rest an F7), E13, E15 (Art an F2), E16, E6; E3/E5/E7/E8/E9 hängen an F-Fragen, Kern oder Messungen.
- Lehre 8.12. 11:45 (klein, für das Handbuch): Bei gestapelten Zweigen (GP-0215 auf GP-0213) wirft `git merge -X theirs`
  nach dem Squash-Einmischen auch die eigene Änderung in einer gemeinsam geänderten Zeile weg (hier
  `a11yDayLine(…, energy:)`). Nach jedem `-X theirs` den Diff gegen den Zielzweig auf vollständige Paketdateien prüfen
  (`git diff origin/<ziel> --stat`) und Fehlendes wieder einsetzen, bevor gepusht wird.
- Textprüfung gegen das Soll (8.12.2026 12:05 UTC, Konto 1): (1) „Gesundheitswert 1 bis 10“ je Mahlzeit (`z2.mealscore.*`,
  `ns.help3.mealScore.*`) ist eine Note fürs Essen (E10, MESSLATTE „Texte gegen das Soll“: hoch). Hängt an F1; Ausbau liegt
  zurückgehalten als PR 365 (GP-0185). (2) `help3.question.body` mit Spanne und „Unsicher“ → GP-0217 (PR 449).
  Abgeschaltet, beim Rückbau mit entfernen: `ns.day.score.*` (Tageswertung, `NewDayScore.enabled = false`),
  `gp116.q.yes.sub` („Uhren schätzen oft zu hoch“, ohne Beleg; Frage aus, solange `Z2Activity.addsToGoal = false`).
- Lehre 8.12. 12:10 (klein): Auch Daten-Dateien in `Sources/` (Fotozuordnungen) dürfen den Schalter der Stufe 2 nicht als
  Text nennen (D237, `Z2Gp0067RawKeyGuardTests` prüft jede Zeile auf `surfaceStage2` und `stage2DefaultsKey`). Startargument-
  Prüfungen mit diesem Schalter gehören in die Tests.
- Prüfung 8.12.2026 16:50 UTC (Konto 1): Offener Punkt „Plan ›“-Wege in Texten der Stufe 2 ist erledigt. Alle 38 Texte mit
  „Plan ›“ haben entweder eine `s2.`-Fassung (`Stage2Wording.switched`), werden in der neuen Oberfläche durch `ns.help.*`
  ersetzt (`HelpArticlesP8.whereToFind`), sind ungenutzt (`g29.budget.training.gain`, `plan3.link.weekPlan`) oder nennen
  beide Wege (`kern.consent.local.detail`: „Plan › App und Daten oder Profil › Daten“). Kein Paket nötig. Nach dem Block
  aus der Bewertung 15:30 (GP-0230–0237, alle eingemischt) bleibt allein in der App nichts Belegbares offen: Rest hängt an
  F1/F4/F9/F14/E5/E10 oder am Ansehen der Fotos.
- Lehre 8.12. 17:12 (klein): Aussage „Kern-Knopf erscheint nur ohne Kamera“ (GP-0240) war falsch, weil nur die ersten
  Fundstellen gelesen wurden. Bei Aussagen „nur/nie“ über fremden Code immer alle Treffer der Datei prüfen
  (`git grep -n <name> -- <datei>`), nicht die ersten zwei. Berichtigt in GP-0243.
- Prüfung 8.12.2026 18:25 UTC (Konto 1), Lücke 3 der Bewertung 18:15 („KI-Dienst beim Speichern festhalten“): bewusst
  **nicht gebaut**. Es bräuchte ein neues gespeichertes Feld an `Meal` (SwiftData) und denselben Wert in allen Kopien eines
  Eintrags: Sicherung (`Backup.swift`), Rückgängig/Aufteilen (`Booking.swift` Datensatz und `makeMeal`), Planen
  (`DiaryPlanning.swift`), Berichtigen (`MealCorrections.swift`), Favoriten (`Favorites.swift`, `Z2EntrySave.swift`). Jede
  vergessene Stelle würde bei einer Kopie den heutigen statt des damaligen Dienstes zeigen – also genau den Fehler, den das
  Paket beheben soll. Nutzen ohne Punkt (Bewertung 18:15) und nur bei einem Anbieterwechsel nach dem Start sichtbar.
  Vorschlag: zusammen mit dem nächsten Datenmodell-Paket bauen oder sobald F3/Modellwahl (Block 2) einen Wechsel absehbar
  macht. Bis dahin nennt `Z2EntrySource` den Dienst aus der Info.plist; die Zeile sagt „Geschätzt mit …“, nicht „damals“.
- 8.12.2026 18:35 UTC (Konto 1, Auftrag Koordinator): Fragebogen Durchlauf 1 um Karte **F15** ergänzt („Genauigkeit jetzt
  schon einmal messen oder erst im Januar?“, aus GP-0239). Nummer F15, weil F13 (Vitaminlisten) und F14 (Apple-Test als
  Gratis-Auswertung) im SOLL schon als Vorschläge stehen. Datei und Artefakt (Version 3) gleich; Spanne 9.–13.12.
- 8.12.2026 20:00 UTC (Konto 1, Auftrag Koordinator): Fragebogen **Durchlauf 2 vorbereitet** (`fragebogen/GainPlate-Durchlauf-02.html`)
  mit Karte **F16** „Datenschutz-Angaben: was müssen wir bei Apple und im Datenblatt nennen?“ (aus der Datenblatt-Prüfung
  GP-0250: Geräte-Kennung, offene kcal/Eiweiß, Suchwörter an Open Food Facts, IP-Adresse; Aufbewahrung bei OpenAI).
  Empfehlung: alles nennen, vor dem Einreichen rechtlich prüfen lassen. Artefakt erst, wenn Durchlauf 2 startet.
- 8.12.2026 23:20 UTC (Konto 1, Auftrag Koordinator): Lücke 3 der Bewertung 19:45 („größte Schrift an der Kamera“) aus dem Code
  geprüft. Unten stehen ohne Scrollen untereinander: Auslöser, ab GP-0245 drei Ausweich-Knöpfe (bei XXXL volle Breite) und der
  Datenschutz-Satz (`Z2CapturePrivacy.line`, rund 500 Zeichen, im Kern `fixedSize` vertikal). Bei XXXL vermutlich höher als der
  Bildschirm; nur aus dem Code abgeleitet. Kürzerer Satz ist eine Datenschutz-Aussage, darum **nicht gebaut**. Stattdessen:
  Sichtprüfung `privat-s2-beleg-xxl-2-kamera` (Lauf 48175146681) bei Zugang 2 und Karte **F17** in Fragebogen Durchlauf 2
  (Kurzfassung nur bei sehr großer Schrift). Ist der Auslöser verdeckt, zuerst ein Weg ohne neuen Text (z. B. Ausweich-Reihe bei
  XXL kürzer beschriften oder ausblenden), Kern-Grenze beachten.
