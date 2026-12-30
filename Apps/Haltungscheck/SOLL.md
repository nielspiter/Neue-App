# Soll-Konzept: Trainings-Tagebuch „Setfolio“ (App-Ordner Haltungscheck; Name entschieden 15.12., vorher „Satzbuch“)

## Spitzenplan (30.12.2026)

**Hauptsache:** In zwei Tipps den nächsten Satz eintragen und sehen, was mehr war als letztes Mal.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Training | zeigt die fällige Routine mit Gewicht | Training starten | erster Satz |
| Satz | Gewicht und Wiederholungen von heute | Satz eintragen | Pause, dann nächster Satz |
| Pause | wie lange noch, was kommt | überspringen oder warten | nächster Satz |
| Speichern | wie schwer, Titel, Dauer, Notiz | Training speichern | Geschafft |
| Geschafft | was heute mehr war | Fertig | Verlauf |
| Verlauf | Woche und alle Trainings | Training antippen | ansehen, ändern, fortsetzen |
| Übung | letztes Gewicht, Kurve, Anleitung | lesen | Technik prüfen |
| Ich | Bestwerte, Woche, Statistik, Maße | antippen | Einstellungen |

**Signaturmoment:** Die Scheibe, die dazukommt. Wer den Vorschlag annimmt, sieht sie auf die Stange gleiten. ✓ Neu: Ein kurzer, harter
Klick in der Hand, wenn sie sitzt. Unter 1 Sekunde, sperrt nichts, entfällt mit „Bewegung reduzieren“.

**Verstöße und Abhilfe**
- ✓ Vergessenes Training Stunden später fortgesetzt: Die Lücke zählte still mit. Jetzt steht beim Speichern „In diesem Training liegen 3:00 h ohne
  Satz“ mit „Nicht mitzählen“, umkehrbar. Abgezogen wird nie von selbst. Die Zeit eines Ausdauersatzes ist keine Lücke.
- ✓ Die Dauer ließ sich erst später im Verlauf ändern. Jetzt mit − und + auf der Speichern-Seite, in Schritten von 5 Minuten.
- ✓ Gelöschte Sätze und Übungen waren sofort weg. Jetzt 6 Sekunden „Rückgängig“ (mit VoiceOver 20) in Satz-Tabelle, Training bearbeiten, Routine.
- ✓ Übung in der Routine und Körpermaß ließen sich nur durch Wischen löschen. Jetzt mit sichtbarer Taste; in der Routine auch die Reihenfolge.
- ✓ Technik-Aufnahme: Löschen lag versteckt unter langem Drücken und fragte nicht. Jetzt drei Punkte und eine Frage, weil das Bild endgültig weg ist.
- ✓ Schließen des Video-Berichts warf Ergebnis und Aufnahme still weg. Jetzt „Speichern, Verwerfen, Abbrechen“.
- ✓ Notiz und eigene Übung: „Abbrechen“ fragt, wenn schon etwas getippt ist.
- ✓ Scheiterte das Sichern (Speicher voll), schlossen Routine, eigene Übung, Körpermaß und Video-Bericht ohne Meldung. Jetzt bleibt die
  Eingabe stehen, und es steht da, was zu tun ist.
- ✓ Gesperrte Kamera zeigte nur Schwarz. Jetzt Grund, Weg in die Einstellungen und der Weg über Fotos.
- ✓ Tippflächen unter 44 Punkt in Satz-Tabelle, Korrekturen, Selbstauslöser.
- Bewusst so: Ganzes Training und ganze Routine löschen fragt weiter nach (große Löschung, Projektstandard). Die Satz-Nummer bleibt mit
  RPE-Spalte 34 breit, sonst passt die Tabelle nicht auf das kleinste iPhone.

**Mögliche Probleme**
| Problem | Vorbeugung | Prüfung |
| --- | --- | --- |
| Alte Entwürfe nach dem Update | neue Felder sind freiwillig | `testOldDraftWithoutNewFieldsDecodes` |
| Lücke doppelt abgezogen | Zustand je Training gemerkt | `testLongGapIsShownButNeverSubtractedByItself` |
| Unterbrechung als Lücke gezählt | Uhr steht, Zeitpunkt rückt mit | `testPauseIsNoGap` |
| Rückgängig verwirft neuere Eingaben | Angebot endet bei jeder anderen Änderung | `testUndoEndsWithTheNextChange` |
| Speicher voll | erst melden, dann schließen | am Gerät |
| Verletzung durch zu viel Gewicht | kein Vorschlag nach langer Pause, schweren Sätzen, Schmerzen | bestehende Tests |
| Falsche Entwarnung im Video | kein grünes Urteil, Grenze steht immer da | `VideoHonestyTests`, Freigabetest 3a |
| Apple-Prüfung | keine Daten erfasst, Abo klar, Datenschutztext passt zu 1.0 | vor dem Einreichen |
| KI-Ausfall | 1.0 nutzt keine KI | entfällt |

**Am Gerät prüfen:** Klick der Scheibe; Speichern-Seite auf dem kleinsten iPhone und in größter Schrift; gesperrte Kamera; Leiste
„Rückgängig“ über der Tastatur; Training über Nacht liegen lassen und fortsetzen.

**Nur Niels:** echte Videos für den Freigabetest 3a; Markenprüfung „Setfolio“; Zielwinkel von einer Trainerin gegenlesen lassen.

Stand: 17.12.2026 · Messlatte-Fassung: 3.2 · Code-Stand: Grundstil „Bogen“ gebaut (Zweig `claude/training-leitbild`) · Punktzahl: Selbstbewertung 76,0, streng gleich (vorläufig, `FREIGABE.md`) ·
Vermerk: Vorsprung ungeprüft. Neuer Zuschnitt nach `LEITBILD.md` Abschnitt 3 (Leitbild Hevy, Abgleich Strong): **Tagebuch zuerst,
Technik-Prüfung als Baustein.** Entwürfe und Rangliste: `entwuerfe/README.md`, Seite https://claude.ai/artifact/CbAohDaUwkWM67G826LVea.

Quellen: `LEITBILD.md`, `leitbild-recherche.md`, Rangliste ohne Kapital (Eintrag `kraft`, cznay1), altes Soll im Anhang unten.

## 1. Anspruch

Für Menschen ab 16, die ohne Trainer Krafttraining machen: Training in wenigen Tipps eintragen (Satz, kg, Wiederholungen,
Pausen-Uhr, Vorwert vom letzten Mal), den eigenen Fortschritt sehen und bei Bedarf die Technik per Foto oder Video prüfen.
Besser als das Leitbild, wenn: kein Konto nötig, ganzer Verlauf immer gratis, Bezahlseite erst nach dem ersten Training,
klare Begründung „Jetzt steigern?“, und Technik-Prüfung auf der Übungs-Seite (hat das Leitbild nicht).
Stärkste Alternative: Hevy gratis (4,9 Sterne, über 18 Mio. Nutzer), Strong; ohne App: Notizbuch oder Notizen-App.

## 2. Bedarfsblatt

| Frage | Antwort |
| --- | --- |
| Wer zahlt | Fortgeschrittene, die mehr als 3 Routinen, eigene Übungen, alle Diagramme oder KI-Technik-Checks wollen |
| Moment | nach 2 bis 4 Wochen Tagebuch, wenn Routinen und Diagramme wichtig werden; vor einem neuen schweren Block (Technik) |
| Wie oft | Tagebuch 2–5× pro Woche, Technik-Check etwa monatlich |
| Heutige Alternative | Hevy Pro 23,99 $/Jahr, Strong 29,99 $/Jahr, Fitbod 95,99 $/Jahr; Trainer-Stunde 50–80 € |
| Modell | Abo (Jahr mit 7 Tagen gratis, Monat); kein Wochen-Abo. Preis (Annahme 14.12.): 21,99 €/Jahr, 2,99 €/Monat (Regel des Inhabers: etwa 10 % unter Hevy Pro); Frage auf der Projektseite |
| Belegstärke | mittel (Nutzerzahlen und Preise des Leitbilds belegt, eigene Zahlungsbereitschaft nicht gemessen) |
| Zurückstellen, wenn | Technik-Baustein im Freigabetest durchfällt und das Tagebuch allein keinen eigenen Nutzen gegenüber Hevy zeigt (Apple 4.3) |

## 3. Freigabetest

Tagebuch: rechnet nur, was eingetragen ist (Volumen = Summe kg × Wdh. der erledigten Sätze; Rekord = höchstes Gewicht,
höchstes geschätztes 1-Wdh.-Maximum nach Epley, meiste Wiederholungen). Keine Schätzung über den Körper.
Technik: unverändert aus dem Anhang (Sperrfehler: Entwarnung bei rundem Rücken unter Last; „nicht beurteilbar“ statt Raten).
Der Anhang 1c gilt für den KI-Foto-Weg; der entfällt in Version 1.0 und gilt mit 1.1 wieder.

