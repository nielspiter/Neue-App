# GainPlate

Steckbrief: Ziel, Zielgruppe, Varianten und Stand stehen in `SOLL.md` und `docs/VARIANTEN.md`.

## Restrisiko ohne Rechtsprüfung (Regel „Standard-Rechtstexte statt Anwalt“, Bauhandbuch Teil E, 4.12.2026)

Abnehmen ist gebaut, aber AUS (`LoseRules.released = false` in `Sources/GoalModes.swift`, einziger Schalter): Der Inhaber
will keine Strafen riskieren, Abnehmen bleibt aus, bis jemand vom Fach es angesehen hat (Fragebogen 4.12. 11:48 UTC).
Start mit Aufbauen, Halten und Körperumbau, ab 18. Kein Wort zum Abnehmen in Store, Stichwörtern, Bildern, Bezahlseite,
Begrüßung, Mitteilungen (Test `NoLoseAdvertisingTests`). Offen bleibt, dass niemand vom Fach die Abgrenzung zum
Medizinprodukt und die Gesundheitshinweise bestätigt hat; deshalb keine Tempo-, Ergebnis- oder Gesundheitsversprechen.

## Anzeige der Schätzung

- Entscheidung Niels 2.12.2026: eine Zahl mit Circa-Hinweis. Foto- und Text-Schätzungen stehen überall als eine Zahl mit „ca.“ (`Shared/ApproxDisplay.swift`, `Sources/ApproxText.swift`), ohne Spanne und ohne Stufe; der Hinweis „aus dem Foto geschätzt, nicht gewogen, etwa ein Viertel bis ein Drittel“ steht auf dem Ergebnis. Gespeichert bleibt die Spanne.

## Abos (in App Store Connect angelegt, Lauf 46198174444)

- `gainplate.premium.yearly` (29,99 €; Monat 8,99 €, Niels 6.12.), 7 Tage gratis testen
- `gainplate.premium.monthly` (8,99 €), 7 Tage gratis testen
- Gratis-Test: alle Abos
- Angebot „Gratis-Monat“ (1 Monat gratis) für beide Abos, nur für neue oder frühere Abonnenten, ersetzt den Test. Einlösbare Codes gibt es erst nach dem Start im App Store.
- Bezahlmodell (Entscheidung 30.11.2026): ohne Abo für immer gratis, was keine KI braucht; Foto- und Text-Schätzung nur im Test und mit Premium (faire Grenze: im Test 5, im Abo 8 am Tag, nur auf dem iPhone gezählt; Festlegung 2.12.2026 zur Kostenbegrenzung, Hinweis erst ab der 4. bzw. 6.). Umsetzung: `Sources/PremiumRules.swift`.
- kein Wochenabo. Die StoreKit-Testdatei (`scripts/qa_storekit.py`) liest die Preise aus diesen Zeilen.

## Datenblatt (Messlatte 3.0): was das iPhone verlässt

Stand 2026-11-29, am gebauten Stand 2ab76a46 (hebc7k) gegen den Code geprüft, siehe unten. Erneut Zeile für Zeile gegen
den Code geprüft am 8.12.2026 (GP-0250, Stand `351ae5b6` auf rszyxa); Berichtigungen und Ergänzungen sind mit „8.12.“ markiert.

| Feld | Warum | Wann | An wen |
| --- | --- | --- | --- |
| Foto (1 bis 4: ab Werk 1; bis zu 3 weitere Fotos derselben Mahlzeit nur mit dem Schalter „Mehrere Fotos je Mahlzeit“ unter Plan › App und Daten › Eintragen, ab Werk aus, `EntryPrefs.extraPhotos`) | als JPEG neu gerechnet, höchstens 1280 Pixel, ohne Ort und Kameradaten (`ImagePrep.swift` im Kern) | bei jeder Auswertung | Vermittler (Cloudflare Worker, speichert nichts) → KI-Dienst (OpenAI) |
| App-Kennung, Sprache, Region (z. B. „de“, „DE“) | Sprache der Antwort; die Region nimmt nur der Vermittler an, für GainPlate gibt er sie nicht an die KI weiter (8.12. berichtigt: vorher „für Sprache und Währung“) | bei jeder Auswertung | Sprache wie oben; Region nur Vermittler |
| Liste der Dienste, denen zugestimmt wurde (`services`, heute „openai“; 8.12. ergänzt) | damit der Vermittler nur an einen zugestimmten Dienst weitergibt | bei jeder Auswertung | nur Vermittler |
| App-Schlüssel (X-App-Secret) | fester Schlüssel der App, für alle Nutzer gleich, ohne Personenbezug; hält fremde Aufrufe vom Vermittler fern | bei jeder Auswertung | nur Vermittler |
| Geräte-Kennung (X-Device-Id) | zufällige Kennung aus dem Schlüsselbund ohne Personenbezug, nur für die Begrenzung auf 30 Anfragen pro Minute; der Vermittler speichert und protokolliert sie nicht, Cloudflare hält nur etwa eine Minute einen Zähler; sie bleibt im Schlüsselbund des iPhones, auch wenn die App gelöscht und neu geladen wird (8.12. ergänzt) | bei jeder Auswertung | nur Vermittler |
| Beschreibung als Text (statt Foto, „Beschreiben statt fotografieren“, höchstens 200 Zeichen) und die Kennung `input = text` | Schätzung ohne Foto | nur wenn der Nutzer im Blatt „Schnell eintragen“ auf Schätzen tippt; dann geht kein Foto hinaus | wie oben |
| Beschreibung zum Foto (freiwilliges Feld beim Fotografieren, z. B. „mit Butter gebraten“) als `description` | damit die KI Unsichtbares berücksichtigt | nur wenn der Nutzer vor dem Auswerten etwas einträgt | wie oben |
| Ergänzung des Nutzers (Freitext aus „Stimmt was nicht?“) | damit die KI korrigiert | nur wenn der Nutzer etwas einträgt | wie oben |
| Bildgröße und Entfernung als kurzer Text `scene_size` (neu 2.12.2026, `Sources/DepthSensor.swift`), z. B. „Bild zeigt ca. 38 × 29 cm, Kamera 41 cm entfernt“; nie die Tiefenkarte selbst | genauerer Maßstab für die Portion (Vermittler: `sceneSizeText` in `proxy/src/recipes/gainplate.ts`) | nur wenn der Nutzer unter Plan › App und Daten › Eintragen den Schalter „Tiefensensor (Test)“ eingeschaltet hat (ab Werk aus), nur beim Teller-Foto (nicht Speisekarte, Packungen, Rezept, Text, Mediathek), nur auf iPhones mit LiDAR und nur bei verlässlicher Messung (`DepthReading.isReliable`) | wie oben |
| Foto-Art `scan_kind` (`menu`, `products` oder `recipe`, neu 30.11., `Sources/PhotoModes.swift`; seit Paket P2 auch `own_food`, `Sources/P2OwnFoodPhoto.swift`: Vorderseite und, freiwillig, Nährwert-Etikett eines Produkts, also 1 bis 2 Fotos); bei diesen Arten das Foto mit höchstens 2048 Pixeln (kleine Schrift), beim Rezept statt Foto auch ein Text (höchstens 600 Zeichen, `input = text`) | damit die KI eine Speisekarte, mehrere Packungen oder ein Rezept liest; gebucht wird nur, was der Nutzer einzeln bestätigt, ein Rezept wird vor dem Speichern geprüft | nur wenn der Nutzer unter „Foto/KI › Weitere Foto-Arten“, bei „Eigene Gerichte › Neu › Aus Foto oder Text“ oder (Paket P2) im Formular „Eigenes Lebensmittel“ auf „Aus Fotos lesen (KI)“ auswertet; dieselbe Zustimmung wie beim Teller; bei `own_food` keine Tageswerte, kein Gewicht, kein Ziel | wie oben |
| Link zu einem Gericht (neu 2.12.2026, Entscheidung des Inhabers, `Sources/RecipeLink.swift`): nur die Adresse ohne den Teil nach „?“ und „#“ und ein kurzer Titel, falls mit eingefügt (zusammen höchstens 300 Zeichen), als `description`, dazu `scan_kind = recipe_link` und `input = text`; keine Tageswerte, kein Foto | Schätzung einer Portion aus dem Namen im Link (eine Zahl mit „ca.“); der Vermittler öffnet die Seite nicht und speichert nichts | nur wenn der Nutzer im Blatt „Schnell eintragen“ unter „Gericht aus Link“ auf Schätzen tippt; zählt wie eine Schätzung (Test/Premium, Tagesgrenze) | wie oben |
| Tageswerte für die Uhr (neu 30.11., `Sources/WatchLink.swift`, `WatchShared/WatchSnapshot.swift`): heute gegessen mit „ca.“ (Entscheidung Niels 2.12.2026: eine Zahl mit Circa-Hinweis; die Spanne geht intern mit), Eiweiß, Tagesziel (nicht im Schutzfall), Namen, Uhrzeit und kcal der heutigen Einträge, bis zu 12 Favoriten (Name, kcal, Eiweiß), letzte eigene Wiegung (nicht bei Essstörung), gewählte Einheiten | damit die GainPlate-App auf der Apple Watch den Tag zeigt und eintragen kann | wenn sich die Werte ändern und nur, wenn eine gekoppelte Uhr mit der GainPlate-App da ist | nur an die eigene gekoppelte Apple Watch (WatchConnectivity von Apple, direkt zwischen iPhone und Uhr); kein Server, kein Vermittler, keine KI |
| Suchbegriff (z. B. „Skyr“) oder Strichcode-Nummer, das Land als Filter (z. B. „en:germany“), die Liste der gewünschten Felder (seit Paket P2 auch `nutriscore_grade`, `OpenFoodFacts.fields`), dazu die App-Kennung „GainPlate/1.0 (iOS)“ | Nährwerte von der Packung nachschlagen | nur wenn der Nutzer im Blatt „Schnell eintragen“ sucht oder einen Strichcode scannt; kein Foto, keine Kennung des Geräts | direkt an Open Food Facts (gemeinnützige offene Datenbank, Frankreich; seit 5.12.2026 zuerst die neue Suche search.openfoodfacts.org mit Suchwort, Land im Suchwort, Sprachen „de,en“, Anzahl und Feldern, bei Fehler die bisherige Suche); die Kamera liest den Strichcode auf dem iPhone |

KI-Dienst als Empfänger: heute nur OpenAI. Ein zweiter Dienst (geplant: Google Gemini für kleine Portionen, Entscheidung
des Inhabers 2.12.2026, noch offen) wird an drei Stellen ergänzt: diese Tabelle (Spalte „An wen“), `GainPrivacy.aiServices`
und die Texte in `GainPrivacy.keysNamingAIService` (DE und EN). `DepthTestLogTests` prüft, dass die Texte genau die Dienste
der Liste nennen.

Tiefensensor ab Werk (Entscheidung 2.12.2026, 16:16 UTC): `DepthSetting.defaultOnForDepthDevices` (heute `false`). Auf
`true` gesetzt, nutzen iPhones mit LiDAR den Sensor ohne eigene Wahl; die Zeile `scene_size` oben gilt dann ab Werk auf
diesen Geräten, und die Zustimmungstexte müssen „ab Werk an“ statt „eingeschaltet“ sagen.

Testprotokoll Tiefensensor (nur TestFlight und Entwicklung, `Sources/DepthTestLog.swift`, Format mit dem Test-Strang
abgestimmt): Mit dem Schalter „Testmodus Tiefe“ (ab Werk aus) schätzt die App je Teller-Foto viermal, zweimal mit und
zweimal ohne `scene_size` (gleiches Foto, gleiche Daten wie oben, dazu der Schlüssel `test_run`, den der Vermittler
nicht an die KI gibt). Gespeichert werden nur Zahlen und Texte (keine Fotos): Motiv-Nummer, Variante, Tiefen-Text,
geschätzte Gramm und kcal, Rückfrage und Antwort, gewogene Gramm, Teller-cm, Bestandteile, iPhone-Modell. Bleibt auf dem
iPhone, geht nur hinaus, wenn der Tester das CSV teilt; „Alle Daten löschen“ löscht es.

Rückmeldung „Hat gepasst / Hat nicht gepasst“ (Entscheidung 2.12.2026, `Sources/EstimateFeedback.swift`): je Foto-Ergebnis
ein Tipp, gespeichert nur auf dem iPhone (Datum, angezeigte ca.-Zahl, Rückfrage, Antwort; kein Gericht, kein Foto). Unter
Hilfe › „Rückmeldungen zu Fotos teilen“ kann der Nutzer eine kurze Zusammenfassung (Anzahl gepasst, getrennt unter und
ab 300 kcal) selbst teilen; von selbst geht nichts weg (Weg A, Empfehlung bis zur Entscheidung des Inhabers).

Nicht gesendet: Gewicht, Körpermaße, Körperfett, Zyklus-Tage, Schritte, aktive Energie aus Apple Health (GP-0116; auch nicht mittelbar: verbrannte Kalorien ändern das Tagesziel nie, GP-0178), Wasser, berichtigte Strichcode-Werte, die Tiefenkarte des Tiefensensors, Größe, Alter, Ziel, Tagebuch, Wochenplan, Einkaufsliste. Seit 28.12.2026 auch nicht mehr: heute noch fehlende Kalorien und Gramm Eiweiß; den Restbedarf rechnet das iPhone.

