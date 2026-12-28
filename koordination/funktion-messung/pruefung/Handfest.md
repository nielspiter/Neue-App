# Handfest – Gegenprüfung (e11a6f4a6 → 479672eb9)

**Bestanden** · schwer 0 / mittel 0 / klein 2

Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (Sichern/Einlesen): bestanden. Prüfsumme und Fassung werden geprüft, Vorhandenes nie überschrieben, Rechnungsnummern nie doppelt, bei Schreibfehler alles zurück; Unverschlüsseltes und Fehlendes wird genannt.
- FM2 (Seite „Ihr Betrieb“ weg): bestanden.
- FM3 (Gewerk erst beim ersten „Aus Foto“): bestanden, zwei kleine Mängel.

Mängel
- klein: Update mitten im Fragebogen. Früher Gewerk, Kleinunternehmer, Kunden; jetzt Kleinunternehmer, Kunden (`Sources/Recipe.swift:151-161`). Der Kern merkt sich die Nummer der Frage. Wer bei „Kleinunternehmer“ (Nummer 1) aufhörte, landet nach dem Update bei „Kunden“; § 19 wird nicht gesetzt (`Recipe.swift:175`), Rechnungen weisen Umsatzsteuer aus, bis es unter „Mehr“ geändert wird. Zurück-Taste ist da; selten.
- klein: `docs/handfest/privacy.html:9` sagt weiter „das Gewerk aus dem Fragebogen“; gefragt wird jetzt vor dem ersten Foto.