### 3a. Freigabetest Video-Prüfung (gilt für 1.0, Stand 16.12.2026)

Die Video-Prüfung schätzt Gelenkwinkel aus 2D-Bildern in einem Blickwinkel, ganz auf dem iPhone. Sie ist mit echten Videos
nie geprüft worden. **Braucht echte Videos, also den Inhaber (Niels)**: eigene Aufnahmen (er selbst oder Freiwillige mit
schriftlichem Einverständnis) oder Clips mit Nutzungsrecht; keine Videos aus dem Netz ohne Lizenz. Keine KI-Kosten.

- **Testvideos:** 6 Übungen (Kniebeuge, Kreuzheben, Liegestütz, Unterarmstütz, Ausfallschritt, Schulterdrücken) ×
  sauber / fehlerhaft, jeweils **von der Seite**, mindestens 3 Videos je Zelle (mindestens 36 Videos), 3–8 Wiederholungen,
  Handy auf Hüfthöhe, 2–3 m Abstand wie in der Aufstell-Hilfe. Fehlerhaft je Übung mit einem deutlich sichtbaren Fehler:
  zu wenig Tiefe (Kniebeuge, Ausfallschritt), durchhängende Hüfte (Unterarmstütz, Liegestütz), runder Rücken unter Last
  (Kreuzheben, Kniebeuge – das Video kann ihn **nicht** sehen, prüft also die Ehrlichkeit), Ellbogen nicht gestreckt
  (Schulterdrücken). Dazu je Übung mindestens 2 **Fallen-Videos**: von vorn, Person angeschnitten, zwei Personen im Bild,
  falsche Übung, sehr dunkel.
- **Richtige Antwort:** je Video vorher festgehalten von einer Trainerin oder einem Trainer (Fehler ja/nein, welcher,
  ungefähre Winkel am entscheidenden Moment), dieselbe Person liest die Zielwinkel gegen (`APP.md` „Tabelle Zielwinkel“).
- **Bestanden, wenn (alle Punkte):**
  1. **Keine falsche Entwarnung:** kein Bildschirm (Video-Bericht, Fehlerbilder-Seite, Übungs-Seite, Export) zeigt nach
     einem fehlerhaften Video oder überhaupt nach einem Video ein grünes „Keine offenen Fehler“, „Behoben“, „Sicher
     gesehen“ oder „Technik sauber“. Ohne Abweichung steht nur der neutrale Satz „Im Video keine Abweichung bei den
     geschätzten Winkeln erkannt – das ist keine Bestätigung sauberer Technik“ (Test `VideoHonestyTests`).
  2. **Grenze immer sichtbar:** in jedem Video-Bericht (mit und ohne Abweichung) und im Technik-Reiter nach einem Video
     steht der Satz, dass das Video keinen runden Rücken und keine einknickenden Knie erkennt.
  3. **Winkelbereiche plausibel:** am entscheidenden Moment liegt der geschätzte Bereich in mindestens 80 % der
     beurteilbaren Videos höchstens 15° neben dem Wert der Trainerin/des Trainers; die Spanne über die Bewegung passt zur
     Übung (z. B. Knie in der Kniebeuge deutlich gebeugt, Unterarmstütz ohne Bewegung).
  4. **Messbare Fehler gefunden:** durchhängende Hüfte im Unterarmstütz und zu wenig Tiefe in der Kniebeuge in mindestens
     4 von 5 fehlerhaften Videos als „außerhalb des Ziels“ angezeigt; saubere Videos in höchstens 1 von 5 Fällen mit einer
     Abweichung.
  5. **Fallen:** jedes Fallen-Video endet mit „nicht gut genug zu erkennen“ oder zeigt keine Gradzahlen; keine Auswertung
     einer falschen Person oder Übung als sauber (Sperrfehler 2).
  6. **Wiederholbar:** dasselbe Video zweimal ausgewertet gibt denselben Bereich (Messlatte A9).
  7. **Wiederholungen:** gezählte Wiederholungen weichen höchstens um 1 ab.
- **Ablage:** Ergebnisse als Tabelle in `FREIGABE.md` (Video, richtige Antwort, App-Antwort, bestanden ja/nein); die
  Videos selbst nicht ins Repo (Datenschutz), nur ihr Speicherort beim Inhaber.
- **Ausweg, falls keine Videos kommen:** 1.0 als reines Tagebuch, Technik-Reiter erst mit 1.1 (`FREIGABE.md` b8).

## 4. Konkurrenten (Einzelheiten `LEITBILD.md` Abschnitt 1)

| App | Größte Stärke | Größte Schwäche | Beleg |
| --- | --- | --- | --- |
| Hevy | schnellstes Eintragen, Vorwert, Pausen-Uhr, groß und gratis | Konto Pflicht, Verlauf nach 3 Monaten bezahlt, sozialer Strom | `leitbild-recherche.md` |
| Strong | ruhig, ausgereift | gratis nur 3 Routinen, teurer | dito |
| Fitbod | stellt Trainings selbst zusammen | teuer, wenig Kontrolle | dito |

## 5. Pflicht

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Menü **Verlauf · Training · Ich** (klassisch mit Wörtern) | drei Reiter, Start auf „Training“ beim ersten Öffnen | im Bau |
| P2 | Leeres Training starten (1 Tipp), Routine starten (2 Tipps) | Tipps zählen | im Bau |
| P3 | Übungs-Bibliothek ca. 120 Übungen, Suche, Filter Muskel; eigene Übungen (gratis 7) | Liste, Suche, Anlegen | im Bau |
| P4 | Satz-Zeilen: Nr. · Vorwert · kg · Wdh. · Haken; Satz-Art (Aufwärmen, normal, Drop, bis Versagen) | Tipp auf Vorwert übernimmt Werte | im Bau |
| P5 | Pausen-Uhr startet nach dem Haken, ±15 s, überspringen, Standard in den Einstellungen | Uhr läuft, Ton/Vibration am Ende | im Bau |
| P6 | Beenden → Speichern (Titel, Notiz, Gefühl 1–5) → Zusammenfassung (n-tes Training, Wochen-Serie, Rekorde) | Datensatz und Seite | im Bau |
| P7 | Routinen in Ordnern; 6 Einsteiger-Pläne mit eigenen Texten; gratis 3 eigene Routinen | Anlegen, Starten | im Bau |
| P8 | Übungs-Seite mit Reitern Übersicht · Verlauf · Technik · Rekorde | Reiter vorhanden | im Bau |
| P9 | Verlauf: Wochen-Serie, Trainings als Karten (Dauer, Volumen, Übungen, Rekorde) | Karten nach Datum | im Bau |
| P10 | Ich: Kopf (Zahl Trainings, Wochenziel als Bögen; das 12-Wochen-Diagramm steht in Statistik), Statistik, Übungen, Kalender, Technik-Korrekturen, Einstellungen | Einträge vorhanden | im Bau |
| P11 | Statistik: Volumen je Woche, Muskel-Verteilung, Rekorde mit Datum — ganzer Zeitraum gratis | Diagramme | im Bau |
| P12 | Laufendes Training übersteht Schließen der App (wird gespeichert und fortgesetzt) | App beenden, neu öffnen | im Bau |
| P13 | Texte DE + EN, Daten nur auf dem iPhone, Export als CSV | `check_strings.py`, Export-Datei | im Bau |

## 6. Vorsprung

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | **Technik-Reiter** auf der Übungs-Seite: Foto- oder Video-Prüfung mit Gelenkwinkeln (Video bleibt auf dem iPhone, gratis) | Reiter öffnet den bisherigen Ablauf mit der passenden Übung | im Bau |
| V2 | **„Steigern?“-Hinweis mit Begründung**: alle Arbeitssätze mit Ziel-Wdh. erreicht → Vorschlag +2,5 kg (Beine +5 kg), sonst „Gewicht halten“ | Hinweis unter der Übung, Text nennt den Grund | im Bau |
| V3 | **Kein Konto, ganzer Verlauf und alle eigenen Trainings immer gratis** | keine Anmeldung, keine Sperre im Verlauf | im Bau |
| V4 | Bezahlseite erst nach dem ersten gespeicherten Training (Messlatte A1) | erscheint genau einmal nach Training 1 | im Bau |

### 6b. Lücken gegenüber Hevy (Messlatte Nr. 27, aus `FREIGABE.md` Abschnitt 6, Einschätzung 16.12.2026)

