# Schaltpult (Zapuno) – Ergebnis 15
- Zweig `claude/fernbedienung-leitbild`, Stand dieses Laufs **318be945a** (Vorgänger d2dbd706a). Kern und Proxy nicht geändert. Fortgesetzt in `Schaltpult-16.md`.
- **Tests** (`pruef-schaltpult16`, a3d613e43): Lauf 52120149211 grün im ersten Anlauf, **233 Tests, 0 Fehler, 1 übersprungen** (welcher, habe ich im Protokoll nicht gesucht). Intel-Mac. Kern-Tests liefen nicht mit.
- **Fotos:** Lauf 52125748985 ohne Ergebnis. Ich habe ihn abgebrochen, als sein Foto-Teil noch in der Schlange stand; der Abbruch griff erst um 17:18 Uhr (UTC), da lief er schon 79 Minuten am Mac. **Zu diesem Stand gibt es keine Bilder.**
- Die Nachprüfung dieses Stands fand Z1 bis Z8, siehe `Schaltpult-16.md`.

T = Test, Q = am Quelltext gegengelesen. Fotos siehe Ergebnis 16.

| Punkt | Stand | Beleg |
|---|---|---|
| **Y1** Namen beim gewöhnlichen Zappen | umgesetzt, nicht an echten Geräten | Vor dem Umschalten fragt Zapuno nach dem laufenden Sender. T `testNamenBeimGewoehnlichenZappen`, `testTasteWartetNichtAufDenNamen` |
| **Y2** falsche Namen bei langsamen Fernsehern | umgesetzt, Rest in Z4 | T `testSchnellesZappenMerktKeinenZwischensender`, `testAlteFernbedienungUndSehrLangsam` |
| **Y3** „Nicht erkannt“ mit „Woran erkannt“ | umgesetzt | Heißt dort „Was zu sehen war“, ohne Sicherheitsstufe. T `testNichtErkanntSagtNichtWoran` |
| **E1** Pause auf dem Pult | umgesetzt | Läuft eine von Zapuno gestartete App, steht „Pause“ oder „Abspielen“ an der Stelle von „Ziffern“ (Roku: „Info“). Nur Befehle, die die Marke hat. Ziffern und Info liegen so lange auf der Seite „Tastatur“. T `testPauseSolangeEineAppLaeuft` |
| **E2** Stumm in „Große Tasten“ | umgesetzt | Gleicher Platz und gleiche Größe wie „Ton einschalten“. T `testTonUndHinweiseAufDerTafel` |
| **E3** Typenschild sagt zuerst, ob es passt | halb, Rest in Z1, Z2, Z6 | T `testUrteilNurWennGelesen` |
| **E4** gleicher Name auf Taste und Hinweis | umgesetzt | Beim Halten läuft eine Linie, das Wort bleibt. T in 8 Sprachen |
| **E5** Abstände, Hinweis, Kaufknopf | umgesetzt | T Maß-Tests, `testKaufknopfHaeltAbstand`, `testEinschaltSatzPasst` |
| **E6** „Tastatur“ überall | umgesetzt | T `testTippenUndWischenPasst` |
| **„On / Off“** | umgesetzt | Übersetzt; neben langen Namen nur das Zeichen, VoiceOver sagt es ganz |
| **Foto-Ablauf** | umgesetzt, Beleg in Ergebnis 16 | In Bildschirmfotos steht jede Bewegung sofort an ihrem Ende. Das Skript wartet auf vier gleiche Bilder (bis 15 s) und meldet, wenn die Ansicht nicht ruhig wird |

## Zu wissen
- Pause erscheint nur bei Apps, die Zapuno selbst gestartet hat. Was mit der alten Fernbedienung gestartet wurde, erfährt es nicht.
- Keine Entscheidung des Inhabers widersprach einer Aufgabe.
- Geänderte Tests: Die Listen der Senderantworten haben einen Eintrag mehr, weil jetzt einmal vorher gefragt wird. Maß-Tests folgen dem neuen Aufbau.

## Nicht geprüft
Echte Fernseher, echte KI-Auswertung, VoiceOver, Wischgesten, echter Kauf. Übersetzungen nicht von Muttersprachlern gelesen.
