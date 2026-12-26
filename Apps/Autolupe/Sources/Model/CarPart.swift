import CoreGraphics
import Foundation

/// Links oder rechts am Auto, vom Fahrersitz aus.
enum CarSide: String, Sendable {
    case left, right
}

extension StationID {
    /// Seite, an der die Station liegt; `nil` vorn, hinten, innen und bei den Reifen.
    var side: CarSide? {
        switch self {
        case .fenderFR, .sideR, .rearR: return .right
        case .fenderFL, .sideL, .rearL: return .left
        default: return nil
        }
    }
}

/// Bauteil, an dem ein Fund sitzt. Die Kennungen kommen aus der Auswertung (`PARTS` in `proxy/src/recipes/autolupe.ts`).
/// Der Punkt am Auto gehört auf das Bauteil, nicht auf die Station: Der Stoßfänger ist auch vom Kotflügel aus zu sehen.
enum CarPart: String, CaseIterable, Sendable {
    case frontBumper = "front_bumper"
    case headlight
    case hood
    case windscreen
    case roof
    case fender
    case mirror
    case frontDoor = "front_door"
    case rearDoor = "rear_door"
    case sideWindow = "side_window"
    case sill
    case rearQuarter = "rear_quarter"
    case frontWheel = "front_wheel"
    case rearWheel = "rear_wheel"
    case rearWindow = "rear_window"
    case tailgate
    case taillight
    case rearBumper = "rear_bumper"

    /// Bauteil eines Funds. Nennt die Auswertung keines (ältere Berichte), gilt nur, was Art und Station sicher sagen.
    static func of(_ finding: Finding) -> CarPart? {
        if let name = finding.part, let part = CarPart(rawValue: name) { return part }
        switch (finding.kind, finding.station) {
        case ("glass", .front): return .windscreen
        case ("glass", .rear): return .rearWindow
        case ("glass", .sideR), ("glass", .sideL): return .sideWindow
        case ("light", .fenderFR), ("light", .fenderFL): return .headlight
        case ("light", .rearR), ("light", .rearL): return .taillight
        case ("tire", .fenderFR), ("tire", .fenderFL), ("brake", .fenderFR), ("brake", .fenderFL): return .frontWheel
        case ("tire", .rearR), ("tire", .rearL), ("brake", .rearR), ("brake", .rearL): return .rearWheel
        default: return nil
        }
    }

    /// Strecke auf dem Bauteil im Raster 100 × 220 (`CarPlace`). Ein Fund sitzt in ihrer Mitte, mehrere verteilen sich darauf.
    struct Stretch: Equatable, Sendable {
        let start: CGPoint
        let end: CGPoint

        init(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
            start = CGPoint(x: x1, y: y1)
            end = CGPoint(x: x2, y: y2)
        }

        var mirrored: Stretch { Stretch(100 - start.x, start.y, 100 - end.x, end.y) }

        func point(_ share: CGFloat) -> CGPoint {
            CGPoint(x: start.x + (end.x - start.x) * share, y: start.y + (end.y - start.y) * share)
        }
    }

    /// Ohne Seite nur Bauteile, die über die ganze Breite reichen; sonst `nil`, denn geraten wird nicht.
    /// `atCorner`: Fotos vom Kotflügel aus zeigen vom Stoßfänger die Ecke, nicht die Mitte der Front.
    func stretch(_ side: CarSide?, form: CarForm, atCorner: Bool = false) -> Stretch? {
        guard let side else { return middle(form) }
        let onRight = self == .frontBumper && atCorner ? bumperCorner(form) : right(form)
        return side == .right ? onRight : onRight.mirrored
    }

    /// Vordere Ecke des Stoßfängers, vor dem Scheinwerfer. Weiter hinten läge der Punkt schon auf dem Kotflügel.
    private func bumperCorner(_ form: CarForm) -> Stretch {
        form == .suv ? Stretch(82, 5, 94, 11.8) : Stretch(81, 5.6, 90, 10.9)
    }

    private func middle(_ form: CarForm) -> Stretch? {
        switch self {
        case .frontBumper: return Stretch(38, 4, 62, 4)
        case .hood: return Stretch(38, 36, 62, 36)
        case .windscreen: return Stretch(40, 78, 60, 78)
        case .roof: return Stretch(50, 118, 50, 154)
        case .rearWindow: return Stretch(40, rearGlass(form), 60, rearGlass(form))
        case .tailgate: return Stretch(38, lid(form), 62, lid(form))
        case .rearBumper: return Stretch(38, 217, 62, 217)
        default: return nil
        }
    }

