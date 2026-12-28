# Pendelplan: bestanden (0 schwer / 0 mittel / 0 klein)
Unterschied cbd6072af → 80262e2d1.
- FM1 erfüllt: Mitteilung am Vorabend, auch für Termine aus Elternbriefen; Titel und in der App bekannte Namen bleiben weg, auch bei „Was mitgeht“. Löschen oder Ändern plant neu; höchstens 20 + 20 Mitteilungen (iOS erlaubt 64).
- FM2 erfüllt: mit Uhrzeit, ganztägig und mehrtägig richtig geschrieben (Ende = Tag danach); Notiz und Mitgabe stehen nicht darin, der Text zum Teilen nennt die Termine.
- FM3 erfüllt: einzelner Tag und „alle folgenden“ löschbar, eine Änderung lässt frühere Tage stehen, alte Daten laden.
- FM4 nicht gebaut (braucht den Inhaber).
- Die Zeilen, die in `MeScreen.swift` fehlen, sind nach `ReminderToggle` umgezogen; weggefallen ist nichts. Tests prüfen die Wirkung.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht. Texte in 8 Sprachen gelesen, `check_strings.py` ohne Fehler.
