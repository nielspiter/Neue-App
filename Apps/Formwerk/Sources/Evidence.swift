import CoreGraphics
import Foundation

/// Wie ein Foto entstanden ist. Liegt in der Körperlinie und damit nur auf dem iPhone. `nil` = nicht bekannt.
struct CaptureInfo: Codable, Equatable {
    /// Neigung der Kamera in Grad: über 0 nach oben, unter 0 nach unten.
    var pitch: Double?
    /// Höhe der Kamera in Körperhöhen: 0 = Fußsohle, 1 = Scheitel.
    var height: Double?
    /// Kennung der Kleidung. Gleiche Kennung = laut Nutzer dieselbe Kleidung.
    var outfit: String?

    /// Höhe der Kamera aus Neigung, Bildwinkel und der Stelle, an der Scheitel und Fußsohle im Bild stehen.
    /// - Parameter fieldOfView: Bildwinkel über die Höhe des Fotos in Grad.
    static func height(pitch: Double, fieldOfView: Double, outline: BodyOutline) -> Double? {
        guard !outline.isCutOff, fieldOfView > 10, fieldOfView < 150 else { return nil }
        let half: Double = tan(fieldOfView / 2 * Double.pi / 180)
        /// Steigung des Blicks zu einer Zeile des Bildes (0 = oben, 1 = unten).
        func slope(_ y: Double) -> Double { tan(pitch * Double.pi / 180 + atan((0.5 - y) * 2 * half)) }
        let up = slope(outline.top), down = slope(outline.bottom)
        guard up - down > 0.05 else { return nil }
        return -down / (up - down)
    }
}

/// Ein Foto im Verlauf: Datum und Körperlinie.
struct BodyPhoto {
    let date: Date
    let outline: BodyOutline?
    /// Taugt für sich allein zum Vergleichen.
    let isUsable: Bool

    /// Ohne Linie oder angeschnitten: lässt sich nicht einmal zeichnen.
    var isCutOff: Bool { outline?.isCutOff ?? true }

    init(date: Date, outline: BodyOutline?) {
        self.date = date
        self.outline = outline
        isUsable = AlignmentIssue.inSinglePhoto(outline).isEmpty
    }
}

/// Alle Fotos, ältestes zuerst. Hier steht für die ganze App, womit verglichen wird und ab wann etwas als Veränderung gilt.
struct PhotoSeries {
    /// Zwei Fotos belegen sich nur gegenseitig, wenn so viel Zeit dazwischen liegt.
    static let spacing: TimeInterval = 3 * 86_400

    let photos: [BodyPhoto]

    /// Startbild für ein Foto: das älteste davor, das für sich taugt und zu ihm passt (Kleidung, Neigung, Haltung, Abstand).
    func reference(for index: Int) -> Int? {
        guard photos.indices.contains(index), photos[index].isUsable else { return nil }
        return photos.indices[..<index].first { photos[$0].isUsable && pair($0, index).isComparable }
    }

    /// Ein Fotopaar ohne Bestätigung. Über 7 % an den Schultern gelten als gedreht, außer der Unterschied ist nach und nach gewachsen und
    /// drei Fotos nacheinander zeigen ihn. Stand das ältere Foto schräg, wird mit ihm gar nicht verglichen.
    func pair(_ start: Int, _ end: Int) -> OutlineComparison {
        let found = OutlineComparison(before: photos[start].outline, after: photos[end].outline)
        if found.isComparable, start < end, isSkewed(start) { return OutlineComparison(issues: [.turned], shoulders: nil, waist: nil) }
        guard found.issues == [.turned], isLasting(start, end) else { return found }
        return OutlineComparison(before: photos[start].outline, after: photos[end].outline, isLasting: true)
    }

    /// So weit dürfen die drei Fotos untereinander abweichen, in Prozent: die normale Streuung einer Aufnahme.
    static let lastingSpread = 4.0

    /// Unterschied der Schultern zum Startbild bei allen brauchbaren späteren Fotos, die abgesehen von der Drehung dazu passen.
    private func shifts(from start: Int) -> [(index: Int, shift: Double)] {
        photos.indices.dropFirst(start + 1).compactMap { index in
            guard photos[index].isUsable else { return nil }
            return OutlineComparison(before: photos[start].outline, after: photos[index].outline, isLasting: true).shoulderShift.map { (index, $0) }
        }
    }

    private func isLasting(_ start: Int, _ end: Int) -> Bool {
        guard start < end else { return false }
        let shifts = shifts(from: start)
        guard let place = shifts.firstIndex(where: { $0.index == end }) else { return false }
        return (max(0, place - 2)...place).contains { first in
            guard first + 2 < shifts.count else { return false }
            let three = Array(shifts[first...(first + 2)])
            let values = three.map(\.shift)
            guard let low = values.min(), let high = values.max(), high - low <= Self.lastingSpread else { return false }
            guard low >= OutlineComparison.shoulderTolerance || high <= -OutlineComparison.shoulderTolerance else { return false }
            guard zip(three, three.dropFirst()).allSatisfy({ photos[$1.index].date.timeIntervalSince(photos[$0.index].date) >= Self.spacing }) else { return false }
            return Self.isGradual(shifts[...(first + 2)].map(\.shift))
        }
    }

