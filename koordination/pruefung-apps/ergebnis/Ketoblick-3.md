# Ketoblick, Bau-Lauf 3 (M1, KK5, K15, K16, Gyros) · 28.12.2026

**Stand:** Zweig `claude/ketoblick-leitbild`, Commit `eb01c098b0d16885d1dd136d457f760f25c802da` (vorher `d8cc7003d804c4ed55652c83338b1632ecfb9c67`).

**Kern-Commit 3 (KK5, Norwegen 113 oder 112):** `62617f06e064c1a794e7fe0f882b241423d68626`. Nur `Packages/PhotoCore`, baut auf `e8c1ea99c4e97a8af685a97ae8988ecca7f2ddf9` auf.

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-ketoblick3`, Commit `a4eb45cb83bdec917bf5d9eb557d5624ed6a65cb`, App-Stand wie oben, macos-26-intel, nur Ketoblick.
  - **Bau, App-Tests und Kern-Tests: Lauf 52220585648.** „Übersetzungen und Proxy“ grün, Kern-Tests eingereiht, der App-Bau folgt nach „Vorrang GainPlate abwarten“.
  - **Voller Fotosatz: Lauf 52220588310.** Gerade gestartet, keine Fotos angesehen.
  - 52218611137 und 52218680323 abgebrochen; der App-Bau stand in beiden noch in der Warteschlange, es gab keine Baufehler zum Mitnehmen.
- **Linux, nur Logik:** alle Logik-Tests 0 Fehler, 400 Zufallstagebücher mit 14.000 Tagen 0 Fehler. `HelpResourcesTests` mit einem Ersatz für XCTest 0 Fehler.
- **Gegenprobe:** 14 neue Regeln einzeln ausgebaut, jedes Mal scheitert mindestens ein Test. Für KK5 keine.
- **Oberfläche, `NachpruefungTests` und Kern-Tests auf iOS sind noch nirgends übersetzt oder gelaufen**, auch nicht aus Lauf 1 und 2. Geänderte Dateien nur auf Schreibfehler geprüft.
- Proxy und Rezept unverändert (Fassung 3).

## M1: Folgen je Antwort
„Weiß nicht“ zählt überall wie „Ja“.

| Antwort | Grenze und Urteil | Tausche | Eiweiß- und Fett-Richtwert | Defizit, Serien, Abzeichen |
|---|---|---|---|---|
| SGLT2-Hemmer | keine, nur Tagebuch | keine | keine | keine |
| Insulin oder andere Unterzucker-Mittel | keine; nur ein selbst eingetragener Wert der Praxis (20 bis 400 g, kein Vorschlag) | keine, auch mit Praxis-Wert | keine | keine |
| Blutdruckmittel allein | wie gewählt, Hinweis bleibt | ja | ja | ja |
| nur alte Sammelfrage „Ja“, oder SGLT2 nie gefragt | keine, nur Tagebuch, Karte „Drei Fragen zu deinen Medikamenten“ | keine | keine | keine |

- SGLT2-Hemmer gehen vor: Ein Praxis-Wert zählt dann nicht.
- Frühere Tage zeigt der Verlauf im reinen Tagebuch ebenfalls ohne Grenze. Die gespeicherten Grenzen bleiben erhalten.
- Die letzte Seite des Fragebogens nannte auch in der Schwangerschaft noch eine Zahl. Sie zeigt jetzt „ohne Tagesgrenze“.
- Handelsnamen nach Land des iPhones: US Farxiga, Jardiance, Invokana; CA und GB Forxiga, Jardiance, Invokana; ES Forxiga, Jardiance, Edistride, Ebymect; sonst Forxiga, Jardiance, Xigduo.

## Tests
| Punkt | Test |
|---|---|
| M1, alle Kombinationen | L `testEveryCombinationOfMedicationAtEveryPlace`: 256 Antwort-Kombinationen (auch „nie gefragt“ und alte Sammelfrage), je mit und ohne Schwangerschaft, streng und Low-Carb, mit und ohne Praxis-Wert, mit und ohne eigenes Budget 15 g, auch nach erneutem Fragebogen. Orte: Ergebnis, „Heute“, Verlauf, Anfrage an die KI, Export |
| M1, alte Angaben | L `testOldCollectiveAnswerIsAskedAgain`, N `testStoredPlanFromTheOldQuestionIsStrictUntilAnswered` |
| M1, Praxis-Wert, letzte Seite | L `testLimitWithInsulinOnlyFromThePractice`, `testLastPageMatchesThePlan` |
| M1, Mitteilungen, Anfrage | N `testRemindersNameNoLimitAndNoVerdict`, `testRiskyMedicationSendsNoLimit` |
| K15 | L `testRealZeroInAlcoholDoesNotAsk` |
| K16 | L `testRoundedLabelsAndReasons`, N `testEveryReasonHasAText` |
| Gyros | L `testSwapsRespectWhatIsNotEatenInEveryLanguage` |
| KK5 | Kern `testEmergencyNumberFollowsTheRegion`, `testEmergencySentenceIsRightInEveryLanguage` |

- **Widget:** Die App hat keins, deshalb gibt es dafür nichts zu testen. Die Mitteilungen sind feste Texte und für alle gleich.
- L = `LogicTests` (lief auf Linux), N = `NachpruefungTests` (nur Mac).

**Geänderte Erwartungen:**
- `testRiskyMedicationSwitchesOffDeficitAndRewards`: bei SGLT2 und Insulin jetzt keine Grenze (vorher eine verlangt); Blutdruckmittel allein wieder mit Defizit und Abzeichen, wie beauftragt.
- Beispielantworten in vier Testdateien von der Sammelfrage auf die drei neuen Fragen umgestellt. In `DataSheetTests` steht statt „meds: yes“ jetzt „pressure: yes“, sonst ginge dort keine Grenze mehr mit.

## Kleine Punkte
- **K15:** Schnaps und trockener Wein mit gelesenen 0 g fragen nicht mehr, wenn Name und Kalorien je Gramm passen. „Gin Tonic“, „Cola-Rum“, Eierlikör und halbtrockener Wein fragen weiter. Markennamen ohne das Wort (z. B. nur die Marke) fragen ebenfalls weiter.
- **K16:** USA 2 g Spielraum je Portion. „Speichern“ in „Selbst eintragen“ nennt oben immer den Grund, solange es grau ist. In den neuen Blättern ist der Knopf nie grau. Nicht geändert: „Auswerten“ beim Beschreiben (grau unter 3 Zeichen) und „Weiter“ beim Ziel.
- **Gyros:** fällt bei vegetarisch, vegan und ohne Schweinefleisch weg; dazu Souvlaki, Döner, Kebab, Shawarma.

## Entscheidungen
- Mit Insulin auch bei eingetragenem Praxis-Wert keine Tausche, weil jeder Tausch die Kohlenhydrate senkt.
- Praxis-Wert auch bei „weiß nicht“ möglich.
- Wer ein anderes Diabetes-Mittel nimmt und unsicher ist, soll „Weiß ich nicht genau“ wählen. **Wer nur Metformin nimmt und „Nein“ antwortet, bekommt keinen Hinweis mehr;** die alte Sammelfrage hatte das erfasst.

## Fachlich gegenlesen (in `APP.md` eingetragen)
- Die drei Fragen und ihre Folgen, dazu alle neuen Gesundheitssätze in acht Sprachen (von niemandem gegengelesen).
- Ist ein selbst eingetragener Praxis-Wert bei Insulin erlaubt? Passt der Bereich 20 bis 400 g? Er ist selbst gewählt, nicht belegt.
- Dürfen andere Diabetes-Mittel (z. B. Metformin allein) ohne Hinweis bleiben?
- Sind Defizit und Abzeichen bei Blutdruckmitteln vertretbar?

## Quellen (alle nur Suchauszug)
- Handelsnamen: canada.ca, nice.org.uk, amboss.com (Invokana in Deutschland eingestellt), PMC7368210. US-Name Farxiga nur aus Wikipedia; der Kommentar bei `MedNames` nennt dafür fda.gov, das im Auszug aber nur die Wirkstoffe nannte. Für ES, FR, IT, NL, PL, PT, AT und CH fand sich keine Liste je Land; die Namen dort sind EU-Namen, bitte je Land nachsehen.
- Mittel mit Unterzucker-Risiko (Insulin, Sulfonylharnstoffe, Glinide): bjgp.org, nhssomerset.nhs.uk, dietdoctor.com.
- Norwegen 113: vom Prüfer (Gemeinde Halden, Norsk Luftambulanse), nicht selbst nachgesehen.

## Offen
- Ergebnis beider Läufe. Neue Fotos: `24-fragebogen-insulin`, `24-fragebogen-blutdruck`, `23-selbst-eintragen-widerspruch` und alle mit `27-`.
- Echte Lesung durch die KI nicht geprüft.
- Vor dem Hochladen gilt weiter alles aus Ketoblick-1.md und Ketoblick-2.md, auch Rezept Fassung 3 veröffentlichen.
