# Rotstift (Margino), Lauf 2, 28.12.2026

## Nachtrag 4: U1 bis U5 und weggelassene Aufgaben (gilt vor allem, was weiter unten steht)

**Stand:** App-Zweig `claude/hausaufgaben-leitbild` `c8b94deeddaf1e56d97d7e80b916d33862a6055b`. Prüfzweig `claude/pruef-rotstift5` `1fd04f5ea9c90676742ffaff7a1d2d7cefb727c7`. **Prüflauf 52267847731** (mit Kern-Tests), beim Schreiben ohne Ergebnis. Abgebrochen: 52264791785 (App-Bau und Kern-Tests hatten nicht begonnen). Der Fotolauf 52264796404 wartet weiter und zeigt den Stand davor; neu sind nur einzelne Textzeilen.

**Noch kein Nachweis, dass dieser Stand baut und die Tests grün sind.** Geprüft: Texte in 8 Sprachen, Schreibprüfung. Unter Linux mit teils nachgebauter Umgebung: Rechentests 5984 Prüfungen, verdeckte Aufgaben 69, `SchwaerzungTests`, jeweils 0 Fehler. Nicht gelaufen: der Test mit echtem Bild, der Hinweis-Test in 8 Sprachen und die Oberfläche.

| Nr. | Stand |
|---|---|
| U1 | `@MainActor` steht jetzt vor der ganzen Klasse. Den Fehler unter Linux nachgestellt: ohne die Zeile meldet der Übersetzer ihn, mit ihr nicht. `NachpruefungTests` und `Nachpruefung2Tests` waren schon ausgezeichnet, `SchwaerzungTests` braucht es nicht |
| U2 | „kl“ allein gestrichen, „Kl.“ bleibt. Dafür „kl 1“ bis „kl 9“, damit „Kl 5b“ weiter überdeckt wird, ohne „Klebe“ zu treffen. Die fünf Zeilen stehen im Test und bleiben frei. Meine zwei Listen sind Zeile für Zeile unverändert (66 von 70, 55 von 59). **Die 87 von 113 konnte ich nicht nachmessen**, die Liste des Prüfers liegt mir nicht vor |
| U3 | Hingenommen. Vier Zeilen dieser Art als bekannte Lücke im Test, damit jetzt 24 erwartete Fehlschläge statt 20 |
| U4 | „Verdeckt“ statt „Nicht bearbeitet“, vor und nach der Entscheidung, in der App und im PDF, 8 Sprachen |
| U5 | Kommentar berichtigt, Verweis auf Nachtrag 3 |

**Zwei kleine Punkte aus dem Nachtrag des Prüfers, mit erledigt**
- „≈“ lässt nur noch 5 % Abstand zu; „22 : 7 ≈ 3,41“ und „398 + 203 ≈ 660“ werden gefragt.
- Eine falsche oder leere Aufgabe wird auch gefragt, wenn der Balken dicht über ihrer Stelle und unter der Aufgabe davor liegt (Frage verdeckt). Die erste Aufgabe unter dem Kopf ist ausgenommen, sonst käme die Rückfrage dort ständig. Bei ihr bleibt der Fall also unbemerkt.

### Aufgabe, die die KI ganz weglässt
Eine Lücke in den Nummern allein taugt nicht: „S. 12 Nr. 3, 5, 7“ ist bei Hausaufgaben üblich, der Hinweis käme dort immer falsch. Umgesetzt ist er deshalb nur, wenn **zusätzlich ein schwarzer Balken zwischen beiden Nachbarn** auf derselben Seite liegt: „Zwischen Aufgabe 1 und 3 liegt vielleicht ein schwarzer Balken. Steht darunter eine Aufgabe, wurde sie nicht erkannt.“ Er steht bei der Note, in der Mappe, in der Kinderansicht und im PDF. Punkte, Note und Urteile ändern sich nicht.
- **Nicht gemeldet:** Lücken ohne Balken, die erste oder letzte Aufgabe, Lücken über einen Seitenwechsel, zwei Spalten, freie Texte und Nummern wie „1b“ auf „3a“.
- **Möglicher unnötiger Hinweis:** ein geschwärztes Datum zwischen „Nr. 3“ und „Nr. 5“ mitten auf der Seite. Der Satz bleibt dann richtig, weil er nichts behauptet.

