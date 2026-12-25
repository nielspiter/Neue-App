import SwiftUI

/// Rechnung hinter dem Haarfeld (ohne Ansicht prüfbar): welche Striche stehen, neu sind oder fehlen.
enum HaarfeldMath {
    enum Kind: Equatable { case standing, added, missing }

    /// Striche je Zone. Der Unterschied zwischen den Stufen ist ohne Lesen zu sehen.
    static func count(_ level: DensityLevel) -> Int {
        switch level {
        case .veryThin: return 12
        case .thin: return 24
        case .medium: return 42
        case .dense: return 68
        }
    }

    /// Art jedes Strichs, nach festem Rang. Ohne frühere Stufe gibt es weder neue noch fehlende Striche.
    static func kinds(level: DensityLevel, previous: DensityLevel?) -> [Kind] {
        let now = count(level)
        let before = previous.map(count) ?? now
        return (0..<max(now, before)).map { index in
            if index >= now { return .missing }
            return index >= before ? .added : .standing
        }
    }

    struct Stroke: Equatable {
        let start: CGPoint
        let control: CGPoint
        let end: CGPoint
    }

    /// Strich Nummer `index` einer Zone in einem Feld der Größe `size`. Immer am selben Platz.
    static func stroke(_ index: Int, zone: HairZone, size: CGSize, length base: CGFloat) -> Stroke {
        let data = places(zone)
        let x = CGFloat(data[index * 3]) / 255
        let y = CGFloat(data[index * 3 + 1]) / 255
        let spread = CGFloat(data[index * 3 + 2]) / 255
        let inset = base * 0.35
        let centerX = inset + x * max(size.width - 2 * inset, 1)
        let centerY = base / 2 + y * max(size.height - base, 1)
        let turn = angle(zone, x: x, y: y, spread: spread)
        let length = base * (0.85 + 0.3 * spread)
        let dx = cos(turn) * length / 2
        let dy = sin(turn) * length / 2
        return Stroke(
            start: CGPoint(x: centerX - dx, y: centerY - dy),
            control: CGPoint(x: centerX - dy * 0.36, y: centerY + dx * 0.36),
            end: CGPoint(x: centerX + dx, y: centerY + dy)
        )
    }

    private static func places(_ zone: HairZone) -> [UInt8] {
        switch zone {
        case .hairline: return HaarfeldPlaces.hairline
        case .top: return HaarfeldPlaces.top
        case .crown: return HaarfeldPlaces.crown
        }
    }

    /// Wuchsrichtung: am Ansatz aufgefächert, am Oberkopf schräg, am Wirbel im Kreis.
    private static func angle(_ zone: HairZone, x: CGFloat, y: CGFloat, spread: CGFloat) -> CGFloat {
        let wobble = (spread - 0.5) * 0.12
        switch zone {
        case .hairline: return -CGFloat.pi / 2 + (x - 0.5) * 1.1 + wobble
        case .top: return -CGFloat.pi / 2 + 0.3 + wobble
        case .crown: return atan2((y - 0.47) * 1.7, x - 0.5) + CGFloat.pi / 2 - 0.28 + wobble
        }
    }
}

/// Das Haarfeld: drei Zonen nebeneinander, je dichter, desto mehr Striche. Neues und Fehlendes in der Signalfarbe.
struct Haarfeld: View, Animatable {
    let levels: [HairZone: DensityLevel]
    var previous: [HairZone: DensityLevel] = [:]
    var height: CGFloat = 200
    var spacing: CGFloat = 18
    /// 0 = Veränderung noch nicht gezeichnet, 1 = fertig.
    var growth: CGFloat = 1

    var animatableData: CGFloat {
        get { growth }
        set { growth = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let width = (size.width - 2 * spacing) / 3
            for zone in HairZone.allCases {
                var part = context
                part.translateBy(x: CGFloat(zone.photoIndex) * (width + spacing), y: 0)
                draw(zone, in: &part, size: CGSize(width: width, height: size.height))
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(HaarfeldText.summary(levels))
    }

    private var length: CGFloat { min(34, height * 0.24 + 2) }
    private var line: CGFloat { height < 100 ? 1 : 1.2 }

    private func draw(_ zone: HairZone, in context: inout GraphicsContext, size: CGSize) {
        guard let level = levels[zone] else {
            // Zone nicht im Bild: nur die leeren Plätze als kleine Punkte.
            for index in 0..<HaarfeldMath.count(.veryThin) {
                let stroke = HaarfeldMath.stroke(index, zone: zone, size: size, length: length)
                let dot = CGRect(x: stroke.control.x - 1, y: stroke.control.y - 1, width: 2, height: 2)
                context.fill(Path(ellipseIn: dot), with: .color(Ink.line))
            }
            return
        }
        for (index, kind) in HaarfeldMath.kinds(level: level, previous: previous[zone]).enumerated() {
            let stroke = HaarfeldMath.stroke(index, zone: zone, size: size, length: length)
            var path = Path()
            path.move(to: stroke.start)
            path.addQuadCurve(to: stroke.end, control: stroke.control)
            switch kind {
            case .standing:
                context.stroke(path, with: .color(Ink.text), style: StrokeStyle(lineWidth: line, lineCap: .round))
            case .added:
                context.stroke(path.trimmedPath(from: 0, to: max(growth, 0.01)), with: .color(Ink.signal),
                               style: StrokeStyle(lineWidth: line + 0.2, lineCap: .round))
            case .missing:
                var faded = context
                faded.opacity = Double(max(growth, 0.01))
                faded.stroke(path, with: .color(Ink.signal),
                             style: StrokeStyle(lineWidth: line, lineCap: .round, dash: [1, 4]))
            }
        }
    }
}

/// Haarfeld, das die Veränderung beim Erscheinen einmal einzeichnet. Bei „Bewegung reduzieren“ sofort fertig.
struct LiveHaarfeld: View {
    let levels: [HairZone: DensityLevel]
    var previous: [HairZone: DensityLevel] = [:]
    var height: CGFloat = 200
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var growth: CGFloat = 0

    var body: some View {
        Haarfeld(levels: levels, previous: previous, height: height, growth: reduceMotion ? 1 : growth)
            .onAppear {
                guard growth == 0 else { return }
                withAnimation(.easeOut(duration: 0.9).delay(0.25)) { growth = 1 }
            }
    }
}

enum HaarfeldText {
    /// „Ansatz: licht, Oberkopf: mittel, Wirbel: nicht im Bild“
    static func summary(_ levels: [HairZone: DensityLevel]) -> String {
        HairZone.allCases
            .map { "\($0.title): \(levels[$0]?.title ?? T("zone.notVisible"))" }
            .joined(separator: ", ")
    }
}

/// Stufe und Zone unter dem Haarfeld. Bei sehr großer Schrift untereinander, damit kein Wort bricht.
struct ZoneLevels: View {
    let levels: [HairZone: DensityLevel]
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        if size >= .xxLarge {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(HairZone.allCases) { zone in
                    PairRow(title: zone.title, value: levelText(zone), line: false)
                }
            }
        } else {
            HStack(alignment: .top, spacing: 18) {
                ForEach(HairZone.allCases) { zone in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(levelText(zone)).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                        Text(zone.title).font(.subheadline).foregroundStyle(Ink.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .accessibilityHidden(true)
        }
    }

    private func levelText(_ zone: HairZone) -> String { levels[zone]?.title ?? T("zone.notVisible") }
}
