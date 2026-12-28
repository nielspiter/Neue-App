# Haarbild: bestanden (0 schwer / 0 mittel / 1 klein)
Unterschied 075f9777b → 7c954e5f8.
- FM1 (Selbstauslöser) **nicht gebaut**, laut Bauauftrag nur gemeldet (gehört in Packages/PhotoCore). Bleibt offen.
- FM2 erfüllt: vier statt sieben Fragen, rechnerisch 13 Antippen bis zum ersten Ergebnis. Haartyp, Wäschen und Pflege stehen auf der Pflege-Seite und ändern die Routine. Vorgaben gehen nicht als Angabe an die KI. Alte Pläne laden, Angaben überleben „Fragen neu beantworten“. Die gestrichenen Fragen standen am Ende, ein Update überspringt nichts. Der Rat, eine Behandlung nicht eigenmächtig zu beenden, erscheint ohne Angabe vorsorglich.

## Mängel
1. **klein**: Übernommene Vorschläge aus einem Check gehen still verloren.
   Beleg: `Sources/HairPlan.swift:161-168` kürzt sie auf den freien Platz (höchstens 6 Schritte).
   Ablauf: 3 Grundschritte und 3 übernommene Vorschläge → auf der Pflege-Seite „Lockig“ wählen → Feuchtigkeitsschritt kommt dazu, der dritte Vorschlag ist weg. Zurück auf „Glatt“ bringt ihn nicht wieder. Der Kommentar darüber verspricht „Vorschläge aus Checks bleiben“.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht.
