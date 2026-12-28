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

# 28.12., Funktion nach Lauf 1

Stand `407fdd48a1d5aa16f1a56c6033c81ca282f7af66` gegen `fb783bd70`. Alle Änderungen gelesen, Rechenteil unter Linux mit eigenen Zufallsreihen nachgerechnet (60 Verläufe je Reihe, eigene Körper, Drehung, Neigung, Abstand, Atmung, Maskenrand; angenommene Schwankungen, keine echten Menschen).

**Urteil: Funktion noch nicht bestanden. Ein schwerer Mangel (N1), drei mittlere (N2 bis N4), acht kleine (N5 bis N12).** Die Fehlmeldungen sind behoben, der Schutz ist viel besser. N1 bis N4 sind durch den Umbau neu entstanden und jeweils mit wenigen Zeilen lösbar.

## 1. F1 bis F19

| Nr. | Ergebnis | Beleg |
|---|---|---|
| F1 Kleidung | bestanden, Folge N4 | `OutlineComparison`: ungleiche oder unbekannte Kleidung ergibt keine Zahl |
| F2 Schwelle, Neigung, Bestätigung | bestanden | Zahlen in Abschnitt 3. Vorzeichen der Neigung für vordere und hintere Kamera nachgerechnet, richtig |
| F3 Körperfett | bestanden, Rest N8 | nur ohne Überlappung oder Berührung der Spannen |
| F4 Muskeln | bestanden | erst ab 2 Stufen, auch beim Abzeichen |
| F5 Startbild | bestanden | ältestes taugliches und passendes Foto, überall dieselbe Rechnung |
| F6 Schwangerschaft | bestanden, Rest N9 und N10 | Frage, Profil-Schalter, keine Auswertung, keine Zahlen, nie gesendet |
| F7 Untergewicht | bestanden, Lücke N3 | `Care` auf Start, Plan, Kamera, Ergebnis, Vergleich, Verlauf, Einzelansicht, Profil; höchstens 4 Trainings, mindestens 2 Wochen |
| F8 Kopf verdecken | **nicht bestanden** | N1 |
| F9 Geräte-Kennung | bestanden | in `PrivacyInfo.xcprivacy`, C617.1 weiter da |
| F10 Sicherung, Mitteilungen, Plan | teilweise | Ordner von Anfang an ausgenommen, zugestellte Mitteilungen weg; der Umzug des Plans erzeugt N3 |
| F11 Löschtext | bestanden | nennt Gratis-Zähler und Kennung |
| F12 Fotos unter 18 | teilweise | erstes Foto und Einlesen geprüft, Zusatzfotos nicht (N5). „Zurück“ nach der Altersfrage liegt im Kern, offen |
| F13 Datum | bestanden | aus dem Foto, sonst muss es genannt werden |
| F14, F15, F16, F17, F18, F19 | bestanden | Texte, 30 kg, Sperrbild, Verzeichnis je Land, „nur eigene Fotos“, „gerade zur Kamera“ |

Acht Sprachen: je 469 Texte, nichts fehlt, Platzhalter gleich, `check_strings.py` OK. Die neuen Texte in allen Sprachen stichprobenhaft gelesen, richtig.

## 2. Neue Mängel

### N1, schwer: Kopf wird bei angeschnittenen Fotos nur zum Teil verdeckt und trotzdem gesendet
- **Ablauf:** `FaceCover.head(of:)` verdeckt die obersten 13,5 % der **sichtbaren** Höhe. Das stimmt nur, wenn der ganze Körper im Bild ist. Ob das Foto angeschnitten ist (`isCutOff`), fragt der Code nicht. Findet die Gesichts-Erkennung nichts, etwa weil im Spiegelbild das iPhone vor dem Gesicht ist, bei seitlichem Foto oder quer liegendem Bild, gilt der Rest als Kopf.
- **Nachgerechnet (nur über die Linie):** Bild bis zum Knie 80 % des Kopfes verdeckt, bis zum Oberschenkel 66 %, bis zur Hüfte **53 %**. Ganzer Körper 100 %.
- **Folge:** Zustimmung, Datenblatt und Datenschutzseite versprechen „Findet es ihn nicht, wird nichts gesendet“. Das halbe Gesicht geht hinaus. Auswerten lässt sich auch ein als schlecht gemeldetes Foto.
- **Häufigkeit:** selten bis mittel. Wird das Gesicht erkannt, ist es verdeckt. Schwer wegen der Zusage und der Art der Fotos.
- **Ebenso:** Eine zweite Person im Bild wird nur verdeckt, wenn ihr Gesicht erkannt wird. Ein fremdes Gesicht (Plakat, zweite Person) genügt außerdem als „Kopf gefunden“, wenn die eigene Linie fehlt.
- **Lösung:** Die Linie nur nutzen, wenn `isCutOff` falsch ist. Sonst muss ein Gesicht erkannt sein, das oben am größten Körper liegt; wenn nicht, nichts senden. Anteil auf 16 % erhöhen: Bei 13,5 % bleibt bei vollem Haar das Kinn frei.
- **Test:** Masken bis Knie, Oberschenkel und Hüfte ohne Gesicht ergeben `nil`; Gesicht ohne Linie abseits des Körpers ergibt `nil`.

