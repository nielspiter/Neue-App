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
/// Es läuft links und rechts über den Bildrand hinaus. Alle Stücke sind gleich breit und stehen auf einer Linie; nur die Höhe
/// zeigt die Kilometer. Eine offene Fahrt ist gelb und trägt ein Fragezeichen. Darunter die Tachostände.
struct RoadStrip: View {
    let before: RoadKind?
    let main: RoadKind
    let after: RoadKind
    /// Beschriftung im Stück („24 km“, „21 Min.“).
    let label: String
    /// Kilometer für die Höhe des Stücks; `nil` = mittlere Höhe.
    var km: Double?
    var start: Double?
    var end: Double?
    /// Stände darunter zeigen.
    var showsStands = true
    /// Farbe, mit der sich das Stück von links füllt …
    var target: Purpose?
    /// … sobald das hier wahr wird (mit `withAnimation`): beim Antippen einer Fahrtart oder beim Eintragen.
    var filled = false
    /// Auch mit gewählter Fahrtart fehlt noch eine Angabe: Das Fragezeichen bleibt stehen.
    var lacking = false
    /// Nachbarn mit ihren Kilometern beschriften; links ist dafür mehr vom Stück davor zu sehen.
    var names = false
    /// Die Fahrt ist eingetragen: Das Band rückt um ein Stück weiter (mit `withAnimation`).
    var slides = false
    /// Was sich beim Antippen öffnet; `nil` = nur Bild.
    var taps: RoadTaps?
    /// Höhe des ganzen Bands, zugleich die eines Stücks ab 26 km. In langen Formularen flacher, damit die Felder Platz haben.
    var height: CGFloat = 104
    /// Kilometer der Nachbarn.
    var beforeKm: Double?
    var afterKm: Double?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Breite jedes Stücks.
    static let blockWidth: CGFloat = 220

    /// Niedrigstes Stück: Die Zahl muss noch hineinpassen.
    static func lowest(in height: CGFloat) -> CGFloat { max(height * 0.42, 36) }

