# Formwerk: Nachprüfung der Funktion

# 28.12., Funktion nach Umbau

Stand `fb783bd700153d29669609e53922efa31ec271be` (Zweig `claude/pruefung-formwerk`, 26.12.2026). Neu geprüft von einer Stelle, die nichts daran gebaut hat. Nur Funktion, keine Design-Noten.

**Urteil: Funktion noch nicht bestanden. Kein schwerer Mangel, sieben mittlere (F1 bis F7), zwölf kleine (F8 bis F19).** Datenschutz, Altersgrenze, Bau ohne KI-Adresse und Sprachen sind in Ordnung. Das Hauptversprechen („Veränderung nur, wenn sie echt ist“) hält die App noch nicht: Kleidung, Kamera-Neigung und die normale Schwankung der KI führen zu falschen Meldungen.

**Wie geprüft:** ganzer App-Code, Tests, Datenschutzseite und die benutzten Kernteile gelesen. Dazu eigene Rechnung unter Linux mit dem unveränderten Rechenteil der App (`Outline`, `SleeveLine`, `LineStory`, `BodyFatChange`, `Trend`): künstliche Körper mit Drehung, Kamera-Neigung, Abstand, Atmung, Maskenrand und Stoff, je Reihe 300 Fotos und Vergleichspaare. Die Größe der Schwankungen ist eine **Annahme von mir**, keine Messung an echten Menschen. Die Prozentwerte zeigen deshalb die Größenordnung.

Ältere Aufgaben zur Funktion gibt es nicht (keine `koordination/pruefung-apps/Formwerk.md`). Die Design-Aufgaben in `design/Formwerk.md` brauchen Fotos und sind hier nicht beurteilt. Eine Ausnahme: der Widerspruch bei den Preisen (D5) betrifft auch die Funktion, siehe Abschnitt 5.

## 1. Eigene Rechnung

### Zwei Fotos vom selben, unveränderten Körper

| Reihe | Schulter falsch gemeldet | Taille falsch gemeldet | mindestens eins |
|---|---|---|---|
| sehr sorgfältig (Drehung ±2°, Neigung ±1°) | 0 % | 5 % | 5 % |
| sorgfältig, gleiche enge Kleidung (Drehung ±4°, Neigung ±2°, Atmung ±1 %) | 6 % | 32 % | **34 %** |
| locker, gleiche enge Kleidung (Drehung ±7°, Neigung ±4°, Atmung ±1,5 %) | 33 % | 50 % | **59 %** |
| sorgfältig, mal T-Shirt, mal eng | 9 % | 67 % | **67 %**, davon fast die Hälfte 5 % und mehr |

### Einzelne Ursachen (alles andere gleich, die App sagt jedes Mal „Der Vergleich wird sauber“)

| Ursache | Meldung der App |
|---|---|
| T-Shirt steht je Seite 5 / 10 / 20 mm ab | Taille 3 / 7 / 13 % breiter |
| Kamera 8° / 10° / 15° nach oben geneigt | Taille 3 / 4 / 7 % schmaler, ab 10° auch Schultern 2 bis 6 % schmaler |
| Körper 15° / 20° / 25° gedreht | Schultern 3 / 4 / 7 % schmaler. Gesperrt wird erst bei 28° |
| Kamera-Höhe allein, iPhone gerade; Abstand 26 cm näher bis 44 cm weiter | keine falsche Meldung |
| Bauch 3 % / 5 % breiter (echt oder nach dem Essen) | wird erkannt |

### Schwankung der KI bei unverändertem Körper

| Angabe | Falschmeldung |
|---|---|
| Körperfett, Schätzung schwankt um ±1 / ±1,5 / ±2 Punkte | 30 / 48 / 60 % „etwas niedriger“ oder „höher“; bei ±1,5 überlappen sich in 79 % dieser Meldungen die beiden Spannen |
| Muskeln, je Bereich in 10 / 20 % der Fälle eine Note daneben (5 Bereiche) | 64 / 87 % mindestens eine falsche Entwicklung |