**Übrige Wege geprüft, in Ordnung:** erstes Foto, Seite, Rücken, Mediathek, „Angaben ergänzen und neu einschätzen“ (nimmt die verdeckten Kopien), neues Foto. Verglichen wird nur auf dem iPhone. Eine nachträgliche Auswertung gespeicherter Fotos gibt es nicht. Die verdeckten Kopien liegen nur im Arbeitsspeicher, der Zwischenspeicher enthält nur Text. Das unverdeckte Foto liegt nur im geschützten Ordner und kommt nur mit dem Schalter in die Sicherung.

### N2, mittel: Knopf zum Eintragen von Gewicht und Taille trägt den falschen Text
- **Ablauf:** Der Textname `measure.open` gehörte zum Knopf „Gewicht oder Taille eintragen“ und wurde für den neuen Hinweis wiederverwendet. Der Knopf im Verlauf (`ProgressScreen.swift:97`) heißt jetzt in allen acht Sprachen „Noch unsicher. Erst das nächste passende Foto zeigt, ob sich etwas verändert hat.“
- **Häufigkeit:** immer, für jeden, der Zahlen sieht, auch ohne ein einziges Foto. Niemand findet das Eintragen mehr. **Damit geht praktisch eine Funktion verloren.**
- **Lösung:** eigener Name für den Hinweis, alter Text zurück. **Test:** Knopftext ist nicht der Hinweistext, in allen Sprachen.

### N3, mittel: Nach dem Wiederherstellen aus der Sicherung fehlt der Plan und damit der ganze Schutz
- **Ablauf:** Der Plan liegt jetzt in einem Ordner, der ab Werk nicht gesichert wird. Der Merker „Fragebogen fertig“ und die Antworten liegen weiter in den Einstellungen und werden gesichert. Auf dem neuen iPhone startet die App ohne Fragebogen und ohne Plan (`PlanStore.init`, `CoreRoot`). Vorher kam der Plan mit.
- **Folge:** Schwangerschaft, niedriges Gewicht, „Zahlen ausblenden“ und Geburtsjahr sind unbekannt: Zahlen, Vergleich und Auswertung erscheinen wieder, ohne Hinweis. Betroffen sind gerade die Menschen, die geschützt werden sollen.
- **Häufigkeit:** bei jedem Wechsel des iPhones über die Sicherung.
- **Lösung:** Fehlt der Plan und ist der Fragebogen fertig, den Plan aus den gespeicherten Antworten neu bilden, sonst den Fragebogen zeigen. Änderungen im Profil (schwanger, Zahlen ausblenden) in die Antworten zurückschreiben. **Test:** Einstellungen mit Antworten, leerer Ordner, Plan ist da und `isExpecting` stimmt.

### N4, mittel: Alte Fotos einlesen ergibt nie einen Vergleich mit dem ersten eigenen Foto
- **Ablauf:** Die App wirbt weiter: „Ein Foto ist da. Mit einem älteren kannst du sofort vergleichen.“ Ein einzeln eingelesenes Foto bekommt aber keine Frage nach der Kleidung, mehrere bekommen eine eigene Kennung, die nie die des vorhandenen Fotos ist. Nachgerechnet: immer „Andere Kleidung oder nicht bekannt“. Die Antwort lässt sich nirgends nachholen oder ändern; die Kamera bietet nur die drei neuesten Kleidungen an.
- **Folge:** Der echte Verlauf aus alten Fotos bleibt dauerhaft ohne Zahl und ohne Linien übereinander. Fotos nebeneinander gehen weiter. Dasselbe gilt, wer einmal falsch antwortet.
- **Lösung:** beim Einlesen dieselbe Frage wie in der Kamera („Ja, wie am …“), Kleidung in der Einzelansicht änderbar. Bis dahin den Satz ändern in „nebeneinander ansehen“. **Test:** ein Foto da, älteres eingelesen und „wie am …“ gewählt, Vergleich ohne `clothes`.

### Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| N5 | Seiten- und Rückenfoto aus der Mediathek werden nicht auf das Alter geprüft und können an die KI gehen (`CheckInCamera.load`, nur beim ersten Foto). Beim Einlesen lässt sich ein im Foto stehendes Datum ändern und so die Grenze umgehen. | Datum jedes Fotos prüfen; ein Datum aus dem Foto gilt für die Altersprüfung immer. |
| N6 | Ohne Gesicht erkennt die KI Minderjährige schlechter. „Im Zweifel ablehnen“ kann zugleich zierliche Erwachsene treffen. | Vor der Freigabe an Testbildern messen. |
| N7 | Schultern über 7 % Unterschied gelten als gedreht. Dann wandert das Startbild: Echte +12 % in einem Jahr erscheinen als „+7 %“, bei −10 % Schultern und −18 % Taille steht −7 und −13 %. Nicht verborgen, das Datum steht dabei, aber zu klein. | Zeigen drei Fotos nacheinander denselben Unterschied, ist es keine Drehung. |
| N8 | Körperfett bei ±2 Punkten Schwankung: 11,3 % Fehlmeldung (bestätigt), bei ±2,5 20 %. **Einstufung klein:** Die wahre Schwankung ist nicht gemessen, es steht immer die Spanne dabei. Über viele Fotos summiert es sich aber. | Wie bei den Schultern ein zweites Foto bestätigen lassen; Schwankung mit verdecktem Kopf messen, bei über ±1,8 Pflicht. |
| N9 | „Die Antwort bleibt auf deinem iPhone“ (Schwangerschaft): Sie liegt in den Einstellungen und damit in der iPhone-Sicherung, auch iCloud. Die Datenschutzseite sagt es, die Frage nicht. | Satz: „wird nie an uns oder die KI gesendet“. |
| N10 | Fragebogen noch einmal durchgehen: Die alte Antwort „nicht schwanger“ ist vorgewählt und überschreibt den Schalter aus dem Profil. | mit N3 gelöst (zurückschreiben). |
| N11 | Erinnerung bei überfälligem Foto: Wer die App täglich vor 9 Uhr öffnet, verschiebt sie jedes Mal auf morgen und bekommt sie nie (`CheckInReminder.date`). In der App steht der Termin. Bestand schon vorher. | nächstes 9 Uhr nehmen, also heute, wenn es noch nicht vorbei ist. Test mit 8 und 10 Uhr. |
| N12 | Wie grob gemessen wird, steht erst im Vergleich und Verlauf, nicht vor dem Kauf. Der Vergleich selbst ist gratis, und die Gratis-Auswertung zeigt vorher „Genauer geht es per Foto nicht“. Deshalb klein. | Ein Satz auf Plan oder Bezahlseite: „Kleine Veränderungen unter 4 bis 5 % nennt Formwerk nicht.“ |

