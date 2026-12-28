# Heimtunnel (Homevia), Lauf 14 (28.12.)

- **Stand:** App-Zweig `claude/vpn-leitbild`, dd5a29d99ccdfe4eb00682f7fe074a85b5bf2ac3 (darin auch der Fotosatz von Lauf 13, 238 Bilder, noch mit dem alten Aussehen).
- **Prüfzweig:** `claude/pruef-heimtunnel15`, f1baf69b93b76a1ae647bcead1fb873e128179a3.
- **Prüflauf:** CI 52266789753 (bei Übergabe in der Warteschlange), Fotos 52267037203 (läuft; 242 Motive, davon 4 neu in 320 Breite: x1, x2, x12, x12b). **Ergebnisse lagen bei der Übergabe nicht vor.** Hier geprüft: Swift-Syntax aller Dateien, Übersetzungen in 8 Sprachen, die Umbruchregel für Namen mit genäherten Schriftbreiten. Der volle Bau und alle Tests laufen erst in der CI.

## Funktion (alle Tests in `Tests/Runde14Tests.swift`)
| Punkt | Änderung | Test |
|---|---|---|
| O2 | „Zugang prüfen“ öffnet bei unbekannter Adresse die Adresse, sonst Konto und Kennwort, bei WireGuard die gelesenen Angaben | `testZugangPruefenOeffnetDieSeiteMitDemFehler` |
| O1 | Wird während „Verbindet …“ ein anderes Zuhause gewählt, erscheint der Fehler des alten Versuchs dort nicht | `testFehlerEinesLaufendenVersuchsBleibtBeiSeinemZuhause` |
| O3 | Nimmt iOS einen neuen Zugang erst später an, verbindet der noch zur alten Adresse stehende Tunnel neu | `testNachgeschriebenerZugangGiltAuchFuerDenStehendenTunnel` |
| O4 | Lehnt iOS das Löschen ab, kommt trotzdem das nächste Zuhause an die Stelle, die Pause bleibt; geht auch das nicht, steht der Fehler da | `testAbgelehntesLoeschenLaesstNichtDasAlteStehen` |

## Design
| Punkt | Änderung | Test |
|---|---|---|
| E1 | Größte Schrift: Erklärsatz der Frage entfällt auf allen Größen (VoiceOver liest ihn bei „Ja“), 16 pt Luft unter der Wegzeile | `testGroessteSchriftZeigtWegUndWeitereZuhause` |
| E2 | Unter der Röhre eine Regel für WLAN und Ziel: höchstens zwei Zeilen, Umbruch am Leerzeichen, bei langen Namen nach „-“ und „_“; passt es nicht, fehlt das Ende. Reicht der Platz nicht, entfällt das Wort „iPhone“, der Name beginnt links. In Fließtext und Listen gelten dieselben Fugen; ein einzelnes Wort ohne Fuge, das breiter als die Zeile ist, trennt iOS dort weiterhin selbst | `testLangerWLANNameStehtGanzUnterDerRoehre`, `testLangeNamenBrechenNieImWort` |
| E3 | Hinweissatz weg (auch in den Texten), „Als Ziel“ an jeder wählbaren Zeile; größte Schrift auf kleinem iPhone: Bild 72 statt 112 pt, Abstand 24 statt 44 pt | `testGroessteSchriftZeigtWegUndWeitereZuhause` (Regel und Maß, nicht das Bild) |
| E4 | Unter der roten Zeile: „Bank und E-Mail noch nicht öffnen.“, bei ausbleibender Antwort dazu „Ist dein Router an?“ | `testRatUndKnopfPassenZusammen` |
| E5 | Frage zuerst, darunter „Etwa 3 Minuten, am besten zu Hause.“ | nur Länge des Hinweises geprüft; **die Reihenfolge hat keinen Test**, sie ist nur auf den Fotos 4a, 10s, k10s zu sehen |
| E6 | Startet der Tunnel von selbst, heißt der Knopf „Nicht warten, jetzt verbinden“; in der WLAN-Prüfung steht „startet gleich von selbst“ jetzt darüber | `testRatUndKnopfPassenZusammen` |

## Geänderte vorhandene Tests
- `Runde11Tests.testLangeNamenVerlierenNurDieMitte` verlangte die Auslassung in der Mitte, die E2 verbietet. Ersetzt durch `testLangeNamenBrechenNieImWort` (mehr Namen, alle Breiten von 90 bis 300).
- `Runde14Tests.testLoeschenInDerPauseLaesstDiePauseStehen`: der Teil, der bei abgelehntem Löschen das alte Zuhause erwartete, ist entfernt, weil O4 das Gegenteil verlangt. Den Fall prüft jetzt der neue Test zu O4.

## Entscheidungen
- Der Satz zur Bank bleibt „erst öffnen, wenn der Tunnel steht“; die schwächere Fassung aus Bericht B ist nicht übernommen.
- In der WLAN-Prüfung hält die Seite im offenen WLAN Platz für den Rat frei, damit die Liste beim Wechsel nicht springt (nicht bei größter Schrift).
- 320 Breite: Rat in kleinerer Schrift und engere Abstände, damit nichts unter dem Knopf liegt.

## Offen
- Ergebnis von CI und Fotos; die neuen Bilder hat noch niemand angesehen. Besonders: 10i, 12, k12, x12, 3, 3b, k10m, x3b, 2b, x2b, 4a, 1, 2.
- Schwarze Streifen auf k10h, k12 und x1h im Satz 13 halte ich für Aufnahmefehler des Simulators; am neuen Satz gegenprüfen.
- Am Gerät ungeprüft.
- Nur von einem Prüfer genannt, nicht beauftragt, nicht geändert: Text der Notbremse, Pause, Bezahlseite, Titel „Offenes WLAN“, „…“ im verdeckten Schlüssel (x4d3, 320 Breite mit Tastatur).
