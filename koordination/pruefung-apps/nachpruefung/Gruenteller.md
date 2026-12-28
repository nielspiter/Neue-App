# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Tagesziele, Wochenbilanz, Nährstoffstufen und Satz-Erkennung mit dem echten Code unter Linux nachgerechnet. Kein iPhone, kein Mac, keine KI-Antwort.

| Stand | Commit | Beleg |
|---|---|---|
| Vor dem Umbau | `87f77365a926d7ddb6674c6b5d5f0b3766de8264` (29.11.) | 23 Tests |
| Letzter Stand mit grünen Tests laut Commit-Text | `3f6a849f1` (26.12., 06:22) | „40 Tests grün“, kein Lauf dazu bei GitHub gefunden |
| Geprüft | `7cb64544282d28d591f27ce037985616859430d0` (26.12., 16:45) | acht Commits später, **kein Prüflauf**; 51 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Gruenteller/Sources/` oder `Sources/Views/`. „alt“ = `87f77365a`. Eine ältere Aufgabenliste (`koordination/pruefung-apps/Gruenteller.md`) gibt es nicht.

**Urteil: nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren, Tests nicht abgeschwächt. Aber elf mittlere Mängel (G1 bis G11). Die meisten gab es schon vor dem Umbau.

## 1. Geprüft

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Wochenbilanz gegen eigene Zweitrechnung: 3000 Zufallstagebücher, vier Zeitzonen, dazu 6000 Änderungen (nachtragen, ändern, löschen) | bestanden, 0 Abweichungen; nur Mahlzeiten ohne Haken | Nutrition:273-332 |
| Haken für Ergänzungen in der Wochenbilanz | **nicht bestanden** | G1, G2 |
| Unbestätigte Mahlzeit zählt nicht | bestanden, gespeichert wird erst mit „Zur Woche hinzufügen“ | PlateResultView:435-455 |
| Heute zählt ab zwei Mahlzeiten, erster Tag sofort | bestanden | vier Tests |
| Tagesziele nach DGE | Jod 150, B12 4, Calcium 1000 und 1200 unter 19, Protein stimmen; Eisen veraltet, Schwangerschaft fehlt | G3, G4 |
| B12 nie „gut“ ohne Anreicherung oder Präparat | **nicht bestanden** | G5 |
| Jod aus Algen | KI darf Algen nicht vorschlagen (bestanden); Warnung beim Essen von Algen fehlt | G6 |
| Omega-3 | Pflanzenfett und EPA/DHA in einem Feld | K1 |
| Eisen ohne falsche Sicherheit | bestanden: Spanne, „geschätzt“, Vitamin-C-Hinweis, „zeigen nur Blutwerte“; Zielwert siehe G4 | Nutrition:37-53 |
| Mengen vom Foto als Schätzung | bestanden: Spannen, Jod und B12 immer „unsicher“ | Nutrition:430-452, zwei Tests |
| Vegan-Urteil | „Sieht vegan aus“, „Bitte prüfen“, „Enthält vermutlich Tierisches“, dazu „Zutatenliste bringt Gewissheit“; Honig und Gelatine in der KI-Anweisung | vegan.ts; Reste K2, K3 |
| Keine Diagnose | bestanden, Hinweis auf Woche, Ergebnis, Verlauf, Ich, Export | `disclaimer` |
| Kinder und Essstörung | bestanden: ab 16, gesperrt ohne Umweg; Kalorien nur auf Wunsch, kein Kalorienziel; Hilfe-Adressen in den Einstellungen | PlateQuestions:445-461, Recipe:55 |
| Bau ohne KI-Adresse | **nicht bestanden** | G7 |
| Was das iPhone verlässt | Datenblatt in APP.md vollständig, Test fängt Anfragen ab; Datenschutzseite widerspricht sich | G8 |
| `PrivacyInfo.xcprivacy` | **nicht bestanden** | G9 |
| Sprachen | nur Deutsch und Englisch, beide vollständig (`check_strings.py`: kein Fehler zu Grünteller; der Lauf endet mit Fehler nur wegen Restitu) | G10 |
| Erinnerung vor Ende des Gratis-Tests | bestanden, zwei Tage vorher | PlatePaywall:409, 458 |
| Alles löschen | bestanden: Teller, Haken, Liste, Ziele, Abzeichen, Erinnerungen | ProfileScreen:351-368 |

**Verglichen mit alt:** Foto, Eintragen ohne Foto, Zutat streichen, Menge, Ideen, Einkauf, Ergänzungen, Erinnerungen, Export, Abzeichen und Blutwerte-Schritt sind noch da. Weg sind nur die Zeile „im Schnitt fehlt … pro Tag“ und die Zahl der Teller auf der Woche (beides ohne Folgen). **Tests:** alle 23 alten vorhanden; einzige geänderte Erwartung ist der Name der ersten Zutat, weil das Beispiel gewechselt hat.

## 2. Mittlere Mängel

### G1: B12-Wochendosis vom Sonntag zählt ab Montag nicht mehr (alt)
- **Häufigkeit:** jede Woche bei allen, die der Erinnerung der App folgen. Sie kommt sonntags um 9 Uhr (ProfileScreen:324), die Woche beginnt in Deutschland am Montag.
- **Ablauf, nachgerechnet:** Dosis Sonntag, 10.1.; Montag bis Donnerstag volle Tage: B12 = 0,00, „noch Platz“. Die App schlägt dann ein B12-Präparat für die Einkaufsliste vor. Der Haken deckt stattdessen rückwirkend die Woche davor.
- **Ursache:** Dosis gilt je Kalenderwoche (Nutrition:317, Components:146-147, WeekView:204-205).
- **Lösung:** Eine Wochendosis deckt den Tag und die sechs Tage danach, an allen drei Stellen.
- **Test:** Dosis Sonntag, Mahlzeiten Montag bis Samstag: B12 „gut“; am achten Tag offen; Tage vor der ersten Dosis nicht gedeckt.

### G2: Ein Tag nur mit B12-Haken zählt als Tag ohne Essen (alt)
- **Häufigkeit:** oft; wer täglich B12 abhakt, aber nicht jeden Tag das Essen einträgt.
- **Ablauf, nachgerechnet:** Montag bis Donnerstag B12 abgehakt, volle Tage nur Montag und Mittwoch: Protein, Eisen, Calcium, Jod und Omega-3 fallen von 1,00 „gut“ auf 0,67 „etwas“. Darunter steht „Schnitt aus 3 erfassten Tagen“. Wer mehr abhakt, bekommt also falsche Lücken.
- **Ursache:** Nutrition:292 legt Mahlzeit-Tage und Haken-Tage zusammen.
- **Lösung:** Für Nährstoffe aus Essen nur Tage mit Mahlzeit; Haken-Tage nur für den Nährstoff der Ergänzung.
- **Test:** dieselbe Woche mit und ohne Haken: fünf Nährstoffe gleich, B12 verschieden.

### G3: Schwangerschaft und Stillzeit werden abgefragt, die Ziele bleiben zu niedrig (alt)
- **Ablauf, nachgerechnet:** Antwort „Ja“, 13,5 mg Eisen und 135 µg Jod am Tag: beide Felder „gut“. Die DGE nennt für Schwangere 27 mg Eisen, 220 µg Jod und 4,5 µg B12, für Stillende 16 mg, 230 µg und 5,5 µg. Eisen ist also bei der Hälfte des Richtwerts „gut“.
- Der Hinweis „Die Ziele sind die üblichen Werte für Erwachsene“ steht nur einmal nach dem Fragebogen (TargetsRevealView:30), danach nirgends, auch nicht unter „Ich“ oder auf der Woche.
- **Lösung:** Schwanger und stillend getrennt fragen und eigene Ziele setzen; oder in diesem Fall kein „gut“ zeigen, sondern dauerhaft „Bitte mit Arztpraxis oder Hebamme abstimmen“ auf Woche, Ergebnis und Ich. Dazu Hinweis auf DHA (K1).
- **Test:** `make` mit `pregnant=yes` liefert höhere Ziele, oder kein Feld wird „gut“ und der Satz steht auf der Woche.

### G4: Eisen-Richtwerte für Frauen sind veraltet (alt)
- **Heute im Code:** 15 mg, ab 51 Jahren 11 mg (Nutrition:177). Die App nennt DGE, ÖGE und SGE als Grundlage, „Stand Nov 2026“ laut SOLL.
- **DGE/ÖGE seit 2024 laut Ärzteblatt und gesundheit.gv.at:** 16 mg mit Regelblutung, 14 mg nach den Wechseljahren, Männer 11 mg. „Gut“ ab 90 % heißt bei Frauen ab 51 heute 9,9 mg, also 71 % von 14 mg. EFSA nennt nach den Wechseljahren 11 mg (aus Fachwissen, nicht nachgeschlagen).
- **Einschränkung:** Die DGE-Seite war aus dieser Umgebung nicht erreichbar. Vor dem Ändern am Original nachsehen.
- **Lösung:** Werte anpassen, Altersgrenze als Näherung benennen. „Divers oder keine Angabe“ (13 mg) auf den höheren Wert setzen.
- **Test:** Ziele für Frauen mit 30 und 60 Jahren. `testTargetsForWomanWithB12` hält heute die 15 fest.

### G5: B12 kann allein durch ein Foto „gut“ werden (alt)
- **Ablauf, nachgerechnet:** Meldet die KI 1,3 µg, zeigt der Teller B12 „gut“; mit 3,6 µg am Tag ist auch die Woche „gut“, ohne dass der Nutzer etwas angegeben hat. Die Anweisung erlaubt der KI, Pflanzendrink, Cerealien und Hefeflocken als „meist angereichert“ zu zählen (vegan.ts). Viele Drinks sind es nicht, Bio-Drinks in der Regel nicht.
- **Häufigkeit:** Haferbrei, Kaffee und Müsli mit Drink sind Alltag, meist reicht es dort zu „etwas“; „gut“ braucht mehrere solche Zutaten. SOLL.md nennt genau das als Sperrfehler 1.
- **Lösung:** B12 aus dem Foto auf dem Gerät nicht zählen, bis der Nutzer die Anreicherung bestätigt („Steht B12 auf der Packung?“). Ausnahme: Wert vom Etikett gelesen, als eigenes Feld der KI-Antwort. So zählt auch ein Drink auf dem Foto nicht doppelt, wenn man zusätzlich „Ein Glas Pflanzendrink“ antippt.
- **Test:** KI-Antwort mit B12 3,6 ohne Bestätigung: Teller und Woche nicht „gut“.

### G6: Algen: zu viel Jod erscheint als „gut“, ohne Warnung (alt)
- **Ablauf, nachgerechnet:** 2000 µg Jod aus einer Algenmahlzeit: Feld „gut“, kein Wort zur Menge. In den Texten der App kommen Meeresalgen nicht vor. „Ohne Foto“ kennt Nori, Wakame und Kombu nicht und sagt das auch nicht.
- **Warum wichtig:** Der Jodgehalt getrockneter Algen liegt laut Verbraucherzentrale zwischen 5 und 6000 mg je kg. Als Höchstmenge für Erwachsene nennt sie nach dem BfR 0,5 mg am Tag. Sushi, Wakame-Salat und Algen als „natürliches Jod“ sind bei veganer Ernährung verbreitet.
- **Lösung:** Algen in der KI-Antwort kennzeichnen, Jod daraus nicht als gedeckt zählen und am Ergebnis und im Jod-Blatt sagen: „Algen können sehr viel Jod enthalten. Nur Produkte mit Angabe des Jodgehalts, höchstens die Menge auf der Packung; bei Schilddrüsenerkrankung und in der Schwangerschaft vorher ärztlich klären.“ Ab 500 µg am Tag nie „gut“.
- **Test:** Teller mit 2000 µg Jod: Warnung statt „gut“; Satz „Sushi mit Nori“ löst den Hinweis aus.

### G7: Bau ohne KI-Adresse zeigt das Beispiel als Ergebnis des eigenen Fotos (alt)
- **Ablauf:** Eigenes Foto, nach 2,6 Sekunden „Bowl mit Falafel“ mit „Sieht vegan aus“. „Beispiel-Ergebnis (Demo)“ steht erst unter Teller und Ergänzungen (PlateResultView:136), „Zur Woche hinzufügen“ speichert es als eigene Mahlzeit, und ein Gratis-Foto ist verbraucht (ScanFlow:685).
- **Wie es dazu kommt:** GruentellerApp:13-14 gibt das Beispiel immer mit, `testflight.yml` warnt bei fehlender Adresse nur.
- **Lösung:** Beispiel nur bei Bildschirmfotos (`shotScan`, Testfassung) mitgeben. Sonst „Zurzeit nicht möglich, es wurde nichts verschickt“.
- **Test:** ohne Adresse: Fehlermeldung, Zähler unverändert, nichts gespeichert.

### G8: Datenschutzseite sagt über Ergänzungen das Gegenteil (alt)
- **Ort:** `docs/gruenteller/privacy.html`. Unter „Was mitgeschickt wird“ stehen knappe Nährstoffe und Ergänzungen, unter „Gesundheit“: Angaben zu Ergänzungen „bleiben deshalb ausschließlich auf deinem Gerät“. Verschickt werden sie bei jedem Foto (Recipe:76-77).
- Auch die Zustimmung nennt sie nicht: „Gesendet wird dein Foto“, unter „Mehr dazu“ nur „deine Angaben zum Foto“. Der Kern hat dafür `consentNote`, `PlateConsent` nutzt es nicht.
- **Lösung:** Satz berichtigen, beide Angaben in der Zustimmung sichtbar nennen. Noch besser: gar nicht senden und die Ideen auf dem Gerät sortieren.
- **Test:** Zustimmungstext nennt jedes Feld aus `allowedContext`.

### G9: `Resources/PrivacyInfo.xcprivacy` unvollständig (alt)
- **C617.1 fehlt**, obwohl der Kern Datei-Zeitstempel liest (ResultCache:40-65). Es steht nur CA92.1 darin; Muster ist GainPlate.
- **Geräte-Kennung fehlt**, wird aber mitgeschickt (AnalysisClient:136, `X-Device-Id`). Ebenso fehlen die Beschreibung (sonstige Nutzerinhalte) und Ergänzungen mit knappen Nährstoffen (Gesundheit).
- **Folge:** Apple kann den Bau beanstanden, die Angaben im Laden wären falsch.
- **Test:** Datei lesen, C617.1 und die vier Datenarten verlangen.

### G10: Sechs Sprachen fehlen (Bauaufgabe)
- App-Texte, Kamera-Hinweis und `CFBundleLocalizations` nur DE und EN. Es fehlen FR, ES, IT, PT, NL, PL. Der Kern hat alle acht.
- Mitziehen: Stichwörter der Satz-Erkennung (`QuickFoods`), Zahlwörter, Quellenangaben (DGE gilt nicht überall), Datenschutz- und Hilfeseite.

### G11: Am nächsten Morgen kann der Haken von gestern noch stehen (alt, am Gerät zu bestätigen)
- **Ablauf:** App abends offen gelassen, morgens zurückgeholt. Nirgends in der App wird beim Zurückkommen oder Tageswechsel neu gezeichnet (kein `scenePhase`, kein Tageswechsel-Signal). „B12 heute genommen“ und „Heute“ können vom Vortag stehen bleiben, bis sich etwas ändert.
- **Folge:** Jemand hält die Tablette für genommen. Auch die Essens-Erinnerung wird beim Zurückkommen nicht neu geplant (WeekView:74), obwohl der Kommentar in QuickFoods „bei jedem Öffnen“ sagt.
- **Lösung:** Tag als Zustand halten, bei `active` und Tageswechsel erneuern; Erinnerung daran hängen.
- **Test:** Uhr über Mitternacht stellen: Haken leer, „Heute“ leer, Erinnerung für den neuen Tag.

## 3. Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| K1 | „Leinöl, Walnüsse und Algenöl decken den Bedarf“ (`nut.omega3.why`). Leinöl liefert ALA, der Körper macht daraus nur wenig EPA und DHA; die DGE führt diese bei veganer Ernährung als kritisch. Umgekehrt füllt eine Algenöl-Kapsel das ganze ALA-Ziel. Ziele 1,1 und 1,6 g sind US-Werte, nicht DGE (0,5 % der Energie; aus Fachwissen) | Satz trennen: Leinöl und Walnüsse für ALA, Algenöl für EPA und DHA; Quelle richtig nennen; in Schwangerschaft und Stillzeit DHA ansprechen |
| K2 | „Ohne Foto“ speichert alles als „vegan“: „Brot mit Butter und Käse“ und „Naturjoghurt mit Honig“ (wird zu Sojajoghurt mit 0,6 µg B12) stehen im Export als „Sieht vegan aus“ (QuickEntryView:250) | Tierische Wörter erkennen und nachfragen, sonst „selbst eingetragen“ statt Vegan-Urteil |
| K3 | KI-Anweisung ohne E-Nummern (E120, E441, E901, E904), Molke, Laktose; keine Frage nach Allergien, Ideen nennen Nüsse, Soja und Sesam ohne Hinweis | Anweisung ergänzen; Satz „Allergien prüft die App nicht“ |
| K4 | Satz-Erkennung trifft Wortteile: „Preiselbeeren“ wird 200 g Reis, „Mandelmilch“ 30 g Mandeln, „Kaffeebohnen“ 200 g Bohnen, „ohne Brot“ Brot; Hafermilch zählt wie Sojadrink 6,6 g Protein. Unbekanntes (Champignons) wird nicht genannt. Man sieht die Treffer und kann sie löschen | Ganze Wörter vergleichen, Haferdrink und Mandeldrink eigen, „Nicht gefunden: …“ zeigen |
| K5 | Sojajoghurt „mit Calcium“ bringt 0,6 µg B12, ohne dass es dort steht | „mit Calcium und B12“ oder B12 auf 0 |
| K6 | Gespeicherte Mahlzeit lässt sich nicht ändern (Datum, Menge, Name), nur löschen; Foto-Mahlzeiten bekommen immer die Zeit des Sicherns | Datum und Menge am Teller änderbar machen |
| K7 | Ergänzung für gestern lässt sich nicht nachtragen | Haken für die letzten Tage im Nährstoffblatt |
| K8 | Haferflocken: 2,9 mg Eisen beim Eintragen, „ca. 2 mg“ im Einkauf (je 50 g). Hirse 4,1 mg je 60 g liegt über den USDA-Werten (aus Fachwissen), die als Quelle genannt sind | Tabelle Zeile für Zeile mit der genannten Quelle abgleichen |
| K9 | Protein rechnet immer mit 1,0 g je kg, die Frage nach der Bewegung gibt es nicht mehr; APP.md nennt 0,9 bis 1,2 | Unterlagen anpassen |
| K10 | Datenschutzseite: Name und Anschrift fehlen noch (gelb markiert) | braucht Inhaber |

## 4. Nicht prüfbar, offen
- Bau und Tests: kein Lauf zu diesem Stand, die 51 Tests sind ungeprüft.
- KI-Antworten, Vegan-Urteil und Mengen an echten Tellern: KI ungeprüft.
- Am Gerät: G11, Mitteilungen, Kauf, größte Schrift.
- DGE- und EFSA-Originale waren nicht erreichbar; Werte aus Ärzteblatt, gesundheit.gv.at, Verbraucherzentrale und Pharmazeutischer Zeitung (Suchtreffer).
- Wartet auf Fotos: Ergebnis ohne KI-Adresse, Woche nach Wochendosis, Hinweis bei Schwangerschaft, Algen-Warnung.

**Reihenfolge für die nächste Runde:** G1, G2, G11 (Wochenbilanz), G3 bis G6 (Gesundheit), G7 bis G9 (Datenschutz und Beispiel), dann G10.

## 28.12., Funktion nach Lauf 1

Stand `810a826334d369db7a19b20f656f01be89b59463`, verglichen mit `7cb645442`. Nur Funktion. Unabhängig geprüft: Quelltext gelesen, Rechenteile unter Linux übersetzt und nachgerechnet, Vermittler-Tests ausgeführt. Der Bericht des Bauers galt nur als Behauptung.

**Urteil: nicht bestanden, knapp.** G1 bis G11 und K1 bis K9 sind behoben. Dabei ist ein neuer mittlerer Fehler entstanden (N1, eine Zeile). Schwere Mängel: keine.

### Neuer Mangel, mittel

- **N1 Jod-Tablette und Algen: „gut“ neben „unklar“.** `Views/PlateResultView.swift:156-161` nimmt jedes gedeckte Feld, das nicht „viel“ ist, also auch das neue „unklar“.
  - Ablauf: morgens Jod-Tablette abhaken, mittags Sushi fotografieren. Das Jod-Feld heißt „unklar“, die Algen-Warnung steht da, direkt darüber steht aber „Jod: „gut“ durch deine Ergänzung, nicht durch das Essen“.
  - Häufigkeit: jeder Teller mit Algen (oder ab 500 µg Jod) an einem Tag mit Jod-Tablette. Gerade dann ist zu viel Jod möglich, und G6 verlangt, dass nie „gut“ dasteht.
  - Lösung: „unklar“ in `supplementNote` ausnehmen. Test: Algen plus abgehakte Jod-Tablette ergibt keinen Satz zu Jod; die Auswahl dafür in eine prüfbare Funktion ziehen, die Ansicht selbst deckt heute kein Test ab.

### Mängel aus der ersten Prüfung

| Nr. | Ergebnis | Beleg |
| --- | --- | --- |
| G1 Wochendosis | behoben | `SupplementCover`; Sonntag 21 Uhr genommen, Montag bis Mittwoch B12 1,00 |
| G2 Tag nur mit Haken | behoben | 5000 Zufallstagebücher mit Haken, Wochendosis und Algen in vier Zeitzonen gegen eigene Rechnung: 0 Abweichungen |
| G3 Schwangerschaft, Stillzeit | behoben | schwanger Eisen 27, Jod 220, B12 4,5; stillend 16, 230, 5,5; alte Antwort „Ja“ höherer Wert; gespeicherte Ziele 15 → 27, eigene Zahl 20 bleibt |
| G4 Eisen | behoben | Frauen 16, ab 51 Jahren 14, Männer 11; gleich meinen früheren Quellen |
| G5 B12 aus Foto | behoben | 3,8 µg im Foto zählt 0 bis zur Bestätigung, danach „viel“; bestätigter Drink und angetipptes Glas zählen einmal; alte Foto-Teller zählen 0 |
| G6 Jod, Algen, Eisen | behoben bis auf N1 | Woche mit Algen und Tablette „unklar“; 360 µg plus Tablette „unklar“; 41 mg Eisen mit Hinweis; Algen nie als Idee |
| G7 ohne KI-Adresse | behoben | `Recipe.demoResult` gibt im Store-Bau immer nichts zurück; der Kern meldet „nicht möglich“ und „nicht gezählt“ |
| G8 Lücken und Ergänzungen | behoben | `scanConfig()` ohne Zusammenhang, Zustimmung nennt Sprache, Land, Kennung, Beschreibung |
| G9 Datenschutz-Datei | behoben | C617.1, Foto, Beschreibung, Geräte-Kennung |
| G10 acht Sprachen | behoben | je 527 Texte, keiner fehlt, Platzhalter gleich; alle 1220 Wörter der Listen finden ihr Lebensmittel |
| G11 Mitternacht | behoben im Quelltext | `DayClock`, dazu Auffrischen beim Zurückholen; am Gerät offen |
| K1 bis K9 | behoben | ALA/DHA getrennt; Butter, Käse, Honig werden erfragt; „Preiselbeeren“ kein Reis; „ohne Brot“ kein Brot; Sojajoghurt B12 0; Zeit und Menge änderbar; Nachtragen sechs Tage; Tabellen gleich; Unterlagen in Stichproben passend |
| K10 | offen | Inhaber (Name, Anschrift) |

### Neue kleine Punkte

- **N2** „Hafermilch mit Calcium und B12“, „Sojadrink mit Calcium“, „soy milk with B12“, „oat milk with calcium“ werden als Drink ohne Zusätze gerechnet, ohne Hinweis. Zählt zu wenig, nie zu viel. Lösung: Zusatz neben jedem Drink lesen oder unter „Nicht gefunden“ nennen (`FoodLexicon.swift`).
- **N3** „grüner Bohnen“ (gebeugt) zählt als Kidneybohnen, „grüne Bohnen“ nicht.
- **N4** Umschalten auf „B12 als Wochen-Dosis“ macht frühere Tages-Haken rückwirkend zu Sieben-Tage-Dosen (Haken von vor sechs Tagen gilt plötzlich heute). Kommt selten vor, höchstens sechs Tage lang. Lösung: Art der Dosis beim Haken mitspeichern.
- **N5** Eine Wochendosis vom Sonntag heißt in der Woche danach „von dir abgehakt, 1-mal diese Woche“ (`Components.swift:119-124`).
- **N6** Montag genommen, am nächsten Sonntag wieder: Der Haken steht noch, Tippen löscht die Montags-Dosis, statt die neue einzutragen (`WeekView.swift:215-222`). War vorher schon ähnlich. Lösung: bei der Wochendosis „neu genommen“ anbieten.

### Weitere Prüfpunkte

- **Geänderte Tests: bestanden.** Eisen 16, Wochendosis nur vorwärts, Hafermilch und Datenblatt schrieben wirklich die Mängel fest; beim Datenblatt ist die Regel strenger geworden. Kein Test ersatzlos entfernt, im Quelltext jetzt 81 statt 51.
- **Essstörung: bestanden.** Hilfe, ab 16, kein Kalorienziel unverändert; neue Hinweise ohne Schuldzuweisung.
- **Texte zur Gesundheit: bestanden** in acht Sprachen gelesen (Algen, Jod, Eisen, Schwangerschaft, DHA); kein Muttersprachler.
- **Neue Ansichten auf Typfehler gelesen:** nichts gefunden. Lexikon, Wörter, Nährwert-Rechnung und Tabelle lassen sich unter Linux übersetzen.
- **Vermittler-Tests:** 168 bestanden, 0 Fehler (alle Rezepte, auch vegan). `check_strings.py` endet mit 1, aber nur wegen `Apps/Restitu` und Datenschutz-Sätzen anderer Apps.
- **Verlorene Funktionen:** keine. Die Antwort „Ja“ zu Schwangerschaft ist jetzt in zwei Antworten geteilt.

### Offen, kein Mangel

- Läufe CI 52214272243 und Fotolauf 52214288049: offen, nicht abgewartet. Die Tests der App habe ich nicht selbst ausgeführt.
- Fachperson: Protein 1,0 g je kg (Grundwert 0,8) und stillend 1,2; Eisen für 16- bis 18-Jährige; Grenze 51 Jahre; 40-mg-Hinweis (EFSA 15 bis 17 Jahre: 35). Originale von DGE und EFSA weiter nicht erreicht.
- Am Gerät: Tageswechsel, Mitteilungen, Kauf, echte KI-Antworten.
- Wartet auf Fotos: Wochendosis, Schwangerschaft, Algen, ohne KI-Adresse.

## 28.12., Funktion nach Lauf 2

Stand `d31826bc158f7486e11b70f0cbaf1b89267c3f37`, verglichen mit `810a826334d369db7a19b20f656f01be89b59463`. Nur Funktion: Quelltext gelesen, Rechenteile unter Linux übersetzt und nachgerechnet, Vermittler-Tests und Textprüfung ausgeführt.

**Urteil: bestanden.** Schwer: keine. Mittel: keine. N1 bis N6 sind behoben, es bleiben fünf kleine Punkte.

### N1 bis N6

| Nr. | Ergebnis | Beleg |
| --- | --- | --- |
| N1 „gut“ neben „unklar“ | behoben, Rest siehe P2 | 20000 Zufallstage mit Algen, Tablette und mehreren Mahlzeiten: Teller, Woche und Export ohne Widerspruch, kein Teller „gut“ an einem unklaren Tag. 360 µg plus Tablette: Teller „unklar“, kein Satz „gut durch deine Ergänzung“ |
| N2 Zusätze am Drink | behoben, Rest siehe P3 | „Hafermilch mit Calcium und B12“ zählt 240 mg und 0,76 µg; „ohne B12“, „nicht angereichert“ und „B12-Tablette“ zählen nicht mit; alle 1252 Wörter der Listen finden ihr Lebensmittel |
| N3 grüne Bohnen | behoben | „grüner Bohnensalat“ wird genannt statt gerechnet, „weiße Bohnen“ zählen weiter |
| N4 Umschalten | behoben für neue Haken, Rest siehe P1 | 5000 Zufallstagebücher mit eigener Dosis je Haken: 0 Abweichungen |
| N5 „diese Woche“ | behoben | `DoseStory` nennt Tag und Ende |
| N6 neue Wochendosis | behoben | am sechsten Tag kommt eine Dosis dazu; zurücknehmen trifft nur die von heute; ab dem siebten Tag ist der Haken leer |

### Alte Haken beim ersten Start (gefragt)

**Ja, das kann rückwirkend etwas „gedeckt“ machen, was es nicht war.** Einstufung: **klein**, solange die App nicht im Store ist.

- **P1** `Models.swift:242-247`, Aufruf in `RootView.swift`. Wer früher Tages-Tabletten abhakte und vor dem Update auf Wochendosis umstellte, dessen alte Haken gelten danach je sieben Tage. Nachgerechnet mit einer Tages-Tablette je Woche: B12 richtig 0,14 „noch Platz“, nach dem Stempeln 1,00 „gut“. Anders als vorher lässt es sich durch Zurückschalten nicht mehr aufheben.
  - Warum klein: Betroffen sind nur Haken aus Testfassungen vor diesem Stand, und nur nach einem Umschalten. Für heute wirkt es höchstens sechs Tage nach dem letzten Haken, danach nur noch im Verlauf. Gegenüber Lauf 1 wird nichts schlechter angezeigt. Käme die App vorher in den Store, wäre es mittel.
  - Lösung: alte Haken ohne Angabe als Tages-Dosis stempeln. Dann zeigt die App im Zweifel zu wenig statt zu viel. Test: alter Haken plus Einstellung Wochendosis deckt nur seinen Tag (`testOldTicksAreStampedOnce` schreibt heute das Gegenteil fest).
  - Verwandt: „Haken nachtragen“ nimmt immer die jetzt eingestellte Dosis (`WeekView.swift:479`). Wer heute umstellt und die Tablette von gestern nachträgt, bekommt dafür sieben Tage. Lösung: die Art der Dosis in der Überschrift nennen.

### Weitere kleine Punkte

- **P2 Zeile in der Liste.** `PlateStory.strongest` (`PlateFill.swift:266`, benutzt in `Components.swift:283`) kennt die übrigen Mahlzeiten und Haken des Tages nicht. An einem Tag mit Algen kann unter einem anderen Teller „Jod: gut“ stehen, beim Antippen „Jod: unklar“. Das braucht Jod als stärksten Nährstoff; mit einer Portion Jodsalz kommt es bei 14190 Dreier-Tellern aus der Tabelle nie vor, erst ab anderthalb Portionen. Die Aussage des Bauers, alle Stellen folgten einer Regel, stimmt hier nicht. Lösung: den Tag mitgeben.
- **P3 „Hafermilch mit Calciumtofu“** und „mit Calciumtablette“ zählen als Haferdrink mit Calcium, das Wort verschwindet ohne Hinweis (`FoodLexicon.calcium` mit Stern). Lösung: nur ganze Wörter.
- **P4 „mit B12-Spray“** zählt als Drink mit Calcium und B12 (0,76 µg, macht das Feld nicht voll). „Spray“ fehlt in der Liste der Präparate.
- **P5 „Hafermilch mit B12“** rechnet 240 mg Calcium mit, obwohl nur B12 genannt ist. Der Eintrag heißt sichtbar „mit Calcium und B12“, ist also erkennbar und änderbar.

### Übernommene Commits

Alle drei sind inhaltsgleich mit den genannten Vorlagen (Prüfsumme der Änderung verglichen).

- Niederländisch, Polnisch: bestanden, die eigene Lösung in `vegan.ts` ist sauber entfernt.
- Textprüfung: bestanden, endet jetzt mit 0. Sie überspringt nur Ordner ohne `project.yml`.
- Hilfe-Nummern: **passt zur App.** Die Hilfe ist eingeschaltet, die Ansicht kommt mit Einträgen ohne Nummer oder ohne Adresse zurecht, alle acht Sprachen haben die Texte, App und Hilfeseiten nennen keine eigenen Nummern. Spanien und Niederlande sehen nur das Verzeichnis, obwohl die App Spanisch und Niederländisch spricht. Die Nummern selbst habe ich nicht geprüft (Ketoblick).

### Tests und neue Fehler

- Geänderte Tests: bestanden. Es kamen nur Tests dazu, kein alter wurde geändert oder entfernt.
- Vermittler-Tests 169 von 169. Je Sprache 537 Texte, keiner fehlt, Platzhalter gleich.
- Neue Ansichten nur gelesen, keine Typfehler gefunden. Verlorene Funktionen: keine.

### Offen, kein Mangel

- CI 52216671662 und Fotolauf 52216670541: offen, nicht abgewartet. App- und Kern-Tests nicht selbst ausgeführt.
- Am Gerät: Übernahme alter Haken, Tageswechsel, Mitteilungen, Kauf, echte KI-Antworten.
- Wartet auf Fotos: Algen mit Jod-Tablette, „Neu genommen“ schmal und groß.
- Fachfragen und K10 wie nach Lauf 1.