## 3. Reihen über Zeit

| Reihe, Körper unverändert | letztes Foto falsch | irgendwann falsch |
|---|---|---|
| sorgfältig, 12 Wochen | 0 % | 0 % |
| sorgfältig, ein Jahr (27 Fotos) | 0 % | 2 % |
| locker, 12 Wochen | 0 % | 5 % |
| locker, ein Jahr | 5 % | **43 %** |

| Echte Veränderung | sorgfältig | locker |
|---|---|---|
| Taille 6 % in 12 Wochen | 48 % genannt | 18 % |
| Taille 10 % in 12 Wochen | 92 % | 48 % |
| Schultern 5 % in 12 Wochen | 50 % | 13 % |
| Schultern 10 % in einem Jahr | 92 % | 67 % |

Die Angaben des Bauers stimmen in der Größenordnung. Locker über ein Jahr ist ein Randwert: Jede einzelne Meldung verschwindet mit dem nächsten Foto, der letzte Stand ist zu 95 % richtig. Nichts zu tun, bis an echten Fotos gemessen ist. Muskeln: 10 / 20 % der Noten um eins daneben, dazu selten um zwei: 7 / 17 % mindestens eine falsche Entwicklung (vorher 64 / 87 %).

**Kann etwas den Verlauf dauerhaft verbergen?** Ja, bei eingelesenen Fotos und falscher Antwort zur Kleidung (N4). Die Schulter-Grenze verkleinert nur (N7). Ein Schutzhinweis blendet gewollt alles aus, bis eine neue Auswertung unauffällig ist.

## 4. Schutz, Beispiele, Tests

- Unter 18: Fragebogen, erstes Foto und Einlesen geprüft; Lücke N5. Essstörung: unverändert gut. Sinkendes Körperfett wird nirgends gelobt, kein Abzeichen dafür; unter der Schutzgrenze bleiben alle Zahlen weg. Kein Urteil über Aussehen in den neuen Texten und in der Anweisung an die KI.
- Beispiele: +4 % und −5 % werden von der App selbst gerechnet und sind durch Tests festgehalten; auf den Beispielfotos steht jetzt „gleich“, wie gemessen.
- Tests: keiner entfernt, keine Aussage abgeschwächt. Die Erwartungen aus F3 und F4 sind zu Recht umgedreht. `testFewFalseAlarmsWithoutAnyChange` streut nur die Breiten, nicht Drehung und Neigung; für einen Test reicht das.
- Kein Test löst eine KI-Anfrage aus, eine Zustimmung im `setUp` ist deshalb nicht nötig (ABLAUF Nr. 22).
- Alle geänderten Ansichten auf Typfehler gelesen: keiner gefunden, auch nicht das Muster aus Nr. 21. Der Rechenteil übersetzt unter Linux.
- 11 von 11 Proxy-Tests für Formwerk und Ergänzungen selbst laufen lassen, grün. Das neue Rezept muss vor der App veröffentlicht sein.

## 5. Offen

- **Läufe 52217581926 (Prüflauf) und 52217581882 (Fotos) auf dem Prüfzweig: Stand nicht abgewartet. Ob die App baut und die Tests grün sind, ist offen.**
- Gesichts-Erkennung und Kopf verdecken an echten Fotos (Spiegel, Seite, Rücken), Neigungs-Führung, Wiederherstellen aus der Sicherung, alle Ansichten (warten auf iPhone und Fotos).

# 28.12., Funktion nach Lauf 2

Stand 4c64e8e1f gegen 407fdd48a. Geprüft am Quelltext und mit eigenem Rechenprogramm (Swift unter Linux, Original-Code der App für Kopf-Regel, Linie, Reihen, Körperfett). Vision, die Ansichten und echte Fotos laufen hier nicht: Körperpunkte und ihre Sicherheit sind nachgestellt.

**Urteil: N1 (schwer) ist behoben, der Weg zur KI versagt immer in Richtung „nicht senden“. Noch nicht fertig: drei neue mittlere Mängel (R1 bis R3), sonst Kleines.** N1 bis N5 und N8 bis N12 bestanden, N7 nur zum Teil. N6 bleibt offen.

