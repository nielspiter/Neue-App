# Hausrunde (Lapio) – Ergebnis Runde 5
- Zweig `claude/laufen-leitbild`, Commit `beeb03e4c`; Kern-Commit e5e4f9f78 übernommen (`6f99fb87c`, nur `Packages/`)
- Bau und Tests des letzten Stands: Lauf 51515629226 grün, 68 Tests, 0 Fehler (Prüfstand `7a58fa460`, macos-26-intel)
- Frühere grüne Läufe: 51350340767 (Stand `950565509`, macos-26), 51433865507 (`748a508ea`), 51457522172 (`ba23a6bae`), 51490238400 (`3072e8206`), je 68 Tests. Zwei Versuche brachen vor dem Bau ab, weil der Mac verloren ging; Tests waren nie rot
- Fotos: 51355395657 (`950565509`), 51434046359 (`748a508ea`), 51457717765 (`ba23a6bae`, normales und kleines iPhone), 51490443016 (`3072e8206`, Bezahlseite), 51515788422 (letzter Stand, Bezahlseite auf beiden Größen). Alle Ansichten mindestens einmal angesehen, seit ihrer letzten Änderung jeweils neu

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 Abkürzung beim zweiten Lauf | umgesetzt | `Sources/Track/RouteFit.swift`, `Library.assign`; Falltabelle Nr. 1, 2, 5, 6 | – |
| P2 Fünfmal gleich abgekürzt | umgesetzt | Falltabelle Nr. 3, 4, 8; Frage statt stiller Änderung, Bild 29 | – |
| P3 Erinnerung vor Testende | umgesetzt, Mitteilung am Gerät ungeprüft | `Sources/TrialReminder.swift`, `PlusView.swift`. Tests `testErinnerungKommtAmAngezeigtenTag`, `testErinnerungFaelltBeiKuendigungUndWechselWeg`; Bilder 10, 23, 25 | Eine Kündigung bemerkt Lapio erst beim nächsten Öffnen der App |
| P4 Gegenrichtung | umgesetzt | `RouteMatcher.isReversed`; Gesamtzeit zählt, Kilometer werden nicht verglichen, ein Satz sagt das | Kein Bild davon |
| P5 Mitternacht | umgesetzt | `Sources/Views/NewDay.swift`. Test `testMitternachtBeginntDieNeueWoche` | Der Test stellt die Uhr, er wartet nicht auf iOS |
| D1 Ringe lesbar | umgesetzt | Bilder 4, 11, 15, 20. Tests `testRingeJeLauf`, `testZeitAmGruenenRing`, `testSatzErklaertDieRinge` | Umlauf des neuen Rings nicht gesehen. Ist an keiner Seite Platz für die Zeit, wird die Runde etwas kleiner |
| D2 Farben abstufen | umgesetzt | Bilder 6, 6b. Test `testAbschnitteFuerDieFarben` | – |
| D3 Satz statt Leerraum | umgesetzt | Bilder 6, 6c, 21. Test `testSatzZurAuswertung` | Einen Bruch nennt der Satz nur, wenn er höchstens 4 Hundertstel danebenliegt, sonst „Am meisten verloren: …“ |
| D4 Größte Schrift | umgesetzt | Bilder 15, 17, 18, 19, dazu k15, k17, k18, k19 auf dem kleinen iPhone | In k15 schneidet die Menüleiste den Startknopf an, er ist nach kurzem Rollen ganz da. In 17 entfällt die Lupe, bis man tippt; sie verdeckte die kleine Runde |
| D5 Wochenbild | umgesetzt | Bilder 8, 26 | – |

**Zusätzlich:** Auf dem kleinen iPhone stehen auf der Bezahlseite beide Tarife ohne Rollen, die Leistungen folgen darunter (Bilder k10, k23).

## Die Regel der Hausrunde (auch in `APP.md`)
1. **Was ist die Runde?** Eine feste Referenzstrecke, Linie und Länge. Sie entsteht aus zwei passenden Läufen, der längere ist die Referenz. Von selbst ändert sie sich nie.
2. **Wann gehört ein Lauf dazu?** Start und Ziel höchstens 150 m daneben, Länge höchstens 10 % anders, je 90 % der Wege übereinander. Auch andersherum.
3. **Wann ist er vergleichbar?** Wenn er an der ganzen Referenz vorbeikommt und selbst nirgends abweicht: kein Stück ab 75 m, das mehr als 40 m danebenliegt, und Start und Ziel liegen zueinander wie bei der Referenz. Dann darf das GPS die Länge um 6 bis 7 % anders messen. Sonst heißt er „kürzer“, „mit Umweg“ oder „andere Strecke“ und ist nie Bestzeit.
4. **Wann entsteht eine neue Runde?** Nur auf Nachfrage. Nach drei gleich anderen Läufen (zwei, solange die Runde erst einmal ganz gelaufen wurde) fragt „Heute“ einmal „Ist das deine neue Runde?“. Ja: eigene Runde mit eigener Bestzeit, die alte bleibt. Nein: Für diese Strecke wird nicht wieder gefragt.
5. **Ältere Daten:** Beim ersten Start wird die längere der ersten beiden Einheiten zur Referenz, alle werden neu gemessen. Nichts wird gelöscht.

