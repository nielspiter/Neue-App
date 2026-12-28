# Wortlaut: bestanden (0 schwer / 0 mittel / 1 klein)
Unterschied 17f311ee1 → 747dba05d.
- FM1 (Tonaufnahme übernehmen) erfüllt: alles bis zum Schluss in der Zwischenablage, Abbruch lässt nichts zurück, Original bleibt, zählt am Tag der Übernahme, mitten defekte Dateien werden abgelehnt statt gekürzt.
- FM2 (Kurzbefehl, Widget, Live-Anzeige) erfüllt: derselbe Weg wie der Knopf (Gratis-Grenze, dann Einverständnis), ein Wunsch verfällt nach 60 Sekunden, kein Gesprächstext auf dem Sperrbildschirm.
- FM3 (kürzerer Einstieg) erfüllt: Das Einverständnis vor der Aufnahme bleibt. Die Zusage „nichts wird übertragen“ steht weiter in den iOS-Fragen (`InfoPlist.strings`, alle Sprachen).
- Vor dem Bauen: Die Erweiterung braucht eine eigene App-Kennung bei Apple (Inhaber).

## Mängel
1. **klein**: Wird die App während der Übernahme beendet, geht der Auftrag still verloren. Beleg: `Sources/AudioImport.swift:12` (`files` nur im Arbeitsspeicher), `:34-43` (die Kopie im Eingang wird nach einem Tag gelöscht, aber nie wieder angeboten). Ablauf: Datei teilen, App beenden, neu öffnen → kein Gespräch, kein Hinweis. Das Original bleibt unberührt.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht. Texte in 8 Sprachen gelesen, `check_strings.py` ohne Fehler.
