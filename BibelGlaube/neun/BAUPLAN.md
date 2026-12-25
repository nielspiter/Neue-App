# Stand nach Schritt 0 und Einbau (gilt vor allem, was darunter steht)
- **Planbuch:** `mappe-N-karte.dat` ist kein PNG mehr, sondern rohe Nummern (1179 x 768 Bytes, Deflate). Beim Zusammensetzen mischt jeder Bildpunkt seine neun Nachbarn (1 2 1 / 2 4 2 / 1 2 1); Karte 2 px, Blattbilder 4 px nach aussen erweitert. Keine Treppe mehr.
- **Bezahlseite:** `buch-plus` neu (Ansicht wie „Ich“), drei gebogene Lesebaender in drei Blautoenen (Gold heisst nur „gelesen“), Auslauf bei x 72, 180, 270; Namensspalten 21 bis 339.
- **Ich:** Buch 15 % flacher, Bild 393 x 256, neue Kanten in `roh/schnitt.json`, `least` = 1,6/114; „Zuletzt gelesen“ ueber den zwei Buechern.
- **Dunkel:** `quelle/nacht.py` = `BookPixels.toNight`: Einband und blaues Blatt mindestens 3:1, Seiten 90 %, Gold gleich.
- **Heute:** Plan ab y 222, Buch ab y 293; groesste Schrift: Zahlen am Buch 30.
- `me.chapters` entfaellt (Text `book.chapters` sagt dasselbe).

# Bauplan gegenüber dem heutigen Code (5b40f3e4), nach Wirkung
Maße in pt bei 393 × 852. „y“ = Abstand vom oberen Bildschirmrand. Nichts davon ist gebaut. Swift unten ist nicht übersetzt; das Zusammensetzen selbst ist mit den fertigen App-Dateien geprüft (`zusatz/z2-lesestaende.png`, gleiche Rechnung in `quelle/zusammensetzen.py`).
**Bilder kopieren:** `quelle/buch/*` nach `Resources/Buch/`, außer `stand-plan.webp` (nur für den Entwurf).