Bleibt auf dem Gerät (neu 29.11.):
- **Tiefenmessung (Tiefensensor, Test)** (neu 2.12.2026, `Sources/DepthSensor.swift`, Schalter `gain.depth.enabled`, ab Werk aus, kommt mit in die Sicherung): Der Kern misst beim Teller-Foto mit LiDAR die Entfernung (`DepthReading`, verkleinerte Tiefenkarte). Die Tiefenkarte wird nicht gespeichert und nie gesendet; gesendet wird nur der kurze Text `scene_size` (siehe Tabelle). „Alle Daten löschen“ schaltet den Sensor wieder aus.
- **Berichtigte Strichcode-Werte** (neu 2.12.2026, `ProductCorrection.swift`, Modell `ProductCorrection`): eigene kcal und Nährwerte je 100 g zu einem Strichcode, nur SwiftData auf dem iPhone, mit Sicherung; nie gesendet, auch nicht an Open Food Facts. Beim nächsten Scan desselben Codes gelten sie, mit „Von dir berichtigt“ und „Werte der Datenbank nehmen“.
- **Neu in Paket P2 (Lebensmittel-Daten, `Sources/P2BasicFoods.swift`, `Resources/BasicFoods.json`):** Grundlebensmittel (465 Einträge, Werte gerundet aus USDA FoodData Central, gemeinfrei) liegen in der App; die Suche darin läuft nur auf dem iPhone und sendet den Suchbegriff nicht. Erst „Suchen“ fragt wie bisher Open Food Facts; in der neuen Oberfläche (in TestFlight ab Werk an) fragt die Suche ab 2 Zeichen nach kurzer Tipp-Pause (0,45 s) von selbst bei Open Food Facts (8.12. ergänzt, `NewSearchSheet.swift`, `NewSearchLogic.swift`). Der Knopf „Bei Open Food Facts ergänzen oder Fehler melden“ öffnet nur auf Tippen die öffentliche Produktseite (`/product/<Strichcode>`) in Safari; GainPlate selbst sendet dabei nichts und hat keinen eigenen Server. Der Nutri-Score kommt mit der bisherigen Abfrage (ein Feld mehr) und wird nicht gespeichert.
- **Quelle der Nährwert-Tabellen** (neu 3.12.2026, Messlatte Nr. 38): „USDA FoodData Central, SR Legacy 2018-04, Lauf 47184051124“ (gemeinfrei, CC0). Daraus erzeugt `tools/basic_foods.py` `Resources/BasicFoods.json` (Grundlebensmittel) und `Resources/Ingredients.json` (Zutaten je 100 g, Haushaltsmaße, feste Vorschläge); jeder Eintrag trägt FDC-Nummer und Datentyp. Daraus kommen: Grundlebensmittel (`BasicFoods.sourceVerified` steht seit GP-0370 auf an), die Werte der Wochenplan-Gerichte (nachgerechnet mit `tools/dish_values.py`), die leichten Ideen „Was passt heute noch?“, die häufigen Extras in „Schnell eintragen“, EL (15 g) und Tasse (237 g) sowie das Ei (50 g). TL 5 ml nach FDA 21 CFR 101.9(b)(5)(viii); Glas 200 ml ist eine Vorgabe. Beide Dateien liegen nur in der App und werden nur gelesen; nichts davon wird gesendet.
- **Wasser und Schritte von Hand** (neu 2.12.2026, `Everyday.swift`): Gläser je Tag und Schritte je Tag in den App-Einstellungen („gain.water.*“, „gain.steps.*“), mit Sicherung; nie gesendet, nie in den Verbrauch gerechnet. Wasser, Trinkziel und Schrittziel ab Werk aus.
- **Apple Health** (neu 30.11., `HealthSync.swift`, Profil → Körper → Apple Health): jede Art einzeln, ab Werk aus, Erlaubnis von Apple erst beim Einschalten. Kein Netz: HealthKit liegt auf dem iPhone; nichts davon geht an Vermittler oder KI.
  - **Gelesen** (`NSHealthShareUsageDescription`): Schritte (`stepCount`, Tagessummen der letzten 30 Tage, nur angezeigt, nicht gespeichert, ändern nie ein Ziel); Körpergewicht (`bodyMass`) und Körperfett (`bodyFatPercentage`) der letzten 30 Tage, übernommen als `WeightEntry` bzw. `BodyFatEntry` mit Herkunft „health“, nur an Tagen ohne eigenen Eintrag. Von GainPlate selbst geschriebene Werte werden nicht zurückgelesen. Dazu weiter das einzelne Gewicht auf Tippen im Blatt „Gewicht eintragen“ (`PhotoCoreHealth`, `HealthReader.latestBodyMass`).
  - **Geschrieben** (`NSHealthUpdateUsageDescription`): Tagessummen der letzten 14 Tage für Kalorien (`dietaryEnergyConsumed`), Eiweiß (`dietaryProtein`), Kohlenhydrate (`dietaryCarbohydrates`) und Fett (`dietaryFatTotal`), bei Schätzungen der gespeicherte Mittelwert der Spanne; eigene Wiegungen (`bodyMass`). Jeder Wert trägt eine feste Kennung (`HKMetadataKeySyncIdentifier`), Änderungen ersetzen ihn, gelöschte Tage und Wiegungen werden aus Health entfernt. Kein Foto, kein Name einer Mahlzeit, keine Körpermaße, kein Körperfett, keine Zyklus-Tage.
  - Wann: beim Öffnen und Verlassen der App und auf „Jetzt abgleichen“, nur für eingeschaltete Arten. Einmaliges Angebot „Apple Health verbinden?“ im Fortschritt (nicht in Schutzfällen) schaltet nur das Lesen des Gewichts ein.
  - **Neu in GP-0116 (gelesen, nur neue Oberfläche mit Stufe 2, `Sources/Z2Activity.swift`):** Schritte (`stepCount`) und aktive Energie (`activeEnergyBurned`, Schalter `gain.health.readActiveEnergy`, ab Werk aus) als Tagessumme des gewählten Tages für die Karten „Schritte“ und „Verbrannt“ auf Heute. Nur im Arbeitsspeicher, nicht gespeichert, nicht in der Sicherung, nie gesendet (weder an Vermittler noch KI). Nicht im Schutzfall. Die aktive Energie zählt nie zum Tagesziel (Masterplan Nr. 1, E10; GP-0178 `Z2Activity.addsToGoal = false`); die Karte „Verbrannt“ zeigt sie nur an. Die Frage „Verbrannte Kalorien zum Tagesziel?“ und die Wahl im Profil entfallen (GP-0191).
  - **Neu in Paket P4 (gelesen, je Schalter ab Werk aus, `Sources/HealthImport.swift`):** Trainings (`workoutType`, dazu `activeEnergyBurned` des Trainings) der letzten 30 Tage, übernommen als `ExerciseEntry` mit Herkunft „health“ und der Kennung des Trainings (nie doppelt, gelöschte kommen nicht wieder, nicht im Schutzfall); Ernährung aus anderen Apps (`dietaryEnergyConsumed`, `dietaryProtein`, `dietaryCarbohydrates`, `dietaryFatTotal`) der letzten 30 Tage als eine Tagessumme je Tag („Tag als Summe“, `Meal.plateID` „health.day.…“), nur an Tagen ohne eigene Einträge. Nie zurückgelesen: Werte aus GainPlate selbst (Quelle) und Werte mit GainPlate-Kennung; übernommene Summen werden nie nach Health zurückgeschrieben.
- **Bewegung und Übertrag** (neu, Paket P4, `Sources/Exercise.swift`, `Sources/Rollover.swift`, Modell `ExerciseEntry`): Art, Minuten, Stärke, Uhrzeit und geschätzte kcal (MET-Werte nach dem Compendium of Physical Activities, Ainsworth u. a. 2011), nur SwiftData auf dem iPhone, mit Sicherung und „Alle Daten löschen“; nie gesendet; ändert das Tagesziel nie; im Schutzfall kein Bereich „Bewegung“. Übertrag nicht gegessener kcal (Schalter `gain.rollover.on`, ab Werk aus): je Tag höchstens 200 kcal in den App-Einstellungen (`gain.rollover.amounts`), nie im Schutzfall, nie beim Abnehmen, nie ein Abzug.
- **Körperfett, Körpermaße (24 Stellen, seit P6), Zyklus-Tage** (neu 30.11., `BodyData.swift`, Modelle `BodyFatEntry`, `BodyMeasure`, `CycleDay`): nur SwiftData auf dem iPhone, nie gesendet, nie aus Fotos geschätzt. Zyklus ist ab Werk aus, speichert nur Kalendertage, geht weder in Apple Health noch in den Export. „Alle Daten löschen“ entfernt alle drei, dazu Health-, Einheiten- und Maße-Einstellungen (nicht die Werte in Apple Health selbst).
- **Einheiten** (neu 30.11., `Units.swift`): kg/lb, cm/in, kcal/kJ nur für Anzeige und Eingabe; gespeichert wird metrisch.
- **Neue Gestaltung, Fortschritt:** Tellerstapel für Anfang, heute und Ziel (`Z2PlateStack.swift`), höchstens 21 Teller, das Maß je Teller (0,1 bis 20) steht als eigene Zeile unter dem Diagramm und passt sich an. Der gepunktete Weg endet am Rand des Zielstapels. Beim Abnehmen schrumpft der Stapel; liegt zwischen Anfang und Ziel weniger als 1 kg (Halten), bleibt die bisherige Kurve. Oben liegt das eigene neueste Mahlzeitenfoto, sonst ein leerer Teller.
- **Fortschrittsfotos** (`ProgressPhotos.swift`, Karte im Fortschritt): aus der Mediathek gewählt, ohne Ort und Kameradaten neu gerechnet (1280 px), als Datei im App-Ordner mit Dateischutz gespeichert; nie gesendet, nie ausgewertet. „Alle Daten löschen“ entfernt Einträge und Dateien (seit 29.11. auch Körpermaße und Widget-Zahlen; vorher blieben Körpermaße stehen).
- **Eigene Gerichte und Trainingstage** (30.11.): Zutaten, Portionen und Trainings-Wochentage liegen nur auf dem iPhone (SwiftData bzw. Plan in den App-Einstellungen). Zutaten aus der Suche nutzen den schon genannten Weg zu Open Food Facts; sonst wird nichts gesendet.
- **Fertige Foto-Auswertungen, noch nicht eingetragen** (neu 5.12.2026, P4, nur neue Oberfläche, `Sources/PendingStore.swift`): Ergebnis und Fotos einer fertigen Hintergrund-Auswertung liegen im App-Ordner „Application Support/PendingMeals“, nicht in iCloud-Sicherungen, geschützt bei gesperrtem iPhone. Gelöscht beim Eintragen, beim Entfernen der Karte, mit „Alle Daten löschen“ und nach 7 Tagen ohne Öffnen. Gesendet wird dadurch nichts zusätzlich.
- **Favoriten** (30.11., `Favorites.swift`, Modell `FavoriteMeal`): gemerkte Portion mit Werten, Spanne, Herkunft und ggf. Foto, nur auf dem iPhone (SwiftData). Ein Tipp unter „Oft gegessen“ trägt sie ohne KI und ohne Senden ein. „Alle Daten löschen“ entfernt auch die Favoriten.
- **Nährwert-Etikett lesen** (30.11., `NutritionLabel.swift`, `LabelScanner`): Texterkennung von Apple (VisionKit) läuft auf dem iPhone; Kamerabild und gelesener Text werden nicht gesendet. Einträge tragen die eigene Herkunft „Vom Etikett gelesen, bitte Werte prüfen“.
  Seit Paket P1 (3.12.2026, `Sources/P1Label.swift`) auch Etiketten nur je Portion und das US-Format „Nutrition Facts“ (umgerechnet auf 100 g), die Portion laut Etikett sowie Ballaststoffe, Zucker und Salz (aus Natrium). Ebenfalls nur auf dem iPhone.
- **Mikrofon-Knopf beim Beschreiben** (Paket P1, `Sources/P1Speech.swift`, `NSMicrophoneUsageDescription`, `NSSpeechRecognitionUsageDescription`): Spracherkennung von Apple nur auf dem Gerät (`requiresOnDeviceRecognition`); iPhones ohne Erkennung auf dem Gerät zeigen den Knopf nicht. Ton wird weder gespeichert noch gesendet. Der erkannte Text steht im Feld und geht erst mit „Schätzen“ hinaus, wie getippter Text (Zeile „Beschreibung als Text“ oben). Abschaltbar unter Plan › App und Daten › Eintragen.
- **Einstellungen fürs Eintragen** (Paket P1, `Sources/P1Entry.swift`, Schlüssel `gain.p1.*`): angeheftete Haushaltsmaße, gemerktes Stückgewicht je Lebensmittel (`gain.p1.pieceWeights`), „Erst auf den Teller sammeln“, Stil der Eingabeleiste, Mikrofon-Knopf, mehrere Fotos je Mahlzeit. Nur in den App-Einstellungen, nie gesendet. Haushaltsmaße und „nach Nährwert“ rechnen auf dem iPhone in Gramm um; gespeichert wird die Grammzahl.
- **Widget „Noch x kcal“** (`Shared/WidgetValues.swift`, Ziel `GainPlateWidget`): Die App legt gerundet kcal-Ziel, heute gegessen (mit Spanne als Daten; angezeigt eine Zahl mit „ca.“, Entscheidung Niels 2.12.2026) und Eiweiß in der App-Gruppe `group.com.nielspiter.gainplate` ab (`PhotoCoreShared`); nur App und Widget lesen sie. Das Widget hat keinen Netzzugriff.
- **Widgets „Dein Tag“ (einstellbar) und „Foto“** (neu 30.11., `Shared/WidgetExtras.swift`): dazu in derselben App-Gruppe die letzten sieben Tage (gegessen mit Spanne als Daten, angezeigt mit „ca.“; Tagesziel) und ein Schutz-Merker. Im Schutzfall zeigen die Widgets nur, was gegessen ist (kein Ziel, keine Restzahl, kein „Ziel erreicht“). „Foto“ öffnet nur die App (`gainplate://scan`). „Alle Daten löschen“ entfernt auch diese Werte.
- **Apple Watch** (neu 30.11., Ziele `GainPlateWatch` und `GainPlateWatchWidget`): Die Uhr legt die Tageswerte vom iPhone in ihrer eigenen App-Gruppe ab (für die Komplikationen) und schickt Einträge (Schnellwert in kcal, Gewicht in kg, Favorit oder „Nochmal“ mit Portion) per WatchConnectivity ans iPhone; gespeichert werden sie dort als Mahlzeit (`Meal`, Herkunft „eigene Zahl“ bzw. wie das Original) oder Wiegung (`WeightEntry`). Wartende Uhr-Einträge liegen bis zum Speichern kurz in den App-Einstellungen des iPhones. Die Uhr hat keinen Netzzugriff, keine Kamera, keine KI.
- **Wartende Einträge von Uhr und Widget** (neu 30.12.2026, `Sources/DayBooking.swift`): Hat der Tag schon eine Tagessumme oder „Nichts gegessen“, liegt der Eintrag bei den ersetzten Einträgen (`ReplacedMeal`) und zählt nicht mit, bis die Person auf „Heute“ entscheidet. Welche warten, steht als Liste von Kennungen in den App-Einstellungen (`gain.heldMeals`). Nur auf dem iPhone, nie gesendet; „Alle Daten löschen“ entfernt beides.

### Prüfung am gebauten Stand (29.11., Code hebc7k 2ab76a46, ohne KI-Lauf)

Jede Stelle, an der Daten das iPhone verlassen, mit Fundstelle:

| Weg | Fundstelle | Was genau | Im Datenblatt |
| --- | --- | --- | --- |
| Foto-Auswertung | `PhotoCore/AI/AnalysisClient.swift` `analyzeDetailed` (Körper `RequestBody`: app, locale, region, context, images) | Kopfzeilen Content-Type, X-App-Secret, X-Device-Id; höchstens 4 Bilder, GainPlate nutzt 1, mit dem Schalter „Mehrere Fotos je Mahlzeit“ bis 4 (`extraShots` sonst leer, `sendsFineDetail` aus → 1280 px, JPEG 0,72, `ImagePrep.uploadJPEG` ohne Metadaten) | ja |
| Zusammenhang Foto | `Recipe.scanConfig` → mit eingeschaltetem Tiefensensor (Test) `scene_size` (`DepthSetting.context`, nur bei verlässlicher Messung); `ScanFlow.swift` → `description` (Feld zum Foto), `user_correction` („Stimmt was nicht?“), `user_question` (nur wenn die App Fragen anbietet; GainPlate ruft `ask` nicht auf) | genau diese Schlüssel | ja (Beschreibung zum Foto und App-Schlüssel heute ergänzt) |
| Text-Schätzung | `TextEntrySection.estimate` → `analyze(text:)`: `input = text`, `description`, kein Bild | höchstens 200 Zeichen | ja |
| Weitere Foto-Arten (30.11.) | `Recipe.scanConfig(mode:)` und `RecipeImportView.estimate` → nur `scan_kind`, beim Text dazu `input = text` und `description`; Foto mit `sendsFineDetail` (2048 px) | keine Tageswerte, kein Gewicht, kein Ziel | ja (`DataSheetTests.testPhotoModesSendOnlyTheirKind`) |
| Zustimmung | `AnalysisClient`: ohne Zustimmung wirft `consentMissing`, nichts geht hinaus; Text-Knopf „Einverstanden, schätzen“ erteilt sie ausdrücklich | — | ja |
| Zwischenspeicher | Keiner: Die App fragt immer neu (`reusesAnswers` aus, weil Gesundheits-Hinweis; Kern-Paket 2), KI-Antworten werden nicht aufgehoben. Reste früherer Fassungen (höchstens 14 Tage) werden nicht mehr benutzt; „Alle Daten löschen“ leert den Ordner | wird nicht gesendet | — |
| Zweiter Versuch (8.12. ergänzt) | `AnalysisClient` schickt bei einem Fehler 5xx dieselbe Anfrage höchstens ein zweites Mal; der Vermittler wiederholt einmal, wenn OpenAI eine Einstellung ablehnt | dieselben Felder wie beim ersten Versuch | ja |
| Rest-Foto (8.12. in die Tabelle aufgenommen) | `LeftoverPhoto.swift`: wie ein Teller-Foto mit `leftover = 1`, ohne Tageswerte | siehe Text unten | ja |
| IP-Adresse (8.12. ergänzt) | technisch bedingt bei jeder Verbindung: sehen Cloudflare (Vermittler) und Open Food Facts; GainPlate speichert sie nicht; welche Kopfzeilen iOS selbst beilegt, zeigt nur ein Mitschnitt am Gerät | — | Cloudflare, Open Food Facts |
| Auf dem iPhone, nicht gesendet (8.12. ergänzt) | Widget-Ablage (Name und Werte der letzten Mahlzeit, Wasser, wartende Knöpfe; `P7WidgetActions.swift`); Live-Aktivität auf dem Sperrbildschirm (Rest, Gegessen, Ziel, Eiweiß; ohne Push, `KcalActivity.swift`); Sicherungsdatei mit Passwort (AES-GCM, `Backup.swift`); von der Uhr ans iPhone zusätzlich diktierter Text und Wasser (`WatchSnapshot.swift`, `WatchLink.swift`) | bleibt auf dem iPhone bzw. der eigenen Uhr | — |
| Open Food Facts | `FoodDatabase.swift` `fetch`: GET mit User-Agent „GainPlate/1.0 (iOS)“, Suchbegriff bzw. Strichcode, Land als Filter (`tag_0`, z. B. „en:germany“), Sprache nur für die Namensauswahl auf dem iPhone | kein Foto, keine Geräte-Kennung | ja (Land als Filter heute ergänzt) |
| Sonst | keine weiteren Netzaufrufe in `Apps/GainPlate/Sources` (Suche nach `URLSession`, `URLRequest`); Teilen und Export nur über das Teilen-Menü des iPhones, auf Wunsch des Nutzers | — | — |

**Abfang-Test am gebauten Stand (29.11. abends):** `Tests/DataSheetTests.swift` fängt jede Anfrage im Simulator ab, bevor sie hinausgeht, und vergleicht sie Feld für Feld mit dieser Liste: Foto-Auswertung (1 Bild, nur `description`, `user_correction`; Kopfzeilen nur Content-Type, X-App-Secret, X-Device-Id), Text-Schätzung (kein Bild, `input = text`), Suche und Strichcode (nur Open Food Facts, nur Suchbegriff/Nummer, Land, Felder, Kennung „GainPlate/1.0 (iOS)“, keine Geräte-Kennung, kein Inhalt). Beide Wege nutzen dieselbe Funktion `Recipe.analysisContext`, die kein Gewicht, Alter oder Ziel kennt. Ein Mitschnitt am echten iPhone bleibt für die Freigabe.

**Gerätetest-Punkte (Datenblatt-Prüfung 8.12.2026, GP-0250/GP-0251):** nur am echten iPhone bzw. an der Apple Watch prüfbar,
Teil des Technik-Rundgangs vor der Freigabe (Messlatte Nr. 11), kein Auftrag an den Inhaber:

1. Netz-Mitschnitt einer Foto-Auswertung, einer Text-Schätzung, einer Suche und eines Strichcodes: welche Kopfzeilen iOS selbst
   beilegt (z. B. Sprache, Gerätetyp im User-Agent), und dass sonst nur die Felder dieses Datenblatts hinausgehen.
2. Vor der Zustimmung zur KI: kein Aufruf an den Vermittler, auch nicht beim ersten Start, bei Siri/Kurzbefehl oder beim
   Öffnen der Kamera über die Mitte der Menüleiste (im Simulator: `Z2Gp0250DataSheetConsentTests`).
3. Suche in der neuen Oberfläche: Anfrage an Open Food Facts erst ab 2 Zeichen und nach der Tipp-Pause, nicht bei jedem Zeichen.
4. Apple Watch: ob das Diktat auf der Uhr auf dem Gerät erkannt wird (`WatchViews.swift`), und dass nur Text und Werte ans
   iPhone gehen (`WatchSnapshot.swift`, `WatchLink.swift`).
5. Cloudflare-Konto des Vermittlers: ob Protokolle (Logs, Analytics) eingeschaltet sind und was sie enthalten; Ziel: keine
   Aufbewahrung von Anfragen, nur der kurze Zähler für die Begrenzung.
6. Geräte-Kennung: bleibt nach Löschen und Neuinstallation gleich (Schlüsselbund) – so wie hier beschrieben.

Stand im Simulator (9.12.2026, GP-0283; ersetzt die Prüfung am Gerät nicht):
- Zu 1: Felder und Kopfzeilen der App sind abgedeckt. `Tests/DataSheetTests.swift` fängt Foto-, Text-, Foto-Art-, Link-, Such- und
  Strichcode-Anfragen per `URLProtocol` ab und vergleicht sie mit einer Erlaubt-Liste; `services` prüft
  `Z2Gp0250DataSheetConsentTests`, `scene_size` prüft `DepthSensorTests`. Offen am Gerät: was iOS selbst beilegt.
- Zu 2: Ohne Zustimmung geht nichts an den Vermittler (`Z2Gp0250DataSheetConsentTests.testWithoutConsentNothingLeaves`).
  Seit GP-0263 belegen die UI-Tests (`FotoBisEintragUITests`, `BeendenWaehrendAuswertungUITests`), dass die Mitte erst die
  Zustimmungsseite zeigt und dann die Kamera; einen Netzaufruf messen sie nicht. Offen am Gerät: Siri/Kurzbefehl.
- Zu 3: Die Regel „ab 2 Zeichen“ steht in `NewSearchLogic.minQueryLength` und ist getestet (`NewSearchLogicTests`). Die
  Tipp-Pause (0,45 s) steckt in der Ansicht und ist ohne Gerät-Mitschnitt nicht messbar.
- Zu 4 bis 6: nur am Gerät bzw. im Cloudflare-Konto.

Ergebnis: Zwei Lücken im Datenblatt geschlossen (Beschreibung zum Foto, App-Schlüssel); dazu das Land als Suchfilter. Kein Weg sendet Gewicht, Körpermaße, Alter, Ziel oder Tagebuch. Offen bis zur Freigabe: Mitschnitt am echten iPhone (Netzwerk-Protokoll) bestätigt die Liste.

Wann: nur nach der Zustimmungs-Seite (beim Text: nach „Einverstanden, schätzen“, gleiche Zustimmung) (Kern-Runde 1) und nur beim Tippen auf Auslösen oder „neu auswerten“. Kein Aufruf
nach Ablehnung, kein Konto, keine Werbe- oder Analyse-Dienste. Alles andere (Verlauf, Fragebogen-Antworten außer den
genannten, Export) bleibt auf dem iPhone. Prüfung am gebauten Stand (Netzwerk mitschneiden) steht aus, bis dahin gilt
A17 höchstens als „teilweise“.

## Familien-Baustein (GainPlate ist Champion der Familie Essen: Grünteller, Ketoblick, Restlos, Menüwahl)

Stand 2026-11-28. Was aus GainPlate später als Baustein in den Kern wandern soll, damit die Geschwister es nicht nachbauen:

| Teil | Heute in GainPlate | Soll als Baustein |
| --- | --- | --- |
| Tagebuch | `Meal` (SwiftData), `TodayView.mealsSection`, `MealSlot`, `DiaryView`, Tage wechseln | allgemeiner Eintrag mit Datum, Foto, Name, Zahlenfeldern je App; Tagesansicht mit Gruppen nach Tageszeit und Tagesumschalter |
| Schnell wieder eintragen | `repeatMeal`, `FrequentMeals.pick` (rein, ohne SwiftData testbar) | „Oft genutzt“-Leiste für jede Eintrags-App |
| Ziele | `GainPlan` (kcal, Eiweiß), Ring und Balken in `goalCard` | Ziel mit Zielwert je Feld und Tagesfortschritt; App liefert Felder und Rechenweg |
| Wochen-Abgleich | `WeeklyCheck.evaluate` (rein), `WeightTrend.smooth` | Messreihe mit Trendlinie plus „Plan anpassen?“-Karte, Regel liefert die App |
| Export | `Export.swift` (CSV) | CSV-Export aus dem Tagebuch-Baustein |
| Wochenplan und Einkauf | `WeekPlan` (rein: Gerichte, Portionsfaktor, Einkaufssumme), `WeekPlanView` | Plan aus einer Gericht-Liste der App, Einkauf zum Abhaken und Teilen (auch für Restlos, Menüwahl, Grünteller, Ketoblick) |

Bauregel bis dahin: Rechenteile bleiben reine Funktionen ohne Ansicht (`FrequentMeals`, `WeeklyCheck`, `WeightTrend`, `MealSlot`),
Ansichten lesen nur daraus. So lassen sie sich ohne Umbau herauslösen. Ernährungswissen (Auffüll-Liste, Fett-Frage, Spanne) bleibt in der App.

## Beispiel-Einträge mit echten Fotos (Muster aus der Wiederwert-Prüfung)

`ScreenshotSupport` hängt an die Beispiel-Mahlzeiten Aufnahmen aus dem Paket (`essen-oats.jpg`, `essen-tofu.jpg`); Skyr bleibt ohne Foto.
Quellen in `Resources/DemoPhotos/LIZENZEN.md`. Die Beispieltage mit `-shotPlateDay` nutzen die Tellerbilder `essen-…` (GP-0384).

## Strichcode und Lebensmittel-Suche (29.11.)

Familien-Baustein „Essen“: `Sources/FoodDatabase.swift` (reine Daten und Rechnung: Open-Food-Facts-Antwort lesen,
Prüfziffer, Portion aus „30 g“, Werte für eine Menge) und `Views/FoodLookupSection.swift` (Suche, Strichcode-Leser mit
VisionKit, Mengen-Blatt). Kostet keine KI-Auswertung und zählt nicht gegen das Gratis-Kontingent. Daten: Open Food Facts,
Lizenz ODbL (Quelle steht unter der Suche und im Mengen-Blatt). Für den Inhaber vor dem Einreichen: In den App-Datenschutz-Angaben
bei Apple ist „Suchverlauf“ nicht betroffen (nichts wird gespeichert oder verknüpft), Open Food Facts ist ein Drittanbieter, den
die Datenschutzseite nennen sollte.

Erinnerungen (2.12.2026, G-A20/G-A21, `Sources/ReminderTimes.swift`, `Sources/AppetiteTimes.swift`): Mittag, Abend und
Wiege-Tag mit eigener Uhrzeit, Pause „bis morgen“ oder „eine Woche“. Auf dem Weg „wenig Appetit“ (nie im Schutzfall) fragt
die Einzelansicht einer Mahlzeit freiwillig „Ging leicht / Ging schwer“; nach mindestens drei leichten Mahlzeiten im
selben Zeitfenster (letzte vier Wochen) schlägt „Erinnerungen“ diese Zeit vor, übernommen nur auf Tipp. Alles nur lokal.

Bericht fürs Arztgespräch (2.12.2026, G-A11, `Sources/DoctorReport.swift`): App und Daten › Export › „Bericht als PDF
teilen“, Zeitraum 2 Wochen, 4 Wochen oder 3 Monate. Eine Seite: Gewicht (von–bis, Wiegungen, Veränderung je Woche ab
7 Tagen Abstand), Essen getrennt nach „wenig gegessen“ (unter 75 % des Tagesziels), „selbst als unvollständig markiert“
und „nichts eingetragen“; Schnitt kcal/Eiweiß nur mit Einwilligung im Schutzfall und zahlenarm. Keine Fotos, keine
Gerichte; wird nur erstellt und geteilt, wenn die Person es antippt.

Gerichte-Vielfalt (2.12.2026, G-43): 16 neue Gerichte ohne Fleisch, Fisch, Milch und Ei (Sojadrink, Tofu, Soja-Joghurt,
Hirseflocken, Reiswaffeln, Hummus), Nährwerte aus üblichen Werten je 100 g gerechnet. Jetzt 64 Gerichte; nach jedem
üblichen Ausschluss (vegetarisch, laktosefrei, glutenfrei, nussfrei, ohne Ei, pflanzlich) mindestens 4 je Mahlzeit
(`Tests/DishVarietyTests.swift`). Vorher: laktosefrei 1 Frühstück, glutenfrei kein Frühstück.