**Zahlen:** Liste mit 277 Aufgaben unverändert: unnötig offen 0, falsche Haken bemerkt 270, falsche Lösung mit Kreuz bemerkt 252. 80 Brüche unverändert ohne Fehler.

**Offen:** Das Rezept mit `mark` und `covered` muss vor dem Hochladen der App veröffentlicht sein. Neue Texte hat kein Muttersprachler gelesen. Wie die KI sich an echten Blättern mit Balken verhält, ist nicht geprüft. Sätze mit Feldwort und Lösungen unter leeren Feldern bleiben Sache des Kerns.

## Nachtrag 3: verdeckte Aufgaben (S1) und T1 bis T7 (gilt vor allem, was weiter unten steht)

**Stand:** App-Zweig `claude/hausaufgaben-leitbild` `b7d0abf670c91a7ac16d6034483ec44544b13fba`. Prüfzweig `claude/pruef-rotstift4` `04f7c944bd10507a1cce989e1b26896e53e4be3e`. **Prüflauf 52264791785** (mit Kern-Tests) und **voller Fotosatz 52264796404**, beim Schreiben ohne Ergebnis. Abgebrochen: 52260704469 (App-Bau hatte nicht begonnen) und der alte Fotolauf 52196008042.

**Noch kein Nachweis, dass dieser Stand baut und die Tests grün sind.** Geprüft: Texte in 8 Sprachen OK, Schreibprüfung der App ohne Fehler. Unter Linux mit teils nachgebauter Umgebung: Rechentests 5982 Prüfungen, verdeckte Aufgaben 35 Prüfungen, `SchwaerzungTests`, jeweils 0 Fehler. Nicht gelaufen: der Test mit echtem Bild (`testResultAsksForTaskUnderBar`) und alles an der Oberfläche. Die 8 Proxy-Tests zum Rezept sind grün; 8 andere Proxy-Dateien ließen sich hier nicht starten (in der stichprobenweise geprüften fehlte das Paket `openai`). Im Prüflauf sind alle Übersetzungen und Proxy-Tests grün.

### S1
| Teil | Änderung | Test |
|---|---|---|
| (a) Rezept | Erklärt der KI, dass die App die Balken gezeichnet hat. Neues Feld `covered`. Der Nachschritt im Proxy macht daraus immer „check“, nie „falsch“ oder „nicht bearbeitet“. Ein Balken nur über Name oder Klasse im Kopf ist keine Aufgabe | 2 neue in `correction.test.ts` |
| (b) Hinweis | „Liegt ein Balken über einer Aufgabe, tippe ihn weg, sonst kann sie nicht bewertet werden.“ | `testHintTellsToRemoveBarsOverTasks` |
| (c) am Gerät | Umgesetzt, aber nur als zusätzliches Netz, siehe unten | `VerdeckteAufgabenTests` |

**Wie weit (c) trägt.** Der Kern gibt der App die Lage der Balken nicht; sie sucht sie deshalb selbst als gleichmäßig schwarze Rechtecke auf dem gesendeten Foto. Die Stelle einer Aufgabe kommt von der KI und ist an echten Blättern nicht nachgemessen. Eine ganz verdeckte Antwort hat gar keine Stelle. Die App stellt eine Aufgabe offen, wenn
1. ihre Stelle unter einem Balken liegt, oder
2. nichts gelesen wurde, keine Stelle da ist und zwischen den Nachbaraufgaben ein Balken liegt.

