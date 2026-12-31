import SwiftUI
import PhotoCore

// Das Wasser der neuen Gestaltung (`LookVariant.bold`): Himmel und Ufer, die Wasserlinie als Lineal, Lichtbahnen und der liegende Fisch.

/// Farben der Szene. Unter Wasser gilt immer die dunkle Fassung der App-Farben, darum steht dort helle Schrift.
enum BoldWater {
    static let skyTop = FangStyle.dynamic(light: 0xA9C0E4, dark: 0x4F5A6C)
    static let skyLow = FangStyle.dynamic(light: 0xC9D8EE, dark: 0x5F6875)
    static let surface = FangStyle.dynamic(light: 0x7CCFD2, dark: 0x1B6A74)
    static let upper = FangStyle.dynamic(light: 0x2C9AA3, dark: 0x0D4650)
    static let middle = FangStyle.dynamic(light: 0x0B6975, dark: 0x062A33)
    static let deep = FangStyle.dynamic(light: 0x07434F, dark: 0x04161C)
    /// Teilung und Zahlen des Lineals: auf dem hellen Wasser dunkel, nachts weiß.
    static let scale = FangStyle.dynamic(light: 0x06323C, dark: 0xFFFFFF)
    /// Schrift auf dem weißen Knopf.
    static let onWhite = Color(red: 0.027, green: 0.263, blue: 0.310)
}

/// Rechnung hinter der neuen Seite „Heute“: Maßstab, Höhe des Himmels, Teilung des Lineals. Reine Logik, getestet.
enum BoldTodayMath {
    /// Null des Lineals und freier Rand rechts.
    static let left: CGFloat = 22
    /// Lineal samt Zahlen.
    static let ruler: CGFloat = 46
    /// Höhe des Uferbilds geteilt durch die Breite.
    static let shore: CGFloat = 596.0 / 1182.0
    static let mostSky: CGFloat = 225
    static let leastSky: CGFloat = 110
    /// Auf dem kleinen iPhone gibt der Himmel noch etwas mehr nach; Datum und Gewässer passen gerade hinein.
    static let tightSky: CGFloat = 100
    /// Unter dieser Himmelshöhe steht das Gewässer vor den Bäumen.
    static let openSky: CGFloat = 150
    /// Luft unter der letzten Zeile: 18 weicher Auslauf über dem Knopf und 10 Abstand.
    static let foot: CGFloat = 28
    /// Unter dieser Breite passen Zahl und Worte nicht mehr neben den zweiten Fisch.
    static let besideRoom: CGFloat = 100

    /// Ein Fisch auf der Seite: Länge, oberes Ende der Schätzung (sonst die Länge) und Höhe je Länge.
    struct Entry: Equatable {
        let cm: Double
        let end: Double
        let ratio: CGFloat
    }

    struct Plan: Equatable {
        /// Punkte je Zentimeter.
        let scale: CGFloat
        let sky: CGFloat
        let numberSize: CGFloat
        /// Steht das zweite Paar Zahl und Name rechts neben seinem Fisch?
        let isBeside: Bool
    }

    /// Welche zwei Fänge am Lineal liegen: Ein Rekord führt, danach zählt die Länge. Gleiche behalten ihre Reihenfolge.
    static func leads(_ lengths: [Double], records: [Bool]) -> [Int] {
        let order = lengths.indices.sorted { a, b in
            let first = records.indices.contains(a) && records[a]
            let second = records.indices.contains(b) && records[b]
            if first != second { return first }
            if lengths[a] != lengths[b] { return lengths[a] > lengths[b] }
            return a < b
        }
        return Array(order.prefix(2))
    }

    /// `room` = sichtbare Höhe über dem Knopf. Der längste Fisch füllt die Breite; reicht die Höhe nicht, gibt zuerst der Himmel nach,
    /// dann werden beide Fische kleiner. Ein sehr kurzer Fisch bleibt klein: Das Lineal geht immer bis mindestens 20 Zentimeter.
    static func plan(width: CGFloat, room: CGFloat, fish: [Entry]) -> Plan {
        let longest = CGFloat(max(fish.map(\.end).max() ?? 0, 20))
        let full = max(width - left * 2, 100) / longest
        let isTight = room < 520
        let number: CGFloat = isTight ? 44 : 64
        let least = isTight ? tightSky : leastSky
        var scale = full
        for step in 0...8 {
            scale = full * (1 - CGFloat(step) * 0.05)
            if need(scale: scale, width: width, number: number, fish: fish) + least <= room { break }
        }
        let used = need(scale: scale, width: width, number: number, fish: fish)
        let sky = min(max(room - used, least), mostSky)
        return Plan(scale: scale, sky: sky, numberSize: number, isBeside: isBeside(scale: scale, width: width, fish: fish))
    }

    static func isBeside(scale: CGFloat, width: CGFloat, fish: [Entry]) -> Bool {
        guard fish.count > 1 else { return false }
        return width - left - CGFloat(fish[1].end) * scale - 16 - FangStyle.gutter >= besideRoom
    }

