# Leitbild Flug-Tracker (Arbeitsname „Flugtracker“)

Stand 14.12.2026 (Konto 1, erster Entwurf). Quellen: Branchenreport 4.12. (`koordination/projektordner/branchenreport/rangliste-ohne-kapital.json`,
Schlüssel „flug“) und Wissensstand des Modells (App-Store-Seite, Hilfe-Seiten, Bewertungen von Flighty bis Mitte 2026). **Nicht live gegengeprüft**
(Konto 1 spart, Hauptarbeit Konto 2): Konto 2 bestätigt Zahlen und Bildschirme live (Aufgaben 2–6) und ergänzt die Video-Auswertung.

## 1 Branchenführer

| | Flighty – Live Flight Tracker | Flightradar24 | Flugzeuge Live – Flugradar |
|---|---|---|---|
| Rolle | **Leitbild** (Umsatzführer US laut Report, Apple Design Award 2023) | Reichweitenführer (Karte aller Flugzeuge) | DE-Nr. 2 laut Report |
| Kern | „Meine Flüge“: eigene Reisen verfolgen, Verspätung früh vorhersagen | Karte, Flugzeug antippen | Karte |
| Bezahlung | Abo „Flighty Pro“ (ca. 60 $/Jahr bzw. Monatsabo), Gratis-Stufe begrenzt | Abo Silver/Gold | Abo/Werbung |
| Apple-Anmeldung / iCloud / Web | Anmeldung mit Apple; Abgleich zwischen Geräten (iPhone, iPad, Mac, Uhr); keine volle Webversion | Konto + Web | – |

Markt (Report): US ca. 48,4 Mio. $ Umsatz/Jahr, DE 20.368 Bewertungen, Schnitt 4,58; Kapitalbedarf „B“: **Flugdaten kosten Lizenz**.
Entscheidung: Leitbild ist **Flighty** (Umsatzführer, passt zur Familie „persönliche Reise im Blick“, nicht Radar-Karte).

## 2 Menüleiste und Startseite (Flighty)

- Kein klassisches Tab-Menü: Start ist eine **Karte oben** mit den eigenen Flügen als Bögen, darunter eine **Liste „Meine Flüge“** (kommend / vergangen).
- Oben: Suche/„+“ zum Flug hinzufügen, Profil/Einstellungen, „Passport“ (Reise-Statistik).
- Jeder Flug als Karte: Flugnummer, Strecke (Kürzel), Abflugzeit, Status-Farbe (pünktlich grün, Verspätung gelb/rot), Countdown.

## 3 Kernabläufe Schritt für Schritt

1. **Flug hinzufügen (3–4 Tipps):** „+“ → Flugnummer oder Strecke eingeben → Datum → Flug wählen → gespeichert. Alternativ: Bordkarte/Mail
   weiterleiten, Kalender oder TripIt einlesen (automatisch).
2. **Flugtag verfolgen (0 Tipps, Mitteilungen):** Zeitleiste vom Check-in bis Gepäckband; Mitteilungen bei Gate-Wechsel, Verspätung, Boarding,
   Landung, Gepäckband. Live-Aktivität auf dem Sperrbildschirm und in der Dynamic Island.
3. **„Wo ist mein Flugzeug?“:** Vorheriger Flug derselben Maschine (Zubringer) mit eigener Verspätung → frühe Verspätungswarnung.
4. **Flug-Details:** Terminal, Gate, Sitzplatz, Flugzeugtyp und Alter, Pünktlichkeits-Statistik der Strecke, Wetter am Ziel, Ankunfts-Gate.
5. **Freunde-Flüge:** Flüge von Freunden/Familie verfolgen (geteilt per Link).
6. **Passport / Statistik:** Flüge, Kilometer, Stunden, Länder, Flughäfen, Fluglinien, Flugzeugtypen je Jahr; Rückblick zum Teilen.

## 4 Funktionsliste (Quelle: App-Store-Beschreibung und Hilfe-Seiten Flighty, Wissensstand)

| Nr | Funktion | Gratis/Pro |
|---|---|---|
| F1 | Flug per Nummer/Strecke hinzufügen | gratis |
| F2 | Automatischer Import (Mail, Kalender, TripIt) | Pro |
| F3 | Live-Status, Gate, Terminal, Zeiten | gratis (begrenzt) |
| F4 | Mitteilungen (Gate, Verspätung, Boarding, Gepäck) | Pro |
| F5 | Live-Aktivität / Dynamic Island / Uhr | Pro |
| F6 | „Wo ist mein Flugzeug?“ / Verspätungsvorhersage | Pro |
| F7 | Pünktlichkeits-Statistik der Strecke | Pro |
| F8 | Flughafen-Hinweise (Verspätungslage am Flughafen) | Pro |
| F9 | Freunde-Flüge teilen/verfolgen | Pro |
| F10 | Passport: Statistik, Jahresrückblick | gratis/Pro |
| F11 | Vergangene Flüge nachtragen (Logbuch) | gratis |
| F12 | Offline-Ansicht der gespeicherten Flüge | gratis |

## 5 Bezahlseite (Flighty)

Nach dem ersten Flug: Vergleich Gratis vs. Pro mit Liste der Pro-Funktionen, Jahresabo hervorgehoben, Probezeit 7 Tage; zusätzlich Familien-Abo.

## 6 Bewertungen (Zusammenfassung, Wissensstand)

- **Gelobt:** schönes Aussehen, sehr frühe und genaue Verspätungsmeldungen, Live-Aktivität, Passport-Statistik.
- **Beklagt:** hoher Abopreis, Gratis-Stufe stark beschnitten, gelegentlich falsche Gates außerhalb der USA, Import nicht immer zuverlässig.
- **Gewünscht:** günstigeres Abo/Einmalkauf, bessere Daten in Europa, Bahn-Anschlüsse.

## 7 Folgerungen fürs Soll (Vorschlag, Entscheidung in SOLL.md)

- Kern übernehmen: Meine Flüge, Flugtag-Zeitleiste, Mitteilungen, Live-Aktivität, Logbuch + Statistik.
- Eigener Nutzen (Apple 4.3): **Reise-Logbuch auf dem Gerät** mit Statistik und **Foto der Bordkarte** (Texterkennung auf dem Gerät statt Mail-Weiterleitung;
  passt zur Familie „Foto rein“) und Europa-Fokus (Hinweise zu Fluggastrechten bei Verspätung ab 3 Stunden, EU 261 – nur Hinweis, keine Rechtsberatung).
- Daten: Flugnummer und Datum verlassen das Handy (Statusabfrage = Kernfunktion, Datenblatt). Alles andere bleibt auf dem Gerät.
- Hürde: Flugdaten-Anbieter (Lizenz, Kosten) → `koordination/HUERDEN.md`; bis dahin Beispieldaten.
