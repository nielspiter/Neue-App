# Entdeckerfuchs

**Zweck:** Ein Kind fotografiert zusammen mit einem Elternteil ein Ding, ein Tier oder eine Pflanze. Der Fuchs sagt,
was es ist und wie sicher er sich ist. Dann liest er eine kurze, altersgerechte Erklärung vor, stellt ein Mini-Quiz und
gibt eine kleine Entdecker-Aufgabe. Der Fund kommt als Sticker ins Sammelalbum.

**Zielgruppe:** Familien mit Kindern von etwa 3 bis 11 Jahren. **Eingerichtet und freigegeben wird die App von den
Eltern** (Familien-App, nicht Apples Kinder-Kategorie, siehe „Offene Punkte“).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.entdeckerfuchs` |
| Proxy-ID | `kids` (`proxy/src/recipes/kids.ts`) |
| Abos | `entdeckerfuchs.premium.yearly` (Vorschlag 24,99 €, 7 Tage gratis), `entdeckerfuchs.premium.monthly` (3,99 €). **Kein Wochenabo.** |
| Gratis | 3 Entdeckungen pro Tag, für immer (die App zählt selbst). Album, Quiz, Vorlesen, Wochenbericht immer frei. Abgelehnte und unklare Fotos zählen nicht. |
| Aufbau | Klassische Leiste mit beschriftetem Kamera-Knopf, Fragebogen mit Balken und Kacheln, linksbündig, Einstieg „Plan, dann Hauptbereich“ (der Plan-Platz ist die Eltern-Freigabe), Bezahlseite „Vergleich“, eigener Denk-Moment mit Ringen, Fahrplan-Variante Karten (nicht genutzt), Karten mit Schatten, kantige Verlaufs-Knöpfe, reiner Hintergrund, runde Schrift sehr fett (Zeile „Entdeckerfuchs“ in `docs/VARIANTEN.md`) |
| Farben | Fuchsorange `#E2622B`, Tannengrün `#1F7A6C`; gezeichnetes Fuchs-Maskottchen |
| Bereiche | Entdecken · Album · Quiz · Eltern (gesperrt) · Kamera-Knopf „Entdecken“ |

## Eigener Nutzen
- **Alles erkennen, nicht nur Natur:** Bagger, Schneebesen, Brücke, Wolke, Stein, Tier, Pflanze.
- **Unsicherheit als Spiel:** „Ich glaube, das ist …“ mit Sicherheitsstufe in Kindersprache. Ist der Fuchs nicht sicher,
  fragt er „Schau mal genau hin: Hat es …?“. Sagt das Kind „Nein“, nimmt er seine zweite Vermutung.
- **Vorlesen** mit der Stimme des iPhones (automatisch oder auf Knopfdruck), Satzlänge nach Altersstufe.
- **Feste Schutzsätze**, unabhängig von der KI: Pilze, Pflanzen und Tiere bekommen immer „Nicht anfassen / nicht
  essen, frag einen Erwachsenen“. Die KI kann die Stufe nur verschärfen. Nie „essbar“.
- **Sammelalbum** mit neun Seiten, Abzeichen ohne Zeitdruck, Quiz aus dem eigenen Album (läuft ohne Internet),
  **Aufgabe des Tages** („Finde etwas Rundes“), die das iPhone anhand der erkannten Merkmale selbst abhakt.
- **Elternbereich hinter der Elternsperre:** Wochenbericht mit Gesprächsideen, Altersstufe, Lieblingsthemen, Vorlesen,
  Fotos behalten an/aus, Erlaubnis geben/zurücknehmen, Abo, Daten löschen, Hilfe.

## Datenblatt (was das iPhone verlässt)
Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und die hier genannten Angaben übertragen.

| Feld | Wann | An wen | Zweck |
|---|---|---|---|
| Foto (verkleinert, als JPEG neu erzeugt, ohne Ort und Kameradaten) | nur nach Tippen auf „Foto machen/aussuchen“, nur mit Eltern-Erlaubnis, nur wenn das iPhone keinen Menschen erkannt hat | Vermittler (Cloudflare Worker) → OpenAI | Erkennen und Erklären |
| Altersstufe (`3-5`, `6-8`, `9-11`) | mit jedem Foto | dito | Satzlänge |
| Lieblingsthemen (englische Wörter, z. B. „animals“) | mit jedem Foto, falls gewählt | dito | Beispiele |
| Hinweis nach „Das stimmt nicht“ (höchstens 80 Zeichen) | nur beim erneuten Fragen | dito | bessere Erkennung |
| Sprache, Land (z. B. `de-DE`, `DE`) | mit jedem Foto (Kern) | dito | Sprache der Antwort |
| Zufällige Gerätekennung | mit jedem Foto (Kern) | nur Vermittler | Missbrauchsbremse, nicht gespeichert |