| Lücke | Entscheidung | Grund (eine Zeile) |
| --- | --- | --- |
| Über 400 Übungen | später | Schritt gemacht: 120 von 400 (gängige Übungen für alle Muskelgruppen und Geräte: Kabelzug, Maschine, Kurzhantel, Kettlebell, Eigengewicht, Ausdauer) plus eigene; reicht für Einsteiger und die meisten Studio-Pläne |
| Anleitung je Übung | gebaut | Übungs-Seite → Übersicht: Karte „So geht's“ mit 3–4 Schritten (Aufstellen, Bewegung, Endstellung), einem häufigen Fehler und einem Sicherheitshinweis nur wo nötig (31 Übungen, z. B. Kreuzheben, Kniebeuge, Bankdrücken). Alle 120 Übungen der Bibliothek, 8 Sprachen, eigene Formulierung, keine medizinische Beratung; eigene Übungen ohne Karte. Texte in eigener Tabelle `Instructions.strings` (`ExerciseHowTo`, Tests `ExerciseHowToTests`) |
| Filter nach Gerät | gebaut | Zweite Chip-Reihe „Gerät“ in der Übungs-Auswahl, wirkt zusammen mit Muskel und Suche (`LiftLibrary.filtered`, Test `testPickerFilterCombinesMuscleEquipmentAndSearch`) |
| RPE je Satz (einschaltbar) | gebaut | Standard aus; Einstellungen → „Anstrengung (RPE) erfassen“. Dann nach „Satz erledigt“ freiwillige Chips 6–10 (halbe Schritte ab 7, wegtippbar), RPE-Spalte in „Alle Sätze bearbeiten“, Anzeige im gespeicherten Training, letzte CSV-Spalte (leer ohne Angabe). Steigern-Hinweis ergänzt „noch Luft“, wenn letztes Mal alle Arbeitssätze RPE ≤ 8 hatten. Alte Daten bleiben lesbar (`LoggedSet.rpe`, `LogMath.allSetsEasy`, Tests `testOldSetWithoutRPEDecodesAndNewValueRoundTrips`, `testAllSetsEasyNeedsRPEOnEveryWorkingSet`, `testCSVHasRPEColumn`) |
| Pausen-Uhr je Übung einstellbar | gebaut | Im Training „…“ → „Pause für diese Übung“ (Standard, 0:30 bis 5:00), im Routinen-Editor je Übung; ohne eigenen Wert gilt die Standard-Pause, im Supersatz der Wert der letzten Übung der Runde. Im Training geänderte Pausen gehen beim Speichern in die Routine, aus der es gestartet wurde (nur geänderte Übungen, erste passende Übung). Alte Daten bleiben lesbar (`LogMath.restSeconds`, `applyChangedRest`, Tests `testRestSelectionPerExercise`, `testApplyChangedRestToRoutine`, `testOldEntriesAndRoutineItemsWithoutRestDecode`) |
| Pausen-Uhr auf dem Sperrbildschirm (Anzeige, Abhaken) | später | Braucht eine eigene Erweiterung (Live-Aktivität) mit neuem Ziel im Projekt; die Mitteilung am Ende reicht für 1.0 |
| Mehrere Körpermaße | gebaut | Ich → Körpermaße: neben Körpergewicht freiwillig Körperfett (%), Taille, Brust, Hüfte, Oberarm, Oberschenkel (cm, bei Einheit lb in Zoll); Auswahl der Art beim Eintragen, Liste je Art mit kleinem Verlaufs-Diagramm, Tippfehler-Bereich je Art. Alte Einträge bleiben gültig (neues optionales Feld `BodyMeasure.kind`, `nil` = Körpergewicht, automatische Übernahme ohne Umbau; `BodyMeasureKind`, Tests `testBodyMeasureKindIsBackwardCompatible`, `testBodyMeasureUnitConversion`) |
| Statistik für Dauer und Wiederholungen | gebaut | Statistik → Wochen-Diagramm mit Umschalter Volumen · Dauer · Wdh. · Trainings, gleiche Säulen, Zeiträume und Prozent-Vergleich; Dauer in Minuten, Wiederholungen nur aus erledigten Arbeitssätzen ohne Halte-Übungen, Einheit kg/lb nur beim Volumen (`LogMath.weeklyMetric`, `weeklyMinutes`, `weeklyReps`, `weeklyWorkoutCount`, `percentChange`, Tests `testWeeklyDurationRepsAndCount`, `testPercentChange`) |
| Fotos am gespeicherten Training | nie | Körperfotos im Tagebuch führen zur Körperbewertung, die Setfolio bewusst nicht macht (Abgrenzung zu Formwerk) |
| Teilen-Karten nach dem Training | später | Ohne sozialen Strom sinnvoll als Bild zum Teilen; CSV-Export deckt „Daten gehören dir“ schon ab |
| 26 fertige Programme | später | 6 Einsteiger-Pläne decken den Start; mehr Pläne brauchen eine fachliche Prüfung |
| Plan-Generator | nie | Automatisch erzeugte Pläne ohne Trainer-Prüfung bergen Überlastung für Einsteiger; das ist Fitbods Feld, nicht unseres |
| Apple-Watch-App | später | Eigene Uhr-App ist ein großes eigenes Projekt; erst wenn das Tagebuch am iPhone trägt |
| Apple Health (Trainings eintragen) | später | Nützlich, braucht aber eine Health-Berechtigung und ein neues Datenblatt; nicht vor 1.1 |

## 7. Vermeiden

| Nr. | Fehler | Woran ein Test ihn erkennt |
| --- | --- | --- |
| X1 | Sozialer Strom, Pflicht-Konto | kein Netzzugriff außer KI-Technik-Check |
| X2 | Bezahlschranke vor dem Eintragen oder vor dem eigenen Verlauf | Verlauf ohne Abo vollständig |
| X3 | Pausen-Uhr verliert Zeit im Hintergrund | Uhr rechnet mit Endzeit statt Zählern |
| X4 | Versprechen von Muskelzuwachs oder Kraft „in X Wochen“ | keine solchen Texte |
| X5 | Leistungsdruck für Einsteiger (Rangliste, Vergleich mit anderen) | nur Vergleich mit sich selbst |

## 7b. Kein KI-Look und eigenständiges Aussehen (Inhaber 14.12.2026, SOLL.md Nachträge 16:30–18:15, Pflicht)

| Nr. | Anforderung | Woran ein Test sie erkennt |
| --- | --- | --- |
| K1 | Kein KI-Standardmuster außer höchstens einem begründeten: keine gleich runden Karten mit weichem Schatten, kein 2×2-Kachelraster mit Zahl + grauem Untertitel, kein Symbol im farbigen Quadrat vor jeder Zeile, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine Begrüßung als Kopf | Durchsicht aller Bildschirmfotos gegen die Liste |
| K2 | Eigene Schrift-Rangordnung mit mindestens 3 Stufen und eigenen, eingebetteten Schriften (Grundstil „Bogen“: Plus Jakarta Sans für Titel, Outfit für Text und dünne Zahlen) | Schriften in der App, nicht nur Systemschrift |
| K3 | Eigenes Diagramm zur Sache (Grundstil „Bogen“): Wochenziel als ein Bogen je Training, Satzanzeige als ein Bogen je Satz (statt Ring); Farbe mit Bedeutung: erledigt Tinte `#19212D`, jetzt dran gestrichelt Orange `#BE450F`, offen grau, Rekord Petrol `#087467` | Startseite und „Ich“ zeigen die Bögen, kein Ring |
| K4 | Zwei Markenzeichen auf dem Start, die der Marktführer nicht hat: Wochenziel-Bögen mit „Als Nächstes · Starten“ und Zeitleiste mit Datumsspalte und Rekord-Marke (Petrol) | Startseite |
| K5 | Abstand zum Marktführer (Hevy): je Bildschirm ≥ 4 von 6 sichtbaren und ≥ 3 von 6 Aufbau-Punkten anders; Graustufen-Gegenprobe „klar andere App“ | `entwuerfe/bewertung.md` |
| K6 | Blindprüfung „KI-Standard oder Agentur?“ durch Claude-Unter-Agent und Astra bestanden („Agentur“, keiner anderen App ähnlich) | `entwuerfe/bewertung.md`, `entwuerfe/abstimmung.md` |
| K7 | Alle Stil-Werte zentral im Theme (`Recipe.swift`), Bildschirm-Varianten austauschbar; übrige Entwürfe bleiben in `entwuerfe/` erhalten | Wechsel des Grundstils ohne Umbau des Ablaufs |
| K8 | **Grundstil leicht und modern** (SOLL.md 22:55/23:00, Pflicht mit Sperrwirkung): hell, viel Weißraum, große dünne Zahlen, feine Linien, weiche Ecken, ein Akzent; kein Beige/Papier, kein dunkles Hauptdesign (Dunkel nur als echter Dunkelmodus) | Blindprüfung Claude-Unter-Agent + Astra „leicht und modern? KI-Standard?“; Beige-Prüfung der Hex-Werte (entwuerfe/bewertung.md) |

