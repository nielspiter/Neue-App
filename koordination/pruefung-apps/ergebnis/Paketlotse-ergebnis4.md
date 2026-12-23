# Paketlotse (Pakuno): Ergebnis Lauf 4

- Zweig: `claude/paket-leitbild` · Commit: `0e262e026a48e9d344af58338a3e1a6fcf2fa395`
- Bau und Tests: Lauf 51238187909, grün, 34 Tests, 0 Fehler (Prüf-Zweig, Unterschied nur `scripts/aktive_apps.txt`)
- Fotolauf: 51239861458, grün, volle Serie · Foto-Zweig `claude/pruef-paketlotse`, `docs/screenshots/Paketlotse-*.jpg`
- Entwürfe: `scratchpad/entwurf4/Paketlotse/` (v1, v2 neben dem alten Bildschirm)
- „umgesetzt“ bei Design heißt: auf den neuen Fotos angesehen, sofern im Rest nichts anderes steht. Nichts auf einem echten iPhone geprüft.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O1 | umgesetzt | Taste „Heute wieder in Zustellung“ im Detail und im Kontextmenü (`canRepeatDelivery`); Tests `testOutForDeliveryCanBeRecordedAgainToday`, `testRepeatIsOnlyOfferedForDelivery` | Taste auf keinem Foto |
| D1 + neu gedacht: Detail | umgesetzt | Abholschein, „Abgeholt“, „Bei DPD ansehen“ ohne Rollen; Foto 2d | – |
| D2 | umgesetzt | ein Loch je Tag, 6 gefüllt bei „Noch 6 Tage“, hell und dunkel; Test `testHolesCountTheDays` | über 14 Tage neutrale Linie; Abreißen nur am iPhone sichtbar |
| D3 | umgesetzt | weiß, Haarlinien, überall „In Zustellung“; Foto 2c; Test `testStatusHasOneName` | Stationen beginnen nicht genau am Rand |
| D4 + neu gedacht: Retoure | umgesetzt | „Neue Retoure“ als Schein mit Löchern bis zur Frist, Titel ganz lesbar, Speichern unten; Fotos 4b, 10-neue-retoure | Abweichung: Ist nichts kopiert, entfällt „Einsetzen“ und „Scannen“ ist der eine Knopf. Beide nebeneinander auf keinem Foto |
| D5 | umgesetzt | Code zuerst, dann Frist, dann Ort; Test `testHouseNumberStaysWithTheStreet`; Fotos 10-* | – |
| D6 | umgesetzt | Kerben, Rand, „entspricht 0,83 € im Monat“; Foto 7 | – |

## Offen
- **Foto 2-sendungen ist wieder ganz weiß** (App lief, Ansicht blieb leer). Englisch und größte Schrift zeigen denselben Bildschirm richtig. Bei Boerse war es in diesem Lauf ein anderer Bildschirm (5-ausschuettungen); das spricht für den Simulator, bewiesen ist es nicht. Bitte am iPhone beim Start darauf achten.
- Kleine Nachbesserung nach den Fotos, **nicht eingespielt, nicht gebaut** (je App war nur ein Lauf erlaubt): `scratchpad/bau/Paketlotse-naechster-lauf.patch`: etwas mehr Luft unter der Lochlinie der Retoure.
- P3, P5 (Inhaber) und P4/N4 (12 Webadressen am iPhone öffnen): unverändert.