Abneigungen (2.12.2026, G-A19 Rest, `FoodDislikes` in `Sources/FoodExclusion.swift`): unter „Das esse ich nicht“ einzelne
Zutaten abwählbar (z. B. Linsen). Der Wochenplan meidet sie, solange für den Platz noch ein Gericht bleibt; keine Mahlzeit
fällt deswegen weg.

Rest fotografieren (3.12.2026, G-A1, `Sources/LeftoverPhoto.swift`): in der Einzelansicht einer Foto-Schätzung. Das Rest-Foto
geht wie jedes Tellerfoto zur Auswertung (Kontext `leftover`), zählt zur Tagesgrenze, nur mit Test/Premium. Der gegessene
Anteil wird auf Alles/¾/½/¼ gesetzt und bleibt von Hand änderbar.

**Alle drei Ziele (3.12.2026, Entscheidung des Inhabers):** Ziel ist eine Einstellung mit drei Wegen: Muskeln aufbauen
(muscle/gain/both, wie bisher), Gewicht halten (`maintain`, im Fragebogen wählbar) und abnehmen (`lose`, Phase `GoalPhase.lose`,
Regeln in `LoseRules`). Abnehmen: nie in einem Schutzfall, Zielgewicht nie unter BMI 18,5, Tempo höchstens 0,5 kg je Woche,
Kalorienziel nie unter der Untergrenze (`KcalFloor`), keine Feier und kein „Iss mehr“ außerhalb des Aufbaus, „im Ziel“ heißt
dort ±10 % ums Tagesziel, Ideen auf „Heute“ nur, was noch ins Budget passt. Im Fragebogen erst sichtbar, wenn Prüfer und
Inhaber zugestimmt haben (`LoseRules.offered`). Tests: `AllGoalsTests`.

**Körperumbau als viertes Ziel (4.12.2026, Entscheidung des Inhabers):** im Fragebogen und unter „Phase“ wählbar, unabhängig von
`LoseRules.released`. Rechnet genau wie Halten (Phase `maintain`, Tempo 0, Tagesziel beim Erhalt, Schutzregeln wie Halten);
gespeichert ist nur der Merker `GainPlan.goalFocus = "recomp"`. Eiweiß auf der vorhandenen höheren Stufe (2,0 g je kg aus
`TrainingExperience.experienced`, änderbar), Eiweiß und Maße stehen vorne, keine Zusage zu Fett oder Muskeln. Im Schutzfall sieht
alles wie Halten aus. Code `Sources/RecompGoal.swift`, Tests `RecompGoalTests`. Nichts davon wird gesendet.

**Sollbereich und „Ziel neu berechnen“ (GP-0289 bis GP-0307, 9.12.2026):** alles nur in der neuen Oberfläche mit Stufe 2.
Schalter (UserDefaults): `gp.targetRangeOn` Sollbereich statt Prozentregel (ab Werk aus); `gp.rangePreset` Vorschlags-Satz
(`research` ab Werk, Entscheidung Niels; `owner` = frühere Beispielzahlen); `gp.rangeNeutralToday` laufender Tag ohne Wertung
(an); `gp.rangeLowNote` Hinweis nach unten vor der harten Grenze (an); `gp.recalcReminder` Erinnerung bei 3 % Gewicht (aus);
`gp.profilePlanCard` Plan-Karte im Profil (aus); `gp.profileFlat` Profil-Reihenfolge der Zweitmeinung (aus); `gp.calendarYear` Jahresansicht im Kalender (aus). Harte Untergrenze:
`KcalFloor` (1.200/1.500/1.350 kcal) und nie mehr als 1.000 unter Bedarf; kein Abnehm-Bereich unter BMI 18,5. Rechnung nur über
`GainPlan.make` (`Z2Recalculate`); Bereich mit Datum in `gp.rangeHistory`. Nichts davon wird gesendet.

**Vorschau und Aussehen (GP-0317 bis GP-0320, 9.12.2026):** Profil › „Vorschau“ nur in Test-Fassungen (Konstante
`TestFeatures.inThisBuild` UND Beleg „sandboxReceipt“ oder Debug; vor jeder Einreichung die Konstante auf `false`, siehe
STORE.md). Dort: Sollbereich zeigen, Aussehen (`gp.look`: Bisher ab Werk, Tiefgrün und Salbei, Hafer und Tanne), Profil
Plan-Karte und neue Reihenfolge, Bilanz-Karte Form A/B/C, Kalender-Jahresansicht. Stufe 2 wird überall über
`SurfaceStyle.isStage2` geprüft, nie über den Vergleich mit einem Aussehen. „Ziel neu berechnen“ in zwei Schritten (GP-0315).

**Vorschau Platz 1 und Profil-Fassungen (GP-0321 bis GP-0327):** In der Vorschau-Seite unter „Platz 1 der Auswahl“: Heute
(`gp.preview.homeVariant`: Bisher / Platz 1 / Platz 1 mit Woche ganz oben; altes `gp.preview.home` wird als Platz 1 gelesen), Mahlzeiten (`gp.preview.meals`), Profil als Auswahl Bisher / Platz 1 / Platz 2
(`gp.preview.profileVariant`), Fortschritt Gewichtsstrecke (`gp.preview.weightStrip`); alle ab Werk aus. Zeilen mit zwei
Texten brechen bei größter Schrift um (`Z2TwoPart`), Sollbänder haben eine Kante (GP-0325/0326).

**Platz 2 als Vorschau (GP-0328/0329):** Bilanz-Karte Form D „Ein Tagesbalken“ (`gp.balanceVariant` = d) und
Mahlzeiten als Auswahl Bisher / Platz 1 / Platz 2 (`gp.preview.mealsVariant`); ab Werk Form A bzw. „Bisher“.


**Platz 3 und 4 als Vorschau (GP-0330–0333):** Bilanz-Karte Form E „Zielzone“ und Form F „Rechnung“
(`gp.balanceVariant` = e/f), Profil mit allen fünf Reihenfolgen (`gp.preview.profileVariant`), Wochenleiste mit
Balken statt Ringen (`gp.preview.weekBars`, seit GP-0334 als „Balken“ in `gp.preview.weekStyle` gelesen); alles ab
Werk aus, Schutz unverändert.

**Vorschau Bündel 3 und Befund „zu nah am bekannten Vorbild“ (GP-0334 bis GP-0340b, seit GP-0354 auf der Linie mit
Bündel 1–12, noch ohne Prüflauf):** Wochenleiste als Auswahl Bisher / Balken / Kapseln (`gp.preview.weekStyle`); Mahlzeiten Platz 3 mit Reitern
nach Tageszeit (`gp.preview.mealsVariant` = rank3); Fortschritt „Fünf Messstreifen“ (`gp.preview.measureStrips`, geht vor
der Gewichtsstrecke, nie im Schutzfall); „Weniger Ringe“ (`gp.preview.fewerRings`: Nährwert-Ringe als Balken, Wochenleiste
mit Balken bei „Bisher“); eigener Ergebnis-Kopf für Foto, Suche, Strichcode und Tagebuch (`gp.preview.resultHead`);
Eintragen-Blatt mit Foto als Hauptknopf, nur wenn die Foto-Schätzung frei startet (`gp.preview.entrySheet`). Alles ab Werk
aus; die Vorschau-Seite nennt, was sich überdeckt (Bilanz-Formen nur ohne Sollbereich, Messstreifen vor Gewichtsstrecke).
„Ein einziges Zunehmen“ (`gp.preview.singleGain`, GP-0341, nur Stufe 2, Entscheidung des Inhabers offen): neuer
Fragebogen „Aufbauen“ startet dann wie „Muskeln aufbauen“ (ruhigstes Tempo), die Tempo-Seite mit Schieber folgt wie
bisher; bestehende Pläne bleiben.
GP-0354 (Angleich an Bündel 8–12): Form der Wochenleiste (`weekStyle`) und Lage („Woche ganz oben“, `homeVariant`) sind
getrennt wählbar und zeigen dieselbe Leiste mit derselben Zählung (GP-0349: grau, was nicht zählt). Die Messstreifen
nehmen denselben Wochenschnitt wie Sollbereich-Karte und Bilanz und dasselbe Tagesziel wie „Heute“ (`Z2DayTargets`);
Energie-Sätze über `Z2Units.sentence` (GP-0348). Profil-Auswahl bleibt die aufgeräumte aus GP-0352.
Alle `gp.preview.*`-Schalter liegen nur in den App-Einstellungen des iPhones und werden nie gesendet; sie ändern nur die
Darstellung (außer `singleGain`: Planrechnung beim neuen Fragebogen, auf dem iPhone).

## Archiv (Video 10.12.)

Quelle: Video des Inhabers vom 10.12.2026 („Mein Film 10“). „Archiv“ heißt: aus der Werks-Ansicht der Testversion
(neue Oberfläche, Stufe 2) heraus, der Code bleibt. Zuschalten im Profil unter „Archiv“ (nur Test-Fassungen; die
frühere Seite „Vorschau“, deren Wahlen jetzt darunter im Abschnitt „Vorschau“ stehen). Jeder Schalter ist ab Werk aus und
wird von „Alle Daten löschen“ entfernt (Präfix `gp.`). Eine Stelle im Code: `Sources/Z2Archive.swift` (`Z2Archive.Item`).
App-Store-Fassung (alte Oberfläche) und Stufe 1 sind unverändert.