## 1. „Ich“: `ProfileView.books`, neue Datei `Views/GiltEdge.swift`
Kachelraster, Legende und Zwischentitel entfallen auf der Hauptseite und ziehen unverändert auf die neue Seite `MeRoute.shelf` („Alle 66 Bücher“).
Reihenfolge: `TabTitle` · Bild 393 × 280, y 100, volle Breite (`.padding(.horizontal, -24)`) · y 392 „67 von 1189 Kapiteln gelesen“ 24/30 semibold · 17 muted `shelf.started` (Text gibt es) · 16 Abstand · Zeilen je 54: bis zu zwei angefangene, nicht fertige Bücher, zuletzt gelesenes zuerst (Name, rechts „25 von 150“, Ziel `.book`), „Alle 66 Bücher“ (`.shelf`), „Markierungen und Notizen“, „Gebete“; beim Rollen „Lesetage und Abzeichen“, „Über die Texte“, `me.local`. Tipp auf das Bild öffnet `.shelf`. Ohne Gelesenes: weißer Schnitt, „0 von 1189 …“, keine Buchzeilen.
Bild: `buch-schnitt-weiss` unten, `buch-schnitt-gold` darüber, sichtbar nur durch die Streifen der gelesenen Kapitel. Funktioniert für jeden Stand, keine Schrift im Bild, also eine Fassung für alle Sprachen.
```swift
enum GiltEdge {
    static let size = CGSize(width: 393, height: 280)
    /// Drei senkrechte Kanten des Buchblocks (links, Ecke, rechts), je fünf Punkte von oben nach unten (quelle/roh/schnitt.json).
    static let edges: [[CGPoint]] = [
        [(41.82, 68.1), (42.22, 103.47), (42.62, 138.65), (43.02, 173.66), (43.41, 208.48)],
        [(266.28, 89.14), (266.09, 126.57), (265.9, 163.8), (265.71, 200.83), (265.52, 237.65)],
        [(443.48, 43.75), (442.89, 76.72), (442.29, 109.53), (441.7, 142.19), (441.11, 174.68)]
    ].map { $0.map { CGPoint(x: $0.0, y: $0.1) } }
    /// Mindesthöhe eines Streifens (1,6 pt), damit auch ein einzelnes Kapitel zu sehen ist.
    static let least = 1.6 / 134

    static func point(_ edge: [CGPoint], _ share: Double) -> CGPoint {
        // Die ersten 5,5 % liegen unter dem Deckel.
        let p = min(3.9999, max(0, (0.055 + 0.925 * share) * 4)), i = Int(p), f = p - Double(i)
        return CGPoint(x: edge[i].x + (edge[i + 1].x - edge[i].x) * f, y: edge[i].y + (edge[i + 1].y - edge[i].y) * f)
    }

    /// `runs`: zusammenhängende gelesene Kapitel, Platz in `Bible.allChapters` (`LeafStrip.runs(_:count:)`).
    static func path(_ runs: [Range<Int>], total: Int) -> Path {
        var path = Path()
        for run in runs {
            var from = Double(run.lowerBound) / Double(total), to = Double(run.upperBound) / Double(total)
            if to - from < least { from = max(0, (from + to - least) / 2); to = from + least }
            path.addLines(edges.map { point($0, from) } + edges.reversed().map { point($0, to) })
            path.closeSubpath()
        }
        return path
    }
}
// Ansicht: ZStack { Image(weiss); Image(gold).mask { GiltEdge.path(runs, total: 1189).scale(s, anchor: .topLeading) } }, s = Breite / 393
```
Ansage: „67 von 1189 Kapiteln gelesen“, das Bild selbst `accessibilityHidden`. Test: leere Liste ergibt leeren Pfad; alle 1189 reichen von 5,5 % bis 98 %; ein Kapitel ist mindestens 1,6 hoch.

