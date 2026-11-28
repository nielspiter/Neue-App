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