Beides führt nur zu einer Rückfrage („Hier liegt vielleicht ein schwarzer Balken. Schau bitte aufs Blatt …“), nie zu einem Urteil.
- **Nicht bemerkt:** Nur der Aufgabentext ist verdeckt und die Antwort steht darunter; oder die KI lässt die Aufgabe ganz weg. Dort helfen nur (a) und (b).
- **Unnötige Rückfrage:** Ist die erste Aufgabe wirklich leer und der Kopf geschwärzt, fragt die App nach.
- **Wie die KI sich an echten Blättern verhält, ist nicht geprüft.** Der vom Prüfer gewünschte Rezepttest mit einem Blatt, auf dem „My name is Ben.“ verdeckt ist, fehlt: Er braucht den echten KI-Dienst und kostet.

### T1 bis T7
| Nr. | Stand |
|---|---|
| T1 | „80 : 9 = 8,89“ und „80 : 9 ≈ 9“ bleiben zu; „24:5“ mit 4 und „8 R“ werden gefragt. „≈“ lasse ich nur bis zu einem Zehntel Abstand zu, nicht unbegrenzt |
| T2 | Vielfaches, Teiler, „Zahl größer als“, „Bitte miss“, „Miss nach“, Winkel (gemessen, 2°), Flächen in cm² |
| T3 | Telefon, E-Mail, „geb.“, Geburtstag, Unterschrift, „Kl 5b“, „Wohnhaft in“ ergänzt. „Schule“ allein mit Eintrag darunter bleibt offen, sonst wäre jeder Satz mit „Schule“ schwarz |
| T4, T6 | Betreffen den Kern, nicht geändert |
| T5 | „NMS“, „GS“, „BRG“, Montessorischule; „VS“ und „MS“ nur mit Doppelpunkt oder zwei Namen danach. „Schule am Park“ und „Pestalozzischule“ bleiben Handarbeit |
| T7 | Hinweis, Tipp, Startseite und Datenschutzseite nennen Schule und Anschrift, die Datenschutzseite auch Lehrkraft und Telefon (deutsch und englisch, Stand 28.12.). **Nicht veröffentlicht** |

**Zahlen unverändert:** 277 Aufgaben: unnötig offen 0, falscher Haken bemerkt 270, falsche Lösung mit Kreuz 252. Schwärzung auf beiden eigenen Listen wie in Nachtrag 2.

**Bekannte Lücken stehen jetzt im Test:** 16 Sätze mit „Klasse“, „Name“, „Datum“ und 4 Fälle unter leeren Feldern in `SchwaerzungTests`. Die Erwartung ist das richtige Verhalten („bleibt frei“), als erwarteter Fehlschlag gekennzeichnet. Behebt der Kern eine Lücke, meldet sich der Test.

**Vor dem Hochladen:** zuerst das Rezept mit `mark` **und** `covered` veröffentlichen. Ohne `covered` bleibt nur das Netz am Gerät. Das Rezept liegt nur auf App- und Prüfzweigen, nicht auf `claude/project-thread-hebc7k`.

**Offen:** Ergebnis beider Läufe; echte Blätter mit verdeckter Aufgabe; der längere Hinweis bei großer Schrift (auf dem Foto der Schwärzung ansehen); neue Texte in den Fremdsprachen nicht gegengelesen.

## Nachtrag 2: Schwärzung und R1 bis R5 (gilt vor allem, was weiter unten steht)

**Stand:** App-Zweig `claude/hausaufgaben-leitbild` `89394d0cf78ef3eb85d85e6df8580b16bda93b98`. Prüfzweig `claude/pruef-rotstift3` `60f358b0a399fc8dfee8b7f06f2628c5b882103b`. **Prüflauf 52260704469** (Übersetzungen, Proxy, Kern-Tests, App-Bau), beim Schreiben ohne Ergebnis. 52199022692 vor Beginn des App-Baus abgebrochen. Fotolauf 52196008042 nicht angefasst; er zeigt einen Stand vor Q1 bis Q6.