    /// Stand das Startbild schräg? Dann zeigen die späteren Fotos den Unterschied mit einem Sprung und nicht nach und nach.
    private func isSkewed(_ start: Int) -> Bool {
        // Erst die schnelle Frage, nur aus den Breiten: Weicht die Mitte aller späteren Fotos überhaupt ab?
        guard let old = photos[start].outline?.shoulderShare,
              Self.isOff(photos[(start + 1)...].compactMap { photo in photo.outline?.shoulderShare.map { ($0 / old - 1) * 100 } }) else { return false }
        let values = shifts(from: start).map(\.shift)
        return Self.isOff(values) && !Self.isGradual(values)
    }

    /// Mindestens drei Fotos, und in der Mitte liegen sie über der Schwelle.
    private static func isOff(_ shifts: [Double]) -> Bool {
        shifts.count >= 3 && abs(shifts.sorted()[shifts.count / 2]) >= OutlineComparison.shoulderTolerance
    }

    /// So viel kleiner muss der Rest beim Anstieg sein, damit er als gewachsen gilt. Im Zweifel war es ein Sprung.
    static let growthShare = 0.75

    /// Ist der Unterschied nach und nach gewachsen, oder war er mit einem Sprung da? Körper wachsen langsam; ein Sprung kommt von der Aufnahme.
    /// Verglichen wird, was die Werte besser trifft: eine Stufe oder ein Anstieg über mindestens zwei Schritte.
    /// - Parameter shifts: Unterschied zum Startbild in Prozent, ältestes Foto zuerst. Das Startbild selbst zählt als 0.
    static func isGradual(_ shifts: [Double]) -> Bool {
        let values = [0] + shifts
        guard values.count >= 4 else { return false }
        /// Rest, der bleibt, wenn die Werte bis `a` unten liegen, bis `b` gleichmäßig steigen und danach oben bleiben.
        func rest(_ a: Int, _ b: Int) -> Double {
            let shape = values.indices.map { min(max(Double($0 - a) / Double(b - a), 0), 1) }
            let count = Double(values.count)
            let middleX = shape.reduce(0, +) / count, middleY = values.reduce(0, +) / count
            var xx = 0.0, xy = 0.0, yy = 0.0
            for (x, y) in zip(shape, values) {
                xx += (x - middleX) * (x - middleX)
                xy += (x - middleX) * (y - middleY)
                yy += (y - middleY) * (y - middleY)
            }
            return xx > 0 ? yy - xy * xy / xx : yy
        }
        let last = values.count - 1
        let jump = (0..<last).map { rest($0, $0 + 1) }.min() ?? 0
        let growth = (0..<(last - 1)).flatMap { a in ((a + 2)...last).map { rest(a, $0) } }.min() ?? 0
        return growth < jump * growthShare
    }

    /// Foto, mit dem das nächste verglichen wird: Startbild des neuesten brauchbaren, sonst dieses selbst.
    var target: Int? {
        photos.lastIndex { $0.isUsable }.map { reference(for: $0) ?? $0 }
    }

    /// Vergleich zweier Fotos. Eine Veränderung steht erst fest, wenn das Foto davor oder danach sie in derselben Richtung zeigt.
    func comparison(from start: Int, to end: Int) -> OutlineComparison {
        let found = pair(start, end)
        guard found.isComparable, start < end else { return found }
        return found.confirmed(by: witnesses(from: start, to: end).map { pair(start, $0) })
    }

    /// Je ein Foto davor und danach, das zum Startbild passt und eine Veränderung bestätigen kann.
    /// - Parameter counts: nimmt nur Fotos, für die das gilt (z. B. mit Körperfett-Schätzung).
    func witnesses(from start: Int, to end: Int, where counts: (Int) -> Bool = { _ in true }) -> [Int] {
        guard start < end else { return [] }
        let before = Array(((start + 1)..<end).reversed()), after = Array(photos.indices.dropFirst(end + 1))
        return [witness(start, before.filter(counts), end), witness(start, after.filter(counts), end)].compactMap { $0 }
    }

    /// Körperfett zweier Fotos. Auch hier zählt eine Veränderung erst, wenn ein weiteres Foto sie in derselben Richtung zeigt.
    /// - Parameter ranges: Schätzung je Foto, `nil` ohne Auswertung.
    func bodyFat(_ ranges: [BodyFatRange?], from start: Int, to end: Int) -> BodyFatChange.Verdict {
        guard ranges.count == photos.count, start < end, let old = ranges[start], let new = ranges[end] else { return .same }
        let step = BodyFatChange.step(before: old, after: new)
        guard step != 0 else { return .same }
        let agrees = witnesses(from: start, to: end) { ranges[$0] != nil }.contains { index in
            guard let other = ranges[index] else { return false }
            return BodyFatChange.step(before: old, after: other) * step > 0
        }
        return agrees ? .changed(step) : .open
    }

