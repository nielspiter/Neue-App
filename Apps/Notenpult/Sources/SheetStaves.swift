import Foundation

/// Taktzahl schräg über dem Zeilenanfang, als Anteil der Bildbreite und Bildhöhe. Sie ragt links vor die Notenlinien; beim Üben rückt sie
/// über den Zeilenanfang, damit alle Zeilen an derselben Kante beginnen.
struct BarNumber: Equatable {
    let left: Double
    let right: Double
    let top: Double
    let bottom: Double
    /// So viel höher muss sie an der neuen Stelle stehen, damit sie den Schlüssel nicht berührt.
    let lift: Double
}

/// Eine Notenzeile genauer gelesen: Linienabstand, Taktstriche, leere Stellen. Alles als Anteil der Bildbreite, senkrecht der Bildhöhe.
struct StaffLine: Equatable {
    /// Abstand zweier Notenlinien.
    let pitch: Double
    let left: Double
    let right: Double
    /// Taktstriche im Innern der Zeile, von links nach rechts.
    let bars: [Double]
    /// Mitten von Stellen, an denen nur die fünf Linien stehen: Dort zerschneidet ein Umbruch keine Note.
    let free: [Double]
    /// Je Spalte (gleich breite Streifen über die ganze Bildbreite), wie weit der Druck nach oben und unten reicht.
    let ink: [ClosedRange<Double>?]
    /// Wie weit etwas links vor die Notenlinien ragt, das dort bleiben muss: eine Klammer. Eine Taktzahl zählt nicht mit (`number`).
    var overhang = 0.0
    var number: BarNumber? = nil
    /// Irgendwo steht ein Wiederholungszeichen.
    var hasRepeat = false

    var barCount: Int { bars.count + 1 }
    var edges: [Double] { [left] + bars + [right] }

    /// Kein Takt mehr als dreimal so breit wie ein anderer: sonst fehlt ein Strich, oder einer ist keiner.
    var isEven: Bool {
        let widths = zip(edges, edges.dropFirst()).map { $1 - $0 }
        guard let least = widths.min(), let most = widths.max() else { return false }
        return most <= 3 * least
    }

    /// Senkrechter Bereich des Drucks zwischen zwei Spalten.
    func reach(_ from: Double, _ to: Double) -> ClosedRange<Double>? {
        let count = Double(ink.count)
        let first = max(0, Int(from * count)), last = min(ink.count - 1, Int(to * count))
        guard first <= last else { return nil }
        let parts = ink[first...last].compactMap { $0 }
        guard let top = parts.map(\.lowerBound).min(), let bottom = parts.map(\.upperBound).max() else { return nil }
        return top...bottom
    }
}

/// Wo auf einem Notenbild die Notenzeilen stehen: welche Höhe jede Zeile einnimmt und wo ihre fünf Linien beginnen und enden.
/// Danach richten sich Größe, Umbruch und das Weiterblättern in ganzen Zeilen.
struct SheetStaves: Equatable {
    /// Je Zeile der senkrechte Bereich (0 bis 1), samt Noten darüber und darunter, Taktzahl und Text.
    let systems: [ClosedRange<Double>]
    /// Äußerste Spalten der Notenlinien (0 bis 1).
    let left: Double
    let right: Double
    /// Zu jeder Zeile, was genauer zu lesen war; leer = die Zeilen sind nicht sicher erkannt.
    let lines: [StaffLine]

    init(systems: [ClosedRange<Double>], left: Double, right: Double, lines: [StaffLine] = []) {
        self.systems = systems
        self.left = left
        self.right = right
        self.lines = lines
    }

    /// Nur dann wird das Blatt geteilt. Sonst zeigt die App es ganz und sagt das.
    var isSure: Bool { !systems.isEmpty && lines.count == systems.count }

    /// Die Takte aller Seiten, wenn sicher ist, wo jeder steht: Die gezählten Striche ergeben genau die erwartete Taktzahl.
    static func knowsBars(_ pages: [SheetStaves], expected: Int) -> Bool {
        guard !pages.isEmpty, pages.allSatisfy(\.isSure) else { return false }
        let lines = pages.flatMap(\.lines)
        return lines.allSatisfy(\.isEven) && lines.reduce(0) { $0 + $1.barCount } == expected
    }

    /// Wie viele Takte mitlaufen; `nil` = der Spieler blättert selbst. Die Anzeige zählt die gedruckten Takte durch, also muss feststehen,
    /// dass auch so gespielt wird: Die Auswertung hat das Stück ausdrücklich als durchgehend gelesen (`isStraight`), jeder Takt ist
    /// gefunden, und nirgends steht ein Wiederholungszeichen. Fehlt die Angabe, etwa bei älteren Stücken, läuft nichts mit.
    static func barsToFollow(_ pages: [SheetStaves], expected: Int, isStraight: Bool?) -> Int? {
        guard isStraight == true, knowsBars(pages, expected: expected), !pages.flatMap(\.lines).contains(where: \.hasRepeat) else { return nil }
        return expected
    }