**Noch kein Nachweis, dass dieser Stand baut und die Tests grün sind.** Geprüft: Texte in 8 Sprachen OK, Schreibprüfung von App und Kern ohne Fehler, Rechentests unter Linux 5964 Prüfungen, 0 Fehler (teils nachgebaute Umgebung, ohne P3, Q6 und Oberfläche), `SchwaerzungTests` unter Linux ohne Fehler, 7 Proxy-Tests grün. `SchwaerzungTests` greift als erster App-Test mit `@testable` auf den Kern zu; ob das im App-Bau geht, zeigt erst der Lauf.

### Übernommen
Aus dem Zweig MedizinWissen, in dieser Reihenfolge und ohne Konflikte: `d582369ad13ba5bcc801a900550d66ed1fe3ef51`, `d378dc054b97208305579d6432d1c71992511007`, `3632b5fb7043345f35249ec0574ebcaeba210037`, `af0e80ddcc314683bfc368287fe1d8c645866132`, `4c94e5c379f1eddfe348e12a026d3170fb0158dd`; dazu `c9bbd5ca49a7079cba3223d93be3e58485fc5a8a` (war noch nicht drin). Alle ändern nur Kern oder Proxy. `Redaction.swift` und `ResultCache.swift` sind gleich wie dort. Die Rückfrage vor dem Entfernen eines Balkens ist im Kern abschaltbar und hier **aus** wie bisher.

### Schwärzung auf Schulheften
Mit dem Kern allein blieben Schule, Anschrift, Telefon und Lehrkraft offen, weil der App die Wörter fehlten. Ergänzt in `Recipe.swift`, in 8 Sprachen. „Schüler“, „student“, „élève“ usw. zählen nur noch als Feld („Schüler: Mia“), sonst wäre jede Sachaufgabe wie „Ein Schüler kauft 3 Hefte“ überdeckt.

Eigene, erfundene Beispiele. Liste 1 diente zum Einstellen; Liste 2 wurde danach geschrieben, nach ihr kam nur „Kl.“ dazu.

| | Liste 1 vorher | Liste 1 jetzt | Liste 2 |
|---|---|---|---|
| Persönliches überdeckt (Name, Klasse, Schule, Anschrift …) | 33 von 70 | **66 von 70** | **55 von 59** (54 vor „Kl.“) |
| Gewöhnliche Aufgaben und Lösungen frei | – | – | **40 von 40** |
| Sätze, die ein Feldwort enthalten, frei | 50 von 72* | 53 von 71* | 17 von 24 |
| Aufgaben auf ganzen Seiten unter einem Kopf frei | 18 von 20 | 18 von 20 | 94 von 104 |

*Liste 1 mischt gewöhnliche Aufgaben und Sätze mit Feldwort; die eine Zeile Unterschied ist ein alleinstehendes Feldwort, das nicht mehr mitzählt.

Geprüft sind Textzeilen mit Lage, **nicht** die Texterkennung auf echten Fotos und Handschrift. Der Kern liest nur mit deutscher und englischer Erkennung und sucht nur im oberen Drittel.

**Was nicht überdeckt wird** (App-seitig nicht lösbar): Zeilen ganz ohne Feldwort („Mia Muster, 4b“, „Am Bach 7, 5020 Salzburg“, „Pestalozzischule Probestadt“) und eine Hausadresse als eigene Zeile unter „Anschrift“, weil der Kern „Lindenweg 12“ für eine Aufgabennummer hält.

**Was zu Unrecht überdeckt wird:** Sätze mit „Klasse“, „Name“ oder „Datum“ („Die Klasse sammelt 120 Euro“, „My name is Tom“) und die erste Zeile direkt unter einem leeren Feld, wenn sie nur aus einer Zahl („92“) oder „Diktat Nr. 4“ besteht. Der Nutzer sieht den Balken in der Vorschau und kann ihn antippen. Ich habe das nicht enger gestellt, weil sonst „Klasse 4b“ oder „Name Mia“ ohne Doppelpunkt hinausginge.

**An den Kern gemeldet, nicht geändert:** (1) „Lindenweg 12“ unter „Anschrift“; (2) Feldwort mitten im Satz; (3) „Diktat Nr. 4“ unter leerem Feld.

