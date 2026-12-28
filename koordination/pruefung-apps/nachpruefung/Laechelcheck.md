# Laechelcheck: Nachprüfung

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Stand `61696c659aac375ccb1078ac6ba80aebfbdab4a1` (`claude/laechelcheck-leitbild`), verglichen mit `0f3c657ca` (29.11., vor dem Umbau). Nur Funktion, keine Design-Noten. Quelltext, Texte, Datenblatt und KI-Anweisung gelesen. Farbstufen, Schwelle, Lichtmessung, Verlauf, Tagebuch und Termine unter Linux mit den echten Regeln der App gerechnet (Datenspeicher, Mitteilungen und das Einlesen des Bildes durch einfache Ersatzteile ersetzt). **Zu diesem Stand und diesem Zweig gibt es keinen Prüflauf bei GitHub** (alle Commits mit `[skip ci]`); die App ist also in diesem Stand nie nachweislich übersetzt worden. Ältere Funktionsaufgaben gibt es nicht (`koordination/pruefung-apps/Laechelcheck.md` fehlt).

**Urteil: nicht bestanden.** Kein schwerer, sieben mittlere Mängel (N1 bis N7). Zuerst N1: „verändert“ wird gemeldet, obwohl die eigenen Spannen sich überlappen.

## 1. Geprüfte Funktionen

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Stufe 1 bis 16 mit Spanne | bestanden | Models:75–82; Reihenfolge gleich mit `smile.ts`:7; Spanne enthält immer die Stufe |
| „Verändert“ nur über der Messunsicherheit | **nicht bestanden** | N1 |
| Nur bei vergleichbarem Licht | **nicht bestanden** | N2. Bestanden für Blitz und für Farbstich, den die KI selbst meldet: zählt nie mit |
| Verlauf, Löschen, Zeitzonen | bestanden mit K1 | 9.000 Zufallsreihen in 6 Zeitzonen, nach jedem Löschen neu gerechnet (rund 58.000 Prüfungen): Titel, Fototage, Bilanz und nächster Termin stimmen. Einzige Abweichung in Kairo am Tag der Uhrumstellung |
| Tagebuch und Putz-Serie | bestanden | StainLoad, BrushLog; zurücknehmen und löschen vorhanden |
| Keine Diagnose, keine Beschämung | bestanden | kein Feld für Karies, keine Note; Worte „Sehr hell“ bis „Dunkler“; `smile.ts`:47, 65, 69 |
| Warnzeichen zum Zahnarzt | bestanden mit K2, K3 | einzelner dunkler Zahn, abgebrochen, dunkler Fleck, geschwollenes Zahnfleisch in `smile.ts`:65; steht auch bei schlechtem Licht vor allem anderen (ShadeResultView:172). Schmerz, Schwellung, Blutung: fester Satz an jedem Ergebnis und unter „Ich“ |
| Aufhellung: richtig und vollständig | **nicht bestanden** | N5 |
| Alter ab 16 | bestanden | Recipe:57, Sperre im Fragebogen (nur nach Geburtsjahr, Selbstauskunft) |
| Gesicht: was wird gesendet | bestanden mit K4 | ganzes Foto, verkleinert, ohne Standort, erst nach Zustimmung; Sprache, Land, freiwillige Ergänzung, zufällige Kennung. Alles steht im Datenblatt. Fragebogen, Tagebuch und frühere Stufe gehen nicht mit |
| Was gespeichert wird | bestanden | Foto und Ergebnis nur auf dem iPhone; Mund und Lippen werden auf dem Gerät gesucht und nicht gespeichert; „Alles löschen“ entfernt Fotos, Tagebuch, Termine, Erinnerungen, Zustimmung, Ablage |
| Erinnerungen | **nicht bestanden** | N4. Putzen, „morgen am Fenster“ und Ende des Gratis-Tests bestanden |
| Bau ohne KI-Adresse | **nicht bestanden** | N3 |
| PrivacyInfo: C617.1 und Geräte-Kennung | **nicht bestanden** | N6 |
| Acht Sprachen | **nicht bestanden** | N7 |
| Foto ohne Zähne | bestanden | wird abgelehnt, kostet nichts (Models:72, RootView:136) |
| Bezahlseite | bestanden | Preise nur von Apple, erste Abbuchung mit Tag und Betrag, Beispiel beschriftet |
| Leere Versprechen | nicht bestanden | „Mehr, als Licht allein erklärt.“ (N1), „Dann erinnern wir wöchentlich“ und Zahnarzt-Termin (N4) |

**Verlorene Funktionen:** keine wesentliche gefunden. Einweisung, Vergleich, Regler, Teilen, Tabelle, Tagebuch, Aufhellung und Zahnarzt sind noch da. **Tests:** keiner entfernt oder abgeschwächt, 12 am 29.11., jetzt 31. Einer hält allerdings den Fehler aus N2 fest (`testWarmLightDowngradesGoodPhoto`). Nie gebaut wurde die „Ursachen-Spur“ aus SOLL.md (V4).

## 2. Mittlere Mängel, wichtigster zuerst

### N1: „2 Stufen heller. Mehr, als Licht allein erklärt.“, obwohl die Spannen sich überlappen
- **Ablauf:** Erstes Foto Stufe 9 (geschätzt 8 bis 10), neues Foto Stufe 7 (6 bis 8), beide gut vergleichbar. Die App meldet eine sichere Veränderung, dabei könnten beide Fotos Stufe 8 zeigen. Bei mittlerem Licht noch deutlicher: 5 bis 13 gegen 2 bis 10 ergibt „3 Stufen heller“.
- **Ursache:** `ShadeTrend.between` (Models:188–198) vergleicht nur die Mitte mit festen 2 oder 3 Stufen und liest die Spanne nie. Die KI-Anweisung gibt bei schlechterem Licht selbst 3 bis 4 Stufen je Seite vor (`smile.ts`:60). APP.md nennt die Schwelle eine eigene Festlegung; gemessen wurde die Schwankung nie.
- **Gerechnet** (Zahnfarbe bleibt gleich, Schätzfehler zufällig, je 20.000 Reihen mit 9 Wochenfotos, alles „gut vergleichbar“):

| Üblicher Schätzfehler in Stufen | falsch „verändert“ beim letzten Foto | mindestens einmal in 8 Wochen |
|---|---|---|
| 0,5 | 5 % | 25 % |
| 0,8 | 19 % | 67 % |
| 1,0 | 29 % | 85 % |
| 1,5 | 48 % | 98 % |

  Wie groß der Fehler der KI wirklich ist, weiß niemand. Der einzige eigene Versuch (29.11., gleiches Foto, anders eingefärbt) ergab zwei verschiedene Stufen.