## 1. Frühere Mängel

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 | **bestanden** | siehe Abschnitt 2 |
| N2 | bestanden | `measure.open` ist wieder der Knopftext, der Hinweis heißt `measure.waiting`; in 8 Sprachen je 488 Texte, keiner doppelt eingetragen, `check_strings.py` ohne Fehler für Formwerk. Gleiche Texte unter zwei Namen („Rücken“, „Ja“, „Neues Foto“) passen an beiden Stellen. |
| N3, N10 | bestanden | Plan entsteht aus den gesicherten Antworten, Änderungen im Profil gehen dorthin zurück, fehlende Angabe heißt neu fragen und so lange nichts schätzen. |
| N4 | bestanden | Kleidungsfrage beim Einlesen, Tag und Kleidung in der Einzelansicht änderbar. |
| N5 | bestanden | Datum jeder Datei zählt. Rest (klein): Beim späteren Ändern des Tages wird nur der neue Tag geprüft. |
| N7 | **teilweise** | Echte +10 % in einem Jahr werden jetzt voll gezeigt (Mittel +9,6 %, vorher höchstens etwa +7 %). Dafür neuer Fehler R1. |
| N8 | bestanden | siehe Abschnitt 4 |
| N9 | bestanden | „wird nie an uns oder die KI gesendet“ stimmt; die Datenschutzseite nennt die Sicherung. |
| N11 | bestanden | nächster 9-Uhr-Termin, auch heute, je Termin einmal. |
| N12 | bestanden | Genauigkeit steht auf der Bezahlseite, normale und große Schrift. |

## 2. N1: Jeder Weg, auf dem ein Bild die App verlässt

| Weg | Ergebnis |
|---|---|
| Auswertung nach der Aufnahme oder aus der Mediathek | Nur die verdeckten Kopien gehen hinaus, erst nach „Das wird geschickt“ und Knopfdruck. Lehnt die Regel ein Foto ab, geht keines hinaus. |
| „Neu einschätzen“ | nimmt die verdeckten Kopien |
| Suche von Vision läuft nicht, keine Linie, kein Körper, Zahl der Kopien falsch | nichts wird gesendet |
| Gespeichertes Foto später auswerten | gibt es nicht |
| Tabelle ausführen | enthält keine Fotos |
| iPhone-Sicherung | nur wenn eingeschaltet, steht so da |
| **„Vergleich teilen“** | Mit Linien nur Linien. **Mit Fotos: zwei Fotos mit offenem Gesicht**, siehe R4. |

**Nachgestellte Haltungen** (je 4.000 Versuche, Punkte um 0,8 / 1,6 % der Körperhöhe verstreut):

| Haltung | gesendet | davon Kopf nicht ganz verdeckt |
|---|---|---|
| Front, auch lange Haare | 100 / 100 % | 0 % |
| Seite, Kopf normal | 99 / 88 % | 0 / 0,6 % |
| Seite, Kopf vorgeschoben (3,5 % / 5 % der Körperhöhe) | etwa 50 % / 9 bis 24 % | 0 bis 0,1 % |
| Rücken, beide Ohren sicher | 100 % | 0 % |
| Rücken, ein Ohr oder keines (lange Haare) | **0 %** | keiner |
| gebeugt, Kopf unter dem Hals | 0 % | keiner |
| halb gebeugt, Kinn auf der Brust | 94 bis 100 % | 0 % |
| Arme gestreckt über dem Kopf | 100 / 97 % | 0 % |
| Doppelbizeps | 91 / 59 % | 0 % |
| Hände hinter dem Kopf | 0 % | keiner |
| Spiegel, iPhone vor dem Gesicht, Hand erkannt oder nicht | 0 % | keiner |
| Spiegel, halb gedreht, ohne Gesicht, Hand nicht erkannt | 0 / 3 % | 0 % |
| zwei Personen (Körper, Gesicht oder nur Umriss gefunden) | 0 % | keiner |
| bodenlanges Kleid, Knöchel verdeckt | 0 % | keiner |
| weite Kleidung, eine Schulter unsicher | 100 % | 0 % |
| weite Kleidung, Hals unsicher | 0 % | keiner |

Zwei Schwachstellen, beide klein, weil die Vorschau das Bild vorher zeigt:
- **Seite, Hals zu hoch geschätzt:** Liegt der Halspunkt um 4 % der Körperhöhe zu hoch, wird die Fläche zu klein (von der Seite hält keine Schulterbreite dagegen). Dann blieb in 42 % der gesendeten Fälle ein Teil des Kopfes frei, meist Kinn oder Nacken, im schlechtesten Fall über ein Viertel (bei viel Streuung über die Hälfte). Lösung: Maß für den Kopf nie kleiner als 9 % der Körperhöhe; die ganze Körperhöhe ist an dieser Stelle immer bekannt. Test: Seite, Hals 4 % zu hoch.
- **Dutt, den die Linie nicht enthält:** in 3 bis 11 % ragt die Spitze heraus.

**Bleibt sichtbar:** Haare unterhalb des Kinns, Tätowierungen, Schmuck, Raum im Hintergrund, eine zweite Person, die keine der drei Suchen findet. Die Vorschau fragt nur allgemein „Ist noch etwas zu sehen, das nicht mit soll?“. Lösung: Beispiele nennen („zum Beispiel eine Tätowierung oder jemand im Hintergrund“).

