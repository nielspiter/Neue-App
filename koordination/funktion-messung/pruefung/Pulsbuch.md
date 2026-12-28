# Pulsbuch – Gegenprüfung (fe37a0d05 → 915941260)

**Bestanden** · schwer 0 / mittel 0 / klein 1

Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (Medikamentenliste je Person): bestanden, ein kleiner Mangel. Steht oben im PDF der richtigen Person, nicht in der Tabelle; Entfernen der Person und „Alle Daten löschen“ nehmen sie mit; alte Daten laden. Keine Deutung, keine Empfehlung; Hinweise und Datenschutz-Texte sind angepasst. Tests prüfen PDF-Text, Speicher und Löschen.

Mängel
- klein: Polnisch: Das Namensfeld des Medikaments und die Spalte im PDF heißen „Imię i nazwisko“ (Vor- und Nachname einer Person), weil `report.name` mitbenutzt wird (`Sources/Views/MeView.swift:730`, `Sources/Report.swift:93`, `Resources/pl.lproj/Localizable.strings:228`). Die übrigen Sprachen passen („Name“, „Nom“, „Nombre“ …).
