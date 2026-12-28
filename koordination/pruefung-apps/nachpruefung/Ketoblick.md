# Ketoblick, Nachprüfungen

## 28.12., Funktion nach Umbau
Frischer Prüfer, nichts gebaut. Stand `fbc6c96bcd791a3a9a9f4a70e6136ab9fe2f5d06` (Zweig claude/ketoblick-leitbild; `…-leitbild-neu` zeigt auf denselben Commit).

**Urteil: nicht bestanden.** Kein schwerer Mangel, zwölf mittlere (N1–N12, davon N1 und N12 im Kern, N11 eine Bauaufgabe), neun kleine. Tagessumme, Grenze und Serie rechnen richtig. Die Schwächen liegen bei Etiketten, bei „passt“ trotz offener Frage und beim Schutz von Menschen mit Vorerkrankung.

**Belege:** Rechenteil der App (`Models.swift`, `KetoPlan.swift`) unter Linux übersetzt und mit eigenen Fällen geprüft; `labelNetCarbs` gegen eigene Rechnung (20.000 Zufallswerte, 0 Abweichungen); Proxy-Tests von Keto 6 von 6 grün; Oberfläche nur gelesen. **Kein Prüflauf zu diesem Stand** (GitHub: 0 Läufe; alle Commits seit f08810b10 tragen „ungetestet“). Ältere Aufgaben gibt es nicht (`koordination/pruefung-apps/Ketoblick.md` fehlt).

Pfade ohne Angabe: `Apps/Ketoblick/Sources/`. „Kern“ = `Packages/PhotoCore/Sources/PhotoCore/`.

### 1. Je Punkt
| Punkt | Ergebnis | Beleg |
|---|---|---|
| Netto nach EU-Etikett, Ballaststoffe nicht abgezogen | bestanden | `keto.ts:14-17`, 9 g KH und 14 g Ballaststoffe bleiben 9 g |
| Netto nach US-Etikett, Ballaststoffe und Polydextrose abgezogen | bestanden | 23 g, davon 14 g Ballaststoffe und 5 g Zuckeralkohole, ergibt 4 g |
| Erythrit | bestanden (Foto), fehlt beim Selbst-Eintragen | N9 |
| Maltit | **nicht bestanden** | N4 |
| Portion gegen 100 g | **nicht bestanden** | N3 (Foto), N9 (von Hand) |
| Kommas | Foto bestanden (0,4 bleibt 0,4), von Hand nicht | N9 |
| Unleserliches Etikett ergibt „unklar“ | **nicht bestanden** | N3 |
| Tagessumme, Grenze, Serie, Tage im Budget | bestanden | 400 Zufallstagebücher in 8 Zeitzonen mit Umstellungstagen, 14.000 Tage, 0 Abweichungen |
| Nachtragen, Ändern, Löschen | bestanden | dieselben Tagebücher; `KetoComponents.swift:352-393`; Rest K1 |
| Unbestätigtes zählt nicht | bestanden | nur „Eintragen“ legt an, `KetoResultView.swift`, `save()`; doppelt tippen ist gesperrt |
| Diabetes, Insulin | teilweise | Hinweis ohne Behandlungsrat da; N6, N8 |
| SGLT2-Hemmer | **nicht bestanden** | N6 |
| Schwangerschaft, Stillzeit | **nicht bestanden** | N7 |
| Kinder | bestanden | ab 18, Geburtsjahr im Fragebogen (Selbstauskunft) |
| Essstörung | teilweise | keine Kalorien auf den Seiten, kein Defizit, Hilfe direkt unter der Dose; N8, N12 |
| Versteckte Zucker | teilweise | Hinweise und eine Nachfrage da; N5. Eine Prüfung der Zutatenliste gibt es nicht und wird nicht versprochen (K7) |
| Heilsversprechen, Diagnose | bestanden | kein Text zu Ketose, Heilung oder Blutwerten in DE und EN; die Anweisung verbietet Rat zu Medikamenten, Insulin, Fasten |
| Bau ohne KI-Adresse | **nicht bestanden** | N1 |
| Datenschutz-Datei | **nicht bestanden** | N10 |
| Sprachen | **2 von 8** | N11 |
| Was das Gerät verlässt | bestanden, Texte ungenau | Felder wie im Datenblatt, `DataSheetTests`; K5 |
| Bezahlseite, Erinnerung vor Testende | bestanden am Quelltext | zwei Tage vorher, `Reminders.trialReminderDay` auch im eigenen Text; Preis, erste Abbuchung, Kündigung genannt |