- **Häufigkeit:** betrifft jeden, der wöchentlich fotografiert. SOLL.md nennt genau das den ersten Sperrfehler.
- **Lösung:** „heller“ oder „dunkler“ nur, wenn sich die Spannen nicht überlappen **und** die Schwelle erreicht ist; sonst „Kein klarer Unterschied“. Satz ersetzen, zum Beispiel „Größer als die geschätzte Unsicherheit beider Fotos.“ Später Schwelle aus gemessenen Fotopaaren setzen. Gilt an allen Stellen: Heute, Verlauf, Ergebnis, Vergleich, Bilanz, Bild zum Teilen.
- **Test:** 8–10 gegen 6–8 und 5–13 gegen 2–10 ergeben „Kein klarer Unterschied“, 9–11 gegen 5–7 ergibt „heller“.

### N2: Zu dunkle, gemischt beleuchtete und am Blatt gelb gemessene Fotos zählen im Verlauf mit
- **Ablauf a:** Abends mit Blatt. Die KI meldet „zu dunkel“ oder „gemischtes Licht“. Weil ein Blatt da ist, gilt das Foto als „mittel vergleichbar“ und zählt (Models:173). Die App schreibt selbst „Dunkles Licht lässt Zähne grauer wirken“ und meldet trotzdem Veränderungen.
- **Ablauf b:** Die KI meldet Tageslicht, das iPhone misst am Blatt starken Gelbstich. Das Foto sinkt nur auf „mittel“ und zählt (Models:161–165). War es schon „mittel“, ändert die Messung gar nichts. Der Kommentar darunter sagt dagegen: Farbstich ist nie Teil eines Trends.
- **Ablauf c:** Die Messung nimmt die hellsten 3 % des ganzen Bildes, nicht das Blatt (LightCheck:45). Eigene gerechnete Bilder:

| Bild | gemessen | richtig wäre |
|---|---|---|
| Blatt, Lampe | gelblich | gelblich |
| Blatt, Lampe, Blatt überbelichtet | **neutral** | gelblich |
| Blatt, Lampe, helles Fenster im Hintergrund | **neutral** | gelblich |
| Blatt, Schatten | bläulich | bläulich |
| Blatt, neutral, auch mit rotem Lippenstift oder Zahnspange | neutral | neutral |
| Blatt, sehr dunkel | keine Aussage | keine Aussage |

  Darunter steht dann „Das iPhone hat das Weiß des Blatts nachgemessen“, auch wenn es das Fenster war.
- **Ablauf d:** Die Messung wird nicht gespeichert. Ein gelb gemessenes Foto heißt später im Verlauf „Mittel vergleichbar: Tageslicht, **Blatt weiß**, Zähne ganz zu sehen“ (HistoryView:228 übergibt `light: nil`).
- **Häufigkeit:** im Winter morgens und abends alltäglich.
- **Lösung:** „zu dunkel“ und „gemischt“ sowie ein gemessener Farbstich zählen nicht mit. Blattfläche messen (die Suche danach gibt es in `SmileFinder.paperArea`); überbelichtetes Papier gibt „keine Aussage“. Messwert mit dem Foto speichern.
- **Test:** Tabelle Licht × Blatt × Messung; die Bilder oben als feste Fälle; nach dem Sichern nennt die Fotoseite denselben Grund wie das Ergebnis.

### N3: Bau ohne KI-Adresse zeigt das Beispiel als Ergebnis des eigenen Fotos
- **Ablauf:** Ohne `PROXY_BASE_URL` ein eigenes Foto machen. Nach 2,6 Sekunden steht darüber „Hell, wahrscheinlich Stufe 5 bis 7“, gut vergleichbar. Der Hinweis „Beispiel-Ergebnis (Demo)“ steht erst ganz unten (ShadeResultView:226). Es kostet eine von drei Gratis-Prüfungen, lässt sich sichern und zählt danach ohne jeden Hinweis in Verlauf, Vergleich und Tabelle.
- **Häufigkeit:** jedes Foto in so einem Bau, auch jedes Foto ohne Zähne.
- **Ursache:** LaechelcheckApp:12 gibt die Beispiel-Antwort immer mit (`DemoSeed.demoData`), AnalysisClient:110–116.
- **Lösung:** Beispiel nur bei `-shotScan`. Sonst „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts zählen. Muster: Wortfang.
- **Test:** ohne Adresse und ohne Startargument kein Ergebnis, Zähler bleibt bei 3, Verlauf bleibt leer.

### N4: Erinnerungen kommen nicht oder zu spät
- **Zahnarzt:** Der Fragebogen fragt „Für die Erinnerung an die nächste Kontrolle“. Die App errechnet daraus ein ungefähres Datum (3, 9 oder 15 Monate zurück, Care:182–188) und zeigt „Nächste Kontrolle: März 2027“ und „Wir erinnern dich einmal“. Geplant wird **nichts**, das geschieht nur beim Ändern auf der Zahnarzt-Seite (ProfilePages: `DentistPage.save`). Das geratene Datum steht dort wie ein eigener Eintrag, und das Abzeichen „Letzten Zahnarzt-Termin eingetragen“ kommt ohne Eintrag.
- **Schlechtes Foto:** „Trotzdem sichern“ verschiebt die Mitteilung um 7 oder 28 Tage, obwohl „Heute“ das Foto weiter als fällig zeigt (ShadeResultView:321–323). Gerechnet: Foto heute fällig, Mitteilung erst am 25.1.
- **Takt:** Wer im Lauf eine Aufhellung beginnt, bekommt den Takt 7 Tage angezeigt, die alte Mitteilung bleibt bei 28 (`WhiteningPage.change` plant nicht neu). Wer von 28 auf 7 Tage stellt und das letzte Foto vor 10 Tagen hatte, bekommt gar keine: Der Termin liegt in der Vergangenheit und wird still verworfen.
- **Einmalig:** „Dann erinnern wir wöchentlich“, geplant wird aber immer nur eine Mitteilung. Wer sie übergeht, hört nichts mehr.
- **Häufigkeit:** Zahnarzt bei fast jedem neuen Nutzer, der Rest regelmäßig während einer Aufhellung.
- **Lösung:** eine Stelle, die aus letztem zählenden Foto und Takt plant, aufgerufen nach Sichern, Löschen, Takt- und Methodenwechsel; bei überfälligem Termin am nächsten Tag um 10 Uhr; mehrere Termine im Voraus. Zahnarzt: nur ein echtes Datum anzeigen oder „ungefähr“ dazuschreiben und die Erinnerung dann auch planen (mit Frage nach der Erlaubnis).
- **Test:** geplante Termine nach jedem dieser Schritte prüfen.

