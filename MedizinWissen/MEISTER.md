# TintaTempo (MedizinWissen): Meisterentwurf „Abgedeckt“
Neu rechnen in `quelle/`: `node seiten.js && python3 papier.py` (Skriptseiten), `node shot.js` (Bilder und Messung). Demotag Di, 12.01.2027, Prüfung Mo, 15.02.2027. Inter steht für SF Pro. App-Code nur gelesen.

## Leitidee
**Dein Skript fragt dich ab.** Nur diese App hat zu jeder Antwort die Stelle im eigenen Foto. Deshalb ist die Lernkarte keine Karte mehr, sondern die eigene Seite, auf der ein grüner Streifen genau die Antwort verdeckt. Lernen heißt: Streifen abziehen.
- **Streifen, volles Grün = heute verdeckt** (`due <= now`). **Heller Marker = gerade gewusst** (noch nicht wieder fällig). **Hochstehende Ecke = der ist als Nächstes dran.** Mehr Zeichen gibt es nicht.
- Vergessen ist sichtbar: Wird eine Karte wieder fällig, klebt der Streifen wieder auf der Seite.
- Grün gehört nur Stellen im Skript und der richtigen Antwort. Schwarz ist Bedienung, Rot nur „falsch“ und „bitte prüfen“.
- Verworfen: Kartenstapel, Herzschlag-Linie (Klischee, sagt nichts über den Stoff), Buchrücken mit Füllstand, Kästchen-Symbole. **Aufbau B** (`quelle/skizzen.png`, rechts): Lückensätze in Systemschrift ohne Foto. Ruhiger, könnte aber jede Vokabel-App sein, und man verliert, wo es im Skript steht.

## Satz je Seite
| Bild | Satz | Groß |
|---|---|---|
| 01 Einstieg | Mein Skript fragt mich ab. | halb abgezogener Streifen |
| 02 Heute (09 dunkel, 08 größte Schrift) | Diese 5 Stellen sind heute verdeckt. | die Seite |
| 03 Karte verdeckt | Was steht unter dem Streifen? | die eine klare Zeile und die Frage |
| 04 Karte offen | 126 mg/dl. Wusste ich das? | die Antwort |
| 05 Neue Seite | Das wird aus meinem Foto abgefragt. | die Seite beim Bekleben |
| 06 Skripte | Diabetes ist dran, der Rest sitzt gerade. | vier echte Seiten |
| 07 Bezahlseite | Das geht mit dem ganzen Skript. | Seite 12 zwischen ihren Nachbarn |
| 10 Fallfrage gelöst | C stimmt, und hier steht es. | markierte Antwort und Zeile |
| 11 Runde fertig | Alles aufgedeckt. | Seite ohne Streifen |
| 12 Ich | Noch 34 Tage, so viel wird je Tag verdeckt. | Streifen je Tag |

## Fachinhalt
Diabetes-Texte wörtlich aus `DemoStudy.json` (dort schon belegt: ADA Standards of Care 2026, StatPearls). Neu und nur für 06/07 geschrieben, aus Lehrbuchwissen, **vor dem Einbau als Beispielstapel noch mit Quelle zu belegen**: Antidiabetika, Pankreas, Niere (`quelle/seiten_daten.js`).

## Welche Wörter verdeckt werden (neu in `SourceFinder.swift`)
1. Zeile wie bisher mit `match(quote, in:)` finden.
2. In der Zeile die Spanne vom ersten bis zum letzten Wort verdecken, das in `back` vorkommt, aber nicht in `front` (Füllwörter wie „ab“, „und“ zählen nicht; Vergleich ohne Akzente, ab 6 Buchstaben genügt gleicher Wortanfang: „zerstört“ / „Zerstörung“). Bei allen 6 Beispielkarten von Hand durchgegangen, ergibt genau die gezeichneten Streifen.
3. Wort-Rechtecke: `VNRecognizedText.boundingBox(for:)` für diese Spanne. Heute speichert `Line` nur das Rechteck der Zeile, dafür die Erkennung mitgeben.
4. Kein gemeinsames Wort: ganze zitierte Zeile verdecken. Zeile nicht gefunden, eigene Karte oder Allgemeinwissen: kein Foto, die Frage steht allein groß in der Mitte, die Antwort erscheint darunter mit hellem Marker; bei Allgemeinwissen bleibt der Hinweis `learn.source.general`. Nie einen Streifen raten.
5. **Fällig sind Karten, gezählt werden Stellen.** Karte und Fallfrage zur selben Stelle teilen einen Streifen; er bleibt, bis beide gewusst sind. Der Satz auf 02 zählt Stellen; Fälliges ohne Fundstelle zählt als eine.
6. Rechtecke je Karte beim Speichern berechnen und merken (neues Feld an `StudyCard`), sonst ruckelt Skripte. Bestehende Stapel beim ersten Öffnen nachrechnen.
7. Eine andere Zeile kann die Antwort verraten. Deshalb sind auf 03/04 auch alle übrigen Stellen, die heute fällig sind, verdeckt.