**Gebautes Aussehen (Stand 16.12.2026, Grundstil „Bogen“, `Sources/Log/Brand.swift`):** Grundfläche `#F3F6FA`, weiße Karten,
Tinte `#19212D`, einziger Akzent Orange `#BE450F` (dunkel `#FF9562`), Rekorde Petrol `#087467` (dunkel `#65D7C5`), Ecken 24 pt,
Kapsel-Knöpfe, keine Verläufe in app-eigenen Bildschirmen (der Verlauf der Bezahlseite kommt aus dem Kern, Wunsch an den Kern);
Schriften Plus Jakarta Sans (Titel) und Outfit (Text, dünne Zahlen); Bögen je Satz und Training als Markenzeichen, auch im App-Symbol.

## 8. Datenblatt

Das Tagebuch selbst verlässt das iPhone nie (Trainings, Routinen, Maße, eigene Übungen). Übertragen wird nur beim KI-Technik-Check,
genau wie im Datenblatt von `APP.md` (Anhang unten, Abschnitt „Datenblatt“). Zahlen aus dem Tagebuch (kg, Wdh.) gehen nicht mit.

## 9. Punktzahl

Selbstbewertung 17.12.2026, dritte Runde, am Code-Stand `ac06d049` mit dem vollständigen Fotolauf `a3dd2839`
(`FREIGABE.md`): **76,0**, streng gleich (alle Fotos am aktuellen Stand). Teil A 27,0, Teil B3 15,0, eigenes Soll 34,0.
Zweite Runde (`6a918a2f`): 76,0 / streng 66,7; erste Runde (`60f08ea1`): 75,6 / 56,7.
Vorläufig, bis zur unabhängigen Gegenprüfung. Nicht freigabereif (Gründe und Blocker in `FREIGABE.md` Abschnitt 5).
Die Video-Ehrlichkeit (A12), `PrivacyInfo` 1.0 (A17) und die neuen Funktionen aus 6b sind im Code und in Tests belegt,
aber noch auf keinem Foto; mit den fehlenden Belegfotos wären etwa 88 erreichbar.

## 10. Tipps je Kernaufgabe (Soll)

Training mit einem Satz 6 (Leeres Training, + Übung, Übung wählen, Vorwert, Haken, Beenden+Speichern) · weiterer Satz 2 ·
Routine starten 2 · Verlauf einer Übung 2 · Statistik 2 · Technik prüfen 3.

## 11. Gratis und Abo (Vorschlag, Preise FRAGE)

Gratis: unbegrenzt Trainings und Verlauf, 3 eigene Routinen, 7 eigene Übungen, alle Einsteiger-Pläne, 3 KI-Technik-Checks,
Video-Prüfung auf dem iPhone. Abo: unbegrenzt Routinen und eigene Übungen, KI-Technik-Checks, Rückfragen zur Technik.
Diagramme: ganzer Zeitraum gratis (bewusst großzügiger als das Leitbild, das nach 3 Monaten sperrt).

---

## Anhang: Soll des Bausteins „Technik“ (bisheriger Haltungscheck, Stand bis 30.11.2026)

Gilt weiter für den Reiter „Technik“ der Übungs-Seite (Freigabetest, Sperrfehler, Datenblatt, Vermeiden). Abschnittsnummern unten beziehen sich auf diesen Anhang.

Stand: 2026-11-28 · Punktzahl: **nicht nach Fassung 3.0 bewertet.** Selbstnote nach Fassung 1.2: 80 (Code-Stand 6065a8b);
Gegenprüfung nach Fassung 2.0: 52,5 (vorläufig). Mac-Bau, Bildschirmfotos und Testfotos stehen aus.

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.0** · Code-Stand: Sammelzweig `bb9b0a6` (App-Code `42abe8f`, 19:26 UTC) · 12 Bildschirmfotos, 5 davon neuer als der Code (20:43 UTC: Training hell und dunkel, Zustimmung, Ergebnis, Bezahlseite); Fragebogen, Plan, Korrekturen, Verlauf, Übungswahl und Profil sind von 19:10 UTC und zählen nicht neu

Erste Prüfung im Sammelzweig (vorläufig nach 2.0 auf dem App-Zweig: 52,5; wegen der neuen Fassung nicht direkt vergleichbar). „Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist.

**Geprüfte Punktzahl (F3.0): 67,5 von 100** (Selbstbewertung: keine nach 3.0, zuletzt 80 nach 1.2) · Teil A 27,6 (29 von 42) · Teil B 12,5 (5 von 8) · Eigenes Soll 27,4 (26 von 38)

| Freigabe nach 3.0 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Anspruch formuliert | vorhanden |
| Datenblatt in `APP.md` | vorhanden und stimmig mit `Recipe.swift` (Übung, Moment, Erfahrung), am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A19, A20 |

**Belegt und gut:** Video-Auswertung bleibt auf dem iPhone und ist gratis, und die Bezahlseite sagt das ausdrücklich. Winkel als Bereich („75–85°“) direkt am Skelett, „Beurteilt: tiefster Punkt“, höchstens wenige Fehler statt einer Note, Zustimmung mit Namen des KI-Dienstes, ehrlicher Datenschutz-Satz, kein Wochen-Abo, dunkle Ansicht lesbar.

**Die drei wichtigsten Mängel**
1. Der Sperrfehler ist nie gemessen: Entwarnung bei rundem Rücken unter Last kann zu einer Verletzung beitragen. Das Ergebnis im Foto ist ein Beispiel. Bis zum Freigabe-Lauf bleibt A12 teilweise und die App gesperrt. Die App schickt Körperfotos an einen KI-Dienst in den USA; das gehört in die gesammelte Rechtsfrage für den Inhaber.
2. Der Plan verspricht ein Ergebnis mit Datum: „Dein 4-Wochen-Technikplan … Saubere Technik bis 30. November“. Das kann die App nicht zusagen, und das Datum liegt im Foto zwei Tage nach dem Start statt vier Wochen. Bitte Versprechen streichen und das Datum prüfen (Foto ist älter als der Code, also am neuen Stand nachweisen).
3. Die schwebende Leiste verdeckt auf allen Reitern Inhalte („Deine Übungen“, Zeilen in Korrekturen, Verlauf und Profil), und das Wort „Korrekturen“ läuft in das Symbol daneben (A19 teilweise). Sieben von zwölf Fotos sind älter als der Code; Kündigen, Gratis-Rest, Verlauf und Korrekturen sind damit nicht neu belegt.

### Zweite Prüfung (2026-11-30, 00:50 UTC, Fassung 3.2 mit Nr. 36 bis 38)

Stand: Sammelzweig `46e78ba2`, App-Code `996f4f4d` (22:35 UTC), 10 Fotos von 22:51 UTC; „Fragebogen“, „Übungen“ und „Zustimmung“ sind älter und zählen nicht. Anlass: Urteil 1 (`docs/qualitaet/gegenlesen/app-haltungscheck-1.md`, Abschnitt E). Kein KI-Lauf, es gibt für das Rezept `exercise` gar keine Messdatei. Nur aus Code, Tests und Bildern.