## 2. „Pläne“: `PlansView.planSection`, neue Datei `Views/PlanBook.swift`
`days` (Raster, Streifen) und der feste Knopf unten entfallen. Neu: Buch 393 × 256, y 108, volle Breite · y 378 Planname 24/30 semibold (Menü bei mehreren Plänen bleibt) · „4 von 30 Tagen gelesen“ 17 muted, 16 Abstand · Zeilen 58 hoch als `Grid`, erste Spalte so breit wie ihr längstes Wort, mindestens 64, 16 Abstand:
- „Heute“ blau semibold · noch offene Stelle (`day.left(…).label`) semibold, darf zweizeilig werden · Pille „Lesen“ (`action.read`): 36 hoch, 17 Innenrand, 16 semibold, Akzent, Tippfläche 44; öffnet wie `NextChapterButton` das nächste offene Kapitel, Ansage „Psalm 23 lesen“.
- „Morgen“ muted · Stelle des nächsten Tages. Fehlt am letzten Tag.
- „Alle Tage“, „Neuer Plan“ je 54 mit Pfeil; darunter weitere und fertige Pläne wie heute.
- Heute schon gelesen: Zeile „Heute“ zeigt `plans.doneToday` ohne Pille.
**Rückstand** (`zusatz/z1`): statt der Lesezahl steht über den Zeilen `OpenDays.text` („Tag 5 und 6 offen“), rechts Link „Verschieben“ (heutiger Dialog). Zeilen: die ersten zwei offenen Tage als „Tag 5“ (mit Pille), „Tag 6“, dann „Heute“. Mehr als zwei offene: nur der erste und „Heute“.
**Buch für jede Planlänge:** Je Satz vier Dateien: `mappe-N-weiss.webp` (ganzes Buch), `mappe-N-gold.webp`, `mappe-N-blau.webp` (nur Blätter), `mappe-N-karte.dat` (graues PNG 1179 × 768, Pixelwert = Nummer des Blatts, 0 = kein Blatt). Sätze: 10, 14, 16, 21, 30, 31, 40. Pläne mit 5 und 7 Tagen nehmen `BookPicture` mit einem Blatt je Tag (`showsLabels: false`, 320 breit, mittig), weil im neuen Bild das mittlere Blatt genau auf der Kante stünde. Dasselbe passiert bei 21 und 31 Tagen nur an Tag 11 und 16: Das blaue Blatt ist dann ein schmaler Strich, die Zeile „Heute“ sagt es trotzdem. Bis 40 Tage ist ein Blatt ein Tag; 90 und 365 Tage nutzen den 30er-Satz, ein Blatt steht für 3 bzw. 12 bis 13 Tage und wird golden, wenn alle gelesen sind.
```swift
enum PlanBook {
    static let sets = [10, 14, 16, 21, 30, 31, 40]
    enum Leaf: UInt8 { case open, read, now }

    /// Stand je Blatt, für Pläne ab 8 Tagen. `done` und `current` 0-basiert. Blau geht vor.
    static func leaves(length: Int, done: Set<Int>, current: Int?) -> [Leaf] {
        let n = sets.contains(length) ? length : 30
        return (0..<n).map { leaf in
            let days = (leaf * length / n)..<((leaf + 1) * length / n)
            if let current, days.contains(current) { return .now }
            return days.allSatisfy(done.contains) ? .read : .open
        }
    }

    /// Setzt das Bild einmal je Stand zusammen (im Hintergrund, Ergebnis nach `leaves` merken).
    static func image(_ leaves: [Leaf]) -> UIImage? {
        let n = leaves.count
        guard let white = pixels("mappe-\(n)-weiss"), let gold = pixels("mappe-\(n)-gold"), let blue = pixels("mappe-\(n)-blau"),
              let url = Bundle.main.url(forResource: "mappe-\(n)-karte", withExtension: "dat"), let file = try? Data(contentsOf: url),
              let map = UIImage(data: file)?.cgImage, map.bitsPerPixel == 8, let data = map.dataProvider?.data,
              let number = CFDataGetBytePtr(data), map.width == white.width, map.height == white.height,
              let out = white.data?.assumingMemoryBound(to: UInt32.self), let g = gold.data?.assumingMemoryBound(to: UInt32.self),
              let b = blue.data?.assumingMemoryBound(to: UInt32.self) else { return nil }
        for y in 0..<map.height {
            for x in 0..<map.width {
                let leaf = Int(number[y * map.bytesPerRow + x]), i = y * white.width + x
                guard leaf > 0, leaf <= n else { continue }
                switch leaves[leaf - 1] {
                case .open: break
                case .read: out[i] = g[i]
                case .now: out[i] = b[i]
                }
            }
        }
        return withExtendedLifetime(data) { white.makeImage().map { UIImage(cgImage: $0, scale: 3, orientation: .up) } }
    }

    private static func pixels(_ name: String) -> CGContext? {
        guard let image = BookImage.load(name)?.cgImage, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return context
    }
}
```
Bild zeigt vor dem ersten Zusammensetzen `mappe-N-weiss`, dann 0,3 s Überblendung. Tipp öffnet „Alle Tage“. Ansage: „4 von 30 Tagen gelesen“. Tests: jeder Plan aus `PlanCatalog` hat einen Satz oder nutzt 30 oder `BookPicture`; größter Kartenwert = N; `leaves` für 30, 90, 365 (Summe der Tage = Planlänge, erster Tag und letzter Tag).

