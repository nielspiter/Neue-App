import SwiftUI
import UIKit

/// Markenzeichen „Der Tacho“: der Kilometerstand als mechanisches Zählwerk. Mindestens sechs weiße Ziffernfelder mit
/// feinem Rand, die letzte Stelle in Blau. Ändert sich der Stand, rollen die Ziffern weiter.
/// Eingang (groß) und Fahrten (klein am Rand).
struct OdoCounter: View {
    enum Size {
        /// 40 × 56 pt je Feld (Eingang, Fragebogen).
        case large
        /// 32 × 46 pt, wenn der Platz nicht reicht.
        case medium
        /// 13 × 20 pt (Rand der Fahrtenliste).
        case small

        var cell: CGSize {
            switch self {
            case .large: return CGSize(width: 40, height: 56)
            case .medium: return CGSize(width: 32, height: 46)
            case .small: return CGSize(width: 13, height: 20)
            }
        }

        var digit: CGFloat {
            switch self {
            case .large: return 36
            case .medium: return 28
            case .small: return 13
            }
        }

        var radius: CGFloat {
            switch self {
            case .large, .medium: return 8
            case .small: return 3
            }
        }

        var gap: CGFloat { self == .small ? 1.5 : 4 }
    }

    let value: Double?
    var size: Size = .large
    /// Leere gelbe Felder: Hier fehlen Kilometer im Buch.
    var missing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if size == .large {
                ViewThatFits(in: .horizontal) {
                    row(.large)
                    row(.medium)
                }
            } else {
                row(size)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(value.map { T("a11y.km", $0.odo) } ?? T("a11y.noOdo"))
    }

    private func row(_ size: Size) -> some View {
        let digits: [Character?] = Self.digits(value)
        let lead: Int = Self.leadingZeros(digits)
        return HStack(spacing: size.gap) {
            ForEach(Array(digits.enumerated()), id: \.offset) { index, digit in
                cell(digit, last: index == digits.count - 1, faint: index < lead, size: size)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.5), value: value)
        .fixedSize()
    }

    private func cell(_ digit: Character?, last: Bool, faint: Bool, size: Size) -> some View {
        let shape = RoundedRectangle(cornerRadius: size.radius, style: .continuous)
        let color: Color = last ? W.ac : (faint ? W.mute.opacity(0.55) : W.fg)
        return Text(verbatim: digit.map { String($0) } ?? " ")
            .font(.system(size: size.digit, weight: .medium, design: .rounded).monospacedDigit())
            .foregroundStyle(color)
            .contentTransition(.numericText())
            .frame(width: size.cell.width, height: size.cell.height)
            .background(missing ? W.ac2 : W.digitFill, in: shape)
            .overlay(shape.strokeBorder(missing ? W.ac2 : W.digitLine, lineWidth: 1))
    }

    /// Ziffern mit führenden Nullen auf sechs Stellen; ohne Stand sechs leere Felder.
    static func digits(_ value: Double?) -> [Character?] {
        guard let value, value >= 0, value < 10_000_000 else { return Array(repeating: nil, count: 6) }
        let text = String(Int(value.rounded(.down)))
        let zeros = String(repeating: "0", count: max(0, 6 - text.count))
        return (zeros + text).map { $0 }
    }

    /// Zahl der führenden Nullen (zart gezeichnet); die letzte Stelle zählt nie dazu.
    static func leadingZeros(_ digits: [Character?]) -> Int {
        var count = 0
        for digit in digits.dropLast() {
            guard digit == "0" else { break }
            count += 1
        }
        return count
    }
}

/// Text ↔ Zahl für Tachostände. Der Wert gilt mit jedem Tastendruck, nicht erst beim Verlassen des Felds.
enum OdoText {
    /// Nur Ziffern, höchstens sieben; auch arabische und andere Ziffern werden erkannt.
    static func clean(_ text: String) -> String {
        let digits = text.compactMap { $0.wholeNumberValue }.filter { $0 >= 0 && $0 <= 9 }
        return digits.prefix(7).map(String.init).joined()
    }

    static func value(_ text: String) -> Double? { Double(clean(text)) }

    static func text(_ value: Double?) -> String {
        guard let value, value >= 0, value < 10_000_000 else { return "" }
        return String(Int(value.rounded()))
    }
}

/// Eingabefeld für ganze Kilometer. Übernimmt jede Ziffer sofort.
struct DigitField: View {
    @Binding var value: Double?
    var prompt: Text
    @State private var text = ""

    init(value: Binding<Double?>, prompt: Text = Text(verbatim: "0")) {
        self._value = value
        self.prompt = prompt
    }

    var body: some View {
        TextField("", text: $text, prompt: prompt)
            .keyboardType(.numberPad)
            .onChange(of: text) { _, new in
                let clean = OdoText.clean(new)
                if clean != new { text = clean }
                // Ein Stand mit Nachkommastelle (aus der Route) bleibt genau, solange niemand etwas anderes eintippt.
                if OdoText.value(clean) != value?.rounded() { value = OdoText.value(clean) }
            }
            .onChange(of: value, initial: true) { _, new in
                if OdoText.value(text) != new?.rounded() { text = OdoText.text(new) }
            }
    }
}

extension View {
    /// „Fertig“ über der Tastatur: Der Ziffernblock hat keine eigene Taste zum Schließen.
    func wegKeyboardDone() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
    }

    /// Deckt den Streifen unter der Uhr, damit durchlaufender Inhalt dort nicht sichtbar ist.
    func wegStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1)
                .background(W.bg, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
