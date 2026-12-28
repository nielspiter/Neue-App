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
        return photos[..<index].firstIndex { $0.isUsable && OutlineComparison(before: $0.outline, after: photos[index].outline).isComparable }
    }

    /// Foto, mit dem das nächste verglichen wird: Startbild des neuesten brauchbaren, sonst dieses selbst.
    var target: Int? {
        photos.lastIndex { $0.isUsable }.map { reference(for: $0) ?? $0 }
    }

    /// Vergleich zweier Fotos. Eine Veränderung steht erst fest, wenn das Foto davor oder danach sie in derselben Richtung zeigt.
    func comparison(from start: Int, to end: Int) -> OutlineComparison {
        let pair = OutlineComparison(before: photos[start].outline, after: photos[end].outline)
        guard pair.isComparable, start < end else { return pair }
        let before = Array(((start + 1)..<end).reversed()), after = Array(photos.indices.dropFirst(end + 1))
        return pair.confirmed(by: [witness(start, before, end), witness(start, after, end)].compactMap { $0 })
    }

    /// Nächstes brauchbares Foto, das zum Startbild passt und weit genug von beiden entfernt ist.
    private func witness(_ start: Int, _ order: [Int], _ end: Int) -> OutlineComparison? {
        for index in order {
            let photo = photos[index]
            guard photo.isUsable, abs(photo.date.timeIntervalSince(photos[end].date)) >= Self.spacing,
                  photo.date.timeIntervalSince(photos[start].date) >= Self.spacing else { continue }
            let pair = OutlineComparison(before: photos[start].outline, after: photo.outline)
            if pair.isComparable { return pair }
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

    /// Neueste zuerst, jede Kleidung einmal, nur von Fotos, die sich vergleichen lassen.
    static func options(from photos: [BodyPhoto]) -> [OutfitOption] {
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
