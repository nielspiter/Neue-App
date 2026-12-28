# Hausakte: bestanden (0 schwer / 0 mittel / 2 klein)
Unterschied f34627a3e → 7393c7a07.
- FM1 erfüllt: Datei über „Teilen“, die App-Sperre wartet, Gratis-Grenze gilt, Kopie im Eingang wird geräumt.
- FM2 erfüllt: Abbruch oder Fehler lässt das Original, die vorherige Fassung ist zurückholbar, Frist bleibt, alte Daten laden.
- FM3 erfüllt: A4, Karte 85,6 mm breit.
- Tests prüfen die Wirkung, keiner abgeschwächt.

## Mängel
1. **klein**: Eine geteilte Datei schließt das offene Papier (`Sources/HausakteApp.swift:146`, geschützt ist nur `isEditingPages`). Ablauf: Frist oder Namen gerade eingeben, in einer anderen App eine Datei an Hausakte teilen → die nicht gesicherte Eingabe ist weg.
2. **klein**: `isFree` (`Sources/Views/RootView.swift:177`) kennt nicht alle Blätter (Notfall, Export, Fristen). Der Laufzettel erscheint dann erst nach dem Schließen; bis dahin gibt es keinen Hinweis. Die Seiten sind gesichert.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht. Texte in 8 Sprachen gelesen, `check_strings.py` ohne Fehler.