## 3. Neue Mängel

### R1, mittel: Ist das älteste Foto schräg, meldet die App dauerhaft „Schultern breiter“
- **Ablauf:** Startfoto um 25 bis 35 Grad gedreht, danach alle Fotos gerade. Drei gerade Fotos nacheinander zeigen denselben Unterschied, also gilt er seit Lauf 2 als echt. Bestätigt wird aber nur, dass die neuen Fotos zueinander passen, nicht, dass das Startfoto gerade war. Es wird auch nirgends als schräg gemeldet.
- **Nachgerechnet,** Körper unverändert, 7 Fotos in 12 Wochen, je 100 Reihen:

| Startfoto gedreht | jetzt falsch, sorgfältig / locker | gezeigt | vor Lauf 2 |
|---|---|---|---|
| 25 Grad | 71 / 22 % | +7 % | 28 / 17 % |
| 30 Grad | 68 / 10 % | +11 % | 0 / 0 % |
| 35 Grad | 77 / 12 % | +15 % | 0 / 0 % |

- **Häufigkeit:** gelegentlich bei der Kamera, öfter bei eingelesenen alten Fotos: Dort steht man oft halb schräg. Dann bleibt die falsche Aussage bei jedem weiteren Foto stehen und lobt einen Zuwachs, den es nicht gibt.
- **Lösung:** Über 7 % nur gelten lassen, wenn der Unterschied nach und nach gewachsen ist. Zeigt ihn schon das erste passende Foto nach dem Startfoto, war das Startfoto schräg: wie bisher ein anderes Startfoto nehmen. Der echte Zuwachs über ein Jahr bleibt so erhalten.
- **Test:** Startfoto 30 Grad gedreht, sechs gerade Fotos, Körper gleich: höchstens 5 % melden etwas. Dazu weiter +12 % in einem Jahr: mindestens +9 % gezeigt.

### R2, mittel: Gute Rückenfotos werden abgelehnt, der Rat hilft nicht weiter (ABLAUF Nr. 27)
- **Ablauf:** Für Rücken und Gesäß verlangt die App ein Foto von hinten. Die Kopf-Regel braucht dort beide Ohren sicher. Bei langen offenen Haaren sind sie verdeckt. Die App sagt dann „Mehr Licht und ein ruhiger Hintergrund helfen“. Das stimmt nicht, das nächste Foto scheitert genauso.
- **Häufigkeit:** voraussichtlich bei vielen mit langen Haaren, die das Rückenfoto machen. Wie sicher Vision verdeckte Ohren angibt, ist nur am iPhone zu messen. Vorn und Seite sind kaum betroffen.
- **Ebenso, seltener:** vorgeschobener Kopf von der Seite und Kopf schräg: „Das Bild liegt quer, oder du stehst nicht aufrecht“ (das Bild ist aber hochkant). Bodenlanges Kleid: „Stell das iPhone weiter weg“, obwohl alles im Bild ist. Doppelbizeps und iPhone in Kinnhöhe: Der Rat „Arme unten“ passt.
- **Was der Nutzer noch bekommt:** „Neues Foto“ nimmt nur das abgelehnte Foto (und spätere) weg, die Auswertung geht danach mit den übrigen. „Ohne KI speichern“ geht auch. Beides ist gut, dass man das Foto weglassen darf, steht aber nirgends.
- **Lösung:** (1) Bei Seite und Rücken im Hinweis einen Knopf „Ohne dieses Foto auswerten“. (2) Rücken ohne Ohren zulassen, wenn der ganze Körper im Bild ist, Hals und beide Schultern sicher sind und die linke Schulter links steht: dann alles oberhalb des Halses verdecken. Das ist sicherer als eine Fläche aus Ohren. (3) Eigener Rat je Foto: hinten „Haare zusammenbinden“, Seite „Schau geradeaus“, Kleid „Knöchel frei“.
- **Test:** Rücken ohne Ohrpunkte ergibt eine Fläche vom Scheitel bis zum Hals; ohne sicheren Hals weiter Ablehnung.

### R3, mittel: Bezahlseite verkauft Auswertungen an Menschen, die keine bekommen (ABLAUF Nr. 30)
- **Ablauf:** Bei Schwangerschaft und niedrigem Gewicht wertet die App nichts aus. Auf der Seite mit dem Plan ist der Preis deshalb zu Recht weg. Unter „Ich“ steht die Premium-Zeile trotzdem (`ProfileScreen.swift`, `premium`), ebenso in den weiteren Einstellungen (`CoreSettingsView`). Beide öffnen die Bezahlseite mit „Nach jedem Foto wissen, was dran ist“ und „Jedes Foto auswerten, ohne Limit“. Ein Hinweis fehlt, der Kauf geht durch. `FormPaywall` nutzt den Schutz nur für das Beispielbild.
- **Folge:** Geld für etwas, das gesperrt ist, gerade bei den geschützten Menschen. Ob es vor Lauf 2 schon so war: ja, bisher nicht gemeldet. Seit Lauf 2 gilt es auch ohne Plan nach einer Wiederherstellung.
- **Häufigkeit:** jede betroffene Person sieht die Zeile; gekauft wird sicher selten.
- **Lösung:** Bei `care.pauses` in `FormPaywall` statt Preisen den Satz „Zurzeit wertet Formwerk bei dir nichts aus. Ein Abo brauchst du deshalb nicht.“ und nur „Käufe wiederherstellen“; die Zeile unter „Ich“ ausblenden. Wer schon zahlt, sieht dort die Kündigung.
- **Test:** Plan mit „schwanger“, „niedriges Gewicht“ und ohne Plan: kein Kaufknopf. Dazu ein Foto dieser Seite.

### Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| R4 | „Vergleich teilen“ gibt in der Foto-Ansicht zwei Fotos in Unterwäsche oder Sportkleidung mit offenem Gesicht weiter, ohne Hinweis. Man löst es selbst aus und sieht die Vorschau, die Datenschutzseite nennt es. Klein, aber wer sich an den verdeckten Kopf gewöhnt hat, rechnet nicht damit. | Vor dem Teilen „Gesicht verdecken“ anbieten, vorab eingeschaltet. |
| R5 | Rest von N1: Hals zu hoch, Dutt, Beispiele in der Vorschau (Abschnitt 2). | siehe dort |

## 4. Körperfett und Reihen, selbst gerechnet

| Schwankung der Schätzung | falsch, letztes Foto | irgendwann falsch: 3 / 7 / 27 Fotos | −6 Punkte erkannt | −8 Punkte erkannt |
|---|---|---|---|---|
| ±1,8 | 1,8 % | 1,8 / 5,9 / 16 % | 58 % | 86 % |
| ±2 | 3,0 % | 3,0 / 9,1 / 23 % | 56 % | 82 % |
| ±2,5 | 6,7 % | 6,7 / 19 / 44 % | 51 % | 74 % |

- „Erkannt“ gilt, wenn das Foto davor den Unterschied schon voll zeigt. Bei langsamer Abnahme über 12 Wochen sind es bei ±2 nur 47 % (−6) und 73 % (−8), bei nur drei Fotos 27 und 42 %. −3 und −4 Punkte: 13 und 22 %.
- Vor Lauf 2 waren es 11 % (±2) und 20 % (±2,5) falsche Meldungen beim letzten Foto. Die Bestätigung wirkt. Meine Werte liegen etwas über denen des Bauers (1,0 / 1,8 / 4,7 %), Größenordnung gleich.
- **Ehrlich?** Ja. Was nur ein Foto zeigt, heißt „noch unsicher“ (6 bis 14 % ohne echte Änderung), die Spanne steht dabei, die Bezahlseite nennt „grobe Schätzung“. Eine Schwäche: Verpasste echte Änderungen heißen „etwa gleich“. Die Spanne macht das erträglich.

| Körper unverändert (100 Reihen) | letztes Foto falsch | irgendwann falsch | in Lauf 1 |
|---|---|---|---|
| sorgfältig, 7 / 27 Fotos | 0 / 0 % | 0 / 4 % | 0 / 2 % |
| locker, 7 / 27 Fotos | 2 / 3 % | 8 / 36 % | 5 / 43 % |

Taille −10 % in 12 Wochen: 88 % sorgfältig, 43 % locker (Lauf 1: 92 / 48 %), im Rahmen des Zufalls gleich.

## 5. Tests

- `CareTests`: Eine Erwartung umgedreht (ohne Plan jetzt pausiert). Berechtigt und strenger.
- `PrivacyTests`: `testHeadIsCoveredFromTheLineAlone` ersetzt durch `testLineAloneIsNotEnough`. Berechtigt, der alte Test hielt den Fehler N1 fest. `testFaceIsCoveredWithMargin` prüft den Bildrand nicht mehr mit einem Gesicht am Rand, das ist etwas schwächer. `testNothingIsSentWithoutAHead` gleich streng. Kein anderer Test entfernt.
- `testRealBodyFatChangeIsFound`: Schwelle 70 % erst nach dem Ergebnis (76,8 %) gesetzt, offen genannt. In Ordnung.
- `HeadRuleTests` decken alle Haltungen des Auftrags ab, aber ohne Streuung; deshalb blieb „Hals zu hoch“ unentdeckt. `testBigChangeCountsOnceThreePhotosShowIt` prüft kein schräges Startfoto (R1).
- Neue und geänderte Ansichten auf Typfehler gelesen: keiner gefunden. Suche nach `a < b, c > (…)`: kein Treffer. Der Rechenteil übersetzt unter Linux.
- 11 von 11 Proxy-Tests (Körperanalyse, Ergänzungen) selbst laufen lassen, grün.

## 6. Verlorene Funktionen

- Auswertung von Fotos bis Knie, Hüfte oder Brust: gewollt, mit passendem Rat.
- Rückenfoto bei langen offenen Haaren: voraussichtlich verloren (R2).
- Sonst nichts.

## 7. Offen

- **Läufe 52221363522 (Prüflauf) und 52221363086 (Fotos): Stand nicht abgewartet. Ob die App baut und die Tests grün sind, ist hier nicht belegt.**
- Nur am iPhone mit echten Fotos: wie sicher Vision Ohren von hinten, Hals bei weiter Kleidung und Knöchel findet, also die wahre Zahl der Ablehnungen; ob die Linie Haare einschließt; ein halbes Gesicht im Spiegel; zweite Person im Hintergrund.
- N6: Erkennen Minderjähriger ohne Gesicht, Messung an Testbildern vor der Freigabe. Ebenso die wahre Schwankung beim Körperfett.
- Das Rezept der Körperanalyse und die Datenschutzseite müssen vor der App veröffentlicht sein.

