# Pendelplan (Arbeitsname, Projekt-id `eltern`)

**Zweck:** Für getrennte Eltern: Umgangsplan (Wechselmodell-Vorlagen, Ferien je Bundesland), Übergaben, gemeinsame Ausgaben mit Saldo,
Absprachen und Kinder-Infos an einem Ort – nur auf dem eigenen iPhone, ohne Konto. Foto von Elternbrief oder Kassenbon wird zu Termin oder Ausgabe.
Weitergabe nur selbst ausgelöst (PDF, Kalenderdatei, Text).

**Zielgruppe:** getrennte Eltern mit Kindern 0–17 in DE/AT/CH (später EU), Residenz- und Wechselmodell.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Pendelplan` / „Pendelplan“ (Arbeitsname, Annahme A2) |
| Bundle-ID (Vorschlag) | `com.nielspiter.pendelplan` |
| Proxy-Rezept | `proxy/src/recipes/pendelplan.ts` (noch nicht gebaut) |
| Abos (Annahme A4) | Monat 3,99 €, Jahr 29,99 €, 7 Tage gratis; kein Wochenabo |
| Gratis | Plan, Heute, Kinder-Infos |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil |

## Aufbau-Variante (Vorschlag für docs/VARIANTEN.md, Eintrag durch die Steuerung; endgültig nach Entwurfs-Abstimmung)
| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Pendelplan (getrennte Eltern) | classic | steps | rows | links | quiz | features | beam | document | timeline | outlined | block, solid | plain | default, semibold |

Begründung: Einstieg als kurzer Fragebogen (Kinder, Modell, Bundesland) = Plan-Assistent; Dokument-Rahmen für Elternbrief/Beleg; Fahrplan als Zeitleiste passt zur Pendel-Leiste.
