import SwiftUI
import UIKit
import PhotoCore

// Das Bild von Kilovia: der Kilometerstand als Zählwerk, und eine Fahrt als Strecke zwischen zwei Ständen.
// Wo eine Fahrt endet, beginnt die nächste. Passt das nicht, bleibt sichtbar ein leeres Stück.

/// Zählwerk wie im Armaturenbrett: schwarze Walzen, die letzte gelb und leicht angedreht. Neue Stände rollen weiter.
struct OdoCounter: View {
    enum Size {
        case large, medium

        var cell: CGSize { self == .large ? CGSize(width: 46, height: 70) : CGSize(width: 35, height: 54) }
        var digit: CGFloat { self == .large ? 62 : 47 }
    }

    let value: Double?
    var size: Size = .large
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ViewThatFits(in: .horizontal) {
            if size == .large { row(.large) }
            row(.medium)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(value.map { T("a11y.km", $0.odo) } ?? T("a11y.noOdo"))
    }

    private func row(_ size: Size) -> some View {
        let digits: [Character?] = Self.digits(value)
        let lead: Int = Self.leadingZeros(digits)
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        return HStack(spacing: 3) {
            ForEach(Array(digits.enumerated()), id: \.offset) { index, digit in
                OdoDrum(digit: digit.flatMap { $0.wholeNumberValue }, isLast: index == digits.count - 1,
                        faint: index < lead, size: size)
            }
        }
        .padding(5)
        .background(W.drum, in: shape)
        .overlay(shape.strokeBorder(W.drumLine, lineWidth: 1))
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.9), value: value)
        .fixedSize()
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

/// Eine Walze: alle Ziffern untereinander, sichtbar ist die gewählte. Beim Wechsel dreht sie sich wirklich.
private struct OdoDrum: View {
    let digit: Int?
    let isLast: Bool
    let faint: Bool
    let size: OdoCounter.Size

    var body: some View {
        let cell: CGSize = size.cell
        // Letzte Walze ein Stück weitergedreht, die nächste Ziffer schaut hervor.
        let turn: CGFloat = isLast ? cell.height * 0.13 : 0
        let shift: CGFloat = -CGFloat(digit ?? 0) * cell.height - turn
        VStack(spacing: 0) {
            ForEach(0..<11, id: \.self) { index in
                Text(verbatim: digit == nil ? " " : String(index % 10))
                    .font(.custom("SofiaSansExtraCondensed-ExtraBold", fixedSize: size.digit))
                    .foregroundStyle(ink)
                    .frame(width: cell.width, height: cell.height)
            }
        }
        .offset(y: shift)
        .frame(width: cell.width, height: cell.height, alignment: .top)
        .background { drum }
        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
    }

    private var ink: Color {
        if isLast { return Color(hex: 0x1B1B1B) }
        return faint ? Color(hex: 0x8B8B8B) : Color.white
    }

    /// Wölbung: oben und unten dunkler.
    private var drum: some View {
        let edge: Color = isLast ? Color(hex: 0xA87C06) : Color(hex: 0x0C0C0C)
        let face: Color = isLast ? Color(hex: 0xFFC72C) : Color(hex: 0x3A3A3A)
        return LinearGradient(stops: [.init(color: edge, location: 0), .init(color: face, location: 0.38),
                                      .init(color: face, location: 0.62), .init(color: edge, location: 1)],
                              startPoint: .top, endPoint: .bottom)
    }
}

/// Ein Tachostand als kleines schwarzes Fenster, letzte Ziffer gelb. Ohne Stand ein leeres, gelb umrandetes Fenster.
struct StandWindow: View {
    let value: Double?
    var big = false
    @ScaledMetric(relativeTo: .subheadline) private var smallSize: CGFloat = 18
    @ScaledMetric(relativeTo: .title2) private var bigSize: CGFloat = 28

    var body: some View {
        let size: CGFloat = big ? min(bigSize, 44) : min(smallSize, 34)
        let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)
        label
            .font(.custom("SofiaSansExtraCondensed-Bold", fixedSize: size).monospacedDigit())
            .tracking(0.6)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, size * 0.34)
            .padding(.vertical, size * 0.13)
            .background(value == nil ? W.ac2Tint : W.drum, in: shape)
            .overlay(shape.strokeBorder(value == nil ? W.ac2 : W.drumLine, lineWidth: value == nil ? 1.5 : 1))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(value.map { T("a11y.km", $0.odo) } ?? T("a11y.noOdo"))
    }

    private var label: Text {
        guard let value else { return Text(verbatim: "?").foregroundColor(W.fg) }
        let text = value.odo
        return Text(verbatim: String(text.dropLast())).foregroundColor(.white)
            + Text(verbatim: String(text.suffix(1))).foregroundColor(Color(hex: 0xFFC72C))
    }
}

/// Strecke einer Fahrt: durchgezogen in der Farbe des Zwecks, gelb gestrichelt, solange der Zweck fehlt.
struct PurposeLine: View {
    let purpose: Purpose?
    let thickness: CGFloat
    var vertical = false
    var deleted = false

