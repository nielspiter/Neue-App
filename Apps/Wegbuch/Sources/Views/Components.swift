import SwiftUI
import PhotoCore

/// Text der Frist („noch 3 Tage“, „läuft heute ab“ …).
enum DueText {
    static func short(_ days: Int) -> String {
        if days < 0 { return T("due.over") }
        if days == 0 { return T("due.today") }
        return days == 1 ? T("due.one") : T("due.days", days)
    }

    /// Text der Frist-Zelle links in der Eingangsliste („bis morgen“, „noch 3 Tage“).
    static func cell(_ days: Int) -> String {
        if days < 0 { return T("due.cell.over") }
        if days == 0 { return T("due.cell.today") }
        return days == 1 ? T("due.cell.tomorrow") : T("due.cell.days", days)
    }
}

/// Fristmarke: Signalgelb nur, wenn die Frist bald endet oder abgelaufen ist.
struct DueBadge: View {
    let trip: Trip

    var body: some View {
        let days = Rules.daysLeft(trip, now: .now)
        let text = T("due.tag", DueText.short(days))
        let urgent = days <= 2
        Text(text)
            .weg(.noteStrong)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(urgent ? W.onAc2 : W.mute)
            .background(urgent ? W.ac2 : W.bg, in: Capsule(style: .continuous))
            .accessibilityLabel(text)
    }
}

/// Zweck als kleine Marke (Fläche + Wort).
struct PurposeTag: View {
    let purpose: Purpose
    var selected = true

    var body: some View {
        PurposeMark(purpose: purpose)
            .opacity(selected ? 1 : 0.6)
    }
}

/// Frist-Zelle (76 pt, links in der Zeile): Frist in Worten; die dringendste mit kleinem gelben Punkt.
struct DueCell: View {
    let days: Int
    let highlighted: Bool
    @ScaledMetric(relativeTo: .headline) private var width: CGFloat = 76

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Circle()
                .fill(highlighted ? W.ac2 : Color.clear)
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            Text(DueText.cell(days))
                .weg(.cellFigure)
                .foregroundStyle(highlighted ? W.fg : W.mute)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .frame(width: width, alignment: .topLeading)
        .frame(maxHeight: .infinity, alignment: .topLeading)
    }
}

/// Eine Fahrt als Zeile ohne Karte (wird z. B. in der Detailansicht und als Rückfall genutzt).
struct TripCard: View {
    let trip: Trip
    var showDue = false
    var suggested: Purpose?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(TripText.route(trip)).weg(.rowTitle).foregroundStyle(W.fg).lineLimit(2)
                Spacer(minLength: 8)
                Text(trip.distance > 0 ? trip.distance.kmShort : "–").weg(.figure).monospacedDigit().foregroundStyle(W.fg)
            }
            HStack {
                Text(TripText.when(trip)).weg(.note).foregroundStyle(W.mute)
                Spacer()
                if showDue { DueBadge(trip: trip) }
            }
            HStack(spacing: 6) {
                if let purpose = trip.purpose {
                    PurposeTag(purpose: purpose)
                } else if let suggested {
                    Text(T("inbox.suggestion", T(suggested.titleKey))).weg(.note).foregroundStyle(W.mute)
                }
                TripFlags(trip: trip)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(W.card)
        .accessibilityElement(children: .combine)
    }
}

/// Vermerke an einer Fahrt: gelöscht, nach Frist, unvollständig.
struct TripFlags: View {
    let trip: Trip

    var body: some View {
        if trip.deleted { Text(T("trip.deleted")).weg(.noteStrong).foregroundStyle(W.danger) }
        if Rules.classifiedLate(trip) { Text(T("trip.late")).weg(.note).foregroundStyle(W.mute) }
        if !Rules.missing(trip).isEmpty && trip.purpose != nil && !trip.deleted {
            Text(T("trip.incomplete"))
                .weg(.noteStrong)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .foregroundStyle(W.onAc2)
                .background(W.ac2, in: Capsule(style: .continuous))
        }
    }
}

/// Texte rund um eine Fahrt.
enum TripText {
    static func route(_ trip: Trip) -> String {
        let parts = [trip.from, trip.to].filter { !$0.trimmed.isEmpty }
        return parts.isEmpty ? T("trip.noRoute") : parts.joined(separator: " → ")
    }

