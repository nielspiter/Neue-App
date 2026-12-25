import SwiftUI
import UIKit
import PhotoCore

// Zeichnungen des Bands: waagerecht für eine Fahrt, senkrecht in „Fahrten“, in Zeilen im Bericht.

extension RoadKind {
    var fill: Color {
        switch self {
        case .booked(.business): return W.ac
        case .booked(.commute): return W.commuteFill
        case .booked(.privat): return W.privateFill
        case .open: return W.ac2
        case .hole: return W.bg
        case .ahead: return W.ahead
        case .running: return W.acTint
        }
    }

    var ink: Color {
        switch self {
        case .booked(.business): return W.onAc
        case .booked: return W.onLight
        case .open: return W.onAc2
        case .hole, .ahead: return W.fg
        case .running: return W.acText
        }
    }

    /// Bedeutung als Wort, für VoiceOver.
    var spoken: String {
        switch self {
        case .booked(let purpose): return T(purpose.titleKey)
        case .open: return T("road.open")
        case .hole: return T("road.hole")
        case .ahead: return T("road.ahead")
        case .running: return T("road.running")
        }
    }
}

/// Ein Stück des Bands: gefüllt; wo Kilometer fehlen, leer mit Rand; die laufende Fahrt blau umrandet.
struct RoadBlock: View {
    let kind: RoadKind
    var corner: CGFloat = W.corner

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)
        shape.fill(kind.fill)
            .overlay {
                if kind == .hole { shape.strokeBorder(W.hole, lineWidth: 2) }
                if kind == .running { shape.strokeBorder(W.ac, lineWidth: 2) }
            }
            .accessibilityHidden(true)
    }
}

/// Kleines Zeichen neben Wörtern: ein Stück, oder die drei Farben für „im Buch“.
struct RoadMark: View {
    /// `nil` = alles, was im Buch steht.
    let kind: RoadKind?
    var width: CGFloat = 22
    var height: CGFloat = 12

    var body: some View {
        Group {
            if let kind {
                RoadBlock(kind: kind, corner: 4)
            } else {
                HStack(spacing: 2) {
                    ForEach(Purpose.allCases) { RoadBlock(kind: .booked($0), corner: 3) }
                }
            }
        }
        .frame(width: kind == nil ? width + 6 : width, height: height)
        .accessibilityHidden(true)
    }
}

/// Ein Stück der Straße, groß: links ein Rest der Fahrt davor, in der Mitte die Fahrt selbst, rechts, was danach kommt.
/// Es läuft links und rechts über den Bildrand hinaus. Darunter die Tachostände.
struct RoadStrip: View {
    let before: RoadKind?
    let main: RoadKind
    let after: RoadKind
    /// Beschriftung im Stück („24 km“, „21 Min.“).
    let label: String
    /// Kilometer für die Länge des Stücks; `nil` = mittlere Länge.
    var km: Double?
    var start: Double?
    var end: Double?
    /// Stände darunter zeigen.
    var showsStands = true
    /// Farbe, mit der sich das Stück beim Eintragen von links füllt …
    var target: Purpose?
    /// … sobald das hier wahr wird (mit `withAnimation`).
    var filled = false
    /// Kilometer der Fahrt davor, wenn sie gerade eingetragen wurde: Ihr Stück bleibt dann breit und in ihrer Farbe sichtbar.
    var bookedLabel: String?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Kurze Fahrten kurz, lange lang; zwischen 150 und 290 breit, damit Zahl und Nachbarn immer Platz haben.
    static func width(km: Double?) -> CGFloat {
        guard let km, km > 0 else { return 190 }
        return min(max(150 + CGFloat(km) * 4, 150), 290)
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let full: CGFloat = large ? max(Self.width(km: km), 240) : Self.width(km: km)
        // Neben dem breiten Nachbarn bleibt rechts noch ein Stück der nächsten Fahrt zu sehen.
        let width: CGFloat = bookedLabel == nil ? full : min(full, 220)
        let left: CGFloat = bookedLabel == nil ? W.margin - 3 : 98
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 3) {
                Group {
                    if let before { RoadBlock(kind: before).padding(.leading, -14) } else { Color.clear }
                }
                .overlay(alignment: .leading) { bookedWords }
                .frame(width: left)
                piece.frame(width: width)
                RoadBlock(kind: after).padding(.trailing, -14)
            }
            .frame(height: large ? 96 : 104)
            .clipped()
            if showsStands { stands(width, left: left) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(spoken)
    }

    @ViewBuilder
    private var bookedWords: some View {
        if let bookedLabel, let before {
            Text(bookedLabel)
                .font(.custom("SofiaSans-Regular", fixedSize: 22))
                .foregroundStyle(before.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.leading, W.margin)
                .padding(.trailing, 6)
        }
    }

