import SwiftUI
import PhotoCore

/// Rechnung für das Lineal: Endwert, Beschriftung und Lage. Reine Logik, getestet.
enum TapeMath {
    /// Gemeinsamer Maßstab für Rekorde und Fangbuch: 100 cm = volle Breite.
    static let standard: Double = 100
    /// So lange fährt der Fisch am Lineal aus.
    static let duration: Double = 0.9
    /// Mögliche Endwerte in cm.
    static let ends: [Double] = [30, 40, 60, 80, 100, 150, 200, 250]

    /// Ende des Lineals: der kleinste Endwert mit mindestens 5 % Luft über Länge, Spanne und Schonmaß. Ohne Werte 40 cm.
    static func top(length: Double, range: ClosedRange<Double>? = nil, minSize: Double = 0) -> Double {
        let value = max(length, range?.upperBound ?? 0, minSize)
        guard value > 0 else { return 40 }
        let needed = value * 1.05
        return ends.first { $0 >= needed } ?? (needed / 50).rounded(.up) * 50
    }

    /// Gemeinsames Lineal für mehrere Fische: 100 cm, nur bei größeren mehr.
    static func shared(longest: Double) -> Double { max(standard, top(length: longest)) }

    /// Lineal, an dem der Fisch höchstens knapp zwei Drittel der Breite füllt: daneben ist Platz für Name und Zahl (Bezahlseite).
    static func roomy(length: Double, high: Double = 0) -> Double {
        let needed = Swift.max(length / 0.62, top(length: length, range: high > 0 ? 0...high : nil))
        return ends.first { $0 >= needed } ?? (needed / 50).rounded(.up) * 50
    }

    /// Abstand der Zahlen: bis 40 cm alle 5, ab 60 alle 10, ab 100 alle 20, ab 200 alle 50.
    static func labelStep(_ top: Double) -> Double {
        if top <= 40 { return 5 }
        if top < 100 { return 10 }
        return top < 200 ? 20 : 50
    }

    /// Abstand der Teilstriche: 1 cm, wenn dafür Platz ist, sonst 5 cm.
    static func tickStep(top: Double, width: CGFloat) -> Double {
        guard top > 0 else { return 1 }
        return Double(width) / top >= 3.4 ? 1 : 5
    }

    /// Lage eines Werts auf dem Lineal (0 bis 1).
    static func position(_ cm: Double, max top: Double) -> Double {
        guard top > 0 else { return 0 }
        return Swift.min(Swift.max(cm / top, 0), 1)
    }

    /// Wert an einer Stelle des Lineals, auf halbe Zentimeter (Ziehen beim Nachmessen).
    static func value(at position: Double, top: Double) -> Double {
        let raw = Swift.min(Swift.max(position, 0), 1) * top
        return Swift.max((raw * 2).rounded() / 2, 0.5)
    }

    /// Geht die Länge beim Nachmessen über das Schonmaß (in eine der beiden Richtungen)?
    static func crosses(from old: Double, to new: Double, minSize: Double) -> Bool {
        minSize > 0 && (old >= minSize) != (new >= minSize)
    }
}

/// Das Lineal: Zahlen oben, Teilstriche auf der Kante, dort ein Petrol-Strich bis zur Länge und das Schonmaß als roter Strich mit
/// Zahl. Eine geschätzte Spanne ist ab dem unteren Wert heller. 0 steht am Seitenrand, die Kante läuft über die volle Breite.
struct MeasureTape: View, Animatable {
    /// Ende des Lineals in cm (`TapeMath.top`).
    let top: Double
    var length: Double? = nil
    var range: ClosedRange<Double>? = nil
    /// 0 = kein Schonmaß bekannt.
    var minSize: Double = 0
    /// Wie weit der Strich ausgefahren ist (0 bis 1).
    var progress: Double = 1