## 3. Bezahlseite: `PlusView.content`, `planBook`, `offerRow`
y 62 `plus.headline` 32/38 bold, höchstens zwei Zeilen, rechts 60 frei für das Kreuz · „Zum Beispiel diese drei“ 17 muted, nur wenn `isExample` · y 168 `buch-plus` neu, 393 × 204 · y 378 Plannamen 16/20 semibold, drei Spalten je 104, Mitte bei x 92, 197, 301, höchstens drei Zeilen, `minimumScaleFactor(0.85)`; die Zeile „heute …“ entfällt · y 438 „Dazu Notizen und Gebete ohne Grenze.“ und `plus.sub` untereinander, 15/21, linksbündig · y 500 zwei Preiszeilen je 60: rechts Betrag 20/24 semibold, darunter „pro Jahr“/„pro Monat“ 13 muted, beides rechtsbündig an der Kante 369 · y 632 Knopf · Bedingungen und Links wie heute.
`PlusText.lines`: Beispiele in der Reihenfolge `psalmen30`, `trost7`, `johannes21`, `markus16`. „Notizen als Text teilen“ steht weiter unten bei `facts`. Große Schrift: `largeContent` bleibt, nur das Bild ist neu.

## 4. „Heute“: `TodayView`
- Normale Schrift: Vers 20/28 (heute 24) ab y 72, über 130 Zeichen 17/24. Zeile darunter 15 pt: „Tagesvers“ (`today.verse`) muted, 8 Abstand, Stelle blau, rechts Teilen. Planname 24/30 semibold (heute 20) ab y 212, Stand 17. Buch 424 breit ab y 296.
- Bedienungshilfen-Größen: Obergrenzen 33, 30 und 27 und die Begrenzung `accessibility1` entfallen, Fließtext wächst bis 53. Reihenfolge dort: Planname 56, „Tag 5 von 30“ und neue Zeile „2 von 5 Kapiteln gelesen“, Knopf (zweizeilig, Ecken 44), „Tagesvers“, Vers, Stelle, Teilen 50, Buch 376 breit. Alles rollt (09, 09b). Zahl und Wort mit `.unbroken` zusammenhalten.
- Bilder `buch-N-grund`, `buch-N-K-open`, `buch-N-K-read` neu: ohne gedruckte Kapitelzahlen, helleres Gold. Dateinamen und Maße gleich, kein Code.

## 5. Lesen: `LeafCell`, `Palette`, `ReaderView`
- `Palette.gold` 0xFFD05A hell, 0xF2C04F dunkel (heute E6B647, E0AC4E), `onGold` bleibt.
- `LeafCell`: `isDone && !isCurrent` zeigt hinter der Zahl einen Haken (SF `checkmark`, 11 bold, 5 Abstand), wenn die Zelle mindestens 52 breit ist, sonst nur Gold.
- `chapterEnd`: `.padding(.top, 40)` statt 28.

## 6. „Tag geschafft“: `DayDoneView.next`
„Morgen“ statt `done.next`, wenn der nächste Tag wirklich morgen dran ist, sonst wie heute.

## Neue Texte
| Schlüssel | de | en |
|---|---|---|
| `me.chapters` | %1$d von %2$d Kapiteln gelesen | %1$d of %2$d chapters read |
| `me.allBooks` | Alle 66 Bücher | All 66 books |
| `me.of` | %1$d von %2$d | %1$d of %2$d |
| `plans.daysRead` | %1$d von %2$d Tagen gelesen | %1$d of %2$d days read |
| `common.tomorrow` | Morgen | Tomorrow |
| `plans.shiftShort` | Verschieben | Move |
| `plus.exampleThese` | Zum Beispiel diese drei | For example, these three |
| `plus.unlimited` | Dazu Notizen und Gebete ohne Grenze. | Plus unlimited notes and prayers. |
| `plus.perYear`, `plus.perMonthShort` | pro Jahr, pro Monat | per year, per month |

Dazu fr, es, it, pt, nl, pl. Breiten gemessen (Inter): Zeile „Heute“ passt in allen acht Sprachen (längste nl 321 von 345); die Überschrift auf „Ich“ braucht auf Niederländisch zwei Zeilen; drei Plannamen (fr, pt) nutzen die Verkleinerung.
Entfällt: `plus.today`, `plus.example`, wenn sonst nirgends genutzt. `testBookImagesExist` um `buch-schnitt-weiss`, `buch-schnitt-gold` und die sieben Sätze erweitern.
