# Restitu: bestanden, aber FM1 offen (0 schwer / 0 mittel / 0 klein)
Unterschied fff81acbb → 7e40d5f3d.
- **FM1 nicht erledigt**: Die Liste hat weiter 7 Klagen, Stand 24.12.2026. Begründung im Commit: das amtliche Register war nicht erreichbar. Kein Baufehler, aber die Aufgabe mit der höchsten Wirkung fehlt noch; der Abgleich mit dem Register muss nachgeholt werden.
- FM2 erfüllt: neue Klagen „Neu in der Liste“ bis zum Öffnen, höchstens 30 Tage; beim ersten Start und nach dem Update ist nichts fälschlich neu. Die freiwillige Erinnerung verspricht nur, was die App kann (sie sieht erst beim Öffnen von „Sammelklagen“ nach). Kein zusätzlicher Abruf beim Start.
- FM3 erfüllt: Belege bleiben nach dem Neustart, gehen mit dem Brief (abwählbar) und in die Sicherung, werden mit der Akte gelöscht; Fotos ohne Aufnahmeort. Das Aufräumen beim Start läuft nur, wenn die Akten lesbar waren. Alte Sicherungen laden. Datenschutzseite und Angaben in der App angepasst.
- Tests prüfen die Wirkung.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht. Texte in 8 Sprachen gelesen, `check_strings.py` ohne Fehler.
