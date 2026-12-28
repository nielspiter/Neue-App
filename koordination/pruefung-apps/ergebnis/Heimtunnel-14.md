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

---

# Nachtrag: Nachbesserung P1 bis P3 (28.12.)

- **Stand:** App-Zweig `claude/vpn-leitbild`, ee06e9e9b65607ff210bef6f0f74fc6247e50e04.
- **Prüfzweig:** `claude/pruef-heimtunnel16`, 0daca8a5538ed865524282b74444c4cf98fdcd92. **CI 52275426289, bei der Übergabe in der Warteschlange, Ergebnis offen.**
- **Alter Lauf 52266789753:** abgebrochen, sein App-Bau hatte nicht begonnen.
- **Fotos 52267037203** laufen weiter, am Stand vor dieser Nachbesserung (f1baf69b9). An Aufbau und Texten hat sich nichts geändert, nur wann ein Satz erscheint.
- **Hier geprüft:** Swift-Syntax aller Dateien; `TunnelController` und `TunnelBedienung` im Linux-Nachbau des Prüfers, alter Stand gegen neuen. Das iOS-Verhalten darin ist ein Modell. Die neuen Tests selbst sind noch nicht gelaufen.

| Punkt | Änderung | Nachbau alt → neu | Test (`Runde14Tests`) |
|---|---|---|---|
| P1 | Eine andere Einrichtung gilt erst, wenn sie fertig gelesen ist (beim Schreiben und beim Lesen). Teilen sich altes und neues Zuhause den einen iOS-Platz, bleibt ein neuer Tunnel so lange ohne Namen | „Wählen nach Fehlversuch“ Hof → Eltern: falscher Name 11 von 12 → 0; „Löschen abgelehnt“ Hof → Eltern: ohne Namen 10 von 12 → 0; übrige Paare 0 → 0 | `testSelbstVerbundenerTunnelBekommtNieDenAltenNamen`, `testWechselInIOSBekommtBeimLesenNichtDenAltenNamen` |
| P2 | Wer während eines bloßen Versuchs ein anderes Zuhause wählt, gibt es iOS sofort. Führt der Auto-Schutz trotzdem noch woanders hin, steht weder „startet gleich“ noch „versucht es weiter“ da. Nach dem Löschen zählen die Fehler des übrigen Zuhauses wieder | „startet gleich“ dauerhaft → Fehler des gewählten Zuhauses | `testWahlWaehrendEinesVersuchsGibtIOSDasNeueZiel`, `testStartetGleichNurZumGewaehltenZuhause`, `testNachDemLoeschenZaehltDerFehlerDesUebrigen` |
| P3 | Der Neubeginn ist ein Vorgang; „Trennen“ davor oder währenddessen verhindert den Start | nach 5, 20, 60 ms wieder verbunden → getrennt | `testTrennenWaehrendDesNeubeginnsBleibtGetrennt` |
| Testlücke | Lehnt iOS alles ab, bleiben Pause und ihr Ende | | `testAbgelehntesLoeschenLaesstNichtDasAlteStehen`, erweitert |

## Die 2 von 1.215 Lagen zur Notbremse
- **Derselbe Startwert ging nicht:** Der Zufallslauf des Prüfers hatte keinen festen Startwert. Ich habe stattdessen den gemeldeten Ablauf mit allen 16 verdeckten Möglichkeiten nachgestellt (Notbremse an/aus, iOS nimmt Löschen und Schreiben an oder nicht).
- **Ergebnis:** Am alten Stand weichen 2 von 16 ab, **der Fehler lag in der App**. War das einzige Zuhause gelöscht und tippte jemand danach „Trennen“, schrieb die App die gelöschte Einrichtung aus dem Speicher an iOS zurück, samt Notbremse. iOS hatte sie also **an**, die App sagte nichts davon. Still aus war sie in keiner der 16 Lagen.
- **Behoben:** Nach dem Löschen liest die App neu, und ohne eingerichtetes Zuhause schreibt „Trennen“ nichts. Danach 0 von 16. Test: `testTrennenLegtKeinGeloeschtesZuhauseWiederAn`.
- **Zufallsläufe neu, jetzt mit festem Startwert 1 bis 6:** 7.237 Lagen, kein falsches Ziel, keine Abweichung der Notbremse. Alter Stand mit Startwert 1: 1 falsches Ziel in 1.196 Lagen.
- **Annahme:** Dass iOS eine gelöschte Einrichtung beim Schreiben wieder anlegt, ist Verhalten des Modells, am Gerät nicht geprüft. Die Behebung schadet nicht, falls es anders ist.

## Wo ein Name steht
- **Start, WLAN-Prüfung, Zuhause:** aus dem Ziel des laufenden Tunnels; ist es nicht belegt, steht kein Name da, jetzt auch beim Trennen.
- **Tagebuch:** aus der Uhr der Verbindung, die denselben belegten Wert bekommt; unbelegt bleibt der Eintrag ohne Namen.
- **Hinweis „Der Auto-Schutz führt noch zu …“:** nennt die Einrichtung bei iOS, nicht den Tunnel.
- **Mitteilungen** nennen keinen Zuhause-Namen. **Ein Widget** gibt es in der App nicht.

## Entscheidungen
- Die Lösung des Prüfers (Name gleich nach dem Speichern setzen) ist durch die strengere ersetzt: Zwischen Speichern und Rückmeldung bliebe sonst eine kleine Lücke.
- Folge von P2: Ein von Hand begonnener Versuch zum alten Zuhause endet, wenn man ein anderes wählt (nur mit Auto-Schutz). Greift der Auto-Schutz in diesem Netz nicht, muss man danach selbst auf „Nach Hause tunneln“ tippen.

## Offen
- CI 52275426289 und die Fotos. Am Gerät: Reihenfolge bei P1, Verhalten von iOS nach dem Löschen.
