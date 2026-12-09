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

## Nachtrag 9.12.2026 03:20 UTC (Konto 1, GP-0263/GP-0266a): Nr. 33 Tipper gemessen

Im Simulator gemessen (UI-Test `Apps/GainPlate/UITests/FotoBisEintragUITests.swift`, Nachweis-Lauf 48217117244 auf
`claude/gp-0263-tipps-uitest-lauf`): **Foto = 4 Tipps**, nicht 3 wie oben „laut Code“. Weg: Mitte → Auslöser → Karte
„Ansehen und eintragen“ auf Heute → „Ins Tagebuch eintragen“. Grund: In der neuen Oberfläche schließt der Foto-Ablauf nach
dem Auslöser (`handOff`, P4), das Ergebnis liegt als Karte auf „Heute“. G-23 („höchstens drei Aktionen“) ist damit nicht
erfüllt. Texte berichtigt (PR 540). Umbau auf 3 mit sichtbaren Werten vor dem Speichern: GP-0266. Punktwirkung erst in der
nächsten maßgeblichen Bewertung.

**Nachtrag 9.12.2026 04:40 UTC (Konto 1, GP-0266/0267/0268):** Nach GP-0266 (fertige Karte auf „Heute“ zeigt die geschätzten
Werte und „Ins Tagebuch eintragen“, PR 544) gemessen: **Foto = 3 Tipps** (UI-Test mit Grenze 3, Nachweis-Lauf 48227123467,
alle UI-Tests grün). G-23 im Simulator erfüllt; am Gerät nicht gezählt. Texte wieder auf 3 (PR 547).
