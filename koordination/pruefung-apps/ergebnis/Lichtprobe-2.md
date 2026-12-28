# Lichtprobe (Gradino) – Bau Runde 2, 28.12.
Zweig `claude/fotobearbeitung-leitbild`: Programmstand `79f5c8687fb47d146eea9022862250b0b75e6a67`, Fotosatz `1feaa9bb05a8e14c093ddfba78b3d3e6ae7885ad` (danach nur Bilder und `screenshots.txt`). Kern unverändert, keine Neugestaltung. Tests in `Tests/NachUmbauTests.swift` (21).

## Punkte
| Punkt | Änderung | Test |
|---|---|---|
| N1 Laden abbrechen | Verweis „Abbrechen“; spät Eintreffendes wird verworfen, das vorige Foto bleibt | `testLadenAusICloudLaesstSichAbbrechen`, `testAbbrechenBehaeltDasVorigeFoto` (der Knopf selbst nur am Foto) |
| N2 Horizont | Horizont und Helligkeit immer von Hand einstellbar, ohne Befund 4°/2°/Original/2°/4° | `testHorizontIstImmerEinstellbar`, `testDrehenOhneBefundGehtInBeideRichtungen`, `testVonHandGedrehtKommtInDerDateiAn` |
| N3 Datenschutz-Datei | C617.1 ergänzt, `STORE.md` neu | `testDatenschutzDateiNenntDateiZeiten` |
| Feinregler | geht auch gegen den Vorschlag | `testSchieberGehtAuchGegenDenVorschlag` |
| Uhrzeit im Archiv | wieder da | `testArchivZeigtTagUndUhrzeit` |
| K1 | ohne Änderung keine zweite Kopie | `testOhneAenderungEntstehtKeineZweiteKopie` |
| K2 | „Farbe mitrichten“ lässt Gesichertes in Ruhe | `testFarbeMitrichtenLaesstGesichertesInRuhe` |
| K3 | Kopfzeile sagt Prüfen oder Sichern | `testKopfzeileSagtSichernOderPruefen` |
| K4 | Serie abbrechen, Rückfrage vor neuer Serie | `testPruefenEinerSerieLaesstSichAbbrechen`, `testSichernEinerSerieLaesstSichAbbrechen`, `testNeueSerieFragtNurBeiUngesichertem` |
| K5 | leeres Archiv nennt die Ausnahme Serien | `testLeeresArchivNenntDieAusnahme` |
| K6 | angetippte Stufe bleibt | `testAngetippteStufeBleibtBeimOeffnenDerFarbe` |
| K7 | Archiv erst nach Sichern oder Teilen | `testArchivErstNachDemSichernOderTeilen`, `testUnveraendertesUndBeispielKommenNichtInsArchiv`, `testGleicheEinstellungBleibtGesichert` |
| K8 | eigene Fehlermeldung beim Teilen | `testTeilenHatEineEigeneFehlermeldung` |
| K9 | „Abo verwalten“ nur mit Abo | `testAboVerwaltenNurWennEsEinAboGibt` |
| K10, K11 | Store-Texte, Datenschutz- und Hilfeseite in 8 Sprachen; Platzhalter des Inhabers gelassen | gelesen, kein Test |

**Ein alter Test umgestellt:** `testUnscharfesSerienBildLaesstSichTrotzdemSichern` erwartet wegen K1 ohne Änderung `.belassen`, mit Änderung `.gerichtet`.
**Fehlalarme,** unter Linux mit denselben Fotos: 0 von 56, wie vorher. Lockerere Schwellen (20 Einstellungen) erkannten kein weiteres gedrehtes Foto (weiter 4 von 20) und brachten Fehlalarme; darum ist die Erkennung unverändert.

## Läufe
- CI 52145611248: rot, 1 von 112 Tests; die Wartefrist im Test war für den langsamen Mac zu kurz. Frist erhöht.
- CI 52163275883: grün, 112 Tests, 0 Fehler, 1 übersprungen (`testHdrBleibtErhalten`). Kern-Tests liefen nicht.
- Fotolauf 52185199850: rot durch die Zeitgrenze, aber **alle 75 Bilder entstanden**. Das letzte war um 04:43:35 fertig, der Abbruch kam um 04:43:36. Bilder über den Prüfzweig (`660acbb09`) geholt; der Download am Lauf ist aus dieser Umgebung gesperrt.
- Fotolauf 52258152953: läuft, holt 07, 19, 22, 22b, 29, 29b, 29c, 29d (Zweig `claude/pruef-lichtprobe2`, `0084694e8`).

**Warum so lange:** Kein Foto hing; das Ergebnis-Kennzeichen kam jedes Mal. Der Mac war langsam und alles lag auf einem Teil: 14 Min bis zum ersten Foto, 9 Min Fehlersuche beim ersten Bild, 12 Min Wechsel aufs kleine iPhone, sonst im Schnitt gut anderthalb Minuten je Foto, Serien 2 bis 4 Min (zwölf Fotos werden wirklich gemessen). Vorschlag für den nächsten vollen Satz: `teile` 3, ohne `auswahl` (`auswahl` erzwingt einen Teil).

**„Archiv leer“ ist nicht leer.** Es war das erste Foto nach dem Start des Simulators. Der Auszug zeigt den Hauptfaden wartend, nicht hängend; nach frischem Start war das Bild gefüllt. 34 und 35 (dieselbe Seite auf Französisch und Polnisch) kamen sofort. Warum der erste Start weiß blieb, ist nicht bewiesen; am Gerät beim ersten Öffnen darauf achten.

## Bilder
Alle 75 angesehen (auf Übersichtsblättern), 72 übernommen, die 24 alten ersetzt. Drei zeigten nicht ihr Motiv, die Ursache lag bei den Foto-Schaltern:
- 22 und 22b: Der Start liest den Gratis-Rest, bevor der Schalter ihn setzt, und zeigte den Stand des vorigen Fotos. In `screenshots.txt` umgangen.
- 29: rollte ans Ende, bevor die Zeile „Archiv löschen“ dazukam. Jetzt ohne Beispielarchiv, heißt `29-profil-unten`.
- Neu in der Liste: `19-erster-start`; der erste Start fehlte im Satz.

## Offen
- Bilder aus 52258152953 ansehen und 19, 22, 22b, 29 einsammeln.
- **Neu, am Quelltext vermutet, nicht nachgestellt:** Das Profil liest den Gratis-Rest beim Zeichnen und beobachtet ihn nicht (`ProfileScreen.swift:80`). War das Profil schon offen und prüft man danach ein Foto, ohne zu sichern, kann dort die alte Zahl stehen. Die Sperre selbst rechnet frisch.
- **Neu, am Bild:** 40, kleines iPhone: Der Satz auf dem Start ist nach der ersten Zeile vom Knopf verdeckt („Gradino findet, was am“). 33, größte Schrift: ebenso „Wie gerade soll“. 25b, 36b, 43: Der Schieber zeigt „2,5°“ ohne „links“ oder „rechts“.
- P1 bis P6 aus der Nachprüfung und der Test für den Abbruch während des Messens: nicht gebaut, wie vereinbart; P1 und P6 zuerst.

## Nicht geprüft
Langsames iCloud, echtes HDR, Live und RAW, voller Speicher, 50 große Fotos, Kauf und Wiederherstellen: nur am Gerät. Neue Texte nicht von Muttersprachlern gelesen.
