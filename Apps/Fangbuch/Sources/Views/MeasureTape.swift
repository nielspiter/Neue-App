import SwiftUI
import PhotoCore

/// Rechnung für das Maßband (Markenzeichen): ein Maßstab für alle Fische, reine Logik, getestet.
enum TapeMath {
    /// Bandlänge für alle üblichen Fische: 100 cm = volle Breite. So ist ein Hecht immer deutlich länger als ein Barsch.
    static let standard: Double = 100
    /// So lange fährt das Band aus.
    static let duration: Double = 0.9

    /// Ende des Bands: 100 cm, nur bei größeren Fischen in 50er-Schritten mehr.
    static func scaleMax(length: Double, range: ClosedRange<Double>? = nil, minSize: Double = 0) -> Double {
        let top = max(length, range?.upperBound ?? 0, minSize)
        guard top > standard else { return standard }
        return (top * 1.05 / 50).rounded(.up) * 50
    }

    /// Lage eines Werts auf dem Band (0 bis 1).
    static func position(_ cm: Double, max top: Double) -> Double {
        guard top > 0 else { return 0 }
        return Swift.min(Swift.max(cm / top, 0), 1)
    }

    /// Wann das ausfahrende Band die Schonmaß-Kerbe überschreitet (Sekunden), `nil` = gar nicht.
    static func crossing(length: Double, minSize: Double, duration: Double = TapeMath.duration) -> Double? {
        guard minSize > 0, length >= minSize else { return nil }
        return duration * minSize / length
    }

    /// Geht die Länge beim Nachmessen über die Kerbe (in eine der beiden Richtungen)?
    static func crosses(from old: Double, to new: Double, minSize: Double) -> Bool {
        minSize > 0 && (old >= minSize) != (new >= minSize)
    }
}

/// Fisch von der Seite, Maul links bei 0, Schwanzspitze rechts am Ende (so wird auch gemessen).
struct FishShape: Shape {
    func path(in rect: CGRect) -> Path {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        var path = Path()
        path.move(to: point(0, 0.52))
        path.addCurve(to: point(0.84, 0.42), control1: point(0.16, 0.0), control2: point(0.55, -0.04))
        path.addCurve(to: point(1, 0.08), control1: point(0.90, 0.36), control2: point(0.95, 0.16))
        path.addQuadCurve(to: point(1, 0.94), control: point(0.93, 0.5))
        path.addCurve(to: point(0.84, 0.60), control1: point(0.95, 0.86), control2: point(0.90, 0.66))
        path.addCurve(to: point(0, 0.52), control1: point(0.55, 1.04), control2: point(0.16, 1.0))
        path.closeSubpath()
        return path
    }
}

extension FishSpecies {
    /// Körperhöhe im Verhältnis zur Länge (nur für die Zeichnung auf dem Maßband).
    var bodyDepth: CGFloat {
        switch self {
        case .eel: return 0.10
        case .pike, .burbot, .sturgeon, .minnow, .gudgeon: return 0.19
        case .carp, .crucian_carp, .prussian_carp, .bream, .white_bream, .bitterling: return 0.36
        case .perch, .tench, .rudd, .roach, .ruffe: return 0.29
        default: return 0.24
        }
    }
}

/// Maßband über die volle Bildschirmbreite: Teilstriche, Zahlen, Petrol-Streifen bis zur Länge und das Schonmaß als rote Kerbe.
/// Eine geschätzte Spanne ist ab dem unteren Wert heller.
struct MeasureTape: View, Animatable {
    let length: Double?
    let range: ClosedRange<Double>?
    /// 0 = kein Schonmaß bekannt.
    let minSize: Double
    /// Wie weit das Band ausgefahren ist (0 bis 1).
    var progress: Double = 1