### N5: Aufhellung wird begleitet, ohne Alter, Schwangerschaft und Dauer zu beachten
- **Ablauf:** Mit 16 oder 17 Jahren „Schiene vom Zahnarzt“ oder „Streifen“ wählen: Die App erinnert wöchentlich und schreibt „Oft sind über einige Wochen mehrere Stufen möglich“. Das Geburtsjahr ist bekannt, wird dafür aber nicht benutzt. Die Regel „nicht unter 18“ steht erst unter „Mehr dazu“ und bei „Bleaching in der Praxis“ gar nicht (ProfilePages, `facts`).
- Schwangerschaft und Stillzeit kommen in der ganzen App nicht vor, ebenso kein Satz zur Dauer, zum Aufhören bei Schmerz oder zur Kontrolle vor Beginn. Ratgeber raten Schwangeren, Stillenden und Jugendlichen ab (gefunden bei ERGO; Verbraucherzentrale: nicht bei Karies oder undichten Kronen).
- **Richtig:** „frei höchstens 0,1 %, bis 6 % nur über die Praxis, nicht unter 18“ passt zu LGL Bayern und Verbraucherzentrale. **Ungenau:** „Aufhellungsmittel sind in der EU erst ab 18 erlaubt“ (`q.age.sub`) gilt nur für Mittel über 0,1 %.
- **Häufigkeit:** Aufhellung ist das erste Ziel im Fragebogen; Jugendliche ab 16 sind ausdrücklich zugelassen.
- **Lösung:** unter 18 keine Erwartung und kein Aufhell-Takt, stattdessen der Satz zur Regel. Bei jeder Methode sichtbar: „Nicht in Schwangerschaft und Stillzeit. Nur so lange wie auf der Packung oder von der Praxis vorgegeben. Bei Schmerzen aufhören und die Praxis fragen.“ Quelle nennen, vorher fachlich gegenlesen.
- **Test:** Geburtsjahr für 16 und 17 mit jeder Methode; die drei Hinweise in jeder Sprache.

### N6: Angaben für Apple fehlen in `Resources/PrivacyInfo.xcprivacy`
- **C617.1 fehlt** (nur CA92.1). Der Kern liest Dateizeiten (`ResultCache`, `attributesOfItem` und `contentModificationDateKey`) und bringt keine eigene Datei mit. Die **Geräte-Kennung fehlt**, obwohl jede Auswertung `X-Device-Id` mitschickt (AnalysisClient:136). Apple kann das Hochladen beanstanden; betrifft jeden Upload, Nutzer merken nichts.
- **Lösung:** beides eintragen, dazu den freiwilligen Text aus „Ergänzen“. **Test:** liest die Datei und prüft alle Einträge.

### N7: Nur Deutsch und Englisch (Bauaufgabe)
- Vorgabe acht. Es fehlen **Spanisch, Französisch, Italienisch, Niederländisch, Polnisch, Portugiesisch**, je 387 Texte, dazu Kamera-Satz (`InfoPlist.strings`) und die Liste in `project.yml`. Deutsch und Englisch sind vollständig.
- **Test:** `check_strings.py` mit acht Sprachen; Bezahlseite, Zustimmung und Zahnarzt-Satz gegenlesen.

## 3. Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung |
|---|---|---|
| K1 | Zeitzonen mit Umstellung um Mitternacht (Kairo): Foto am Umstellungstag steht im Tagebuch eine Spalte daneben (Care:136) | Tage über Mittag statt Mitternacht zählen |
| K2 | Weiße Flecken fehlen in der Anweisung, sowohl als sichtbares Zeichen als auch als Grund für „Lieber anschauen lassen“. Nach einer Zahnspange häufig, beim Aufhellen oft auffälliger | in `smile.ts` ergänzen, ohne Diagnose |
| K3 | „Lieber anschauen lassen“ steht nur im Ergebnis, nicht mehr beim gesicherten Foto im Verlauf | auf der Fotoseite wiederholen |
| K4 | Zustimmung sagt „Mitgeschickt werden nur Sprache und Land“; zufällige Kennung und freiwillige Ergänzung gehen auch mit (stehen richtig in Datenblatt und Datenschutzseite) | Satz ergänzen |
| K5 | Die KI-Anweisung kennt Zahnspange, Kronen, Verblendungen, Zahnersatz und Lippenstift nicht. „Ergänzen“ fragt nach Kronen vorn, gemerkt wird es nicht: Beim nächsten Foto fehlt die Angabe wieder | Regeln ergänzen, Angabe auf dem iPhone merken und dort anzeigen („Kronen hellen nicht auf“) |
| K6 | Vorher-Foto am Tag vor dem Beginn der Aufhellung fehlt in der Bilanz. Gerechnet: Verlauf „3 Stufen heller“, Bilanz „Kein klarer Unterschied“ (Care:280) | letztes zählendes Foto vor dem Beginn als Anfang nehmen |
| K7 | „Fragebogen neu beantworten“ übernimmt neue Antworten zu Aufhellung und Zahnarzt nicht (Care:180, 263), stellt aber den selbst gewählten Takt zurück | neue Antworten übernehmen |
| K8 | Erst sichern, dann „Ergänzen und neu einschätzen“ und wieder sichern: dasselbe Foto liegt zweimal im Verlauf und wird mit sich selbst verglichen | vorhandenen Eintrag ersetzen |
| K9 | „Rauchen: … Zahnreinigung zweimal im Jahr hilft am meisten“ übergeht das Aufhören | Satz ändern |

## 4. Nicht prüfbar, wartet

- **Wartet auf einen Mac-Lauf:** Bau und alle 31 App-Tests zu diesem Stand.
- **Wartet auf Fotos:** alle Bildschirme, große Schrift, dunkel, nach N1 bis N7 neu.
- **KI ungeprüft:** ob die Stufe stimmt und wie stark sie schwankt. Ohne Zugang zum KI-Dienst ließ sich keine Stufe zu eigenen Bildern abrufen; gerechnet sind nur Lichtmessung und Regeln auf dem iPhone. Zahnspange, Kronen, Verblendungen, Lippenstift, Flecken und dunkler Einzelzahn sind also nur in der Anweisung gelesen. Der Freigabetest aus SOLL.md (20 Fotos mit bekannter Farbe, Paare mit anderem Licht) fehlt weiter; der letzte Fototest ist vom 29.11.
- **Quellen:** Der Wortlaut der EU-Richtlinie und die Ratgeberseiten waren von hier aus nicht abrufbar, geprüft nur über Auszüge der Suche.
- **Vermittler-Tests:** für `smile` gibt es keinen eigenen. Der allgemeine Test lief hier nicht, weil eine erzeugte Datei fehlt.
- **Am Gerät:** Kamera, Weißabgleich der Frontkamera, Mitteilungen.
- **Braucht Inhaber:** Name, Anschrift und E-Mail auf der Datenschutzseite (Platzhalter).

# 28.12., Funktion nach Lauf 1

Geprüft: Stand `4d31e4c30b53926424d43215db7f2e96e15a9075` gegen `61696c659aac375ccb1078ac6ba80aebfbdab4a1`. Unabhängig, ohne Änderung am Code. Rechenteile (Regel, Lichtmessung, Termine, Alter) aus dem echten Quelltext unter Linux übersetzt und mit eigenen Bildern und Zufallsreihen gerechnet. Oberfläche nur gelesen.

**Urteil: nicht bestanden, aber deutlich besser.** Kein schwerer Mangel. N1, N2 (Regeln), N3, N5, N6, N7 und K1 bis K9 sind behoben. Offen sind vier mittlere Mängel, zwei davon neu durch den Umbau (M1, M2).