    /// Nächstes brauchbares Foto, das zum Startbild passt und weit genug von beiden entfernt ist.
    private func witness(_ start: Int, _ order: [Int], _ end: Int) -> Int? {
        for index in order {
            let photo = photos[index]
            guard photo.isUsable, abs(photo.date.timeIntervalSince(photos[end].date)) >= Self.spacing,
                  photo.date.timeIntervalSince(photos[start].date) >= Self.spacing else { continue }
            if pair(start, index).isComparable { return index }
        }
        return nil
    }
}

/// Kleidung zur Auswahl nach der Aufnahme: „Dasselbe wie am 12. November“.
struct OutfitOption: Equatable, Identifiable {
    /// `nil` = Foto aus der Zeit vor dieser Frage; es bekommt seine Kennung erst mit der Antwort.
    let outfit: String?
    /// Zuletzt an diesem Tag getragen.
    let date: Date
    var id: Date { date }

    static let limit = 3
    /// Beim Einlesen und Ändern alter Fotos stehen mehr zur Wahl als gleich nach der Aufnahme.
    static let longLimit = 8

    /// Neueste zuerst, jede Kleidung einmal, nur von Fotos, die sich vergleichen lassen.
    static func options(from photos: [BodyPhoto], limit: Int = OutfitOption.limit) -> [OutfitOption] {
        var result: [OutfitOption] = []
        for photo in photos.sorted(by: { $0.date > $1.date }) where photo.isUsable {
            let outfit = photo.outline?.capture?.outfit
            if let outfit, result.contains(where: { $0.outfit == outfit }) { continue }
            result.append(OutfitOption(outfit: outfit, date: photo.date))
        }
        return Array(result.prefix(limit))
    }

    static func newID() -> String { UUID().uuidString }
}

/// Führung bei der Aufnahme: Steht das iPhone so geneigt wie beim Startbild?
enum TiltGuide: Equatable {
    /// Kamera etwas nach oben oder unten richten, iPhone gerade stellen (nicht zur Seite gekippt), passt.
    case up, down, level, good

    /// - Parameters:
    ///   - target: Neigung des Startbilds. `nil` = noch keines, dann möglichst senkrecht.
    static func make(pitch: Double, roll: Double, target: Double?) -> TiltGuide {
        if abs(roll) > 4 { return .level }
        // Enger als die Grenze beim Vergleich: Bis zum Auslösen darf sich noch etwas bewegen.
        let slack = target == nil ? OutlineComparison.angleTolerance : OutlineComparison.angleTolerance / 2
        let off = pitch - (target ?? 0)
        if abs(off) <= slack { return .good }
        return off > 0 ? .down : .up
    }

    var text: String {
        switch self {
        case .up: return T("tilt.up")
        case .down: return T("tilt.down")
        case .level: return T("tilt.level")
        case .good: return T("tilt.good")
        }
    }

    /// Neigung der Blickrichtung in Grad aus der Schwerkraft: über 0 blickt die Kamera nach oben.
    static func pitch(gravityZ: Double, isFront: Bool) -> Double {
        asin(min(max(isFront ? -gravityZ : gravityZ, -1), 1)) * 180 / Double.pi
    }

    /// Seitliche Kippung in Grad, 0 = Hochformat gerade.
    static func roll(gravityX: Double, gravityY: Double) -> Double {
        atan2(gravityX, -gravityY) * 180 / Double.pi
    }
}

extension OutlineComparison {
    /// Kein Vergleich, auch keine Begründung (Schutz bei niedrigem Gewicht, Schwangerschaft).
    static var hidden: OutlineComparison { OutlineComparison(issues: [], shoulders: nil, waist: nil) }

    /// Das bestätigende Foto muss mindestens diesen Teil der Schwelle in dieselbe Richtung zeigen.
    static let witnessShare = 0.9

    /// Nur was ein weiteres Foto bestätigt, bleibt eine Zahl. Alles andere steht als „noch offen“ da.
    func confirmed(by others: [OutlineComparison]) -> OutlineComparison {
        func check(_ change: Change?, _ part: (OutlineComparison) -> Double?, _ tolerance: Double) -> Change? {
            guard let change, !change.isSame else { return change }
            let least = tolerance * Self.witnessShare
            let agrees = others.contains { other in
                guard let shift = part(other), abs(shift) >= least else { return false }
                return (shift > 0) == (change.percent > 0)
            }
            return agrees ? change : Change(percent: 0, isOpen: true)
        }
        return OutlineComparison(issues: issues, shoulders: check(shoulders, \.shoulderShift, Self.shoulderTolerance),
                                 waist: check(waist, \.waistShift, Self.waistTolerance))
    }

    /// Mindestens eine Stelle wartet noch auf das nächste Foto.
    var isOpen: Bool { shoulders?.isOpen == true || waist?.isOpen == true }
}
