import SwiftUI
import PhotoCore

/// Auto in der Draufsicht (Fahrtrichtung nach oben), eigene Zeichnung.
struct CarOutline: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let body = CGRect(x: rect.minX + w * 0.22, y: rect.minY + h * 0.09, width: w * 0.56, height: h * 0.82)
        path.addRoundedRect(in: body, cornerSize: CGSize(width: w * 0.16, height: w * 0.16))
        // Frontscheibe
        path.move(to: CGPoint(x: body.minX + body.width * 0.12, y: body.minY + body.height * 0.30))
        path.addLine(to: CGPoint(x: body.maxX - body.width * 0.12, y: body.minY + body.height * 0.30))
        path.addLine(to: CGPoint(x: body.maxX - body.width * 0.2, y: body.minY + body.height * 0.38))
        path.addLine(to: CGPoint(x: body.minX + body.width * 0.2, y: body.minY + body.height * 0.38))
        path.closeSubpath()
        // Heckscheibe
        path.move(to: CGPoint(x: body.minX + body.width * 0.2, y: body.minY + body.height * 0.72))
        path.addLine(to: CGPoint(x: body.maxX - body.width * 0.2, y: body.minY + body.height * 0.72))
        path.addLine(to: CGPoint(x: body.maxX - body.width * 0.12, y: body.minY + body.height * 0.80))
        path.addLine(to: CGPoint(x: body.minX + body.width * 0.12, y: body.minY + body.height * 0.80))
        path.closeSubpath()
        // Haube und Dach als Linien
        path.move(to: CGPoint(x: body.minX + body.width * 0.15, y: body.minY + body.height * 0.06))
        path.addLine(to: CGPoint(x: body.maxX - body.width * 0.15, y: body.minY + body.height * 0.06))
        return path
    }
}

/// Räder als gefüllte Rechtecke links und rechts der Karosserie.
struct CarWheels: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let wheel = CGSize(width: w * 0.06, height: h * 0.12)
        for y in [0.24, 0.70] {
            for x in [0.16, 0.78] {
                path.addRect(CGRect(x: rect.minX + w * x, y: rect.minY + h * y, width: wheel.width, height: wheel.height))
            }
        }
        return path
    }
}

/// Stationspunkt: auffällig = gefüllt, nachsehen = gestrichelter Ring, ohne Befund = dünner Ring, offen = graue Fläche.
/// Bedeutung nie nur über Farbe.
struct StationDot: View {
    let station: StationID
    let state: StationState
    var size: CGFloat = 22
    var showsNumber = true
    var isCurrent = false

    var body: some View {
        ZStack {
            switch state {
            case .flag:
                Circle().fill(Lupe.warn)
            case .check:
                Circle().fill(Lupe.card)
                Circle().strokeBorder(Lupe.warn, style: StrokeStyle(lineWidth: 2, dash: [3, 2]))
            case .clear:
                Circle().fill(Lupe.card)
                Circle().strokeBorder(Lupe.fg, lineWidth: 1)
            case .open:
                Circle().fill(Lupe.soft)
            }
            if isCurrent {
                Circle().strokeBorder(Lupe.ac, lineWidth: 2.5).padding(-4)
            }
            if showsNumber {
                Text("\(station.number)")
                    .font(.system(size: size * 0.5, weight: Lupe.light ? .semibold : .bold, design: Lupe.light ? .default : .monospaced).monospacedDigit())
                    .foregroundStyle(state == .flag ? Lupe.onAc : Lupe.fg)
                    .minimumScaleFactor(0.5)
            }
        }
        .frame(width: size, height: size)
    }
}

/// Draufsicht-Schadenkarte: das Auto mit den zwölf Stationen und ihrem Stand. Markenzeichen von Autolupe.
struct TopViewDamageMap: View {
    let inspection: Inspection?
    var width: CGFloat = 132
    var showsNumbers = true
    /// Nur auffällige und unsichere Punkte zeigen (Vergleich).
    var onlyFindings = false
    var current: StationID?
    var onTap: ((StationID) -> Void)?

    private var height: CGFloat { width * 1.9 }
    private var dot: CGFloat { max(12, width * 0.17) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            CarWheels().fill(Lupe.draw)
            CarOutline().stroke(Lupe.draw, lineWidth: max(1, width / 90))
            ForEach(StationID.allCases) { station in
                let state = inspection?.state(station) ?? .open
                if !onlyFindings || state == .flag || state == .check {
                    let point = station.mapPoint
                    let dotView = StationDot(station: station, state: state, size: dot, showsNumber: showsNumbers,
                                             isCurrent: current == station)
                    Group {
                        if let onTap {
                            Button { onTap(station) } label: { dotView }
                                .buttonStyle(.plain)
                                .accessibilityLabel(T("a11y.station", station.number, station.title, stateText(state)))
                        } else {
                            dotView
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel(T("a11y.station", station.number, station.title, stateText(state)))
                        }
                    }
                    .position(x: width * point.x, y: height * point.y)
                }
            }
        }
        .frame(width: width, height: height)
    }

    private func stateText(_ state: StationState) -> String {
        switch state {
        case .flag: return T("state.flag")
        case .check: return T("state.check")
        case .clear: return T("state.clear")
        case .open: return T("state.open")
        }
    }
}

/// Legende der Draufsicht: Form und Wort, nie nur Farbe.
struct MapLegend: View {
    var body: some View {
        FlowLayout(spacing: 10) {
            item(.flag, T("state.flag"))
            item(.check, T("state.check"))
            item(.clear, T("state.clear"))
            item(.open, T("state.open"))
        }
    }

    private func item(_ state: StationState, _ text: String) -> some View {
        HStack(spacing: 4) {
            StationDot(station: .front, state: state, size: 12, showsNumber: false)
            Text(text).lupe(.note).foregroundStyle(Lupe.mute)
        }
    }
}
