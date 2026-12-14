# Wegbuch (Projekt „fahrtenbuch“)

**Zweck:** Fahrtenbuch auf dem iPhone. Jede Fahrt landet im Eingang und ist mit einem Wisch eingeordnet, bevor die 7-Tage-Frist
abläuft; Änderungen bleiben sichtbar (Prüfsummen-Kette), Monatsbericht als PDF. Leitbild: Driversnote (nur Ablauf, eigenes Aussehen).

| Feld | Wert |
| --- | --- |
| Zielgruppe | Selbständige mit Firmenwagen, Angestellte mit Dienstwagen, Kilometer-Abrechner (DE zuerst) |
| Bundle-ID | `com.nielspiter.wegbuch` |
| Proxy-ID | keine (erster Stand ohne KI; später `odometer` für das Tacho-Foto) |
| Abos | `wegbuch.premium.yearly` 44,99 € · `wegbuch.premium.monthly` 5,99 € · 7 Tage gratis · kein Wochenabo (Vorschlag, Geld entscheidet der Inhaber) |
| Gratis | 15 neue Fahrten im Monat; Lesen und Export gespeicherter Fahrten immer |
| Aufbau-Variante | dock · bar · tiles · links · planThenMain · timeline · calm · none · cards · filled · block, solid · tinted · default, semibold |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL (`werkzeuge/texte.py`), Sprachauswahl unter Mehr |
| Alter / Hinweise | kein Mindestalter; Hinweis „Finanzamt entscheidet“ in Bericht und Hilfe; nie „anerkannt“ |

## Datenblatt (was das iPhone verlässt)
| Daten | Verlässt das iPhone? |
| --- | --- |
| Fahrten, Kilometerstände, Fahrzeuge, Orte, Arbeitszeiten | nein |
| PDF/CSV | nur, wenn der Nutzer selbst teilt |
| Standort, Bewegung (nur mit Schalter „Fahrten automatisch erkennen“, Abo, Standard aus) | Standortpunkte bleiben auf dem iPhone und werden nach der Fahrt gelöscht; gespeichert werden Start, Ziel, Zeiten, km. Für die Adresse gehen Start- und Zielpunkt an Apples Kartendienst (CLGeocoder) |
| Kamera, KI | in diesem Stand nicht genutzt |

## Offen
- Automatische Fahrterkennung gebaut 14.12. (`Sources/AutoTrip.swift`, `AutoTracker.swift`, nicht kompiliert); Datenschutzseite `docs/wegbuch/` um Standort ergänzen. Danach Tacho-Foto (Proxy-Rezept `odometer`), 1-%-Vergleich (Entwurf Bericht A2), Österreich.
- Zeile in `docs/VARIANTEN.md` und Eintrag in `scripts/aktive_apps.txt` (für den Prüflauf) durch die Steuerung.
- Steuerberater-Prüfung der Annahmen (`ANNAHMEN.md`) vor der Veröffentlichung.

## Wünsche an den Kern
- W5: Zahl am Reiter (`TabShell`), heute behelfsweise „Eingang 3“ im Titel.
- `SealedBook.current` entschlüsselt mit Standard-Datumsformat, `encode` nutzt Millisekunden: Apps müssen Zeiten als Zahl speichern (so gelöst).
- Sprachauswahl auch für Kern-Texte (Auftrag 04:40 an den Kern).
