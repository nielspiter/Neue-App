# Pendelplan (Ordner; Anzeigename „Alternio“, Projekt-id `eltern`)

**Zweck:** Für getrennte Eltern: Umgangsplan (Wechselmodell-Vorlagen, Ferien je Bundesland), Übergaben, gemeinsame Ausgaben mit Saldo,
Absprachen und Kinder-Infos an einem Ort – nur auf dem eigenen iPhone, ohne Konto. Foto von Elternbrief oder Kassenbon wird zu Termin oder Ausgabe.
Weitergabe nur selbst ausgelöst (PDF, Kalenderdatei, Text).

**Zielgruppe:** getrennte Eltern mit Kindern 0–17 in DE/AT/CH (später EU), Residenz- und Wechselmodell.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Pendelplan` / „Alternio“ (Abstimmung 15.12.2026, `marke/NAME.md`; ändern in `project.yml`, `Sources/Brand.swift` und `Resources/*.lproj/InfoPlist.strings`) |
| Bundle-ID (Vorschlag) | `com.nielspiter.alternio` |
| Proxy-Rezept | `proxy/src/recipes/pendelplan.ts` (Rezept-id `pendelplan`) |
| Abos (Annahme A4) | Monat 3,99 €, Jahr 29,99 €, 7 Tage gratis; kein Wochenabo |
| Gratis | Plan, Heute, Kinder-Infos |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil |

## Aufbau-Variante (Vorschlag für docs/VARIANTEN.md, Eintrag durch die Steuerung; endgültig nach Entwurfs-Abstimmung)
| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Pendelplan (getrennte Eltern) | classic | steps | rows | links | quiz | features | beam | document | timeline | outlined | capsule, solid | grouped | default, semibold |

Begründung: Einstieg als kurzer Fragebogen (Kinder, Modell, Bundesland) = Plan-Assistent; Dokument-Rahmen für Elternbrief/Beleg; Fahrplan als Zeitleiste passt zur Pendel-Leiste.

## Datenblatt (geprüft in `Tests/DataSheetTests.swift`)
- Zur Foto-Auswertung (Vermittlungs-Dienst, speichert nichts): die 1–2 Fotos des Dokuments, die Sprache und das Land
  (beides setzt der Kern automatisch) und das heutige Datum (`today`, damit Termine ohne Jahr richtig eingeordnet werden).
  Keine Namen, kein Plan, keine Ausgaben, keine Kinder-Infos.
- Nur auf dem Gerät: Plan, Tausch, Übergabe-Notizen, Termine, Ausgaben, Belegfotos, Kinder-Infos, Einstellungen
  (JSON-Datei in „Application Support“, Dateischutz „complete“, von der Geräte-Sicherung ausgenommen, kein iCloud).
- Datensicherung nur als verschlüsselte Datei (AES-GCM, Kennwort) über das Teilen-Menü.

## Wünsche an den Kern
- `TabShell` nennt „zwei bis vier Einträge“; Pendelplan braucht fünf (Heute · Plan · Ausgaben · Kinder · Ich). Die Leiste
  `.classic` zeichnet fünf gleich breite Reiter; bitte offiziell erlauben und im Bildschirmfoto prüfen.
- Kern-Texte gibt es nur auf Deutsch und Englisch; für FR/ES/IT/PT/NL/PL fällt der Kern auf Deutsch zurück.
- Sprachauswahl je App: Der Kern liest die Sprache für die Auswertung (`AppLanguage.current`) aus `Locale.preferredLanguages`.
  Pendelplan setzt dafür `AppleLanguages`; das wirkt erst nach einem Neustart. Wunsch: einstellbare Sprache im Kern.