# 28.12., Funktion nach Lauf 3

Stand 45ae70790 gegen 4c64e8e1f. Quelltext aller Änderungen gelesen, Rechenteil (Linie, Reihen, Kopf-Regel) mit dem Original-Code unter Linux selbst nachgerechnet. Vision, Ansichten und echte Fotos laufen hier nicht.

**Urteil: Am Quelltext bestanden.** R1 bis R5 sind behoben, kein schwerer oder mittlerer Mangel offen. Drei kleine Reste (S1 bis S3). Ob die App baut und die Tests grün sind, zeigen erst die Läufe (Abschnitt 6).

## 1. R1: Schräges Startfoto

Selbst gerechnet, Körper unverändert, 7 Fotos in 12 Wochen, je 210 Reihen mit neuen Zufallszahlen. Nur Meldungen über die Schultern.

| Startfoto | letztes Foto falsch, sorgfältig / locker | irgendwann falsch | Lauf 2, letztes Foto |
|---|---|---|---|
| gerade | 0 / 0 % | 0 / 0,5 % | |
| 15 Grad | 1 / 1 % | 10 / 3 % | |
| 20 Grad | 6 / 7 % | **60 / 26 %** | 57 / 14 % |
| 25 Grad | 2 / 3 % | **31 / 21 %** | 71 / 22 % |
| 30 Grad | 0 / 1 % | 2 / 4 % | 68 / 10 % |
| 25 Grad, altes Foto ohne gemessene Neigung | 0,5 / 6 % | 15 / 16 % | |

Die dauerhafte falsche Aussage ist weg, die Zahlen des Bauers stimmen in der Größenordnung.

**Die offene Schwäche ist hinnehmbar, Einstufung klein (S1):**
- Die falsche Meldung steht im Mittel nur bei **einem** Foto (1,1) und nennt +5 bis +6 %, nicht mehr +11 oder +15 %. Beim letzten Foto sind 93 bis 98 % der Reihen richtig.
- Sie braucht ein Startfoto in einem engen Bereich um 20 bis 25 Grad.
- Trotzdem fällt sie auf die ersten Wochen, wenn man am neugierigsten ist.

**Kleinster sinnvoller Schritt:** Eine Schulter-Zahl erst nennen, wenn mindestens **drei** passende Fotos nach dem Startfoto da sind, vorher „noch unsicher“. Genau dann kann die neue Sprung-Prüfung greifen. Das ist eine Bedingung in `PhotoSeries.comparison`. Mit dieser Änderung in meiner Kopie gerechnet:

| | jetzt | mit dem Schritt |
|---|---|---|
| Start 20 Grad, irgendwann falsch | 60 / 26 % | **13 / 7 %** |
| Start 25 Grad, irgendwann falsch | 31 / 21 % | **2 / 4 %** |
| echte +5 % in 12 Wochen, am Ende genannt | 42 / 14 % | 41 / 10 % |
| echte +8 % in 24 Wochen | 97 / 51 % | 97 / 51 % |
| echte +12 % in einem Jahr | 98 / 47 % | 97 / 44 % |

Er kostet also fast nichts, echte Zunahmen kommen höchstens ein Foto später. Test: Startfoto 20 Grad, zwei gerade Fotos danach: keine Zahl. Bestehende Tests mit nur zwei Fotos nach dem Start müssen dafür angepasst werden. Kein Grund, die Freigabe aufzuhalten; beim nächsten Lauf mitnehmen.

## 2. R2: Kann ein erkennbares Gesicht hinausgelangen?

**Kein Weg gefunden.** Gelesen und nachgerechnet (je 4.000 Versuche, Punkte um 0,8 / 1,6 % der Körperhöhe verstreut):

| Weg | Ergebnis |
|---|---|
| „Ohne dieses Foto auswerten“ | verdeckt alle übrigen Fotos neu, samt zweiter Gesichtssuche und Vorschau. Gesendet werden nur diese Kopien. Fehlt vorn, geht nichts. Das weggelassene Foto bleibt nur auf dem iPhone. |
| danach zurück, neu auswerten, „neu einschätzen“ | nimmt wieder alle Fotos und prüft neu; „neu einschätzen“ nutzt die verdeckten Kopien |
| Rückenfoto ohne Ohren | 100 % gesendet, Kopf in 0 % offen, auch Kopf gesenkt oder Hals 6 % zu hoch geschätzt |
| Foto von vorn auf dem Platz für den Rücken | Gesicht erkannt: normale Regel, 0 % offen. Gesicht nicht erkannt: abgelehnt. Vertauscht Vision dabei links und rechts, wird trotzdem alles über dem Hals verdeckt, 0 % offen. |
| Seitenfoto auf dem Platz für den Rücken | 0 % offen oder abgelehnt |
| Rückenfoto auf dem Platz für die Seite | abgelehnt, „Ohne dieses Foto“ hilft |
| zwei Personen, iPhone vor dem Gesicht, Hände am Kopf | nie gesendet, wie bisher |
| geteiltes Bild | vorab verdeckt mit derselben Regel. Nicht sicher: kein Bild. Beim Wechsel von Foto, Ansicht oder Schalter wird das alte Bild zuerst gelöscht. Offenes Gesicht nur, wenn man den Schalter selbst ausschaltet; das steht dann da. |