    /// Ziel als Zeilentitel (sonst die Strecke).
    static func destination(_ trip: Trip) -> String {
        trip.to.trimmed.isEmpty ? route(trip) : trip.to
    }

    static func when(_ trip: Trip) -> String {
        "\(trip.start.dayShort) · \(trip.start.timeShort)–\(trip.end.timeShort)"
    }
}

/// „Doppelfalz“ (Design A1 Buchfalz): zwei feine parallele senkrechte Kanten (je `lineWidth`, Abstand `spacing`),
/// mittig im Rahmen. Optional ein kleiner gerundeter „Kilometerpfosten“ am Anfang und/oder Ende.
/// Mit `.fill(…)` zeichnen (alle Teile sind Flächen).
struct DoubleFold: Shape {
    var lineWidth: CGFloat = 1
    var spacing: CGFloat = 2
    var capStart = false
    var capEnd = false
    var capWidth: CGFloat = 8
    var capHeight: CGFloat = 4
    /// `.horizontal`: zwei waagerechte Kanten (z. B. Unterstrich des aktiven Reiters), ohne Pfosten.
    var axis: Axis = .vertical

    func path(in rect: CGRect) -> Path {
        var p = Path()
        if axis == .horizontal {
            let total: CGFloat = lineWidth * 2 + spacing
            let top: CGFloat = rect.midY - total / 2
            p.addRect(CGRect(x: rect.minX, y: top, width: rect.width, height: lineWidth))
            p.addRect(CGRect(x: rect.minX, y: top + lineWidth + spacing, width: rect.width, height: lineWidth))
            return p
        }
        let total: CGFloat = lineWidth * 2 + spacing
        let left: CGFloat = rect.midX - total / 2
        p.addRect(CGRect(x: left, y: rect.minY, width: lineWidth, height: rect.height))
        p.addRect(CGRect(x: left + lineWidth + spacing, y: rect.minY, width: lineWidth, height: rect.height))
        let capX: CGFloat = rect.midX - capWidth / 2
        if capStart {
            p.addRoundedRect(in: CGRect(x: capX, y: rect.minY, width: capWidth, height: capHeight),
                             cornerSize: CGSize(width: capHeight / 2, height: capHeight / 2))
        }
        if capEnd {
            p.addRoundedRect(in: CGRect(x: capX, y: rect.maxY - capHeight, width: capWidth, height: capHeight),
                             cornerSize: CGSize(width: capHeight / 2, height: capHeight / 2))
        }
        return p
    }
}

/// Senkrechte Mittellinie (für die gestrichelte Unterbrechung des Doppelfalzes).
struct WegVLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        return p
    }
}

/// Art des Falzes in einer Randspalten-Zeile.
enum FoldKind {
    /// Durchgehender Doppelfalz in der Akzentfarbe.
    case solid
    /// Unterbrechung (Lücke in der Kilometerfolge): gelb gestrichelt.
    case gap
    /// Kein Falz (z. B. Kopfzeilen).
    case none
}

/// Der Falz als Spalte über die ganze Zeilenhöhe.
struct FoldColumn: View {
    var kind: FoldKind = .solid
    var capStart = false
    var capEnd = false
    var muted = false

    static let width: CGFloat = 8

    var body: some View {
        Group {
            switch kind {
            case .solid:
                DoubleFold(capStart: capStart, capEnd: capEnd).fill(muted ? W.mute : W.ac)
            case .gap:
                WegVLineShape().stroke(W.ac2, style: StrokeStyle(lineWidth: 3, dash: [4, 3]))
            case .none:
                Color.clear
            }
        }
        .frame(width: Self.width)
        .frame(maxHeight: .infinity)
        .accessibilityHidden(true)
    }
}

/// Adaptive Randspalte (Design A1 Buchfalz): links die Bezugsgröße (Tachostand oder Datum + km) in einer 80-pt-Spalte,
/// dann der Doppelfalz, rechts der Eintrag. Bei sehr großer Schrift steht die Bezugsgröße über dem Eintrag, ohne Falz.
struct MarginRow<Margin: View, Content: View>: View {
    var fold: FoldKind = .solid
    var capStart = false
    var capEnd = false
    var muted = false
    /// Abstand unter dem Eintrag (der Falz läuft durch).
    var bottom: CGFloat = 18
    @ViewBuilder var margin: Margin
    @ViewBuilder var content: Content

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var sizeClass