| Teil | Punkt im Video | Schalter | Zuschalten bringt zurück |
|---|---|---|---|
| Serie (Blatt) in der Kopfzeile von „Heute“ | B2 | `gp.archive.streak` | Archiv → „Serie auf „Heute““: das Blatt mit der Zahl der Tage in Folge neben dem Datum (wie bis GP-0354; Schutzfall und Schalter „Serie ausblenden“ gelten weiter) |
| Bisherige Kalorien-Karte | C8–C10 | `gp.archive.balanceCard` | Archiv → „Bisherige Kalorien-Karte“: Tagesziel / Gegessen / Verbraucht mit dem Satz „Noch … kcal bis zum Tagesziel“ in den Formen A bis F (Auswahl unter „Vorschau“), mit Sollbereich die Sollbereich-Karte; statt „Zugeführt / Verbleibend“ |
| Erfassungsstand („Nicht erfasst“) unter der Liste vergangener Tage | D12 | `gp.archive.dayStatus` | Archiv → „Erfassungsstand“: die Zeile „Erfassungsstand: …“ an vergangenen Tagen, öffnet wie bisher den Erfassungsstand |
| „Passt noch in deinen Tag“ mit Vorschlägen und „Heute noch … offen“ (Reiter „Mahlzeiten“) | E13 | `gp.archive.mealsFits` | Archiv → „„Passt noch in deinen Tag““: die Vorschläge über den Tageszeiten und die Zeile mit dem offenen Rest (wie bis GP-0354) |
| Ideen-Karte auf „Heute“ („Was passt heute noch?“ / „Ideen für heute“) | E13 | `gp.archive.todayIdeas` | Archiv → „Ideen auf „Heute““: die Karte unter der Eintragsliste (Schutzfall weiter ohne Karte) |
| „Mit Worten beschreiben“ in der Suche, Knopf „Einsprechen“ über der Tastatur | F15 | `gp.archive.searchDescribe` | Archiv → „„Mit Worten beschreiben“ in der Suche“: Zeile unter „Alle“ und unter den Treffern, Knopf über der Tastatur |
| „Vorschläge“ in der Suche (häufige Lebensmittel bei leerem Feld) | F15 | `gp.archive.searchSuggestions` | Archiv → „„Vorschläge“ in der Suche“: die Liste unter „Alle“ |
| „Weniger / Passt / Mehr“ mit Summenzeile im Lebensmittel-Blatt | G21 | `gp.archive.amountNudge` | Archiv → „„Weniger / Passt / Mehr““: die drei Knöpfe und die Summe unter der Gramm-Eingabe |
| Mengen-Hilfen für alle Lebensmittel (EL, TL, Tasse, Glas mit festen Gramm, „Menge nach Makros“) | G22 | `gp.archive.amountTools` | Archiv → „Mengen-Hilfen für alle Lebensmittel“: die bisherigen Abschnitte „Haushaltsmaß“ und „Nach Makros“ unter der Menge |
| „Zuletzt gegessen“ im Reiter „Mahlzeiten“ (GP-0351) | E14, F19 | `gp.preview.mealsRecent` (vorhandener Schalter) | Archiv → Abschnitt „Soll-Abgleich Video 7“ → „Mahlzeiten: „Zuletzt gegessen““: doppelt sich sonst mit der Übersicht nach Tageszeit, deshalb ab Werk aus |
| Reiter nach Tageszeit (Mahlzeiten Platz 3, GP-0335/GP-0354) | E14 | `gp.preview.mealsVariant` = Platz 3 (vorhandene Wahl) | Archiv → Abschnitt „Platz 1 der Auswahl“ → „Mahlzeiten“: nur eine Tageszeit auf einmal; ab Werk die Übersicht aller vier |
| Bisherige Seite „Fortschritt“ mit allen Karten: Wegkarte bzw. Gewichtsstrecke, Messstreifen (GP-0336), Energie-Leisten (Tiefgrün), Bilanz-Karte, Sollbereich-Karte, Leisten je Tag und Monatsstufen, Wochenkarte, Plan-Kurve, Körperwerte, Tage mit Einträgen, Wochenrückblick, Zähler bis zum ersten Abgleich, weitere Auswertungen, „Alle Zahlen“ | H25–H29 | `gp.archive.progressPage` | Archiv → „Bisherige Fortschritt-Seite“: die Seite wie bis Stufe 2 (die Vorschau-Wahlen darunter gelten dann wieder) |
| „Training eintragen“ auf „Fortschritt“ und Trainings-Zeilen auf „Heute“ | H30, Nachtrag 11 (GP-0355f) | `gp.archive.training` | Archiv → „Training auf „Fortschritt“ und „Heute““: die Karte Bewegung auf beiden Fassungen der Seite (Schutzregeln wie bisher) und die Trainings-Zeilen in der Liste auf „Heute“ (nur Stufe 2 betroffen; Schutzfall weiter ohne). Keine Sportdatenbank, kein „Beschreiben“ mit KI |
| Bisheriges Profil (Gruppen „Dein Plan“, „Du und die App“ …, Vorschau-Fassungen GP-0352 Bisher/Plan zuerst/Ich zuerst/Alltag zuerst/Hilfe zuerst, flache Liste GP-0305, Plan-Karte GP-0304, Kopf mit Ziel) | I31, I37 | `gp.archive.profileOld` | Archiv → „Bisheriges Profil“: das Profil wie bis Stufe 2; die Profil-Wahlen unter „Vorschau“ gelten dann wieder |
| Profil aus Video 10 (nach Themen: Persönliche Angaben, Einstellungen, Ziele und Tracking, Sonstiges) | Auswahl 13.12. | `gp.archive.profileTen` | Archiv → „Profil aus Video 10“: die Gliederung nach Themen statt „Oft gebraucht / Selten gebraucht“ (ab Werk aus) |
| Programmstil („Wer die Zahlen festlegt“: Geführt, Kooperativ, Manuell) | I32 | `gp.archive.programStyle` | Archiv → „Programmstil“: die Zeile unter „Ernährungsziele bearbeiten“ und die Seite unter „Weitere Einstellungen“ › Mein Ziel. Gilt schon ein anderer Stil als „Geführt“, bleibt die Zeile immer sichtbar (sonst kein Weg zurück) |
| Zielverlauf | I32 | `gp.archive.goalHistory` | Archiv → „Zielverlauf“: die Zeile unter „Ernährungsziele bearbeiten“ und unter „Weitere Einstellungen“. Der Verlauf wird weiter gespeichert (er liefert den Startwert für „Verlauf Kalorien“) |
| „Weitere Nährstoffziele“ (Ballaststoffe, Fettsäuren, Vitamine, Richtwerte) | I33 | `gp.archive.moreNutrients` | Archiv → „Weitere Nährstoffziele“: die Zeile unter „Ernährungsziele bearbeiten“. Gesetzte eigene Ziele bleiben gespeichert; ein Direktweg aus der Suche (Anker „more“) öffnet die Liste weiter |
| „Ringfarben erklärt“ | I35 | `gp.archive.ringsExplained` | Archiv → „„Ringfarben erklärt““: die Zeile unter „Ziele und Tracking“ |
| „Was möchtest du noch erreichen?“ (Ausgewogener essen, Mehr Energie im Alltag, Dranbleiben, Kräftiger werden) | I36 | `gp.archive.wishes` | Archiv → „„Was möchtest du noch erreichen?““: die vier Schalter unter „Meine Angaben“. Geprüft: Die Antwort (`wishes`) liest nur `NewPersonalDataView` (Anzeige) und `Z2StartTrim` (Frage im Fragebogen der Stufe 2 aus); kein Plan, kein Vorschlag, kein Proxy nutzt sie. Gespeicherte Antworten bleiben |
| Darstellung, Widgets, „Übersicht anpassen“, Live-Aktivität, Erscheinungsbild, Übertrag übriger Kalorien (bisher „Darstellung und Einheiten“) | I37 | `gp.archive.settingsExtras` | Archiv → „Darstellung, Widgets und mehr“: eine Zeile unter „Einstellungen“. Ist Live-Aktivität, Übertrag oder ein eigenes Erscheinungsbild gerade an, steht die Zeile auch ohne Schalter da (damit es sich ausschalten lässt) |
| Seiten ohne Wirkung unter „Weitere Einstellungen“: Apple Watch, Siri und Kurzbefehle, Feineinstellungen zum Essen | I37, Nachtrag 10 (GP-0355f) | `gp.archive.settingsNoEffect` | Archiv → „Einstellungen ohne Wirkung“: die Zeilen wieder unter „Weitere Einstellungen“ (Apple Watch erst, wenn die Uhr-App mitkommt, `WatchDelivery`). Feste Mahlzeiten und Mahlzeit einplanen stehen seit GP-0370 wieder da, weil „Heute“ Geplantes zeigt. Geprüft (`Z2ProfileTen.noEffectPages`): Watch und Siri sind reine Erklärseiten; „Ideen auf Heute“ liest nur die archivierte Ideen-Karte, die Plan-Vorlieben stehen auch im Wochenplan. Mit eingeschalteter Ideen-Karte (`gp.archive.todayIdeas`) steht „Feineinstellungen zum Essen“ von selbst wieder da. Es bleiben: Trainingstage, Ziel und Phase (mit Sperre), Feineinstellungen zum Ziel (Untergrenze, Wochenbudget, Abgleich), Wochenplan, Rezepte, Einkaufsliste (Premium), „Das esse ich nicht“, eigene Lebensmittel und Gerichte, Eintragen (Alkohol, Tiefensensor) |
| Karten „Schritte“ und „Verbrannt“ aus Apple Health auf „Heute“ (dritte Wischseite, mit Knopf zur Freigabe) | H30, Nachtrag 11 (GP-0355f) | `gp.archive.healthBurned` | Archiv → „Schritte und Verbrannt auf „Heute““: die Karten wie bisher (Schutzfall und zahlenarme Ansicht wie bisher). Nur die Anzeige: Freigaben, Lesen aus Apple Health und Gespeichertes unverändert; verbrannte Kalorien kommen weiter nicht aufs Tagesziel (`Z2Activity.addsToGoal = false`) |
| Fortschritt aus Video 10 (Ziel → Verlauf Gewicht → Verlauf Kalorien → Energiebilanz je Woche) | Auswahl 13.12., Punkt 5 (GP-0356) | `gp.archive.progressTen` | Archiv → „Fortschritt aus Video 10“: die Seite wie in Testversion 139 statt der Auswahl (Platz 1 oben, fünf Messstreifen, „Alle Zahlen“) |

Neu ab Werk (kein Archiv, Stufe 1 von Video 10): Kopfzeile Datum wie bei Apple, Kalender-Symbol, Zeichen und Name rechts;
Kalender mit „OK“, „Heute“, Pfeilen und Wischen (Fehler „nichts antippbar, nicht blätterbar“ behoben); Kalorien-Karte
„Zugeführt / Verbleibend“ mit Nährwerten als eigener Anzeige darunter.

Neu ab Werk (Stufe 2 von Video 10):
- Mahlzeiten (E14): Übersicht Frühstück, Mittag, Abend, Zwischendurch, immer alle vier, jede mit „Eintragen“ (Blatt für
  diese Mahlzeit von heute) und höchstens vier früheren Gerichten, dann „Weitere“. „Gemerkt“ ebenso kurz.
- Suche (F15–F19): Reiter Alle, Lebensmittel, Mahlzeiten, Gemerkt, Zuletzt (statt Chips „Zuletzt“/„Gemerkt“). Listen mit
  höchstens vier Einträgen, dann „Weitere (n)“; unter „Alle“ öffnet es den Reiter. Unter „Alle“ steht nichts zweimal (was
  gemerkt ist, steht nicht noch unter „Zuletzt“); eigene Lebensmittel nur unter „Lebensmittel“ (mit Bearbeiten und
  Löschen), gemerkte Mahlzeiten nur unter „Gemerkt“.
- Eingebaute Gerichte (F18, Entscheidung der Koordination): `Resources/Dishes.json`, erzeugt mit
  `python3 Apps/GainPlate/tools/dish_values.py --dishes`, geprüft mit `--check-dishes` und `Z2Gp0355bDishValuesTests`.
  Quelle der Gerichte: die Wochenplan-Gerichte (`PlanDish.all` 76, `PlanDish.leanMore` 32, zusammen 108). Jede Zutat wird
  über die FDC-Nummer genau einem Eintrag in `Resources/BasicFoods.json` zugeordnet; Werte nur aus BasicFoods (USDA
  FoodData Central, SR Legacy 2018-04), Mengen aus dem Rezept der App, eine Portion = das ganze Rezept, Menge beim
  Eintragen änderbar (Portions-Bestätigung wie bei eigenen Gerichten). Alle 109 Gerichte drin, keines weggelassen (seit dem
  USDA-Lauf 48668235115 mit den 10 fehlenden Grundlebensmitteln; fehlt künftig eine Zutat, bleibt das Gericht weg, keine
  Schätzung). Ein Hinweis einmal unter der Liste: „Mengen: unser Rezept, Werte: USDA.“ Leichtere
  Gerichte stehen ohne Kennzeichnung wie alle anderen in der Liste (kein Angebot zum Abnehmen). Ohne Netz, kein Suchwort
  verlässt das iPhone für die Gerichte.
- Lebensmittel-Blatt der Suche (G20–G24): Menge ganz oben, leer bis zur Wahl (keine 100 g vorgegeben, „Eintragen“ erst mit
  Menge); darunter nur belegte Haushaltsmaße mit Anzahl in halben Schritten: bei Grundlebensmitteln die USDA-Maße aus
  `BasicFoods.json` (Feld `portions`, Name und Gramm genau aus der Liste, z. B. „1 EL (13,5 g)“, sortiert EL, TL, Stück,
  Scheibe, Tasse, fünf sofort, der Rest unter „Weitere Maße“), dahinter die älteren aus `Ingredients.json` mit gleicher
  FDC-Nummer, soweit nicht dasselbe Gewicht schon dasteht; bei Strichcode-Produkten die Portion laut Packung; darunter kcal, Eiweiß, Kohlenhydrate,
  Fett. Die USDA-Quelle steht nicht mehr auf dem Blatt, sondern im Profil unter Rechtliches → „Quellen und Methoden“
  (Einträge „Lebensmittel ohne Netz“ und „Gerichte in der Suche“). Packungswerte nennen weiter Open Food Facts (Lizenz).

Erledigt (F18, USDA-Lauf 48668235115): die 10 fehlenden Grundlebensmittel (`beans` → `kidneybeanscanned`, `cocoa` →
`cocoa`, `nuts` → `mixednuts`, `peas` → `peasfrozen`, `pesto` → `pesto`, `puddingrice` → `puddingrice`, `quark` →
`cottagecheesedry`, `spaetzle` → `eggnoodlesdry`, `turkey` → `turkeybreastraw`, `wraps` → `flourtortilla`, jeweils dieselbe
FDC-Nummer wie in `Ingredients.json`) stehen in `BasicFoods.json` (475 Einträge); alle 109 Gerichte sind in `Dishes.json`.

Neu ab Werk (Stufe 3 von Video 10):
- Fortschritt (H25–H29), nur Testversion (neue Oberfläche, Stufe 2): 1) „Dein Ziel“: groß, was noch fehlt („Noch … kg
  bis … kg“), darunter die Strecke Start → Jetzt → Ziel mit Ziel-Fähnchen; das aktuelle Gewicht ist nur ein Haltepunkt
  (H27). 2) „Gewicht“: aktuelles Gewicht klein rechts, Kapseln Woche, Monat, Jahr, Gesamt, Kurve mit Wiegungen, Trend und
  gestricheltem „geplantem Weg“ (derselbe Weg wie der Wochen-Abgleich, `Z2PlanCourse.sollKg`; nie „Sollkurve“ genannt; nur
  mit Prognose-Erlaubnis), „Gewicht eintragen“, „Alle Wiegungen“; darunter Gewichtsveränderungen und BMI. 3) „Verlauf
  Kalorien“: gegessene kcal je Tag als Säulen gegen die Linie „Tagesziel zum Start“ (aus dem gespeicherten Zielverlauf:
  letzter Eintrag „Neuer Plan“/„Neu gestartet“; fehlt er, der früheste gespeicherte Wert bzw. das heutige Tagesziel, jeweils
  so beschriftet), Schnitt je Tag (abgeschlossene Tage); „Energiebilanz“: je Woche gegessen gegen gerechneten Verbrauch
  und die Änderungen im Verbrauch in einer Karte. Danach Fortschrittsfotos.
- Fehler „Jahr tat nichts“ (H26), Ursache: Die Kurve hatte keine feste Zeitachse; Swift Charts legte sie um die
  vorhandenen Wiegungen. Liegen alle im letzten Monat, sahen Monat, Jahr und Alles gleich aus. Jetzt reicht die Achse
  über den ganzen Zeitraum (auch auf der bisherigen Seite der Stufe 2). „Alles“ heißt jetzt „Gesamt“.
- Gewicht eintragen (H29): Rädchen (ganze Zahl und Zehntel) mit Umschalter kg/lb (dieselbe Einstellung wie im Profil);
  bei einer neuen Wiegung freiwillig ein Foto dazu. Es wird als Fortschrittsfoto (vorne) mit dem Datum der Wiegung im
  App-Ordner gespeichert (`ProgressPhotoFiles`), nie gesendet; vor dem ersten Foto die Seite „Wo deine Fotos liegen“.
- Profil (I31–I37): „Persönliche Angaben“ (Meine Angaben), „Einstellungen“ (Einheiten, Sprache, Zahlenarme Ansicht,
  Weitere Einstellungen), „Ziele und Tracking“ (Ernährungsziele bearbeiten, Ziel und aktuelles Gewicht, Apple Health,
  Erinnerungen, Gewichtsverlauf), „Sonstiges“ (Quellen und Methoden, Hilfe, PDF-Bericht, Rechtliches, Abo, Export und
  Sicherung, Alle Daten löschen zuletzt). Im Schutzfall „Sonstiges“ mit der Hilfe zuerst. „Zahlenarme Ansicht“ bleibt
  (gehört zum Schutz, `ProtectionGate.numberFree`), „Weitere Einstellungen“ bleibt (dort liegen wirksame Einstellungen wie
  „Das esse ich nicht“ und Trainingstage; viele Hilfetexte verweisen dorthin). Unten im Profil (nur Test-Fassungen) eine
  leise Zeile: „Manches ist ins Archiv gewandert …“.
- Name (A1): Anzeigename „Kalorama“ (App, Widget, Uhr, Komplikationen), Rückfallname in `AppName`, alle sichtbaren Texte
  DE/EN. Unverändert: Bundle-Kennung, Produkt-Kennungen, App-Gruppe, Ordner- und Zielnamen, Dateiendung
  `.gainplate-backup`, Kennung des Dateityps, URL-Schema `gainplate://`, Kennungen der Widgets, Store-Texte.

Ebenso (G22, gleicher Lauf): belegte Haushaltsmaße aus food_portion.csv für 353 von 475 Grundlebensmitteln (606 Maße:
Tasse 347, Stück 125, EL 73, Scheibe 41, TL 20; weggelassen u. a. oz, fl oz, NLEA serving, fillet). Rührei
(`eggscrambled`): 1 EL 13,7 g, 1 Stück (groß) 61 g, 1 Tasse 220 g. Für später: Lebensmittel ohne belegtes Maß (z. B.
Wachtelei, Wasser nur mit der Tasse aus `Ingredients.json`) zeigen weiter nur die Gramm-Eingabe.

