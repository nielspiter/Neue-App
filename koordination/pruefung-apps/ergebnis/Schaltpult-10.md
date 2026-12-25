# Schaltpult (Zapuno) – Ergebnis 10
- Zweig `claude/fernbedienung-leitbild`, Kopf **0be5a8fd4**. Programmstand: **3fa2ac553**, danach nur Fotos.
- **Kern (`Packages/`) und Proxy: nicht geändert.** Es brauchte keine Erweiterung.
- **Tests:** Lauf 51800772719, Prüfstand 5dc991f83: 168 Tests, 0 Fehler, 1 übersprungen (`testLoeschenNimmtVerwaisteSchluessel`, kein Schlüsselbund). **Grün erst im zweiten Anlauf desselben Stands**, siehe unten.
- **Fotos:** Lauf 51800901806, derselbe Prüfstand, 180 Bilder. Alle in Übersichten angesehen, die betroffenen groß und neben dem Entwurf. Keine Namen veraltet, 15 neu.
- Der Prüfstand weicht wie in Runde 9 nur in `ci.yml`, `screenshots.yml`, `aktive_apps.txt` und `screenshots.sh` ab.

## Durchgänge (vier von vier verbraucht)
1. 51722287143, 28548b8bb: erster Anlauf ohne Ergebnis (Mac hing beim Einrichten), neu gestartet: 166 grün. Fotos 51722594465.
2. 51756077745, a2ccd761f: 166 grün. Fotos 51756218674. Bild 11a stand noch beim Lesen, darum Durchgang 3.
3. 51800772719, 5dc991f83: 167 von 168 grün, **rot `testNeuKoppelnUebergehtDenSchluessel`** (25 s keine Antwort vom nachgebauten Fernseher, „timeout“).
4. Derselbe Lauf, derselbe Stand, neu gestartet: 168 grün.

Zu 3: Der Code der LG-Verbindung ist seit Runde 9 unverändert, in 1, 2 und 4 war der Test grün. Das spricht für einen stockenden Mac wie bei `testAbrissNachDemSenden`, **bewiesen ist es nicht**. Der Test benutzt „localhost“; 127.0.0.1 wäre der nächste Versuch.

T = Test, F = Foto, Q = nur am Quelltext.

| Aufgabe | Stand | Beleg |
|---|---|---|
| 1 Kamera | umgesetzt | Eigene Seite `LabelCameraView`/`LabelCamera`. Fernseher 16:10 als weiße Linie mit Beinchen, innen kein Text, außen 60 % dunkel. Ein Satz, darunter „Schild nicht erreichbar?“, unten „Foto geht an OpenAI · Einzelheiten“; beide öffnen ein Blatt mit vollem Wortlaut. T `testKameraRahmen`, `testKameraSaetzePassen`, `testKameraBlaetterSagenAlles`; F 30a–30k |
| 2 Suche | umgesetzt | „Fernseher wird gesucht“ / „Bitte schalten Sie ihn ein.“, kein Knopf; die drei Zeilen bleiben, danach „Nochmal suchen“. T `testSuchTitelPasst`; F 05, 26, 56, 85, 94 |
| 3 Große Tasten | umgesetzt | Fernseher mittig zwischen Titel und gelber Taste. Kleine iPhones: Dort steht darunter jetzt der Name statt einer Lücke. T `testTafelFernseherSitztMittig`; F 02, 22f, 36, 37, 52, 65, 92 |
| 4 Tastatur | umgesetzt | Titel, Feld mit Zeichen, Pfeile wie auf dem Pult; Plus und Minus auf Höhe der Pfeile. T `testTippenUndWischenPasst`; F 13, 43, 57, 86, 86c, 93b |
| 5 Ausgeschaltet | umgesetzt | „Stumm“ weg, Satz an seinem Platz, auch auf kleinen iPhones. T `testEinschaltSatzPasst`; F 22a, 22c, 22g, 50a, 82b, 82j |
| 6 Ton-Säule | umgesetzt | Füllung = gemeldete Lautstärke; stumm, aus oder ohne Wert leer. Im Fernseher Lautsprecher statt zweiter „18“. Kontrast rechnerisch rund 12,7 : 1 hell, 6 : 1 dunkel. Plus, Minus und Senderpfeile 12 pt nach innen, damit Minus bei 18 nicht auf der Kante liegt. T `testTonSaeuleIstDerPegel`, Kontrast-Test; F 20, 21, 21b, 35a, 90, 90b |
| 7 Adresse | umgesetzt | Eigene Ziffern-Tastatur mit Punkt; Einfügen und Komma → Punkt gehen weiter. T `testAdresseMitPunkttaste`; F 28, 28a, 94a |
| T1 | umgesetzt | Ohne Meldung „Ton ein / aus“ auf Tafel **und** Pult; VoiceOver liest dann die Aufschrift. T; F 21b, 21c |
| T2 | umgesetzt | „Die Verbindung steht. Ob der Fernseher an ist, verrät er nicht.“ T `testPruefenOhneAuskunftBehauptetNichts`; kein Foto |
| T3 | gelöst | Keine Schriftgrenze mehr; nur die Texte auf dem Kamerabild haben eigene Größen (Q) |
| T4, T5 | umgesetzt | T `testTasteAmAusgeschaltetenBeispiel`, `testSchlossHinweisZaehltAbDemLetztenTipp` |
| Fehlermeldung | umgesetzt | `testAbrissNachDemSenden` nennt `lastError`, `said` und die empfangenen Anfragen |