    private var piece: some View {
        let shape = RoundedRectangle(cornerRadius: W.corner, style: .continuous)
        let next: RoadKind = target.map { RoadKind.booked($0) } ?? main
        let ink: Color = filled ? next.ink : main.ink
        return RoadBlock(kind: main)
            .overlay {
                Rectangle()
                    .fill(next.fill)
                    .scaleEffect(x: filled || reduceMotion ? 1 : 0, y: 1, anchor: .leading)
                    .opacity(filled || !reduceMotion ? 1 : 0)
                    .clipShape(shape)
            }
            .overlay(alignment: .leading) {
                Text(label)
                    .font(.custom("SofiaSans-Regular", fixedSize: large ? 60 : 56))
                    .foregroundStyle(ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .padding(.horizontal, 18)
            }
    }

    @ViewBuilder
    private func stands(_ width: CGFloat, left: CGFloat) -> some View {
        if large {
            if let start {
                Text(end.map { T("range", start.odo, $0.odo) } ?? start.odo).wegNote().wegMargin()
            }
        } else {
            HStack(spacing: 8) {
                Text(start?.odo ?? "–")
                Spacer(minLength: 0)
                if main != .ahead { Text(end?.odo ?? "–") }
            }
            .weg(.small)
            .foregroundStyle(W.mute)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: width)
            .padding(.leading, left + 3)
        }
    }