**Preis der engeren Schüler-Wörter:** „Schüler Mia“ (nur Vorname, ohne Doppelpunkt), „Leerlingen daan en eva“ und „Alumnos ana y luis“ werden nicht mehr überdeckt. Die beiden letzten stehen im Kern-Test als Zeilen, die mit den alten Wörtern dieser App schwarz bleiben müssen.

### R1 bis R5 (`Nachpruefung2Tests`)

| Punkt | Änderung | Test |
|---|---|---|
| R1 | „50 : 6 = 8“ wird wieder gefragt, auch bei „Rechne mit Rest“. Hat die Lösung einen Rest und die Antwort nur eine Zahl, immer nachfragen; Ausnahme: „17 : 5 = 3,4“ ohne verlangten Rest. „50 : 6 ≈ 8“ bleibt zu | `testForgottenRemainderIsAsked` |
| R2 | Rundung zählt nur ohne genannte Genauigkeit; ohne eigene Rechnung nur Prozent oder Bruch gegen Kommazahl | `testToleranceNeedsAReason` |
| R3 | 2,5 % nur, wenn die Aufgabe mit messen, zeichnen oder schätzen beginnt; Kreise 1 %; sonst nichts | derselbe |
| R4 | Freies Beispiel nur „nenne“ mit gerader, ungerader Zahl, Primzahl oder „Beispiel“ | derselbe |
| R5 | „in Metern“, „in Minuten“, „in Euro“, „in Prozent“, „Wie viele Minuten“, „Vereinfache“, „unechter Bruch“, „Dezimalzahl: 1/2“. „2 m“ zu „200 cm“ ohne verlangte Einheit: Rückfrage | `testMoreRequiredForms` |
| Extras | „7²“, „2³“, „£5.20“, „$12“, „por“, „24:6“ ohne „=“ | `testMoreWaysToWriteASum` |

**Zahlen (277 Aufgaben):** falscher Haken bemerkt 270; gleicher Fehler in Antwort und Lösung **249** (zuletzt 240); falsche Lösung mit Kreuz 252; richtiges Urteil unnötig offen 0; 80 Bruchaufgaben alle bemerkt. Beispielblätter unverändert.

**Geänderte Erwartungen, weil R1 und R5 sie umkehren:** „10 : 3 = 3“ bleibt nicht mehr ohne Zweifel; „in Minuten“ gilt jetzt als verlangte Einheit. Sonst kein Test entfernt oder gelockert.

**Offen:** Ergebnis von 52260704469; Schwärzung am echten Heft; neue Texte (`form.improper`, `form.percent`) in den Fremdsprachen nicht gegengelesen.

## Nachtrag: Q1 bis Q6 (gilt vor allem, was weiter unten steht)

**Stand:** App-Zweig `claude/hausaufgaben-leitbild` `b048eff028d8029b7c593eab640aa8211eb1d86e`. Prüfzweig `claude/pruef-rotstift2` `e61b1086e9f031db0a6a1fd56132aeb13c7521ae`. **Neuer Prüflauf: 52199022692.** Beim Schreiben ohne Ergebnis. Der **vorige Lauf 52196750967** ist durch: Stand `a00be14d3` (ohne Q1 bis Q6) baut, 167 Tests, 0 Fehler, es gab nichts zu beheben. Fotolauf 52196008042 nicht angefasst, läuft noch; er zeigt den Stand vor Q1 bis Q6, also ohne die neuen Sätze.

**Noch kein Nachweis, dass dieser Stand baut und die Tests grün sind.** Geprüft: Texte in 8 Sprachen OK, Schreibprüfung aller Dateien ohne Fehler, Tests unter Linux mit teils nachgebauter Umgebung 5867 Prüfungen, 0 Fehler (ohne P3, Q6 und Oberfläche). Beispielblätter unverändert.

