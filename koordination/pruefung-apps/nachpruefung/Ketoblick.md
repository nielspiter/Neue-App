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

## 28.12., Funktion nach Lauf 1

Stand `33f0c32d8b541857cc123e571732ec00c834c9a4` gegen `fbc6c96bc`. Unabhängige Nachprüfung, Bericht des Bauers als Behauptung behandelt.

**Urteil: am Quelltext bestanden.** Kein schwerer, kein mittlerer Mangel. **Offen:** Bau und Tests auf dem Mac. Lauf 52216022399: „Übersetzungen und Proxy“ grün, „Kern-Tests“ und „App bauen“ in der Warteschlange; Fotos 52215765886 warten. Oberfläche, `NachpruefungTests` und Kern-Tests sind damit noch nirgends übersetzt.

**Kern-Commit `b2a1e7da4` (Hilfe-Nummern): übernehmen ja.** Einzelheiten in Abschnitt 3.

### 1. Selbst gerechnet
- Linux, echte Quelldateien (`Models`, `KetoPlan`, `KetoCheck`, `LabelMath`): `LogicTests` 26 von 26 ohne Fehler (mit Ersatz für XCTest).
- 400 eigene Zufallstagebücher, 14.000 Tage, acht Zeitzonen, mit Nachtragen, Verschieben, Löschen, Wiederholen: 0 Abweichungen bei Summe, Stufe, Serie und Tagen im Budget.
- 30.000 zufällige KI-Antworten gegen eine eigene Rechnung: 0 Abweichungen. Bei keinem der 1.632 Urteile „passt“ oder „wahrscheinlich“ war ein Etikett unlesbar, die Soßenfrage offen oder die Grenze überschritten.
- `keto.test.ts` 12 von 12. Acht Sprachen: je 433 Texte, gleiche Schlüssel, gleiche Platzhalter. Hinweise zu SGLT2, Schwangerschaft und Essstörung in allen acht gelesen: Inhalt gleich.

### 2. Alte Mängel
| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 | behoben | Beispiel nur mit Startargument `shotScan`; ohne Adresse „Zurzeit nicht möglich“ (`Support.swift`, `RootView.scanPage`) |
| N2 | behoben | `EntrySession`: beschriebene Mahlzeit führt zurück zum Satz, nie in die Kamera, auch bei Fehler und Abbruch |
| N3 | behoben | unlesbar, unsichere Zahl und geratene Menge ergeben „Noch unklar“; fehlt der gedruckte Wert bei geschätzten Kohlenhydraten, gilt das Etikett als unlesbar. Rest: K10 |
| N4 | behoben | Maltit 26/23 ergibt 14,5 g; App und Rezept rechnen gleich |
| N5 | behoben | nichts vorgewählt, ohne Antwort kein „passt“ |
| N6 | behoben | eigene Frage zu „-gliflozin“ bei jedem Grund; Ja und „weiß nicht“ warnen vor Ketoazidose und nennen Notfall-Zeichen; Nierenfrage, dann kein Eiweiß-Richtwert. Siehe K11 |
| N7 | behoben | schwanger oder stillend: keine Grenze, kein Urteil, keine Tausche, keine Serien; auch bei Geschlecht „andere“ und nach erneutem Fragebogen |
| N8 | behoben | alter Satz weg; mit Schutz-Angabe kein Rat zum Weglassen oder zur halben Portion; bei Essstörung keine Kalorien (auch im Export), Serien oder Abzeichen |
| N9 | behoben | Komma und Punkt, „<0,5“ zählt 0,5, je 100 g nur mit Menge, Zuckeralkohole. Rest: K12 |
| N10 | behoben | C617.1, CA92.1, Fotos, Geräte-Kennung, freier Text |
| N11 | behoben | acht Sprachen samt Kamera-Hinweis, `project.yml`, Beispiel, Datenschutzseite |
| N12 | behoben | Abschnitt 3 |
| K1 bis K7, K9 | behoben | gelesen, K1 bis K4 und K6 zusätzlich gerechnet |
| K8 | überwiegend | vegetarisch, vegan, Gluten da; das iPhone filtert mit. Lücken: K13 |

**Tests:** `KetoblickTests` und `DataSheetTests` unverändert. In `keto.test.ts` wurde eine alte Erwartung ersetzt (Zuckeralkohole ganz abziehen): richtig, das war Mangel N4. Nichts abgeschwächt. Neu: 26 Logik-Tests, `NachpruefungTests`, 6 Proxy-Tests, Kern-Test.
**Typfehler:** in den neuen Ansichten und `NachpruefungTests` beim Lesen keine gefunden. Das ersetzt den Bau nicht.

