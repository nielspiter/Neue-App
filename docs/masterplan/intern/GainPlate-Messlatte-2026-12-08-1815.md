# GainPlate gegen die Messlatte: sechste vorläufige Bewertung (8.12., 18:15, nach dem vierten Belegfoto-Lauf)

Unabhängige Durchsicht (nur gelesen), abgelegt von Konto 1 Dauerlauf GainPlate.

- **Maßstab:** `docs/MESSLATTE.md` (Fassung 3.2, Nr. 38a, Freigaberegel Nr. 11). Eigenes Soll erstmals nach der **neuen**
  `Apps/GainPlate/SOLL.md` (Masterplan Nr. 1: P1–P11, V1–V3, X1–X8).
- **Code-Stand:** rszyxa, App-Code `33dadb47` (GP-0242); danach nur Fotos `a8ac21d6` und LIESMICH (GP-0244).
- **Fotos:** Lauf 48116867167 am Stand `33dadb47`, 101 Fotos. Bedingung 2 (neuer als Code) **erfüllt**
  (`git diff 33dadb47 a8ac21d6` ändert nur `qa/privat/GainPlate-auswahl-1.enc`); Bedingung 1 (gesehen) fehlt.
- **CI (Berichtigung durch Konto 1):** Die Durchsicht schrieb, die Tests zu GP-0230–0242 seien nie gelaufen. Das stimmt nicht:
  Jeder PR hatte einen grünen PR-Lauf („App bauen (GainPlate)“ mit Tests, auf dem Merge mit rszyxa): 468 (2063b89a), 469
  (48091087279), 470 (48093122530), 471 (48091936613), 472 (48095922206), 486 (48111784042); 482/483/484/485/489/491 nur Doku.
  Richtig ist: Nach dem Einmischen mit [skip ci] gab es keinen eigenen Lauf auf dem zusammengeführten Stand `33dadb47`.

## Punkte

- Teil A: A1, A2 offen; A3–A21 teilweise (Fotos ungesehen). 19 von 42 → **18,1**
- Teil B1: B1.1–B1.4 teilweise (B1.2 neu mit Foto). 4 von 8 → **10,0**
- Soll (neu): Pflicht 10/22 (P6 offen), Vorsprung 3/6, Vermeiden 6/16 (X3 an F1/E10, X7 an F13 offen) → 19 von 44 → **17,3**
- **Summe 45,4** (−1,5 gegenüber 46,9 nur wegen der neuen Soll-Zählung; nach alter Fassung 46,9).

## Lücken, nur in `Apps/GainPlate` behebbar ([F] = Gewinn erst nach Ansehen der Fotos)

1. Prüfliste Nr. 3 ohne Circa-Hinweis (Nr. 38a) – `Z2BelegChecklist.swift`. [F]
2. Teil-B-Prüfliste auch für B1.1 (Ergebnis im Fotolauf fest) und B1.4 (Liste „darf nicht zeigen“). [F]
3. KI-Dienst im Eintrag beim Speichern festhalten statt beim Anzeigen lesen (`Z2EntrySource.swift`), Nr. 37/9.
4. „Fastentag“/„fasting day“ als Suchwort (`Localizable.strings:2911`) gegen X8.
5. Kamera-Satz 499 Zeichen in größter Schrift prüfen (erst nach Ansehen von Foto XXL-2). [F]

Sonst keine echten Bau-Lücken; Rest hängt an Fotos, Geld (G-15), Kern (PR 488) oder Inhaber (F1, F4, F5, F9, F10, F11, F13, F14, E5, E10).

## Freigabe nach Nr. 11

**Nein:** 45,4 < 85; A1/P6 offen; Freigabetest gesperrt; Fotos ungesehen; kein CI-Lauf auf dem zusammengeführten Stand;
Technik-Rundgang, Datenblatt-Mitschnitt, Direktvergleich fehlen; Stufe 2 im App Store aus; Ja des Inhabers fehlt.
