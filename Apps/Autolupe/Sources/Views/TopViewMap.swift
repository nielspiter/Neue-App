import SwiftUI
import PhotoCore

/// Eigene Zeichnung: Auto in der Draufsicht, Fahrtrichtung nach oben, im Raster 100 × 220. Markenzeichen der App.
enum CarDrawing {
    enum Step {
        case move(CGFloat, CGFloat)
        case line(CGFloat, CGFloat)
        /// Zwei Stützpunkte, dann das Ziel.
        case curve(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)
        case close
    }

    static let size = CGSize(width: 100, height: 220)

    /// Karosserie und Spiegel.
    static let outline: [Step] = [
        .move(50, 0), .curve(70, 0, 85, 3, 91, 15), .curve(95, 25, 96, 38, 96, 56), .curve(96, 90, 95, 122, 96, 152),
        .curve(96, 176, 95, 196, 91, 207), .curve(87, 217, 72, 220, 50, 220), .curve(28, 220, 13, 217, 9, 207),
        .curve(5, 196, 4, 176, 4, 152), .curve(5, 122, 4, 90, 4, 56), .curve(4, 38, 5, 25, 9, 15), .curve(15, 3, 30, 0, 50, 0),
        .close, .move(95, 74), .curve(101, 73, 107, 75, 107, 80), .curve(107, 84, 101, 84, 95, 83), .move(5, 74),
        .curve(-1, 73, -7, 75, -7, 80), .curve(-7, 84, -1, 84, 5, 83),
    ]
    /// Scheiben.
    static let glass: [Step] = [
        .move(17, 75), .curve(35, 62, 65, 62, 83, 75), .line(76, 96), .curve(62, 90, 38, 90, 24, 96), .close, .move(24, 166),
        .curve(38, 171, 62, 171, 76, 166), .line(82, 184), .curve(66, 193, 34, 193, 18, 184), .close, .move(88, 84),
        .curve(91, 112, 91, 148, 88, 176), .line(81, 162), .curve(83, 140, 83, 120, 81, 99), .close, .move(12, 84),
        .curve(9, 112, 9, 148, 12, 176), .line(19, 162), .curve(17, 140, 17, 120, 19, 99), .close,
    ]
    /// Haubenkanten, Leuchten, B-Säule: feine, blasse Linien.
    static let detail: [Step] = [
        .move(83, 70), .curve(82, 48, 80, 30, 72, 14), .move(77, 6), .curve(84, 8, 88, 14, 90, 24), .move(72, 214),
        .curve(82, 212, 87, 207, 90, 198), .move(89, 130), .line(82.6, 130), .move(17, 70), .curve(18, 48, 20, 30, 28, 14),
        .move(23, 6), .curve(16, 8, 12, 14, 10, 24), .move(28, 214), .curve(18, 212, 13, 207, 10, 198), .move(11, 130),
        .line(17.4, 130),
    ]
    static let wheels: [Step] = [
        .move(97, 34), .curve(101, 34, 101, 37, 101, 40), .line(101, 56), .curve(101, 60, 101, 62, 97, 62), .close,
        .move(97, 156), .curve(101, 156, 101, 159, 101, 162), .line(101, 178), .curve(101, 182, 101, 184, 97, 184), .close,
        .move(3, 34), .curve(-1, 34, -1, 37, -1, 40), .line(-1, 56), .curve(-1, 60, -1, 62, 3, 62), .close, .move(3, 156),
        .curve(-1, 156, -1, 159, -1, 162), .line(-1, 178), .curve(-1, 182, -1, 184, 3, 184), .close,
    ]
}

/// Zeichnet einen Teil des Autos, eingepasst auf die Höhe der Fläche und waagerecht mittig.
struct CarShape: Shape {
    let steps: [CarDrawing.Step]

    func path(in rect: CGRect) -> Path {
        let k = rect.height / CarDrawing.size.height
        let left = rect.midX - CarDrawing.size.width * k / 2
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: left + x * k, y: rect.minY + y * k) }
        var path = Path()
        for step in steps {
            switch step {
            case .move(let x, let y): path.move(to: p(x, y))
            case .line(let x, let y): path.addLine(to: p(x, y))
            case .curve(let ax, let ay, let bx, let by, let x, let y): path.addCurve(to: p(x, y), control1: p(ax, ay), control2: p(bx, by))
            case .close: path.closeSubpath()
            }
        }
        return path
    }
}

/// Punkt einer Station: Befund = großer roter Punkt mit Stationsnummer, ohne Befund = kleiner grauer Punkt ohne Zahl,
/// offen = kleiner hohler Punkt, aktuelle Station im Rundgang = grüner Punkt mit Nummer.
struct StationPin: View {
    let station: StationID
    let state: StationState
    var isCurrent = false
    var isSelected = false
    /// Kleine Karte (Vergleich): Befunde ohne Zahl.
    var compact = false