## GP-0370 (22.12.2026): eine gültige Fassung

- Ausgelieferte Fassungen (TestFlight, App Store) zeigen immer neue Oberfläche, Stufe 2, „Kreide und Kobalt“
  (`NewSurface.released`); gespeicherte alte Schalter wirken nur noch in Entwicklungs-Läufen.
- Heute: der Tag als Teller (`Z2PlateDay`, `Z2PlateDayView`): Rand = Tagesziel, je Mahlzeit ein Stück, kräftiger Anfang = Eiweiß,
  grüner Bogen = Sollbereich. Darunter „Geplant“ mit „Gegessen“ und „Entfällt“ (`Z2PlannedRow`).
- Eintragen: Suchfeld mit Strichcode, Foto, „Oft um diese Zeit“ (`Z2OftenNow`), „Weitere Wege“ mit Speisekarte, Packung, Text.
- Mahlzeiten: „Planen“ (Wochenplan, Einkaufsliste, feste Mahlzeiten). Fortschritt: Zeile Wochen-Abgleich, „Weitere Auswertungen“.
- 475 Grundlebensmittel (USDA) an, Abgleich mit der Quelle grün (Lauf 50998872430); außerhalb von Deutsch englische Namen.
- Apple Watch: Die Uhr-App ist nicht eingebettet, darum nennt die App sie nirgends (`WatchDelivery`).
- Bleiben aus: Abnehmen (`LoseRules.released`), Prozentanzeige beim Auswerten, Sport auf das Tagesziel, Serien auf „Fortschritt“,
  Tiefensensor ab Werk, Tagesnote.

Kern-Wünsche (nicht selbst geändert): (1) öffentlicher Weg, die Kern-Texte bei einem Sprachwechsel sofort zu erneuern; bis dahin
gibt `CoreLanguage` sie beim nächsten Öffnen mit. (2) `Reminders`: Zustand „abgelehnt“ als fertiger Hinweis-Baustein für alle Apps.

Nachbesserung nach den ersten Fotos (22.12.2026): Verweise auf der Bezahlseite in einer Zeile (`gp370.pay.*`), Mahlzeit-Karten auf „Heute“ ohne Listen-Pfeil und in voller Breite,
kein Inhalt mehr unter der Uhrzeit („Heute“, „Fortschritt“), Ergebnis, Wochenplan und Rezepte mit demselben Seitenhintergrund wie die übrigen Seiten.
Offen: Auf „Erinnerungen“ ist im Erklärsatz das „p“ von „pausierbar“ unten links weiter angeschnitten; größere Zeilenränder in `SimpleSettingsPage` haben laut Foto 11 nichts geändert, Ursache ungeklärt.
Offen: Im Wochenplan wird ein langer Gerichtname getrennt („Nüs-sen“, Foto 10).

## GP-0371 (22.12.2026): Nachprüfung, Lauf 2

Auftrag aus den Prüfberichten Funktion (P12–P19 und Reste) und Aussehen (D7–D12). Umgesetzt wie dort beschrieben, bis auf:

**Abweichungen von einer D-Aufgabe, mit Grund**
- D7: „Kalorien im Monat“ bleibt farbig (Wahl des Inhabers 13.12.). Geändert: ruhige Pastelltöne in derselben Reihenfolge,
  eine Zeile Legende, Wochentage darüber. Der fehlende 1. kam von doppelten Kennungen im Raster (`Z2MonthCells`): in jedem
  Monat, der nicht am ersten Wochentag beginnt, fehlten so viele Tage, wie Leerfelder davor standen; unabhängig von der Zeitzone.
- D12: Gruppen „Häufiges zuerst“ bleiben (Wahl 13.12.). Nur die zwei Ziel-Zeilen sind zu „Mein Ziel“ zusammengelegt.
- D12, Fortschritt „Alle Zahlen“: unverändert, der Inhaber wollte die Statistik so behalten.
- D12, Zeile „Mahlzeit eintragen“ auf Heute: bleibt, denn der Knopf in der Mitte öffnet die Kamera, nicht das Eintragen-Blatt.
- D9: keine fotografierten Teller für Rezepte (keine Bilder kaufen, erzeugen oder laden); überall der selbst gezeichnete Teller.
- D10: Kopfbild als Tellerring mit Foto und Plakette mit Monatspreis fehlen, weil die Bezahlseite im Kern liegt (siehe unten).

**Wünsche an den Kern** (hier nichts geändert)
- `PaywallView.calmTop`: statt eines Symbols eine eigene Ansicht der App erlauben (Tellerring).
- `PaywallView`: Plakette am Jahresabo mit dem Monatspreis in Zahlen, aus StoreKit gerechnet, nie als fester Text.
- `Components/Trust.swift` und `CoreSettingsView`: Funkel-Sterne durch ein neutrales Symbol ersetzen.

**Offen**
- Testmodus ist absichtlich an. Sperre: `tools/einreichung_pruefen.py` und Riegel-Zeile in `STORE.md` (roter Test, wenn
  freigegeben und Testmodus noch an). `testflight.yml` prüft das nicht selbst; das wäre eine Änderung am gemeinsamen Ablauf.
- Bilder aus einem Auslieferungs-Bau und ein Widget-Bild sind ohne Änderung an `.github/` oder `scripts/` nicht möglich.
- Name und Anschrift auf der Datenschutzseite trägt der Inhaber ein.

## GP-0372 (24.12.2026): Feinschliff nach der Nachprüfung

- „Veränderung seit dem Start“ ist überall aktuelles Gewicht minus Startgewicht des Plans (`changeSinceStart`); vorher +1,5 kg
  in „Alle Zahlen“ gegen +1,8 kg im Messstreifen.
- „Käufe wiederherstellen“ sagt an beiden Stellen, was herauskam, auch „App Store nicht erreichbar“ (`Z2RestoreNote`).
- Sprachwahl in der App gilt sofort auch für Bezahlseite und Kamera (`CoreLanguage.apply`).
- „Alle Daten löschen“ entfernt auch zugestellte Mitteilungen, die Live-Aktivität und zwischengespeicherte Suchantworten.
- Aussehen: Tellerring und Monatspreis in Zahlen auf der Bezahlseite (D10), dunkles Kobalt mit dunkler Knopfschrift auch im Kern,
  kräftigerer Nebentext, Profil mit Titel wie „Fortschritt“, engere Abstände auf „Heute“, „Mahlzeiten“ und „Erinnerungen“.
- Kern, rückwärts verträglich: `EnvironmentValues.paywallHero`, `PaywallContent.monthlyPriceFormat`. Damit sind die ersten zwei
  Kern-Wünsche aus GP-0371 und Wunsch (1) aus GP-0370 erledigt.

## GP-0373 (25.12.2026): der Teller ist die App

Die Wahl des Inhabers vom 13.12. (Aufbau, Farben, Reihenfolge) gilt weiter; geändert ist, wie es aussieht.

- **Leitbild:** ein Porzellanteller von oben (`Z2PlateRing`). Der Rand ist der Tag; jede Mahlzeit ist ein Stück davon, gefüllt
  mit dem eigenen Foto, sonst kobaltblau. Der grüne Bogen auf dem Porzellan ist der Sollbereich; ist der Tag darin, wird der
  ganze Rand grün. Derselbe Teller steht auf Start, Heute, Ergebnis, Fortschritt, Wochenplan, leeren Seiten und Bezahlseite.
- **Abstand zu den anderen Essens-Apps:** dort liegt ein Gericht im Bild (Rezeptheft, Ketoblick, Menuewahl, Gruenteller), hier
  liegt der ganze Tag auf einem Teller.
- Gezeichnete Speisen: mit GP-0374 wieder entfernt.
- **Heute:** Teller frei auf der Seite, darunter „Oft um diese Zeit“ mit Plus (`Z2TodayQuick`, nie im Schutzfall), Mahlzeiten einer
  Tageszeit als eine Karte, Summe nur bei mehreren.
- **Ergebnis:** das Foto liegt auf dem Teller, der Rand zeigt den Anteil am Tag (nur, wo Zahlen gezeigt werden).
- **Kern, rückwärts verträglich:** `PaywallContent.calmBrief` (ab Werk aus).
- Fotoauswahl für die Design-Prüfung: `[fotos:teller-]` (25 Bilder).

## GP-0374 (25.12.2026): Entwurf „Dein Tag auf einem Teller“, Fassung 2

Auswahl des Inhabers vom 13.12. bleibt bindend. Geändert ist das Bild der Seiten, nicht der Umfang der App.

- **Leitbild:** Die Mahlzeiten liegen als Tortenstücke mit dem eigenen Foto auf einem weißen Teller (`Z2PlateRing`, `Z2PlateDay`);
  ohne Foto ein hellblaues Stück mit dem Namen. Der grüne Bogen am Rand ist der Zielbereich und heißt dort „Ziel“. Geplantes liegt
  gestrichelt dahinter und zählt nicht mit. Die App zeigt nie eine erfundene oder gezeichnete Speise.
- **Wörter:** „Zielbereich“ statt „Sollbereich“, „Gegessen“ statt „Zugeführt“ (Bestätigung des Inhabers steht aus).
- **Über dem Bereich:** Bernstein nur als kleiner Ring oder Punkt mit Strich, dazu immer Zahl oder Wort. Keine Flächen, keine Warnung.
- **Heute:** Zahl und ein Satz über dem Teller, Woche als sieben kleine Teller, eine Liste „Gegessen“ mit der Tageszeit je Zeile.
- **Ergebnis:** Foto 240 hoch, Blatt darüber; erkannte Lebensmittel mit „Ändern“; Alles, ¾, ½, Andere; „Danach noch … kcal“.
- **Fortschritt:** Veränderung und Kurve oben, „Deine Woche“ vor dem grünen Band, Monat als Ringe mit Legende, vier Messstreifen
  (die Veränderung seit dem Start steht nur noch oben), „Alle Zahlen“ klappt auf.
- **Profil:** Gruppen des Inhabers; oben der kleine Teller mit dem eigenen Zielbogen, sonst keine Symbole.
- **Willkommen und Bezahlseite:** derselbe Beispieltag; „Willkommen“ nennt Test und Verlängerung. Bei größter Schrift stehen auf der
  Bezahlseite Preise und Bedingungen vor den Vorteilen (Kern, nur bei `PaywallContent.calmBrief`).
- **Beispielpreise** in `Recipe.swift` und `Config/Store.storekit`: 29,99 € und 8,99 €. Die App zeigt immer den Preis aus dem App Store.
- **Bildschirmfotos:** `-shotPlateDay first|beforeLunch|day|planned|inside|over` (`ScreenshotPlateDay.swift`) ersetzt den Bestand bei
  jedem Start ganz, in acht Sprachen. Aktuelle Namen siehe GP-0376.
- Fotos: `Resources/DemoPhotos`, Quellen und Lizenzen in `LIZENZEN.md` daneben.

## GP-0375 (25.12.2026): Meisterentwurf „Kalorama“

Wo dieser Abschnitt GP-0373 oder GP-0374 widerspricht, gilt dieser. Preise, 50-kcal-Rundung und Rechenregeln sind unverändert.

- **Teller:** Der offene Zielbereich ist eine zartgrüne Kapsel mit dem Wort „Ziel“ davor; ist der Tag darin, ist der ganze Rand
  grün, darüber bernsteinfarben mit eigenem Stück „+400“. Kleine Teller tragen Haken, Pfeil hoch oder Pfeil runter; der laufende
  Tag hat keinen Rand und keine Wertung, nur einen blauen Punkt.
- **Heute:** Titel links, Kalender rechts als runder Knopf. Bei größter Schrift erst Zahl, Teller, Gegessenes und Geplantes, dann
  Nährwerte und die Woche als Zeilen mit Wort. Einträge ohne Foto zeigen den Anfangsbuchstaben, keine erfundene Speise.
- **Kamera:** Sucher 3:4 mit Kreis, darunter Fotos, Auslöser, Strichcode. Suchen, Gemerkte, Beschreiben und Kamerawechsel liegen
  hinter „…“. Unter dem Auslöser steht ein kurzer Datenschutz-Satz (`Z2CapturePrivacy.short`) mit „Mehr“ zum vollen Text.
- **Zustimmung:** vier Aussagen, „Ganz genau“ klappt alle Einzelheiten auf. Eine Quelle für Zustimmung, Kamera, Textfelder und
  Profil › Datenschutz: `Z2ConsentGuide`. Ändert sich das Datenblatt oben, ändern sich die Texte `gp375.consent.*` mit.
- **Ergebnis:** Tagesteller mit herausgezogenem neuem Stück am Foto, Eiweiß neben den Kalorien, Fett-Frage ohne Vorauswahl.
- **Fortschritt:** Tage im Zielbereich als sieben Teller, Gewicht mit Kurve, die zwei Wochen davor; Messwerte und alle Zahlen
  zum Aufklappen darunter.
- **Bezahlseite:** zwei Kacheln, der Test als Weg mit Datum und erster Abbuchung; der Kaufknopf nennt weiter den Preis.
- **Kern, rückwärts verträglich (ab Werk wie bisher):** `ScanFlowConfig.captureStyle/capturePrivacyShort/consentGuide`,
  `PaywallContent.calmTiles`, `TabShell.alignsLabels`.
- **Bildschirmfotos:** `-shotConsentDetails YES`, `-shotConsentScroll middle|end`.

## GP-0376 (25.12.2026): Neubau nach dem Entwurf (gültiger Stand der Oberfläche)

Wo dieser Abschnitt älteren widerspricht, gilt dieser. Farben, Preise, Rechenregeln, Zustimmung und Kern sind unverändert.

- **Heute:** „Zielbereich“ mit Grenzen links vom Teller, eine Linie führt zum Bogen; darunter ein Satz. „Auch beim Eiweiß“ steht nur,
  wenn das Geplante das Eiweißziel wirklich erreicht. Die Wochenleiste zeigt Tag und Zeichen statt kleiner Teller.
- **Ergebnis:** Kalorien, Eiweiß, Öl-Frage, dann zwei Zeilen mit „Ändern“: gegessene Menge und Zutaten. Zutaten haben eine eigene
  Seite „Stimmen die Mengen?“ (`Z2ItemsPage`) mit Lineal in 5-g-Schritten; erst „Übernehmen“ ändert das Ergebnis.
