# Lichtung: nicht bestanden (0 schwer / 2 mittel / 2 klein)
Unterschied 1d529cacd → 681d9da83.
- FM1 (Video verkleinern) teilweise: Kette stimmt, eine Lücke in der Prüfung, eine im Ablauf danach.
- FM2 bestanden: nie vorausgewählt, zählt nicht zur großen Zahl, Favoriten und Serien ausgenommen, alter Zwischenspeicher lädt. Tests nicht abgeschwächt.

**Kann ein Original gelöscht werden, ohne dass die neue Fassung nachweislich gut ist?** Ungeprüft nie: Freigegeben wird es erst, wenn die neue Fassung gesichert, aus der Mediathek neu gelesen und in Länge, Ton, Datum und Ort verglichen ist. Fehler und Abbruch lassen das Original stehen, gelöscht wird nur nach der iOS-Rückfrage. Die Prüfung selbst hat aber eine Lücke (Mangel 1): „nachweislich“ stimmt nicht für das ganze Bild.

## Mängel
1. **mittel**: Die Länge der Bildspur wird nicht geprüft. Beleg: `Sources/Engine/VideoShrinker.swift:34-50` vergleicht Gesamtlänge und Tonspur; das Bild wird nur am Anfang und bei 95 % angesehen.
   Ablauf: Endet die Bildspur der neuen Fassung nach 95 %, der Ton aber nicht (bei 60 Minuten bis zu 3 Minuten ohne Bild), stimmen Länge und Ton → das Original wird zum Löschen freigegeben. Unwahrscheinlich, wenn der Export „fertig“ meldet, aber nach dem Papierkorb nicht umkehrbar. `testLengthAndSoundMustMatch` deckt es nicht ab.
   Abhilfe: Zeitbereich der Bildspur mitvergleichen und ein Bild kurz vor dem Ende lesen.
2. **mittel**: Gratis-Grenze und Rückfrage kommen erst nach dem Sichern. Beleg: `Sources/Views/ShrinkSheet.swift:101-107` (sichern, dann ersetzen), `Sources/Engine/LibraryStore.swift:574-578` (Grenze) und der Zweig „Nicht erlauben“ (`isUserCancel`) ohne Meldung.
   Ablauf: Gratis-Löschungen verbraucht → „ersetzen“ → neue Fassung liegt in der Mediathek → Bezahlseite → schließen. Jetzt liegen beide Fassungen da, der Speicher ist voller als vorher, kein Hinweis. Noch einmal verkleinern legt eine weitere Kopie an.
   Abhilfe: Grenze vor dem Verkleinern prüfen; nach Abbruch sagen, dass beide da sind.
3. **klein**: Bei bearbeiteten Videos (`VideoShrinker.swift:132`, `.current`) geht mit dem Original auch die unbearbeitete Fassung verloren; `shrink.loss` nennt das nicht.
4. **klein**: „Eigene Alben bleiben“ (`shrink.loss`) wird nicht nachgeprüft; Alben, die nichts aufnehmen dürfen, werden still ausgelassen.

Nur am Quelltext geprüft: Swift wurde nicht übersetzt, Tests und App liefen nicht. Texte in 8 Sprachen gelesen, `check_strings.py` ohne Fehler.

## Nachkontrolle 28.12. abends
**Bestanden: JA** · geprüfter Commit 76fd5b959 (nur Quelltext und Tests gelesen; nichts übersetzt oder ausgeführt, kein Gerät)
- Mangel 1 behoben: Bildspur-Ende, letztes entschlüsseltes Bild, 5 bis 20 Vergleichsbilder, Auflösung, Ton, Datum, Ort und Alben müssen stimmen (`VideoFacts.keeps`), vor und nach dem Sichern. Im Zweifel bleibt das Original.
- Mangel 2 behoben: Gratis-Grenze vor dem Verkleinern (`mayReplace`); bleibt das Original, sagt die App, dass beide da sind.
- Verlustwege durchgegangen: Abbruch, voller Speicher, Fehler beim Sichern, nur in iCloud, zweimal tippen, Original inzwischen bearbeitet, neue Fassung vor dem Löschen verschwunden. In keinem wird die letzte Fassung gelöscht.
- Beide kleinen Mängel (unbearbeitete Aufnahme, Alben) stehen jetzt vor dem Ja. Nichts anderes beschädigt gefunden.
- Offen am Gerät: lange, HDR- und Hochformat-Videos (schlimmstenfalls „nicht verkleinert“).