    private var hasFinding: Bool { state == .flag || state == .check }
    private var isBig: Bool { !compact && (hasFinding || isCurrent) }
    private var size: CGFloat { isBig ? 30 : (compact && hasFinding ? 14 : 10) }
    private var fill: Color {
        if isCurrent { return Lupe.btn }
        if hasFinding { return Lupe.pin }
        return state == .clear ? Lupe.dot : Lupe.bg
    }

    var body: some View {
        ZStack {
            if isSelected {
                Circle().strokeBorder(isCurrent ? Lupe.btn : (hasFinding ? Lupe.pin : Lupe.draw), lineWidth: 2)
                    .frame(width: size + 10, height: size + 10)
            }
            // Heller Rand trennt den Punkt von der Linie des Autos.
            Circle().fill(Lupe.bg).frame(width: size + 4, height: size + 4)
            Circle().fill(fill).frame(width: size, height: size)
            if state == .open, !isCurrent {
                Circle().strokeBorder(Lupe.dot, lineWidth: 2).frame(width: size, height: size)
            }
            if isBig {
                Text("\(station.number)")
                    .font(.system(size: 15, weight: .semibold).monospacedDigit())
                    .foregroundStyle(isCurrent ? Lupe.onAc : Color.white)
            }
        }
        .frame(width: 44, height: 44)
        .contentShape(Circle())
    }
}

/// Draufsicht des Autos mit den zwölf Stationen. `height` gilt für das Auto; die Punkte ragen etwas darüber hinaus.
struct CarMap: View {
    let inspection: Inspection?
    var height: CGFloat = 300
    var compact = false
    var current: StationID?
    var selected: StationID?
    var onTap: ((StationID) -> Void)?

    private var k: CGFloat { height / CarDrawing.size.height }
    /// Platz für Spiegel und Punkte links und rechts.
    private var width: CGFloat { CarDrawing.size.width * k + (compact ? 20 : 60) }

    var body: some View {
        ZStack {
            CarShape(steps: CarDrawing.wheels).fill(Lupe.draw)
            CarShape(steps: CarDrawing.outline).fill(Lupe.bg)
            CarShape(steps: CarDrawing.outline).stroke(Lupe.draw, style: StrokeStyle(lineWidth: compact ? 1.25 : 2, lineJoin: .round))
            CarShape(steps: CarDrawing.glass).fill(Lupe.soft)
            CarShape(steps: CarDrawing.glass).stroke(Lupe.draw, style: StrokeStyle(lineWidth: compact ? 0.75 : 1.25, lineJoin: .round))
            CarShape(steps: CarDrawing.detail).stroke(Lupe.draw.opacity(0.4), style: StrokeStyle(lineWidth: compact ? 0.75 : 1.25, lineCap: .round))
            ForEach(drawOrder) { station in
                pin(station)
                    .position(x: width / 2 + (station.mapPoint.x - 50) * k, y: station.mapPoint.y * k)
            }
        }
        .frame(width: width, height: height)
        .padding(.vertical, compact ? 6 : 14)
    }

    /// Befunde und die aktuelle Station zuletzt, damit sie nie verdeckt sind. Kleine Karte: nur Befunde.
    private var drawOrder: [StationID] {
        let all = StationID.allCases
        let big = all.filter { state($0) == .flag || state($0) == .check || $0 == current }
        return compact ? big : all.filter { !big.contains($0) } + big
    }

    private func state(_ station: StationID) -> StationState { inspection?.state(station) ?? .open }

    @ViewBuilder
    private func pin(_ station: StationID) -> some View {
        let state = state(station)
        let view = StationPin(station: station, state: state, isCurrent: current == station, isSelected: selected == station, compact: compact)
        if let onTap {
            Button {
                Haptics.tick()
                onTap(station)
            } label: { view }
                .buttonStyle(.plain)
                .accessibilityLabel(T("a11y.station", station.number, station.title, state.title))
                .accessibilityAddTraits(selected == station || current == station ? .isSelected : [])
        } else {
            view
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("a11y.station", station.number, station.title, state.title))
        }
    }
}

/// Das Auto mit der ersten Station: Bild der Begrüßungsseite statt eines Systemsymbols.
struct WelcomeCar: View {
    var body: some View {
        CarMap(inspection: nil, height: 200, current: .front)
            .accessibilityHidden(true)
    }
}

extension StationState {
    var title: String {
        switch self {
        case .flag: return T("state.flag")
        case .check: return T("state.check")
        case .clear: return T("state.clear")
        case .open: return T("state.open")
        }
    }
}