- **Fortschritt:** Woche in Tellern, Gewicht mit gepunktetem Weg zum Zielmonat (`Z2WeightPath`, nur mit erlaubter Prognose), drei
  Wochen Kalorien im grünen Band (`Z2DaysInBand`), Durchschnitt der Woche mit BMI (`Z2WeekAverageRows`). Die älteren Karten
  stehen nur noch auf der bisherigen Seite (Archiv). Kleine Teller zeigen höchstens drei Stücke.
- **Kamera:** „Lebensmittel suchen“ steht unter dem Auslöser, nur Gemerkte und Beschreiben liegen noch hinter „…“.
- **Bezahlseite:** Tagesgrenzen für Test und Abo stehen beim Gratis-Satz (`gp376.pay.free`).
- **Größte Schrift:** Teller ohne Worte, Zielbereich, Satz und Nährwerte darunter; die Woche als Zeilen mit Zeichen.
- **Bildschirmfotos:** Namen `01-` bis `61-` am Ende von `screenshots.txt`; `-shotScrollTo items` öffnet die Zutaten-Seite.

## GP-0377 (25.12.2026): Heute, Ergebnis und Bezahlseite neu aufgeteilt (gültiger Stand)

Wo dieser Abschnitt älteren widerspricht, gilt dieser. Farben, Preise, Rechenregeln und Zustimmung sind unverändert.

- **Kalender (GP-0378, Auswahl des Inhabers 13.12., Punkt 2):** Der Monat klappt an Ort und Stelle auf, kein eigenes Blatt. Solange
  er offen ist, ist der Monat der Titel, rechts stehen Symbol (Woche, Monat, Jahr) und „OK“; darunter Dreiecke mit
  „Monat | Jahr“, Wischen und „Heute“. Ein Tag angetippt: gewählt, der Monat bleibt offen bis „OK“. Der Tag darunter
  rutscht ganz unter den sichtbaren Bereich.
- **Über dem Zielbereich:** Der Überschuss läuft als zweiter Bogen außen um den Teller (`Z2PlateDay.excessShare`), darunter ein
  ruhiger Satz ohne Wertung. Balken über dem Richtwert zeigen ihn als Kerbe (`Z2MacroInfoCard.notch`).
- **Heute:** Teller 280 pt, daneben nur das Wort „Zielbereich“, die Grenzen im Satz. Nährwerte und Fotoknopf:
  siehe GP-0379.
- **Ergebnis:** Kalorien und Eiweiß gleich groß nebeneinander, die gegessene Menge direkt wählbar, „8 Zutaten prüfen“ unter dem Namen.
- **Bezahlseite:** ein großer Teller mit herausgezogenem Stück, das Foto nur einmal. „Suche, Strichcode und Tagebuch bleiben
  gratis“ steht oben (`gp376.pay.sub`), die Tagesgrenzen unten (`gp376.pay.free`).
- **Wörter:** „98-mal eingetragen“ statt „98 ×“, „Eintragen“ statt „Gegessen“ am Geplanten.
- **Kern, rückwärts verträglich:** `TabShell.liftsScanButton` (ab Werk `true`, hier seit GP-0379 ungenutzt); im Fotolauf ist der Auslöser weiß wie im Gebrauch.
- **Bildschirmfotos:** `02b-heute-darueber`, `02c-kalender`.

## GP-0379 (25.12.2026): Wahl des Inhabers wiederhergestellt (gültiger Stand)

Festgelegt vom Inhaber (Video 10.12., Auswahl 13.12.); nicht ohne seine neue Wahl ändern.

- **Menüleiste:** Der runde Fotoknopf ragt etwas über die Leiste, mit schmalem Rand in der Farbe der Leiste.
- **Heute:** Eiweiß, Kohlenhydrate und Fett stehen alle drei im ersten Bild, klar kleiner als die Hauptzahl; antippen öffnet die
  Tagesübersicht. Auf niedrigen Bildschirmen wird dafür der Teller kleiner (`Z2PlateDayView.besidesPlate`).
- **Profil:** „Oft gebraucht“, „Selten gebraucht“, „Rechtliches und Löschen“, ohne Plan-Karte. „Darstellung und Einheiten“ enthält
  wieder das Erscheinungsbild (`Z2DisplayUnitsPage`).
- **Kalender:** Der Knopf zum Zuklappen heißt wieder „OK“.

## GP-0380 (25.12.2026): Bezahlseite, Ergebnis und Teller (gültiger Stand)

Wo dieser Abschnitt älteren widerspricht, gilt dieser.

- **Bezahlseite:** wieder Foto, kcal-Schild und herausgezogenes Tellerstück zusammen, darunter „Jedes Foto wird ein Stück auf
  deinem Teller.“; das Freie und die Tagesgrenzen stehen beide in `gp376.pay.free`.
- **Ergebnis:** Kalorien sind die einzige große Zahl, Eiweiß, Kohlenhydrate und Fett klein in einer Zeile darunter. Dann die Zutaten
  mit Namen und „8 Zutaten prüfen“, die Menge, erst danach die Öl-Frage. „Danach fehlen noch …“ rollt mit; über dem
  festen Knopf läuft der Inhalt weich aus (`Z2FootFade`, auch auf der Zutaten-Seite).
- **Über dem Zielbereich:** Der Rand bleibt bis zum Ende des Bereichs grün, der Überschuss schließt orange an
  (`Z2PlateRing.overRim`). Kleine Teller (Kalender) tragen weiter den ganzen orangen Rand mit Pfeil.
- **Kleine Teller:** jede Mahlzeit ist ein Stück; erst ab der siebten stehen die kleinsten zusammen (`miniLimit`).
- **Heute:** Unter „Zielbereich“ stehen die Grenzen klein in Zahlen, wenn der Satz sie nicht nennt und der Teller Platz lässt.
- **Mahlzeiten:** „98-mal eingetragen“ entfällt; die Zeile zeigt Foto (falls vorhanden), Name und kcal.

## GP-0381 (25.12.2026): Der Teller auf jeder Seite, weniger auf einmal (gültiger Stand)

Wo dieser Abschnitt älteren widerspricht, gilt dieser.

- **Ergebnis:** „Danach fehlen noch …“ steht direkt unter der Kalorienzahl. Die Öl-Frage ist erst eine ruhige Zeile unter der
  Menge und klappt nach der Wahl der Menge oder auf Tipp auf (`fatRow`); an der Rechnung ändert sich nichts.
- **Mahlzeiten:** Der Rand um jedes Gericht ist der heutige Teller: grau gegessen, blau dieses Gericht, orange dahinter
  (`Z2DishRim`). Ohne Zahlen oder ohne Plan nur das Foto.
- **Kalender:** Unter dem Monat steht der angetippte Tag mit Summe und Mahlzeiten (`Z2CalendarDay`); der Monat bleibt bis „OK“ offen.
  „Blaue Fläche: ohne Foto eingetragen“ steht nur da, wenn ein Teller eine solche Fläche hat.
- **Profil:** Die Gruppen des Inhabers bleiben. „Mein Ziel“ in „Oft gebraucht“ trägt den Zielteller groß, mit Grenzen und Zielgewicht.
- **Größte Schrift:** Bezahlseite ohne Monatspreis über dem Jahrespreis (`Recipe.paywall(largeType:)`), Auslauf im Ergebnis höher,
  „Zielbereich“ auf „Heute“ in den größten Stufen ganz unter dem ersten Bild.

## GP-0382 (25.12.2026): Weniger Erklärung, eine Zeile „Genauigkeit“ (gültiger Stand)

Wo dieser Abschnitt älteren widerspricht, gilt dieser.

- **Zurück auf den Stand vor GP-0381:** „Mahlzeiten“ ohne Ringe und Erklärsatz, mit dem Foto in 56 pt; Abstand zwischen Wochenwerten
  und BMI; „Mein Ziel“ im Profil als kompakte Zeile. `Z2DishRim` ist nur noch Code mit Tests, nirgends eingebaut.
- **Ergebnis:** Unter der Zahl stehen nur Restbedarf und Nährwerte. Spanne, Öl-Frage, Rechenweg und Quelle liegen in der Zeile
  „Genauigkeit“; „1 Frage offen“ zeigt, dass die Öl-Frage wartet. Der Circa-Hinweis bleibt auch zugeklappt sichtbar
  (Entscheidung Niels 2.12.2026). Fragen zur Portion oder Tellergröße stehen weiter offen da. An der Rechnung ändert sich nichts.
- **Fester Knopf im Ergebnis:** Die folgende Karte beginnt ganz darunter (`foldGap`). Größte Schrift: Foto als Streifen, Name und
  Restbedarf wachsen bis Stufe 3 der Bedienungshilfen, damit der Satz ganz zu sehen ist.
- **Kleine Teller:** Der Rand ist neutral, gewertet wird nur mit dem Zeichen (Haken, Pfeil hoch, Pfeil runter), auch im Fortschritt.
- **Heute:** Läge der Name der ersten Mahlzeit hinter dem Fotoknopf, rückt die Liste etwas nach unten (`Z2FirstMealRow`).
- **Fortschrittsfotos:** Farben, Umschalter und Knöpfe wie auf den übrigen Seiten.

## GP-0383 (25.12.2026): Farbige Ringe zurück, Tellerstücke, eine Zeile für Einzelheiten (gültiger Stand)

Wo dieser Abschnitt älteren widerspricht, gilt dieser. Festlegungen des Inhabers (GP-0379) und die Schutzregeln sind unverändert.

- **Kleine Teller (Kalender, Fortschritt):** Der Rand ist wieder farbig wie im Einstieg versprochen: grün im Zielbereich, orange
  darüber, grau darunter (`Z2PlateRing.smallRim`). Haken und Pfeile bleiben.
- **Ergebnis:** größerer Teller, Zahl, Restbedarf, Menge, dann die eine offene Frage (auch Öl) direkt. Nährwerte, Zutaten, Spanne,
  Rechenweg und Quelle liegen in „Nährwerte, Zutaten, Genauigkeit“; zugeklappt stehen dort Eiweiß, Zahl der Zutaten und der
  Circa-Hinweis (Entscheidung Niels 2.12.2026).
- **Größte Schrift im Ergebnis:** „Menge und Zutaten“ über dem Knopf rollt zur Menge.
- **Mahlzeiten:** Jedes Gericht ist ein Stück des Tellers, so breit wie seine Kalorien (`Z2MealPiece`); oben rechts der Teller von
  heute, auf den das Plus es legt. Ohne Zahlen (Schutzfall, zahlenarm) das runde Foto und kein Teller. `Z2DishRim` ist entfernt.
- **Profil:** Auf dem Teller in „Mein Ziel“ liegen die Mahlzeiten von heute, mit dem Zielbogen am Rand; sonst wie vom Inhaber gewählt.
- **Fotoknopf:** Der Auslauf über der Leiste ist unten deckend (`z2BottomFade`), der Knopf liegt nie auf einer Zeile.
- **Bezahlseite:** Das Freie steht in normaler Größe unter der Überschrift, klein bleiben nur Tagesgrenzen und Pflichtangaben.

## GP-0384 (25.12.2026): Beispielgerichte von oben auf dem runden Teller (abgelöst durch GP-0385)

- **Zwei Arten Beispielbilder:** `essen-*.jpg` (mit KI erzeugt, von oben, runder Teller) für alles, was auf dem Tagesteller liegt oder als
  Teller in einer Zeile steht: Willkommen, Zustimmung, Bezahlseite, Heute, Kalender, Mahlzeiten, Fortschritt. `demo-*.jpg` (echte
  Aufnahmen) nur, wo ein Kamerafoto gemeint ist: Kamera, Foto im Ergebnis und auf der Bezahlseite, Fehlerseiten, `-qaPhoto`, und der
  übliche Beispielbestand ohne `-shotPlateDay`.
- **Ausschnitt:** Der Tellerrand liegt genau auf dem Kreis im Quadrat. Rund beschnitten steht der ganze Teller da, als Stück
  (`Z2PlateDay.fit`) füllt das Gericht das Stück. Darum keine Durchsichtigkeit und kein eigener Code; Fotos der Nutzer laufen gleich.
- **Ergebnis:** Das neue Stück trägt weiter das eben gemachte Foto, wie bei jedem Nutzer; die früheren Mahlzeiten sind Tellerbilder.
- **Beispielwerte:** nur, was zu sehen ist: Toast 250, Kichererbsen-Curry 360, Falafel-Bowl 905, Salat 560, Hähnchen ohne Beilage;
  heute zusammen weiter 1.850 kcal und 91 g Eiweiß. Rezepte im Wochenplan behalten den gezeichneten Teller.
- **Offen vor den Store-Bildern:** `docs/store-bilder-plan.md` erlaubt dort nur gemeinfreie Essensfotos (E16). Die Regel ist unverändert;
  Bilder mit `essen-…` gehen erst nach einem Ja des Inhabers in den Store.

## GP-0385 (26.12.2026): Teller frei, Kalender als Ringe, randlose Beispielbilder (ergänzt durch GP-0386)

- **Ergebnis:** Das Foto steht frei. Der Teller steht auf dem Blatt neben Name und Zahl und berührt weder Uhrzeit noch „…“. Die Ölfrage
  ist eine Zeile, bis die Menge gewählt oder die Zeile angetippt ist. Größte Schrift: kein Fotostreifen, dafür der Teller.
- **Kalender, Monat:** je Tag ein Ring mit Füllstand und Zeichen (`Z2DayRing`). Fotos zeigt nur der angetippte Tag darunter: sein Teller
  neben den Mahlzeiten. Die Erklärung der blauen Fläche entfällt.
- **Heute:** Der Abstand über „Gegessen“ wird gemessen statt gerechnet (`Z2ListMarks`), damit der Fotoknopf keinen Namen verdeckt. Größte
  Schrift: Teller 184, damit „Zielbereich“ im ersten Bild steht.
- **Beispielbilder:** `essen-*.jpg` sind ganz mit Essen gefüllt (kein Tellerrand, kein Tisch); `demo-scan.jpg` zeigt dasselbe Tofu-Gericht
  ganz, mit Teller. Von Kamerafotos kommt nur die Mitte als Stück auf den Teller (`Z2PlateImages.zoom`).
- **Beispielwerte:** Haferbrei mit Obst 520, Brot mit zwei Spiegeleiern 370, Tofu-Pfanne 600, Kichererbsen-Curry mit Reis 360; heute weiter
  1.850 kcal und 91 g Eiweiß, geplant Lachs 940.
- **Offen im Kern:** Preiskarten, Schließen-Knopf und Titel der Bezahlseite sind dort fest neutralgrau und schwarz; die Zustimmungsseite
  schneidet beim Rollen oben hart ab. Weiter offen: `essen-…` im Store erst nach einem Ja des Inhabers (E16).

