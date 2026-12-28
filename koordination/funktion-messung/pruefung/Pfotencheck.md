# Pfotencheck: bestanden (0 schwer / 0 mittel / 0 klein)
Unterschied 047d3c3ca → 3693c67d1 und 69234c27b.
- FM1 erfüllt: nur noch Tierart und Alter, rechnerisch 14 Antippen. Das Datum der letzten Vorsorge ist über Akte, „Nächste Vorsorge“ eintragbar, auch bei einem neuen Tier ohne Check. Ohne Datum behauptet die App keinen Termin und fragt per Mitteilung nach (`Sources/CareReminders.swift:70`). Warnzeichen und Notfallregeln unberührt.
- Alte Antworten: Sorgen-Bereiche gelten weiter; die alte Vorsorge-Antwort wandert nicht zum nächsten Tier.
- Bericht (`Sources/Views/PetReport.swift`): nimmt die Tierart jetzt aus dem Bericht, passt.
- Verwiesene Beschriftungen („Akte“, „Nächste Vorsorge“) stimmen in allen 8 Sprachen.
Keine Mängel.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht.
