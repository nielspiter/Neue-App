# Formwerk – Gegenprüfung (45ae70790 → 1cda4342e)
**Bestanden für FM2; FM1 ist nicht enthalten** · schwer 0 / mittel 0 / klein 1
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1 („Jetzt auswerten“ beim gespeicherten Check-in): gebaut und mit 1cda4342e zurückgenommen, weil sonst die Zusage „ohne KI gespeicherte Fotos werden nie übertragen“ nicht mehr stimmt. Keine Reste im Code. Der Inhaber muss entscheiden; Stand liegt auf claude/funktion-formwerk-spaeter-auswerten.
- FM2 (Einstieg kürzen): bestanden. Vorgaben gültig, Angaben unter „Ich“ änderbar (Views/ProfileScreen.swift:137-162, 219-245), nach einem Update wird keine Schutzfrage übersprungen.

## Klein
1. **Der Preis steht kurz unter der Körperbild-Frage.** Der Kern zeigt den Preis unter der letzten sichtbaren Frage (Packages/PhotoCore/.../OnboardingFlow.swift:157). Ohne die Seite „ready“ ist das bei Antwort „struggle“ die Frage `bodyFeel` selbst, weil `numbers` dann verschwindet (Recipe.swift:207, 222). Ablauf: „struggle“ antippen → Preis erscheint bis zum Weiterspringen (0,28 s, OnboardingFlow.swift:280); wer zurückgeht, sieht ihn dort dauerhaft.