### 3. Kern-Commit `b2a1e7da4`
- **Region statt Sprache:** ja (`Locale.current.region`). **Unbekannt, leer oder ohne Eintrag** (ES, NL, CA, AU): nur findahelpline.com, nie eine fremde Nummer. **Region während der Laufzeit geändert:** Die Liste wird bei jedem Zeichnen neu gelesen, stimmt also spätestens beim nächsten Öffnen.
- **Wählbar:** Leerzeichen fallen weg, „+“ bleibt; Kurznummern 106, 107, 142, 143, 988 und 116123 bleiben ganz.
- **Übernahme:** Aufruf unverändert (gleicher Standardwert), keine App ruft die Liste mit eigenen Angaben auf. Der Kern-Test muss auf dem Mac noch laufen.

| Land | Nummer | Unabhängig bestätigt (nur Suchauszug, nicht angerufen) |
|---|---|---|
| DE | 0221 892031; 0800 1110111 | Bundesgesundheitsministerium; Familienportal des Bundes |
| AT | 0800 201120; 142 | Sozialministerium, Stadt Wien; gesundheit.gv.at |
| CH | 143 | ch.ch, 143.ch. AES ohne Nummer: nur ältere Unterlagen nennen aes.ch, heutiger Stand der Seite nicht bestätigt |
| FR | 09 69 325 900 | Kampagne 2023 auf handicap.fr, findahelpline |
| IT | 800 180 969 | La Nazione, Avvenire, findahelpline |
| BE | 106; 107 | Polizei Belgien, Jahresbericht Télé-Accueil 2024 |
| PL | 116 123 | gov.pl (Digitalministerium) |
| PT | 808 24 24 24, Taste 4 | RTP, Observador April 2026 |
| IE | 01 210 7906 | bodywhys.ie, spunout.ie |
| GB | 0808 801 0677 | Oxford Health (Juni 2026), Councils |
| US | 888 375 7767; 988 | womenshealth.gov. 988 nicht eigens gesucht (stand schon vorher im Kern) |

Keine falsche Nummer gefunden. Kleine Textpunkte, kein Hindernis für die Übernahme:
- **KK1:** 106/107 (BE), 142 (AT) und 143 (CH) stehen unter „Hilfe bei Essstörungen“, ohne dass dort steht, dass es allgemeine Krisentelefone sind; ebenso schon vorher die TelefonSeelsorge. PL, PT und 988 sagen es. Lösung: „Allgemeines Sorgentelefon, rund um die Uhr …“.
- **KK2:** Oben steht „Diese Stellen helfen kostenlos“. 143 kostet laut ch.ch 20 bis 70 Rappen; 0221 (DE) zum Ortstarif. Für 09 69 (FR), 01 (IE) und 808 (PT) ist „kostenlos“ nicht belegt. Lösung: „kostenlos“ nur bei der jeweiligen Stelle nennen.
- **KK3:** Mehrere Stellen haben feste Zeiten (AT Montag bis Donnerstag 12 bis 17 Uhr, FR vier Tage 16 bis 18 Uhr). Ein Satz „nicht rund um die Uhr“ hilft.
- **KK4 (älter):** Bei US-Region mit deutscher App steht „Notfall 112“ statt 911.

### 4. Neue kleine Mängel
- **K10 · Widersprüchliches Etikett wird 0 g:** Liest die KI 2,6 statt 26 g bei 23 g Maltit, zeigt die App „0 g, vom Etikett“ und „Das passt rein“; ebenso USA 5 g mit 12 g Ballaststoffen, und wenn die KI einen fehlenden Wert als „gelesen, 0“ meldet. Selten (braucht einen Lesefehler bei hoher Sicherheit). `LabelValues.isPlausible` gibt es, `KetoAnalysis.checked()` nutzt es nicht. Lösung: nicht stimmig heißt unlesbar; gelesene 0 g kurz nachfragen, wenn die Kalorien nicht durch Eiweiß und Fett erklärt sind. Test: die drei Fälle.
- **K11 · SGLT2-Hemmer und Insulin, Empfehlung:** Die Warnung ist klar, daneben laufen aber 20-g-Grenze, Abnehm-Defizit und Serien weiter („Kein Keto ohne deine Praxis“ und zugleich Abzeichen dafür). War nicht Teil von N6. Lösung: bei SGLT2 mindestens kein Defizit und keine Serien. Das sollte die fachliche Gegenlesung mitentscheiden.
- **K12:** Bei „je Portion“ von Hand fehlt die Zahl der Portionen; wer zwei isst, muss selbst verdoppeln.
- **K13:** Der Tausch-Filter auf dem iPhone kennt nicht: Tzatziki, Emmentaler, Brie, Raclette (Milch); Satay (Nüsse); Toast, Baguette, Pizza (Gluten); Serrano, Mortadella (Schwein, vegetarisch); Calamari, Sushi (Fisch). Die KI bekommt die Liste weiterhin.
- **K14:** Meldet die KI „Essen“ ohne Bestandteile, zeigt die App 0 g und „passt“. Sehr selten. Lösung: wie „nicht erkannt“ behandeln.

### 5. Verlorene Funktionen
Keine. Budget und Stufe sind in Schwangerschaft und Stillzeit bewusst ausgeblendet.