    static let height: CGFloat = 72

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let top = TapeMath.scaleMax(length: length ?? 0, range: range, minSize: minSize)
        let value = length ?? 0
        let shown = value * progress
        let low = range?.lowerBound ?? value
        let high = Swift.max(range?.upperBound ?? value, value)
        let minLabel = T("board.min", CatchInsights.cm(minSize))
        return Canvas { context, size in
            let width = size.width
            let x: (Double) -> CGFloat = { CGFloat(TapeMath.position($0, max: top)) * width }
            context.fill(Path(CGRect(x: 0, y: 0, width: width, height: 1)), with: .color(FangStyle.ink))
            context.fill(Path(CGRect(x: 0, y: size.height - 1, width: width, height: 1)), with: .color(FangStyle.barLine))
            // Streifen bis zur Länge
            if value > 0 {
                let solid = x(Swift.min(low, shown))
                context.fill(Path(CGRect(x: 0, y: 1, width: solid, height: 7)), with: .color(FangStyle.petrol))
                let end = x(Swift.min(high, high * progress))
                if end > solid {
                    context.fill(Path(CGRect(x: solid, y: 1, width: end - solid, height: 7)), with: .color(FangStyle.petrol.opacity(0.45)))
                }
            }
            // Teilstriche und Zahlen
            let step = MeasureBoard.tickStep(span: top, width: width)
            var cm = 0.0
            while cm <= top + 0.001 {
                let isTen = abs(cm.truncatingRemainder(dividingBy: 10)) < 0.001
                let isFive = abs(cm.truncatingRemainder(dividingBy: 5)) < 0.001
                let tick: CGFloat = isTen ? 18 : (isFive ? 12 : 7)
                context.fill(Path(CGRect(x: Swift.min(x(cm), width - 1), y: 8, width: 1, height: tick)), with: .color(FangStyle.ink))
                let labelled = isTen && (top <= 100 || abs(cm.truncatingRemainder(dividingBy: 50)) < 0.001)
                if labelled, cm > 0, x(cm) < width - 14 {
                    context.draw(Text(cm.whole).font(.system(size: 12, weight: .medium).monospacedDigit()).foregroundColor(FangStyle.ink),
                                 at: CGPoint(x: x(cm), y: 35))
                }
                cm += step
            }
            // Schonmaß als rote Kerbe mit Wort darunter
            if minSize > 0 {
                let mx = x(minSize)
                var notch = Path()
                notch.move(to: CGPoint(x: mx - 7, y: 0))
                notch.addLine(to: CGPoint(x: mx + 7, y: 0))
                notch.addLine(to: CGPoint(x: mx, y: 12))
                notch.closeSubpath()
                context.fill(notch, with: .color(FangStyle.notch))
                context.fill(Path(CGRect(x: mx - 1, y: 0, width: 2, height: 27)), with: .color(FangStyle.notch))
                context.fill(Path(CGRect(x: mx - 1, y: 43, width: 2, height: 7)), with: .color(FangStyle.notch))
                let label = context.resolve(Text(minLabel).font(.system(size: 13, weight: .semibold)).foregroundColor(FangStyle.notch))
                let half = label.measure(in: size).width / 2
                context.draw(label, at: CGPoint(x: Swift.min(Swift.max(mx, half + 12), width - half - 12), y: 58))
            }
        }
        .frame(height: Self.height)
        .frame(maxWidth: .infinity)
        .background(FangStyle.paper)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        var parts = [length.map { T("board.a11y.length", CatchInsights.cm($0)) } ?? T("length.unknown")]
        if minSize > 0 { parts.append(T("board.a11y.min", CatchInsights.cm(minSize))) }
        return parts.joined(separator: ", ")
    }
}

