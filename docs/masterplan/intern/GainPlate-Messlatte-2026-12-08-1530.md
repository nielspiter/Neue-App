# GainPlate gegen die Messlatte: fünfte vorläufige Bewertung (8.12., 15:30, nach dem dritten Belegfoto-Lauf)

Unabhängige Durchsicht (nur gelesen), abgelegt von Konto 1 Dauerlauf GainPlate.

- **Maßstab:** `docs/MESSLATTE.md` auf `cznay1`, Kopf „Fassung 3.2“, mit 38a und Freigaberegel Nr. 11.
- **Code-Stand beim Lesen:** `claude/project-thread-rszyxa` bei `5b123b89` (GP-0229, PR 466). Letzter Bildschirm-Code
  `a29d4f66` (GP-0226). Eingemischt seit 14:00: GP-0225, GP-0228, GP-0227, GP-0226, Fotos (`0c60d894`), LIESMICH GP-0231
  (`37b4d16c`, PR 467), GP-0229 (`5b123b89`).
- **Zurückgehalten, nicht gewertet:** PR 438 Nutri-Score (E10), PR 365 Gesundheitswert (F1), PR 392 „Meist zwischen“ (F4),
  PR 390 7 Tage (E5), PR 403 Preise (F9).
- **CI:** `a29d4f66` Lauf 48081446407 „failure“ (Job nicht von einem Mac übernommen). Tests zu GP-0225–0228 damit nicht
  ausgeführt. `5b123b89` Lauf 48090015044 beim Lesen „queued“.
- **Belegfotos:** Lauf 48081453466 am Stand `a29d4f66`, abgelegt mit `0c60d894`, 99 Fotos laut Protokoll. Inhalt
  **ungeprüft** (kein Leseschlüssel, keiner gesucht).

## 0. Zählen die neuen Fotos?

| Bedingung | Stand |
|---|---|
| 1. Gesehen | nein (`LIESMICH.md:11`) |
| 2. Neuer als der letzte App-Code | knapp nein: GP-0229 (`5b123b89`) kam 2 Minuten nach der Ablage; ändert keinen Bildschirm, der Wortlaut kennt keine Ausnahme |
| 3. Ablage | Bilder in `qa/privat/`, LIESMICH unter `docs/qualitaet/GainPlate/` |

Ergebnis: kein Punkt, Bedingung 1 allein reicht dafür.

Was die Fotos auch angesehen nicht belegen könnten: Foto 6 zeigt Beispielpreise 30,99/5,99 (`Recipe.swift:44-45`, F9);
`privat-s2-beleg-a-daten` läuft ohne `-shotFree YES`, belegt also nicht „Export ohne Abo“ (A17).

## 1. Punkte (Kurzfassung)

- Teil A: A1 und A2 offen, übrige teilweise; A13 im Code jetzt ganz (GP-0225), Foto ungesehen. 19 von 42 → **18,1**
- Teil B1: 4 von 8 → **10,0**; B1.2 hat kein Belegfoto.
- Soll: P6 offen, 15 übrige teilweise; 15 von 32 → **18,8** (`SOLL.md` veraltet).
- **Summe 46,9**, ±0 gegenüber 09:20 und 14:00.

Rechenbeispiel, keine Bewertung: angesehene Fotos bestätigen den Code und Lücken 1 und 2 geschlossen → etwa 65.

## 2. Lücken, nur in `Apps/GainPlate` behebbar

[F] = Gewinn erst nach Ansehen der Fotos.

1. A17: Foto „Export ohne Abo“ im Gratis-Zustand (`-shotFree YES`), Zuordnung und Test. [F] ≈ +1,0
2. B1.2: Belegfoto „gemischtes Gericht“ (`result.mixed`), Zuordnung und Test. [F] bis +2,5
3. Prüfliste für Nr. 3 (Circa-Hinweis, `trust.kind.estimated`, Quellzeile, `result.mixed`). [F]
4. Kamera-Satz (DE 499 Zeichen) bei größter Schrift messen und straffen. [F]
5. Quelle (KI-Dienst) auch im gespeicherten Eintrag (`Models.swift:163-164`).
6. LIESMICH Zeile 63: GP-0229 eingemischt.

Vom Inhaber abhängig (nur genannt): A1/F14, F9/PR 403 samt `APP.md:19-20`, E5, F4, F1/PR 365, E10/PR 438.

## 3. Freigabe nach Nr. 11

**Nein:** 46,9 < 85; A1 offen; Freigabetest gesperrt (`SOLL.md:208`), G-15 nicht bestanden; P6 offen; CI am Stand nicht
grün; Technik-Rundgang, Datenblatt-Prüfung, Direktvergleich und Ja des Inhabers fehlen.
