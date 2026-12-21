# Lichtprobe (Gradino) · claude/fotobearbeitung-leitbild · e6c8a5f50
Urteil: Die Bildverarbeitung ist echt, arbeitet aber in 2 von 4 Korrekturen verkehrt herum: Der Horizont wird schiefer, „wärmer“ macht blauer. So nicht testreif.
Pfade: S = Apps/Lichtprobe/Sources. Zusätzlich gemessen an den eigenen CI-Bildern docs/screenshots/Lichtprobe-3/4/5/6.jpg (gleicher Zweig).

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Befund Horizont (Betrag in Grad) | SOLL 1.1 | geht | Befund.swift:158; Beispielbild 2,39°, Anzeige 2,4° |
| Hilfslinie Horizont im Bild | SOLL 1.1 | halb | LichtView.swift:281: Linie fällt nach rechts, der Horizont steigt (Bild 3) |
| Horizont richten | SOLL 1.2 | Schein | Befund.swift:93,171-175: vorher 2,39°, nachher gemessen 4,87° (Bild 5); Text „gerade gerichtet“ |
| Farbe wärmer/kühler | SOLL 1.2 | Schein | Befund.swift:190-195: Himmel Blau/Rot 1,41 → 1,65 bei „0 = Vorschlag wärmer“, +1 → 1,68 (Bild 4) |
| Zu dunkel/zu hell | SOLL 1.1/1.2 | halb | Befund.swift:52,177-182: siehe P2 |
| Gesicht im Schatten | SOLL 1.1 | geht | Befund.swift:150-157,183-188; Wirkung ungetestet |
| Unschärfe | SOLL 1.1 | halb | Befund.swift:45,160-165: gestochen scharfes Beispielbild gilt als „unscharf“ (Bild 3); Messung auf 768 px, feines Verwackeln unsichtbar; Schwelle laut UEBERGABE Annahme |
| Rauschen, Motiv angeschnitten | SOLL 1.1 | fehlt | BefundArt :22-23 |
| Probestreifen 5 Stufen, Feinregler | SOLL 1.3 | geht | ProbestreifenView.swift:163-194 (Farb-/Horizontrichtung siehe P1) |
| „Farbe nie ungefragt“ | Store-Text, VORSTELLUNG | halb | Einzelbild ja (LichtView:179); Serie ändert Farbe immer: SerieView.swift:197 |
| Serie bis 50, eigener Befund | SOLL 1.4 | halb | verarbeitet und sichert, aber „ansehen“-Bilder sind Sackgasse (SerieView:35,113,223-260); eigenes Beispiel: 11 von 12 „ansehen“ (Bild 6) |
| Serie „alle dieselbe Richtung“ | serie.leer | Schein | SerieView:191-200: jedes Bild einzeln, kein Abgleich |
| Sichern in Fotos als Kopie, volle Auflösung | SOLL 2 | halb | Werkstatt.swift:117-138: volle Pixel, aber Aufnahmedatum, Ort, HDR und weiter Farbraum gehen verloren |
| Original als rückgängig machbare Bearbeitung | SOLL 1.6 | fehlt | nur Kopie; Text sagt es ehrlich |
| Teilen | SOLL 2 | geht | LichtView:186-191,229 |
| Archiv Vorher/Nachher | SOLL 2 | halb | ArchivView: nur Mini-Bilder 480 px, nicht zu öffnen |
| Video bis 60 s | SOLL 1.5 | fehlt | kein Code (für 1.1 vorgemerkt, nicht beworben) |
| 5 Befunde/Woche gratis | SOLL 3 | geht | Werkstatt.swift:26-50 + Test |
| Fehler beim Laden (iCloud ohne Netz) | – | fehlt | RootView.swift:58-59: kehrt stumm zurück |
| Kein Zugriff beim Sichern | – | halb | Einzelbild Hinweis (LichtView:252); Serie meldet „0 Kopien gesichert“ (:216-218) |

Tests: 14 (BefundTests 9, WerkstattTests 5), prüfen nur Zahlenregeln und Zähler. Kein Test wendet eine Korrektur auf ein Bild an; deshalb fiel P1 nie auf.

## Aufgaben
- Lichtprobe-P1 Vorzeichen Horizont und Wärme verkehrt.
  Änderung: Befund.swift: Drehrichtung in anwenden() umkehren, targetNeutral = 6500 − waerme (oder neutral = 6500 + waerme, target 6500); BefundBild-Linie (LichtView:281) auf +wert. Umkehr beim Einbau an echtem Foto gegenprüfen.
  Abnahme: neue Tests: beispiel() richten, erneut messen → |Grad| < 0,8; waerme +600 → Blau/Rot kleiner als vorher, −600 größer. CI-Bild 5: Meer waagrecht. Inhaber: nein
- Lichtprobe-P2 Belichtung nur etwa halb so stark wie nötig: Stufen werden aus sRGB-Werten berechnet, aber linear angewandt. Rechnung: Helligkeit 0,23 → App +1,0, nötig +2,05; danach 0,325 und wieder „zu dunkel“.
  Änderung: Befund.swift: Helligkeit, Gesicht und Ziel linear mitteln/vergleichen (Ziel 0,46 sRGB = 0,18 linear); Tests anpassen.
  Abnahme: Test: gleichmäßiges Bild 0,23 → richten → kein Befund „dunkel“ mehr; ebenso 0,7 → kein „hell“. Inhaber: nein
- Lichtprobe-P3 Unschärfe-Befund unbrauchbar. Änderung: Schärfe am Original in Kacheln (schärfste Kachel) messen, Schwelle mit mind. 20 scharfen und 20 unscharfen Fotos eichen; sonst Befund und „Schärfe ist in Ordnung“ weglassen.
  Abnahme: Test: Beispielbild scharf → kein Befund, mit Weichzeichner 6 → Befund; Fehlerquote ≤ 10 % auf Testfotos. Inhaber: nein
- Lichtprobe-P4 Serie ändert Farbe ungefragt, entgegen Store-Text. Änderung: SerieView:197 mitFarbe: false, Schalter „Farbe mitrichten“. Abnahme: Serie mit Blaustich → waerme 0 ohne Schalter. Inhaber: nein
- Lichtprobe-P5 „N ansehen“ führt ins Leere. Änderung: SerienBildAnsicht: Trotzdem sichern/Weglassen/Probestreifen/nächstes; Fehler und fehlendes Recht melden. Abnahme: Bild mit Befund „unscharf“ lässt sich aus der Serie sichern. Inhaber: nein
- Lichtprobe-P6 Metadaten behalten. Änderung: Werkstatt.swift: EXIF/GPS übernehmen, creationDate/location setzen, P3-Farbraum, HEIC. Abnahme: Kopie steht in Fotos neben dem Original, gleiches Datum. Inhaber: nein
- Lichtprobe-P7 Rechnen im Hintergrund mit Anzeige, Ladefehler anzeigen (RootView:56-63, Pruefung.laden/vollbild laufen auf dem Haupt-Thread; Flag arbeitet wird nirgends angezeigt). Abnahme: Flugmodus + iCloud-Foto → Meldung. Inhaber: nein
- Lichtprobe-P8 Farbstich ist reines Mittel Blau/Rot: jedes Himmel- oder Waldfoto gilt als Stich. Text auf „wirkt kühl/warm“ senken oder neutrale Flächen suchen. Satz „alle dieselbe Richtung“ streichen. Inhaber: nein
