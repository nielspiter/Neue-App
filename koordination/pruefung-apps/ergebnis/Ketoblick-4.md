# Ketoblick, Bau-Lauf 4 (M2, M3, K18 bis K21) · 28.12.2026

**Stand:** Zweig `claude/ketoblick-leitbild`, Commit `190018873b09cbcab08c4ba50f3324b7181813e3` (vorher `eb01c098b0d16885d1dd136d457f760f25c802da`).
Kern-Commit `62617f06e064c1a794e7fe0f882b241423d68626` ist enthalten. Kern, Proxy und Rezept in diesem Lauf nicht geändert (Rezept bleibt Fassung 3).

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-ketoblick4`, Commit `87966801204ec5a57fcb0d6c1127ee74d86e9625`, App-Stand wie oben, macos-26-intel, nur Ketoblick.
  - **Bau, App-Tests und Kern-Tests: Lauf 52258982712.** „Übersetzungen und Proxy“ grün, Kern-Tests eingereiht, der App-Bau wartet auf „Vorrang GainPlate abwarten“.
  - **Voller Fotosatz: Lauf 52258988212.** Gerade gestartet, keine Fotos angesehen.
  - 52220585648 und 52220588310 abgebrochen: Der App-Bau stand in beiden noch in der Warteschlange, es gab keine Baufehler zum Mitnehmen.
- **Linux, nur Logik** (nach der Unterbrechung neu und vollständig gelaufen): alle Logik-Tests 0 Fehler, 400 Zufallstagebücher mit 14.000 Tagen 0 Fehler, `check_strings.py` in Ordnung.
- **Wörter der Bezahlseite:** mit einem eigenen Skript in allen acht Sprachen gegen dieselbe Wortliste wie im Test geprüft, 0 Treffer; bei der vollen Seite greift die Liste.
- **Gegenprobe:** 14 Regeln in `KetoPlan.swift` einzeln verändert, jedes Mal scheitert mindestens ein Test. Für die Ansichten (steht der Satz wirklich da, kommt die Rückfrage) gibt es keine; das zeigen erst die Fotos.
- **Oberfläche und `NachpruefungTests` sind weiter in keinem Lauf für iOS übersetzt worden.** Hier nur auf Schreibfehler geprüft.

## Je Punkt
| Punkt | Umgesetzt | Test |
|---|---|---|
| M2 | Ohne Tausche (SGLT2, Insulin, „weiß nicht“, Praxis-Wert, Schwangerschaft, offene Fragen): Titel „Wissen, was drinsteckt“, Text „… für dein Tagebuch“, Beispiel nur ein Gericht mit seiner Spanne. Der Schritt „Suche Low-Carb-Tausch“ entfällt dann | L `testEveryCombinationOfMedicationAtEveryPlace` (welcher Satz bei welcher Antwort), N `testPaywallPromisesOnlyWhatThePlanGives` (jede Kombination x jeder Satz x acht Sprachen) |
| M3 | „Die Werte in Ketoblick sind geschätzt oder gerundet. Berechne daraus nie eine Insulin-Dosis.“ Im Hinweis und bei jedem Ergebnis unter der Antwort, bei „Ja“, „weiß nicht“ und offener Frage | L wie oben, N `testDoseSentenceAndMedicineNamesInEveryLanguage` |
| K18 | Unter 50 g: „Hat deine Praxis genau diesen Wert mit dir vereinbart?“ mit „Ja, vereinbart“ und „Abbrechen“. Dazu steht jetzt da, dass Netto-Kohlenhydrate gemeint sind | L `testSmallPracticeValueNeedsAYes` |
| K19 | Neue Antwort bei der Insulin-Frage: „Nein, aber ein anderes Mittel gegen Diabetes“ (Metformin und GLP-1-Spritze genannt). Folge: Hinweis, vorher mit der Praxis zu sprechen; Grenze, Tausche und Abzeichen bleiben | L `testOtherDiabetesMedicineOnlyShowsAHint` |
| K20 | Eigener Satz zu Kombi-Mitteln mit Metformin, Namen je Land (unten). „Glyburide“ im englischen Text ergänzt | L `testLastPageMatchesThePlan` |
| K21 | „Ich“ → „Medikamente“ → „Angaben ändern“, mit den gespeicherten Antworten vorbelegt | L `testMedicationCanBeChangedLater` |

L = `LogicTests` (lief auf Linux), N = `NachpruefungTests` (nur Mac).

**Geänderte Erwartungen:** Die Kombinationen im großen Test sind von 256 auf 320 gewachsen (neue Antwort „anderes Mittel“). Sonst keine.

## Entscheidungen
- Mit dem Hinweis zu anderen Diabetes-Mitteln gibt die App wie bei jedem Schutz-Hinweis keinen Rat zum Weglassen oder Halbieren und keine Tipps zu den ersten Tagen.
- Ohne gespeicherten Fragebogen steht eine frühere Antwort „weiß nicht“ in der Medikamenten-Seite als „Ja“, nie als „Nein“.
- **Zusätzlich:** Unter dem Ergebnis stand auch im Tagebuch „Ob es passt, rechnet dein iPhone.“ Der Satz erscheint jetzt nur noch mit Grenze.
- Wer früher bei Metformin „Nein“ geantwortet hat, wird nicht neu gefragt und sieht den Hinweis erst nach einer Änderung unter „Ich“.

## Fachlich gegenlesen (in `APP.md` eingetragen)
- Alle neuen Sätze in acht Sprachen, von niemandem gegengelesen.
- Reicht bei Metformin oder GLP-1-Spritze ein Hinweis ohne Sperre? Ist 50 g die richtige Schwelle für die Rückfrage?
- Handelsnamen je Land.

## Quellen (alle nur Suchauszug)
- US: Xigduo XR, Synjardy, Invokamet, Trijardy XR (dailymed.nlm.nih.gov, diatribe.org, Nevada Medicaid 2020; ob alle heute noch verkauft werden, ist nicht geprüft). CA: Xigduo, Synjardy, Invokamet (canjhealthtechnol.ca).
- DE: Xigduo, Synjardy (akdae.de). FR: dazu Invokana (ansm.sante.fr). NL: asz.nl. GB: Xigduo, Synjardy (opencodelists.org, medicines.org.uk nur Xigduo). IT: Xigduo, Ebymect, Edistride (aifa.gov.it), Synjardy nur EU-weit (ema.europa.eu).
- ES: Edistride belegt (euskadi.eus), Kombi-Mittel nur EU-weit. **PT, PL, AT, CH: keine Liste je Land gefunden**, dort stehen die EU-Namen.
- Mittel wie Glyxambi und Qtern (ohne Metformin) sind nicht genannt.

## Offen
- Ergebnis beider Läufe. Neue Fotos: `27-bezahlseite-…` (4), `27-ergebnis-insulin`, `27-ergebnis-insulin-gross`, `27-heute-anderes-mittel`, `27-ich-rueckfrage`.
- Nicht beauftragt und nicht geändert (klein, vom Prüfer genannt): „Brot mit Korn“ und „Marzipan Rum“ mit falsch gelesenen 0 g; alte Grenze früherer Tage im Speicher.
- Echte Lesung durch die KI nicht geprüft.
- Vor dem Hochladen gilt weiter alles aus Ketoblick-1.md bis Ketoblick-3.md, auch Rezept Fassung 3 veröffentlichen.

---

# Nachtrag: K22 bis K26 · 28.12.2026

**Stand:** Zweig `claude/ketoblick-leitbild`, Commit `e6d8f043c62b41f4183495389608fde62f114438` (vorher `190018873b09cbcab08c4ba50f3324b7181813e3`). Kern, Proxy und Rezept nicht geändert.

## Prüflauf (ersetzt den oben genannten)
- **GitHub:** Prüfzweig `claude/pruef-ketoblick5`, Commit `9f71c2640a7d4a1b1207b2f7c6434bb73e0b88cb`, macos-26-intel, nur Ketoblick.
  - **Bau, App-Tests und Kern-Tests: Lauf 52262025380.** „Übersetzungen und Proxy“ grün, Kern-Tests eingereiht, der App-Bau folgt nach dem GainPlate-Vorrang.
  - **Voller Fotosatz: Lauf 52262030014.** Gerade gestartet, keine Fotos angesehen.
  - 52258982712 und 52258988212 abgebrochen: Der App-Bau war in beiden noch in der Warteschlange, es gab keine Baufehler zum Mitnehmen.
- **Linux, nur Logik:** alle Logik-Tests 0 Fehler, 400 Zufallstagebücher mit 14.000 Tagen 0 Fehler, `check_strings.py` in Ordnung.
- **Gegenprobe:** 8 Regeln einzeln verändert, jedes Mal scheitert mindestens ein Test.
- **Die Oberfläche ist weiter noch nie für iOS übersetzt.** Nur auf Schreibfehler geprüft.

## Je Punkt
| Punkt | Umgesetzt | Test |
|---|---|---|
| K24 | Die Insulin-Frage sagt jetzt: „Spritzen mit Insulin und GLP-1 zugleich, zum Beispiel Suliqua, Xultophy, zählen als „Ja“.“ In USA und Kanada Soliqua statt Suliqua. Bei „anderes Mittel“ steht „reine GLP-1-Spritze“ | L `testLastPageMatchesThePlan`, N `testDoseSentenceAndMedicineNamesInEveryLanguage` |
| K22 | Dosis-Satz jetzt auch bei „Selbst eintragen“ (direkt unter dem Netto-Wert), im Verlauf, im Kalender und in der geteilten Tabelle (letzte Spalte `note`, in jeder Zeile) | siehe unten |
| K23 | „Etappen“ schließt sich, sobald die Antwort unter „Ich“ keine Belohnungen mehr erlaubt | L `testEveryCombinationOfMedicationAtEveryPlace` |
| K25 | Schweiz: Xigduo, Jardiance Met. Polen: dazu Diaflix Combo | L `testLastPageMatchesThePlan` |
| K26 | „Ketoblick gibt keinen Rat …“ bei der Insulin-Frage gestrichen; der Satz steht im allgemeinen Hinweis in allen acht Sprachen. Vier Sätze statt fünf | N wie K24 |

**Jede Antwort x jeder Ort, in zwei Teilen:**
- L `testEveryCombinationOfMedicationAtEveryPlace`: Bei jeder der 320 Antwort-Kombinationen gilt der Satz genau dann, wenn er soll, und steht in jeder Zeile der Tabelle.
- N `testEveryPlaceWithValuesShowsTheDoseSentence`: liest den **Quelltext** der Ansichten und prüft, dass Ergebnis, „Heute“, Plan, Verlauf, Kalender, „Selbst eintragen“ und Teilen den Satz einbauen. Er prüft nicht das fertige Bild; das zeigen die Fotos. Dieselbe Prüfung hier vorab per Skript: alle Orte vorhanden.

**Geänderte Erwartungen:** keine.

## Entscheidungen
- In der Schweiz steht Synjardy nicht mehr, weil dasselbe Mittel dort Jardiance Met heißt.
- Die Spalte `note` gibt es nur, wenn der Dosis-Satz gilt. Für alle anderen bleibt die Tabelle wie bisher.
- Unter „Ich“ steht der Satz nicht: Dort stehen keine Werte von Mahlzeiten.

## Quellen (alle nur Suchauszug)
| Land | Suliqua/Soliqua | Xultophy |
|---|---|---|
| EU-weit zugelassen | ema.europa.eu | ema.europa.eu |
| DE | fachinfo.de | nur EU-weit |
| CH | compendium.ch | ch.oddb.org, pharmawiki.ch |
| FR | nur EU-weit | vidal.fr |
| PL | mp.pl, gov.pl | nur EU-weit |
| US | ajmc.com (Zulassung 2016) | ajmc.com (Zulassung 2016) |
| CA | pdf.hres.ca, sanofi.com | pdf.hres.ca |
| AT, IT, ES, PT, NL | nur EU-weit | nur EU-weit |
| GB | **nicht belegt** | nur ein Suchtreffer auf medicines.org.uk |

- „Nur EU-weit“ heißt: zugelassen, aber der Verkauf im Land ist nicht nachgesehen.
- Jardiance Met: swissmedic.ch, compendium.ch, ch.oddb.org. Diaflix Combo: mp.pl, doz.pl, polpharma.pl, rejestry.ezdrowie.gov.pl. Xigduo in der Schweiz ist nicht eigens belegt.

## Offen
- Ergebnis beider Läufe. Neue Fotos: `27-selbst-eintragen-insulin`, `27-verlauf-insulin`, `27-verlauf-insulin-gross`, `27-kalender-insulin`; geändert: `24-fragebogen-insulin`, `27-medikamente`.
- Das Schließen von „Etappen“ in der laufenden App zeigt kein Foto; geprüft ist nur die Regel.
- Fachlich gegenlesen: die geänderte Insulin-Frage in acht Sprachen und die Namen je Land.
