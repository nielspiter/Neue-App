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
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .foregroundStyle(urgent ? W.onAc2 : W.fg)
            .background(urgent ? W.ac2 : W.card)
            .overlay(Rectangle().strokeBorder(urgent ? W.ac2 : W.line, lineWidth: W.hairline))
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

/// Frist-Zelle (76 pt, links in der Zeile; die dringendste gelb hinterlegt).
struct DueCell: View {
    let days: Int
    let highlighted: Bool
    @ScaledMetric(relativeTo: .headline) private var width: CGFloat = 76

    var body: some View {
        Text(DueText.cell(days))
            .weg(.cellFigure)
            .foregroundStyle(highlighted ? W.onAc2 : W.mute)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            .padding(.vertical, 12)
            .frame(width: width, alignment: .topLeading)
            .frame(maxHeight: .infinity, alignment: .topLeading)
            .background(highlighted ? W.ac2 : Color.clear)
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
                .padding(.horizontal, 4)
                .foregroundStyle(W.onAc2)
                .background(W.ac2)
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

/// Achse der Tachokette (Astra „Tachokette“): Tachostand links in gleich breiten Ziffern, rechts davon eine
/// durchgehende senkrechte 2-pt-Linie. Aneinandergereihte Zeilen ergeben so eine Kette der Stände.
struct ChainAxis: View {
    let value: Double?
    var muted = false
    @ScaledMetric(relativeTo: .headline) private var width: CGFloat = 84

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Text(value?.odo ?? "–")
                .weg(.cellFigure)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(muted ? W.mute : W.fg)
                .padding(.top, 10)
                .padding(.leading, 10)
                .padding(.trailing, 6)
                .frame(width: width, alignment: .leading)
            Rectangle()
                .fill(W.fg)
                .frame(width: 2)
                .frame(maxHeight: .infinity)
                .accessibilityHidden(true)
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

/// Lücke in der Kilometerfolge (A6) als eigenes Glied der Tachokette: links der Stand in der Achse,
/// rechts gelb „4 km fehlen“, darunter „Tacho 42.196 → 42.200“ und „Lücke prüfen“ (öffnet das Nachtragen).
struct GapRow: View {
    let gap: OdometerGap
    /// Bei großer Schrift steht der Stand nicht in der Achse, sondern im gelben Feld.
    var axisOnTop = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                if !axisOnTop { ChainAxis(value: gap.toKm) }
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("gap.missing", gap.km.kmShort)).weg(.rowTitle).monospacedDigit()
                    Text(T("gap.range", gap.fromKm.odo, gap.toKm.odo)).weg(.body).monospacedDigit()
                    HStack(spacing: 6) {
                        Text(T("gap.check")).weg(.bodyStrong).underline()
                        WegIcon(kind: .arrowRight, size: 14, lineWidth: 2)
                    }
                    .padding(.top, 2)
                    Text(T("gap.action")).weg(.note)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(W.onAc2)
                .padding(12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(W.ac2)
            }
            .fixedSize(horizontal: false, vertical: true)
            WegRule()
        }
        .background(W.card)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Großer Knopf im Stil (schwarzer Block oder Rahmen).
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

    var body: some View {
        HStack {
            Text(title).weg(.body)
            Spacer()
            TextField("0", value: $value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .font(W.font(.rowTitle).monospacedDigit())
                .frame(maxWidth: 140)
        }
    }
}

/// Leitpfosten-Streifen: je Fahrt des Monats ein Pfosten (Höhe ∝ km, 5-pt-Kopf, offene Fahrt gelb).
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
                    VStack(spacing: 0) {
                        Rectangle().fill(trip.isOpen ? W.ac2 : W.fg).frame(height: 5)
                        PurposeFill(purpose: trip.purpose)
                            .frame(height: max(4, (height - 5) * share))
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
            PurposeFill(purpose: purpose).frame(width: side, height: side)
            Text(purpose.map { T($0.titleKey) } ?? T("legend.open")).weg(.note).foregroundStyle(W.mute)
        }
    }
}

/// Leiste „3 eingeordnet · Rückgängig“ unten im Eingang (5 Sekunden, `PendingSorts`). Schwarzes Band wie „Fahrt läuft“,
/// oben eine gelbe Fristlinie, die in den 5 Sekunden nach links abläuft. Die ganze Leiste ist der Knopf.
/// Beim Aufrufer mit `.id(…)` an den Beginn der Frist binden, damit die Linie bei jeder neuen Einordnung neu startet.
struct UndoBar: View {
    let count: Int
    let onUndo: () -> Void
    @State private var elapsed = false

    var body: some View {
        Button(action: onUndo) {
            VStack(spacing: 0) {
                Rectangle()
                    .fill(W.ac2)
                    .frame(height: W.border + 1)
                    .scaleEffect(x: elapsed ? 0.001 : 1, y: 1, anchor: .leading)
                HStack(spacing: 8) {
                    WegIcon(kind: .check, size: 16, lineWidth: 2.6)
                    Text(T("undo.sorted", count)).weg(.noteStrong).monospacedDigit()
                    Spacer(minLength: 8)
                    Text(T("undo.action")).weg(.noteStrong).underline()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
            }
            .foregroundStyle(W.bg)
            .background(W.fg)
            .clipShape(RoundedRectangle(cornerRadius: W.radius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("undo.sorted", count))
        .accessibilityHint(T("undo.action"))
        .onAppear {
            withAnimation(.linear(duration: PendingSorts.undoSeconds)) { elapsed = true }
        }
    }
}
