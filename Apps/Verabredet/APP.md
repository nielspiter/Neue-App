# Verabredet (Projekt-id: partnersuche)

Partnersuche „erst der Plan, dann die Person“: Treffen vorschlagen, mit einem Satz bewerben, Chat nur mit Termin, Echtheits-Prüfung per Foto-KI.
Zweig: `claude/partnersuche-leitbild` (von `claude/project-thread-hebc7k`). Leitbild Tinder. Soll: `SOLL.md`. Stand: `UEBERGABE.md`.

## Steckbrief (Bau 1, 14.12.2026)

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.verabredet` (Arbeitsname; Name wird wahrscheinlich geändert, sichtbarer Name nur in `app.name` + `CFBundleDisplayName`) |
| Proxy-ID | `verabredet` (`proxy/src/recipes/verabredet.ts`: Echtheits-Prüfung `mode=verify`, Foto-Rat `mode=photo_advice`) |
| Abos | `verabredet.plus.monthly` (9,99 €), `verabredet.plus.yearly` (59,99 €); kein Wochenabo, kein Boost, kein Gratis-Test geplant |
| Gratis | 1 eigener Plan gleichzeitig, 2 Bewerbungen pro Woche, Foto-Rat 1× im Monat, Echtheits-Prüfung immer |
| Aufbau (Vorschlag, ≥ 7/15 Abstand) | quiet · counter · rows · links · planThenMain · comparison · checklist · none · stepper · outlined · block, solid · tinted · serif, heavy (eigene Menüleiste) |
| Stil | „Programmheft“: #0B6E4F, #FFE03A, #EEF0F1; DM Serif Display / DM Sans / Fragment Mono (OFL, `Resources/Fonts`); 0-px-Ecken |
| Alter | 18+ (Kern: Geburtsjahr im Fragebogen; App: Geburtsdatum im Steckbrief, `AgeRule`) |
| Daten | Beispiel-Dienst auf dem iPhone (`SampleDatingService`, JSON in Application Support), Server folgt (H2) |

## Wünsche an den Kern
- `TabShell` mit frei belegbarem Mittelknopf (heute eigene Leiste in `Views/RootView.swift`).
- `ScanFlowConfig`: feste Zusatzbilder, die mit dem Kamerafoto mitgehen (heute: eigenes Selfie + `presetImages`, „Neues Foto“ im Ergebnis darum über die App).
- `AgeGate` mit genauem Geburtsdatum (heute nur Geburtsjahr).