**Weg der Kamera:** Keine App des Hauses hat eine passende eigene Kamera (Haltungscheck nutzt die von iOS; auf den drei genannten Zweigen nur dieselbe). Zapuno nimmt das Foto auf und gibt es über `presetImages` und `handOff` an den Kern. Zustimmung, Versand und Gratis-Zählung bleiben dort. T `testFotoWirdAusgewertetUndGezaehlt` (genau eine Prüfung), `testGescheitertKostetNichts`; F 11a.

## Funktionen: 36bb7a1e4 gegen jetzt
Am Quelltext abgeglichen: alle 24 Tastenbefehle und alle 62 Wege zwischen den Seiten sind noch da.

| Bereich | Vorher | Jetzt |
|---|---|---|
| Kamera | Schließen, gratis übrig, Blitz, vorn/hinten, Zoom, Scharfstellen, Mediathek, Auslöser | alle da; Blitz nur, wo es ihn gibt |
| Foto danach | dunkel/unscharf mit „Trotzdem“, Warten mit Abbrechen, Fehler mit Wiederholen, Weitermachen nach App-Wechsel | alle da, jetzt im Zapuno-Aussehen und in voller Schriftgröße |
| Kamera verboten oder keine da | Satz, Einstellungen, Mediathek | gleich |
| Ergebnis, Bezahlseite nach 3 Prüfungen | da | gleich |
| Suche | Jederzeit neu starten mit „Jetzt ist er an“ | **entfällt wie bestellt**, erst nach dem Ende „Nochmal suchen“; steht die Suche still, beginnt sie von selbst |
| Pult, Ziffern, Farbtasten, Schieben, Festhalten | da | gleich |
| „Stumm“ am ausgeschalteten LG/Philips | tippbar, ohne Nutzen | ausgeblendet, wie bestellt |
| Tafel, Schloss, Lieblingssender | da | gleich |
| Tastatur, Wischen, Senden | da | gleich |
| Adresse, Koppeln, Geräte, Apps, Prüfen, Ich, Begrüßung | da | gleich |

## Texte
17 neue Schlüssel, davon 7 bisherige Kern-Sätze (Fehler, schwache Fotos, „Noch 3 gratis“) nun in der Höflichkeitsform; 3 Texte geändert, 3 entfernt. Alles in 8 Sprachen, `check_strings.py` sauber.

## Tests
154 → 168: 14 neue, keiner entfernt. Absichtlich geändert:
- `testEinschaltSatzPasst`: prüft den neuen Platz auf 7 Bildschirmgrößen statt der alten Maße (Aufgabe 5).
- `testAlleSaetzeSindDa`: ohne den Komma-Satz (Aufgabe 7).
- Tests für „Ton einschalten“ prüfen auch „Ton ein / aus“; `testKernSprichtDieGewaehlteSprache` führt `capture.freeLeft` nun als eigenen Text.

## Nicht geprüft
- **Echte Kamera:** Livebild, Auslösen, Blitz, Zoom, Scharfstellen, Kamerawechsel. Der Simulator hat keine; Fotos zeigen ein Beispielbild. Vor dem Einreichen am iPhone ausprobieren, auch ob ein echtes Schild im Rahmen scharf wird.
- Echte Auswertung über den Dienst: getestet nur mit dem Beispiel-Ergebnis.
- Tippen, Festhalten und Einfügen auf der neuen Adress-Tastatur; Bewegungen; VoiceOver; echte Fernseher; echter Kauf.
- Neue Übersetzungen nicht von Muttersprachlern gelesen.
- Ob die Prüfer jetzt eine 9 geben, ist offen.

Entwürfe: `/tmp/claude-0/s/817574311366/scratchpad/entwurf7/Schaltpult/` (K, S, T, W, A, P). Fotos: `/tmp/claude-0/s/817574311366/scratchpad/bau/r10/l3/`.