    /// Wo ein Takt (ab 0) steht.
    static func place(ofBar bar: Int, in pages: [SheetStaves]) -> BarPlace? {
        var first = 0, number = 1
        for (index, page) in pages.enumerated() {
            for (row, line) in page.lines.enumerated() {
                if bar >= first, bar < first + line.barCount {
                    let from = line.edges[bar - first], to = line.edges[bar - first + 1]
                    let below = page.lines.indices.contains(row + 1) ? page.lines[row + 1].reach(from, to)?.lowerBound : nil
                    return BarPlace(page: index, line: number, from: from, to: to, bottom: line.reach(from, to)?.upperBound ?? page.systems[row].upperBound, next: below)
                }
                first += line.barCount
                number += 1
            }
        }
        return nil
    }

    /// Der erste Takt (ab 0) einer Zeile (ab 1), über alle Seiten gezählt.
    static func firstBar(ofLine number: Int, in pages: [SheetStaves]) -> Int { pages.flatMap(\.lines).prefix(max(0, number - 1)).reduce(0) { $0 + $1.barCount } }

    init(_ map: GrayMap) {
        let print = PrintMap(map)
        let w = Double(map.width), h = map.height
        let bands = print.staves()
        guard !bands.isEmpty else {
            // Keine sicheren Linien: das ganze Bild in voller Breite.
            self.init(systems: [0...1], left: 0, right: 1)
            return
        }
        // Etwas Luft über und unter jeder Zeile, aber nie mehr als der halbe Weg zur nächsten.
        let air = max(1, h / 200)
        let ranges = bands.indices.map { i -> ClosedRange<Double> in
            let above = i == 0 ? air : max(0, min(air, (bands[i].top - bands[i - 1].bottom) / 2))
            let below = i == bands.count - 1 ? air : max(0, min(air, (bands[i + 1].top - bands[i].bottom) / 2))
            return Double(max(0, bands[i].top - above)) / Double(h)...Double(min(h, bands[i].bottom + below)) / Double(h)
        }
        let from = bands.map(\.span.lowerBound).min() ?? 0, to = bands.map(\.span.upperBound).max() ?? map.width - 1
        let lines = bands.compactMap { print.line($0) }
        self.init(systems: ranges, left: Double(from) / w, right: Double(to + 1) / w, lines: lines.count == bands.count ? lines : [])
    }
}

/// Ein Takt auf dem Blatt, alles als Anteil der Seite.
struct BarPlace: Equatable {
    let page: Int
    /// Laufende Nummer der Zeile, ab 1, über alle Seiten gezählt.
    let line: Int
    let from: Double
    let to: Double
    /// Bis hier reicht der Druck des Takts nach unten.
    let bottom: Double
    /// Hier beginnt der Druck der Zeile darunter; `nil` = letzte Zeile der Seite.
    let next: Double?

    /// Dicke des Strichs unter dem laufenden Takt.
    static let thickness: CGFloat = 4

    /// Der Strich, wenn das Blatt `image` groß ist und an `origin` beginnt: 6 unter dem tiefsten Druck, im engen Zwischenraum mittig.
    func mark(image: CGSize, origin: CGPoint) -> CGRect {
        let low: CGFloat = CGFloat(bottom) * image.height
        let room: CGFloat = next.map { CGFloat($0) * image.height - low - Self.thickness } ?? 12
        let y: CGFloat = origin.y + low + min(6, max(0, room / 2))
        return CGRect(x: origin.x + CGFloat(from) * image.width + 3, y: y, width: max(4, CGFloat(to - from) * image.width - 6), height: Self.thickness)
    }
}

/// Ein Stück Notenblatt, das auf einmal zu sehen ist.
struct SheetStretch: Equatable {
    let page: Int
    /// Senkrechter Bereich auf der Seite (0 bis 1).
    let range: ClosedRange<Double>
    /// Laufende Nummern der Zeilen darin, ab 1, über alle Seiten gezählt.
    let lines: ClosedRange<Int>
}

/// Teilt die Notenzeilen aller Seiten so auf, wie sie bei gegebener Höhe zusammen zu sehen sind. Ohne Ansicht, damit es prüfbar ist.
enum SheetPaging {
    struct Page {
        let staves: SheetStaves
        /// Höhe der ganzen Seite, wenn ihre Notenlinien die Breite füllen.
        let height: CGFloat
    }

    /// Immer ganze Zeilen; passt schon eine nicht, steht sie allein.
    static func stretches(_ pages: [Page], limit: CGFloat) -> [SheetStretch] {
        var out: [SheetStretch] = []
        var number = 1
        for (index, page) in pages.enumerated() {
            var start = 0
            let systems = page.staves.systems
            while start < systems.count {
                var end = start
                while end + 1 < systems.count, CGFloat(systems[end + 1].upperBound - systems[start].lowerBound) * page.height <= limit { end += 1 }
                out.append(SheetStretch(page: index, range: systems[start].lowerBound...systems[end].upperBound, lines: (number + start)...(number + end)))
                start = end + 1
            }
            number += systems.count
        }
        return out
    }

    /// Alle Zeilen einer Seite zusammen.
    static func whole(_ staves: SheetStaves) -> ClosedRange<Double> {
        (staves.systems.first?.lowerBound ?? 0)...(staves.systems.last?.upperBound ?? 1)
    }
}
