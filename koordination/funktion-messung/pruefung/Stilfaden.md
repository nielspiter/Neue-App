# Stilfaden: bestanden (0 schwer / 0 mittel / 1 klein)
Unterschied 60259f15b → 67fa4d4ea.
- FM1 in der Wirkung erfüllt: „Outfit prüfen“ steht bei leerem Schrank direkt auf „Heute“ und öffnet denselben Weg wie das Plus-Menü (`Sources/Views/RootView.swift`, `start`), auch mit dem Hinweis, wenn kein Dienst da ist. „Zum Schrank“ und „Teil fotografieren“ bleiben.
- FM2 erfüllt: vier Fragen, Bilanz-Ziel 12 als Vorgabe, alte Antworten (8 oder 20) gelten weiter. Die Frage war die letzte, ein Update überspringt nichts.

## Mängel
1. **klein**: Die Abnahme von FM1 verlangt einen UI-Test. Vorhanden ist nur ein Test der Knopfliste und Beschriftung (`Tests/StilfadenTests.swift`, `testEmptyTodayOffersTheCheck`); dass der Knopf die Aufnahme öffnet, prüft kein Test. Die App hat keinen Ordner für UI-Tests.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht.