## 1. Alte Mängel

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 „verändert“ nur über der Unsicherheit | bestanden, Empfehlung in Abschnitt 3 | 57.600 Kombinationen aus Stufe, Spanne und Güte: 0 Verstöße. Nie „heller“ bei überlappenden Spannen, nie unter 4/6/7 Stufen, nie mit einem Foto, das nicht zählt |
| N2 schlechtes Licht zählt nicht | Regeln bestanden, Messung mit neuem Fehler **M1** | Zu dunkel, gemischt, gelb, blau, überbelichtet: zählt nicht. Fenster im Hintergrund täuscht nicht mehr. Bart, dunkle und helle Haut, Schatten auf dem Blatt: richtig |
| N3 kein Beispiel als eigenes Ergebnis | bestanden | `demoData` liefert im verkauften Bau immer nichts; ohne KI-Adresse kommt `ScanOffView` |
| N4 Erinnerungen | Zahnarzt bestanden, Foto **nicht bestanden (M2)** | Zahnarzt: vier Antworten, Wechsel 12 auf 6 Monate und Löschen richtig geplant. 35.303 Bestände in acht Zeitzonen: 0 Fehler bei Einzelterminen |
| N5 Aufhellung unter 18 | bestanden, Reste klein (S1, S2) | 16, 17 und „wird dieses Jahr 18“ mit allen fünf Antworten: keine Methode, Takt 28, kein Beginn. Auch wer das Geburtsjahr später ändert, verliert Methode und Beginn. Die KI darf Aufhellen nie empfehlen |
| N6 Angaben für Apple | bestanden | C617.1, Geräte-Kennung, eigener Text eingetragen |
| N7 acht Sprachen | bestanden (nicht von Muttersprachlern gelesen) | je 406 Texte, gleiche Schlüssel und Platzhalter, nichts unübersetzt; Kamera-Satz, Hilfe- und Datenschutzseite achtfach |
| K1 bis K9 | bestanden | K1 Kairo, Beirut, Havanna ohne Fehler; K2/K5 fünf Rezept-Tests selbst ausgeführt, alle grün; K3 bis K9 gelesen, K6 und K7 auch gerechnet. K3 hat keinen Test |

**Geänderte alte Tests:** nicht abgeschwächt, die neuen Erwartungen zu Schwelle, Farbstich und Texten sind strenger und richtig. Ausnahme: `testDemoDecodes` und `testDemoSeriesMatchesDesign` wurden an die geschönten Beispieldaten angepasst (M3). Der neue N1-Test prüft nur einen einzelnen Vergleich, nicht acht Wochen.

**Typfehler:** in den neuen und geänderten Ansichten keine gefunden (nur gelesen).

## 2. Mittlere Mängel, wichtigster zuerst

### M1 (neu): Helle cremefarbene Wand wird für das Blatt gehalten
- **Ablauf:** Neutrales Tageslicht, weißes Blatt neben der Wange, dahinter eine cremefarbene Wand. Die Messung sucht von beiden Mundwinkeln nach außen und nimmt die nächste helle, gleichmäßige Fläche (LightCheck, `paper(in:)`). Das ist oft die Wand auf der anderen Seite. Die App schreibt dann „Auf dem Blatt siehst du es: gelb statt weiß“, und das Foto zählt nicht.
- **Gerechnet** (Selfie, Mund 18 % der Bildbreite, Licht neutral):

| Wand | Blatt deckt die Wange | Blatt beginnt neben der Wange (6 Abstände) |
|---|---|---|
| creme (0,86/0,80/0,68) | richtig | 6 von 6 falsch „gelblich“ |
| hellcreme (0,88/0,85/0,78) | richtig | 6 von 6 falsch „gelblich“ |
| weiß, kräftig beige, Holz | richtig | richtig |

- **Häufigkeit:** jeder mit cremefarbener Wand, und zwar bei jedem Foto am selben Platz. Die App rät selbst zu „ein Blatt neben die Wange“ und „immer am selben Ort“. Schaden: falsche Aussage, Verlauf bleibt leer, bezahlte Auswertung ohne Nutzen.
- **Lösung:** auf beiden Seiten alle Papier-Flächen sammeln und die hellste und farbloseste nehmen, nicht die nächste. Widersprechen sich zwei helle Flächen, „nicht gemessen“ (höchstens mittel) statt „gelblich“.
- **Test:** neutrales Blatt neben der Wange vor cremefarbener Wand ergibt nie „gelblich“; gelbes Blatt vor weißem Fenster bleibt „gelblich“.

### M2 (neu): Überfällige Foto-Erinnerung kommt täglich oder gar nicht, statt im Takt
- **Ablauf:** Ist das Foto überfällig oder zählt noch keines, setzt jeder Neustart der App den Termin auf „morgen 10 Uhr“ (RootView `prepareShots`, Care `reminderDates`) und löscht den alten.
- **Gerechnet**, Takt 7 Tage, App jeden Tag neu gestartet, drei Wochen:

| App geöffnet | letztes Foto 1. März | noch kein zählendes Foto |
|---|---|---|
| täglich 12 Uhr | 15 Mitteilungen | 21 Mitteilungen |
| täglich 8 Uhr | 1 Mitteilung | **keine** |

- **Häufigkeit:** Getränke-Tagebuch und Putz-Protokoll laden zum täglichen Öffnen ein. Bleibt die App im Hintergrund offen, ist es seltener. Zugesagt ist „Dann erinnern wir wöchentlich“. Wer genervt abschaltet, verliert auch die Zahnarzt-Erinnerung.
- **Lösung:** wie beim Zahnarzt den geplanten Termin merken: Ein noch ausstehender bleibt, nach einer Mitteilung kommt die nächste erst einen Takt später.
- **Test:** 21 Tage lang täglich um 8 und um 12 Uhr neu planen ergibt in beiden Fällen drei Mitteilungen.

### M3: Beispielreihe zeigt mehr, als die App aus den Bildern lesen würde
- `BILDNACHWEISE.md` nennt gemessen rund 8 / 9 / 6 / 6. Die Beispieldaten wurden von 9, 9, 6, 6 auf **9, 9, 5, 5** gestellt, damit die neue Regel „4 Stufen heller“ meldet. Mit den gemessenen Stufen wären es 2 bis 3, also „Kein sicherer Unterschied“. Eigene grobe Messung an den Schneidezähnen, auf das Blatt bezogen: 10 / 11 / 7 / 8, Abstand ebenfalls nur 2 bis 4 Stufen.
- **Einstufung: mittel.** Kunden sehen die Stufen nicht in der App, aber auf den Store-Bildern (Heute, Verlauf, Vergleich, Ergebnis). Dort wäre es eine Werbeaussage, die das Produkt so nicht liefert. Muss vor den Store-Bildern behoben sein.
- **Lösung:** Bilder neu machen, die wirklich mindestens 4 Stufen auseinanderliegen, oder die gemessenen Stufen zeigen und „Kein sicherer Unterschied“ als ehrliches Beispiel nehmen. Nie die Zahl an die Regel anpassen.
- **Test:** Stufe jedes Beispiels gleich der in `BILDNACHWEISE.md` gemessenen.

