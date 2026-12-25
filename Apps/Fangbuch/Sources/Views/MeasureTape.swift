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

    /// Band im Kopf eines Fangs: Kleine Fische (Länge und Schonmaß bis 40 cm) liegen auf einem Band bis 50 cm, sonst wären sie
    /// kaum zu erkennen. Alle anderen auf dem gemeinsamen Maßstab.
    static func heroMax(length: Double, range: ClosedRange<Double>? = nil, minSize: Double = 0) -> Double {
        let top = max(length, range?.upperBound ?? 0, minSize)
        if top > 0, top <= 40 { return 50 }
        return scaleMax(length: length, range: range, minSize: minSize)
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

/// Das Maßband als Wasserlinie: heller Streifen über die volle Breite, Zahlen oben, Teilstriche auf der Unterkante, dort ein
/// Petrol-Streifen bis zur Länge und das Schonmaß als rote Kerbe. Eine geschätzte Spanne ist ab dem unteren Wert heller.
/// Die 0 steht am Seitenrand, damit sie immer ganz zu sehen ist.
struct MeasureTape: View, Animatable {
    /// Ende des Bands in cm (`TapeMath.heroMax`).
    let top: Double
    let length: Double?
    let range: ClosedRange<Double>?
    /// 0 = kein Schonmaß bekannt.
    let minSize: Double
    /// Wie weit das Band ausgefahren ist (0 bis 1).
    var progress: Double = 1

    static let height: CGFloat = 48

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let value = length ?? 0
        let low = range?.lowerBound ?? value
        let high = Swift.max(range?.upperBound ?? value, value)
        let end = top
        let moved = progress
        let minimum = minSize
        return Canvas { context, size in
            let inner = size.width - FangStyle.gutter * 2
            let x: (Double) -> CGFloat = { FangStyle.gutter + CGFloat(TapeMath.position($0, max: end)) * inner }
            let bottom = size.height
            context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: 1)), with: .color(FangStyle.barLine))
            // Teilstriche und Zahlen
            let step = MeasureBoard.tickStep(span: end, width: inner)
            let labelStep: Double = end <= 100 ? 10 : 50
            var cm = 0.0
            while cm <= end + 0.001 {
                let isTen = abs(cm.truncatingRemainder(dividingBy: 10)) < 0.001
                let isFive = abs(cm.truncatingRemainder(dividingBy: 5)) < 0.001
                let tick: CGFloat = isTen ? 18 : (isFive ? 12 : 7)
                context.fill(Path(CGRect(x: x(cm) - 0.5, y: bottom - tick, width: 1, height: tick)), with: .color(FangStyle.ink))
                if isTen, abs(cm.truncatingRemainder(dividingBy: labelStep)) < 0.001 {
                    let label = Text(cm.whole).font(.system(size: 13, weight: .semibold).monospacedDigit()).foregroundColor(FangStyle.ink)
                    context.draw(label, at: CGPoint(x: x(cm), y: bottom - 29))
                }
                cm += step
            }
            // Streifen bis zur Länge
            if value > 0 {
                let solid = x(Swift.min(low, value * moved))
                context.fill(Path(CGRect(x: x(0), y: bottom - 5, width: solid - x(0), height: 5)), with: .color(FangStyle.petrol))
                let far = x(high * moved)
                if far > solid {
                    context.fill(Path(CGRect(x: solid, y: bottom - 5, width: far - solid, height: 5)), with: .color(FangStyle.petrol.opacity(0.45)))
                }
            }
            // Schonmaß als rote Kerbe, sie zeigt ins Wasser
            if minimum > 0, minimum <= end {
                let mx = x(minimum)
                var notch = Path()
                notch.move(to: CGPoint(x: mx - 7, y: bottom - 14))
                notch.addLine(to: CGPoint(x: mx + 7, y: bottom - 14))
                notch.addLine(to: CGPoint(x: mx, y: bottom))
                notch.closeSubpath()
                context.fill(notch, with: .color(FangStyle.notch))
            }
        }
        .frame(height: Self.height)
        .frame(maxWidth: .infinity)
        .background(FangStyle.paper)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        // Ohne Länge ist das Band nur Bild (leere Seiten).
        .accessibilityHidden(length == nil && minSize == 0)
    }

    private var accessibilityText: String {
        var parts = [length.map { T("board.a11y.length", CatchInsights.cm($0)) } ?? T("length.unknown")]
        if minSize > 0 { parts.append(T("board.a11y.min", CatchInsights.cm(minSize))) }
        return parts.joined(separator: ", ")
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

    /// Ein halber Zentimeter mehr oder weniger, zwischen 0,5 und 250 cm (reine Logik, getestet).
    static func stepped(_ value: Double, up: Bool) -> Double {
        let rounded = (value * 2).rounded() / 2
        return min(max(rounded + (up ? 0.5 : -0.5), 0.5), 250)
    }

    var body: some View {
        // Groß genug für nasse Hände: Zahl 44 pt, Tasten 64 pt.
        HStack(spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                TextField("0", text: $text)
                    .keyboardType(.decimalPad)
                    .focused($focused)
                    .font(FangStyle.display(44, relativeTo: .largeTitle))
                    .monospacedDigit()
                    .frame(minWidth: 88, maxWidth: 150, minHeight: 64)
                    .accessibilityLabel(T("result.length.measured"))
                Text(T("table.cm")).font(FangStyle.text(.body, bold: true)).lineLimit(1).fixedSize()
            }
            .foregroundStyle(FangStyle.ink)
            .overlay(alignment: .bottom) { Rectangle().fill(focused ? FangStyle.petrol : FangStyle.sub).frame(height: focused ? 2 : 1) }
            Spacer(minLength: 0)
            // Plus und Minus erst, wenn eine Zahl dasteht: Aus dem leeren Feld wird nie durch Tippen auf Plus ein Messwert.
            if value > 0 {
                stepButton("minus", up: false)
                stepButton("plus", up: true)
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

    private func stepButton(_ symbol: String, up: Bool) -> some View {
        Button {
            Haptics.tick()
            value = Self.stepped(value, up: up)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(FangStyle.ink)
                .frame(width: 64, height: 64)
                .background(Circle().fill(FangStyle.shade))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(T(up ? "measure.more" : "measure.less"))
    }
}