    static let height: CGFloat = 44

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let copy = self
        return Canvas { context, size in copy.draw(&context, size) }
            .frame(height: Self.height)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText)
            // Ohne Länge ist das Lineal nur Bild (leere Seiten, Listen).
            .accessibilityHidden(length == nil && minSize == 0)
    }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize) {
        let inner = size.width - FangStyle.gutter * 2
        func x(_ cm: Double) -> CGFloat { FangStyle.gutter + CGFloat(TapeMath.position(cm, max: top)) * inner }
        let bottom = size.height
        let value = length ?? 0
        let marked = value > 0 || range != nil
        let lift: CGFloat = marked ? 5 : 0
        // Teilstriche
        let step = TapeMath.tickStep(top: top, width: inner)
        var cm = 0.0
        while cm <= top + 0.001 {
            let tick: CGFloat = isMultiple(cm, 10) ? 14 : (isMultiple(cm, 5) ? 10 : 6)
            context.fill(Path(CGRect(x: x(cm) - 0.5, y: bottom - tick - lift, width: 1, height: tick)), with: .color(FangStyle.tick))
            cm += step
        }
        drawNumbers(&context, x: x, y: bottom - 29)
        // Strich bis zur Länge, die Spanne darüber heller
        if marked {
            let low = range?.lowerBound ?? value
            let high = range?.upperBound ?? value
            context.fill(Path(CGRect(x: x(0), y: bottom - 4, width: x(low * progress) - x(0), height: 4)), with: .color(FangStyle.petrol))
            if high > low {
                let rest = CGRect(x: x(low * progress), y: bottom - 4, width: x(high * progress) - x(low * progress), height: 4)
                context.fill(Path(rest), with: .color(FangStyle.petrol.opacity(0.35)))
            }
        }
        context.fill(Path(CGRect(x: 0, y: bottom - 1, width: size.width, height: 1)), with: .color(FangStyle.hairline))
        if minSize > 0, minSize <= top {
            context.fill(Path(CGRect(x: x(minSize) - 1, y: bottom - 20, width: 2, height: 20)), with: .color(FangStyle.bad))
        }
    }

    private func drawNumbers(_ context: inout GraphicsContext, x: (Double) -> CGFloat, y: CGFloat) {
        let step = TapeMath.labelStep(top)
        var cm = 0.0
        while cm <= top + 0.001 {
            let near = minSize > 0 && abs(x(cm) - x(minSize)) < 18
            if !near {
                let label = Text(cm.whole).font(.system(size: 13).monospacedDigit()).foregroundColor(FangStyle.sub)
                // Jede Zahl steht mittig über ihrem Strich, auch die erste und die letzte: Der Seitenrand gibt ihnen Platz.
                context.draw(label, at: CGPoint(x: x(cm), y: y))
            }
            cm += step
        }
        if minSize > 0, minSize <= top {
            let number = CatchTable.cmText(lengthCm: minSize, measured: true)
            let label = Text(number).font(.system(size: 13, weight: .semibold).monospacedDigit()).foregroundColor(FangStyle.bad)
            context.draw(label, at: CGPoint(x: x(minSize), y: y))
        }
    }

    private func isMultiple(_ value: Double, _ step: Double) -> Bool {
        abs(value.truncatingRemainder(dividingBy: step)) < 0.001
    }

    private var accessibilityText: String {
        var parts = [length.map { T("board.a11y.length", CatchInsights.cm($0)) } ?? T("length.unknown")]
        if minSize > 0 { parts.append(T("board.a11y.min", CatchInsights.cm(minSize))) }
        return parts.joined(separator: ", ")
    }
}

/// Lineal mit dem Fisch darunter. Beim Nachmessen läuft das Schonmaß oder die Länge als Strich durch den Fisch.
struct FishAtTape: View {
    let picture: FishPicture
    /// `nil` oder 0 = Länge unbekannt, dann nur das Lineal.
    let length: Double?
    var range: ClosedRange<Double>? = nil
    var minSize: Double = 0
    /// Fester Endwert, sonst der passende.
    var top: Double? = nil
    var progress: Double = 1

    var body: some View {
        let known = length ?? 0
        let end = top ?? TapeMath.top(length: known, range: range, minSize: minSize)
        VStack(spacing: 12) {
            MeasureTape(top: end, length: known > 0 ? known : nil, range: range, minSize: minSize, progress: progress)
            if known > 0 {
                FishOnTape(picture: picture, length: known, top: end, progress: progress)
            }
        }
    }
}

// MARK: - Große Zahl

/// Große leichte Zahl mit Einheit. Optisch 4 pt nach links gerückt, damit sie auf dem Rand steht.
struct BigNumber: View {
    let number: String
    let unit: String
    var size: CGFloat = 76
    var tint: Color = FangStyle.ink

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(number)
                .font(FangStyle.font(size, .light))
                .tracking(-2.6)
                .monospacedDigit()
                .contentTransition(.numericText())
            if !unit.isEmpty {
                Text(unit)
                    .font(FangStyle.font(22))
                    .foregroundStyle(tint == FangStyle.ink ? FangStyle.sub : tint)
            }
        }
        .foregroundStyle(tint)
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .padding(.leading, -4)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Länge einstellen

/// Länge eintragen: Minus, große Zahl, Plus. Die Zahl lässt sich antippen und tippen.
struct LengthEntry: View {
    @Binding var value: Double
    @Environment(\.dynamicTypeSize) private var typeSize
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

    /// Ein halber Zentimeter mehr oder weniger, zwischen 0,5 und 250 cm (reine Logik, getestet).
    static func stepped(_ value: Double, up: Bool) -> Double {
        let rounded = (value * 2).rounded() / 2
        return min(max(rounded + (up ? 0.5 : -0.5), 0.5), 250)
    }

    var body: some View {
        HStack(spacing: 8) {
            stepButton("minus", up: false)
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                TextField("–", text: $text)
                    .keyboardType(.decimalPad)
                    .focused($focused)
                    // „152,5“ ist breiter als „52“: kleiner, damit Minus und Plus am Seitenrand bleiben.
                    .font(FangStyle.font(text.count > 3 ? 60 : (typeSize.isAccessibilitySize ? 76 : 88), .light))
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .fixedSize()
                    .accessibilityLabel(T("measure.title"))
                Text(T("table.cm"))
                    .font(FangStyle.font(typeSize.isAccessibilitySize ? 17 : 22))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize()
            }
            .foregroundStyle(FangStyle.ink)
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            Spacer(minLength: 0)
            stepButton("plus", up: true)
        }
        .frame(minHeight: 88)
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

    /// Plus und Minus wirken erst, wenn eine Zahl dasteht: Aus dem leeren Feld wird nie durch Tippen auf Plus ein Messwert.
    private func stepButton(_ symbol: String, up: Bool) -> some View {
        Button {
            Haptics.tick()
            value = Self.stepped(value, up: up)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(FangStyle.chartreuse)
                .frame(width: 56, height: 56)
                .background(Circle().fill(FangStyle.petrolSoft))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .disabled(value <= 0)
        .opacity(value > 0 ? 1 : 0.4)
        .accessibilityLabel(T(up ? "measure.more" : "measure.less"))
    }
}
