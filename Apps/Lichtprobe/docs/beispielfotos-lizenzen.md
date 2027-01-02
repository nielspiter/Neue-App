# Beispiel- und Prüffotos Gradino: Herkunft und Lizenz

Gemeinfreie Fotos (CC0 oder Public Domain) und mit KI erzeugte Beispielbilder, verkleinert.

## In der App (`Resources/Beispiele`)

Quelle „imazen-26“: https://github.com/imazen/imazen-26-originals, eigene Fotos des Urhebers („lilith“), je Datei als „PD-own“ (gemeinfrei) geführt.
Quelle „GB82“: https://github.com/gianni-rosato/gb82-image-set, CC0 1.0.
Übrige aus `qa/beispielfotos/` (dort Urheber und Quelle).

| Datei | Vorlage | Lizenz | verändert |
| --- | --- | --- | --- |
| beispiel-brandung.jpg | imazen-26 Nr. 11402 | Public Domain | nein; die Schieflage (4,3°) ist echt |
| beispiel-meer.jpg | dieselbe | Public Domain | Ausschnitt im Hochformat, vergrößert, leicht geschärft, auf 2,5° Schieflage gedreht und 2 Blenden dunkler gemacht |
| beispiel-meer-satt.jpg | dieselbe | Public Domain | ähnlicher Ausschnitt, auf 7° Schieflage gedreht, ebenso dunkel, dabei kontrastreicher und farbiger gerechnet (neue Gestaltung des Starts) |
| beispiel-strand.jpg | lichtprobe-strand.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | 4° schief gemacht; die Personen gibt es nicht |
| beispiel-portraet.jpg | lichtprobe-portraet.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | Person und Raum 0,85 Blenden dunkler, Fenster 0,65 Blenden heller gemacht (Gegenlicht); die Frau gibt es nicht |
| beispiel-wanderung.jpg | lichtprobe-wanderung.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | Ausschnitt |
| beispiel-kueche.jpg | lichtprobe-kueche.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | Ausschnitt |
| beispiel-hund.jpg | lichtprobe-hund.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | Ausschnitt |
| beispiel-strasse.jpg | lichtprobe-strasse.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | verkleinert |
| beispiel-see.jpg | lichtprobe-see.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | verkleinert; die Personen gibt es nicht |
| beispiel-markt.jpg | lichtprobe-markt.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | Ausschnitt 4:3 |
| beispiel-hell.jpg | finmetra-fluss.png | Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026 | Ausschnitt, knapp 2 Blenden heller und etwas kontrastreicher gemacht (Himmel ausgefressen) |
| beispiel-kuehl.jpg | imazen-26 Nr. 11488 | Public Domain | nein |
| beispiel-regenbogen.jpg | imazen-26 Nr. 11409 | Public Domain | 1 Blende heller gemacht |
| beispiel-rose.jpg | imazen-26 Nr. 11430 | Public Domain | nein |
| beispiel-katze.jpg | Pfotencheck/demo-katze.jpg | CC0 | nein |
| beispiel-kaefer.jpg | Entdeckerfuchs/demo-kaefer.jpg | CC0 | nein |
| beispiel-katze-verwackelt.jpg | qa/beispielfotos/Pfotencheck/demo-katze.jpg | CC0 | Bewegungsunschärfe in eine Richtung gerechnet |
| beispiel-schildkroete.jpg | imazen-26 Nr. 11535 | Public Domain | nein |
| beispiel-blueten.jpg | imazen-26 Nr. 11438 | Public Domain | nein |
| beispiel-fruehstueck-verwackelt.jpg | qa/beispielfotos/Bauchgefuehl/demo-fruehstueck.jpg | CC0 | Bewegungsunschärfe in eine Richtung gerechnet |

In der App rechnet Gradino einige davon zum Zeigen dunkler (−2 Blenden: wanderung, kueche, hund, strasse, markt, rose).
Das geschieht nur für Bildschirmfotos, für die Vorher/Nachher-Paare (Bezahlseite, leeres Archiv, Profil) und für das Raster der Serie vor der Auswahl. Auf der Bezahlseite und bei der Serie steht dort, dass die Beispiele absichtlich abgedunkelt sind.
Die Vorlagen macht `tools/beispielbilder.py` aus den erzeugten Fotos (Zweig `claude/freie-fotos`, Ordner `erzeugt/`), die Paare und Streifen danach `tools/beispielpaare.py`.

`paar-<Name>-vorher.jpg`, `paar-<Name>-nachher.jpg`, `streifen-meer.jpg` und `raster-serie.jpg` (20 Ausschnitte, spaltenweise 2 bis 0 Blenden dunkler, `tools/serienraster.py`) sind aus den Fotos oben vorgerechnet (gleiche Herkunft), damit die Bilder sofort da sind.
`testFertigeBeispieleZeigenWasDieAppRechnet` und `testSerienRasterZeigtDieBeispiele` vergleichen sie mit dem, was die App selbst rechnet. Wer die Formeln ändert, muss sie neu rechnen.

## Nur im Testpaket (`Tests/Pruefsatz`, nicht in der App)

27 Handyfotos (640 px) und zwei unveränderte iPhone-Fotos mit HDR, alle aus imazen-26, Public Domain („PD-own“). Die Zahl am Anfang des Dateinamens ist die Nummer dort;
`iphone17pro-hdr.heic` = Nr. 11516, `iphone13pro-hdr.heic` = Nr. 11069. Auswahl ohne Ansehen: jedes sechste Foto der Teile „validate“ und „test“.

`Tests/Vorlagen/gegenlicht-montage.jpg`: früheres Beispiel, GB82 „girl“ vor GB82 „reflect“, CC0; Person dunkler gemacht, Himmel dahinter weichgezeichnet. Nur noch zum Prüfen der Schattenkarte.
