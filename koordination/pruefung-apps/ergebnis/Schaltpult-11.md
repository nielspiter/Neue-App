# Schaltpult (Zapuno) – Ergebnis 11
- Zweig `claude/fernbedienung-leitbild`, Kopf **a02b2dc92**. Programmstand **dfc2f4356**, danach nur Fotos. Kern und Proxy nicht geändert.
- **Lauf 1** (Prüfstand 5d72d6213, Stand c81231b4e): Tests 51857901818, Fotos 51858024565. **Lauf 2** (9b2b06214, Stand dfc2f4356): Tests 51865731493, Fotos 51865935281. Beide im ersten Anlauf 178 Tests, 0 Fehler, 1 übersprungen (`testLoeschenNimmtVerwaisteSchluessel`, kein Schlüsselbund). Zwei von drei Läufen verbraucht, Intel-Macs.
- Fotos: 187, voller Satz aus Lauf 2. In Lauf 1 die geänderten und die meisten übrigen angesehen, in Lauf 2 alle 28 Bilder, die sich noch einmal geändert hatten.

T = Test, F = Foto, Q = nur am Quelltext.

| Punkt | Stand | Beleg |
|---|---|---|
| **U1** Weitersuchen | umgesetzt | Ohne Treffer beginnt von selbst der nächste Durchgang, nach 30 s ist Schluss („Nichts gefunden“). Ein Balken zeigt, wann. „Abbrechen“ führt zu „Suche beendet“ mit „Nochmal suchen“. Ohne WLAN nur ein Durchgang. T `testFindetDenErstJetztEingeschalteten`, `testSucheAbbrechen`, `testOhneWlanKeinWeitererDurchgang`, `testBalkenDerSuche`; F 05, 26, 26a |
| **U2** Mediathek | umgesetzt | Ladezeichen im Rahmen, „Foto wird geladen …“, Auslöser gesperrt, „Abbrechen“. Ein spätes Bild wird verworfen. T `MediathekTests` (3) prüfen das am Lade-Baustein, nicht an der Zählung selbst; die Sperre im Ablauf (`take`) ist Q. F 30l, 30m |
| U2, kein Foto beim Auslösen | umgesetzt | Satz statt Blitz (Q) |
| Oliv im Dunkeln (3 Prüfer) | umgesetzt | Ton und Sender neutral, Farbe nur in Zeichen, Wort und Pegel; auch der Fernseher und die Ankunft ohne Oliv. Der blaue Ring bleibt, ihn nannte niemand als Mangel. T `testKeinOlivImDunkeln`; F 90, 90b, 90d, 92, 92d |
| Minus auf der Kante (3) | umgesetzt | Eigener schmaler Pegel am Außenrand (2 von 3 Vorschlägen). T `testPegelBeruehrtKeinZeichen` (0/18/50/100, alle Größen, 8 Sprachen); F 01, 13, 35b, 63, 81a |
| Zahl im Fernseher bei „Lauter“ (3) | umgesetzt | „18“ über der Füllung statt des Lautsprechers. **Dreht eine Vorgabe aus Runde 10 um**; Mehrheit der Prüfer. F 35a, 90b |
| Suche: untere Hälfte leer (2) | umgesetzt | Fernseher größer, die drei Wege unten. T `testSuchePasstAufDenSchirm`; F 05, 67a, 85 |
| „Ich“: Kaufknopf (2) | umgesetzt | Eine antippbare Fläche, „Alle Daten löschen“ ohne Rollen lesbar. F 14, 58 |
| Bezahlseite: Fernseher schmal (2) | umgesetzt | Von Rand zu Rand; Kleingedrucktes deutsch und niederländisch gekürzt. F 07. Auf 320 pt bricht es französisch und polnisch weiter um |
| Größte Schrift | umgesetzt | Mehr Luft auf „Ich“, Suche und in niedrigen Ton-Säulen. F 56, 58, 69a, 81a, 86b |
| **Test mit 25 s** | umgebaut | `testNeuKoppelnUebergehtDenSchluessel` nutzt eine nachgebaute Leitung, die sofort antwortet; keine Uhr mehr. Prüft dasselbe, dazu den Wert des alten Schlüssels. Die echte Leitung mit Schlüssel prüft weiter `LGBereitschaftTests`. Dafür nimmt `LGClient` seine Leitung jetzt von außen (`TVLine`); die App nutzt dieselbe wie bisher |

## Bewusst weggelassen
- Neue Bewegungen des Fernsehers (Punkt fliegt, Name schiebt sich hinein; 3 Prüfer): Auftrag sagt „kein neues Markenzeichen“. Sendername, Pfeil und Tonstand antworten schon.
- Nur von einem Prüfer: Rand am laufenden Sender, „Ansicht gesperrt“, Namen in den Fernsehern der Bezahlseite, „Verbinden“ in voller Breite, höhere Gerätezeilen.

## Tests
168 → 178: 10 neue, keiner entfernt. Geändert: `testZeichenAufFlaechen` (der Ton im Fernseher zählt dunkel jetzt zu den hellen Flächen; das Paar „Ton auf der Füllung“ entfiel, dort steht nichts mehr) und `testTippenUndWischenPasst` (Abstand zur alten Kante, ersetzt durch den schärferen Pegel-Test). `testNichtsGefundenErstNachEinerWeile` gibt nur das WLAN vor.
Texte: 3 neue Schlüssel, 2 gekürzt, 8 Sprachen, `check_strings.py` „Übersetzungen OK“.

## Nicht geprüft
- Suche in einem echten WLAN mit einem gerade eingeschalteten Fernseher; Foto wirklich aus iCloud; echte Kamera; VoiceOver; Bewegungen; echter Kauf.
- Neue Übersetzungen nicht von Muttersprachlern gelesen. Ob die Prüfer jetzt 9 geben, ist offen.

Fotos: `/tmp/claude-0/s/817574311366/scratchpad/bau/sp11/l2/docs/screenshots/`