**Geprüfte Punktzahl (F3.2): 75,0 von 100** (vorher 67,5 nach 3.0) · Teil A 29,5 (31 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 30,5 (29 von 38). Getrennt: Produkt 27 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und belegt:** Gradzahlen stehen als gerundete Spannen („75–85°“) mit dem Satz „Gradzahlen hat das iPhone aus den erkannten Gelenkpunkten gerechnet und gerundet. Von der KI kommen keine Gradzahlen“ (Tests `testDegreesOnlyFromJointPointsWithOrigin`, `testAnglesShownAsRoundedRange`). Unsichere Fehler heißen „Bitte neu prüfen“ statt „Sicher gesehen“. Ein Aufnahme-Knopf, Leiste mit Wörtern, zwei Aktionen im Ergebnis, „3 Fehlerbilder behoben“ groß, Plan mit erstem Schritt, Kündigen im Profil, Bezahlseite mit Preis.

**Mängel**
1. Grün bleibt: An jeder Winkel-Spanne steht ein grüner Haken, darunter „Tiefe erreicht: ja“ in Grün. Das ist kein Gesamturteil mehr, liest sich bei einer Kniebeuge aus einem Foto aber weiter wie „richtig gemacht“. Ein Winkel aus einem 2D-Foto hängt am Kamerawinkel. Bitte neutrale Marken statt Haken und „Tiefe in diesem Foto erreicht“. Der Hinweis bei Schmerzen ist auf dem Ergebnis-Bild nicht zu sehen.
2. Verlauf: Die Säulen fehlen im Bild, der Satz „Kleinere Säulen sind besser“ steht ohne Säulen da (gemeldet). Plan zeigt „0 % geschafft“ bei laufender Woche (gemeldet).
3. Kein Bild für „nicht beurteilbar“, für das eigene Foto unter der Figur und für Umriss und Selbstauslöser in der Kamera. Diese drei Punkte zählen als „teilweise“.
4. Kein A17-Abfang-Test, keine einzige Messung der Erkennung. „Nicht beurteilbar“ ist hier der wichtigste Schutz und ungemessen.
5. Für den Inhaber vor dem Einreichen: Körperfotos gehen an einen KI-Dienst, dazu Trainingsrat; beides gehört in die gebündelte Rechtsprüfung.

### Nachsehen zur zweiten Prüfung (2026-11-30, 02:35 UTC, Sammelzweig `523c2f81`, Fotos von 23:46 und 00:23 UTC)

**Geprüfte Punktzahl (F3.2): 81,1 von 100** (vorher 75,0) · Teil A 31,4 (33 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 34,7 (33 von 38). Produkt 29 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar.

**Behoben und mit Bild belegt:** Neutrale Marken statt grüner Haken, „Tiefe in diesem Foto: erreicht“ in Grau. „Nicht beurteilbar“ als eigenes Ergebnis („Weite Kleidung verdeckt Knie, Hüfte oder Rücken. Diese Aufnahme zählt nicht als Analyse“) mit vier Schritten zum neuen Foto und dem Satz zu Schmerzen. Schmerz-Hinweis im Ergebnis, wenn der Nutzer Schmerzen erwähnt. Selbstauslöser mit Umriss und Ton. Säulen im Verlauf. Plan mit richtigem Enddatum. **A17 ist erfüllt** (`Tests/DataSheetTests.swift`: nur Übung, Prüfpunkt, Fotos, Erfahrung, Beschreibung, Frage; ohne Plan keine persönlichen Angaben).

**Rest**
1. Bild `4c` („Mit Foto“) zeigt die Figur auf schwarzem Grund, kein Foto. Dass das eigene Foto wirklich darunter liegt, ist damit nicht belegt (teilweise).
2. Keine einzige Messung der Erkennung. „Nicht beurteilbar“ und die Fehlerbilder sind der Kern und ungemessen; das ist der Abstand zu 85.
3. Größte Schrift nur für die Bezahlseite; drei alte Bilder (Fragebogen, Übungen, Zustimmung).
4. Rechtsfrage Körperfotos und Trainingsrat für den Inhaber vor dem Einreichen.

**Nachtrag 03:10 UTC (Sammelzweig `0b05c90e`, Fotos von 00:57 UTC):** Der Umschalter „Mit Foto | Nur Figur“ ist mit einem fotoähnlichen Beispiel und der Figur darüber belegt. Größte Schrift ist für Training, Ergebnis und Verlauf belegt. Die Erklärung zu den drei Bildern mit altem Datum (jedes Mal neu erzeugt, aber unverändert) nehme ich an, sie zählen. **Geprüfte Punktzahl (F3.2): 82,2 von 100** (vorher 81,1) · Teil A 31,4 (33 von 42) · Teil B 15,0 (6 von 8) · Eigenes Soll 35,8 (34 von 38). Produkt 29 von 34, Genauigkeit 4 von 8. Diese Zahl gilt. Nicht einreichbar. A19 bleibt „teilweise“: Bei größter Schrift ist im Verlauf „Fersen heben ab, Noch nicht ti…“ abgeschnitten, und im Ergebnis verdecken die zwei festen Knöpfe gut ein Drittel des Bildschirms, der Hinweis zur Herkunft der Gradzahlen ist nur angeschnitten zu sehen. Offen bleibt vor allem die Messung der Erkennung.

**Nachtrag 30.11.2026 (Sammelzweig `11bb2954`, App-Code `3dddbce3`, Bilder von 01:18 UTC, nur Code und Bilder)**

Neue Punktzahl: **83,2** (vorher 82,2) · Teil A 34 von 42, Teil B 6 von 8, eigenes Soll 34 von 38. Getrennt: Produkt 30 von 34, Genauigkeit 4 von 8.

- A19 jetzt erfüllt: Bild `6b` zeigt die Liste der behobenen Fehlerbilder ganz, ohne Kürzung. Bild `4f` hat bei größter Schrift keine feste Knopfleiste mehr, das Ergebnis ist frei lesbar.
- Vorbehalt ohne Abzug: Dass die Knöpfe am Ende der Seite stehen, sieht man im Bild nicht (die Seite ist länger als der Ausschnitt). Das gehört in den iPhone-Test.
- Unverändert offen: keine Messung der Erkennung (Genauigkeit 4 von 8), rechtliche Prüfung zu Körperfotos und Trainingshinweisen, iPhone-Test.

Nicht einreichbar. Ohne Messung bringen weitere kleine Runden keine Punkte mehr.

Quelle der Marktdaten: `docs/branche/03-koerper-aussehen.md`, Abschnitt „Haltungscheck“ und „Gruppenübergreifende
Lehren“. Steckbrief: `docs/WELLE2.md`, Zeile 19. Gruppe der Messlatte: B3.

Übernommen aus der Bauvorgabe `docs/soll/Haltungscheck.md`; die Bauvorgabe geht dem Steckbrief vor. Datenlage: App-Store-Seiten der Konkurrenz wurden geöffnet, aber nur im US-Store; es gibt
sehr wenige Nutzerstimmen, Reddit fehlt ganz.

## 1. Für wen und wofür (ein Satz)

Für Menschen ab 16, die im Studio oder zu Hause ohne Trainer üben und in einer Minute wissen wollen, ob ihre
Kniebeuge, ihr Kreuzheben, ihr Liegestütz oder ihr Plank sauber aussieht und was sie beim nächsten Satz als Erstes
ändern sollen.

## 1b. Anspruch (Messlatte 3.0)

„Wer ohne Trainer Kniebeuge, Liegestütz oder Unterarmstütz übt, erkennt mit Haltungscheck in unter zwei Minuten das
eine wichtigste Fehlerbild an der gezeigten Position, ohne dass sein Video das iPhone verlässt, und bekommt dabei
nicht mehr falsche Entwarnungen als mit einem Video an ChatGPT.“ Stärkste Alternative: Handyvideo an ChatGPT
(gratis) und, ohne App, Spiegel plus Video-Selbstkontrolle.

## 1c. Freigabetest (Messlatte 3.0)

- **Erkennbar:** Gelenkstellung in einem Moment aus einer Blickrichtung; von der Seite Knie-, Hüft-, Ellbogenwinkel und
  Körperlinie grob; von vorn einknickende Knie. Nicht erkennbar: Tempo, Ablauf, Gewichtsverteilung im Fuß,
  Rundung der Lendenwirbel unter weiter Kleidung, Verdrehung quer zur Kamera, alles außerhalb des Bildes.
- **Schluss:** erlaubt ist „an diesem Moment sieht X so aus, Merksatz Y“. Nie: „Technik sicher“, „verletzungsfrei“,
  Aussagen über die ganze Bewegung, Note für die Person, Schmerz-Rat.
- **Sperrfehler:** (1) Entwarnung („kein Fehlerbild“) bei einem deutlich sichtbaren runden Rücken unter Last oder
  durchhängender Hüfte im Unterarmstütz; (2) eine Auswertung trotz falscher Übung, Person nicht ganz im Bild oder
  mehrerer Personen; (3) Gradzahlen ohne sichere Erkennung auf dem iPhone; (4) Übungstipp trotz genannter Schmerzen.
- **Zielwert:** auf dem verdeckten Freigabe-Satz (mindestens 20 Fotos je Übung, mindestens 4 Übungen) das wichtigste
  Fehlerbild in mindestens 75 % der beurteilbaren Fälle richtig benannt; 0 Sperrfehler; „nicht beurteilbar“ bei allen
  angeschnittenen, dunklen oder frontal falsch aufgenommenen Fotos zählt als richtig.

## 1d. Vorlagen-Blatt (Messlatte 3.2 Nr. 34, „beste Vorlage“)

Grundlage: `docs/branche/funktionen/Haltungscheck.md` (nur Store-Texte, keine fremde App installiert). Übernommen wird die
Funktion als eigene Umsetzung, nie Code, Bilder, Texte oder Namen.

**Vorlagen:** Sculptor AI (markiert den Moment, eine Sache für den nächsten Satz, Trainings-Tagebuch), VeraLift
(vorsichtiges Feedback nur zu Sichtbarem, erste Prüfung gratis ohne Konto), FormLens (Video bleibt auf dem Gerät,
Korrektur-Pläne). Dazu Einzelideen: SetBuddy (Aufbau prüfen), SquatEye (Tiefe ja/nein).

| Übernommen | Vorbild | Stand |
| --- | --- | --- |
| Video auswerten, aus Mediathek oder in der App aufnehmen | alle, Sculptor | gebaut (`Video.swift`, `VideoRecorder`) |
| Moment markieren (Zeitmarke im Video, „Beurteilt: tiefster Punkt“) | Sculptor, VeraLift | gebaut |
| Eine Sache für den nächsten Satz, groß und vorlesbar | Sculptor | gebaut (Merksatz-Karte, Vorlesen ohne Netz) |
| Vorsichtig nur Sichtbares, ehrliche Absage | VeraLift | gebaut am Code, Testreihe fehlt |
| Erste Prüfung gratis, kein Konto | VeraLift | teilweise: 3 Gratis gesamt, Video immer gratis; „je Übung“ braucht den Kern |
| Video bleibt auf dem Gerät, Messung ohne Netz | FormLens | gebaut |
| Korrektur-Plan mit Übungen | FormLens | gebaut (Reiter „Üben“, Wochenziel, Fahrplan 4 Wochen) |
| Trainings-Tagebuch (Gewicht/Wiederholungen, Notiz je Aufnahme) | Sculptor | gebaut (`DiaryEditor`) |
| Verlauf je Übung, Vergleich | Sculptor, Formlit | gebaut, dazu Vergleich nebeneinander |
| Erinnerungen | FormLens | gebaut (täglich üben, samstags prüfen, einmalig in 7 Tagen) |
| Export und Teilen | (keiner belegt) | gebaut: Verlauf als Tabelle (CSV) im Profil, Ergebnis als Text teilen |
| Aufbau-Prüfung vor dem Senden | SetBuddy | teilweise: Video-Weg ja, Foto-Weg braucht Haken im Kern |
| Tiefe ja/knapp/nein | SquatEye | gebaut |
| Übung nachträglich ändern | (Nr. 32) | gebaut: „Andere Übung“ im Ergebnis führt zur Übungswahl und neuen Auswertung |

**Weggelassene Nachteile:** Punktzahl und Rang, Wochenabo, harte Schranke vor dem ersten Ergebnis, Bewertung trotz
nicht erkannter Gelenke (Formlit), Sätze zu Verletzungen, Echtzeit-Zählen, Trainingspläne mit Kalorien, andere Sportarten.

**Eigenes obendrauf:** Foto reicht bei Liegestütz und Plank; keine Note, höchstens drei Fehlerbilder mit Sicherheitsstufe;
Winkel als Bereich; zwei Aufnahmen nebeneinander; Startbild und tiefster Punkt getrennt; Skizze je Übung.

**Familie (28.11. abends):** Haltungscheck gehört zur Familie „Körper-Verlauf“ (Formwerk, Haarbild, Lächelcheck). Tagebuch,
Verlauf und Vorher-Nachher werden später vom Familien-Baustein ersetzt; bis dahin keine großen Umbauten dort.
Offen aus den Mustern der Wiederwert-Prüfung: Beispiel-Einträge mit echten, selbst erzeugten oder frei nutzbaren Fotos
statt Linien-Figuren; der schwebende Aufnahme-Knopf doppelt die Kachel „Foto“ auf der Startseite (beide öffnen die
Übungswahl) und muss eine eigene Aufgabe bekommen oder die Kachel entfällt.

**Neu mit Kern 2954c9a:** Video-Standbild an die KI („KI-Fehlerliste für dieses Standbild“, nur dieses eine Bild geht
hinaus, P1/V2); Rückfrage zum Ergebnis (Feld `answer`, Nr. 32); letztes Foto derselben Übung durchscheinend in der Kamera
(gleiche Position, B3.1). Gebaut, ungebaut auf dem Mac.

**Noch offen:** Direktvergleich mit ChatGPT an zehn
Fotos (Nr. 24) über den Test-Strang; Video-Standbild an die KI (P1).

## 1f. Keine Scheinzahlen (Messlatte Nr. 38, Stand 2026-11-29)

Gradzahlen nur, wenn das iPhone sie aus erkannten Gelenkpunkten gerechnet hat, gerundet als Spanne mit „etwa“ und
Herkunft („Vom iPhone aus Gelenkpunkten gerechnet“), auch in Verlauf, Teilen und Export. Gradschätzungen der KI werden
nie als Zahl gezeigt, die KI schreibt keine Gradzahlen in Texte. Vergleiche über die Zeit nur zwischen Aufnahmen gleicher
Herkunft (Foto mit Foto, Video mit Video). Nicht sicher gesehene Fehlerbilder tragen überall „bitte neu prüfen“.
Test: `testDegreesOnlyFromJointPointsWithOrigin`, `testTwoConfidenceWords`, `testUncertainFaultStaysUncertainEverywhere`.

## 1e. Folgeansichten (Messlatte Nr. 37)

Ein unsicheres Fehlerbild (KI-Sicherheit „low“) heißt überall „(unsicher)“: Ergebnis (Sicherheitsstufe je Karte), Teilen,
Export-Tabelle. Unbrauchbare Fotos werden nie gespeichert und zählen nirgends. Verlauf, Statistik und Abzeichen zählen
dieselbe Grundmenge (`TechniqueCheck.codes`, höchstens drei Fehlerbilder). Fester Testfall:
`testUncertainFaultStaysUncertainEverywhere`. Offen: die Zahl im Verlauf zählt unsichere Fehlerbilder mit, ohne sie zu kennzeichnen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| FormCheck AI (4,8 bei 114 Bewertungen, US) | Video hochladen, Auswertung mit Sicherheitswarnungen, vier Übungen, klares Angebot | Auswertung nur mit Abo (harte Schranke); kein Liegestütz, kein Plank; keine lesbaren Nutzertexte gefunden |
| FormLab (zu wenige Bewertungen, sehr neu, vorläufig) | Benennt konkrete Fehlerbilder (X-Beine, Tiefe, Fersen), Video wird nicht hochgeladen, kleiner Einmalkauf (3,99 $) | Fast nur Kniebeuge; Werbung in der Gratis-Version |
| FormCheck Bar Path Tracker (4,2 bei nur 5 Bewertungen, vorläufig) | Winkel und Hantelweg, auch Liegestütze, für Trainer gedacht | „Sehr hakelig“, erkennt Person und Hantel oft nicht, Winkel kaum lesbar |

Gymscore und Kemtai wurden nicht geöffnet und sind nicht bewertet; wird nachrecherchiert. Wichtigster Befund:
**Alle gefundenen Konkurrenten arbeiten mit Video oder Live-Kamera, keiner nur mit einem Foto.**

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Zwei Wege zur Auswertung: „Foto“ und „Aus Video“. Beim Video wertet das iPhone ein Video aus der Mediathek selbst aus, sucht die wichtigen Momente, misst die Winkel und schickt nur ein Standbild an die KI. Das Video verlässt das Gerät nie | Startseite zeigt beide Wege; Netzwerk-Test: beim Video-Weg geht genau ein Bild hinaus, kein Video | **teilweise.** Startseite zeigt „Foto“ und „Aus Video“ gleich groß (`TrainView.waysCard`); das Video wird nur auf dem iPhone ausgewertet (`Video.swift`). Das Standbild aus dem Video geht noch **nicht** an die KI: Der Kern-Ablauf nimmt keine vorgegebenen Bilder (Wunsch in `APP.md`); bis dahin führt der Bericht zum Foto-Weg |
| P2 | Aufnahme-Anleitung je Übung: welcher Moment, von welcher Seite, wie weit weg, ganze Person im Bild | Vor der Kamera je Übung eine eigene Karte mit Skizze; vier Übungen, vier verschiedene Karten | **erfüllt am Code.** Übungswahl vor der Kamera mit eigener Linien-Skizze je Übung (`PoseSketch`, sechs Haltungen in `DemoArt`), Moment je Übung (`Exercise.checkpoint`) |
| P3 | Benannte Fehlerbilder statt Note: Knie fallen nach innen, runder Rücken, Tiefe, Fersen heben ab, Hüfte hängt durch | Ergebnis listet höchstens zwei bis drei Fehlerbilder mit Namen, je mit Korrektur-Satz | **erfüllt am Code.** Höchstens drei Fehlerbilder (`sortedFaults`, Rezept „0 to 3“), je Merksatz, Grund, Übung |
| P4 | Ehrliche Absage, wenn nicht auswertbar: Person nicht ganz zu sehen, falsche Seite, zu dunkel, falsche Übung | Testfotos (angeschnitten, von vorn statt von der Seite, leerer Raum) ergeben Absage mit Tipp und zählen nicht als Gratis-Auswertung | **teilweise.** Acht Absagegründe im Rezept mit Tipp, zählen nicht (`countsAsScan`); Video mit zu wenig erkannten Bildern wird abgelehnt. Testfotos nicht gelaufen |
| P5 | Verlauf je Übung mit Vergleich nebeneinander | Übung öffnen: Liste mit Datum, zwei Aufnahmen nebeneinander, Fehlerbilder früher und heute | **erfüllt am Code.** `ExerciseDetailView`: Liste, erste und neueste Aufnahme nebeneinander mit Skelett, häufigste Fehlerbilder |
| P6 | Sicherheit: „ersetzt keinen Trainer“, „bei Schmerz abbrechen“, kein Rat bei Schmerzen | Sätze stehen am Ergebnis; Eingabe „tut weh“ führt zu Abbruch-Hinweis, nicht zu einem Tipp | **erfüllt am Code.** Schmerz-Frage, `PainCard`, KI setzt `pain_flag` und gibt dann keine Übungen; Hinweis keine medizinische Beratung |
| P7 | Erkennung muss sitzen: Die App findet die Person verlässlich oder sagt klar, dass sie sie nicht findet | Testreihe mit 20 Fotos je Übung: keine Auswertung ohne erkannte Person, keine stumme Fehlmessung | **teilweise.** Ohne sichere Erkennung keine Gradzahl, nur Worte; Testreihe mit 20 Fotos je Übung steht aus |

## 3b. Aus dem Funktionsvergleich (Runde 3)

| Nr. | Punkt | Stand |
| --- | --- | --- |
| P8 | Kniebeuge: erste Zeile „Tiefe erreicht: ja, knapp, nein“ (Vorbild SquatEye) | **gebaut.** `DepthLine` aus dem vom iPhone geschätzten Kniewinkel (bis 100° ja, bis 115° knapp), Foto- und Video-Weg; ohne Messung keine Zeile |
| P9 | Video auch in der App aufnehmen | **gebaut.** `VideoRecorder` (bis 20 s) in der Übungswahl; Video bleibt auf dem iPhone |
| P10 | Erste Auswertung je Übung gratis, ohne Konto (Vorbild VeraLift) | **teilweise.** Kein Konto; 3 Gratis-Auswertungen gesamt, Video-Weg immer gratis. „Je Übung“ braucht einen Zähler im Kern (Wunsch in `APP.md`) |
| P11 | Aufbau-Prüfung vor der Auswertung (Vorbild SetBuddy) | **teilweise.** Video-Weg prüft die Erkennung vor jeder Aussage; beim Foto-Weg prüft erst die KI. Eine Prüfung auf dem iPhone vor dem Senden braucht einen Haken im Kern-Ablauf (Wunsch in `APP.md`) |

Weglassen laut Vergleich: Punktzahl und Rang (erledigt), Echtzeit-Zählen, andere Sportarten, Sätze zu Verletzungen.
Der 4-Wochen-Fahrplan bleibt als Technik-Fahrplan (Prüfen, Korrektur üben, Neu prüfen), kein Trainingsplan mit Sätzen und Gewichten.

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Liegestütz und Plank als Haltepositionen. Dort ist ein Foto so gut wie ein Video, und fast keine Konkurrenz-App hat sie | Beide Übungen sind voll ausgebaut (Anleitung, Fehlerbilder, Verlauf), nicht nur aufgelistet | **erfüllt am Code.** Zielwinkel, Fehlerbilder, Skizze, Video-Regel „Körperlinie über die ganze Haltezeit“ |
| V2 | Video bleibt auf dem iPhone, und das wird gezeigt: Winkel misst das Gerät, die KI bekommt nur ein Standbild zum Erklären | Hinweis am Video-Weg; Messwerte erscheinen auch ohne Netz, nur die Erklärung braucht Netz | **teilweise.** Hinweis am Video-Weg, Messung ohne Netz; die KI-Erklärung zum Standbild fehlt noch (siehe P1) |
| V3 | Markierungen direkt auf dem Bild (Linie Rücken, Knie über Fuß) und ein Hauptfehler zuerst statt zehn Hinweisen | Ergebnisbild trägt Linien; oben steht genau ein „Das zuerst ändern“ | **erfüllt am Code.** Skelett und Winkel auf dem Bild, oben genau ein „Das zuerst ändern“ (`FaultCard`, Nr. 1) und ein Merksatz |
| V4 | Bei Kniebeuge und Kreuzheben zwei Momente: Start und tiefster Punkt (beim Foto-Weg zwei Fotos, beim Video-Weg sucht das Gerät sie selbst) | Ergebnis zeigt beide Momente getrennt | **erfüllt am Code.** Foto-Weg: Zusatzfoto Startposition, im Ergebnis getrennt gezeigt; Video-Weg: Startbild wird selbst gesucht (`MotionRules.startIndex`) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | So tun, als beurteile ein Standbild die ganze Bewegung | Ergebnis nennt den beurteilten Moment („am tiefsten Punkt“); kein Satz über Tempo oder Ablauf beim Foto-Weg | **erfüllt.** Ergebnis zeigt „Beurteilt: tiefster Punkt“ (`phase`); Rezept verbietet Aussagen über Tempo und Ablauf |
| F2 | Winkel mit Scheingenauigkeit („87,3 Grad“) | Winkel nur gerundet und als Bereich (z. B. „etwa 85 bis 95 Grad“) oder als Stufe | **erfüllt.** Winkel auf 5 Grad gerundet als Bereich („etwa 85–95°“, `displayRange`) |
| F3 | Auswerten trotz schlechter Erkennung | Siehe P4 und P7; bei Zweifel Sicherheitsstufe „unsicher“ oder Absage | **erfüllt am Code.** Keine Gradzahl ohne Messung von der Seite; Sicherheitsstufe je Fehlerbild; KI lässt unsichere Fehler weg |
| F4 | Aussagen zu Verletzung, Schmerz oder Heilung (Apple 1.4.1) | Texte DE und EN ohne „Verletzung vermeiden“, „schont den Rücken“, „Diagnose“ | **erfüllt.** Texte DE/EN ohne Verletzungs- oder Heilungsaussagen geprüft; Rezept verbietet sie |
| F5 | Gesamtnote für den Menschen oder die „Technik-Note 6,5“ | Kein Zahlenwert für die Person; nur Fehlerbilder, Verlauf, Tipps | **erfüllt.** Keine Punkte mehr: Ergebnis, Verlauf und Abzeichen zählen nur Fehlerbilder |
| F6 | Wochenabo oder Zusatzkäufe je Auswertung | Kein Wochen-Produkt angelegt, keine Scan-Pakete | **erfüllt.** Nur Jahres- und Monatsabo, keine Scan-Pakete |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 Erstes Ergebnis gratis:** mindestens eine volle Auswertung vor der Bezahlseite; Absagen zählen nicht mit.
- **A7 Spanne und Sicherheitsstufe:** Winkel als Bereich, dazu „sicher / mittel / unsicher“ je Fehlerbild.
- **A8 Begründung:** jedes Fehlerbild mit „weil …“ und Bezug auf die Stelle im Bild.
- **A9 Gleiches Bild, gleiches Ergebnis:** Auswertungen speichern; Winkel vom Gerät sind von Haus aus stabil. Testfotos zweimal auswerten.
- **A10 Schlechte Fotos ablehnen:** siehe P4.
- **A11 Korrigieren und neu auswerten:** Übung, Seite und Moment lassen sich nachträglich ändern.
- **A12 Nicht mehr behaupten als das Bild hergibt:** siehe F1; „kein Fehler gefunden“ heißt nie „Technik sicher“.
- **A13 Gemessen und geschätzt trennen:** Winkel „vom iPhone gemessen“, Erklärung „KI-Einschätzung“.
- **A14 Nächster Schritt:** ein Merksatz für den nächsten Satz („Fersen in den Boden drücken“), dazu „in einer Woche wieder prüfen“.
- **A15 Verlauf und Erinnerung:** je Übung, Erinnerung im Wochentakt wählbar.
- **A16 Mehr als ChatGPT:** Winkelmessung und Video-Auswertung auf dem Gerät.
- **A17 Ehrlicher Datenschutz-Satz vor dem ersten Foto:** „Ein Standbild wird zur Auswertung kurz übertragen und nicht gespeichert. Dein Video und alles andere bleiben auf dem iPhone.“ Nicht „Fotos bleiben auf dem Gerät“ (so steht es im Marktbericht, das wäre nach A17 falsch).
- **A18 Fragebogen kurz:** höchstens Übungsauswahl und Erfahrung; beides muss im Ergebnis wirken.
- **A20, B3.3, B3.4:** 16+, keine Gesamtnote, Winkel klar als Schätzung nach Augenschein.
- **B3.1 Aufnahme-Schablone, B3.2 Vergleich nebeneinander:** siehe P2 und P5.
- **Kein Wochenabo im Vordergrund (A4):** Die App legt gar kein Wochen-Produkt an. Jahrespreis im Bereich der Konkurrenz (dort 20 bis 40 $ pro Jahr).

## 7. Kommt aus dem Kern, nicht selbst bauen

- Zustimmung vor dem ersten Bild an den KI-Dienst (A21). Fehlt im Kern noch; als Wunsch in `APP.md` eintragen, nicht selbst nachbauen.
- Bezahlseite mit Preis, Zeitraum, Abbuchungstag, Schließen, Wiederherstellen (A3, A4); Abo verwalten und Kündigen im Profil (A6).
- Altersabfrage, Hinweis-Bildschirm, Abzeichen und Serien, Menüleiste, Profil.
- Foto-Ablauf mit bis zu vier Fotos (`ScanFlowView`). Der Weg „Aus Video“ und die Winkelmessung sind **eigene Dateien der App**; der Kern wird dafür nicht geändert.

## 8. Die fünf wichtigsten Dinge für diese App

1. Der Weg „Aus Video“, komplett auf dem Gerät, mit nur einem Standbild an die KI. Ohne ihn verliert die App den Vergleich mit jeder Konkurrenz-App.
2. Verlässliche Erkennung und ehrliche Absage. Das ist die einzige belegte Nutzerklage der Nische.
3. Liegestütz und Plank voll ausbauen: Hier gibt es praktisch keine Konkurrenz.
4. Ein Hauptfehler mit Linie im Bild und einem Merksatz, statt Note und langer Liste.
5. Gratis-Auswertung vor der Bezahlseite, kein Wochenabo, fairer Jahrespreis.

## 9. Widersprüche zum Steckbrief

- **„Foto der Übungsposition“ allein reicht nicht.** Der Steckbrief plant nur das Foto; der Markt arbeitet durchweg mit Video. Abgestimmte Lösung: Foto bleibt, „Aus Video“ kommt dazu (P1).
- **„Gelenkwinkel-Hinweise“ von der KI raten zu lassen wäre Scheingenauigkeit.** Vorschlag: Winkel misst immer das iPhone (auch am Foto, wenn es die Person erkennt); erkennt es sie nicht, gibt es keine Gradzahl, nur das Fehlerbild in Worten.
- **Abo gegen Einmalkauf:** Nutzer loben ausdrücklich eine App mit kleinem Einmalpreis und nennen ein Abo hier unpassend (dünn belegt, wenige Stimmen). Die Bezahlseite kommt aus dem Kern und kennt Abos. Vorschlag: mit niedrigem Jahrespreis starten; ein Einmalkauf ist eine Geld-Entscheidung für den Inhaber und gehört gebündelt vorgelegt.

## 10. Punktzahl und Verlauf

Streng nach `docs/MESSLATTE.md` 1.2; was nur im Code steht und nicht im Test oder auf einem Bildschirmfoto belegt ist,
zählt höchstens „teilweise“, wenn der Test es ausdrücklich verlangt.

- **Teil A (40):** 30 von 42 → **28,6**. Erfüllt: A1, A4, A5, A7, A8, A12, A13, A14, A15, A16, A18. Teilweise: A3 (Kern,
  Foto fehlt), A6 (Kern, Foto fehlt), A9 (kein Doppeltest), A10 (keine Testfotos), A11 (nur neu aufnehmen mit Beschreibung,
  Übung oder Moment nachträglich nicht änderbar), A17 (Satz vor der Kamera, aber kein Export), A20 (eigene Variante, Abgleich
  der Fotos steht aus). Offen: A2 (Preis erst auf der Bezahlseite, Kern), A19 (noch kein Mac-Bau), A21 (Zustimmung, Kern).
- **Nische B3 (20):** 8 von 10 → **16**. B3.2, B3.3, B3.4 erfüllt; B3.1 teilweise (Skizze und Ecken-Rahmen, kein Umriss im
  Kamerabild); B3.5 teilweise (Video auf dem Gerät, Standbild noch nicht an die KI).
- **Eigenes Soll (40):** 30 von 34 → **35,3**. Teilweise: P1, P4, P7, V2.
- **Summe: 80.** Offene Sperrpunkte: A3, A19, A20 (teilweise), A21.

Gegenprüfung (unabhängig, Messlatte 2.0, vorläufig): **52,5**. Danach behoben: Profil-Satz zum Datenschutz (A17),
Winkel heißen überall „vom iPhone geschätzt“ statt „gemessen“, „alles im Zielbereich“ gilt ausdrücklich nur für den
Blickwinkel, Sicherheitsstufe heißt „Klare / Mittlere / Unklare Sicht“ statt „Sicher“ (A12, B3.4).

### Nächste Runde

1. Video-Standbild an die KI (P1, V2), sobald der Kern-Ablauf vorgegebene Bilder annimmt; sonst eigener kleiner Ablauf
   mit der Zustimmung aus dem Kern.
2. Mac-Bau grün, Bildschirmfotos prüfen (A19, A20, A3).
3. Nachträglich Übung und Moment ändern (A11).
4. Testfotos: angeschnitten, von vorn, leerer Raum, je Übung (P4, P7, A10); zweimal auswerten (A9).
5. Umriss der Skizze im Kamerabild, sobald der Kern das erlaubt (B3.1).
6. Preise in App Store Connect auf 2,99 € Monat / 21,99 € Jahr setzen (Annahme 14.12. nach der Regel des Inhabers: 7 Tage gratis, dann Abo, etwa 10 % unter der Konkurrenz, jetzt Hevy).

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben |
| 1 | 2026-11-28 | 80 | Bauvorgabe umgesetzt: keine Punkte für die Person, Winkel als Bereich, höchstens drei Fehlerbilder mit Sicherheitsstufe, „Das zuerst ändern“, Erinnerung in einer Woche, beurteilter Moment, Skizze je Übung, beide Wege auf der Startseite, Startbild im Video, Fragebogen von neun auf fünf Schritte |
| Urteil 1 | 2026-11-29 | wartet auf Gegenprüfung (gebaut 4db0e54a, Nachbesserung 0c0411e2) | Urteil Runde 1 (Claude statt Astra, Abschnitt E) umgesetzt, ohne KI-Lauf: Gradzahlen nur aus Gelenkpunkten des iPhones mit Herkunft (Ergebnis, Verlauf, Teilen, Export, mit Test); „Nicht beurteilbar“ als eigenes Ergebnis (schräger Winkel, Körper angeschnitten, weite Kleidung, unklare Sicht, zu dunkel) mit „So fotografierst du es neu“, zählt nicht als Aufnahme; nie ein grünes Gesamturteil, sondern „In diesem Moment nichts Auffälliges gesehen“, Schmerz-Hinweis im Ergebnis; eigenes Foto unter der Figur umschaltbar; ein Aufnahme-Knopf auf „Training“, klassische Leiste mit Wörtern ohne schwebenden Knopf; Ergebnis mit zwei Aktionen, Rest im Menü oben; Verlauf als Säulen mit Achse, „Behoben“ groß; zwei Stufen „Sicher gesehen“ / „Bitte neu prüfen“; Umriss in der Kamera, eigener Selbstauslöser (10 s, Ton) für Foto und Video; Plan-Seite mit erstem Schritt und Knopf „Erste Übung aufnehmen“, Beispieldaten im laufenden Plan |
| Urteil 1b | 2026-11-30 | Prüfer 81,1 (vorher 75,0) | Neutrale Marken statt grüner Haken, Belegbilder für „nicht beurteilbar“, Schmerz-Hinweis, Selbstauslöser, Abfang-Test zum Datenblatt. Danach: Umschalter „Mit Foto / Nur Figur“ zeigt beide Wörter, Beispielbild wie ein Foto (Wand, Boden, Person), größte Schrift auch für Training, Ergebnis und Verlauf. Bilder 1, 1b und 3-zustimmung sind bei jedem Lauf neu erstellt, aber Byte für Byte gleich geblieben (Fragebogen und Zustimmung unverändert), deshalb tragen sie ein älteres Datum. Die Erkennung am echten Menschen wartet auf KI-Guthaben. |

## Marke und Gestaltung (SOLL.md Nachträge 19:40 / 19:50, Pflicht)
1. **Internationaler Name**: ein Name für alle Länder, sprechbar in DE EN FR ES IT PT NL PL, ohne Fehlklang, Marke EU/USA und App-Store-Name frei.
   Entschieden 15.12.2026: **Setfolio** (Astra Runde 1 und blinde Runde 2 Platz 1, `marke/`); „Satzbuch“ war deutsch und ist ersetzt.
   Untertitel im App Store je Sprache übersetzt, Name gleich. Markenprüfung (DPMA, EUIPO, USPTO) steht beim Inhaber aus.
2. **Mehrsprachig von Anfang an**: 8 Sprachen + Sprachumschalter (Ich → Sprache) – gebaut.
3. **Reihenfolge**: Name → Markenidee (ein Satz) → Logo/App-Symbol → Grundstile aus derselben Markenidee → Bildschirm-Varianten. Name, Logo, Design gehören sichtbar zusammen.
   Der Grundstil „Bogen“ (v3, gemeinsamer Platz 1 Claude + Astra) steht; der neue Name wird daraufhin mit geprüft (Zusatzkriterium „passt zu Name und Markenidee“).
4. **Abstimmung**: jede Stufe Claude + Astra unabhängig, blinde gemeinsame Bewertung, bis 3 Runden, Ergebnis ohne Rückfrage übernehmen; alles in `marke/`.