## Falltabelle
Alle Fälle laufen als GPS-Spur durch `Library.save` (`Tests/RundenRegelTests.swift`), keine Rundenlänge ist von Hand gesetzt. Die ganze Runde hat 5,0 km.

| Nr. | Läufe | Länge | Bestzeit | Frage? |
|---|---|---|---|---|
| 1 | 5,0 in 25:00, dann 4,5 in 23:15 (Prüfbericht) | 5,0 | 25:00 | nein |
| 2 | 5,0 / 4,8 / 5,0 in 25:00, 24:00, 24:40 (Prüfbericht) | 5,0 | 24:40 | nein |
| 3 | zweimal ganz, dann fünfmal 4,8 in 24:00 | 5,0 | 24:40 | ja |
| 4 | zwei Abkürzungen vor der zweiten ganzen Runde | 5,0 | 24:40 | ja |
| 5 | immer abwechselnd ganz und abgekürzt | 5,0 | 24:40 | ja |
| 6 | erste Aufzeichnung abgekürzt | 5,0 | 25:00 | nein |
| 7 | ein Umweg 5,4 in 24:30 | 5,0 | 24:40 | nein |
| 8 | fünf gleiche Umwege 5,3 | 5,0 | 24:40 | ja |
| 9 | der zweite Lauf war ein Umweg 5,4, danach wieder 5,0 | 5,4 | 27:00 | ja |
| 10 | Gegenrichtung in 24:40 | 5,0 | 24:40 | nein |
| 11 | GPS ±3 % bei ganzen Runden | 5,15 | 24:40 | nein |
| 12 | GPS misst die Abkürzung 3 % zu lang | 5,0 | 25:00 | nein |
| 13 | 130 m vor dem Ende aufgehört | 5,0 | 25:00 | nein |
| 14 | Pause an derselben Stelle | 5,0 | 24:40 | nein |
| 15 | in der Pause 300 m ohne Aufzeichnung weiter | 5,0 | 25:00 | nein |
| 16 | drei verschiedene Abweichungen | 5,0 | 24:40 | nein |

Dazu eigene Tests: Abbruch nach 3 km, Ja, Nein, alte gespeicherte Daten, und einmal der ganze Weg vom Aufzeichner bis zur Bestzeit.

**Grenzen**
- War der zweite Lauf ein Umweg (Nr. 9), steht bis zur Antwort die langsame Zeit der längeren Strecke da. Falsch schnell ist sie nie.
- Eine Abkürzung, die nirgends 40 m neben der Runde liegt, ist vom GPS nicht zu unterscheiden.
- Nach einer Abkürzung oder einem Umweg werden nur die Kilometer davor verglichen.

**Geänderte Tests**
- `testUmwegeUndAbkuerzungenVerfaelschenNichts` ist durch die Falltabelle ersetzt, weil es die geprüfte Rechnung nicht mehr gibt. Alle ihre Fälle sind abgedeckt, „fünfmal gleich“ jetzt mit dem verlangten Ergebnis.
- `testKuerzereRundeIstKeineBestzeit` erwartet keine Bestzeit mehr, wenn es nur Abkürzungen gibt (vorher: „besser als keine“).
- Strichstärken und Zahl der Ringe folgen den neuen Vorgaben D1 und D2.
- Tests vorher 55, jetzt 68.

**Nicht geprüft:** kein Gerät, keine echte GPS-Spur, keine echte Mitteilung und kein echtes Abo. Die Kern-Tests liefen in diesem Lauf nicht mit. VoiceOver und „Bewegung reduzieren“ nur im Quelltext. Die Sprachen fr, es, it, pt, nl nicht als Bild, neue Texte nicht von Muttersprachlern gelesen.
**Offen beim Inhaber:** Feldtest mit echten Runden und einer absichtlichen Abkürzung; Testabo in TestFlight abschließen und kündigen; Apple Health in TestFlight; Ja zum Einreichen.
