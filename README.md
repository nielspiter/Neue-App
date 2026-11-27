# Foto-KI-Apps

Ein gemeinsamer Kern und mehrere spezialisierte iPhone-Apps: **Foto machen, KI-Auswertung bekommen.**

| App | Was sie macht | Ordner |
|---|---|---|
| **GainPlate** (Arbeitsname) | Essen fotografieren → Kalorien und Eiweiß zum gesunden Zunehmen und Muskelaufbau, für Erwachsene ab 18 | `Apps/GainPlate` |
| **Restlos** (Arbeitsname) | Kühlschrank fotografieren → drei Rezepte aus dem, was da ist | `Apps/Restlos` |

Alle Nutzerdaten bleiben auf dem iPhone. Fotos gehen nur kurz zur Auswertung an die KI und werden nirgends gespeichert.

- **Einrichtung (Apple, KI, Cloudflare, GitHub):** [docs/EINRICHTUNG.md](docs/EINRICHTUNG.md)
- **Neue App hinzufügen:** [docs/NEUE_APP_HINZUFUEGEN.md](docs/NEUE_APP_HINZUFUEGEN.md)
- **Aufbau für Entwickler:** [CLAUDE.md](CLAUDE.md)

```
Packages/PhotoCore   gemeinsamer Kern (Kamera, Analyse, Fragebogen, Bezahlseite, Fahrplan, Abzeichen, Schutz)
Apps/<Name>          eine App = Rezept + eigene Ansichten
proxy/               Vermittler zwischen App und KI (Cloudflare Worker)
docs/                Anleitungen und Datenschutzseiten
scripts/             Hilfsprogramme (Übersetzungen prüfen, App-Symbole)
```