Nicht übertragen: Name, Alter in Jahren, Ort, Album, Quizergebnisse, Erlaubnis-Datum. Noch zu prüfen am gebauten Stand
(Messlatte 3.0, Punkt 4): kein Aufruf vor der Erlaubnis und nach dem Zurücknehmen, keine Fotos in Fehlerprotokollen.

## Schutz (in der App selbst gelöst)
- **Elternsperre** (Rechenaufgabe mit Zahlwörtern) vor: Zustimmung, Bezahlseite, Elternbereich, allen Links nach außen.
  Ein Kind sieht nie einen Preis oder eine Kaufaufforderung; sind die Gratis-Entdeckungen weg, „schläft der Fuchs“
  bis morgen.
- **Zustimmung vor dem ersten Foto** (Apple 5.1.2(i)) mit Namen der Dienste (Cloudflare, OpenAI), gegeben hinter der
  Elternsperre, jederzeit zurücknehmbar.
- **Keine Menschen:** Das iPhone prüft vor dem Senden selbst auf Gesichter und Menschen (Apple Vision, ohne Internet)
  und schickt solche Fotos nicht. Zusätzlich lehnt die KI Personen, unklare und ungeeignete Fotos ab.
- Fotos bleiben standardmäßig **nicht** im Album (Sticker statt Foto); nur wenn Eltern es einschalten, und nur lokal.
- An die KI gehen nur Altersstufe und Lieblingsthemen, nie Name, Alter in Jahren oder Ort.
- Keine Werbung, keine Analyse-Werkzeuge, keine Mitteilungen an das Kind, keine Serien, die verfallen.
- Eigener Entdecken-Ablauf statt `ScanFlowView` des Kerns (wegen Gesichter-Prüfung vor dem Senden und weil der Kern
  dort die Bezahlseite ohne Elternsperre zeigen würde).

## Offene Punkte (Niels)
- **Rechtsfrage (vor dem Einreichen):** Familien-App außerhalb der Kinder-Kategorie (Vorschlag) oder Kinder-Kategorie?
  Apple erlaubt in der Kinder-Kategorie kaum Weitergabe an fremde Dienste; außerhalb darf im Store-Text nicht
  „für Kinder“ stehen. Dazu: Reicht die Eltern-Zustimmung für Fotos, die ein Kind macht, nach DSGVO und den
  Nutzungsbedingungen von OpenAI? Vorschlag: vor dem Start kurz von einer Fachperson für Datenschutz prüfen lassen.
- Name „Entdeckerfuchs“ im App Store prüfen.
- Name, Anschrift und Support-Adresse in `docs/entdeckerfuchs/privacy.html` und `support.html`.
- App-ID, App in App Store Connect und zwei Abos (ohne Wochenabo) anlegen, wie in `docs/EINRICHTUNG.md`.
- Altersfreigabe im App Store: 4+.
- In App Store Connect bei beiden Abos **Familienfreigabe** einschalten (gilt dann für die ganze Familie).

## Wünsche an den Kern
- Beispielpreise der Bezahlseite (`PlanOffer.samples`) sollen `config.trialDays` nutzen statt fest 3 Tage; sonst zeigen
  die Bildschirmfotos „3 Tage kostenlos“, obwohl die App 7 Tage hat.
- `ScanFlowView`: Prüfschritt vor dem Senden (`beforeUpload: (UIImage) async -> Bool`), z. B. Gesichter-Sperre, damit
  Apps wie diese den Kern-Ablauf nutzen können.
- Elternsperre im Kern: Bezahlseite, Zustimmung (A21) und Links im Profil optional hinter eine Sperre legen.
- `AccessGate`: Gratis-Auswertungen **pro Tag** statt insgesamt (Messlatte B6.4); bis dahin zählt die App selbst und
  der Kern-Profilbereich zeigt die Tageszahl als „Gratis übrig“ an.
- `CoreSettingsView`: Bereich „Abo“ ohne Kaufknopf, wenn die App die Bezahlseite selbst öffnet.
