# Handfest

**Zweck:** Schaden in der Wohnung fotografieren (tropfender Hahn, Riss, kaputte Fliese, klemmende Tür ...) und
sofort sehen: was es ist, wie dringend, was ein Handwerker etwa kostet, ob man es selbst kann und wie es
Schritt für Schritt weitergeht.

**Zielgruppe:** Mieter und Eigentümer in Deutschland und Österreich, die nicht wissen, ob ein Angebot fair ist
oder ob sie eine Reparatur selbst schaffen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.handfest` |
| Proxy-ID | `repair` (`proxy/src/recipes/repair.ts`) |
| Abos | `handfest.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `handfest.premium.monthly` (6,99 €) (Wochenabo seit Runde 1 entfernt, Messlatte F5) |
| Gratis | 2 Einschätzungen |
| Aufbau | Menü klassisch, Fragebogen mit Balken, Zeilen, linksbündig, Fragen → Profil → App, Bezahlseite „Zeitleiste“, Analyse mit Scan-Strahl, Rahmen mit Ecken, Fahrplan als Stufen, Karten mit Schatten, kantige Knöpfe mit Verlauf |
| Farben | Signal-Orange `#E2570F`, Bernstein `#F2A516` |

## Eigener Nutzen
- Bis zu drei Fotos: Schaden, Nahaufnahme, Überblick.
- Dringlichkeit, „Jetzt sofort“-Hinweise (z. B. Wasser abdrehen) und was passiert, wenn man wartet.
- Kosten beim Fachbetrieb als ehrliche Spanne, aufgeteilt in Anfahrt, Arbeit, Material.
- Vergleich „Profi oder selbst“ mit Kosten, Zeit, Schwierigkeit und Ersparnis.
- **Sicherheits-Sperre:** Bei Strom, Gas, Statik und Asbest zeigt die App nie eine Anleitung, auch wenn die KI
  sich irrt (in der App selbst geprüft und getestet).
- **Angebots-Check:** Handwerker-Angebote eintragen, die App zeigt sofort „im Rahmen“, „etwas teuer“,
  „deutlich zu teuer“ oder „auffällig günstig“.
- Fragen an den Handwerker und Einkaufsliste zum Teilen; Anleitung zum Abhaken.
- Für Mieter: fertige Schadensmeldung an den Vermieter.
- Bilanz: gespart durch Selbermachen, ausgegeben, Abzeichen. Wartungs-Tipps je Jahreszeit.

## Besonderheiten
- Alle Kosten sind Schätzungen, Hinweis steht bei jedem Ergebnis. Hinweise zu Mietrecht sind allgemein, keine Rechtsberatung.
- Kein Mindestalter über die App-Store-Einstufung hinaus.

## Offene Punkte (Niels)
- Name „Handfest“ ist ein Arbeitsname: vor dem Start im App Store prüfen, ob er frei ist.
- Datenschutz- und Hilfeseite: Name, Anschrift und Support-Adresse eintragen (`docs/handfest/`).
- App-ID, App in App Store Connect und die drei Abos anlegen (wie in `docs/EINRICHTUNG.md`).

## Wünsche an den Kern
- `Color.cardBackground` öffentlich machen, damit Apps eigene Flächen im gleichen Ton zeichnen können.
- `RoadmapView`: optional eine zweite Aktion pro Schritt (z. B. „Erledigt“ neben „Angebot eintragen“).

## Datenblatt (Messlatte 3.0, Stand 2026-11-28, Code-Stand Zweig claude/project-thread-op1qxc)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und diese Angaben übertragen:

| Wann | Feld | An wen | Wozu |
| --- | --- | --- | --- |
| Je Auswertung | 1 bis 3 Fotos des Schadens (nah, weit) | Proxy → KI-Dienst (OpenAI) | Schaden erkennen, Kosten schätzen |
| Je Auswertung, wenn eingetragen | Freie Beschreibung (`description`) | Proxy → KI-Dienst | Zusatzinfo |
| Je Auswertung | Wohnform (`housing`: Miete/Wohnung/Haus) | Proxy → KI-Dienst | Hinweis „wer zahlt“ |
| Je Auswertung | Lage (`area`: Großstadt/Kleinstadt/Land) | Proxy → KI-Dienst | Preisniveau |
| Je Auswertung | Erfahrung (`skill`) und Werkzeug (`tools`) | Proxy → KI-Dienst | Selbermachen ja/nein. **Färbt das Urteil „selbst machen“ bewusst**; die Sicherheitssperre (Strom, Gas, Statik, Asbest) prüft das Gerät unabhängig davon |
| Je Auswertung, wenn beantwortet | Umfang (`scope`) und Eile (`timing`) aus den zwei Fragen vor dem Foto | Proxy → KI-Dienst | Preis anpassen (Fläche, Notdienst) |
| Nur beim Angebot-Lesen | 1 bis 4 Bilder des Angebots (Foto, Bildschirmfoto oder PDF-Seiten), Schadens-Titel und Bereich (`repair`), frühere Schätzung (`estimate`), Lage (`area`) | Proxy (Rezept `repairquote`) → KI-Dienst | Zeilen erklären, Fehlendes und Fragen nennen. **Das Angebot kann Name und Anschrift des Nutzers und des Betriebs zeigen**; gespeichert werden auf dem iPhone nur Firma, Betrag, erklärte Zeilen und Fragen, nicht die Bilder |
| Immer (Kern) | App-Kennung, Sprache des iPhones, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch (Anfragen je Gerät begrenzt) |

Wann: nur nach der Zustimmung (Kern-Runde 1, A21), je Auswertung einmal. Nicht übertragen: Name, Standort, Kontakte,
gespeicherte Verläufe. Ortsangaben im Foto: der Kern verkleinert das Bild vor dem Senden (`ImagePrep`); ob dabei alle
Metadaten wegfallen, ist **am gebauten Stand noch nicht geprüft** (bis dahin A17 höchstens „teilweise“).