## 2. Prüfpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Veränderung nur über der Unsicherheit | **nicht bestanden** | F2, F3, F4 |
| Haltung und Abstand sperren den Vergleich | bestanden | `Outline.swift:320` bis `345` und `OutlineComparison`; Tests in `OutlineTests`; nachgerechnet: schief, Arme am Körper, zu weit weg werden gesperrt |
| Kamera-Höhe | teilweise | Höhe allein ist harmlos, die Neigung wird nicht geprüft (F2) |
| Kleidung | **nicht bestanden** | F1 |
| Körperfett als Spanne je Geschlecht | bestanden | Spanne mindestens 4 Punkte, Schutzgrenze 10 / 18 / 14 (`Plan.swift:55`), kein Einzelwert in der Anweisung an die KI |
| Unter 18 | bestanden | es zählt das volle Kalenderjahr (Test); die KI lehnt jung wirkende Personen ab (`looks_underage`). Selbstauskunft, siehe F12 |
| Essstörung | bestanden, mit Lücke F7 | Hilfenummern nach Land, Zahlen ausblendbar, kein Abnehm-Ziel (`Plan.swift:49`) |
| Starkes Untergewicht | teilweise | Hinweis auf Start, Plan und Ergebnis, fehlt im Vergleich und Verlauf (F7) |
| Schwangerschaft | **nicht bestanden** | kommt nirgends vor (F6) |
| Keine Wertung, keine Beschämung, keine extremen Ratschläge | bestanden | Anweisung an die KI (`physique.ts`), Test `testTextsStayRespectful` |
| Fotos geschützt und nicht in der Sicherung | bestanden | `PhotoVault.swift:25` (voller Dateischutz) und `:50`; nicht in der Mediathek, Ortsangaben entfernt |
| Sperre und Vorschau in der App-Übersicht | bestanden | Abdeckung an der Wurzel und auf den Fenstern, Tests in `PrivacyTests`; Randfall F16 |
| Löschen vollständig | bestanden, klein F10 | Fotos, Linien, Zwischenspeicher und Zwischendateien einzeln und gesamt |
| Was gesendet wird, steht im Datenblatt | bestanden | `APP.md` und `docs/formwerk/privacy.html` nennen alle Felder, auch die Geräte-Kennung |
| Gesicht entfernt | nein, und nicht gesagt | F8 |
| Fotos anderer Personen | bestanden | die KI lehnt mehrere Personen ab; ohne KI siehe F18 |
| Erinnerungen und Zeitzonen | bestanden | Ortszeit ohne feste Zeitzone, 9 Uhr im eigenen Rhythmus, Testende zwei Tage vorher (`FormPaywall.swift:347`, `:396`) |
| Bau ohne KI-Adresse | bestanden | Beispiel nur im Entwickler-Bau (`Recipe.swift:44`), sonst „Gerade ist keine Auswertung möglich“, Gratis-Prüfung bleibt erhalten |
| Eingetippter Text erreicht die KI | bestanden | `user_correction`, angehängt in `proxy/src/index.ts:217`; die 9 Proxy-Tests für Formwerk und Ergänzungen selbst laufen lassen, grün |
| 8 Sprachen | bestanden | je 435 Texte in der App und 269 im Kern, nichts fehlt, Platzhalter gleich; `check_strings.py` OK |
| `PrivacyInfo.xcprivacy` | teilweise | C617.1 vorhanden, Geräte-Kennung fehlt (F9) |
| Leere Versprechen | **nicht bestanden** | „Der Vergleich wird sauber“ (F1, F5) |

## 3. Mittlere Mängel

