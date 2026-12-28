# Hausrunde – Gegenprüfung (6f91a6233 → 73cc3d7d1)
**Bestanden** · schwer 0 / mittel 0 / klein 1
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1, FM2: bestanden. Puls wird nur gelesen und nicht gespeichert, alte Aufnahmen laden, alter Fragebogenstand und altes Wochenziel bleiben gültig, Erlaubnistexte in 8 Sprachen.

## Klein
1. **Wer Apple Health schon vor dem Update eingeschaltet hatte, wird bei eigenen Aufnahmen nie nach dem Puls gefragt.** `requestAccess` läuft nur beim Einschalten (Sources/Views/MeView.swift:121); Sources/Pulse.swift:57-59 zeigt ohne Erlaubnis nichts, der Frage-Knopf kommt nur bei übernommenen Trainings. Ablauf: Health an, Update, Runde mit iPhone aufzeichnen, Uhr getragen → kein Puls, kein Hinweis, obwohl „Ich“ ihn verspricht. Hilft nur Aus- und Einschalten; das steht nirgends.
