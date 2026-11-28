# Briefklar (Arbeitsname)

**Zweck:** Brief vom Amt, von der Versicherung oder vom Vermieter fotografieren und sofort verstehen: was drinsteht
(in einfachen Worten, auf Wunsch in der eigenen Sprache), bis wann man reagieren muss, was Schritt für Schritt zu
tun ist, und ein fertiger Antwortentwurf.

**Zielgruppe:** Menschen in Deutschland und Österreich (Schweiz vorbereitet), die Behördenpost stresst. Besonders
Menschen, die noch Deutsch lernen, ältere Menschen und alle, die Fristen im Blick behalten wollen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.briefklar` |
| Proxy-ID | `letter` (`proxy/src/recipes/letter.ts`) |
| Abos | `briefklar.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `briefklar.premium.monthly` (5,99 €), `briefklar.premium.weekly` (2,49 €) |
| Gratis | 3 Briefe |
| Aufbau | Menü mit Mittelknopf (dock), Fragebogen mit Zähler und linksbündig, direkt zur Kamera, Bezahlseite „Zeitleiste“, Analyse als Liste zum Abhaken, Hochformat-Rahmen (A4), Fahrplan als Stufen, Karten mit Rand, eckige Knöpfe, schlichter Hintergrund |
| Farben | Blau `#1D4ED8`, Petrol `#0F9F8F` |

## Eigener Nutzen
- Bis zu vier Seiten pro Brief.
- Ergebnis: Absender und Art des Briefs, **Frist groß** mit Countdown (bei berechneten Fristen deutlich als „geschätzt“
  markiert, änderbar), Erklärung in einfachen Worten, das Wichtigste nummeriert, Beträge und Nummern zum Antippen
  und Kopieren (Aktenzeichen, Steuernummer, IBAN), schwierige Wörter erklärt.
- Erklärsprache wählbar: wie die App, einfaches Deutsch, Englisch, Türkisch, Arabisch, Ukrainisch, Russisch, Polnisch
  (im Profil zusätzlich Rumänisch, Persisch, Spanisch). Die Antwort an den Absender bleibt in der Sprache des Briefs.
- Antwortentwurf (Widerspruch, Ratenzahlung, Unterlagen nachreichen …) zum Kopieren und Teilen, mit Platzhaltern.
- Fahrplan je Brief zum Abhaken; Erinnerung 3 Tage vor der Frist und am Tag selbst (nur lokal auf dem iPhone).
- Start wie ein Posteingang: „Als Nächstes“ mit dem dringendsten Brief, offene Briefe nach Frist sortiert.
- Hilfe-Bereich: „Was tun, wenn …“ (Frist verpasst, kann nicht zahlen, nicht einverstanden, verstehe es nicht,
  Betrugsverdacht) und Beratungsstellen je Land (Verbraucherzentrale, Schuldnerberatung, Mieterbund, VdK,
  Beratungshilfe, Arbeiterkammer …).
- Notizen und Originalseiten je Brief, Suche, Abzeichen.

## Rechtliche Grenze
- Die App erklärt und hilft beim Ordnen. Sie gibt **keine Rechtsberatung**; das steht unter jeder Erklärung, im Profil
  und auf der Hilfe-Seite.
- Die KI empfiehlt bei ernsten Fällen (Gericht, Kündigung, Vollstreckung, hohe Beträge) ausdrücklich Beratung oder
  einen Anwalt; die App zeigt dann passende Stellen.
- Antwortentwürfe erfinden keine Begründungen; bei Widersprüchen nur allgemein („Begründung reiche ich nach“).

## Datenschutz
- Briefe, Seitenfotos, Fristen und Notizen liegen nur auf dem iPhone (SwiftData). Zur Auswertung werden die Fotos einmal
  über den Proxy an die KI geschickt und nirgends gespeichert. Datenschutzseite: `docs/briefklar/privacy.html`.

## Offene Punkte (für Niels)
- Name „Briefklar“ ist ein Arbeitsname: vor dem Start im App Store und beim Markenamt prüfen.
- Datenschutz- und Hilfeseite: Name, Anschrift und Support-E-Mail eintragen (gelb markiert).
- App Store Connect: App anlegen und die drei Abos mit den Kennungen oben (siehe `docs/EINRICHTUNG.md`).
- Links der Beratungsstellen vor dem Start einmal anklicken (Stand 11/2026).
- Rechtlich: Vor dem Start kurz prüfen lassen, ob die Hinweise zur Rechtsberatung reichen (Rechtsdienstleistungsgesetz).

## Wünsche an den Kern
- `Reminders`: einmalige Erinnerung an einem bestimmten Datum (die App plant das derzeit selbst in `Letters.swift`).
- `RoadmapView`: optional ein zweiter Knopf beim aktuellen Schritt (z. B. „Rückgängig“ oder „Antwort öffnen“).