| Nr. | Häufigkeit | Ablauf und Ursache | Lösung und Test |
|---|---|---|---|
| **F1** Kleidung wird beim Vergleich nicht beachtet | häufig | Erstes Foto im T-Shirt, zweites im Tanktop: Bei 10 mm Stoff meldet die App „Taille 6 % schmaler“. Der Kamera-Hinweis lädt dazu ein: „Ein T-Shirt geht auch“ (`camera.hint.clothes`). `AlignmentIssue` kennt keine Kleidung, und `result.width.note` nennt nur Haltung und Abstand. | Nach der Aufnahme fragen: „Gleiche Kleidung wie beim letzten Mal?“ und die Antwort speichern. Bei „Nein“ oder unbekannt keine Zahl, sondern der Grund. Hinweis ändern: „Eng anliegend, jedes Mal dasselbe.“ Test: gleiche Linie, andere Kleidung ergibt keine Zahl. |
| **F2** Schwelle von 2 % ist zu klein, Kamera-Neigung wird nicht geprüft | häufig | `Outline.swift:434`. Auch bei sorgfältigen Fotos in enger Kleidung etwa jeder dritte Vergleich falsch. Das iPhone 10° nach oben geneigt, etwa ans Regal gelehnt, ergibt „Taille 4 % schmaler“. | Schulter ab 4 %, Taille ab 5 %: In der sorgfältigen Reihe sinkt es so von 34 auf 0 %, in der lockeren von 59 auf 20 %. Dazu die Neigung beim Auslösen mit dem Lagesensor messen und ab etwa 4° Unterschied nicht vergleichen. Die endgültige Schwelle an echten Fotos messen: 5 Personen, je 10 Fotos an einem Tag. Test: Zufallsreihe mit höchstens 5 % Falschmeldungen. |
| **F3** Körperfett „etwas niedriger“, obwohl sich die Spannen überlappen | häufig bei KI-Nutzung | `BodyFatChange.step` (`Models.swift:135`) meldet ab mehr als 1,5 Punkten. „16–20 % → 14–18 %“ gilt als „etwas niedriger“. Unter dem Verlauf steht dagegen, dass der Wert bei Überlappung gleich geblieben sein kann (`progress.caption.bf`). Die App widerspricht sich. | Veränderung nur, wenn sich die Spannen nicht überlappen, sonst „etwa gleich“. `testSmallChangesCountAsSame` hält das jetzige Verhalten fest und muss mit geändert werden. |
| **F4** Muskeln „weiter entwickelt“ schon bei einer Note Unterschied | häufig bei KI-Nutzung | `Trend` (`Models.swift:96`) meldet ab 1. Das eigene Soll-Konzept sagt „±1 gilt als gleich“ (`SOLL.md:206` und `:239`). Von 5 auf 6 heißt es „weiter entwickelt“, obwohl die Stufe in Worten dieselbe bleibt. Auch das Abzeichen „Sichtbar weiter“ hängt daran (`Achievements.swift:26`). | Erst ab 2 Noten melden, beim Abzeichen ebenso. Test: 6 auf 7 gleich, 5 auf 7 weiter. Der jetzige Test verlangt für 6 auf 7 das Falsche. |
| **F5** Ein untaugliches erstes Foto verhindert dauerhaft jeden Vergleich | mittel, vor allem bei alten Fotos, zu denen die App selbst einlädt | `LineStory` (`LineGap.swift:177`) und `CheckInResultView.swift:50` nehmen immer das älteste Foto, wenn es nur nicht abgeschnitten ist. Lagen dort die Arme an, stand die Person schief oder zu weit weg, gibt es auf Start, Ergebnis und Verlauf nie eine Veränderung. Nachgerechnet in allen drei Fällen. Die Kamera vergleicht aber mit dem **letzten** Foto und verspricht „Der Vergleich wird sauber“. Einziger Ausweg: das alte Foto löschen. | Als Bezug das älteste Foto nehmen, das für sich taugt **und** zum neuesten passt; das Datum steht schon dabei. Die Kamera prüft gegen denselben Bezug. Test: erstes Foto mit angelegten Armen, zweites und drittes gut, Vergleich zwei gegen drei erscheint. |
| **F6** Schwangerschaft kommt nicht vor | selten bis mittel, aber mit Schaden | Weder Fragebogen noch Texte noch Anweisung an die KI erwähnen sie. Eine Schwangere kann „Fett ab“ wählen, bekommt eine Körperfett-Schätzung und „Taille breiter“. | Im Fragebogen fragen, im Profil änderbar: „Bist du schwanger oder hast du vor Kurzem entbunden?“ Bei Ja kein Abnehm-Ziel, keine Körperfett-Zahl, Training nur nach ärztlichem Rat. Die Angabe nicht senden, nur auf dem iPhone nutzen. In der Anweisung: Bei erkennbarer Schwangerschaft keine Schätzung. Test wie beim niedrigen Gewicht. |
| **F7** Schutz bei Untergewicht endet am Vergleich und Verlauf | selten, aber mit Schaden | `needsCare` wird nur auf Start, Plan und Ergebnis benutzt, nicht in `CompareView` und `ProgressScreen`. Dort sieht eine Person mit starkem Untergewicht weiter sinkende Taille, Gewicht und Körperfett ohne ein Wort. Ein Foto jede Woche und sieben Trainings je Woche bleiben wählbar. | Hinweis auch dort zeigen, Abnahmen ohne Zahl. Rhythmus mindestens 2 Wochen, höchstens 4 Trainings. Test: niedriges Gewicht ergibt in allen Ansichten den Hinweis. |