## Maße (pt) und Farben
- Rand 20, Titel 34/40 Semibold (01: 38/44), Text 17/23, klein 15/20 und 13/18. Kopfknopf Kreis 44, Hauptknopf 54, unten 42 oder 14 über der Leiste. Bewertungsknöpfe 62 hoch, Abstand 8.
- Seite: 414 breit, x −16, Drehung −1,6° (02, 11), −1° (05). Auf 03/04 so weit vergrößern, dass die gesuchte Zeile 353 breit ist, höchstens 1,3-fach; Zeilenmitte bei y ≈ 292. Alle anderen Zeilen unter Schleier Grundton 72 % bis 97 %. Die Seite wird nie zum Kasten: unten läuft sie in den Grund aus.
- Streifen: Höhe 0,85 der Zeile, je 3 breiter als die Wörter, Schnittkanten 4° schräg, Verlauf #1BB25F → #0F9A4A, Oberkante weiß 28 %, Schatten 1. Unterseite der Ecke #8ADBB0 → #C4F0D7. Dunkel #2BC673 → #1BA85A.
- Marker rgba(38,196,104,.30) multiplizieren, Radius 3. Dunkel rgba(52,210,122,.30) aufhellen.
- Grund #F6F7F9 / #0B0C10, Tinte #14161B / #F3F4F8, Nebentext #626772 / #A0A5B1, Linie #E3E6EB / #262932.
- Dunkel: Ist die Seite überwiegend weiß (mittlere Helligkeit über 0,7), Foto umkehren (`CIColorInvert`, Farbton 180° zurück) auf #20222A. Sonst Foto auf 80 % Helligkeit.
- 08: Das Foto wächst nicht mit, Titel 48, Text 34, Knopf 68/28; der Prüfungstermin steht dann nur unter „Ich“. VoiceOver liest „Innere Medizin, Seite Diabetes, 5 Stellen heute verdeckt“.

## Bewegung
- **Aufdecken (der eine Moment):** Knopf oder Streifen nach links ziehen. Der Streifen rollt in 0,45 s von rechts nach links ab, die helle Unterseite wandert mit, darunter erscheint der Marker. Beim Ziehen folgt er dem Finger, ab 40 % löst er sich. Leichter Tick beim Anfassen, `Haptics.tap` beim Lösen.
- „Nochmal“ klebt den Streifen in 0,25 s wieder auf. Weiter zur nächsten Karte: Die Seite fährt zur nächsten Zeile (0,5 s), sie wird nicht ausgetauscht, solange es dieselbe Seite ist.
- 05: Streifen kleben sich nacheinander auf (je 0,12 s), im Bild gerade der letzte. 11: Schleier geht auf, die ganze Seite wird sichtbar.
- „Bewegung reduzieren“: nur überblenden.