### 6. Vor dem Hochladen und nicht prüfbar
- Rezept Fassung 3 vor der App veröffentlichen.
- Nicht prüfbar: Bau, Oberfläche, Speicher, Kauf, echte Lesung durch die KI. Gesundheitstexte fachlich gegenlesen lassen.
- **Wartet auf Fotos:** „Noch unklar“ (Soße, Menge, Etikett), Etikett nicht lesbar, Plan mit allen Hinweisen, Tagebuch ohne Grenze, Selbst eintragen je 100 g, große Schrift, lange Texte in FR, NL und PL.

## 28.12., Funktion nach Lauf 2

Stand `d8cc7003d804c4ed55652c83338b1632ecfb9c67` gegen `33f0c32d8`. Unabhängige Nachprüfung, nur die Änderungen.

**Urteil:** K10 bis K14 und die Textpunkte KK1 bis KK4 sind am Quelltext behoben. **Ein mittlerer Punkt bleibt offen (M1):** die strenge Grenze bei SGLT2-Hemmern und Insulin. Er war nicht Auftrag von Lauf 2 und stand bisher nur als Empfehlung unter K11; auf Nachfrage jetzt eigens eingestuft.
**Laufstand offen:** 52218611137 („Übersetzungen und Proxy“ grün, „Kern-Tests“ und „App bauen“ in der Warteschlange), Fotos 52218680323 warten. Oberfläche und Kern-Tests sind noch nirgends für iOS übersetzt.

### 1. Kern-Commit `e8c1ea99c` (Notruf nach Region): übernehmen ja
Zusammen mit `b2a1e7da4`, in dieser Reihenfolge. Keine falsche Nummer gefunden.

| Region | App zeigt | Unabhängig bestätigt (nur Suchauszug, nicht angerufen) |
|---|---|---|
| US | 911 | Intrado |
| CA | 911 | CRTC (Aufsicht), Rogers. In Teilen von Nunavut gibt es 911 nicht |
| GB | 999 oder 112 | dublin.ie, EENA (112 im Vereinigten Königreich) |
| IE | 112 oder 999 | gov.ie |
| CH | 144 oder 112 | Kantonspolizei Thurgau, TCS (144); ch.ch (112, geht an die Polizei) |
| EU-Länder, IS, LI | 112 | EU-Kommission, Regierungen der Niederlande und Lettlands. Als Gruppe bestätigt, nicht jedes Land einzeln |
| NO | 112 | erreichbar, ist dort aber die Polizei; der Rettungsdienst hat **113** (Gemeinde Halden, Norsk Luftambulanse) |
| 988 (US) | Krisentelefon, rund um die Uhr | SAMHSA, NAMI, Bundesstaaten Massachusetts und North Carolina: Anruf, Text, Chat, kostenlos |

- **Ohne Eintrag oder ohne Region:** Satz ohne Nummer („Notrufnummer des Landes, in dem du gerade bist“), nie eine geratene. Der Kern-Test geht dafür alle ISO-Regionen durch.
- Region statt Sprache; der Satz wird bei jedem Zeichnen neu gebildet. Platzhalter in allen acht Sprachen richtig. Keine App verwendet den alten Text-Schlüssel selbst.
- **KK5 (klein):** Norwegen „113 oder 112“, wie bei der Schweiz. Eine Zeile, kein Hindernis.

### 2. K10 bis K14
| Punkt | Ergebnis | Beleg |
|---|---|---|
| K10 | behoben | 2,6 g bei 23 g Maltit und USA 5 g bei 12 g Ballaststoffen: „Bitte prüfen“, kein Eintrag, zählt nicht. „0 g gelesen“ mit unerklärten Kalorien fragt nach |
| K11 | wie beauftragt behoben | kein Defizit, keine Serien und Abzeichen bei „Ja“ und „weiß nicht“; auch kein Lob. Rest: M1 |
| K12 | behoben | Zahl der Portionen, auch 0,5, gilt für Eiweiß und Fett |
| K13 | behoben | alle genannten Wörter fallen weg (selbst nachgerechnet); „Gyros“ fehlt noch bei vegetarisch |
| K14 | behoben | ohne Bestandteile oder alles abgewählt: keine Angabe, nicht eintragbar |

**Selbst gerechnet:** `LogicTests` 30 von 30; 14.000 Tage aus 400 Zufallstagebüchern 0 Abweichungen; 30.000 zufällige KI-Antworten 0 Abweichungen, 1.213 sichere Urteile, keines mit offenem Punkt. `check_strings.py` ohne Fehler.