    var body: some View {
        Group {
            if deleted {
                Rectangle().fill(W.line)
            } else if let purpose {
                Rectangle().fill(purpose.fill)
            } else {
                AxisLine(vertical: vertical)
                    .stroke(W.ac2, style: StrokeStyle(lineWidth: thickness, dash: [9, 5]))
            }
        }
        .frame(width: vertical ? thickness : nil, height: vertical ? nil : thickness)
        .accessibilityHidden(true)
    }
}

private struct AxisLine: Shape {
    let vertical: Bool

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: vertical ? CGPoint(x: rect.midX, y: rect.minY) : CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: vertical ? CGPoint(x: rect.midX, y: rect.maxY) : CGPoint(x: rect.maxX, y: rect.midY))
        return p
    }
}

/// Das Fahrtbild: Stand am Anfang, Strecke, Stand am Ende.
struct TripPicture: View {
    let start: Double?
    let end: Double?
    let purpose: Purpose?
    var big = false

    init(_ trip: Trip, as purpose: Purpose? = nil, big: Bool = false) {
        self.init(start: trip.odoStart, end: trip.odoEnd, purpose: purpose ?? trip.purpose, big: big)
    }

    init(start: Double?, end: Double?, purpose: Purpose?, big: Bool = false) {
        self.start = start
        self.end = end
        self.purpose = purpose
        self.big = big
    }

    var body: some View {
        HStack(spacing: 0) {
            StandWindow(value: start, big: big)
            PurposeLine(purpose: purpose, thickness: big ? 12 : 8)
                .frame(minWidth: 16, maxWidth: .infinity)
            StandWindow(value: end, big: big)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("classify.odo", (start?.odo ?? "–") + " → " + (end?.odo ?? "–")))
        .accessibilityValue(purpose.map { T($0.titleKey) } ?? T("report.open"))
    }
}

// MARK: - Monatsband und Kette

/// Ein Stück im Monatsband.
enum BandPart: Equatable, Sendable {
    case trip(km: Double, purpose: Purpose?)
    case gap(km: Double)

    var km: Double {
        switch self {
        case .trip(let km, _), .gap(let km): return km
        }
    }
}

/// Eine Zeile in „Fahrten“, von oben (neu) nach unten (alt).
enum ChainItem: Equatable, Sendable {
    case stand(Double)
    case trip(Trip)
    case gap(OdometerGap)
}

extension Rules {
    /// Fahrten und Lücken in der Reihenfolge, in der gefahren wurde. Eine sehr lange Lücke wird im Bild gekürzt
    /// (höchstens zwei Drittel der gefahrenen Kilometer), damit die Fahrten erkennbar bleiben.
    static func band(_ trips: [Trip], gaps: [OdometerGap]) -> [BandPart] {
        let driven = trips.filter { !$0.deleted && $0.distance > 0 }.sorted { $0.startTime < $1.startTime }
        let limit: Double = driven.reduce(0) { $0 + $1.distance } * 2 / 3
        var result: [BandPart] = []
        for trip in driven {
            if let gap = gaps.first(where: { $0.beforeTripID == trip.id }) { result.append(.gap(km: min(gap.km, limit))) }
            result.append(.trip(km: trip.distance, purpose: trip.purpose))
        }
        return result
    }

    /// Kette der Stände: Zwischen zwei anschließenden Fahrten steht ihr gemeinsamer Stand nur einmal, eine Lücke steht
    /// zwischen zwei verschiedenen Ständen. `trips` neueste zuerst.
    static func chainItems(_ trips: [Trip], gaps: [OdometerGap]) -> [ChainItem] {
        var result: [ChainItem] = []
        var shown: Double?
        for trip in trips {
            if trip.deleted {
                result.append(.trip(trip))
                continue
            }
            if let end = trip.odoEnd, shown != end { result.append(.stand(end)) }
            result.append(.trip(trip))
            shown = nil
            guard let start = trip.odoStart else { continue }
            result.append(.stand(start))
            shown = start
            if let gap = gaps.first(where: { $0.beforeTripID == trip.id }) {
                result.append(.gap(gap))
                result.append(.stand(gap.fromKm))
                shown = gap.fromKm
            }
        }
        return result
    }
}

/// Alle Kilometer eines Zeitraums als ein Band: blau und grau im Buch, gelb offen, leer = fehlende Kilometer.
struct KilometerBand: View {
    let parts: [BandPart]

    var body: some View {
        let sum: Double = max(parts.reduce(0) { $0 + $1.km }, 0.1)
        let gap: CGFloat = parts.count > 40 ? 0.5 : 2
        GeometryReader { geo in
            let room: CGFloat = max(geo.size.width - gap * CGFloat(max(parts.count - 1, 0)), 1)
            HStack(spacing: gap) {
                ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                    piece(part).frame(width: max(room * CGFloat(part.km / sum), 1))
                }
            }
        }
        .frame(height: 14)
        .background { if parts.isEmpty { Rectangle().strokeBorder(W.stroke, lineWidth: 1.5) } }
        .clipped()
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func piece(_ part: BandPart) -> some View {
        switch part {
        case .trip(_, let purpose): Rectangle().fill(purpose?.fill ?? W.ac2)
        case .gap: Rectangle().strokeBorder(W.stroke, lineWidth: 1.5)
        }
    }
}

// MARK: - Eingabe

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
}