### M4: Die Bezahlseite sagt nicht, wie grob der Vergleich ist
- **In der App ehrlich:** Regel mit 4 bis 7 Stufen, „Wir nehmen an … Gemessen ist das noch nicht“ (Ergebnis unter „Mehr“, Vergleich), „Kleine Veränderungen sieht ein Handyfoto nicht“. Auch der Store-Entwurf sagt es.
- **Bezahlseite unverändert:** „Jede Woche vergleichen“, „Heller geworden oder nur Licht?“, darunter zwei Fotos mit deutlichem Unterschied. Kein Wort, dass erst ab etwa 4 Stufen etwas gemeldet wird. Selbst bei echten 3 Stufen bleibt die Antwort in zwei von drei Vergleichen „Kein sicherer Unterschied“.
- **Häufigkeit:** jeder Käufer. **Lösung:** ein Satz neben dem Beispiel in acht Sprachen: „Geschätzt, nicht gemessen. Kleine Veränderungen erkennt ein Handyfoto oft nicht.“ **Test:** Satz steht auf der Bezahlseite, normale und größte Schrift.

## 3. N1: Wäre „zwei Aufnahmen in Folge“ besser?

60.000 Zufallsreihen je Wert, neun wöchentliche Fotos, alle gut vergleichbar, Schätzfehler 1,2 Stufen wie von der App angenommen. Echte Aufhellung verteilt auf vier Wochen. Erste Zahl: Vergleich in Woche 8, in Klammern: mindestens einmal in acht Wochen.

| Regel | Fehlalarm | erkennt 3 Stufen | 4 Stufen | 5 Stufen |
|---|---|---|---|---|
| jetzt: ein Foto gegen das erste, ab 4 | 3,4 % (17,9 %) | 34 % (69 %) | 56 % (88 %) | 76 % (97 %) |
| ab 4, zweimal in Folge | 0,5 % (2,5 %) | 19 % (37 %) | 39 % (64 %) | 63 % (84 %) |
| ab 3, zweimal in Folge | 4,4 % (15,5 %) | 45 % (70 %) | 70 % (89 %) | 88 % (97 %) |
| **Mittel der ersten zwei gegen Mittel der letzten zwei, ab 3,5** | **0,8 % (3,4 %)** | 31 % (56 %) | 58 % (83 %) | 82 % (96 %) |
| dasselbe ab 3 | 2,4 % (9,7 %) | 46 % (73 %) | 73 % (92 %) | 91 % (99 %) |

- Die Fehlalarm-Zahlen des Bauers stimmen (eigene Rechnung bei Fehler 1,5: 8,4 % und 38,5 %, seine 8,6 % und 39,0 %).
- Bloß „zwei in Folge“ hilft nicht auf beiden Seiten: weniger Fehlalarme nur gegen viel weniger Erkennung. Grund: Ein falsch geschätztes erstes Foto verfälscht jeden späteren Vergleich.
- **Empfehlung: Mittel aus je zwei zählenden Fotos, ab 3,5 Stufen.** Fehlalarme in acht Wochen sinken von 18 auf 3 von 100, die Erkennung in Woche 8 bleibt etwa gleich. Für mittel vergleichbare Fotos (Fehler 2,0) ab 5: Fehlalarm 1,7 % (7,3 %) statt 1,1 % (6,3 %), Erkennung von 5 Stufen 42 % statt 19 %.
- Bis vier Fotos zählen, die jetzige Regel behalten oder „noch zu früh“ sagen. Der Vergleich zweier selbst gewählter Fotos bleibt bei der jetzigen Regel.
- **Grenze:** Gilt nur, wenn die Fehler von Foto zu Foto zufällig sind. Der echte Fehler der KI ist weiter ungemessen; bei 2,0 meldet die jetzige Regel in 68 von 100 Fällen mindestens einmal falsch. Der Freigabetest bleibt nötig. Kein Mangel, sondern Verbesserung.

## 4. Kleine Mängel

| Nr. | Ablauf | Lösung |
|---|---|---|
| S1 | Das Ziel „Aufhellung verfolgen“ wird vor dem Geburtsjahr angeboten. Mit 16 oder 17 gewählt, fällt es später still weg; der Grund steht erst unter „Aufhellung“ | nach dem Geburtsjahr in einem Satz sagen |
| S2 | Hinweise zu Schwangerschaft, Dauer und Schmerz stehen offen auf der Seite „Aufhellung“, im Ergebnis nur eingeklappt. Wer im Fragebogen „Streifen“ wählt, sieht sie weder dort noch im Plan | im Plan zeigen, sobald eine Methode gewählt ist |
| S3 | Methode gewechselt (Streifen, später Praxis): alter Beginn bleibt, die Bilanz schreibt der neuen Methode die ganze Zeit zu. War schon vorher so; Datum ist von Hand änderbar | beim Wechsel nach dem Beginn fragen |
| S4 | Sind Mitteilungen abgelehnt, sagt es die Zahnarzt-Seite, die Seiten Takt und Aufhellung nicht | gleicher Satz auch dort |

## 5. Nicht prüfbar, offen

- **Läufe auf GitHub offen:** 52215282264 (Bau und Tests) und 52215298623 (Bildschirmfotos) standen beim Ansehen am 28.12. in der Warteschlange. Nicht abgewartet.
- **Wartet auf Fotos:** alle Bildschirme, dazu Umbruch der sechs neuen Sprachen.
- **KI ungeprüft:** ob die Stufe stimmt und wie stark sie schwankt; Regeln zu Spange, Kronen, Lippenstift und Flecken sind nur als Anweisung gelesen.
- **M1 nur mit gerechneten Bildern** und den Beispielbildern geprüft, nicht mit echten Selfies.
- **Quellen zum Aufhellen** hat laut `APP.md` noch niemand im Original gelesen; fachliches Gegenlesen fehlt.

# 28.12., Funktion nach Lauf 2

Geprüft: Stand `18061229ec49d991c92cce8c31b91acaeecdada5` gegen `4d31e4c30b53926424d43215db7f2e96e15a9075`, dazu `ergebnis/Laechelcheck-2.md` mit Nachtrag. Ohne Änderung am Code. Lichtmessung, Erinnerungen und Vergleichsregel aus dem echten Quelltext unter Linux übersetzt und mit eigenen Bildern und Zufallsreihen gerechnet. Oberfläche nur gelesen.

**Urteil: nicht bestanden, wegen eines neuen mittleren Mangels (M5).** M1 bis M4, S1 bis S4 und der Rest von N5 sind behoben. Die Vier-Foto-Regel arbeitet richtig.