## GP-0386 (26.12.2026): Die Woche als Teller, größeres neues Stück, Öl in einer Zeile mit den Nährwerten (ergänzt durch GP-0387)

- **Fortschritt, „Diese Woche im Schnitt“:** statt der Tabelle ein Teller (`Z2WeekPlate`, `Z2WeekAverageRows`): ein Durchschnittstag, jede
  Tageszeit ein Stück mit dem Foto ihrer größten Mahlzeit, daneben ihre Kalorien. Die Zeilen ergeben zusammen genau den Schnitt. Gemessen
  am Zielbereich (Entscheidung des Inhabers vom 13.12.); Verbrauch und „Bleibt für den Aufbau“ stehen in „Alle Zahlen“.
- **Ergebnis:** Das neue Stück liegt mit Faktor 1,3 über dem Teller. Die Nährwerte stehen immer da, unter „Nährwerte, Öl, Zutaten“; die
  Ölfrage klappt dort auf, sobald die Menge gewählt oder die Zeile angetippt ist. Der Circa-Hinweis bleibt sichtbar.
- **Willkommen:** ein Halbsatz erklärt die Breite („je mehr Kalorien, desto breiter“), sonst nirgends.
- **Beispielwerte:** Haferbrei 530, Curry 350 (sonst wie GP-0385; heute weiter 1.850 kcal, 91 g Eiweiß). Nach dem Mittag fehlen 1.240,
  mit dem Curry 890. Ergebnis und Kamera laufen mit `-shotSlot lunch`, damit dort „Mittag“ steht.
- **Beispielbilder:** `demo-scan.jpg` (viel Tisch, Schale im Kreis der Kamera) nur für den Sucher, `demo-teller.jpg` (enger) sonst.

## GP-0387 (26.12.2026): Eigene Bezahlseite, Wochenteller mit vier Bildern (ergänzt durch GP-0388)

- **Bezahlseite:** `Z2PaywallPage` ersetzt die Seite des Kerns (`Z2PaywallDoor`, nur „Kreide und Kobalt“): Farben der App hell und dunkel,
  zwei große Preiskarten, der Test als Weg von oben nach unten, ein Absatz Pflichtangaben, voller Preis auf dem Knopf. Der Kern öffnet
  seine eigene Seite nur noch aus der alten Oberfläche und nach dem ersten Ergebnis ohne Zugang.
- **Fortschritt, „Diese Woche im Schnitt“:** wie GP-0386, kleiner Teller links, rechts die Liste der vier Mahlzeiten; der Versuch mit
  Schildern auf dem Teller ist zurückgenommen. Neu: Jede Tageszeit zeigt ein anderes Gericht, solange es eines gibt (`Z2WeekPlate.picture`).
- **Beispieltag:** Zustimmung und Bezahlseite zeigen den Tag von „Heute“ (530, 370, 350, 940, 600 kcal, zusammen 2.790). Willkommen zeigt
  einen vollen Teller ohne Lücke aus vier Gerichten mit denselben Kalorien (530, 940, 350, 600; `Z2PaywallHero.welcomePlate`).
- **Dunkel:** Die Kante herausgezogener Stücke ist blaugrau statt fast weiß. **Fotoknopf:** neun Punkt Luft zum Text darüber.
- **Zustimmung:** dunkelblaue Schrift, gerollter Text läuft oben weich aus (`z2ConsentLook`).
- **Beispielbilder:** `demo-scan.jpg` und `demo-teller.jpg` neu, mit sauberem Rand der Schale.

## GP-0388 (30.12.2026): Feinschliff nach zwei Prüfern (gültiger Stand)

- **Zustimmung, „Ganz genau“:** dieselben Sätze, aber zehn Zwischentitel mit je einem Gedanken (`Z2ConsentGuide.pageSections`).
- **Bezahlseite:** oben nur, was gratis bleibt; Tagesgrenzen klein bei den Pflichtangaben; dritte Zeile nur auf der Jahreskarte.
  Größte Schrift: beide Abos ganz über dem Knopf (Überschrift und Karten wachsen bis Bedienungshilfen Stufe 3).
- **Nie die Seite des Kerns:** Alle Foto-Abläufe laufen mit `isFreeOfCharge`; den Zugang prüft nur `PremiumGate`. Verlangt der Kern
  doch seine Seite, öffnet `Z2PaywallCover` die eigene.
- **Listen:** Eine Zeile, deren Text in den Auslauf über der Menüleiste gerät, verschwindet ganz (`z2RowClear`); mehr Platz am Ende.
  Geplantes wird unter „Heute“ nicht noch einmal vorgeschlagen.
- **Willkommen:** Der Hauptknopf steht auch in größter Schrift fest unten.
- **Kalender:** Tage, Wochen, Exporte und Datumstexte immer gregorianisch (`Calendar.app`, `Date.shown`, Uhr: `WatchDays`).
- **Bewegung:** Ergebnis, Eintragen, Listen und Rückgängig-Leiste achten auf „Bewegung reduzieren“ (`Z2Motion.change`).
  Körperfett-Werte löschen mit „Rückgängig“.

## Nachprüfung 28.12.2026: N1 bis N3, K1 bis K11

- **KI-Adresse fehlt (N1):** ehrliche Meldung auf allen Wegen (Foto, Text, Gericht, Reste, Entscheidung), nichts wird eingetragen oder
  gezählt. Das Beispiel gibt es nur für Bildschirmfotos (`DemoAnswer.isAllowed`).
- **Aufnahmezeit (N2, K9):** Die Karte merkt sich Zeitpunkt und Zeitzone der Aufnahme; „Eintrag für: …“ steht auf der Karte und ist änderbar.
  Einträge merken sich ihre Zeitzone (`Meal.zoneID`) und behalten nach einer Reise Kalendertag und Uhrzeit (`MealZones`). Wiegungen,
  Körpermaße und Wasser noch nicht.
- **Wochenplan und „Passt zu mir“ (N3):** Portionen von 0,25 bis 2, Abweichung höchstens 10 %, sonst wird es gesagt. Ausschluss Soja (K5).
- **Fragebogen (K3):** Schwangerschaft, Stillzeit, Diabetes und Erkrankungen werden bei jedem Ziel gefragt. „Trifft zu“ gibt auf dem Plan den
  Hinweis, das Tagesziel vorher ärztlich zu klären.
- **Fehlender Nährwert (K4):** „keine Angabe“ in Suche, Strichcode, Etikett und Eintrag, nie „0 g“ (`MissingMacros`). Die Summen rechnen ihn
  mit 0; unter der Tagessumme steht, bei wie vielen Einträgen er fehlt (K12, Runde 4).
- **Plan (K6, K7):** Hebt die Untergrenze das Ziel über das Übliche, nennt die Plan-Seite den Grund. Eiweiß rechnet höchstens mit dem
  Gewicht bei BMI 30.
- **Datenschutz (K1, K2):** Geräte-Kennung in `PrivacyInfo.xcprivacy`, Store-Angaben und Datenschutzseite; „Löschen“ sagt, was bleibt
  (Schlüsselbund, Apple Health, Sicherungen).

### Runde 4 (28.12.2026): B1, N5, K12 bis K16

- **Gesundheitsangabe (N5):** Bei „trifft zu“ schlägt der Wochen-Abgleich bei keinem Ziel weniger vor (`WeeklyCheck.heldForHealth`). Der
  Hinweis (`HealthNote`) steht auf dem Plan und auf den Ziel-Seiten, mit einem Satz zu Diabetes und Insulin; die Angabe ist dort änderbar.
- **Foto aus der Mediathek (K13):** Der Kern übergibt keine Aufnahmezeit. Die App erkennt das Mediathek-Foto an der Bildgröße
  (`LibraryPhoto`) und fragt vor dem Eintragen, wann gegessen wurde.
- **Rezepte (K14):** keine festen Wassermengen mehr bei Gerichten, die der Wochenplan verkleinert.
- **Wochenplan (K15):** Bleibt das Eiweiß mehr als 10 % unter dem eigenen Ziel, steht der Abstand beim Tag.
- **Datenschutz (K16):** Restbedarf (Kalorien, Eiweiß) wird nicht mehr gesendet. Angegeben werden vier Arten, überall gleich
  (`PrivacyInfo.xcprivacy`, `STORE.md`, Block 2, Datenschutzseite): Fotos, andere Nutzerinhalte, Suchverlauf, Geräte-ID.

### Runde 5 (28.12.2026): N6, K17, K18, T2

- **Gesundheitsangabe (N6):** Die Angabe steht bei jeder Antwort auf dem Plan und den Ziel-Seiten (`HealthNote`): bei „trifft zu“ der ganze
  Hinweis, sonst eine kurze Zeile. Ein Tipp öffnet dieselbe Frage wie im Fragebogen; der Wochen-Abgleich rechnet sofort damit.
- **Eiweiß nach der Angabe:** Wer später „trifft zu“ angibt, bekommt das Eiweißziel ohne die höhere Stufe des Körperumbaus (`HealthProtein`).
  Ein eigenes höheres Ziel ändert die App nur nach Rückfrage; nach „Nichts davon“ bietet sie die höhere Stufe an.
- **Eine Gesundheits-Angabe (N7):** `HealthAnswer` schreibt den App-Schlüssel und die Antworten des Fragebogens immer zusammen. Widersprechen
  sie sich (alter Stand, Sicherung), gilt „trifft zu“.
- **Selbst gesetzte Tagesziele (N8):** `OwnTargets` merkt sich im Plan, welche Werte jemand selbst eingestellt, behalten oder aus dem
  Wochen-Abgleich übernommen hat. Keine neue Rechnung ändert sie; weicht ihr Vorschlag ab, fragt `OwnTargetQuestions` mit beiden Zahlen.
  Ohne geänderte Angaben wird nicht neu gerechnet.
- **Rangfolge der Tagesziele (N10 bis N13):** `TargetPriority` legt sie für alle Wege fest: 1. Gesundheitsschutz, 2. eigenes Ziel,
  3. Vorschlag. Eigene Kalorien unter der Grenze (`EffectProtection.lowestHandKcal`) hebt die App auch im geführten Programm mit Meldung an.
  Bei „trifft zu“ und mehr Eiweiß als dem vorsichtigen Wert kommt auf jedem Weg die Gesundheitsfrage statt der allgemeinen; eine bewusste
  Antwort gilt bis zu diesem Wert (`proteinHealthKept`). Selbst gesetzte Kohlenhydrate wandern nur mit Ansage beider Zahlen.
  Vorschläge der App (Wochen-Abgleich, Phase, Tempo, Programmstil, offene Frage) liegen nie unter dieser Grenze (`lowestOffer`, `offered`),
  damit der Schutz einen übernommenen Vorschlag nicht gleich wieder ändert (N14). Behaltenes Eiweiß gilt im eigenen Programm je kg (N16).
- **Ältere Pläne (N8, N9):** Beim ersten Start werden eigene Werte an der Abweichung von der Rechnung erkannt; die gespeicherte
  Eiweiß-Vorliebe zählt dabei mit.
- **Tages-Widget:** `DeviceSync` schreibt Tageswerte und Ziele; vorher tat das nur die alte „Heute“-Seite.
- **Text und Link (K17):** Unter dem Textfeld steht, dass auch Sprache, Region und eine zufällige Geräte-Kennung hinausgehen.
- **Bedien-Test (K18):** `UITests/FotoZeitfrageUITests.swift` mit `-qaAsksWhen YES`: Frage, andere Zeit, Eintrag am Vortag.
- **Berichtigte Produkte:** `ProductCorrection.changedAt` hieß `updated`; der Name kollidiert vermutlich mit Core Data. Gespeicherte Daten und
  ältere Sicherungen werden übernommen.
- **Zeitgrenzen (T2):** Eine eingebaute Bremse prüft, dass eine echte Verlangsamung trotz Vergleichsarbeit auffällt.
- **Neue Gestaltung, schwache Zustände (nur Testfassungen, `LookVariant.bold`):** `Z2BoldStates` zeigt ein gescheitertes oder abgelehntes Foto
  als eigene Karte mit Foto, Grund und nächstem Schritt und den unbekannten Strichcode als Seite mit Code zum Vergleichen und drei Schritten.
  Wege und Regeln kommen unverändert aus `Z2ErrorStates` und `NewBarcodeLogic`. Fotozeilen 82 bis 91.
- **Neue Gestaltung, Mahlzeiten (nur Testfassungen, `LookVariant.bold`):** `Z2BoldMeals` zeigt die Tageszeit von jetzt mit einer Zeile je Gericht,
  die anderen zugeklappt als Zeile. Auf- und Zugeklapptes gilt bis zum Tageswechsel (`Z2MealFolds`). Wochenplan, Einkaufsliste und feste
  Mahlzeiten stehen im Menü „Planen“. Suche, Reiter, Reihenfolge und das Plus bleiben.
  Jede Tageszeit hat denselben Kopf: Name mit Pfeil, in einer Schriftgröße und Höhe, darunter klein mit Haken „2 Mahlzeiten, 900 kcal“ (heute eingetragen; im Schutzfall und
  zahlenarm nur die Anzahl), rechts immer „Eintragen“ (E14), offen wie zugeklappt. Zugeklappt stehen dazu bis zu drei kleine Fotos des
  Eingetragenen, nie Vorschläge (`Z2BoldMealsLayout.miniSide`). Unter jeder Gruppe, der etwas folgt, steht eine Linie. Offen stehen zuerst alle Einträge von heute mit Pfeil (Antippen öffnet den Eintrag;
  sie ergeben die Summe), darunter unter „Wieder eintragen“ frühere Gerichte mit Plus, ohne die von heute (`Z2MealsTab.notEaten`). Beides ist
  je eine gleich hohe Zeile: Foto links (64 pt, auf dem SE 48), Name mit höchstens zwei Zeilen und kcal. Beim Suchen tragen alle Treffer ein Plus.
  Im Blatt hinter „Eintragen“ führt „Gericht aus der Liste wählen“ zu den eingebauten Gerichten, für dieselbe Mahlzeit. „ca.“ steht nur an Schätzungen. Eine leere offene Tageszeit
  zeigt die Zeile „Foto machen oder suchen“, sie öffnet dasselbe Blatt wie „Eintragen“. Fotozeilen 92 bis 100.
  Oben rechts steht „Heute gegessen“ mit der Tageszahl (wie auf „Heute“, nie im Schutzfall oder zahlenarm). Eine zugeklappte Zeile steht ganz über der Menüleiste
  oder gar nicht da (`Z2BoldMealsLayout.rowOpacity`, `rowDrop`).
