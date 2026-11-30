# Habgut

**Zweck:** Hausrat Raum für Raum per Foto erfassen, Vorschläge abhaken, Belege dazulegen. Im Ernstfall in Minuten
die Liste haben, die der Versicherer sehen will, und vorher wissen, ob die Versicherungssumme reicht.

**Zielgruppe:** Mieter und Eigentümer in Deutschland, Österreich und der Schweiz mit Hausratversicherung, die nie
eine Inventarliste angelegt haben, weil Abtippen zu mühsam ist.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.habgut` |
| Proxy-ID | `inventory` (`proxy/src/recipes/inventory.ts`) |
| Abos | `habgut.premium.yearly` **35,99 €** (7 Tage gratis), `habgut.premium.monthly` **4,99 €**. **Kein Wochenabo, kein Einmalkauf** (Entscheidung Niels 28.11.: 7 Tage gratis, dann Abo, etwa 10 % unter der Konkurrenz). Bezug: Retinelle 39,90 €/Jahr und 5,69 €/Monat, Under My Roof 39,99 €/Jahr und 5,99 €/Monat (Store DE, Stand 2026-11-28, `docs/branche/funktionen/Habgut.md`) |
| Gratis | 5 Raumfotos. Immer gratis und unbegrenzt: Eintragen von Hand, Ändern, Abgleich mit der Versicherungssumme, Schadensliste, PDF, Tabelle, Sicherung |
| Aufbau | klassische Leiste mit beschriftetem Kamera-Knopf, Fragebogen mit Balken, Zeilen, mittig, Fragen → Plan → Hauptbereich und sofort erstes Raumfoto (Bezahlseite erst nach 5 Fotos), Bezahlseite „Zeitleiste“, Analyse als Abhak-Liste, Hochkant-Rahmen, Fahrplan als Karten, Karten mit feinem Rand, Kapsel-Knöpfe einfarbig, reiner Hintergrund, runde Schrift sehr fett (Zeile „Habgut“ in `docs/VARIANTEN.md`) |
| Farben | Tintenblau `#2B4C7E`, Messing `#B8893B` |
| Bereiche | Übersicht · Räume · Versicherung · Profil · (Raum erfassen) |

## Eigener Nutzen
- **Raumfoto → Liste zum Abhaken:** bis zu 25 Gegenstände mit heutigem Neuwert als Spanne, Sicherheitsstufe,
  „warum dieser Wert“, Wertsachen-Kennzeichen, Ort der Seriennummer. Marke nur, wenn lesbar. Gleiches wird
  zusammengefasst (4 Stühle). Was schon im Raum steht, bekommt die KI mit, damit nichts doppelt kommt.
- **Eintrag wie der Versicherer ihn will:** Bezeichnung, Marke/Modell, Seriennummer, Anzahl, Zustand, Kaufdatum,
  Kaufpreis, Neuwert heute, Foto, Belegfoto, Notiz, Raum. Der heutige Wert trägt sein Etikett („eigene Angabe“,
  „KI-Schätzung“ oder „nur Kaufpreis“); Kaufpreis und Beleg werden getrennt davon als Nachweis geführt.
- **Liste neben der Versicherungssumme:** Liste (Spanne) und Summe aus dem Vertrag nebeneinander, Anteil in Prozent,
  Wertsachen gesondert. Bewusst ohne Urteil („reicht“/„unterversichert“) und ohne Faustregel: Das entscheidet der Vertrag.
- **Schadensfall-Modus:** Datum wählen, Hinweis „Frist steht im Vertrag“ (keine pauschale Frist), betroffene Stücke antippen → PDF mit
  Schadensliste, Liste für die Polizei (gleiche Anzahl) und Belegen im Anhang.
- **Export und Sicherung immer frei:** Inventarliste als PDF nach Räumen mit Summen, Tabelle (CSV für Excel),
  Sicherungsdatei mit allem (Format versioniert und getestet), auf einem zweiten Gerät vollständig einlesbar, ohne Doppelte, Berichtigungen kommen mit.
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

## Datenblatt (was das Gerät verlässt)

