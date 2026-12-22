import Foundation

/// Ein Foto als Eingabe für die Serien-Bildung (reine Daten, ohne PhotoKit).
struct SeriesCandidate: Equatable {
    let id: String
    let date: Date
    let pixelWidth: Int
    let pixelHeight: Int
}

/// Messwerte eines Bildes für die Wahl des besten Bildes einer Serie.
struct ShotMetrics: Hashable, Codable {
    /// Schärfe (Laplace-Varianz), höher = schärfer.
    var sharpness: Double
    /// Gesichtsqualität von Apple (0…1), nil = kein Gesicht.
    var faceQuality: Double?
    /// Gesichter mit offenen Augen / Gesichter insgesamt.
    var eyesOpen: Int
    var faces: Int
    /// Mittlere Helligkeit 0…1.
    var brightness: Double
    /// false, wenn nur eine verkleinerte Fassung vorlag: Dann wird keine Aussage zur Schärfe gemacht.
    var reliable: Bool = true
}

/// Grund, warum ein Bild bleibt oder weg kann.
enum ShotReason: String, Hashable, Codable {
    case sharpest, eyesOpen, bestFace, favorite
    /// Selbst entschieden: als bleibendes Bild gewählt oder bewusst behalten.
    case yourChoice, kept
    /// Kein belegter Grund: Die Bilder sind nur ähnlich.
    case similar
    case blurry, eyesClosed, nearDuplicate, tooDark, tooBright
}

/// Serien bilden und das beste Bild wählen. Reine Logik, getestet in `LichtungTests`.
enum SeriesGrouping {
    /// Höchstens so viele Sekunden zwischen zwei Bildern einer Serie.
    static let maxGap: TimeInterval = 10
    /// Abstand der Bild-Merkmale (Apple-Bilderkennung), bis zu dem zwei Bilder als ähnlich gelten.
    static let similarDistance: Float = 0.55

    /// Gruppiert zeitlich nahe, ähnliche Bilder. `distance` vergleicht zwei Bilder (nil = unbekannt → nicht ähnlich).
    /// Ein Bild kommt nur dazu, wenn es ALLEN Bildern der Serie ähnelt, nicht nur dem vorigen: Sonst könnte ein Schwenk vom Haus
    /// zum Garten eine einzige Serie werden, in der nur ein Bild bleibt (Nachprüfung 22.12.2026, Fehler 6).
    /// Ergebnis: nur Gruppen mit mindestens zwei Bildern, in Aufnahme-Reihenfolge.
    static func group(_ items: [SeriesCandidate], maxGap: TimeInterval = maxGap, threshold: Float = similarDistance,
                      distance: (SeriesCandidate, SeriesCandidate) -> Float?) -> [[SeriesCandidate]] {
        let sorted = items.sorted { $0.date < $1.date }
        var groups: [[SeriesCandidate]] = []
        var current: [SeriesCandidate] = []
        for item in sorted {
            if let last = current.last, item.date.timeIntervalSince(last.date) <= maxGap,
               current.allSatisfy({ (distance($0, item) ?? .infinity) <= threshold }) {
                current.append(item)
            } else {
                if current.count >= 2 { groups.append(current) }
                current = [item]
            }
        }
        if current.count >= 2 { groups.append(current) }
        return groups
    }

    /// Nur Bilder, die einen zeitlichen Nachbarn haben, brauchen eine teure Bild-Merkmal-Berechnung.
    static func neighbors(_ items: [SeriesCandidate], maxGap: TimeInterval = maxGap) -> [SeriesCandidate] {
        let sorted = items.sorted { $0.date < $1.date }
        guard sorted.count > 1 else { return [] }
        return sorted.indices.filter { i in
            (i > 0 && sorted[i].date.timeIntervalSince(sorted[i - 1].date) <= maxGap)
                || (i < sorted.count - 1 && sorted[i + 1].date.timeIntervalSince(sorted[i].date) <= maxGap)
        }.map { sorted[$0] }
    }

    /// Punktzahl für „bestes Bild“: Augen offen zählt am meisten, dann Gesichtsqualität, dann Schärfe.
    static func score(_ m: ShotMetrics, maxSharpness: Double) -> Double {
        let sharp = maxSharpness > 0 ? m.sharpness / maxSharpness : 0
        let eyes = m.faces > 0 ? Double(m.eyesOpen) / Double(m.faces) : 1
        let face = m.faceQuality ?? 0.5
        let exposurePenalty = (m.brightness < 0.12 || m.brightness > 0.92) ? 0.3 : 0
        return eyes * 2 + face + sharp * 1.5 - exposurePenalty
    }

