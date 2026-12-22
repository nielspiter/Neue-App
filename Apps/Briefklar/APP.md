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
| Aufbau | Eigene Leiste mit bündiger Kamera in der Mitte, Fragebogen mit Zähler und linksbündig, direkt zur Kamera, ruhige Bezahlseite, Hochformat-Rahmen (A4), Listen mit feinen Linien statt Kästen, ein dunkler Hauptknopf je Seite |
| Farben | Postblau `#1746D1` nur für Antippbares, Hauptknopf `#10131A`, Orange `#C2410C` nur unter 7 Tagen, Gelb `#FFE58A` nur für die markierte Stelle |
| Markenzeichen | Der Brief mit gelochtem Abriss: Fristsatz im Foto gelb markiert, eine Linie führt zum großen Datum; erledigt löst sich der Abriss |
| Sprachen | de en fr es it pt nl pl, im Profil umstellbar (`briefklar.language`) |

## Eigener Nutzen
- Bis zu vier Seiten pro Brief.
- Ergebnis: Absender und Betreff, **Frist groß** auf dem Abriss, darüber die markierte Stelle im Brief. Die Stelle sucht die
  Texterkennung auf dem iPhone; findet sie sie nicht sicher, steht nur der Wortlaut mit Hinweis da. Berechnete Fristen heißen
  „geschätzt“, bis der Ankunftstag bestätigt ist, Erklärung in einfachen Worten, das Wichtigste nummeriert, Beträge und Nummern zum Antippen
  und Kopieren (Aktenzeichen, Steuernummer, IBAN), schwierige Wörter erklärt.
- Erklärsprache wählbar: wie die App, einfaches Deutsch, Englisch, Türkisch, Arabisch, Ukrainisch, Russisch, Polnisch
  (im Profil zusätzlich Rumänisch, Persisch, Spanisch). Die Antwort an den Absender bleibt in der Sprache des Briefs.
- Antwortentwurf (Widerspruch, Ratenzahlung, Unterlagen nachreichen …) zum Kopieren und Teilen, mit Platzhaltern.
- Fahrplan je Brief zum Abhaken; Erinnerung 3 Tage vorher, am Vortag und am Tag selbst um 9 Uhr, für jede Frist des Briefs. Gefragt wird erst beim
  Tippen auf „erinnern“; die Seite zeigt den wirklich geplanten nächsten Zeitpunkt.
- Start wie ein Posteingang: „Als Nächstes“ mit dem dringendsten Brief, offene Briefe nach Frist sortiert.
- Hilfe-Bereich: „Was tun, wenn …“ (Frist verpasst, kann nicht zahlen, nicht einverstanden, verstehe es nicht,
  Betrugsverdacht) und Beratungsstellen je Land (Verbraucherzentrale, Schuldnerberatung, Mieterbund, VdK,
  Beratungshilfe, Arbeiterkammer …).
- Echte Briefe sind sofort gespeichert; Rückfragen und Antwort-Entwürfe bleiben beim Brief. PDFs lassen sich öffnen (4 Seiten).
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
- App Store Connect: App anlegen und die zwei Abos mit den Kennungen oben (siehe `docs/EINRICHTUNG.md`).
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
| `app`, `locale`, `region` | App-Kennung, Sprache des iPhones oder der App und Land | Antwort in der richtigen Sprache und Rechtslage |
| `X-Device-Id` | zufällige Kennung dieser Installation, kein Name | Schutz vor Missbrauch (Anfragen je Gerät begrenzen) |
| `description` | nur, wenn der Nutzer beim Fotografieren selbst etwas eintippt | Hinweis an die KI |
| `user_question` | nur, wenn der Nutzer im Ergebnis „Frag nach“ nutzt (höchstens 280 Zeichen, dieselben Fotos erneut) | Antwort auf die Rückfrage |
| `country` | Land für die Rechtslage (DE, AT, CH) | richtige Stellen und Regeln |
| `today` | heutiges Datum | Einordnung der Fristen |
| `explain_language` | immer, ausgeschrieben („Dutch“) | Erklärung in dieser Sprache |

Nicht gesendet: Name, Adresse, Absender-Angaben für Briefe und PDFs, frühere Ergebnisse, Fotos aus dem Verlauf,
Kaufdaten. Noch offen (gilt bis dahin höchstens als „teilweise“): Prüfung am gebauten Stand, dass vor der Zustimmung
und nach Ablehnung kein Aufruf erfolgt, dass die Fotos keine Ortsangaben tragen und dass der Vermittler keine Fotos
in Fehlerprotokolle schreibt.

## Wünsche an den Kern
- Eigene Farbe für Hauptknöpfe getrennt von der Akzentfarbe.
- Zwischenspeicher der Auswertung für einen einzelnen Brief löschen.
- Kern-Texte ohne Neustart in der gewählten Sprache.

## Familie
Gehört zur Familie mit Champion Rotstift. Kein großer Umbau mehr (Fall-Akte, Verlauf kommen als Familien-Baustein);
Briefklar wird nur noch über Soll, Vorlagen-Blatt, Rezept-Qualität und Fehlerbehebung gepflegt.