## 1. Ergebnis je Punkt

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 Wand statt Blatt | bestanden, mit neuer Nebenwirkung **M5** | Tageslicht, elf Wände, Blatt auf, neben oder halb neben der Wange (660 Bilder): nie „gelblich“ oder „bläulich“ (vorher bei „neben“ 16 %, bei „halb“ 16 %) |
| M2 Erinnerung im Takt | bestanden | 2.880 Reihen über acht Wochen, acht Zeitzonen mit Zeitumstellung, Takt 7/14/28, mehrmals täglich bis alle zwölf Tage geöffnet: 0 Fehler bei Abstand, Uhrzeit, erstem Termin und Anzahl. 400 Reisen in eine andere Zeitzone: 0 auffällig |
| M3 Beispiele | bestanden | Selbst nachgemessen, siehe Abschnitt 4 |
| M4 Bezahlseite | bestanden (Lage nur gelesen) | „Ein sicherer Vergleich geht erst ab dem vierten Foto, das zählt. Kleine Veränderungen bleiben oft unerkannt.“ in acht Sprachen, bei größter Schrift über den Preisen |
| N5-Rest, S1, S2 | bestanden | Unter 18 mit Ziel „Aufhellung“: eigene Seite direkt nach dem Geburtsjahr. Hinweise zu Schwangerschaft, Dauer und Schmerz offen im Plan und im Ergebnis |
| S3, S4 | bestanden (gelesen) | Wechsel der Methode fragt nach dem Beginn; „Mitteilungen sind aus“ auch bei Takt und Aufhellung |
| Vergleich ab vier Fotos | bestanden | 9.721 Bestände mit Löschen und nicht zählenden Fotos: 0 Verstöße, auch in der Bilanz. Unter vier nie „heller“ oder „dunkler“, ab vier immer eine Aussage |
| Sprachen | bestanden (nicht muttersprachlich gelesen) | je 412 Texte, gleiche Schlüssel und Platzhalter; `check_strings.py` „Übersetzungen OK“ |

**Geänderte Tests:** nicht abgeschwächt. Die entfernten Tests gehörten zur alten Regel und sind durch strengere ersetzt (Fehlalarm jetzt über acht Wochen statt je Vergleich). `testWindowIsNeverThePaper`: die Haut liegt jetzt auch im Lampenlicht, das ist richtig, denn vorher war das Bild in sich widersprüchlich. **Aber:** `testWallIsNeverTheYellowPaper` schreibt mit „überbelichtetes Blatt vor Creme: unklar“ genau das Verhalten aus M5 fest.

**Typfehler:** keine gefunden. Das Muster `a < b, c > (…)` kommt in App und Tests nicht vor. `LightCheck`, `Care`, `Models`, `SmileStory` und `SelfieGrid` übersetzen unter Linux, Ansichten nur gelesen.

## 2. Mittlerer Mangel

### M5 (neu durch M1): Überbelichtete Fotos zählen jetzt meistens mit
- **Ablauf:** Helles Fenster, das Blatt ist reinweiß ausgebrannt. Vorher: „Blatt überbelichtet“, zählt nicht. Jetzt findet die Messung daneben noch eine andere helle Fläche, hält den Fall für unklar und sagt „nicht gemessen“ (LightCheck, `neutral(_:among:)`). „Nicht gemessen“ zählt aber als „mittel vergleichbar“.
- **Gerechnet**, 240 Bilder je Zeile, acht Wände, Blatt auf oder neben der Wange:

| Helligkeit | vorher „überbelichtet“ | jetzt „überbelichtet“ | jetzt „nicht gemessen“ (zählt) | jetzt „neutral“ (zählt) |
|---|---|---|---|---|
| 1,2-fach | 55 % | 17 % | 46 % | 38 % |
| 1,3-fach | 80 % | 28 % | 62 % | 10 % |
| 1,4-fach | 85 % | 41 % | 54 % | 5 % |

- **Folge:** Ist das Blatt ausgebrannt, wirken die Zähne im Verhältnis heller. Rein rechnerisch um etwa 3 Stufen bei 1,2-fach und 5 bis 6 bei 1,3-fach. Zwei solche Fotos am Ende einer Reihe können also auch über der höheren Grenze von 5 Stufen ein falsches „heller“ ergeben. Wie die KI solche Bilder einstuft, ist ungeprüft.
- **Nichts anderes fängt das ab:** Die KI-Anweisung kennt „zu dunkel“, aber kein „zu hell“, und die Foto-Prüfung im Kern prüft nur auf zu dunkel und unscharf.
- **Falsche Zusage:** Der Store-Text sagt, Fotos „mit überbelichtetem Blatt zählen nicht mit“, die App sagt dasselbe („Mit Farbstich oder überbelichtet zählt ein Foto nicht mit“).
- **Häufigkeit:** Die App schickt die Leute ans Fenster; das Blatt ist dort das Hellste im Bild. Leichte Überbelichtung ist üblich, starke seltener.
- **Lösung:** Liegt neben dem Gesicht eine ausgebrannte Fläche und kein normal belichtetes, neutrales Blatt näher am Mund, dann „überbelichtet“, also zählt nicht. Ein Fenster hinter einem gut belichteten Blatt bleibt damit neutral.
- **Test:** ausgebranntes Blatt vor weißer, cremefarbener, grauer und dunkler Wand ergibt immer „überbelichtet“; gutes Blatt vor Fenster bleibt „neutral“. Die Zeile „überbelichtetes Blatt vor Creme: unklar“ entsprechend ändern.

## 3. Wie oft heißt es „nicht gemessen“?

Gerechnete Selfies mit wechselnder Kopfgröße, Haut, Haaren, Kleidung und Lichtverlauf.

| Lage | neutral | nicht gemessen | falsch abgelehnt |
|---|---|---|---|
| Tageslicht, Blatt auf der Wange | 88 % | 12 % | 0 % |
| Tageslicht, Blatt neben der Wange | 88 % | 11 % | 1 % |
| Tageslicht, Blatt halb im Bild | 91 % | 7 % | 2 % |
| Tageslicht, helles Fenster mit im Bild | 75 % | 24 % | 1 % |

- **Gewöhnliche, brauchbare Selfies: rund jedes neunte. Unter der Grenze von einem Fünftel, kein Mangel.** Am meisten vor cremefarbener (20 %), weißer, hellblauer und Holzwand (je 18 %). Mit Fenster im Bild knapp ein Viertel, das ist aber der falsche Aufbau; die App rät zum Fenster vor dem Gesicht.
- **Wichtig:** „Nicht gemessen“ sperrt niemanden aus. Das Foto zählt als „mittel“, vier solche Fotos ergeben eine Aussage. Nur die Grenze steigt von 3,5 auf 5 Stufen.
- **Kein Blatt im Bild:** 56 % „nicht gemessen“, 41 % „neutral“ (weiße Wand), 3 % Farbstich. Ohne Folge, solange die KI das fehlende Blatt erkennt.
- **Lampenlicht:** 86 % richtig „gelblich“, 14 % „nicht gemessen“, vor weißer Wand 35 %, vor hellblauer 55 %. Vorher fast 100 %. Dort entscheidet allein die KI, ob das Foto zählt. Das ist der Preis von M1 und vertretbar, solange die KI Lampenlicht erkennt; mit echten Fotos prüfen.

## 4. Antworten auf die übrigen Fragen