    /// Index des besten Bildes und die Gründe dafür.
    static func best(_ metrics: [ShotMetrics]) -> (index: Int, reasons: [ShotReason]) {
        guard !metrics.isEmpty else { return (0, []) }
        let maxSharp = metrics.map(\.sharpness).max() ?? 0
        var bestIndex = 0
        var bestScore = -Double.infinity
        for (i, m) in metrics.enumerated() {
            let s = score(m, maxSharpness: maxSharp)
            if s > bestScore { bestScore = s; bestIndex = i }
        }
        let b = metrics[bestIndex]
        let others = metrics.enumerated().filter { $0.offset != bestIndex }.map(\.element)
        var reasons: [ShotReason] = []
        // „Schärfstes“ nur, wenn es messbar stimmt (mindestens 2 % vor dem nächsten, alle Bilder in voller Größe gelesen).
        if metrics.allSatisfy(\.reliable), b.sharpness > 0, others.allSatisfy({ $0.sharpness <= b.sharpness * 0.98 }) {
            reasons.append(.sharpest)
        }
        if b.faces > 0 && b.eyesOpen == b.faces { reasons.append(.eyesOpen) }
        if reasons.isEmpty, let face = b.faceQuality, others.allSatisfy({ ($0.faceQuality ?? 0) < face }) { reasons.append(.bestFace) }
        if reasons.isEmpty { reasons.append(.similar) }
        return (bestIndex, reasons)
    }

    /// Kurzer Grund, warum ein anderes Bild der Serie weg kann.
    static func rejectReason(_ m: ShotMetrics, best: ShotMetrics) -> ShotReason {
        if m.faces > 0 && m.eyesOpen < m.faces { return .eyesClosed }
        if m.brightness < 0.12 { return .tooDark }
        if m.brightness > 0.92 { return .tooBright }
        if m.reliable, best.reliable, best.sharpness > 0 && m.sharpness < best.sharpness * 0.6 { return .blurry }
        return .nearDuplicate
    }

    /// Bilder, die eine Kopie haben könnten: gleiche Pixelgröße und fast gleiches Vorschaubild. Das ist nur die Vorauswahl;
    /// ob es wirklich Kopien sind, entscheidet allein der Dateiinhalt (`copies`).
    /// Ohne Vorschaubild (nil) zählt ein Bild als möglich, sobald es ein zweites in derselben Größe gibt.
    static func possibleCopies(_ items: [SeriesCandidate], thumb: (String) -> UInt64?) -> Set<String> {
        var result = Set<String>()
        for (_, bucket) in Dictionary(grouping: items, by: { "\($0.pixelWidth)x\($0.pixelHeight)" }) where bucket.count > 1 {
            var known: [(id: String, print: UInt64)] = []
            for item in bucket {
                if let print = thumb(item.id) { known.append((item.id, print)) } else { result.insert(item.id) }
            }
            var twin = [Bool](repeating: false, count: known.count)
            for i in known.indices {
                for j in known.index(after: i)..<known.endIndex where (known[i].print ^ known[j].print).nonzeroBitCount <= 4 {
                    twin[i] = true
                    twin[j] = true
                }
            }
            for i in known.indices where twin[i] { result.insert(known[i].id) }
        }
        return result
    }

    /// Exakte Kopien: gleiche Prüfsumme des ganzen Dateiinhalts. Ohne Prüfsumme (nur in iCloud) kein Vorschlag. Ältestes zuerst.
    static func copies(_ items: [SeriesCandidate], digest: (String) -> String?) -> [[String]] {
        var groups: [String: [SeriesCandidate]] = [:]
        for item in items { if let sum = digest(item.id) { groups[sum, default: []].append(item) } }
        return groups.values.filter { $0.count > 1 }
            .map { $0.sorted { ($0.date, $0.id) < ($1.date, $1.id) }.map(\.id) }
            .sorted { ($0.first ?? "") < ($1.first ?? "") }
    }

    /// Laplace-Varianz eines Graustufenbildes (Zeilen hintereinander) als Schärfe-Maß.
    static func laplacianVariance(_ pixels: [UInt8], width: Int, height: Int) -> Double {
        guard width > 2, height > 2, pixels.count >= width * height else { return 0 }
        var sum = 0.0, sumSq = 0.0
        var n = 0.0
        for y in 1..<(height - 1) {
            for x in 1..<(width - 1) {
                let c = Int(pixels[y * width + x])
                let l = Int(pixels[y * width + x - 1]) + Int(pixels[y * width + x + 1])
                    + Int(pixels[(y - 1) * width + x]) + Int(pixels[(y + 1) * width + x]) - 4 * c
                let v = Double(l)
                sum += v
                sumSq += v * v
                n += 1
            }
        }
        guard n > 0 else { return 0 }
        let mean = sum / n
        return sumSq / n - mean * mean
    }
}