    /// Höhe im Maßstab der Kilometer: 26 km füllen das Band, längere Fahrten auch. Ohne bekannte Strecke mittelhoch.
    static func blockHeight(km: Double?, in height: CGFloat) -> CGFloat {
        let low: CGFloat = lowest(in: height)
        guard let km, km > 0 else { return (low + height) / 2 }
        return min(max(CGFloat(km) * height / 26, low), height)
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    /// Sichtbares Stück der Fahrt davor, wenn es beschriftet ist, und Mindestplatz für das danach.
    static let namedWidth: CGFloat = 84
    private static let namedRest: CGFloat = 62

    private var room: CGFloat { large ? min(height, 76) : height }
    private var left: CGFloat { names && before != nil ? Self.namedWidth : W.margin - 3 }
    private var rest: CGFloat { names ? Self.namedRest : 0 }

    /// Um so viel rückt das Band, bis die Fahrt genau dort liegt, wo ihr Vorgänger war.
    private var shift: CGFloat { slides ? left + 3 + Self.blockWidth - Self.namedWidth : 0 }

    var body: some View {
        drawing
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
            .accessibilityValue(spoken)
            .overlay(alignment: .top) { touches }
    }

    private var drawing: some View {
        let own: CGFloat = Self.blockHeight(km: km, in: room)
        // Freie Straße hat noch keine Kilometer und liegt deshalb flach.
        let next: CGFloat = after == .ahead ? Self.lowest(in: room) : Self.blockHeight(km: afterKm, in: room)
        return VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .bottom, spacing: 3) {
                Group {
                    if let before { RoadBlock(kind: before).padding(.leading, -14) } else { Color.clear }
                }
                .frame(width: left, height: Self.blockHeight(km: beforeKm, in: room))
                .overlay(alignment: .leading) { name(before, beforeKm).padding(.leading, W.margin).padding(.trailing, 6) }
                piece(own)
                    .frame(minWidth: 150, maxWidth: Self.blockWidth)
                    .frame(height: own)
                    .layoutPriority(1)
                RoadBlock(kind: after)
                    .padding(.trailing, -14 - shift)
                    .frame(minWidth: rest, maxWidth: .infinity)
                    .frame(height: next)
                    .overlay(alignment: .leading) { name(after, afterKm).padding(.leading, 10).padding(.trailing, 4) }
            }
            .offset(x: -shift)
            .frame(height: room, alignment: .bottom)
            .clipped()
            if showsStands { stands.opacity(slides ? 0 : 1) }
        }
    }

    /// „24 km“ im Stück eines Nachbarn.
    @ViewBuilder
    private func name(_ kind: RoadKind?, _ km: Double?) -> some View {
        if names, let kind, kind != .ahead, let km, km > 0 {
            Text(TripText.km(km))
                .font(.custom("SofiaSans-Regular", fixedSize: 20))
                .foregroundStyle(kind.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }

    /// Unsichtbare Tippflächen genau über den drei Stücken.
    @ViewBuilder
    private var touches: some View {
        if let taps {
            HStack(spacing: 3) {
                touch(taps.before, before, beforeKm).frame(width: left)
                touch(taps.main, nil, nil)
                    .frame(minWidth: 150, maxWidth: Self.blockWidth)
                    .layoutPriority(1)
                    // Vorgelesen wird das Stück selbst; dieselbe Seite öffnet auch die Strecke darunter.
                    .accessibilityHidden(true)
                touch(taps.after, after, afterKm).frame(minWidth: rest, maxWidth: .infinity)
            }
            .frame(height: room)
        }
    }

    @ViewBuilder
    private func touch(_ action: (() -> Void)?, _ kind: RoadKind?, _ km: Double?) -> some View {
        if let action {
            let size: String = km.map { TripText.km($0) } ?? ""
            let meaning: String = kind?.spoken ?? ""
            Button(action: action) {
                Color.clear.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(size)
            .accessibilityValue(meaning)
        } else {
            Color.clear.allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    /// Es fehlt noch etwas: offen, und auch die gewählte Fahrtart macht die Fahrt nicht vollständig.
    private var asks: Bool { main == .open && (!filled || lacking) }

    private func piece(_ own: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: W.corner, style: .continuous)
        let size: CGFloat = min(own * 0.64, 56)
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
            .overlay {
                HStack(spacing: 8) {
                    Text(label)
                        .font(.custom("SofiaSans-Regular", fixedSize: size))
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if asks {
                        Text(verbatim: "?").font(.custom("SofiaSans-SemiBold", fixedSize: size)).fixedSize()
                    }
                }
                .foregroundStyle(ink)
                .padding(.horizontal, 18)
            }
    }

    @ViewBuilder
    private var stands: some View {
        if large {
            if let start {
                Text(end.map { T("range", start.odo, $0.odo) } ?? start.odo).wegNote().wegMargin()
            }
        } else {
            // Gleiche Aufteilung wie das Band darüber, damit die Stände genau unter den Enden des Stücks stehen.
            HStack(spacing: 3) {
                Color.clear.frame(width: left, height: 1)
                HStack(spacing: 8) {
                    Text(start?.odo ?? "–")
                    Spacer(minLength: 0)
                    if main != .ahead { Text(end?.odo ?? "–") }
                }
                .weg(.small)
                .foregroundStyle(W.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minWidth: 150, maxWidth: Self.blockWidth)
                .layoutPriority(1)
                Color.clear.frame(minWidth: rest, maxWidth: .infinity).frame(height: 1)
            }
        }
    }

    private var spoken: String {
        let stands: String = start == nil && end == nil ? "" : T("range", start?.odo ?? "–", end?.odo ?? "–")
        // Gewählte Fahrtart zuerst; fehlt danach noch etwas, wird auch das vorgelesen.
        let chosen: String? = filled ? target.map { T($0.titleKey) } : nil
        let state: String = [chosen, chosen == nil || asks ? main.spoken : nil].compactMap { $0 }.joined(separator: ", ")
        return [state, stands].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

/// Was sich öffnet, wenn ein Stück im Band angetippt wird.
struct RoadTaps {
    var main: () -> Void
    var before: (() -> Void)?
    var after: (() -> Void)?
}

extension RoadStrip {
    /// Das Band für eine Fahrt, mit ihren wirklichen Nachbarn. `kind`: nur für die laufende Fahrt.
    init(_ trip: Trip, in trips: [Trip], readings: [OdometerReading] = [], kind: RoadKind? = nil, target: Purpose? = nil, filled: Bool = false, lacking: Bool = false,
         names: Bool = false, slides: Bool = false, taps: RoadTaps? = nil, height: CGFloat = 104, showsStands: Bool = true) {
        let around = Rules.roadAround(trip, in: trips, readings: readings)
        self.init(before: around.before, main: kind ?? RoadKind(trip), after: around.after, label: TripText.km(trip),
                  km: trip.distance > 0 ? trip.distance : nil, start: trip.odoStart, end: trip.odoEnd, showsStands: showsStands,
                  target: target, filled: filled, lacking: lacking, names: names, slides: slides, taps: taps, height: height,
                  beforeKm: around.beforeKm, afterKm: around.afterKm)
    }
}

/// Die laufende Fahrt groß: wo sie begann, seit wie vielen Minuten sie läuft und der Stand, mit dem sie anfing. Links ein Rest der
/// Fahrt davor, rechts die freie Straße.
struct RoadRunning: View {
    let before: RoadKind?
    let beforeKm: Double?
    /// Startort; leer, wenn noch keiner bekannt ist.
    let from: String
    let label: String
    let stand: Double?
    let height: CGFloat

    var body: some View {
        HStack(alignment: .bottom, spacing: 3) {
            Group {
                if let before { RoadBlock(kind: before).padding(.leading, -14) } else { Color.clear }
            }
            .frame(width: W.margin - 3, height: RoadStrip.blockHeight(km: beforeKm, in: 104))
            RoadBlock(kind: .running)
                .overlay { words }
                .frame(maxWidth: .infinity)
                .frame(height: height)
            RoadBlock(kind: .ahead)
                .padding(.trailing, -14)
                .frame(width: W.margin - 3, height: RoadStrip.lowest(in: 104))
        }
        .frame(height: height, alignment: .bottom)
        .clipped()
        .accessibilityElement(children: .combine)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !from.isEmpty {
                Text(T("field.from")).weg(.small).foregroundStyle(W.fg)
                Text(from).weg(.tripName).foregroundStyle(W.fg)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 4)
            Text(label).weg(.display).foregroundStyle(W.acText)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            if let stand {
                Text(T("field.odoStart") + " " + stand.odo).weg(.note).foregroundStyle(W.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

/// Die freie Straße als Startfläche: der Stand, mit dem die nächste Fahrt beginnt, und der Knopf im Stück selbst; die ganze
/// Fläche ist antippbar. Links ein Rest der Fahrt davor. Läuft schon eine Fahrt, beendet sie der Knopf.
struct RoadStart: View {
    let before: RoadKind?
    let stand: Double?
    /// Beginn der laufenden Fahrt.
    var runningSince: Date?
    let action: () -> Void

    private var note: String { runningSince.map { T("plus.card.running", $0.timeShort) } ?? T("plus.head") }
    private var title: String { runningSince == nil ? T("plus.record") : T("plus.record.stop") }
    private var shown: String { stand.map { T("report.km", $0.odo) } ?? "–" }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 3) {
                Group {
                    if let before { RoadBlock(kind: before).padding(.leading, -14) } else { Color.clear }
                }
                .frame(width: W.margin - 3)
                surface
            }
            .fixedSize(horizontal: false, vertical: true)
            .clipped()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(note + " " + shown)
    }

    private var surface: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Volle Tinte: Auf der grauen Fläche wäre der Nebenton zu blass.
            Text(note).wegNote(W.fg)
            Text(shown).weg(.price).foregroundStyle(W.fg)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(title).weg(.button).foregroundStyle(W.onAc)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(W.ac, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
                .padding(.top, 14)
        }
        .padding(.vertical, 16)
        .padding(.leading, 18)
        .padding(.trailing, W.margin)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Die Straße läuft über den rechten Rand hinaus.
        .background { RoadBlock(kind: runningSince == nil ? .ahead : .running).padding(.trailing, -14) }
    }
}

/// Ein ganzer Monat als geschlossenes Bild: alle Fahrten hintereinander, Reihe für Reihe, im selben Maßstab. Wo eine Fahrt in
/// der nächsten Reihe weiterläuft, ist ihr Stück am Rand gerade statt rund.
struct RoadWall: View {
    let parts: [RoadPart]
    /// Die Reihen laufen beim Erscheinen nacheinander zu.
    let closes: Bool
    @State private var shown: Bool

    init(parts: [RoadPart], closes: Bool = false) {
        self.parts = parts
        self.closes = closes
        _shown = State(initialValue: !closes)
    }

    /// Etwa vier Stücke je Reihe, höchstens sechs Reihen.
    static func rows(_ count: Int) -> Int {
        count <= 2 ? 1 : min(max((count + 3) / 4, 2), 6)
    }

    static func rowHeight(_ rows: Int) -> CGFloat {
        switch rows {
        case ...1: return 104
        case 2: return 68
        case 3: return 58
        default: return (200 - 3 * CGFloat(rows - 1)) / CGFloat(rows)
        }
    }

    var body: some View {
        let rows: [[WallPiece]] = Rules.wall(parts, rows: Self.rows(parts.count))
        VStack(spacing: 3) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                line(row)
                    .frame(height: Self.rowHeight(rows.count))
                    .mask(alignment: .leading) {
                        Rectangle().scaleEffect(x: shown ? 1 : 0, y: 1, anchor: .leading)
                    }
                    .animation(.easeOut(duration: 0.3).delay(Double(index) * 0.2), value: shown)
            }
        }
        .onAppear { shown = true }
        .accessibilityHidden(true)
    }

    private func line(_ row: [WallPiece]) -> some View {
        let dense: Bool = row.count > 14
        let gap: CGFloat = dense ? 1 : 3
        let sum: Double = max(row.reduce(0) { $0 + $1.km }, 0.1)
        return GeometryReader { geo in
            let room: CGFloat = max(geo.size.width - gap * CGFloat(row.count - 1), 1)
            HStack(spacing: gap) {
                ForEach(Array(row.enumerated()), id: \.offset) { _, piece in
                    block(piece, corner: dense ? 3 : W.corner)
                        .frame(width: max(room * CGFloat(piece.km / sum), 2))
                }
            }
        }
        .clipped()
    }

    @ViewBuilder
    private func block(_ piece: WallPiece, corner: CGFloat) -> some View {
        if piece.kind == .hole {
            RoadBlock(kind: .hole, corner: corner)
        } else {
            let left: CGFloat = piece.continued ? 0 : corner
            let right: CGFloat = piece.goesOn ? 0 : corner
            UnevenRoundedRectangle(topLeadingRadius: left, bottomLeadingRadius: left, bottomTrailingRadius: right,
                                   topTrailingRadius: right, style: .continuous)
                .fill(piece.kind.fill)
        }
    }
}

/// Die Wochen (oder Monate) eines Berichts untereinander, alle im selben Maßstab: die längste Zeile füllt die Breite,
/// und gleiche Kilometer sind in jeder Zeile gleich breit, auch wenn sie verschieden viele Fugen hat.
struct RoadRows: View {
    let rows: [RoadRow]
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .footnote) private var labelWidth: CGFloat = 74

    /// Eigener init, weil das Maß privat ist.
    init(rows: [RoadRow]) { self.rows = rows }

    var body: some View {
        let large: Bool = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 7) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                let isLast: Bool = index == rows.count - 1
                let label = Text(title(row, isLast: isLast)).weg(.small).foregroundStyle(W.mute)
                if large {
                    label
                    line(row)
                } else {
                    HStack(spacing: 0) {
                        label.lineLimit(1).minimumScaleFactor(0.7)
                            .frame(width: labelWidth, alignment: .leading)
                        line(row)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(rows.map { title($0, isLast: false) + ": " + T("report.km", $0.km.kmShort) }.joined(separator: "; "))
    }

    private static func gap(_ row: RoadRow) -> CGFloat { row.parts.count > 14 ? 1 : 3 }

    /// Punkte je Kilometer für alle Zeilen: so viel, dass auch die engste Zeile samt ihren Fugen hineinpasst.
    static func scale(_ rows: [RoadRow], width: CGFloat) -> CGFloat {
        let wishes: [CGFloat] = rows.map { row in
            let gaps: CGFloat = gap(row) * CGFloat(max(row.parts.count - 1, 0))
            return max(width - gaps, 1) / CGFloat(max(row.km, 0.1))
        }
        return wishes.min() ?? 1
    }

    private func line(_ row: RoadRow) -> some View {
        let corner: CGFloat = row.parts.count > 14 ? 3 : W.corner
        return GeometryReader { geo in
            let scale: CGFloat = Self.scale(rows, width: geo.size.width)
            HStack(spacing: Self.gap(row)) {
                ForEach(Array(row.parts.enumerated()), id: \.offset) { _, part in
                    RoadBlock(kind: part.kind, corner: corner)
                        .frame(width: max(CGFloat(part.km) * scale, 2))
                }
            }
        }
        .frame(height: 28)
    }

    /// „14. bis 20.“, für die laufende Woche „ab 21.“, in der Jahresansicht der Monat.
    private func title(_ row: RoadRow, isLast: Bool) -> String {
        if row.isMonth { return row.first.monthShort }
        let cal = TextLanguage.calendar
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
