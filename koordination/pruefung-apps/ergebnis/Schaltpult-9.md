# Schaltpult (Zapuno) – Ergebnis 9
- Zweig `claude/fernbedienung-leitbild`. Kern (`Packages/`) und Proxy nicht geändert.
- Programmstand: **36bb7a1e4**. Danach nur Bildschirmfotos (Kopf 1e755d074).
- **Bau und Tests:** Lauf 51677275963 grün, Prüfstand a67d5301e auf `claude/pruef-schaltpult9c`: 154 Tests, 0 Fehler, 1 übersprungen (`testLoeschenNimmtVerwaisteSchluessel`, der Testlauf hat keinen Schlüsselbund).
- **Fotos:** Lauf 51677423402, derselbe Prüfstand a67d5301e, voller Satz: 165 Bilder aus einem Stand. Alle angesehen, geänderte und neue groß, die übrigen in Übersichten und im Bildvergleich mit Runde 8. Veraltete entfernt. Bild 10 ohne iOS-Hinweis. Auf 11 und 31 fehlt der blaue Rahmen um die Modellnummer: Das Foto entstand, bevor die Texterkennung fertig war (in Lauf 1 war er auf 11 da).
- Der Prüfstand weicht nur in `aktive_apps.txt`, der Mac-Sorte in zwei Ablaufdateien (Intel-Mac) und `scripts/screenshots.sh` ab (Tastatur-Hinweise von iOS als gesehen eingetragen).
- Drei Läufe gebraucht:
  - Lauf 1 (Prüfstand ce8deacd0): CI 51651623930 rot, Fotos 51651783515 vollständig. Rot waren zwei Tests, siehe unten.
  - Lauf 2 (72003807a): CI 51669984234 rot, mein Tippfehler im Programm (falscher Rückgabetyp in `LabelScanView`). Den eigenen, noch wartenden Foto-Lauf 51670163806 habe ich abgebrochen.
  - Lauf 3 (a67d5301e): grün.

T = Test, F = Foto, Q = nur am Quelltext. Pfade unter `Apps/Schaltpult/Sources/`.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| S1 | umgesetzt | `Recipe.swift`, ein Eintrag in `tips`, ein Satz in 8 Sprachen. T `testKameraSagtWoDasSchildIst`; F 30a, 30b, 30c | Kamera, Auswertung und Fehlerseiten des Kerns wachsen nur bis Schriftstufe xxLarge, sonst verdeckte der Satz das Schild. Das Ergebnis behält die volle Größe |
| S2 | umgesetzt | `TV/Store.swift` `check()` fragt nach guter Antwort `askPower`; ist er aus: „Bitte am Fernseher einschalten“, nie „bereit“. Umschalter (Samsung, Sony, Roku, Google TV) werden nicht gefragt. T `testPruefenFragtObErAnIst`, `testPruefenFragtUmschalterNicht`; F 32a | Beim ausgeschalteten Beispiel heißt der Knopf „Einschalten“ (Q). Kein echter LG oder Philips |
| S3 | umgesetzt | `lookAgain`: ohne WLAN keine Suche und keine verbrauchte Minute; auf Druck immer, eine laufende Suche wird abgewartet. T `testPruefenSuchtImmerUndNurMitWlan` (mit und ohne WLAN) | – |
| S4 | umgesetzt | `STORE.md`: Italienisch und Niederländisch durchgehend Höflichkeitsform | Nicht von Muttersprachlern gelesen |
| S5 | umgesetzt, anders | Der Test bricht beim ersten Hänger mit einem Satz ab. `continueAfterFailure = false` nicht benutzt: Es wirft in Tests mit `async` eine Ausnahme, die den ganzen Testlauf beenden kann (Erfahrungswissen, hier nicht nachgestellt) | – |
| D1 | umgesetzt | `TurnOnBox`: kein Rahmen, keine Fläche, 20 pt, #12162E / #FFFFFF, nicht tippbar. T `testEinschaltSatzAufDerTafel`; F 22d–22f, 50b, 70b, 82c, 82g, 93d | 320 pt: zwei Zeilen in rund 18 pt, eine Zeile in 20 pt passt dort nicht |
| D2 | umgesetzt | `StageSide`: gelbe Taste an der Stelle von „Prüfen“, auch gesperrt. T `testTonEinschaltenNurWennStumm`, `testTonUndHinweiseAufDerTafel`; F 21a, 52a, 66a, 75a, 83b, 92a | Meldet eine Marke nichts (Samsung, Roku, Google TV), zählt das eigene „Stumm“; Pult und Tafel zeigen dann beide „Ton einschalten“. Es endet bei Lauter, Leiser, Aus und beim Verlassen der App |
| D3 | umgesetzt (gab es noch nicht) | `Views/Arrival.swift`, ausgelöst in `Connector.connect` nur bei einem neuen Fernseher, auch beim Beispiel. Berühren beendet sofort; „Bewegung reduzieren“ blendet nur über; mit VoiceOver entfällt es. T `testZeichenWirdZumPult`, `testAnkunftNurEinmalJeFernseher`; F 20a (30 %), 20b (70 %), 81b, 92d | Bewegung, Abbruch durch Berühren und Tastgefühl nicht am Gerät gesehen. Entfernt und neu verbunden gilt als neuer Fernseher |
| D4 | umgesetzt | `SearchAgainRow`: eine Zeile, 58 pt. F 27, 27a. Derselbe Widerspruch stand auf der Suchseite: dort ebenso behoben, F 25, 25a | – |