**Fragt K10 bei echten 0 g zu oft? Nein.** Gerechnet mit üblichen Nährwerten und gerundeten Portionen: Öl (auch mit 91 g Fett je 100 g), Butter, Hähnchen, Steak, Hackfleisch, Lachs, Thunfisch, Garnelen, Eier, Speck, Salami, Käse, Gelatine, Brühe, Essig, Wasser, Cola zero und schwarzer Kaffee fragen nie.
- **K15 (klein):** Schnaps (Wodka, Gin, Whisky ab 20 ml) und trockener Wein mit gelesenen 0 g fragen immer, weil Alkohol Kalorien hat. Ein Tipp auf „Ja, stimmt“ genügt; ein Etikett mit Nährwerten ist dort selten.
- **Was die Nachfrage nicht fängt:** kleine Mengen, wenn der Kohlenhydrat-Wert fehlt (15 g Ketchup, 100 g Joghurt, 30 g Mandeln, 100 g Frischkäse). In diesen Proben höchstens 6 g. Schokolade, Brot, Bier, Cola, 200 ml Milch werden gefragt. Schwelle vertretbar.
- **K16 (klein):** US-Etiketten sind auf ganze Gramm gerundet. Bei Riegeln mit fast nur Ballaststoffen, Erythrit und Allulose kann die Summe 1 g darüber liegen: in 20.000 erfundenen Riegeln mit 0 bis 4 g Rest knapp 1 % fälschlich „Bitte prüfen“. Von Hand geht es dann auch nicht: „Sichern“ bleibt ohne Erklärung grau. Lösung: bei „USA“ 2 g Spielraum je Portion, und im Blatt den Grund nennen.

**Ersetzte Test-Erwartung:** `testNoAdviceToEatLessWithACaution` verlangte Serien bei Medikamenten. Das Entfernen ist richtig, weil K11 das Gegenteil festlegt; `testRiskyMedicationSwitchesOffDeficitAndRewards` prüft es für beide Fragen und beide Antworten. Nichts abgeschwächt.
**Typfehler:** beim Lesen keine gefunden. **Verlorene Funktionen:** Wer nur Blutdruckmittel nimmt, verliert Defizit und Abzeichen; bewusst und in der App erklärt.