    private var spoken: String {
        let stands: String = start == nil && end == nil ? "" : T("range", start?.odo ?? "–", end?.odo ?? "–")
        return [main.spoken, stands].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

extension RoadStrip {
    /// Das Band für eine Fahrt, mit ihren wirklichen Nachbarn. `kind`: nur für die laufende Fahrt; `booked`: gerade
    /// eingetragene Fahrt direkt davor.
    init(_ trip: Trip, in trips: [Trip], kind: RoadKind? = nil, target: Purpose? = nil, filled: Bool = false, booked: Trip? = nil) {
        let around = Rules.roadAround(trip, in: trips)
        self.init(before: around.before, main: kind ?? RoadKind(trip), after: around.after, label: TripText.km(trip),
                  km: trip.distance > 0 ? trip.distance : nil, start: trip.odoStart, end: trip.odoEnd, target: target, filled: filled,
                  bookedLabel: booked.map { TripText.km($0) })
    }
}

/// Die letzten Fahrten als Band („Alles im Buch“), oder ein Stand mit freier Straße danach. Läuft über beide Ränder hinaus.
struct RoadTail: View {
    let parts: [RoadPart]

    var body: some View {
        GeometryReader { geo in
            let sum: Double = max(parts.reduce(0) { $0 + $1.km }, 0.1)
            let room: CGFloat = geo.size.width + 28 - 3 * CGFloat(max(parts.count - 1, 0))
            HStack(spacing: 3) {
                ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                    RoadBlock(kind: part.kind).frame(width: max(room * CGFloat(part.km / sum), 6))
                }
            }
            .offset(x: -14)
        }
        .frame(height: 104)
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Die Wochen (oder Monate) eines Berichts untereinander, alle im selben Maßstab: die längste Zeile füllt die Breite.
struct RoadRows: View {
    let rows: [RoadRow]
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .footnote) private var labelWidth: CGFloat = 74

    /// Eigener init, weil das Maß privat ist.
    init(rows: [RoadRow]) { self.rows = rows }

    var body: some View {
        let longest: Double = max(rows.map(\.km).max() ?? 0, 0.1)
        let large: Bool = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 7) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                let isLast: Bool = index == rows.count - 1
                let label = Text(title(row, isLast: isLast)).weg(.small).foregroundStyle(W.mute)
                if large {
                    label
                    line(row, longest: longest)
                } else {
                    HStack(spacing: 0) {
                        label.lineLimit(1).minimumScaleFactor(0.7)
                            .frame(width: labelWidth, alignment: .leading)
                        line(row, longest: longest)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(rows.map { title($0, isLast: false) + ": " + T("report.km", $0.km.kmShort) }.joined(separator: "; "))
    }

    private func line(_ row: RoadRow, longest: Double) -> some View {
        let dense: Bool = row.parts.count > 14
        let gap: CGFloat = dense ? 1 : 3
        return GeometryReader { geo in
            let full: CGFloat = geo.size.width * CGFloat(row.km / longest)
            let room: CGFloat = max(full - gap * CGFloat(row.parts.count - 1), 1)
            HStack(spacing: gap) {
                ForEach(Array(row.parts.enumerated()), id: \.offset) { _, part in
                    RoadBlock(kind: part.kind, corner: dense ? 3 : W.corner)
                        .frame(width: max(room * CGFloat(part.km / row.km), 2))
                }
            }
        }
        .frame(height: 28)
    }

    /// „14. bis 20.“, für die laufende Woche „ab 21.“, in der Jahresansicht der Monat.
    private func title(_ row: RoadRow, isLast: Bool) -> String {
        if row.isMonth { return row.first.monthShort }
        let cal = Calendar.current
        let a: Int = cal.component(.day, from: row.first)
        let b: Int = cal.component(.day, from: row.last)
        if isLast && row.last >= WegClock.now { return T("week.from", a) }
        return a == b ? T("week.day", a) : T("week.range", a, b)
    }
}

// MARK: - Tachostand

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

    /// Fertiger Wert mit Tausenderpunkt wie überall sonst, beim Tippen nur die Ziffern.
    static func shown(_ value: Double?, grouped: Bool) -> String {
        let plain: String = text(value)
        guard grouped, let whole = Double(plain) else { return plain }
        return whole.odo
    }

    /// Felder für den Tachostand: sechs, solange getippt wird oder nichts da ist (Platz für 100.000 km und mehr), sonst
    /// genau so viele wie Ziffern, höchstens sieben.
    static func cells(_ value: Double?, typing: Bool) -> [Character?] {
        let digits: [Character?] = text(value).map { $0 }
        let wanted: Int = typing || digits.isEmpty ? max(6, digits.count) : digits.count
        return digits + Array(repeating: nil, count: wanted - digits.count)
    }
}

/// Eingabefeld für ganze Kilometer. Übernimmt jede Ziffer sofort.
struct DigitField: View {
    @Binding var value: Double?
    var prompt: Text
    /// Mit Tausenderpunkt zeigen (solange niemand tippt).
    var grouped: Bool
    @State private var text = ""

    init(value: Binding<Double?>, prompt: Text = Text(verbatim: "0"), grouped: Bool = false) {
        self._value = value
        self.prompt = prompt
        self.grouped = grouped
    }

    var body: some View {
        TextField("", text: $text, prompt: prompt)
            .keyboardType(.numberPad)
            .onChange(of: text) { _, new in
                let clean = OdoText.clean(new)
                if !grouped && clean != new { text = clean }
                // Ein Stand mit Nachkommastelle (aus der Route) bleibt genau, solange niemand etwas anderes eintippt.
                if OdoText.value(clean) != value?.rounded() { value = OdoText.value(clean) }
            }
            .onChange(of: value, initial: true) { _, new in
                if OdoText.value(text) != new?.rounded() { text = OdoText.shown(new, grouped: grouped) }
            }
            .onChange(of: grouped) { _, now in text = OdoText.shown(value, grouped: now) }
    }
}

/// Der Tachostand groß, je Ziffer ein Feld. Antippen öffnet den Ziffernblock; das eigentliche Eingabefeld liegt unsichtbar darüber.
struct DigitCells: View {
    @Binding var value: Double?
    let caption: String
    var height: CGFloat = 80
    @FocusState private var typing: Bool

    init(value: Binding<Double?>, caption: String, height: CGFloat = 80) {
        self._value = value
        self.caption = caption
        self.height = height
    }

    var body: some View {
        let cells: [Character?] = OdoText.cells(value, typing: typing)
        let next: Int? = typing ? cells.firstIndex { $0 == nil } : nil
        ZStack {
            HStack(spacing: 6) {
                ForEach(Array(cells.enumerated()), id: \.offset) { index, digit in
                    DigitCell(digit: digit, height: height, active: index == next)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { typing = true }
            .accessibilityHidden(true)
            DigitField(value: $value, prompt: Text(verbatim: ""))
                .focused($typing)
                .foregroundStyle(Color.clear)
                .tint(Color.clear)
                .frame(height: 44)
                .accessibilityLabel(caption)
        }
        .frame(height: height)
    }
}

/// Der Tachostand nur zum Lesen, in denselben Feldern.
struct DigitRow: View {
    let value: Double?
    var height: CGFloat = 64

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(OdoText.cells(value, typing: false).enumerated()), id: \.offset) { _, digit in
                DigitCell(digit: digit, height: height)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(value.map { T("report.km", $0.odo) } ?? "–")
    }
}

/// Eine Stelle des Tachostands.
private struct DigitCell: View {
    let digit: Character?
    let height: CGFloat
    var active = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return Text(verbatim: digit.map { String($0) } ?? " ")
            .font(.custom("SofiaSans-Regular", fixedSize: height * 0.68))
            .foregroundStyle(W.fg)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(W.soft, in: shape)
            .overlay { if active { shape.strokeBorder(W.ac, lineWidth: 2) } }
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