## 4. Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| F8 | Das Gesicht wird mitgeschickt. Zustimmung und Datenschutzseite sagen nur „Fotos deines Körpers“. | Vor dem Senden unkenntlich machen; mindestens klar sagen. Für die Schätzung wird es nicht gebraucht. |
| F9 | Geräte-Kennung fehlt in `PrivacyInfo.xcprivacy`, wird aber gesendet. | Eintrag ergänzen (DeviceID, nur für die Funktion). |
| F10 | Zwischengespeicherte KI-Antworten sind bis zum nächsten Start nicht von der iPhone-Sicherung ausgenommen (`PhotoVault.swift:69`). Schon zugestellte Mitteilungen bleiben nach „Alles löschen“ stehen. Gewicht, Geburtsjahr und Körperbild-Antwort liegen in den App-Einstellungen und sind immer in der Sicherung. | Beim Schreiben kennzeichnen, zugestellte Mitteilungen entfernen, Plan in den geschützten Ordner legen oder die Datenschutzseite anpassen. |
| F11 | „Alles löschen“ sagt nicht, dass Gratis-Zähler und Geräte-Kennung bleiben (steht nur auf der Datenschutzseite). | Einen Satz ergänzen. |
| F12 | Nach „erst ab 18“ kann man sofort zurück und ein anderes Jahr wählen. Alte Fotos aus der Zeit unter 18 lassen sich einlesen (bleiben auf dem iPhone). | Aufnahmedatum gegen das Geburtsjahr prüfen und solche Fotos ablehnen. |
| F13 | Ein altes Foto, in der Kamera aus der Mediathek gewählt, bekommt das heutige Datum. Alte Fotos ohne Datum lassen sich beim Einlesen mit „heute“ speichern. | Aufnahmedatum übernehmen, sonst Eingabe verlangen. |
| F14 | „Diese Antwort wird nie übertragen“ (Körperbild): Die Antwort selbst nicht, aber das dadurch geänderte Ziel und „Zahlen ausblenden“ gehen mit (`Recipe.swift:126` und `:128`). | Satz genauer fassen. |
| F15 | Gewicht erst ab 40 kg wählbar. Wer weniger wiegt, gilt eventuell nicht als untergewichtig. | Ab 30 kg. |
| F16 | Wer den iPhone-Code abschaltet, kommt bis zum erneuten Einrichten nicht mehr in die gesperrte App. | Grund und Ausweg auf dem Sperrbild nennen. |
| F17 | Hilfeseite im Netz nennt nur deutsche Hilfenummern. Name, Anschrift und E-Mail sind noch Platzhalter (Inhaber). | Verzeichnis je Land verlinken. |
| F18 | Ohne KI verschmelzen zwei Personen, die sich berühren, zu einer Linie. Der Satz „nur eigene Fotos“ fehlt. | Satz beim Einlesen ergänzen. |
| F19 | Der Körper darf 25° gedreht sein, bevor gesperrt wird. | Bis zur Messung aus F2 den Hinweis „gerade zur Kamera“ zeigen; mit 4 % Schwelle bleiben 15° folgenlos. |

## 5. Tests, Bau, verlorene Funktionen

- **Kein Prüflauf für diesen Stand** (die letzte Einspielung trägt `[skip ci]`). Die letzten Läufe des Zweigs sind vom 22.12.: 51029168840 fehlgeschlagen, 51193638232 (Bilder) fehlgeschlagen, bevor Fotos entstanden. „73 Tests grün“ steht nur in Einspielungs-Texten, spätere nennen „ungetestet“. **Ob die App baut und die Tests grün sind, ist offen.**
- Der Stand hat 82 Tests. Keine Prüfung abgeschwächt gefunden: Geändert wurden Sollwerte zum neuen Beispiel (Schulterbreite 0,263 auf 0,266, Beispiel-Noten), der Foto-Test prüft jetzt mehr. Weggefallen ist die Prüfung, dass die Bezahlseite kein vergangenes Datum nennt; die neue Überschrift enthält kein Datum. F3 und F4 sind durch Tests festgeschrieben, die das falsche Verhalten verlangen.
- Verlorene Funktionen: keine gefunden.
- Preise (Design-Aufgabe D5): Die Bezahlseite nimmt Preise und Termine aus dem Laden. Ob Plan und Bezahlseite dasselbe zeigen, zeigen erst Fotos.

## 6. Funde für alle Apps

1. Schwellen für „Veränderung“ immer mit einer Zufallsreihe am unveränderten Gegenstand prüfen, höchstens 5 % Falschmeldungen. Betrifft jede App mit Vorher und Nachher.
2. KI-Noten nie bei einem Schritt Unterschied als Entwicklung melden, Spannen nie bei Überlappung.
3. Der Kern schreibt KI-Antworten ohne Kennzeichen gegen die Sicherung. Jede App mit heiklen Fotos ist betroffen.
4. Geräte-Kennung in jeder `PrivacyInfo.xcprivacy` nachsehen.

## 7. Wartet auf Fotos, Mac oder iPhone

- Bau und Testlauf für `fb783bd70`.
- Güte von Apples Personen-Erkennung an echten Menschen (Haare, weite Hosen, Spiegel, dunkler Raum) und echte Schwankung für F2.
- Wiederholbarkeit der KI-Schätzung (F3, F4), mit eingerichteter KI-Adresse.
- Dateischutz, Sperre, App-Übersicht und Löschen am Gerät; Mitteilungen über einen Zeitzonenwechsel.
- Kauf und Wiederherstellen, iPhone quer gehalten, alle Ansichten (warten auf Fotos).
