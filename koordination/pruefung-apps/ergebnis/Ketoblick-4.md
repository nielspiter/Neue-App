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
