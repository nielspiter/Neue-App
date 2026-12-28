# Zeilenweise (ManuLinea), Runde 3: Lesestelle

**Stand:** Zweig `claude/uebersetzer-leitbild`, Commit `f9a52cc4e499c6056aea79e1e90b912cb74a1519`. Die Änderung selbst ist `851a3dd8cfff92714d69472fc005ca678e8855f7`; danach nur Kommentar, Übergabe und ein weiterer reiner Test.
**Prüfzweig:** `claude/pruef-zeilenweise3`, Commit `31dbf6c7635a951e8ac667c61c1933de297b6962`, gebaut aus 851a3dd8c.
**Läufe:** Bau und App-Tests 52276641819, Ergebnis steht noch aus. Fotosatz 52210946021 (Stand der Runde 2) wartet noch.
**Vorheriger Lauf 52210943241:** 135 von 138 Tests grün, Kern-Tests grün. Die App ist damit erstmals übersetzt.

## Ursache der drei roten Tests
- In allen drei scheiterte zuerst `isComplete`: Nach 60 Sekunden waren die Zeilen auf dem GitHub-Mac noch nicht fertig. Bis dahin hält die App die gemerkte Zeile fest, und das Rollen des Tests (ohne Finger) wurde zurückgenommen.
- Rollen mit dem Finger zählte nach dem Code schon vorher sofort. Der vom Test gemeldete Fehler trifft Finger-Nutzer also nicht.
- Beim Lesen des Codes fiel ein echter Fehler auf: Wer ohne Finger blätterte (VoiceOver), bevor alle Zeilen fertig waren, verlor seine Stelle.

## Geändert
- `Sources/ReadingFollow.swift`: die ganze Entscheidung (halten, freigeben, nachrücken, Zeile melden) ohne Ansicht. `ReadingDesk` führt nur noch aus.
- Beginnt die Seite oben, zählt jedes Rollen sofort. Mit VoiceOver wird die gemerkte Zeile nur einmal angesteuert und dann losgelassen.
- `project.yml`: Die App wird auch in Debug mit `-O` gebaut. Das betrifft Tests und Bildschirmfotos, nicht die Store-Fassung.
- Tests: `ReadingFollowTests` (7) mit den drei roten Fällen in voller Größe. Drei Ansichtstests sind zu einem geworden (Seite 4, lange Zeilen), der auf den Zustand wartet. Er prüft genauer als vorher (genaue Zeile statt ±1, 20 statt 60 Punkte beim Öffnen), aber mit 10 statt 30 Zeilen je Seite.
- `testNoUnsureWordEverLosesItsSign`: auf dem Mac 60 statt 400 Zufallsrunden, unter Linux weiter 400.

## Geprüft
- Linux: 46 Tests ohne Fehler, `check_strings.py` ohne Fehler.
- Gegenprobe: Ohne die Freigabe, ohne die Finger-Regel und ohne mitwandernden Messpunkt scheitert jeweils der passende neue Test. Der dritte Fall fehlte zuerst und kam mit `testMovingAfterGrowthIsNotReading` dazu; dieser Test ist nicht im Lauf 52276641819 enthalten.

## Nicht geprüft
- Die geänderte Ansicht, der Ansichtstest und `-O` sind noch nicht auf einem Mac übersetzt. Ob die Gruppe unter zwei Minuten bleibt, zeigt erst der Lauf.
- Dass `-O` das Freistellen genug beschleunigt, ist eine Annahme. Unter Linux wurde die Spaltentrennung 73-mal schneller, der andere große Test nur 1,75-mal.
- Der VoiceOver-Weg in der Ansicht (`hold`, `begin`) hat keinen eigenen Test, nur die Rechnung dahinter.

## Offen
- Mit Tastatur wird eine gemerkte Zeile weiter festgehalten, bis alle Zeilen fertig sind; nur Seiten, die oben beginnen, sind frei.
- Fällt Rollen genau mit dem Wachsen darüber zusammen und kann die Seite nicht nachrücken (Seitenende), wird die Zeile erst beim nächsten Rollen gemerkt. Aus dem Code gelesen, nicht nachgestellt.
- Vor dem Hochladen: Rezept `zeilenweise` Fassung 3 auf `claude/project-thread-hebc7k` bringen und veröffentlichen, `zeilenweise_uebersetzen` nicht. Kamera und Knopf „Foto drehen“ am Gerät prüfen.
