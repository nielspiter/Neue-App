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
| Abos | `briefklar.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `briefklar.premium.monthly` (5,99 €) (kein Wochenabo, Messlatte A4) |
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

## Datenblatt (Messlatte 3.0, Regel 4)

Gespeichert wird nur auf dem iPhone. Zur Auswertung verlässt das Gerät nur, was hier steht. **Wann:** erst nach der
Zustimmung zur KI-Auswertung und nur, wenn der Nutzer „Auswerten“ tippt; bei Ablehnung nichts. **An wen:** unseren
Vermittler (Cloudflare Worker, speichert nichts) und von dort an den KI-Dienst (derzeit OpenAI). Ein gespeichertes
Ergebnis wird auf dem Gerät wiederverwendet, ohne neuen Versand.

| Feld | Inhalt | Warum |
|---|---|---|
| Fotos | bis zu 4, auf dem iPhone verkleinert (längste Seite 1280 px) und neu als JPEG gespeichert, dadurch ohne Ortsangaben. Vor dem Senden: Geburtsdatum und Versicherungsnummern werden auf dem iPhone schwarz überdeckt (Texterkennung auf dem Gerät), weitere Balken (z. B. über der eigenen Adresse) zieht der Nutzer selbst; gesendet und gespeichert wird nur das geschwärzte Foto. Aktenzeichen, Kundennummer und IBAN bleiben lesbar, weil Antwortschreiben und Betrugs-Prüfung sie brauchen. Die Erkennung ist eine Hilfe, keine Garantie, du prüfst die Vorschau vor dem Senden. | die Auswertung |
| `app`, `locale`, `region` | App-Kennung, Sprache und Land der App | Antwort in der richtigen Sprache und Rechtslage |
| `X-Device-Id` | zufällige Kennung dieser Installation, kein Name | Schutz vor Missbrauch (Anfragen je Gerät begrenzen) |
| `description` | nur, wenn der Nutzer beim Fotografieren selbst etwas eintippt | Hinweis an die KI |
| `user_question` | nur, wenn der Nutzer im Ergebnis „Frag nach“ nutzt (höchstens 280 Zeichen, dieselben Fotos erneut) | Antwort auf die Rückfrage |
| `country` | Land für die Rechtslage (DE, AT, CH) | richtige Stellen und Regeln |
| `today` | heutiges Datum | Einordnung der Fristen |
| `explain_language` | nur, wenn eine andere Erklärsprache gewählt ist | Erklärung in dieser Sprache |

Nicht gesendet: Name, Adresse, Absender-Angaben für Briefe und PDFs, frühere Ergebnisse, Fotos aus dem Verlauf,
Kaufdaten. Noch offen (gilt bis dahin höchstens als „teilweise“): Prüfung am gebauten Stand, dass vor der Zustimmung
und nach Ablehnung kein Aufruf erfolgt, dass die Fotos keine Ortsangaben tragen und dass der Vermittler keine Fotos
in Fehlerprotokolle schreibt.

## Wünsche an den Kern
- `Reminders`: einmalige Erinnerung an einem bestimmten Datum (die App plant das derzeit selbst in `Letters.swift`).
- `RoadmapView`: optional ein zweiter Knopf beim aktuellen Schritt (z. B. „Rückgängig“ oder „Antwort öffnen“).

## Familie
Gehört zur Familie mit Champion Rotstift. Kein großer Umbau mehr (Fall-Akte, Verlauf kommen als Familien-Baustein);
Briefklar wird nur noch über Soll, Vorlagen-Blatt, Rezept-Qualität und Fehlerbehebung gepflegt.