- **Kann ein Verlauf dauerhaft verborgen bleiben?** Nein. Fotos und Stufen stehen immer im Verlauf, auch vor dem vierten Foto. Neustarts ändern nichts, nicht zählende Fotos werden übersprungen, sie setzen den Zähler nicht zurück. Löschen führt höchstens auf „noch zu früh“ zurück. Wer nur bei Lampenlicht fotografiert, bekommt nie einen Vergleich, aber jedes Mal den Grund. Eine Einschränkung steht unter S5.
- **Zeigen Beispiele, Bezahlseite und Store-Bilder dieselben gemessenen Stufen?** Ja. Selbst gemessen mit demselben Verfahren wie der Test (Schneidezähne im Verhältnis zum Blatt, 96er-Raster): 11,0 / 11,4 / 8,2 / 7,9, Lampe 8,4 bis 8,8. Die Daten nennen 11, 11, 8, 8, Lampe 9. In voller Auflösung kommen 10,4 / 10,7 / 7,4 / 6,8 heraus (Lampe 7,4), also etwas heller, aber mit fast gleichem Abstand: 3,4 Stufen, knapp unter der Grenze von 3,5. „Kein sicherer Unterschied“ stimmt damit nach beiden Messungen. Ergebnis-Beispiel, Verlauf und Bezahlseite nutzen dieselbe Reihe; überall „Kein sicherer Unterschied“. Store-Bilder selbst gibt es noch nicht, sie entstehen aus dieser Reihe.

## 5. Kleine Mängel

| Nr. | Ablauf | Lösung |
|---|---|---|
| S5 | Ist eines der **ersten zwei** Fotos nur „mittel“, gilt für diesen Verlauf für immer die Grenze 5. Ist rund jedes neunte Foto „nicht gemessen“, trifft das 23 von 100 Verläufen; dazu kommen mittlere Fotos am Ende. Eine echte Änderung um 4 Stufen erkennt die App dann in Woche 8 in 41 statt 58 von 100 Fällen (Schätzfehler 1,2 angenommen) | als Anfang die ersten zwei „guten“ Fotos der ersten vier Wochen nehmen, oder im Ergebnis sagen, dass ein neuer Anfang hilft |
| S6 | Der Plan verspricht „Erster Vergleich ab …“, nennt aber nicht, dass dafür ein viertes Foto und damit das Abo nötig ist (drei sind gratis, auch nicht zählende verbrauchen eines). Das steht erst auf der Bezahlseite und im Store | im Plan ergänzen: „Drei Einschätzungen sind gratis, der Vergleich braucht eine vierte.“ Vor dem Verkauf entscheiden |

## 6. Nicht prüfbar, offen

- **Läufe auf GitHub offen:** 52218781897 (Bau und Tests) und 52218797479 (Bildschirmfotos) standen beim Ansehen in der Warteschlange. Nicht abgewartet.
- **Wartet auf Fotos:** Bezahlseite mit dem längeren Satz (alle Sprachen, größte Schrift), Seiten vor dem vierten Foto, Hinweis unter 18.
- **Nur gerechnete Bilder:** Lichtmessung an echten Selfies, Genauigkeit der KI und ihr Umgang mit überbelichteten Fotos fehlen weiter.

---

# 28.12., Funktion nach Lauf 3

**Geprüft:** `d6fccaf13dac65ad2a176b768a0844ae00f0fe89` gegen `18061229ec49d991c92cce8c31b91acaeecdada5`. Nur M5, S5, S6, geänderte Tests, neue Fehler.
**Wie:** Rechenteile des echten App-Codes unter Linux übersetzt, eigene Zufalls-Selfies und eigene Zufallsreihen. Ansichten nur gelesen.

**Urteil: bestanden, mit kleinem Rest bei M5. Keine schweren, keine mittleren Mängel. Bau und Tests auf GitHub stehen noch aus.**

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M5 überbelichtet | **behoben bis auf einen kleinen Rest (S7)** | `LightCheck.swift`, `overexposed`; Messung unten |
| S5 besserer Anfang | **bestanden** | 1,9 Mio. Reihen ohne Verstoß gegen die Schranken |
| S6 Plan nennt das vierte Foto | **bestanden**, Lage auf dem Foto offen | `PlanView.swift`, `plan.free` in acht Sprachen, vor dem Knopf |
| Zwei berichtigte Erwartungen | **beide richtig**, strenger statt schwächer | siehe Abschnitt 4 |

## 1. M5 nachgemessen

Eigene Bilder: acht Wände, wechselnde Haut, Haare, Kopfgröße, Lichtverlauf. Gezählt sind nur Bilder, deren Blatt wirklich ausgebrannt ist (362 bis 792 je Zeile). Beide Stände an denselben Bildern.

| Helligkeit | Blatt | erkannt vorher → jetzt | zählt als „neutral“ vorher → jetzt | „nicht gemessen“ vorher → jetzt |
|---|---|---|---|---|
| 1,2-fach | auf der Wange | 29 → **95 %** | 4 → 5 % | 68 → 0 % |
| 1,2-fach | daneben | 31 → **83 %** | 26 → **17 %** | 43 → 0 % |
| 1,3-fach | auf der Wange | 34 → **97 %** | 2 → 3 % | 64 → 0 % |
| 1,3-fach | daneben | 36 → **87 %** | 18 → **13 %** | 47 → 0 % |
| 1,4-fach | auf der Wange | 45 → **97 %** | 1 → 3 % | 54 → 0 % |
| 1,4-fach | daneben | 39 → **87 %** | 12 → **12 %** | 49 → 0 % |

- Auf der Wange stimmt die Angabe des Bauers (4 bis 7 % zählen weiter). **Neben der Wange sind es bei mir 12 bis 17 statt 4 bis 5 %.**
- **Fast nur vor hellen, farblosen Wänden:** Blatt daneben, 1,2- bis 1,4-fach: hellgrau 34 %, grau 27 %, weiß 19 %, unruhiges Regal 18 %, altweiß 14 %; creme, Holz und dunkel 0 %.
- **Ursache:** Die Wand zwischen Wange und Blatt gilt als Blatt, wenn das Licht seitlich abfällt. `isWall` verlangt auf der anderen Seite fast dieselbe Helligkeit (Unterschied unter 0,05). Ohne Lichtverlauf sinkt der Fehler vor Hellgrau von 31 auf 7 %, vor Weiß von 13 auf 0 %.

**Gute Selfies, fälschlich abgelehnt** (rund 790 je Feld):

| Blatt | kein Fenster | Fenster weiter oben | Fenster bis Mundhöhe |
|---|---|---|---|
| auf der Wange | 0 % | 0 % | 1,8 % |
| neben der Wange | 0 % | 0 % | **19,9 %** |
| halb im Bild | 0 % | 0 % | **12,7 %** |

Die 29 % des Bauers beim halben Blatt sehe ich nicht, dafür mehr beim Blatt neben der Wange. In beiden Messungen betrifft es nur Bilder mit Fenster auf Mundhöhe.

**Kommt der Nutzer weiter? Ja.** Der Text sagt „das Fenster vor dir und nicht im Bild“. Genau das behebt es: Ohne Fenster auf Mundhöhe lehnt die App in meiner Messung kein gutes Foto als zu hell ab. Vorher zählten solche Fotos oft nur als „mittel“ (27 bis 62 % „nicht gemessen“).