| Punkt | Änderung | Test (`Nachpruefung2Tests`) |
|---|---|---|
| Q1 | Neu `FormCheck.swift`: erkennt gekürzt, Dezimalzahl, gemischte Zahl, Bruch und Einheit in 8 Sprachen. Stimmt der Wert und fehlt nur die Form, bleibt das Urteil der KI, darunter „Der Wert stimmt, gefragt war gekürzt.“ (Ergebnis, Mappe, PDF, Kind). Ohne verlangte Form: Rückfrage „Beide Schreibweisen haben denselben Wert …“ | `testMissingFormKeepsTheVerdictAndSaysWhy`, `testSameValueInAnotherWritingAsksNeutrally` |
| Q2 | Zu bleiben: gerundet (0,67 zu 2/3, 67 % zu 66,7 %), Länge, Gewicht und Inhalt bis 2,5 % Abstand, „Nenne eine …“ | `testRoundedMeasuredAndExampleAnswersAreLeftAlone` |
| Q3 | „So gelesen, von Hand als falsch gewertet.“ | `testSameValueInAnotherWritingAsksNeutrally` |
| Q4 | „10 : 3 = 3“, Uhrzeit mit Punkt, über Mitternacht, Nummer „3:“ vor der Aufgabe | `testClockWithPointWholeRoundingAndNumbersAreLeftAlone` |
| Q5 | Unsichere Ziffer in einer Zahl wählbar, wenn sie nur einmal vorkommt | `testSingleDigitInsideANumberCanBeChosen` |
| Q6 | Unter dem Lösungsweg des Kindes: „Die App kann sich irren. Frag im Zweifel nach.“ | `testWayNamesThatTheAppCanBeWrong` prüft nur, dass der Satz in allen Sprachen da ist, nicht die Anzeige |

**Geänderte Zahlen (277 Aufgaben), Preis von Q2 und Q4:**
- Falscher Haken bemerkt: **270** statt 275. Neu unbemerkt sind 5 gröber gerundete Antworten: „5 : 6 = 0,8“, „10 : 6 = 1,7“, „2 : 3 = 0,7“, „1 : 3 = 0,3“, „11 : 12 = 0,9“. Die Erwartung in `testWrongTicksAreNoticed` ist deshalb um genau diese 5 Aufgaben **gelockert**.
- Macht die KI in Antwort und Lösung denselben Fehler: **240** statt 248 bemerkt. Die 8 sind auf Ganze gerundete Teilungen wie „50 : 6 = 8“. War dort ein Rest gefragt, merkt die App das nicht.
- Unverändert: richtiges Urteil unnötig offen 0, falsches Kreuz bemerkt 277, falsche Lösung mit Kreuz 251, die 80 Bruchaufgaben alle bemerkt.

**Entscheidungen und Grenzen:**
- Bei verlangter Form bleibt das Urteil der KI, wie es ist; die App macht aus „falsch“ nicht selbst „teilweise“.
- Der Satz aus Q6 steht bei jedem Lösungsweg, nicht nur bei nicht nachgerechneten Aufgaben.
- Sagt die KI „richtig“, obwohl die Form fehlt, merkt die App es nicht.
- „3: 7 · 8“ kann Nummer oder Teilung sein. Deshalb wird dort nur geprüft, wenn Antwort und Lösung sich widersprechen.
- Nicht gemacht (vom Prüfer als „leicht nachzurüsten“ genannt): „24:6“ ohne „=“, „£“ und „$“ vor der Zahl, „por“, „²“.
- Die 7 neuen Texte und der geänderte aus Q3 sind in den Fremdsprachen nicht gegengelesen.

Ab hier der Bericht zum Stand davor (`a00be14d3`).

**Stand:** App-Zweig `claude/hausaufgaben-leitbild` `a00be14d372f15f1d06b854711fa7af896c5b583`. Prüfzweig `claude/pruef-rotstift1` `1bd6ed013dc12d934311f98d4f35fb179adcaebe` (Unterschied zur App nur `ci.yml`, `screenshots.yml`, `aktive_apps.txt`).