    private func right(_ form: CarForm) -> Stretch {
        switch self {
        case .frontBumper: return Stretch(66, 4, 80, 6)
        case .headlight: return Stretch(88.8, 20, 92, 25)
        case .hood: return Stretch(68, 24, 68, 48)
        case .windscreen: return Stretch(60, 78, 74, 78)
        case .roof: return Stretch(68, 118, 68, 154)
        case .fender: return Stretch(94, 54, 94, 72)
        case .mirror: return Stretch(101, 80, 101, 85)
        case .frontDoor: return Stretch(96, 90, 96, 118)
        case .rearDoor: return form == .compact ? Stretch(96, 135, 96, 160) : Stretch(96, 130, 96, 155)
        case .sideWindow: return Stretch(89, 98, 89, 118)
        case .sill: return Stretch(96, 100, 96, 150)
        case .rearQuarter: return Stretch(94, 187, 93, 201)
        case .frontWheel: return Stretch(96, 40, 96, 48)
        case .rearWheel: return Stretch(96, 172, 96, 180)
        case .rearWindow: return Stretch(60, rearGlass(form), 74, rearGlass(form))
        case .tailgate: return Stretch(60, lid(form), 74, lid(form))
        case .taillight: return Stretch(93, form == .compact ? 197 : 200, 91, form == .compact ? 206 : 209)
        case .rearBumper: return Stretch(76, 216, 88, 213)
        }
    }

    /// Mitte der Heckscheibe und Unterkante der Heckklappe: Beim Kombi liegen beide weiter hinten.
    private func rearGlass(_ form: CarForm) -> CGFloat {
        switch form {
        case .compact: return 192
        case .wagon: return 205
        case .suv: return 200
        }
    }

    private func lid(_ form: CarForm) -> CGFloat { form == .compact ? 206 : 213 }
}

/// Wo die Punkte der Funde am Auto sitzen. Reine Rechnung (getestet).
enum FindingPlaces {
    /// Ab diesem Abstand im Raster liegen zwei Punkte nicht mehr aufeinander.
    private static let gap: CGFloat = 14

    /// Stelle je Fund: auf dem Bauteil; ist keines bekannt, an der Station.
    static func map(_ findings: [Finding], form: CarForm) -> [UUID: CGPoint] {
        var groups: [(stretch: CarPart.Stretch, list: [Finding])] = []
        var loose: [Finding] = []
        for finding in findings {
            // Die Station kennt ihre Seite sicherer als das Foto.
            let side = finding.station.side ?? finding.side.flatMap(CarSide.init(rawValue:))
            guard let stretch = CarPart.of(finding)?.stretch(side, form: form, atCorner: finding.station.guide == .corner) else {
                loose.append(finding)
                continue
            }
            if let index = groups.firstIndex(where: { $0.stretch == stretch }) {
                groups[index].list.append(finding)
            } else {
                groups.append((stretch: stretch, list: [finding]))
            }
        }
        var places: [UUID: CGPoint] = [:]
        for group in groups {
            let list = ordered(group.list, along: group.stretch)
            for (index, finding) in list.enumerated() {
                let share: CGFloat = list.count == 1 ? 0.5 : CGFloat(index) / CGFloat(list.count - 1)
                places[finding.id] = group.stretch.point(share)
            }
        }
        for finding in loose {
            places[finding.id] = free(finding.station.mapPoint, taken: Array(places.values))
        }
        return places
    }

    /// Mehrere Funde auf demselben Foto liegen am Auto in derselben Reihenfolge wie im Bild. Auf dem Foto der rechten Seite zeigt
    /// rechts nach vorn, auf dem der linken nach hinten; von vorn gesehen liegt die linke Autoseite rechts im Bild.
    private static func ordered(_ list: [Finding], along stretch: CarPart.Stretch) -> [Finding] {
        guard list.count > 1, list.allSatisfy({ $0.spot != nil }), Set(list.map { $0.photoIndex ?? 0 }).count == 1,
              Set(list.map(\.station)).count == 1 else { return list }
        let dx: CGFloat = stretch.end.x - stretch.start.x
        let dy: CGFloat = stretch.end.y - stretch.start.y
        let isRising: Bool
        if abs(dy) > abs(dx) {
            isRising = stretch.start.x < 50 ? dy > 0 : dy < 0
        } else {
            isRising = stretch.start.y < 110 ? dx < 0 : dx > 0
        }
        return list.sorted { a, b in
            let first: CGFloat = a.spot?.x ?? 0
            let second: CGFloat = b.spot?.x ?? 0
            return isRising ? first < second : first > second
        }
    }

    /// Rückt einen Punkt nach innen, bis er auf keinem anderen liegt.
    private static func free(_ start: CGPoint, taken: [CGPoint]) -> CGPoint {
        var point = start
        let step: CGFloat = start.y < 150 ? 27 : -27
        for _ in 0..<5 {
            guard taken.contains(where: { hypot($0.x - point.x, $0.y - point.y) < gap }) else { return point }
            point.y = min(max(point.y + step, 6), 214)
        }
        return point
    }
}