### 2. Mittlere Mängel
**N1 · Beispiel als eigenes Ergebnis.** Ohne KI-Adresse bekommt jedes eigene Foto und jeder Satz („3 Eier“) nach 2,6 Sekunden „Spaghetti Bolognese, 46 g“, mit dem eigenen Foto in der Dose. „Beispiel“ steht erst ganz unten (`KetoResultView.swift:622`). Eintragen geht, danach fehlt jeder Vermerk; eine Gratis-Prüfung ist verbraucht (Kern `AI/AnalysisClient.swift`, `Capture/ScanFlow.swift:678`). Häufigkeit: immer in so einem Bau.
Lösung: Beispiel nur bei `-shotScan`, sonst „Zurzeit nicht möglich, es wurde nichts verschickt“. Test: ohne Adresse kein Ergebnis, Zähler unverändert, kein Eintrag.

**N2 · Nach „Mahlzeit beschreiben“ wird ein neues Foto nicht ausgewertet.** Ablauf: „Auflauf“ beschreiben, im Ergebnis „Neues Foto“ tippen (Knopf steht dort immer), fotografieren. `mealText` bleibt gesetzt (`RootView.swift:74-79`), der Dienst bekommt das echte Foto mit der Anweisung „There is NO real photo … ignore it“ (`keto.ts:66`). Das Ergebnis stammt also wieder aus dem alten Satz, das Foto erscheint nicht, eine Gratis-Prüfung ist weg und die Schärfeprüfung ist aus. Ebenso nach einem Fehler ohne Netz.
Lösung: bei Beschriebenem „Anders beschreiben“ statt „Neues Foto“, oder `mealText` beim Wechsel zur Kamera leeren. Test: Beschreiben, neues Foto, Anfrage ohne `meal_text`.

**N3 · Ein Etikett gilt immer als sicher.** Sobald `from_label` gesetzt ist, zählt nur noch ±5 % (mindestens 1 g), die Sicherheit der KI wird übergangen (`Models.swift:248-260`). Gerechnet: 14 g mit Sicherheit „low“, Budget 20: „13–15 g, Das passt rein“; ohne Etikett wären es 9–19 g. Zwei Alltagsfälle:
- Zahl verdeckt oder unscharf: Die Anweisung kennt keinen Fall „Etikett nicht lesbar“; fehlt der Wert, bleibt die Schätzung der KI stehen und heißt „vom Etikett gelesen“ (`keto.ts:81`, nachgestellt: 3 g, Sicherheit „low“).
- Portion: Das Etikett sagt je 100 g, die gegessene Menge rät die KI („typical package portion“, `keto.ts:51`). Wer 100 g Nüsse isst und 30 g angerechnet bekommt, liest trotzdem eine genaue Zahl; im Tagebuch fehlt dann auch das „≈“. Wählbar sind nur Halb, Normal, Anderthalb.
Lösung: Felder `label_readable` und `portion_from`; unlesbar = „unklar, bitte Tabelle näher fotografieren“, zählt nicht; Portion geraten = Menge in Gramm fragen, bis dahin höchstens „Passt wahrscheinlich“. Bei Fotos mit Teller und Packung je Bestandteil. Test: unlesbar nie „passt“; geratene Portion nie sicher.

**N4 · Maltit zählt null.** Alle mehrwertigen Alkohole werden voll abgezogen (`keto.ts:15`, Anweisung Zeile 41: „count as 0“). Für Erythrit richtig, für Maltit nicht: Es hebt den Blutzucker, üblich ist etwa der halbe Abzug. Zuckerfreie Schokolade, 50 g: 26 g Kohlenhydrate, 23 g Maltit ergibt 3 g statt rund 14,5 g und „Das passt rein“ bei 20 g Budget. Häufig, solche Ware kaufen gerade Low-Carb-Esser.
Lösung: Art des Zuckeralkohols aus der Zutatenliste melden; nur Erythrit ganz abziehen, Maltit, Isomalt, Sorbit, Xylit und Unbekanntes höchstens zur Hälfte, dazu ein Satz unter dem Wert. Test: vier Etiketten (Erythrit, Maltit, gemischt, nur „Polyole“). `keto.test.ts` schreibt den vollen Abzug heute fest.

**N5 · „Das passt rein“, obwohl die Soßenfrage offen ist.** Die KI fragt „War die Soße gesüßt?“, vorgewählt ist aber „Nein“ (`KetoResultView.swift:32`, Auswahl 0). Überschrift und Zusatz „Auch am oberen Ende der Schätzung“ stehen schon vor der Antwort. Hähnchenflügel 9 g, Budget 20: „Das passt rein“; mit +20 g „Knapp zu viel“. Das steht nahe am Sperrfehler 1 im eigenen SOLL. Häufig: jedes Gericht mit Soße, Panade oder süßem Getränk.
Lösung: nichts vorwählen; solange die Frage offen ist, höchstens „Passt wahrscheinlich“. Test: Frage vorhanden und unbeantwortet, nie sichere Überschrift.