**Läufe:** Prüflauf **52196750967** auf diesem Stand. Voller Fotosatz **52196008042** (27 Bilder, neu `25-text-kind`), auftragsgemäß nicht angefasst: Er läuft noch auf dem Stand davor (`84dd64922`), danach änderten sich nur Rechenprüfung und ein Hinweistext. Beide beim Schreiben ohne Ergebnis. Abgebrochen, jeweils vor Beginn des App-Baus: 52195976704, 52193451971, 52193450477 (der normale Abbruch griff nicht, deshalb erzwungen).

**Noch kein Nachweis, dass dieser Stand baut und die Tests grün sind.** Geprüft ist nur:
- Texte in 8 Sprachen: `check_strings.py` OK.
- Schreibprüfung (`-parse`) aller App- und Testdateien ohne Fehler.
- 15 der 16 neuen Tests unter Linux mit dem echten Rechen-, Lesart- und Satzcode: 5726 Prüfungen, 0 Fehler. Nachgebaut waren Satztrennung, Randzeichen und Punktetext. Der Test zu P3 und die Oberfläche liefen nicht.

## Zahlen (Liste des Prüfers, 277 Aufgaben)

| | vorher | jetzt |
|---|---|---|
| falscher Haken bemerkt | 160 | **275** |
| falscher Haken unbemerkt | 117 | **2** („12:30 − 1:30 = 11“, „x² = 49, x = 7“) |
| falsches Kreuz bemerkt | 277 | 277 |
| richtiges Urteil unnötig offen | 20 | **0** |
| richtiges Ergebnis rot oder ersetzt | Fehler P1 | 0 |

- Die 275 bestehen aus 243 selbst nachgerechneten, 6 mit einer Zahl nur aus der anderen Lesart und 26, bei denen nur Antwort und Lösung der KI verglichen werden. **Grenze:** Macht die KI in Antwort und Lösung denselben Fehler, werden 248 von 277 bemerkt.
- Ist die Lösung der KI falsch und das Kind bekommt dafür ein Kreuz, werden **251** von 277 bemerkt (vor der Ergänzung 232). Neu gerechnet: „3 m = 300 cm“, „3 m + 45 cm“, „250 ml · 4“, „20 % von 50“, „1/4 = 25 %“. **26 bleiben unbemerkt**, dort kann ein Fehlerzeichen an einer richtigen Antwort stehen:
  - Uhrzeiten (5), Flächen (1), „200 + 10 %“ und „80 − 25 %“ (2)
  - Einheit steht nur in der Lösung, nicht in der Aufgabe, z. B. „7 · 8 = 56 cm“ (6)
  - gröber gerundete Lösung, z. B. „0,7“ statt „0,67“ (5): gilt als richtig gerundet
  - Buchstaben, Hochzahl, Runden (5), „2.125 + 1“ mit zwei Lesarten je Land, „7 · 8 = 54“ mit Antwort in der Aufgabe (2)
- Dazu 80 neue Bruch- und gemischte Aufgaben, Werte unabhängig nachgerechnet: alle falschen Haken, Kreuze und Lösungen bemerkt, keine unnötig offen.

## Je Punkt

