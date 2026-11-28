# Habgut

**Zweck:** Hausrat Raum für Raum per Foto erfassen, Vorschläge abhaken, Belege dazulegen. Im Ernstfall in Minuten
die Liste haben, die der Versicherer sehen will, und vorher wissen, ob die Versicherungssumme reicht.

**Zielgruppe:** Mieter und Eigentümer in Deutschland, Österreich und der Schweiz mit Hausratversicherung, die nie
eine Inventarliste angelegt haben, weil Abtippen zu mühsam ist.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.habgut` |
| Proxy-ID | `inventory` (`proxy/src/recipes/inventory.ts`) |
| Abos | `habgut.premium.yearly` (Vorschlag 19,99 €, 7 Tage gratis), `habgut.premium.monthly` (3,99 €). **Kein Wochenabo.** Offen für Niels: Einmalkauf statt Abo prüfen (Bauvorgabe Abschnitt 9) |
| Gratis | 5 Raumfotos. Immer gratis und unbegrenzt: Eintragen von Hand, Ändern, Versicherungs-Check, Schadensliste, PDF, Tabelle, Sicherung |
| Aufbau | klassische Leiste mit beschriftetem Kamera-Knopf, Fragebogen mit Balken, Zeilen, mittig, Fragen → Plan → Hauptbereich und sofort erstes Raumfoto (Bezahlseite erst nach 5 Fotos), Bezahlseite „Zeitleiste“, Analyse als Abhak-Liste, Hochkant-Rahmen, Fahrplan als Karten, Karten mit feinem Rand, Kapsel-Knöpfe einfarbig, reiner Hintergrund, runde Schrift sehr fett (Zeile „Habgut“ in `docs/VARIANTEN.md`) |
| Farben | Tintenblau `#2B4C7E`, Messing `#B8893B` |
| Bereiche | Übersicht · Räume · Versicherung · Profil · (Raum erfassen) |

## Eigener Nutzen
- **Raumfoto → Liste zum Abhaken:** bis zu 25 Gegenstände mit heutigem Neuwert als Spanne, Sicherheitsstufe,
  „warum dieser Wert“, Wertsachen-Kennzeichen, Ort der Seriennummer. Marke nur, wenn lesbar. Gleiches wird
  zusammengefasst (4 Stühle). Was schon im Raum steht, bekommt die KI mit, damit nichts doppelt kommt.
- **Eintrag wie der Versicherer ihn will:** Bezeichnung, Marke/Modell, Seriennummer, Anzahl, Zustand, Kaufdatum,
  Kaufpreis, Neuwert heute, Foto, Belegfoto, Notiz, Raum. Jeder Wert trägt sein Etikett: „geschätzt“, „belegt“
  (Kaufpreis + Beleg) oder „eigene Angabe“.
- **Versicherungs-Check auf dem Gerät:** Liste (Spanne) gegen Versicherungssumme, Faustregel 650 €/m²,
  Rechenbeispiel bei Unterversicherung, Vorschlag für eine passende Summe, Wertsachen gegen die übliche 20-%-Grenze.
  Mit Quelle (Stiftung Warentest, Verbraucherzentrale) und „im eigenen Vertrag prüfen“.
- **Schadensfall-Modus:** Datum wählen, Frist (etwa 14 Tage) mit Tageszähler, betroffene Stücke antippen → PDF mit
  Schadensliste, Liste für die Polizei (gleiche Anzahl) und Belegen im Anhang.
- **Export und Sicherung immer frei:** Inventarliste als PDF nach Räumen mit Summen, Tabelle (CSV für Excel),
  Sicherungsdatei mit allem (Format versioniert und getestet) und Wieder-Einlesen ohne Doppelte.
- **Ein nächster Schritt** auf der Übersicht: nächster Raum → Belege der teuersten Stücke → Sicherung → Summe.
- **Sperre mit Face ID oder Code**, jährliche Erinnerung „Neues dazugekommen?“.

**Abgrenzung zu Fundwert und Möbelwert:** kein Sammlerwert, kein Verkaufspreis. Habgut fragt: Was kostet es,
das heute neu zu kaufen, und kann ich es belegen?

## Sicherheit und Ehrlichkeit
- KI-Werte heißen überall „geschätzt“, nie „Versicherungswert“ oder „Gutachten“. Satz im PDF: „Schätzung aus einem
  Foto, kein Nachweis. Als Beleg zählen Foto, Rechnung und Kaufdatum.“
- Die Gesamtsumme bleibt eine Spanne, solange geschätzte Werte darin sind.
- Raumfotos gehen zur Auswertung an den KI-Dienst (Satz auf Begrüßung und Plan). Belegfotos werden nie übertragen.
  Die KI ist angewiesen, Personen und Unterlagen nicht auszuwerten; Tipp vor dem Foto.
- Versicherungs-Check als Hinweis mit Quelle, nie als Urteil.

## Offen für Niels
- Name und Anschrift in `docs/habgut/privacy.html`, Support-E-Mail in `docs/habgut/support.html`.
- Preisfrage Abo oder Einmalkauf.

## Wünsche an den Kern
- **A21:** Zustimmungs-Bildschirm vor dem ersten Foto mit Namen des KI-Dienstes (Kern-Runde 1, noch nicht im Sammelzweig).
- Sperre per Face ID im Kern, damit sie auch über Kamera und Bezahlseite liegt (die App-eigene Sperre deckt nur den Hauptbereich).
- „Neu schätzen“ für einen einzelnen Eintrag mit geänderter Marke (Text-Modus ohne Foto, Kern-Runde 2).
- Ein Foto je erkanntem Gegenstand (Ausschnitt aus dem Raumfoto); heute bekommt jeder Eintrag das ganze Raumfoto.