Gespeichert wird nur auf dem iPhone. Bei jeder Foto-Erfassung, erst nach der Zustimmung im Kern, geht an den
Vermittler (Cloudflare Worker) und von dort an den KI-Dienst (OpenAI):

| Feld | Wann | Inhalt |
| --- | --- | --- |
| Fotos | jede Erfassung | 1 bis 3 verkleinerte Fotos (Raum, andere Raumseite, Typenschild), ohne Ort und Kameradaten |
| `room` | wenn für einen Raum fotografiert wird | Raumart auf Englisch, z. B. „living room“ (nicht der eigene Raumname) |
| `known_items` | wenn der Raum schon Einträge hat | Namen von bis zu 20 Einträgen, höchstens 280 Zeichen |
| `description` | nur wenn eingetippt | freiwillige Beschreibung |
| `user_correction` | nur wenn der Nutzer nach dem Ergebnis etwas ergänzt | seine Ergänzung als Text |
| `region`, Sprache | immer (Kern) | Land und Sprache des iPhones |
| Gerätekennung | immer (Kern) | zufällige Kennung zur Begrenzung der Anfragen, nicht gespeichert |

**Nie übertragen:** Belegfotos, Kaufpreise, Kaufdaten, Seriennummern, Notizen, Versicherungssumme,
Sicherungsdateien. PDFs, Tabellen und Sicherungen gehen nur dorthin, wohin der Nutzer sie selbst teilt.
Urteilsfärbende Angaben: keine (die frühere Frage nach der Ausstattungsklasse wurde entfernt).
Am gebauten Stand geprüft durch `Tests/DataSheetTests.swift` (Abfang-Test): jede Anfrage wird im Simulator abgefangen und Feld für Feld mit dieser Tabelle verglichen; Kaufpreis, Seriennummer, Notiz, Beleg, eigener Raumname und Versicherungssumme gehen nachweislich nicht mit. Belege werden nur auf dem iPhone gelesen.

## Bedarfsblatt

| Frage | Antwort (Annahmen gekennzeichnet) |
| --- | --- |
| Wer zahlt? | Haushalte mit Hausratversicherung, die einmal ordentlich erfassen wollen; Anlass oft Umzug, neuer Vertrag, Einbruch in der Nachbarschaft, Schaden |
| Wie oft? | Einmal groß (ein Abend), danach selten (Neukauf, jährliche Erinnerung). Schadensfall selten, dann dringend |
| Heutige Alternative | Kostenlos: Raumvideo mit dem Handy, Rechnungsordner. Handarbeits-Apps einmalig ca. 24 $ (Home Inventory) oder gratis bis 200 Einträge (HouseBook) |
| Abo oder Einmalkauf? | Entschieden (Niels, 28.11.): 7 Tage gratis, dann Abo; Jahr 35,99 €, Monat 4,99 €, etwa 10 % unter Retinelle/Under My Roof. Preis und Tag der ersten Abbuchung stehen auf der Bezahlseite. Export und Sicherung bleiben ohne Abo frei, damit seltene Nutzung nicht bestraft wird |
| Zurückstellen, wenn | der Freigabetest den Zielwert verfehlt oder Nutzer im Vergleich mit dem Raumvideo keine Zeit sparen; dann Versprechen verkleinern auf „Liste und Belege ordnen“ ohne Wertschätzung |

Preise werden in App Store Connect eingetragen (nicht im Code); die Bezahlseite zeigt die Preise aus dem Store.

## Offen für Niels
- Name und Anschrift in `docs/habgut/privacy.html`, Support-E-Mail in `docs/habgut/support.html`.

## Wünsche an den Kern
- **A21:** Zustimmungs-Bildschirm vor dem ersten Foto mit Namen des KI-Dienstes (Kern-Runde 1, noch nicht im Sammelzweig).
- Sperre per Face ID im Kern, damit sie auch über Kamera und Bezahlseite liegt (die App-eigene Sperre deckt nur den Hauptbereich).
- „Neu schätzen“ für einen einzelnen Eintrag mit geänderter Marke (Text-Modus ohne Foto, Kern-Runde 2).
- Ein Foto je erkanntem Gegenstand (Ausschnitt aus dem Raumfoto); heute bekommt jeder Eintrag das ganze Raumfoto.