    /// Höhe unter der Wasserlinie: Lineal, erster Fisch, seine Worte, zweiter Fisch mit seinen Worten, Luft.
    static func need(scale: CGFloat, width: CGFloat, number: CGFloat, fish: [Entry]) -> CGFloat {
        guard let first = fish.first else { return ruler }
        let words = max(number * 1.2, 66)
        var sum: CGFloat = ruler + CGFloat(first.cm) * scale * first.ratio + 2 + words
        if fish.count > 1 {
            let second = fish[1]
            let height = CGFloat(second.cm) * scale * second.ratio
            // Zahl, dann Art, Rekord und Uhrzeit untereinander.
            let column = number * 1.2 + 64
            sum += 8 + (isBeside(scale: scale, width: width, fish: fish) ? max(height, column) : height + 2 + words)
        }
        return sum + foot
    }

    /// Abstand der Zahlen am Lineal in Zentimetern: mindestens 44 Punkte.
    static func step(scale: CGFloat) -> Int {
        for step in [1, 2, 5, 10, 20, 50] where CGFloat(step) * scale >= 44 { return step }
        return 100
    }

    /// Abstand der kleinen Striche in Zentimetern: mindestens 5 Punkte.
    static func minor(scale: CGFloat) -> Double {
        let step = Double(self.step(scale: scale))
        for part in [10.0, 5, 2] where CGFloat(step / part) * scale >= 5 { return step / part }
        return step
    }
}

/// Himmel und Ufer über der Wasserlinie. Nur Stimmung: kein Foto eines bestimmten Gewässers.
struct BoldShore: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        GeometryReader { geo in
            let full = geo.size.width * BoldTodayMath.shore
            let height = min(full, geo.size.height)
            // Bei wenig Himmel beginnt das Ufer tiefer, damit die Worte davor lesbar bleiben.
            let clear = min(max(0.16 + (185 - height) * 0.0064, 0.16), 0.32)
            ZStack(alignment: .bottom) {
                LinearGradient(colors: [BoldWater.skyTop, BoldWater.skyLow], startPoint: .top, endPoint: .bottom)
                Image("szene-ufer")
                    .resizable()
                    .interpolation(.high)
                    .frame(width: geo.size.width, height: full)
                    .overlay(Color.black.opacity(scheme == .dark ? 0.5 : 0))
                    .frame(width: geo.size.width, height: height, alignment: .bottom)
                    .clipped()
                    .mask {
                        LinearGradient(stops: [.init(color: .clear, location: clear), .init(color: .black, location: clear + 0.4)],
                                       startPoint: .top, endPoint: .bottom)
                    }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Wasser unter der Linie: von hell nach tief, mit Lichtbahnen von oben.
struct BoldWaterColumn: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let light: Double = scheme == .dark ? 0.15 : 0.34
        ZStack {
            LinearGradient(stops: [
                .init(color: BoldWater.surface, location: 0), .init(color: BoldWater.upper, location: 0.17),
                .init(color: BoldWater.middle, location: 0.44), .init(color: BoldWater.deep, location: 1)
            ], startPoint: .top, endPoint: .bottom)
            Canvas { context, size in Self.rays(&context, size, light) }
        }
        .accessibilityHidden(true)
    }

    /// Je Bahn: links und rechts oben, links und rechts unten, als Anteil der Breite.
    private static let shafts: [[CGFloat]] = [[0.02, 0.10, -0.12, 0.06], [0.20, 0.27, 0.10, 0.30], [0.42, 0.55, 0.42, 0.70],
                                              [0.68, 0.74, 0.78, 0.95], [0.88, 1.00, 1.05, 1.35]]

    private static func rays(_ context: inout GraphicsContext, _ size: CGSize, _ light: Double) {
        let depth = size.height * 0.72
        context.addFilter(.blur(radius: 9))
        let shading = GraphicsContext.Shading.linearGradient(Gradient(colors: [Color.white.opacity(light), Color.white.opacity(0)]),
                                                             startPoint: .zero, endPoint: CGPoint(x: 0, y: depth))
        for shaft in shafts {
            var path = Path()
            path.move(to: CGPoint(x: shaft[0] * size.width, y: 0))
            path.addLine(to: CGPoint(x: shaft[1] * size.width, y: 0))
            path.addLine(to: CGPoint(x: shaft[3] * size.width, y: depth))
            path.addLine(to: CGPoint(x: shaft[2] * size.width, y: depth))
            path.closeSubpath()
            context.fill(path, with: shading)
        }
    }
}