### 3. M1 (mittel) · Strengste Grenze bei SGLT2-Hemmern und Insulin
**Ablauf:** Größe 20 g wählen, dann bei „-gliflozin“ oder Diabetes „Ja“. Die App warnt „Kein Keto ohne deine Arztpraxis“, setzt aber 20 g als Tagesgrenze, lässt im Profil 15 g zu, sagt „Das passt rein“ und schlägt Tausche mit weniger Kohlenhydraten vor. Betrifft diese Nutzer täglich.
**Warum mittel:** Die Warnung ist klar, die Rechnung daneben leitet zum Gegenteil an. Bei SGLT2-Hemmern raten Autoren von Fallberichten, Keto ganz zu meiden; belegt sind Fälle von Ketoazidose, keine kontrollierten Studien ([PMC7924151](https://pmc.ncbi.nlm.nih.gov/articles/PMC7924151)). Bei Insulin droht Unterzuckerung, wenn die Dosis nicht angepasst wird ([Cleveland Clinic](https://consultqd.clevelandclinic.org/ketogenic-diets-in-the-management-of-type-1-diabetes-safe-or-safety-concern/)). Quellen nur als Suchauszug gelesen.
**Antwort: Nein, nicht ohne Weiteres wählbar lassen.** Vorsichtige Lösung bis zur fachlichen Entscheidung:
1. **SGLT2-Hemmer, „Ja“ oder „weiß nicht“:** wie in der Schwangerschaft keine Grenze, kein Urteil, keine Tausche, nur Tagebuch. Die Technik dafür gibt es (`KetoPlan.limit`). Der Hinweistext muss dazu passen.
2. **Insulin:** eigene Frage (Insulin oder Tabletten, die Unterzuckerung auslösen können), getrennt vom Blutdruck. Bei „Ja“ oder „weiß nicht“ ebenfalls Tagebuch ohne Grenze. Eine Grenze erst, wenn die Person den mit der Praxis vereinbarten Wert selbst einträgt; die App schlägt keinen vor.
3. **Nur Blutdruckmittel:** Grenze darf bleiben, Hinweis bleibt; Defizit und Abzeichen könnten zurückkommen.
Test: SGLT2 „Ja“ und „weiß nicht“ mit Stufe „streng“ ergeben keine Grenze und nie „Das passt rein“, auch nach erneutem Fragebogen und mit eigenem Budget 15 g.
Die Fachperson entscheidet endgültig, auch ob ein selbst eingetragener Praxis-Wert erlaubt ist. Vor der Einreichung klären.

### 4. Offen
- Mac-Läufe und Fotos (siehe oben), Kern-Tests auf iOS, echte Lesung durch die KI, fachliches Gegenlesen der Gesundheitssätze.
- Rezept Fassung 3 vor der App veröffentlichen.
- **Wartet auf Fotos:** `21-etikett-widerspruch`, `41-widerspruch-dunkel`, `25-verlauf-hinweise`, dazu die Liste aus Lauf 1.

## 28.12., Funktion nach Lauf 3

Stand `eb01c098b0d16885d1dd136d457f760f25c802da` gegen `d8cc7003d`. Unabhängige Nachprüfung: M1, KK5, K15, K16, Gyros, geänderte Tests, neue Fehler.

**Urteil:** M1 ist in Plan, Ergebnis, „Heute“, Verlauf, Profil, KI-Anfrage und Export behoben, auch für alte Angaben. KK5, K15, K16 und Gyros sind behoben. **Zwei mittlere Punkte bleiben (M2, M3), beide sind kleine Text-Änderungen.**
**Laufstand offen:** 52220585648 („Übersetzungen und Proxy“ grün, „Kern-Tests“ und „App bauen“ in der Warteschlange), Fotos 52220588310 warten. Neue Ansichten sind noch nirgends für iOS übersetzt.

### 1. Kern-Commit `62617f06e` (Norwegen): übernehmen ja
Nach `b2a1e7da4` und `e8c1ea99c`. Nur Norwegen ändert sich: „113 oder 112“. 113 ist der Rettungsdienst, 112 die Polizei (Gemeinde Halden, Norsk Luftambulanse; Suchauszug). Der Test prüft Nummern und Satz in acht Sprachen, alle übrigen Regionen bleiben gleich.

### 2. M1: Kann bei SGLT2 „Ja“ oder „weiß nicht“ noch etwas erscheinen?
**Selbst gerechnet, mit dem echten Speicher `PlanStore`:** jede der 27 Antwort-Kombinationen, danach Wechsel zu jeder anderen, mit und ohne Praxis-Wert, immer mit eigenem Budget 15 g, jeweils auch nach Neustart: 5.832 Fälle, 0 Abweichungen.

| Ort | Ergebnis |
|---|---|
| Plan, letzte Seite, Profil, „Heute“, Ergebnis | keine Grenze, kein Urteil, kein Tausch, keine Richtwerte |
| Verlauf und Monat | auch frühere Tage ohne Grenze und ohne „Durch Tauschen gespart“ |
| Etappen, Abzeichen, Lob | aus |
| Anfrage an die KI | weder Rest noch Stil. Kommt trotzdem ein Tausch zurück, fällt er weg |
| Alte Angaben, auch aus einer Sicherung des iPhones | alte Sammelfrage „Ja“ oder SGLT2 nie gefragt: nur Tagebuch, drei Fragen. Beides „Nein“: unverändert |
| Mitteilungen, Export | feste Texte ohne Grenze oder Urteil; Export ohne Grenze. Ein Widget gibt es nicht |
| **Bezahlseite** | **ja, siehe M2** |
| Größenwahl am Anfang | zeigt 20 bis 100 g, bevor nach Mitteln gefragt wird. Hinnehmbar, zählt danach nicht |
| Beim Auswerten | „Suche Low-Carb-Tausch …“ steht für alle da (klein, zu M2) |

**M2 (mittel) · Die Bezahlseite verspricht, was diese Nutzer nicht bekommen.** `KetoPaywall.swift` kennt den Plan nicht. Mit SGLT2-Hemmer, Insulin, „weiß nicht“ oder in der Schwangerschaft steht dort „Vorher wissen, ob es passt“, „mit Tausch-Ideen“ und das Beispiel Nudeln gegen Salat, „passt es“. Das betrifft jeden dieser Nutzer beim Kauf, ist eine falsche Aussage und widerspricht der Warnung davor. In der Schwangerschaft war das schon früher so; mir ist es erst jetzt aufgefallen.
Lösung: ohne Tausche eigener Satz („Mahlzeiten unbegrenzt fotografieren oder beschreiben, für dein Tagebuch“), eigener Titel, kein Tausch-Beispiel; Schritt „Suche Low-Carb-Tausch“ weglassen. Test: für jeden Plan mit `allowsSwaps == false` enthält kein Text der Bezahlseite „Tausch“ oder „passt“.

**M3 (mittel) · Kein Hinweis, dass die Zahlen nicht für die Insulin-Dosis taugen.** Die App bietet Menschen mit Insulin jetzt ausdrücklich ein Tagebuch in Gramm an. Viele berechnen ihre Dosis aus Kohlenhydraten. Fotowerte sind Schätzungen, und „netto“ zieht Erythrit ganz und andere mehrwertige Alkohole halb ab. In keinem deutschen Text steht, dass man danach nicht spritzen darf; nur „kein Rat bei Diabetes-Medikamenten“.
Lösung: ein Satz bei `care.insulin` und unter dem Ergebnis bei Insulin: „Berechne deine Insulin-Dosis nie mit Werten aus Ketoblick.“ Test: Satz in acht Sprachen vorhanden, Ergebnis zeigt ihn bei Insulin „Ja“ und „weiß nicht“.

### 3. Praxis-Wert bei Insulin (20 bis 400 g)
- **Herkunft:** verständlich. Überschrift „Mit der Praxis vereinbarte Grenze“, Hinweis „Trag nur einen Wert ein, den du mit deiner Praxis vereinbart hast. Ketoblick schlägt keinen vor“, im Plan „Mit deiner Praxis vereinbart“. In allen acht Sprachen gleich.
- **Untergrenze 20 g (K18, klein, fachlich offen):** Als Eingabegrenze vertretbar, aber 20 g ist genau die strengste Keto-Stufe. 20 bis 50 g am Tag gelten als sehr wenig ([PMC10937533](https://pmc.ncbi.nlm.nih.gov/articles/PMC10937533/table/T2), Suchauszug). Wer die Stufe ohne Praxis will, tippt sie einfach ein. Vorsichtige Lösung: unter 50 g eine Rückfrage „Hat deine Praxis genau diesen Wert mit dir vereinbart?“ mit „Ja, vereinbart“ und „Abbrechen“.
- „Netto“ steht im Feld, aber nicht im Hinweis. Praxen nennen oft Kohlenhydrate insgesamt; ein halber Satz dazu hilft (klein).
- Danach gilt für frühere Tage im Speicher wieder die alte Grenze, etwa 20 g. Zahl und Farbe zeigt der Verlauf bei Insulin nicht (klein).

### 4. Metformin und andere Gruppen
- **Sulfonylharnstoffe und Glinide:** mit Wirkstoffnamen genannt, in Ordnung. In den USA fehlt „glyburide“ (klein).
- **Metformin allein:** laut Übersichtsarbeit kein Unterzucker-Risiko ([PubMed 34434951](https://pubmed.ncbi.nlm.nih.gov/34434951/), Suchauszug). „Nein“ ist also richtig. Unsichere wählen „weiß nicht“ und bekommen nur das Tagebuch: vorsichtig, kostet sie aber Grenze und Tausche.
- **GLP-1-Spritzen:** ebenfalls geringes Risiko, dazu nur eine schwache Quelle. Keine gefährliche Lücke, solange Insulin und Sulfonylharnstoffe eigens gefragt sind.
- **K19 (klein, fachlich entscheiden):** Wer ein anderes Diabetes-Mittel nimmt und „Nein“ sagt, sieht keinen Hinweis mehr; vorher schon. Lösung: in der Frage Metformin und GLP-1-Spritzen nennen und einen kurzen Hinweis zeigen („Sprich vor Keto mit deiner Praxis“), ohne Grenze oder Tausche zu sperren.
- **K20 (klein):** Kombi-Mittel. Wer Synjardy oder Xigduo nimmt, denkt leicht „ich nehme Metformin“. Die Liste nennt Xigduo in den USA, Kanada, Großbritannien und Spanien nicht, Synjardy nirgends. Lösung: „auch in Kombi-Mitteln mit Metformin, zum Beispiel Xigduo oder Synjardy“, je Land prüfen.
- **K21 (klein):** Neues Mittel später: Die drei Fragen sind nur über den ganzen Fragebogen erreichbar. Lösung: Zeile „Medikamente“ im Profil, das Blatt `MedsSheet` gibt es schon.

### 5. Übrige Punkte
| Punkt | Ergebnis |
|---|---|
| K15 | behoben: Schnaps und trockener Wein fragen nicht mehr. Sekt und Champagner „brut“, Ouzo und Markennamen fragen weiter, ein Tipp genügt. „Brot mit Korn“ oder „Marzipan Rum“ mit fälschlich gelesenen 0 g würden nicht mehr gefragt; sehr selten (klein) |
| K16 | behoben: von 20.000 gerundeten US-Riegeln 0 fälschlich „Bitte prüfen“ (vorher knapp 1 %). Echte Widersprüche bleiben erkannt. „Speichern“ nennt immer den Grund |
| Gyros | behoben, auch Döner, Kebab, Shawarma, Souvlaki |

**Geänderte Tests:** nichts abgeschwächt. SGLT2 und Insulin verlangen jetzt keine Grenze statt einer; das ist M1. Blutdruckmittel allein wieder mit Defizit und Abzeichen, wie empfohlen. Umstellung auf die drei Fragen sachlich nötig.
**Selbst gelaufen (Linux):** `LogicTests` 36 von 36; 14.000 Tage und 30.000 zufällige KI-Antworten 0 Abweichungen; `check_strings.py` „Übersetzungen OK“.
**Typfehler:** neue Ansichten gelesen, keine gefunden; das Muster `a < b, c > (…)` kommt in App und Tests nicht vor.

**Nutzen für die übrigen (ABLAUF Nr. 27):** unverändert für alle ohne diese Mittel. Wer nur Blutdruckmittel nimmt, bekommt Defizit, Serien und Abzeichen zurück. Mit SGLT2 oder Insulin bleiben Foto-Auswertung, Nährwerte je Bestandteil, Tagebuch, Verlauf und Export; Grenze, Urteil und Tausche fehlen absichtlich.

### 6. Offen
- M2 und M3 vor der Einreichung. Fachperson: Praxis-Wert und Untergrenze, Hinweis bei anderen Diabetes-Mitteln, alle neuen Gesundheitssätze in acht Sprachen, Handelsnamen je Land.
- Mac-Läufe, Kern-Tests auf iOS, echte Lesung durch die KI.
- **Wartet auf Fotos:** `24-fragebogen-insulin`, `24-fragebogen-blutdruck`, `23-selbst-eintragen-widerspruch`, alle mit `27-`, dazu die Listen aus Lauf 1 und 2.

## 28.12., Funktion nach Lauf 4

Stand `190018873b09cbcab08c4ba50f3324b7181813e3` gegen `eb01c098b`. Unabhängige Nachprüfung: M2, M3, K18 bis K21, geänderte Tests, neue Fehler.

**Urteil: am Quelltext bestanden. Kein schwerer und kein mittlerer Mangel offen**, fünf kleine (K22 bis K26). M2, K18, K19 und K21 sind behoben, M3 an den wichtigen Stellen, K20 mit einer Lücke in der Schweiz.
**Laufstand offen:** 52258982712 („Übersetzungen und Proxy“ grün, „Kern-Tests“ und „App bauen“ in der Warteschlange), Fotos 52258988212 in der Warteschlange. Die Oberfläche ist weiter noch nie für iOS übersetzt.

### 1. Jede Antwort an jedem Ort
**Selbst gerechnet, mit dem echten Speicher:** alle Antworten (SGLT2 3 x Insulin 4 x Blutdruck 3 x Schwangerschaft 2), danach unter „Ich“ auf jede andere geändert, mit und ohne gespeicherten Fragebogen, jeweils auch nach Neustart: 15.552 Prüfungen, 0 Abweichungen. Die Orte in der Oberfläche habe ich am Quelltext gelesen.

| Ort | Rat zu weniger Kohlenhydraten bei SGLT2, Insulin, „weiß nicht“, Schwangerschaft? | Dosis-Satz bei Insulin und „weiß nicht“ |
|---|---|---|
| Heute | nein | ja, in der Karte unter der Dose, dauerhaft |
| Ergebnis | nein, Tausche fallen weg | ja, gleich unter dem Wert |
| Plan (nach dem Fragebogen) | nein | ja |
| Tagebuch und Monat | nein | **nein (K22)** |
| Gerichte: „Noch einmal eintragen“ | nein | steht auf derselben Seite („Heute“) |
| Selbst eintragen | nein | **nein (K22)** |
| Ich | nein | nein; dort stehen nur Grenze und Angaben |
| Mitteilungen | nein, feste Texte | nicht nötig, sie nennen keine Werte |
| Teilen (Tabelle) | nein, keine Grenze. Die Spalte `carbs_saved_g` bleibt | **nein (K22)** |
| Bezahlseite, Schritte beim Auswerten | nein (M2 behoben) | nicht nötig |

Mit einem Praxis-Wert bei Insulin gibt es wie vorgesehen Grenze und Urteil, aber keine Tausche.

- **K22 (klein):** „Selbst eintragen“ rechnet aus dem Etikett einen genauen Netto-Wert und zieht dabei mehrwertige Alkohole ab. Gerade dort liegt es nahe, die Dosis abzulesen. Lösung: `care.dose` auch in diesem Blatt zeigen, wenn `showsDoseWarning` gilt; in der Tabelle steht je Zeile schon „estimate“ und die Spanne.
- **K23 (klein):** Die Seite „Etappen“ prüft nicht selbst, ob es Belohnungen gibt. Steht sie im Verlauf offen und die Person stellt unter „Ich“ auf SGLT2 um, bleiben Etappen und Abzeichen dort sichtbar, bis sie zurückgeht. Lösung: Seite schließen, sobald `showsRewards` falsch wird.

### 2. K19: anderes Mittel gegen Diabetes
**Die Einordnung stimmt.** Allein genommen haben Insulin, Sulfonylharnstoffe und Glinide ein hohes Risiko für Unterzucker; Metformin, GLP-1-Spritzen, DPP-4-Hemmer und Pioglitazon ein geringes (MSD Manual, [PMC5551637](https://pmc.ncbi.nlm.nih.gov/articles/PMC5551637), Suchauszug). „Anderes Mittel“ zeigt den Hinweis, sperrt aber nichts.
- **K24 (klein):** Es gibt Spritzen, die Insulin und GLP-1 zugleich enthalten (Suliqua, in den USA Soliqua, und Xultophy). Wer sie für „meine GLP-1-Spritze“ hält, wählt „anderes Mittel“ und bekommt Grenze und Tausche, aber keinen Dosis-Satz. „Kombi-Mittel damit zählen auch“ steht da, ohne Namen. Selten, die Folge wäre aber ernst. Lösung: beide Namen in der Insulin-Frage nennen.
- **Früher „Nein“, nicht neu gefragt:** Trifft kaum jemanden. Die alte Sammelfrage nannte ausdrücklich Diabetes; wer dort „Nein“ sagte, nimmt auch kein Metformin. Nur die Fassung aus Lauf 3 ließ Metformin als „Nein“ durch, und die wurde nie für iOS gebaut. Einen Hinweis auf eine veröffentlichte Fassung von Ketoblick habe ich im Repo nicht gefunden. Ob ältere TestFlight-Fassungen von Sammelzweigen Ketoblick enthielten, habe ich nicht geprüft; dort gab es höchstens die Sammelfrage, und die ist abgedeckt.

### 3. K20: Handelsnamen (Stichprobe, nur Suchauszüge)
| Land | App zeigt als Kombi-Mittel | Befund |
|---|---|---|
| CH | Xigduo, Synjardy | **Lücke:** Empagliflozin mit Metformin heißt dort **Jardiance Met** (Swissmedic, ch.oddb.org) |
| PL | Xigduo, Synjardy | beide geführt (doz.pl, mp.pl); dazu fehlt **Diaflix Combo**, laut doz.pl in vielen Apotheken |
| PT | Xigduo, Synjardy | Forxiga und Xigduo belegt (Infarmed 2017), Synjardy nicht bestätigt |
| AT | Xigduo, Synjardy | Synjardy belegt (medikamio, 2023), Xigduo nicht bestätigt |

- **K25 (klein):** Jardiance Met (CH) und Diaflix Combo (PL) ergänzen. Es bleibt klein, weil die Frage nach dem Wirkstoff auf „-gliflozin“ fragt, der auf jeder Packung steht, auch bei Nachahmer-Mitteln.
- Kombi-Mittel ohne Metformin (Glyxambi) sind nicht genannt; „auch in anderen Kombi-Mitteln“ würde reichen.

### 4. K21: spätere Änderung
Wirkt sofort in Plan, „Heute“, Verlauf (auch frühere Tage), Profil, nächster Auswertung, KI-Anfrage und Bezahlseite, weil alle denselben Plan lesen. Ausnahme ist K23.
- **Geplante Mitteilungen** müssen sich nicht ändern: feste Texte ohne Grenze, Urteil oder Tausch.
- **Gespeicherte Mahlzeiten** enthalten kein Urteil; es wird jedes Mal neu gerechnet. Verdiente Abzeichen bleiben gespeichert, werden aber ausgeblendet.
- „Weiß nicht“ wird beim Öffnen nie zu „Nein“. Eine offene Frage bleibt offen.

### 5. Übrige Punkte und Tests
- **M2 behoben:** bei allen Plänen ohne Tausche eigener Titel, eigener Satz und nur ein Gericht als Beispiel.
- **K18 behoben:** 20 bis 49 g fragen nach, ab 50 g nicht; 49,6 wird auf 50 gerundet und gilt ohne Rückfrage (unbedeutend).
- **Tests:** nichts abgeschwächt, der große Test ist von 256 auf 320 Kombinationen gewachsen. `LogicTests` 39 von 39 unter Linux, 14.000 Tage und 30.000 zufällige KI-Antworten ohne Abweichung, `check_strings.py` „Übersetzungen OK“.
- **Typfehler:** Schreibweise aller Swift-Dateien der App mit dem Compiler geprüft, 0 Fehler. Das ersetzt keinen Bau: Typen der Oberfläche sind damit nicht geprüft. Beim Lesen fiel nichts auf, das Muster `a < b, c > (…)` kommt nicht vor.

### 6. Nutzen (ABLAUF Nr. 27) und Texte
| Wer | Was die Person bekommt |
|---|---|
| ohne diese Mittel | alles wie bisher |
| Metformin, GLP-1, Blutdruckmittel | Grenze, Urteil, Tausche, Defizit, Etappen; dazu ein Hinweis. Kein Rat „weglassen“ oder „halbe Portion“, keine Tipps zu den ersten Tagen |
| Insulin | Foto-Auswertung, Tagebuch, Verlauf, Tabelle; mit Praxis-Wert auch Grenze und Urteil |
| SGLT2, „weiß nicht“, Schwangerschaft | Foto-Auswertung, Tagebuch, Verlauf, Tabelle |

Die Texte sind ruhig, ohne Vorwurf und nennen den Grund. **K26 (klein):** Die Erklärung zur Insulin-Frage ist mit sechs Sätzen lang, die wichtigste Anweisung steht in der Mitte. Lösung: den Satz „Ketoblick gibt keinen Rat …“ dort streichen, er steht schon im allgemeinen Hinweis.

### 7. Offen
- Beide Läufe, echte Lesung durch die KI, Rezept Fassung 3 vor der App veröffentlichen.
- Fachperson: neue Gesundheitssätze in acht Sprachen, Hinweis ohne Sperre bei Metformin und GLP-1, Schwelle 50 g, Handelsnamen je Land.
- **Wartet auf Fotos:** `27-bezahlseite-…` (4), `27-ergebnis-insulin`, `27-ergebnis-insulin-gross`, `27-heute-anderes-mittel`, `27-ich-rueckfrage`, dazu die Listen aus Lauf 1 bis 3.
