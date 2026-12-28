# Menuewahl – Gegenprüfung (027d961c1 → aabfbdce1)
**Bestanden** · schwer 0 / mittel 0 / klein 1
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 (eine Seite sofort auswerten): bestanden, drei Seiten bleiben über „Mehrere Seiten“ möglich.
- FM2 (Karte als PDF): bestanden. Zustimmung und Bezahlseite liegen davor, Abbruch leert die Seiten; Kennwort, leer, kaputt und zu viele Seiten werden gemeldet. „Teilen an“ fehlt weiter; das steht ehrlich in SOLL.md.

## Klein
1. **Zwei Schalter für dasselbe in der Kamera.** „Mehrere Seiten“ der App (Recipe.swift:75-77, 94) und „Weitere Fotos“ des Kerns hinter den Optionen (Packages/PhotoCore/.../CaptureView.swift:336, 395, 628) stehen gleichzeitig bereit. Ablauf: „Weitere Fotos“ an, „Mehrere Seiten“ aus → die Kamera wartet trotzdem (CaptureView.swift:703), obwohl der App-Schalter „aus = sofort auswerten“ zusagt.
