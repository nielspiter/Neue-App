# Fangbuch – Gegenprüfung (3c4d5a3e3 → 0af95df05)
**Bestanden** · schwer 0 / mittel 0 / klein 2
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 („Von Hand eintragen“ auf der Fehlerseite): bestanden. Foto, Fangzeit und Notiz gehen mit, die Art wird nie vorbelegt, Abbruch führt zurück, der Gratis-Zähler bleibt unberührt.
- FM2 (nach dem ersten Foto auswerten): bestanden (Recipe.swift:133), siehe Mangel 2.

## Klein
1. **Falsche Fangzeit und falscher Ort bei spätem Eintrag.** Zeit und „hier“ gelten ab dem Antippen, nicht ab der Aufnahme (Views/RootView.swift:103-109, Views/ManualEntryView.swift:20-24, 334-337). Ablauf: Foto am See ohne Netz, Fehlerseite bleibt offen, erst zuhause „Von Hand eintragen“ und speichern → Fangzeit vom Abend, Standort und Wetter von zuhause. Das Datum ist änderbar, aber nichts weist auf den falschen Ort hin.
2. **Das zweite Foto (Maßband) ist kaum noch zu finden.** Nach dem ersten Foto wird sofort ausgewertet; `ExtraShot` Maßband/Detail (Recipe.swift:128-129) erreicht nur, wer vorher in den Optionen „Weitere Fotos“ einschaltet. Kein Tipp nennt den Knopf (Recipe.swift:124). Ablauf: Fisch ohne Maßband fotografiert → das Maßband-Foto wird nicht mehr angeboten, keine Länge; Länge von Hand geht weiter.