    static var columnWidth: CGFloat { 80 }

    /// Gestapelt ab Bedienungshilfen-Größen bzw. bei schmaler Breite und sehr großer Schrift.
    private var stacked: Bool {
        typeSize >= .accessibility1 || (sizeClass == .compact && typeSize >= .xxxLarge)
    }

    var body: some View {
        if stacked {
            VStack(alignment: .leading, spacing: 4) {
                margin
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, bottom)
        } else {
            HStack(alignment: .top, spacing: 0) {
                margin
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .frame(width: Self.columnWidth - FoldColumn.width / 2, alignment: .topLeading)
                FoldColumn(kind: fold, capStart: capStart, capEnd: capEnd, muted: muted)
                content
                    .padding(.leading, 14)
                    .padding(.bottom, bottom)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Achse der Tachokette: Tachostand links in gleich breiten Ziffern, rechts davon der Doppelfalz.
/// Aneinandergereihte Zeilen ergeben so eine durchgehende Kette der Stände.
struct ChainAxis: View {
    let value: Double?
    var muted = false
    var capStart = false
    var capEnd = false
    @ScaledMetric(relativeTo: .headline) private var width: CGFloat = 80

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Text(value?.odo ?? "–")
                .weg(.body)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(muted ? W.mute : W.fg)
                .frame(width: width - FoldColumn.width / 2, alignment: .leading)
            FoldColumn(kind: .solid, capStart: capStart, capEnd: capEnd, muted: muted)
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

/// Lücke in der Kilometerfolge (A6) als eigenes Glied der Tachokette: links der Stand, der Falz gelb gestrichelt,
/// rechts eine hellgelbe Karte „51 km fehlen“ · „Lücke prüfen“, darunter „Tacho 48.012 → 48.063“.
struct GapRow: View {
    let gap: OdometerGap
    /// Früher: Stand über der Karte bei großer Schrift. Heute entscheidet die Randspalte selbst.
    var axisOnTop = false

    var body: some View {
        MarginRow(fold: .gap, bottom: 16) {
            Text(gap.toKm.odo).weg(.body).monospacedDigit().foregroundStyle(W.fg)
        } content: {
            VStack(alignment: .leading, spacing: 4) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        missingText
                        Spacer(minLength: 8)
                        checkText
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        missingText
                        checkText
                    }
                }
                Text(T("gap.range", gap.fromKm.odo, gap.toKm.odo))
                    .weg(.note).monospacedDigit().foregroundStyle(W.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(W.ac2Tint, in: RoundedRectangle(cornerRadius: W.radius, style: .continuous))
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var missingText: some View {
        Text(T("gap.missing", gap.km.kmShort)).weg(.bodyStrong).monospacedDigit().foregroundStyle(W.fg)
    }

    private var checkText: some View {
        Text(T("gap.check")).weg(.body).foregroundStyle(W.ac)
    }
}

/// Großer Knopf im Stil (Pille in der Akzentfarbe oder hell mit feiner Linie).
struct BlockButton: View {
    let title: String
    var glyph: WegGlyphKind?
    var outlined = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let glyph { WegIcon(kind: glyph, size: 18) }
                Text(title).weg(.button).multilineTextAlignment(.center)
            }
        }
        .buttonStyle(WegButtonStyle(kind: outlined ? .frame : .block))
    }
}

/// Zahl-Eingabe für Tachostände (ganze Kilometer).
struct OdometerField: View {
    let title: String
    @Binding var value: Double?
    /// Mit Kamera-Knopf (Tacho-Foto, nur auf dem Gerät gelesen); `scanHint` = erwarteter Stand.
    var scannable = false
    var scanHint: Double?
    @State private var scanNote: String?

    init(title: String, value: Binding<Double?>, scannable: Bool = false, scanHint: Double? = nil) {
        self.title = title
        self._value = value
        self.scannable = scannable
        self.scanHint = scanHint
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title).weg(.body)
                Spacer()
                TextField("0", value: $value, format: .number.precision(.fractionLength(0)))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .font(W.font(.rowTitle).monospacedDigit())
                    .frame(maxWidth: 140)
                    .accessibilityLabel(title)
                // Buchfalz: kleine Einheit in Nebentextgrau wie bei KmField (gleicher Text, übersetzt).
                Text(T("unit.km")).weg(.note).foregroundStyle(W.mute)
                    .accessibilityHidden(true)
                if scannable {
                    OdoScanButton(value: $value, hint: scanHint, note: $scanNote, iconOnly: true)
                }
            }
            if let scanNote {
                Text(scanNote).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Die eine Kilometer-Komponente (Design A1 Buchfalz, Abstimmung v2 Nr. 4): große Zahl (46 pt Regular, gleich breite
/// Ziffern), kleine Einheit „km“ in Nebentextgrau, links ein feiner blauer Doppelfalz. Zum Anzeigen (`value:`) und als
/// Eingabe für Tachostände (`input:`). In einer `MarginRow` mit `fold: false`, weil die Randspalte den Falz schon zeichnet.
/// Kein Rollentacho, keine Pille.
struct KmField: View {
    private let shown: Double?
    private let input: Binding<Double?>?
    private let focus: FocusState<Bool>.Binding?
    var caption: String?
    var note: String?
    var fold = true
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize: CGFloat = 46
    @ScaledMetric(relativeTo: .body) private var unitSize: CGFloat = 17

    /// Anzeige eines Kilometerstands (ohne Stand: Strich).
    init(value: Double?, caption: String? = nil, note: String? = nil, fold: Bool = true) {
        self.shown = value
        self.input = nil
        self.focus = nil
        self.caption = caption
        self.note = note
        self.fold = fold
    }

    /// Eingabe eines Tachostands (ganze Kilometer, Ziffernblock).
    init(input: Binding<Double?>, caption: String? = nil, note: String? = nil, fold: Bool = true,
         focus: FocusState<Bool>.Binding? = nil) {
        self.shown = nil
        self.input = input
        self.focus = focus
        self.caption = caption
        self.note = note
        self.fold = fold
    }

    private var numberFont: Font {
        Font.system(size: numberSize, weight: .regular, design: .default).monospacedDigit()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let caption {
                Text(caption).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                number
                Text(T("unit.km"))
                    .font(.system(size: unitSize, weight: .regular))
                    .foregroundStyle(W.mute)
                    .fixedSize()
                    .accessibilityHidden(true)
            }
            if let note {
                Text(note).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.leading, fold ? 16 : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .leading) {
            if fold {
                DoubleFold(lineWidth: 1, spacing: 1.5)
                    .fill(W.ac)
                    .frame(width: 4)
                    .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private var number: some View {
        if let input {
            let field = TextField("", value: input, format: .number.precision(.fractionLength(0)),
                                  prompt: Text(verbatim: "0"))
                .font(numberFont)
                .keyboardType(.numberPad)
                .foregroundStyle(W.fg)
                .accessibilityLabel(caption ?? T("odo.value"))
            if let focus {
                field.focused(focus)
            } else {
                field
            }
        } else {
            Text(shown?.odo ?? "–")
                .font(numberFont)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(W.fg)
                .accessibilityLabel(shown.map { T("a11y.km", $0.odo) } ?? T("a11y.noOdo"))
        }
    }
}

/// Leitpfosten-Streifen: je Fahrt des Monats ein feiner Balken (Höhe ∝ km, offene Fahrt mit kleinem gelben Kopf).
struct PostStrip: View {
    let trips: [Trip]
    var height: CGFloat = 40

    var body: some View {
        let maxKm = max(trips.map(\.distance).max() ?? 0, 1)
        GeometryReader { geo in
            let count = CGFloat(max(trips.count, 1))
            let spacing = min(6, max(2, geo.size.width / count * 0.35))
            let width = min(11, max(2, (geo.size.width - spacing * (count - 1)) / count))
            HStack(alignment: .bottom, spacing: spacing) {
                ForEach(trips) { trip in
                    let share = trip.distance > 0 ? CGFloat(trip.distance / maxKm) : 0.15
                    VStack(spacing: 2) {
                        Capsule(style: .continuous).fill(trip.isOpen ? W.ac2 : Color.clear).frame(height: 3)
                        PurposeFill(purpose: trip.purpose)
                            .frame(height: max(4, (height - 5) * share))
                            .clipShape(RoundedRectangle(cornerRadius: min(3, width / 2), style: .continuous))
                    }
                    .frame(width: width)
                }
            }
            .frame(width: geo.size.width, height: height, alignment: .bottomLeading)
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("strip.a11y", trips.count))
    }
}

/// Legende zum Leitpfosten-Streifen und zum Streckenband.
struct PurposeLegend: View {
    var withOpen = true
    var note: String?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                items
                if let note { Spacer(minLength: 4); Text(note).weg(.note).foregroundStyle(W.mute) }
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) { items }
                if let note { Text(note).weg(.note).foregroundStyle(W.mute) }
            }
            VStack(alignment: .leading, spacing: 4) {
                items
                if let note { Text(note).weg(.note).foregroundStyle(W.mute) }
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var items: some View {
        LegendItem(purpose: .business)
        LegendItem(purpose: .privat)
        LegendItem(purpose: .commute)
        if withOpen { LegendItem(purpose: nil) }
    }
}

private struct LegendItem: View {
    let purpose: Purpose?
    @ScaledMetric(relativeTo: .footnote) private var side: CGFloat = 9

    var body: some View {
        HStack(spacing: 4) {
            PurposeFill(purpose: purpose)
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: 2.5, style: .continuous))
            Text(purpose.map { T($0.titleKey) } ?? T("legend.open")).weg(.note).foregroundStyle(W.mute)
        }
    }
}

/// Leiste „3 eingeordnet · Rückgängig“ unten im Eingang (5 Sekunden, `PendingSorts`): helle, schwebende Pille mit feiner
/// Linie und leichtem Schatten; unten eine feine Akzentlinie, die in den 5 Sekunden nach links abläuft. Die ganze Leiste
/// ist der Knopf. Beim Aufrufer mit `.id(…)` an den Beginn der Frist binden, damit die Linie bei jeder neuen Einordnung
/// neu startet.
struct UndoBar: View {
    let count: Int
    let onUndo: () -> Void
    @State private var elapsed = false

    var body: some View {
        let shape = Capsule(style: .continuous)
        Button(action: onUndo) {
            HStack(spacing: 8) {
                WegIcon(kind: .check, size: 16).foregroundStyle(W.ac)
                Text(T("undo.sorted", count)).weg(.noteStrong).monospacedDigit().foregroundStyle(W.fg)
                Spacer(minLength: 8)
                Text(T("undo.action")).weg(.noteStrong).foregroundStyle(W.ac)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(alignment: .bottomLeading) {
                Rectangle()
                    .fill(W.ac)
                    .frame(height: 2)
                    .scaleEffect(x: elapsed ? 0.001 : 1, y: 1, anchor: .leading)
            }
            .background(W.card)
            .clipShape(shape)
            .overlay(shape.strokeBorder(W.line, lineWidth: W.hairline))
            .shadow(color: W.shadowColor, radius: 8, x: 0, y: 4)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("undo.sorted", count))
        .accessibilityHint(T("undo.action"))
        .onAppear {
            withAnimation(.linear(duration: PendingSorts.undoSeconds)) { elapsed = true }
        }
    }
}

/// Vorschläge zum Antippen unter einem Eingabefeld (Anlass, Geschäftspartner): waagerechte Reihe heller Pillen mit
/// feiner Linie. Ein Tipp übernimmt den Text. Leer = nichts anzeigen.
struct SuggestionChips: View {
    let items: [String]
    let onPick: (String) -> Void

    var body: some View {
        if !items.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items, id: \.self) { item in
                        let shape = Capsule(style: .continuous)
                        Button { onPick(item) } label: {
                            Text(item).weg(.note).lineLimit(1).foregroundStyle(W.fg)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(W.card, in: shape)
                                .overlay(shape.strokeBorder(W.line, lineWidth: W.hairline))
                                .contentShape(shape)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("chips.pick.a11y", item))
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}