## Änderungen im Code
| Datei | Änderung |
|---|---|
| neu `Views/ScriptPage.swift` | Seite, Streifen, Marker, Schleier; ersetzt `Fundklammer`, `ClampCorners`, `SourceEdge` |
| `Views/LearnView.swift` | **Schwächste Seite laut Blindnote, wird 03/04.** `cardBody` weicht der Seite mit Frage darunter. Erster Satz von `back` groß, Rest 17. Balken entfällt, „3 von 5“ bleibt. Knöpfe nennen den nächsten Termin aus `Repetition.nextBox` + `nextDue` (Beispiel: Kästchen 2). `questionBody` wird 10: die Stelle bleibt oben verdeckt, bis gelöst ist; zweiter Versuch und Ausschließen bleiben, Ausschließen per Wischen statt Knopf je Zeile, dazu als VoiceOver-Aktion. `finished` wird 11 |
| `Views/StartView.swift` | 02. Gezeigt wird die Seite mit der ältesten fälligen Karte; sind weitere Seiten dran, waagerecht blättern und Zeile „Dazu 3 in Antidiabetika“. Nichts fällig: Seite ohne Streifen, „Heute ist nichts verdeckt.“, nächster Termin, Knopf „Weiter üben“. Lernpuls entfällt. „Gezielt üben“ rollt unter der Seite |
| `Views/ResultView.swift` | 05. **Fehler „8 Karten speichern“ behoben:** neue Texte „%d Karten und %d Fallfragen speichern“, je Einzahl, und nur Karten oder nur Fallfragen. Umschalter und Liste entfallen; Streifen antippen öffnet `CardEditor` mit Verwerfen, „Fall“ öffnet die Fallfrage. Bitte-prüfen-Stellen bekommen einen roten Rand und den Satz `result.check` statt des grauen. Karten ohne Fundstelle als Zeilen unter der Seite. Hinweise `result.demo`, `disclaimer.short`, Fachbegriffe rollen darunter |
| `Views/DecksView.swift` | 06, Raster aus echten Seiten, Fälliges zuerst; ab 8 Stapeln nach Fach gegliedert. Suche und Plus als runde Knöpfe. Stapel ohne Foto: Seite aus den eigenen Karten gesetzt. Größte Schrift: eine Spalte |
| `Views/ProfileScreen.swift`, `PlanView.swift` | 12. Vorschau `forecast` als Streifen je Tag, ab 7 am Tag „und 4 mehr“. Fehlerspur heißt „Was dir schwerfällt“ und liegt eine Ebene tiefer, ebenso Datenschutz, Abo, Hilfe, Hinweistext (rollt unter „Sprache“) |
| `Views/PracticeView.swift`, `ExamView.swift` | Nicht gezeichnet: Auswahl als Zeilen, darüber dieselbe Seite, auf der die Auswahl sofort zeigt, welche Stellen verdeckt werden. In der Prüfung auf Zeit bleibt die Seite weg (sie wäre ein Hinweis), in der Auswertung erscheint je Fehler die markierte Zeile |
| `Recipe.swift` | 01 ersetzt die drei Punkte; Bezahlseite 07 statt `.comparison` |
| `RootView.swift` | Foto-Taste schwarz in der Leiste statt grüner Kreis darüber |

**Bezahlseite:** Beträge, Gratis-Tage und Abbuchungstag weiter aus StoreKit. „Monatlich“ gewählt: Knopf und Kleingedrucktes ohne Gratis-Tage, falls StoreKit keine nennt. „7 Tage gratis testen“ nur bei Anspruch.
**Neue Texte in 8 Sprachen** für alle neuen Sätze; „Nüchtern-Blutzucker“ und ähnliche nie im Wort trennen.

## Fehlt noch: ein echtes Foto
Die vier Seiten sind gesetzt und als Foto behandelt, nicht fotografiert. Gebraucht wird **ein echtes iPhone-Foto einer ausgedruckten A4-Skriptseite** (`quelle/diabetes.jpg` ausdrucken, Serifenschrift 12 Punkt, ein handschriftliches „wichtig!“ mit blauem Kugelschreiber neben „Zwei auffällige Ergebnisse nötig“, Tageslicht von links, gerade von oben, kein Tisch im Bild, ohne Patientendaten). Es ersetzt `SampleDeck.pageJPEG()`, das heute eine flache Computerseite malt. Eine englische Fassung mit den Zeilen aus `DemoStudyEN.json` ebenso.

## Risiken
- Handschrift und dicht bedruckte Seiten: Trefferquote der Wort-Rechtecke ist nicht gemessen. Vor dem Bau mit 10 echten Skriptseiten prüfen, ob der Streifen die Antwort ganz verdeckt.
- Schräg fotografierte Seiten vorher mit `VNDetectDocumentSegmentationRequest` geraderichten, sonst sitzen die Streifen schief.
