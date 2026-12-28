# Schaltpult – Gegenprüfung (08d41bd32 → 7f1136967)
**Bestanden** · schwer 0 / mittel 0 / klein 1
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (Zurück/Vor): bestanden, siehe Mangel 1. Tests senden an Attrappen für LG und Roku; Samsung und Sony nur über die Befehlstabelle geprüft.
- FM2 (Markenfrage weg): bestanden. Suche nach allen Marken, Typenschild und „Marke selbst wählen“ bleiben.

## Klein
1. **Spultasten sind beim Öffnen oft verdeckt.** Sie erscheinen nur bei geschlossener iPhone-Tastatur (Sources/Views/KeyboardView.swift:35, :66). Ablauf: bei Samsung, LG oder Roku die Tastatur-Seite öffnen → Tastatur ist schon offen; außer mit Pausetaste auf höheren Bildschirmen muss man sie erst schließen.
