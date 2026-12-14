# Zeilenweise (Arbeitsname, Projekt-id `uebersetzer`)

**Zweck:** Alte und schwer lesbare Handschrift fotografieren (Briefe der Großeltern, Feldpost, Postkarten, Kirchenbuch-Einträge,
Rezepthefte, Urkunden) und Zeile für Zeile lesen und übersetzen: Abschrift im Original, heutige Schreibweise, Übersetzung in die
eigene Sprache, unsichere Wörter markiert, alte Begriffe erklärt.

**Nische gegenüber Apple Übersetzen (4.3):** Apple Übersetzen und iTranslate übersetzen gedruckten, gut lesbaren Text. Kurrent,
Sütterlin, alte Kanzleischrift, Latein in Kirchenbüchern und verblasste Tinte lesen sie nicht. Zeilenweise ist ein Übersetzer für
Handschrift aus der Vergangenheit, nicht für den Alltag.

**Zielgruppe:** Familienforscher (DE, AT, CH, US mit deutschen Vorfahren), Erben beim Ausräumen, Menschen, die Briefe der
Großeltern lesen möchten.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Zeilenweise` / „Zeilenweise“ |
| Bundle-ID (Vorschlag) | `com.nielspiter.zeilenweise` |
| Proxy-Rezept | `proxy/src/recipes/zeilenweise.ts` (noch nicht gebaut) |
| Abos (Annahme A4) | Monat 6,99 €, Jahr 39,99 €, 7 Tage gratis; kein Wochenabo |
| Gratis | 3 Seiten |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil |

## Aufbau-Variante (Vorschlag für docs/VARIANTEN.md, Eintrag durch die Steuerung)
| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Zeilenweise (alte Handschrift) | classic | counter | rows | links | straightToScan | comparison | beam | none | timeline | outlined | block, solid | plain | default, semibold |

Begründung: beschrifteter Foto-Knopf (Zielgruppe 45–75), sofort zur ersten Seite (3 gratis), kein Rahmen (Briefe haben jedes Format),
Scan-Strahl passt zum zeilenweisen Lesen; Kombination ist in VARIANTEN.md noch frei. Farben/Schriften kommen aus dem gewählten Grundstil (Theme zentral).

## Wünsche an den Kern
- Bildausschnitt einer Zeile aus dem Originalfoto (top/bottom-Anteil) als wiederverwendbare Ansicht – bis dahin in der App gelöst.