| Punkt | Änderung | Test (`Nachpruefung2Tests`) |
|---|---|---|
| P1 | Neuer Rechner `SumReader.swift`: genaue Brüche, „½“, „2 1/2“, Punkt vor Strich, Klammern, Rest. Bei „6 : 1/2“ gilt die übliche Lesart (12): einig bleibt unangetastet, offen bei Widerspruch oder wenn eine Zahl nur zur anderen Lesart passt (3). Eigene Werte kommen nie in Antwort oder Lösung. Widerspricht die Lösung der KI der Rechnung, steht statt „Richtig ist …“ ein Hinweis | `testNoRightResultIsMarkedWrongOrReplaced`, `testFractionsKeepAnswerAndSolution`, `testUsualReadingOfFractionsCounts`, `testContradictedSolutionIsNamedNotReplaced` |
| P2 | Lesarten auch als Teil von Satz, Gleichung oder Zahl mit Einheit; nur diese Stelle wird ersetzt. Nicht sicher einsetzbar oder zu beurteilen: offen, „Gewählt: …“, kein Haken | `testReadingInsideASentence…`, `testReadingThatCannotBePlaced…`, `testDecisionAgainstTheReadTextIsNoted` (auch die Zeilen des PDF) |
| P3 | Fehlersammlung bei Texten: gelbe Stelle, Art, sichere Regel, Verbesserung auf Tippen | `testCollectionShowsTextSolutionsOnlyOnTap` |
| P4 | Gelesene Antwort bleibt, mit Vermerk „auf dem Blatt stimmt es aber nicht“; „3,4“ bei „17 : 5“ bleibt | `testReadAnswerIsNeverLost` |
| P5 | „0,88“ gilt als richtig gerundet und bleibt zu. „600“ wird offen, nach „Ist richtig“ bleibt 600 | `testRoundedAndEstimatedAnswersStay` |
| P6 | Auch ohne „=“, mit Lücke, Kästchen, „a)“, „mal“, „1.200“, „5 + __ = 12“ | `testWrongTicksAreNoticed`, `testSumsWithoutPlainEqualsSignAreChecked` |
| Zusatz | Einfache Größen und Prozent (`QuantityReader.swift`) | `testSimpleUnitsAndPercentAreChecked` |
| P7 | Lösungssatz aus dem berichtigten Text | `testRepeatedMistakeIsFixedEverywhere…` |
| P8 | „¿“ und „¡“ | `testSpanishQuestionMarks…` |
| P9 | Teilpunkte der KI als dritte Wahl | `testPartialPointsAreAThirdChoice` |

Feste Liste: `Tests/RechenListe.swift` (277 + 80).

## Entscheidungen

1. „6 : 1/2“ nach Entscheidung des Hauptstrangs. Betroffen sind 12 Aufgaben der Prüferliste und 3 der 80; geprüft mit richtiger Zahl, in jeder Lesart falscher Zahl und der Zahl der anderen Lesart (3 statt 12). Letztere ist immer offen, auch wenn die KI sie als falsch wertet. Kein Eingabefeld für das Kind bei diesen Aufgaben. „8 : 4 / 2“ hat keine übliche Lesart und bleibt offen.
2. „Ist richtig“ ohne Lesart im Hinweis (gelesen 1, Lösung 7) ist die Entscheidung eines Menschen: Haken bleibt, darunter „So gelesen, von Hand als richtig bestätigt“.
3. Zwei Erwartungen aus Lauf 1 in `testBothReadingsAreOfferedWhenTheRightOneWasRead` geändert, weil der Auftrag sie umkehrt: Lösung bleibt 54 statt 56, Antwort bleibt 56 statt „?“. Sonst kein Test geändert oder entfernt.
4. Zahlenvergleich von Antwort und Lösung gilt in allen Fächern. Gibt es mehrere richtige Zahlen („Nenne eine gerade Zahl“), kann eine Aufgabe unnötig offen werden.
5. Fotoliste: 27 statt der dort notierten 26 Bilder. Eine feste Grenze habe ich in den Skripten nicht gefunden.

Kern, Proxy und gemeinsame Skripte unverändert. Datenblatt, Bezahlseite und Store-Texte brauchten keine Änderung.

## Offen

- Ergebnis beider Läufe. Auf Fotos ansehen: `25-text-kind`, `18-sammlung`. Neue Vermerke, „Gewählt: …“ und Teilpunkte sind auf keinem Foto zu sehen.
- Übersetzungen der 8 neuen Texte (einer davon jetzt geändert) hat noch niemand gegengelesen.
- Wie die KI Brüche wirklich schreibt, zeigen nur echte Blätter.
- **Vor dem Hochladen:** zuerst das KI-Rezept mit `mark` von diesem Zweig veröffentlichen; auf `870de4ef4` fehlt es (geprüft in Lauf 1), sonst bleiben die Blätter ohne Zeichen.