/// Kopf der Fangkarte (Markenzeichen): Foto über die volle Breite, darunter das Maßband mit dem Fisch in seiner Länge. Der Umriss
/// liegt in einem eigenen Streifen auf dem Band und verdeckt nie das Foto.
/// Beim Öffnen fährt das Band von 0 bis zur Länge aus; beim Überschreiten der Schonmaß-Kerbe tippt das iPhone kurz.
struct CatchTapeHeader: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage?
    let verdict: Verdict
    let species: FishSpecies
    let length: Double?
    let range: ClosedRange<Double>?
    let minSize: Double

    /// Höhe des Streifens zwischen Foto und Band.
    static let stripHeight: CGFloat = 60

    @State private var progress = 0.0

    var body: some View {
        VStack(spacing: 0) {
            FangStyle.photoBackdrop
                .frame(height: image == nil ? 150 : 270)
                .overlay {
                    if let image {
                        Image(uiImage: image).resizable().scaledToFill()
                    }
                }
                .clipped()
                .overlay(alignment: .bottomLeading) {
                    if image == nil { fish(limit: 140) }
                }
                .overlay(alignment: .topTrailing) {
                    VerdictStamp(verdict: verdict)
                        .padding(12)
                }
                .accessibilityElement(children: .contain)
            if image != nil, let length, length > 0 {
                FangStyle.paper
                    .frame(height: Self.stripHeight)
                    .overlay(alignment: .bottomLeading) { fish(limit: Self.stripHeight - 10) }
            }
            MeasureTape(length: length, range: range, minSize: minSize, progress: progress)
        }
        .task {
            guard progress == 0 else { return }
            guard !reduceMotion, let length else {
                progress = 1
                return
            }
            withAnimation(.linear(duration: TapeMath.duration)) { progress = 1 }
            guard let wait = TapeMath.crossing(length: length, minSize: minSize) else { return }
            try? await Task.sleep(for: .seconds(wait))
            if !Task.isCancelled { Haptics.tap() }
        }
        .onChange(of: length) { old, new in
            if TapeMath.crosses(from: old ?? 0, to: new ?? 0, minSize: minSize) { Haptics.tap() }
        }
    }

    @ViewBuilder private func fish(limit: CGFloat) -> some View {
        if let length, length > 0 {
            let top = TapeMath.scaleMax(length: length, range: range, minSize: minSize)
            GeometryReader { geo in
                let width = geo.size.width * CGFloat(TapeMath.position(length, max: top))
                let height = Swift.min(Swift.max(width * species.bodyDepth, 10), limit)
                FishShape()
                    .fill(FangStyle.petrol)
                    .overlay(alignment: .topLeading) {
                        Circle().fill(FangStyle.paper)
                            .frame(width: Swift.max(height * 0.09, 3), height: Swift.max(height * 0.09, 3))
                            .offset(x: width * 0.09, y: height * 0.36)
                    }
                    .frame(width: width, height: height)
                    .mask(alignment: .leading) { Rectangle().frame(width: width * CGFloat(progress)) }
                    .offset(y: geo.size.height - height)
            }
            .accessibilityHidden(true)
        }
    }
}

/// Länge eintragen: Zahl tippen oder mit Plus und Minus um halbe Zentimeter ändern.
struct LengthEntry: View {
    @Binding var value: Double
    @State private var text = ""
    @FocusState private var focused: Bool

    /// „63,5“ oder „63.5“; leer, null und Unsinn sind `nil`.
    static func parse(_ text: String) -> Double? {
        let clean = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard let number = Double(clean), number.isFinite, number > 0 else { return nil }
        return min(number, 250)
    }

    static func format(_ value: Double) -> String {
        guard value > 0 else { return "" }
        return value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never).locale(FangLanguage.locale))
    }

    var body: some View {
        HStack(spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                TextField("0", text: $text)
                    .keyboardType(.decimalPad)
                    .focused($focused)
                    .font(FangStyle.display(28, relativeTo: .title2))
                    .monospacedDigit()
                    .frame(width: 100)
                    .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.sub).frame(height: 1) }
                    .accessibilityLabel(T("result.length.measured"))
                Text(T("table.cm")).font(FangStyle.text(.body))
            }
            .foregroundStyle(FangStyle.ink)
            Spacer(minLength: 0)
            // Plus und Minus erst, wenn eine Zahl dasteht: Aus dem leeren Feld wird nie durch Tippen auf Plus ein Messwert.
            if value > 0 {
                Stepper(T("result.length.measured"),
                        onIncrement: { value = min((value * 2).rounded() / 2 + 0.5, 250) },
                        onDecrement: { value = max((value * 2).rounded() / 2 - 0.5, 0.5) })
                .labelsHidden()
            }
        }
        .onAppear { text = Self.format(value) }
        .onChange(of: text) { _, new in
            guard focused else { return }
            let parsed = Self.parse(new) ?? 0
            if parsed != value { value = parsed }
        }
        .onChange(of: value) { _, new in
            if (Self.parse(text) ?? 0) != new { text = Self.format(new) }
        }
        .onChange(of: focused) { _, now in
            if !now { text = Self.format(value) }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if focused {
                    Spacer()
                    Button(T("water.at.done")) { focused = false }
                }
            }
        }
    }
}
