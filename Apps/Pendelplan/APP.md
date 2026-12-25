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
| Pendelplan (getrennte Eltern) | classic | eigene Seite | rows | links | planThenMain | eigene Seite | beam | portrait | timeline | outlined | capsule, solid | grouped | default, semibold |

Bild der App „Zwei Häuser“ (`Sources/Views/House.swift`): Satteldach = bei mir, Pultdach = beim anderen Elternteil, gleich hoch.
Breite = Nächte, jedes Fenster eine Nacht, das helle Fenster = wo die Kinder gerade sind. Der Himmel über den Häusern trägt die Farbe
dieses Zuhauses. Begrüßung (`WelcomeView`), Plan-Assistent und Bezahlseite (`PlusView`) sind eigene Seiten, Hochformat-Rahmen für Elternbrief und Beleg.
Wortwahl: Richtungen statt Schulden („24,50 € von Jana an dich“), „passt nicht“ statt „abgelehnt“ beim Antworten.

## Datenblatt (geprüft in `Tests/DataSheetTests.swift`)
- Zur Foto-Auswertung (Vermittlungs-Dienst, speichert nichts): die 1–2 Fotos des Dokuments, die Sprache und das Land
  (beides setzt der Kern automatisch) und das heutige Datum (`today`, damit Termine ohne Jahr richtig eingeordnet werden).
  Keine Namen, kein Plan, keine Ausgaben, keine Kinder-Infos.
- Nur auf dem Gerät: Plan, Tausch, Übergabe-Notizen, Termine, Ausgaben, Belegfotos, Kinder-Infos, Einstellungen
  (JSON-Datei in „Application Support“, Dateischutz „complete“, von der Geräte-Sicherung ausgenommen, kein iCloud).
- Datensicherung nur als verschlüsselte Datei (AES-GCM, Kennwort) über das Teilen-Menü.

- Erinnerung am Vorabend der Übergabe: lokale Mitteilung (`Sources/HandoverReminders.swift`), ohne Namen, nur nach Einschalten.

## Schulferien
`Resources/Schulferien.json` kommt aus `tools/schulferien.py` (Tabelle mit Prüfungen, `--check` vergleicht). Alle 16 Bundesländer von
Weihnachten 2026 bis Sommer 2028. Einmal im Jahr ergänzen. Einzelne schulfreie Tage der Schulen fehlen bewusst.

## Regeln der Rechnung
- Ein Tag gehört dem Elternteil, bei dem die Kinder übernachten. Am Übergabetag gilt bis zur Uhrzeit noch der vorige.
- Zugestimmter Tausch geht vor Ferienaufteilung, die geht vor dem Muster. Geteilt werden Ferien ab 5 Tagen.
- Ein neuer Plan ab einem späteren Tag archiviert den alten (`PastPlan`). Vor dem ersten Plan wird nichts gezählt.
