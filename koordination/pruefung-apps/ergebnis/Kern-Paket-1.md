# Kern-Paket 1 (28.12.2026)

Zweig `claude/pruef-kern-paket1`, Stand **e192a9dbcde3c51c50b347997dbdcf55f5aea83c**. Übernahme-Anleitung: `koordination/KERN-PAKET.md`.

**Offen:** Kern-Tests im Lauf **52277748630** (von Hand gestartet, beim Schreiben wartend) und die unabhängige Prüfung.

## Grundlage
870de4ef400432dcd8a17221da86944d56ae6c23. Gezählt über 54 App-Zweige: 45 verschiedene Kern-Fassungen. Diese ist die häufigste, aber nur 5 Apps haben sie genau so (Boerse, Hausrunde, Notenpult, Preiswacht, Startbahn). Die übrigen haben eigene Kern-Änderungen darauf. Deshalb wird das Paket als Unterschied übernommen, nicht als ganze Fassung.

## Inhalt
| Schritt | Vorlage | im Paket |
|---|---|---|
| 1 | d582369ad | ac8418b1ba8c7ca3ac396af4158b6b765053afcd |
| 1 | d378dc054 | a0973de0f54a744750faf4775319f33b4823a328 |
| 1 | 3632b5fb7 | 5819ef24de9e43be7add55016f846d28f3d017b8 |
| 1 | af0e80ddc | db97cbea5af0add82adeb5bce708187fc98d337d |
| 1 | 4c94e5c37 | 319f974c87e3a50dbe97556420dd27559d1a9d28 |
| 2 | 81a980115 | 69bb53d32d98bd80502a5244985bd39d48b28f5a |
| 2 | a513771eb | leer: gleicher Inhalt wie 3632b5fb7 |
| 2 | 020271c3b | 3ffc2f65c08e735a5611e21410bcbe0d196b4086 |
| 2 | ebf03ef63 | fae697029839b19acde575067f5375baa9c0810b |
| 3 | dab72d723 | cb425b0810c7d78a95d23d2b4f1bb9f92f7528e9 (Konflikt gelöst, beide Felder erhalten) |
| 3 | 68782e85f | ed4e0bec8576ab9c4abf7c7304e3e77d39144af7 |
| 3 | 91811470e | 2e67c89abe004272ed35f758b06e1cbd57956a45 |
| 4 | b2a1e7da4 (nicht im Auftrag genannt, aber Voraussetzung) | c0e157ece770889024b2af46c8772e78eef3c28f |
| 4 | e8c1ea99c | 921de34d44174e7df55703d700816f5bfa6697be |
| 4 | 62617f06e | 3c43f802e1df19e4d2456b2357ae7328e2bfe07f |
| 5 | neu | d90a389136ed00ac85dbe236bc57976ccc75e125 |

**Eigener Fehler, behoben:** c9bbd5ca4 (Proxy) und 41a6a9c07 (Skript) sind keine Kern-Dateien, ich hatte sie trotzdem übernommen und gepusht (68b60107d, 8f9a39475). e192a9dbc nimmt beide zurück; das Paket ändert nur `Packages/PhotoCore`. Der Prüflauf begann davor, der Kern-Ordner ist in beiden Ständen derselbe (Baum 22f39cb613c2c6eb5a2c1dd793a5ba1affd7f20f). Sein Teil „Übersetzungen und Proxy“ lief noch mit den beiden Commits. Apps holen sie einzeln, siehe Anleitung.

## Neu in Schritt 5
- **Name vor dem Datum:** „Muster, 3. Mai 2026“ neben der Anschrift bleibt schwarz, wenn das Wort auch in einer überdeckten Zeile ohne Zahl steht. Akzente und Großschreibung zählen nicht. „Wien, 3. Mai 2026“ bleibt lesbar, auch wenn „1010 Wien“ in der Anschrift steht.
- **Grenzen:** Ein Name, der in keiner überdeckten Zeile vorkommt, bleibt neben dem Datum lesbar. Steht der Ort allein ohne Postleitzahl im Anschriftblock, wird das Briefdatum mit verdeckt.
- **Aufnahmezeit in der Zukunft:** `nil`, mit fünf Minuten Spielraum. Das ist strenger als der eine Tag aus der Prüfung. Folge: Ein Foto ohne Zeitzone, frisch in einer Zeitzone weiter östlich aufgenommen, verliert seine Angabe; sie wäre um Stunden falsch.

## Gerechnet unter Linux
- Einmal am fertigen Paket, nicht nach jedem einzelnen Schritt. Die Dateien der Schwärzung, Preise, Hilfe-Nummern, des Zwischenspeichers und des Datumslesens waren nach Schritt 4 Zeichen für Zeichen gleich mit den geprüften Vorlagen.
- Schwärzung, alte und neue Kern-Tests ohne die zwei mit Bild und Geste: 0 rot. Der neue Test ist gegen die alte Fassung rot.
- 8.000 Zufallsseiten, Schritt 5 gegen 91811470e: keine Angabe neu offen, nichts Harmloses neu verdeckt.
- Datumslesen 21 Fälle in Ordnung. Alle Kern-Dateien geparst, Übersetzungen vollständig.
- **Nicht gerechnet:** `ScanFlow`, `PendingScan`, `CaptureView`, Zwischenspeicher und Hilfe-Nummern. Das kann nur der Mac-Lauf; dort liegt auch die einzige Handarbeit, der gelöste Konflikt.

## Probeübernahme (nur lokal, wieder entfernt)
- **Stilfaden** 60259f15b: ohne Konflikt, Übersetzungen vollständig.
- **Rotstift** c8b94deed: Konflikte in `Redaction.swift` und `ResultCache.swift`, mit der Paketfassung gelöst, Übersetzungen vollständig.
- Beide Apps wurden dabei nicht gebaut.
- Alle 54 Zweige vorausgerechnet: 45 ohne Konflikt, 9 mit (Briefklar, MedizinWissen, Rotstift, Pendelplan, Menüwahl, GainPlate, Grünteller, Zeilenweise, Formwerk). Bei GainPlate, Grünteller und Zeilenweise bleiben zusätzlich Aufrufe stehen, die nicht bauen und die git nicht meldet.
- App-Tests zur Schwärzung gerechnet: In Rotstift und Briefklar muss je einer angepasst werden, wie vom Prüfer vorhergesagt. In MedizinWissen passen die beiden Wortlisten.