## Tafel durchgesehen: Taste oder nicht, und wie es weitergeht
Jedes Tafel-Bild angesehen: an, aus, stumm, ohne Verbindung, ohne Kopplung, gesperrt, offen, ohne Sender, Beispiel; hell, dunkel, 375, 320, größte Schrift (nicht jede Kombination). Ohne Fernseher gibt es keine Tafel, dort steht die Suche mit „Jetzt ist er an“.

| Fund | Behoben |
|---|---|
| Einschalt-Satz sah aus wie eine Taste | D1 |
| Stumm ohne Weg zurück | D2 |
| Leere Kreise „+ Sender wählen“ sahen aus wie Tasten, taten gesperrt aber nichts | Sind alle leer, sind sie Tasten und das Schloss fehlt, denn es gibt nichts zu schützen. Nach dem ersten Sender bleiben die anderen offen. F 36, 66b, 92c |
| Schloss angetippt: nur „2 s halten“, ohne wozu, nach 2 s weg | Daneben „Schloss 2 Sekunden halten, um Sender zu ändern“, 4 s lang. F 36a, 83c |
| Ausgeschaltet: Tippte man auf „ARD“, stand kurz „ARD“ im Fernseher, obwohl er aus war | Es bleibt beim Satz. T `testTasteAnAusgeschaltetenZeigtNichts` |
| Hinweise klein und grau | 17 pt in Textfarbe |

Ohne Befund: „Prüfen“, „Koppeln“, „Ein“, „Aus“, „Zurück zum Pult“. Die grauen Tasten sind bei „aus“ absichtlich tippbar: Jede fragt nach, ob er wieder an ist.

## Der Test `testAbrissNachDemSenden`
In Lauf 1 wieder rot, zum zweiten Mal in zwei Runden: Nach 3 s kam 8 s lang keine Anfrage an. Im selben Lauf brauchte `testPfeileStehenGleichHoch` (reine Rechnung) 7,4 s, wie in Runde 8. Das spricht weiter für einen stockenden Mac. Neu benutzt der Test 127.0.0.1 statt „localhost“; seitdem ein Lauf grün. **Bewiesen ist die Ursache nicht.** Der zweite rote Test war mein neuer `testZeichenWirdZumPult`: Er verglich Kommazahlen auf exakte Gleichheit, jetzt auf 0,01 pt genau.

## Geänderte Tests
145 → 154: 9 neue, keiner entfernt, keine Erwartung gelockert. `testEinschaltSatzAufDerTafel` prüft den neuen Satz, der Kontrast-Test zwei Farbpaare mehr. Drei Tests zur Suche geben jetzt eine WLAN-Adresse vor, weil ohne WLAN nicht mehr gesucht wird.

## Entwürfe
`/tmp/claude-0/s/817574311366/scratchpad/entwurf7/Schaltpult/` (D1 bis D4 als HTML und Bild). Bei D3 verdeckten die Formen im ersten Entwurf den Fernseher; jetzt wandern sie erst hinaus und wachsen dann.

## Nicht geprüft
Kein echter Fernseher, kein echtes iPhone, kein VoiceOver, kein Tastgefühl, keine laufende Bewegung (nur Standbilder), „Bewegung reduzieren“ nur am Quelltext, echte Kamera mit den vier Ecken des Kerns, kein echter Kauf. Neue Übersetzungen nicht von Muttersprachlern gelesen.