**N6 · SGLT2-Hemmer werden nicht erkannt.** Gefragt wird nach Mitteln „gegen Diabetes oder Bluthochdruck“. Dapagliflozin und Empagliflozin nehmen viele wegen Herzschwäche oder Nierenkrankheit: Sie antworten ehrlich „Nein“ und bekommen keinen Hinweis bei 20 g. Wer „Ja“ sagt, liest nur von Unterzuckerung und niedrigem Blutdruck, nicht von der Übersäuerung (Ketoazidose), die bei diesen Mitteln mit Keto auch bei normalem Blutzucker auftreten kann. Belegt durch Fallberichte, z. B. [PMC8325382](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8325382/).
Lösung: Frage ergänzen („… oder gegen Herzschwäche oder Nierenkrankheit, zum Beispiel Dapagliflozin, Empagliflozin“); Hinweis ohne Rat zum Mittel: „Mit diesen Mitteln kann Keto zu einer gefährlichen Übersäuerung führen. Bitte erst mit der Praxis sprechen.“ Nierenkrankheit gehört auch wegen des Eiweiß-Richtwerts (1,5 g je kg) hinein. Wortlaut fachlich gegenlesen lassen. Test: Antwort „Ja“ zeigt beide Risiken.

**N7 · Schwangere bekommen ein zu kleines Budget.** Die App setzt 100 g und lässt höchstens 150 g zu (`KetoPlan.swift:94`, `ProfileScreen.swift:39`). Die US-Empfehlung ist 175 g am Tag in der Schwangerschaft und 210 g in der Stillzeit ([National Academies](https://www.nationalacademies.org/event/03-07-2023/docs/DD298E3548772D809A23CDAE5887B5457B4D8B7A7180?noSaveAs=1)). Wer 175 g isst, liest „Deutlich mehr als geplant“. Der Hinweis auf Hebamme und Ärztin steht da, die Zahl widerspricht ihm. Betrifft jede Schwangere und Stillende.
Lösung: in dieser Zeit keine Grenze und kein Urteil, nur Tagebuch; oder Budget erst nach eigener Eingabe, Bereich bis mindestens 250 g. Test: schwanger, 175 g, nie „mehr als geplant“.

**N8 · Rat zum Weglassen auch bei Essstörung und Insulin.** Ist das Budget verbraucht, steht über jeder weiteren Mahlzeit „Heute ist dafür kein Platz mehr. Wähl die kleinste Portion oder heb es dir für morgen auf“ (`step.over.d`). Das kommt auch, wenn jemand eine Essstörung oder Insulin angegeben hat, obwohl die KI-Anweisung genau das verbietet („skipping meals“). Dazu bleiben 20 g wählbar, und Serien wie „Sieben in Folge“ laufen weiter. Häufigkeit: am Abend fast täglich bei 20 oder 30 g.
Lösung: Satz für alle ändern („Mehr als geplant. Du kannst es so eintragen.“); bei Essstörung zusätzlich keine Serien und Abzeichen für Tage im Budget. Test: Texte je Schutz-Angabe.

**N9 · Selbst eintragen passt nicht zu echten Etiketten.** Nur ganze Gramm über Plus und Minus (`KetoComponents.swift:348`), nur „je Portion“, kein Feld für „je 100 g“ und Gewicht, kein Feld für mehrwertige Alkohole. In Europa ist die 100-g-Spalte die einzige Pflichtangabe; wer sie eintippt, liegt um das Drei- bis Vierfache falsch. Ein Erythrit-Riegel mit 22 g Kohlenhydraten zählt von Hand 22 g, vom Foto 3 g. Kaffeesahne mit 0,4 g geht nur als 0 oder 1 g.
Lösung: Zahlenfeld mit Komma und Punkt, Umschalter „je 100 g / je Portion“ mit Gramm, Feld „mehrwertige Alkohole“ mit der Regel aus N4. Test: „4,5“ und „4.5“, 30 g von 100 g, Erythrit.

**N10 · Datenschutz-Datei unvollständig.** `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1 und Fotos. Es fehlen `C617.1` (der Kern liest Dateidaten in `AI/ResultCache.swift:40`), die zufällige Geräte-Kennung (`X-Device-Id`) und der freie Text (Beschreibung, Korrektur). Eine eigene Datei des Kerns gibt es nicht. Droht beim Hochladen als Beanstandung von Apple. Test: Datei auf alle drei Einträge prüfen.

**N11 · Bauaufgabe: sechs Sprachen fehlen** (FR, ES, IT, PT, NL, PL): App-Texte, Kamera-Hinweis, `CFBundleLocalizations` (`project.yml:36`), Beispiel. Bis dahin sieht ein französisches iPhone die App auf Deutsch, die Antworten der KI kommen aber auf Französisch. DE und EN sind vollständig. Schutztexte dabei fachlich gegenlesen lassen.

**N12 · Hilfe-Nummern in Österreich und der Schweiz falsch (Kern).** `Safety/Safety.swift` zeigt dort die deutschen Nummern: „0221 892031“ ohne Landesvorwahl und 0800 1110111. In Österreich ist die Telefonseelsorge unter [142](https://www.oesterreich.gv.at/themen/notfaelle_unfaelle_und_kriminalitaet/notrufnummern) erreichbar, in der Schweiz ist es die 143 (Fachwissen, nicht nachgeschlagen). Der Knopf „Hilfe-Adressen“ ist gerade für Menschen mit Essstörung da. Alle übrigen Länder außer Großbritannien bekommen US-Nummern. Betrifft alle Apps mit dieser Seite, auch auf hebc7k.
Lösung: je Land eigene Einträge, sonst nur eine Webseite ohne Telefonnummer.

### 3. Kleine Mängel
- **K1:** Wer bei einer KI-Schätzung nur Eiweiß oder Fett ändert, macht auch die Kohlenhydrate zur genauen Zahl „selbst eingetragen“ (`KetoComponents.swift:376`). „Gespart“ bleibt nach dem Ändern stehen.
- **K2:** Ein neues Budget bewertet alte Tage neu: sechs Tage mit je 45 g sind bei 20 g „0 von 6“, nach dem Wechsel auf 50 g „6 von 6“. Lösung: Budget je Tag merken.
- **K3:** Nach einem Flug rutschen Mahlzeiten auf einen anderen Tag (Wien nach New York: Frühstück um 3 Uhr zählt zum Vortag). Lösung: Kalendertag beim Eintragen speichern.
- **K4:** Der Fragebogen löscht beim erneuten Ausfüllen eigene Werte für Budget, Eiweiß und Fett und beginnt „Tag 1“ neu. Wer erst „schwanger“ und nach „Zurück“ „männlich“ wählt, behält den Schwangerschafts-Hinweis.
- **K5:** „Mitgeschickt werden nur …“ (Begrüßung) lässt Sprache, Land, Geräte-Kennung und freien Text aus. Die Datenschutzseite nennt Beschreibung, Korrektur und Land nicht und verweist auf „Profil“, der Reiter heißt „Ich“. Name und Anschrift fehlen noch (Inhaber).
- **K6:** Der Export enthält Kalorien auch bei Angabe einer Essstörung (`Models.swift:436`).
- **K7:** Die Anweisung sagt nichts zu Fotos, die nur eine Zutatenliste zeigen, zu „per serving“ in den USA und zu Allulose (steckt dort im Gesamtwert, zählt also zu hoch).
- **K8:** „Damit schlagen wir nur passende Tausch-Ideen vor“ prüft nur die KI, die App nicht; bei Nüssen heikel. Vegetarisch, vegan und Gluten fehlen zur Auswahl.
- **K9:** Schlägt das Speichern fehl, steht trotzdem „Eingetragen“ (`try? context.save()`).

### 4. Verlorene Funktionen und Tests
Nichts verloren: Beschreiben, Selbst-Eintragen, Tausch, Weglassen, Portion, Korrigieren, Verlauf, Etappen, Abzeichen, Export, Erinnerungen und Hilfe sind da. Tests wurden nicht abgeschwächt: Das Beispiel ist jetzt ein einzelnes Gericht, die Rechenregeln laufen weiter mit der Schale im Test; 12 App-Tests für Beispiel, Dose, Woche und Etikett kamen dazu. Es fehlen Tests zu N1–N9.

### 5. Vor dem Hochladen
Das Keto-Rezept auf hebc7k (`870de4ef4`) ist noch die alte Fassung ohne Unterscheidung EU/USA und ohne Nachrechnen; sie zieht Ballaststoffe auch bei EU-Etiketten ab und macht den Wert zu niedrig. Fassung 2 (besser schon mit N3 und N4) zuerst dorthin und veröffentlichen. Was gerade veröffentlicht ist, habe ich nicht abgefragt.

### 6. Nicht prüfbar
- Bau mit Xcode, Tests auf dem Mac, Oberfläche, Speicher (SwiftData), Kauf, Mitteilungen.
- Echte Lesung von Etiketten und Gerichten durch die KI, auch in anderen Sprachen.
- Ob „Heute“ nach Mitternacht umspringt, wenn die App offen bleibt; bei der Rückkehr am nächsten Tag spricht der Quelltext dafür.
- Fachliches Gegenlesen der Gesundheitstexte. Der halbe Abzug bei Maltit ist übliche Praxis, hier nicht mit einer Quelle belegt.
- **Wartet auf Fotos:** Begrüßung, Plan mit allen Hinweisen, Ergebnis (passt, wahrscheinlich, zu viel, Etikett), Heute leer/voll/drüber, Selbst-Eintragen, Bezahlseite, große Schrift, dunkel.
