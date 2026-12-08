# GainPlate gegen die Messlatte: siebte vorläufige Bewertung (8.12., 19:45, nach GP-0245 bis GP-0249)

Unabhängige Durchsicht (nur gelesen), abgelegt von Konto 1. **Zwischenstand**; die maßgebliche Bewertung folgt nach der
Sichtprüfung der Fotos (Zugang 2).

- **Maßstab:** `docs/MESSLATTE.md` 3.2 (Nr. 33, 38a, Freigaberegel Nr. 11); Soll nach `Apps/GainPlate/SOLL.md` (Masterplan Nr. 1).
- **Code-Stand:** rszyxa, letzter App-Code `74ebc6ab` (GP-0245), danach `351ae5b6` (nur SOLL), Fotos `27b7fc55`, LIESMICH GP-0249.
- **Fotos:** Lauf 48134594068, 101 Fotos; Bedingung 2 erfüllt, Bedingung 1 (angesehen) fehlt.
- **CI:** PR 493 (48127997334) und PR 496 (48130575836) grün; Merge-Stand von 496 in App/Kern/Proxy gleich `74ebc6ab`.
  Kern-Tests zu PR 488: **Berichtigung (Koordinator, 19:46, nachgeprüft):** liefen grün auf dem eigenen Zweig
  `claude/konto1-kern-ausweichwege-lauf` (Stand = PR-488-Kopf), Lauf 48126395776 „Kern-Tests“ success, inkl.
  `AlternateEntriesTests`. Die Durchsicht hatte nur die PR- und Push-Läufe gesehen.

## Punkte

- Teil A: A1, A2 offen; A3–A21 teilweise → **18,1**
- Teil B1: B1.1–B1.4 teilweise (Prüflisten vollständig, Fotos ungesehen) → **10,0**
- Soll: Pflicht 10/22, Vorsprung 3/6, Vermeiden 7/16 (**X8 neu erfüllt**: kein „Fastentag“, Wächter-Test `Z2Gp0247NoFastingWordTests`) → **18,2**
- **Summe 46,3** (+0,9 gegenüber 45,4; streng „nur Code = teilweise“ gezählt 45,4).
- Tipper (Nr. 33): laut Code 3 statt 4 (GP-0245), ohne Punktwirkung, am Gerät nicht gezählt.

## Lücken nur in `Apps/GainPlate` ([F] = nach Ansehen der Fotos)

1. KI-Dienst beim Speichern festhalten – bewusst zurückgestellt (Begründung `GainPlate-Umsetzung.md`, 18:25).
2. Tipper/Zeit gegen KI-Chat messen – braucht Gerät/Simulator.
3. Größte Schrift an der Kamera (Satz ~500 Zeichen + Reihe mit drei Knöpfen untereinander). [F]
4. Doku: `SOLL.md` X8-Zeile und Kopf/Punktzahl veraltet; `screenshots.txt` Zeile `14k-suche-fastentag` sucht noch „Fastentag“.

Sonst keine echten Bau-Lücken; Rest hängt an Fotos, Geld (G-15) oder Inhaber (F1, F4, F5, F9, F10, F11, F13, F14, F15, E5, E10).

## Freigabe nach Nr. 11

**Nein:** 46,3 < 85; A1/P6 offen; Freigabetest gesperrt; Fotos ungesehen; Technik-Rundgang, Datenblatt-Mitschnitt,
Direktvergleich fehlen; kein Lauf auf dem zusammengeführten Stand; Stufe 2 im App Store aus; Ja des Inhabers fehlt.
