# Hausrunde (Lapio), Runde 11
Zweig `claude/laufen-leitbild`, Programmstand d63ea7afb, Kopf a69677dc9 (danach nur Fotos). Kern `Packages` unverändert. Pfade ab `Apps/Hausrunde/`. Der Code des vorigen Bau-Chats (70f2676e7, vom Prüfzweig `claude/pruef-hausrunde11`) ist ohne die Prüfzweig-Hilfen übernommen, darauf d63ea7afb. Neue Tests: `Tests/Runde12Tests.swift` (voriger Chat), `Tests/Runde13Tests.swift` (6).

**Endstand:** CI 52125711435 grün, 171 Tests, 0 Fehler, auf genau diesem Programmstand.

**Ursache des roten Tests** (CI 52006930410, `testAbstandAnJedemPunktImAufzeichner`): Fehler im Test, nicht in der App. Rot war nur „A nach B“ auf den letzten Metern. Der Test verlangte bis 4.000 m einen Vorsprung von 40 m, die Strecke ist aber nur 3.900 m lang: Das Bestzeit-Ich steht dort schon im Ziel und kann nicht weiter voraus sein als der Rest des Wegs.
Nachgerechnet mit echtem Swift unter Linux über alle 15 Fälle: Zeitabstand höchstens 0,7 s, Vorsprung höchstens 2,4 m neben dem Soll. Der Test ist jetzt strenger: ohne die Grenze von 4.000 m bis ins Ziel, erlaubt sind 4 m statt 6 m, das Soll am Ziel ist der Rest des Wegs (Rundweg weiter volle 40 m).

| Punkt | Stand | Beleg |
|---|---|---|
| X1 Abstand unterwegs | umgesetzt, Test grün | `Track/Rival.swift` |
| X2, X5 genannter Kilometer an seiner Stelle, ein Stück | umgesetzt, Test grün | `RingMath.swift` |
| X3 später Start, X4 geteilte Karte | umgesetzt, Test grün | `lateStart`, `ShareCard.Facts` |
| Verlauf: Monat und Jahr mit Ringbildern | neu, Test grün | `HistoryView.rounds`: je Hausrunde nur die Läufe dieser Zeit, höchstens drei, dann „+2“; grün nur, wenn die Bestzeit in diese Zeit fiel |
| Ring antippen | neu, Test grün | „Eine Runde“: Tippen oder waagrecht Ziehen wählt den Lauf, statt „zuletzt“ stehen Tag und Abstand; die Zeile öffnet weiter den Lauf. Bild 7g |
| Abstand in jeder Zeile | neu, Test grün | `RouteDetailView.delta`, nur für ganze Runden |
| Verlauf, größte Schrift | neu | Auswahl als Menü, Untertitel nur noch die Zahl der Einheiten |
| Name in der Auswertung, größte Schrift | behoben (auf Bild 17b der Runde 11 angeschnitten) | `SummaryView.newRing` |
| Winzige Runde beim Speicherfehler, kleines iPhone | behoben, Test grün | `RouteResult.place`, Bilder k6g, s6g |

Keine neuen Texte nötig, `check_strings.py` ohne Fehler (8 Sprachen).

| Lauf | Ergebnis |
|---|---|
| voriger Chat: CI 52006930410, Fotos 52006944321 | 165 Tests, 1 rot (siehe oben); Fotos vollständig, nicht übernommen |
| 1: CI 52125711435 (`claude/pruef-hausrunde12`, macos-26-intel) | **171 Tests, 0 Fehler** |
| 1: Fotos 52129890971 | grün, 216 Bilder, ein Mac, 2 Std. 33 Min. |

**Fotos:** 216 = 72 Bilder je 402, 375 und 320 pt, alle aus diesem einen Lauf und auf dem App-Zweig, keine alten dazwischen. Alle auf Bögen angesehen, kein Fehler, der einen neuen Lauf braucht. Neu: 7g „Ein Ring gewählt“; neu im Aussehen: 7b, 7f, 8b, 26, 17b, k6g, s6g.

**Geänderter alter Test:** nur der oben genannte. Keiner entfernt.
**Reste:** Auf 320 pt bei größter Schrift (s17b) schneidet der Knopf den Ring unten an, die Seite rollt (alt). Auf 320 pt wird „Kirchberg-Schleife“ in der Wochenliste gekürzt (s8c, alt). Auf 375 und 320 pt steht „Weitere Runden“ erst nach dem Rollen (frühere Entscheidung). Die Runde beim Speicherfehler (k6g, s6g) ist größer, aber weiter klein, weil der Hinweis den Platz braucht. Nur die letzten Läufe und die Bestzeit haben einen eigenen Ring; ältere lassen sich nur über die Zeile (oder VoiceOver) wählen.
**Nicht geprüft:** echtes iPhone und GPS, VoiceOver und Ziehen auf den Ringen im Betrieb (gerechnet und getestet, nicht mit dem Finger), Übersetzungen durch Muttersprachler.