**Grenzen:** Eine zweite Person im Hintergrund, die keine der Suchen findet, bleibt sichtbar. Die Vorschau nennt das jetzt. Beim Teilen gibt es keine große Vorschau.

**Ablehnungen jetzt:** Rücken mit langen Haaren 0 % (vorher 100 %), vorn 0 %, Seite 1 bis 12 %, vorgeschobener Kopf etwa 50 bis 90 %, langes Kleid ohne Knöchel und unsicherer Hals immer. Jeder Rat passt jetzt zum Foto, und bei Seite und Rücken geht es mit einem Tipp weiter.

## 3. R3 bis R5

| Nr. | Ergebnis | Beleg |
|---|---|---|
| R3 | **behoben** | Bezahlseite, Zeile unter „Ich“, Preis auf der Plan-Seite und `buy` fragen alle `Care.allowsAssessment`: schwanger, niedriges Gewicht, ohne Angaben. Statt Preisen steht der Grund, was gratis bleibt und „Käufe wiederherstellen“. Laufendes Abo bleibt sichtbar. Der Knopf in den weiteren Einstellungen kommt aus dem Kern und führt auf diese Seite: hinnehmbar. |
| R4 | **behoben** | siehe Abschnitt 2 |
| R5 | **behoben** | Hals 4 % zu hoch von der Seite: auf 0,1 % gerundet 0 % offen, bei beiden Streuungen (vorher 42 %), schlechtester Einzelfall 96 % verdeckt. Dutt ohne Linie: 0 % (vorher 3 bis 11 %). Vorschau nennt Tätowierung und Hintergrund. |

## 4. Tests

- **`testBigChangeCountsOnce…` (R1): berechtigt.** Der alte Test verlangte, dass +12 % sofort nach dem Startfoto gilt; das war der Fehler R1. Neu wird ein Anstieg über mehrere Fotos verlangt. Alle Fälle „keine Veränderung“ sind geblieben, einer ist dazugekommen.
- `testCrookedFirstPhotoNeverShowsGrowth` prüft erst ab dem dritten Foto danach. Der Name verspricht mehr: Die Schwäche S1 liegt genau davor. Mit dem Schritt aus Abschnitt 1 ab dem ersten Foto prüfen.
- Der Streuungstest wurde von 1,5 auf 1,2 % gesenkt, offen genannt. Bei lockeren Aufnahmen steht +12 % in einem Jahr am Ende nur in 47 % der Reihen da (Bauer: 81 %; ich rechne mit 13 Fotos im Jahr, sein Verlauf kann dichter sein). Das ist Vorsicht, kein falscher Satz.
- `testFaceIsCoveredWithMargin` prüft wieder ein Gesicht am Bildrand. `testNothingIsSentWithoutAHead` prüft alle drei Plätze. Kein Test entfernt.
- **Sperr-Test nach fb3600268: gleich streng.** Unverändert geprüft: ohne Nachweis nicht einschaltbar und nicht zu öffnen, von selbst nur eine Frage, nach Neustart gesperrt. Neu: ohne iPhone-Code bleibt es zu, ohne das System zu fragen. In der App selbst ist die Sperre eher strenger. Ausschalten verlangt im Quelltext weiter den Nachweis, das prüft der Test wie bisher nicht eigens.

## 5. Neue Fehler, Verlorenes, Typfehler

| Nr. | Klein | Lösung |
|---|---|---|
| S1 | falsche Schulter-Zahl zwischendurch bei Startfoto um 20 bis 25 Grad | Abschnitt 1 |
| S2 | „Vergleich teilen“ bei alten, angeschnittenen Fotos: Kopf nicht sicher, also kein Bild. Der Hinweis nennt beide Auswege (Linie teilen oder Schalter aus). Gewollt. | keine |
| S3 | Beim Teilen läuft das Verdecken bei jedem Wechsel neu; der Knopf ist so lange grau, ohne Erklärung. | „Bild wird vorbereitet“ zeigen |

- **Verlorene Funktionen:** keine. Das Rückenfoto bei langen Haaren ist zurück.
- **Nutzen:** gestiegen: weniger Sackgassen, Teilen ohne Gesicht, die KI erfährt, welche Fotos wirklich da sind.
- **Texte:** 499 je Sprache, in allen 8 dieselben Schlüssel, `check_strings.py` in Ordnung.
- **Typfehler:** Ansichten und `FaceCover` gelesen, keiner gefunden. Muster `a < b, c > (…)`: kein Treffer. `@MainActor`: `LockCheck` trägt die Angabe an beiden Fragen, die Tests dazu laufen in einer `@MainActor`-Klasse, gebaut wird im Swift-5-Modus: in Ordnung. Rechenteil übersetzt.

## 6. Offen

- **Läufe 52268611554 (Prüflauf) und 52268632686 (Fotos), nur angesehen:** „Übersetzungen und Proxy“ grün, die App wird in beiden gerade gebaut. **Bau, App-Tests und Fotos sind noch nicht belegt**, auch nicht der Sperr-Test auf dem Mac.
- Am iPhone mit echten Fotos: wie sicher Vision Hals und Schultern von hinten findet, ob es links und rechts verwechselt, wie viele Fotos wirklich abgelehnt werden.
- N6 (Minderjährige ohne Gesicht erkennen) weiter ungelöst, Messung an Testbildern vor der Freigabe.
- Rezept der Körperanalyse, `privacy.html` und `support.html` vor der App veröffentlichen.
