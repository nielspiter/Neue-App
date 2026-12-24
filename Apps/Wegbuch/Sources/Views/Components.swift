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

/// Vermerke an einer Fahrt: gelöscht, nach Frist, unvollständig, Tacho passt nicht. Untereinander, damit nichts abschneidet.
struct TripFlags: View {
    let trip: Trip
    /// Anfangsstand liegt unter dem Ende einer früheren Fahrt (`Rules.odoConflicts`).
    var conflict = false
    var showsDeleted = true

    var body: some View {
        if trip.deleted {
            if showsDeleted { Text(T("trip.deleted")).weg(.noteStrong).foregroundStyle(W.danger) }
        } else {
            if Rules.classifiedLate(trip) { Text(T("trip.late")).weg(.note).foregroundStyle(W.mute) }
            if conflict { mark(T("trip.conflict")) }
            if trip.purpose != nil && !Rules.missing(trip).isEmpty { mark(T("trip.incomplete")) }
        }
    }

    private func mark(_ text: String) -> some View {
        Text(text)
            .weg(.noteStrong)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(W.onAc2)
            .background(W.ac2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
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

/// Strecke in zwei Zeilen: Start, darunter das Ziel mit Pfeil. Nichts wird abgeschnitten.
struct RouteLines: View {
    let trip: Trip

    var body: some View {
        let from = trip.from.trimmed
        let to = trip.to.trimmed
        let color: Color = trip.deleted ? W.mute : W.fg
        VStack(alignment: .leading, spacing: 2) {
            if from.isEmpty && to.isEmpty {
                Text(T("trip.noRoute")).weg(.bodyStrong)
            } else {
                if !from.isEmpty { Text(from).weg(to.isEmpty ? .bodyStrong : .body) }
                if !to.isEmpty { Text(verbatim: "→ " + to).weg(.bodyStrong) }
            }
        }
        .strikethrough(trip.deleted)
        .foregroundStyle(color)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TripText.route(trip))
    }
}

/// Lücke in der Kilometerfolge (A6): links leere gelbe Ziffernfelder, rechts „13 km fehlen“ und „Lücke prüfen“.
struct GapRow: View {
    let gap: OdometerGap
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 14) {
                OdoCounter(value: nil, size: typeSize.isAccessibilitySize ? .medium : .small, missing: true)
                words
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: 8) {
                OdoCounter(value: nil, size: typeSize.isAccessibilitySize ? .medium : .small, missing: true)
                words
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gap.missing", gap.km.kmShort) + ", " + T("gap.check"))
        .accessibilityValue(T("gap.range", gap.fromKm.odo, gap.toKm.odo))
        .accessibilityAddTraits(.isButton)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("gap.missing", gap.km.kmShort)).weg(.bodyStrong).monospacedDigit().foregroundStyle(W.fg)
            Text(T("gap.check")).weg(.noteStrong).foregroundStyle(W.ac)
        }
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
            HStack(spacing: 8) {
                Text(title).weg(.body)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                DigitField(value: $value)
                    .multilineTextAlignment(.trailing)
                    .font(W.font(.rowTitle).monospacedDigit())
                    .minimumScaleFactor(0.6)
                    .frame(minWidth: 80, maxWidth: 160)
                    .accessibilityLabel(title)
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

/// Großes Eingabefeld für einen Tachostand (ganze Kilometer): Bezeichnung klein darüber, Zahl 40 pt, Einheit klein.
struct KmField: View {
    let input: Binding<Double?>
    var caption: String?
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize: CGFloat = 40

    init(input: Binding<Double?>, caption: String? = nil) {
        self.input = input
        self.caption = caption
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let caption {
                Text(caption).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                DigitField(value: input)
                    .font(.system(size: min(numberSize, 64), weight: .regular, design: .rounded).monospacedDigit())
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(W.fg)
                    .accessibilityLabel(caption ?? T("odo.value"))
                Text(T("unit.km")).weg(.body)
                    .foregroundStyle(W.mute)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
                Text(TN("undo.sorted", count)).weg(.noteStrong).monospacedDigit().foregroundStyle(W.fg)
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
        .accessibilityLabel(TN("undo.sorted", count))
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
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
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