## 2. Entsteht über eine Reihe noch ein falsches „heller“?

Neun Wochenfotos, Zähne unverändert, zu helle Fotos wirken 3 bis 6 Stufen heller, Schätzfehler 1,2 angenommen, 11 % mittlere Fotos. „Vorher“ mit 10 % neutral und 55 % „nicht gemessen“. „Jetzt“ mit 575 festen Lagen (gleiche Wand, gleiches Licht, gleiche Haltung je Nutzer, 1,3-fach), damit sich Fehler wie im echten Leben wiederholen. Die KI ist **nicht** eingerechnet; sie soll „zu hell“ zusätzlich melden.

| Zu helle Fotos | „heller“ nach dem 9. Foto, vorher → jetzt | mindestens einmal, vorher → jetzt |
|---|---|---|
| keine (Grundfehler) | 0,3 → 0,4 % | 1,5 → 1,5 % |
| jedes fünfte, zufällig | 2,8 → **1,0 %** | 10,3 → **3,3 %** |
| jedes zweite, zufällig | 7,0 → **1,7 %** | 19,3 → **3,7 %** |
| ab dem fünften Foto immer | 44,8 → **10,4 %** | 61,3 → **11,4 %** |
| dasselbe, Blatt auf der Wange | nicht gerechnet → 5,3 % | nicht gerechnet → 5,8 % |
| dasselbe, Blatt neben der Wange | nicht gerechnet → **15,8 %** | nicht gerechnet → 17,6 % |

- **Einzelne zu helle Fotos: Das reicht.** Zusammen mit der Vier-Foto-Regel bleibt höchstens gut 1 Punkt über dem Grundfehler.
- **Wechselt jemand dauerhaft an einen zu hellen Platz** (gute erste Fotos, später immer direkte Sonne), sagt die App noch in 1 von 10 Reihen falsch „heller“. Vorher fast jede zweite. In 39 der 575 Lagen übersieht die Messung mindestens die Hälfte der Fotos, dort hilft auch das vierte Foto nicht.

## 3. S5: zweiter Anfang

- **Schranken:** 1.948.099 Stände aus Zufallsreihen (1 bis 12 Fotos, unregelmäßige Abstände, auch nach Löschen), der zweite Anfang galt 44.046-mal. **Kein Verstoß:** nie eine Aussage unter vier Fotos, kein geteiltes Foto, nichts nach vier Wochen, keine Aussage weggenommen, nie gegen die Richtung des ersten Anfangs, immer die richtige Grenze.
- **Fehlalarm** (60.000 Reihen, Abstände 3 bis 11 Tage, 11 % mittel, Fehler 1,2): nach dem 9. Foto 0,6 → 0,7 %, mindestens einmal 2,7 → 3,1 %. 4 Stufen erkannt: 44 → 47 %, mindestens einmal 71 → 76 %. Deckt sich mit dem Bauer.
- **Bei 33 % mittleren Fotos und Fehler 1,5:** 2,0 → 2,9 %, mindestens einmal 8,5 → 11,1 %. Falsche Richtung bei echter Aufhellung 0,07 → 0,09 %.
- **Härtefall:** Zähne nur in Woche 2 bis 4 um 3 Stufen dunkler, danach wieder wie am Anfang. „Verändert“ nach dem 9. Foto 0,6 → 2,1 %, bei 33 % mittleren Fotos 0,4 → 3,2 %. Grund: Der zweite Anfang nimmt ein dunkleres Foto auf. Selten und klein, kein Mangel.
- Ganz ohne Preis ist der zweite Anfang also nicht: „nie ein falsches Urteil“ stimmt nicht, „nie eine umgedrehte Richtung“ gegen den ersten Anfang stimmt. Der Zuwachs ist klein und vertretbar.
- Titel, Datum, Mittelwerte und gezeigtes Foto nutzen überall denselben Anfang (Heute, Verlauf, Vergleichen, Ergebnis). Die Bilanz der Aufhellung behält ihren.

## 4. Geänderte Tests

- **Überbelichtetes Blatt vor Creme, „unklar“ → „überbelichtet“: richtig.** Das ist die Forderung aus M5; „unklar“ hätte mitgezählt.
- **Gelbes Blatt mit Fenster auf Mundhöhe, „unklar“ → „überbelichtet“: richtig.** Das Foto ist bei Lampenlicht gemacht und darf nicht zählen. In meinen Bildern mit Lampe und Fenster sank „nicht gemessen“ (zählte als mittel) von 60 auf 4 %. Erkennt die KI das Lampenlicht, nennt die App dies als Grund, sonst das Fenster. Beide Ratschläge führen weiter.
- Übrige Änderungen passen nur die Schreibweise an (`date`). Nichts abgeschwächt oder entfernt. Die Lampe ohne Fenster wird so gut erkannt wie vorher (90 %).
- `testBurntPaperNeverCounts` rechnet mit gleichmäßigem Licht. Den Fall aus S7 sieht er deshalb nicht.

## 5. Kleine Mängel

| Nr. | Ablauf | Lösung | Test |
|---|---|---|---|
| S7 | Blatt **neben** der Wange, helle graue oder weiße Wand, seitliches Licht, überbelichtet: 14 bis 34 % zählen weiter. Folge nur bei dauerhaftem Wechsel an einen zu hellen Platz, und nur, wenn auch die KI es nicht meldet | In `overexposed` die Wand großzügiger erkennen: Helligkeit bis 0,15 statt 0,05 Unterschied. Probeweise gerechnet: grau 28 → 8 %, hellgrau 31 → 18 %, weiß 13 → 12 %. Gute Fotos ohne Fenster weiter 0 % abgelehnt, mit Fenster auf Mundhöhe rund 1 Punkt mehr. Dazu der Tipp „Blatt direkt an die Wange“ im Text zu „zu hell“ | `testBurntPaperNeverCounts` um seitlichen Lichtabfall (Wand links und rechts 0,1 bis 0,2 verschieden) ergänzen |

S7 hält die Freigabe der Funktion nicht auf.

## 6. Neue Fehler

- Keine gefunden. Geänderte Ansichten gelesen: keine Typfehler gesehen, das Muster `a < b, c > (…)` kommt nicht vor. Die geänderten Rechenteile übersetzen unter Linux.
- `check_strings.py`: „Übersetzungen OK“. Tests zu `smile` und den Antwortsprachen im KI-Dienst: 7 von 7.
- **Verlorene Funktionen:** keine.

## 7. Nicht prüfbar, offen

- **Läufe auf GitHub offen:** 52221500099 (Bau und Tests) und 52221517200 (Bildschirmfotos) standen beim Ansehen in der Warteschlange. Nicht abgewartet.
- **Wartet auf Fotos:** Plan mit der neuen Zeile, auch bei größter Schrift und in allen Sprachen.
- **Nur gerechnete Bilder und angenommene Schätzfehler.** Ob die KI „zu hell“ zuverlässig meldet, zeigen erst echte Fotos. Das Rezept `smile` muss vor dem Hochladen veröffentlicht sein.