/// Die Wasserlinie. Sie bewegt sich ruhig; bei „Bewegung reduzieren“ und auf Bildschirmfotos steht sie still.
struct BoldWaveLine: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase

    var body: some View {
        let isStill = reduceMotion || ScreenshotSupport.isRunning || phase != .active
        TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: isStill)) { time in
            let seconds = time.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3600)
            let drift: Double = isStill ? 0 : seconds * 0.8
            Canvas { context, size in Self.draw(&context, size, drift) }
        }
        .frame(height: 20)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private static func draw(_ context: inout GraphicsContext, _ size: CGSize, _ drift: Double) {
        let middle = size.height / 2
        var line = Path()
        for x in stride(from: CGFloat(0), through: size.width + 6, by: 6) {
            let long: Double = sin(Double(x) * 0.032 + drift) * 3.2
            let short: Double = sin(Double(x) * 0.071 + 1 - drift * 0.6) * 1.7
            let point = CGPoint(x: x, y: middle + CGFloat(long + short))
            if x == 0 { line.move(to: point) } else { line.addLine(to: point) }
        }
        var water = line
        water.addLine(to: CGPoint(x: size.width + 6, y: size.height))
        water.addLine(to: CGPoint(x: 0, y: size.height))
        water.closeSubpath()
        context.fill(water, with: .color(BoldWater.surface))
        context.stroke(line, with: .color(.white.opacity(0.95)), lineWidth: 2)
    }
}

/// Das Lineal an der Wasserlinie: 0 am Maul, kräftige Zahlen, je Fisch ein kräftiger Endstrich.
struct BoldRuler: View {
    let scale: CGFloat
    let marks: [Double]

    var body: some View {
        Canvas { context, size in draw(&context, size) }
            .frame(height: BoldTodayMath.ruler)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize) {
        guard scale > 0 else { return }
        let left = BoldTodayMath.left
        let most = Int(((size.width - left * 2) / scale + 0.01).rounded(.down))
        let step = BoldTodayMath.step(scale: scale)
        let minor = BoldTodayMath.minor(scale: scale)
        let top: CGFloat = 8
        let color = GraphicsContext.Shading.color(BoldWater.scale)
        for index in 0...max(Int(Double(most) / minor), 0) {
            let x = left + CGFloat(Double(index) * minor) * scale
            context.fill(Path(CGRect(x: x - 0.6, y: top, width: 1.2, height: 7)), with: .color(BoldWater.scale.opacity(0.75)))
        }
        let last = most / step * step
        for cm in stride(from: 0, through: last, by: step) {
            let x = left + CGFloat(cm) * scale
            context.fill(Path(CGRect(x: x - 1, y: top, width: 2, height: 14)), with: color)
            let isLast = cm == last && last > 0
            let word = isLast ? String(cm) + " " + T("table.cm") : String(cm)
            let number = context.resolve(Text(word).font(.system(size: 15, weight: .bold)).foregroundColor(BoldWater.scale))
            let half = number.measure(in: size).width / 2
            let center = min(max(x, left - 3 + half), size.width - 8 - half)
            context.draw(number, at: CGPoint(x: center, y: top + 26), anchor: .center)
        }
        for mark in marks {
            let x = left + CGFloat(mark) * scale
            context.fill(Path(roundedRect: CGRect(x: x - 2, y: top - 3, width: 4, height: 21), cornerRadius: 2), with: color)
        }
    }
}

/// Ein Fisch im Wasser, Maul links an der Null: Schatten darunter, die Tiefe färbt ihn leicht. Gemessenes hat Striche an beiden Enden,
/// Geschätztes ein helles Band.
struct BoldFish: View {
    let figure: FishFigure
    let length: CGFloat
    /// Band der Schätzung in Punkten ab dem Maul.
    var band: ClosedRange<CGFloat>? = nil
    /// Wie stark das Wasser den Fisch färbt.
    var tint: Double = 0.5

    var body: some View {
        let height = length * figure.ratio
        ZStack(alignment: .topLeading) {
            Image(figure.assetName).renderingMode(.template).resizable()
                .foregroundStyle(Color.black)
                .frame(width: length, height: height)
                .blur(radius: 13)
                .opacity(0.32)
                .offset(y: height * 0.2)
            if let band {
                Rectangle().fill(Color.white.opacity(0.24))
                    .frame(width: max(band.upperBound - band.lowerBound, 1), height: height)
                    .offset(x: band.lowerBound)
            }
            Image(figure.assetName).resizable().interpolation(.high)
                .frame(width: length, height: height)
                .overlay {
                    LinearGradient(colors: [Color(red: 0.75, green: 0.94, blue: 0.94).opacity(0.26 * tint),
                                            Color(red: 0.02, green: 0.27, blue: 0.33).opacity(0.42 * tint)],
                                   startPoint: .top, endPoint: .bottom)
                        .mask { Image(figure.assetName).resizable() }
                }
            if band == nil {
                end(height).offset(x: -1)
                end(height).offset(x: length - 1)
            }
        }
        .frame(width: max(length, band?.upperBound ?? 0), height: height, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func end(_ height: CGFloat) -> some View {
        Rectangle().fill(Color.white.opacity(0.9)).frame(width: 2, height: height)
    }
}

/// Weißer Hauptknopf auf dem Wasser.
struct BoldWaterButtonStyle: ButtonStyle {
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FangStyle.font(17, .semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(BoldWater.onWhite)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 76 : 56)
            .background(Capsule().fill(Color.white))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .contentShape(Capsule())
    }
}
