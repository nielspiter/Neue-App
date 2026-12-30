import SwiftUI
import PhotoCore

/// Texte zur 7-Tage-Frist.
enum DueText {
    static func short(_ days: Int) -> String {
        if days < 0 { return T("due.over") }
        if days == 0 { return T("due.today") }
        return days == 1 ? T("due.one") : T("due.days", days)
    }

    /// Was als Nächstes bis wann eingetragen sein muss: „Bis morgen eintragen: 2 Fahrten vom 16. Dez.“
    static func line(_ open: [Trip], now: Date = WegClock.now) -> String? {
        let due = Rules.nextDue(open)
        guard let first = due.first else { return nil }
        let trips: String = TN("due.trips", due.count, first.end.dayMonthShort)
        // Zahl und Wort bleiben zusammen („2 Fahrten“).
        let which: String = trips.range(of: " ").map { trips.replacingCharacters(in: $0, with: "\u{00A0}") } ?? trips
        switch Rules.daysLeft(first, now: now) {
        case ..<0: return T("due.line.over", which)
        case 0: return T("due.line.today", which)
        case 1: return T("due.line.tomorrow", which)
        default: return T("due.line.date", Rules.deadline(of: first).dayMonthName, which)
        }
    }
}

/// Gelb hinterlegter Hinweis: Hier fehlt etwas oder passt etwas nicht.
struct WegWarning: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).weg(.noteStrong)
            .foregroundStyle(W.onAc2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(W.ac2, in: RoundedRectangle(cornerRadius: W.corner, style: .continuous))
    }
}

/// Kleines gelbes „fehlt“ neben einem leeren Pflichtfeld.
struct MissTag: View {
    var body: some View {
        Text(T("classify.missing")).weg(.small)
            .foregroundStyle(W.onAc2)
            .lineLimit(1)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(W.ac2, in: Capsule(style: .continuous))
            .fixedSize()
            .accessibilityHidden(true)
    }
}

/// Vermerke an einer Fahrt: nach Frist, unvollständig, Tacho passt nicht. Untereinander, damit nichts abschneidet.
struct TripFlags: View {
    let trip: Trip
    /// Anfangsstand liegt unter dem Ende einer früheren Fahrt (`Rules.odoConflicts`).
    var conflict = false
    /// Überschneidet sich zeitlich mit einer anderen Fahrt (`Rules.overlapping`).
    var overlap = false

    var body: some View {
        if !trip.deleted {
            if Rules.classifiedLate(trip) { Text(T("trip.late")).wegNote() }
            if conflict { WegWarning(T("trip.conflict")) }
            if overlap { WegWarning(T("trip.overlap")) }
            if trip.purpose != nil && !Rules.missing(trip).isEmpty { WegWarning(T("trip.incomplete")) }
        }
    }
}

/// Was an den Kilometern einer Fahrt zweifelhaft ist, mit Zahlen: überschneidet sich, Tacho passt nicht zur gemessenen Strecke,
/// davor fehlt vermutlich etwas, ohne Empfang, gerechneter Stand. Nur Hinweise; geändert wird nichts von selbst.
struct TripDoubts: View {
    @Environment(LogbookStore.self) private var store
    /// Auch ein Entwurf, der noch nicht im Buch steht.
    let trip: Trip

    var body: some View {
        let others: [Trip] = store.trips.filter { $0.id != trip.id }
        let overlaps: Bool = Rules.overlapping(others + [trip], vehicleID: trip.vehicleID).contains(trip.id)
        if !trip.deleted {
            if overlaps { WegWarning(T("trip.overlap.detail")).padding(.vertical, 8) }
            if let found = Rules.kmDoubt(trip, trips: others, readings: store.readings) {
                if let time = Rules.measureCheckTime(trip, measured: found.measured) {
                    Text(T("trip.deviation.km", found.measured.kmShort, found.odo.kmShort).capitalizedFirst + ". "
                        + T("trip.checked", Date(timeIntervalSince1970: time).dayYear)).wegNote().padding(.vertical, 6)
                } else if found.isPoint {
                    WegWarning(T("trip.deviation.detail", found.odo.kmShort, found.measured.kmShort)).padding(.vertical, 8)
                } else {
                    Text(T("trip.deviation.detail", found.odo.kmShort, found.measured.kmShort)).wegNote().padding(.vertical, 6)
                }
            }
            if let km = trip.unseenKm { WegWarning(T("trip.unseen", km.kmShort)).padding(.vertical, 8) }
            if let km = trip.skippedKm { WegWarning(T("trip.skipped", km.kmShort)).padding(.vertical, 8) }
            if let km = trip.bridgedKm { Text(T("trip.bridged", km.kmShort)).wegNote().padding(.vertical, 6) }
            if !Rules.calculatedStands(of: trip, readings: store.readings, trips: store.trips).isEmpty { Text(T("trip.estimated")).wegNote().padding(.vertical, 6) }
        }
    }
}

/// Texte rund um eine Fahrt.
enum TripText {
    /// „gemessen 12 km, Tacho 52 km“.
    @MainActor
    static func deviation(_ trip: Trip, store: LogbookStore) -> String {
        guard let found = Rules.kmDeviation(trip, trips: store.trips, readings: store.readings) else { return "" }
        return T("trip.deviation.km", found.measured.kmShort, found.odo.kmShort)
    }

    static func route(_ trip: Trip) -> String {
        let parts = [trip.from, trip.to].filter { !$0.trimmed.isEmpty }
        // Der Pfeil bleibt beim Ziel, nie allein am Zeilenende.
        return parts.isEmpty ? T("trip.noRoute") : parts.joined(separator: " →\u{00A0}")
    }

    /// „Mi., 16. Dez., 9:12 bis 9:41“, heute „Heute, 9:05 bis 9:20“.
    static func when(_ trip: Trip) -> String { when(trip.localStart, trip.localEnd) }

    /// `inside`: steht mitten in einer Zeile, dann „heute“ statt „Heute“.
    static func when(_ start: Date, _ end: Date, inside: Bool = false) -> String {
        let sameDay: Bool = TextLanguage.calendar.isDate(start, inSameDayAs: end)
        let last: String = sameDay ? end.timeShort : end.dayMid + ", " + end.timeShort
        return (inside ? start.dayWordInside : start.dayWord) + ", " + T("range", start.timeShort, last)
    }

    /// „24 km“, ohne bekannte Strecke „–“.
    static func km(_ trip: Trip) -> String {
        trip.distance > 0 ? km(trip.distance) : "–"
    }

    static func km(_ value: Double) -> String { T("report.km", value.kmShort) }

    /// Knopf zum Eintragen: „Als geschäftlich eintragen“.
    static func book(_ purpose: Purpose) -> String { T("book.as.\(purpose.rawValue)") }

    /// „Kombi, BI-WB 214“.
    static func vehicle(_ vehicle: Vehicle?) -> String {
        guard let vehicle else { return T("vehicle.default") }
        return [vehicle.name, vehicle.plate].filter { !$0.trimmed.isEmpty }.joined(separator: ", ")
    }
}

/// Leiste nach dem Eintragen: „24 km im Buch“ mit „Rückgängig“ (5 Sekunden, `PendingSorts`).
struct UndoBar: View {
    let trips: [Trip]
    let onUndo: () -> Void

    var body: some View {
        Button(action: onUndo) {
            HStack(spacing: 12) {
                HStack(spacing: 3) {
                    ForEach(kinds, id: \.self) { kind in
                        RoadBlock(kind: kind, corner: 4)
                            .frame(width: 22, height: 14)
                            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(W.bg, lineWidth: 1))
                    }
                }
                Text(text).weg(.body)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(T("undo.action")).weg(.button).lineLimit(1)
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .foregroundStyle(W.bg)
            .padding(.horizontal, 20)
            .frame(minHeight: 52)
            .background(W.fg, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityHint(T("undo.action"))
    }

    private var text: String {
        let km: Double = trips.reduce(0) { $0 + $1.distance }
        return km > 0 ? T("undo.km", km.kmShort) : TN("undo.sorted", trips.count)
    }

    /// Farben der eingetragenen Fahrtarten, wie sie auch im Band stehen.
    private var kinds: [RoadKind] {
        let found: [RoadKind] = trips.map { RoadKind($0) }
        let order: [RoadKind] = Purpose.allCases.map { RoadKind.booked($0) } + [.open]
        return order.filter { found.contains($0) }
    }
}

/// Runde Auswahl zum Antippen, 44 hoch.
struct WegChip: View {
    let title: String
    var selected = false
    /// Nimmt die ganze Breite ihres Platzes ein.
    var fills = false
    /// Fahrtart: gewählt trägt der Knopf die Farbe, in der die Fahrt danach im Buch steht.
    var purpose: Purpose? = nil
    let action: () -> Void

    private var booked: RoadKind? { selected ? purpose.map { RoadKind.booked($0) } : nil }

    var body: some View {
        let shape = Capsule(style: .continuous)
        Button(action: action) {
            Text(title)
                .font(.custom("SofiaSans-SemiBold", size: 16, relativeTo: .callout))
                .foregroundStyle(booked?.ink ?? (selected ? W.acText : W.fg))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, fills ? 8 : 15)
                .padding(.vertical, 6)
                .frame(maxWidth: fills ? .infinity : nil, minHeight: 44)
                .background(booked?.fill ?? (selected ? W.acTint : W.soft), in: shape)
                .overlay { if selected, booked == nil { shape.strokeBorder(W.ac, lineWidth: 2) } }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }
}

/// Vorschläge zum Antippen unter einem Eingabefeld (Reisezweck, Geschäftspartner). Leer = nichts anzeigen.
struct SuggestionChips: View {
    let items: [String]
    let onPick: (String) -> Void

    var body: some View {
        if !items.isEmpty {
            FlowLayout(spacing: 8) {
                ForEach(items.prefix(4), id: \.self) { item in
                    WegChip(title: item) { onPick(item) }
                        .accessibilityLabel(T("chips.pick.a11y", item))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Alle Teile gleich breit. Meldet als Wunschbreite so viel, dass auch das längste Wort in eine Zeile passt.
private struct EqualRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let widest: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let gaps: CGFloat = spacing * CGFloat(max(subviews.count - 1, 0))
        let width: CGFloat = proposal.width ?? (widest * CGFloat(subviews.count) + gaps)
        let part: CGFloat = max((width - gaps) / CGFloat(max(subviews.count, 1)), 1)
        let height: CGFloat = subviews.map { $0.sizeThatFits(ProposedViewSize(width: part, height: nil)).height }.max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let gaps: CGFloat = spacing * CGFloat(max(subviews.count - 1, 0))
        let part: CGFloat = max((bounds.width - gaps) / CGFloat(max(subviews.count, 1)), 1)
        for (index, view) in subviews.enumerated() {
            let x: CGFloat = bounds.minX + CGFloat(index) * (part + spacing)
            view.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(width: part, height: bounds.height))
        }
    }
}

/// Die drei Fahrtarten: gleich breit nebeneinander, und wo ein Wort nicht passt, umbrechend untereinander.
/// `othersOnly`: nur die nicht gewählten, wenn der Knopf darüber die gewählte schon nennt.
struct PurposePicker: View {
    let selected: Purpose?
    let othersOnly: Bool
    let onPick: (Purpose) -> Void

    init(selected: Purpose?, othersOnly: Bool = false, onPick: @escaping (Purpose) -> Void) {
        self.selected = selected
        self.othersOnly = othersOnly
        self.onPick = onPick
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            EqualRow { chips(fills: true) }
            FlowLayout(spacing: 8) { chips(fills: false) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var shown: [Purpose] {
        othersOnly ? Purpose.allCases.filter { $0 != selected } : Array(Purpose.allCases)
    }

    private func chips(fills: Bool) -> some View {
        ForEach(shown) { purpose in
            WegChip(title: T(purpose.titleKey), selected: purpose == selected, fills: fills, purpose: purpose) { onPick(purpose) }
        }
    }
}

// MARK: - Zeilen

/// Zeile „Bezeichnung … Wert“ ohne Aktion; passt das nicht nebeneinander, untereinander.
struct WegLine: View {
    let title: String
    let value: String

    init(_ title: String, _ value: String) {
        self.title = title
        self.value = value
    }

    var body: some View {
        let label = Text(title).weg(.note).foregroundStyle(W.mute)
        let shown = Text(value).weg(.body).foregroundStyle(W.fg)
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                label.fixedSize()
                Spacer(minLength: 8)
                shown.fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                label
                shown.multilineTextAlignment(.leading)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { WegRule() }
        .accessibilityElement(children: .combine)
    }
}

/// Aussehen einer Zeile: Bezeichnung, Zeile darunter, Wert rechts, Pfeil; bei großer Schrift steht der Wert darunter.
struct WegRowLabel: View {
    let title: String
    var sub: String?
    var value: String = ""
    var mark: RoadKind?
    var arrow = true
    var line = true
    var subInk: Color = W.mute
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacked: Bool = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
        HStack(spacing: 10) {
            if let mark { RoadMark(kind: mark) }
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).weg(.body).foregroundStyle(W.fg)
                    if let sub { Text(sub).weg(.note).foregroundStyle(subInk) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !value.isEmpty {
                    Text(value).weg(.note).foregroundStyle(W.mute)
                        .multilineTextAlignment(stacked ? .leading : .trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if arrow { WegChevron() }
        }
        .padding(.vertical, 9)
        .frame(minHeight: 56)
        .overlay(alignment: .bottom) { if line { WegRule() } }
        .contentShape(Rectangle())
    }
}

/// Antippbare Zeile.
struct WegRow: View {
    private let label: WegRowLabel
    private let action: () -> Void

    init(_ title: String, sub: String? = nil, value: String = "", mark: RoadKind? = nil, arrow: Bool = true, line: Bool = true,
         subInk: Color = W.mute, action: @escaping () -> Void) {
        label = WegRowLabel(title: title, sub: sub, value: value, mark: mark, arrow: arrow, line: line, subInk: subInk)
        self.action = action
    }

    var body: some View {
        Button(action: action) { label }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
    }
}

/// Eine Fahrt als Zeile: Strecke, Tag und Vorschlag, Kilometer.
struct TripRow: View {
    let trip: Trip
    let detail: String
    /// Zweite Zeile („Kundentermin, Meier GmbH“).
    var extra: String?
    var note: String?
    var arrow = true
    var line = true
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        HStack(spacing: 10) {
            layout {
                VStack(alignment: .leading, spacing: 1) {
                    Text(TripText.route(trip)).weg(.bodyStrong).foregroundStyle(W.fg)
                    Text(detail).weg(.note).foregroundStyle(W.mute)
                    if let extra { Text(extra).weg(.note).foregroundStyle(W.mute) }
                    if let note { WegWarning(note).padding(.top, 3) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(TripText.km(trip)).weg(.cellFigure).foregroundStyle(W.fg).fixedSize()
            }
            if arrow { WegChevron() }
        }
        .padding(.vertical, 10)
        .frame(minHeight: 56)
        .overlay(alignment: .bottom) { if line { WegRule() } }
        .contentShape(Rectangle())
    }
}

/// Schalterzeile; der Schalter endet genau an der Trennlinie.
struct WegToggleRow: View {
    let title: String
    var sub: String?
    @Binding var isOn: Bool
    var line = true

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).weg(.body).foregroundStyle(W.fg)
                if let sub { Text(sub).weg(.note).foregroundStyle(W.mute) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(W.ac)
        // Der Systemschalter ragt sonst 2 pt über seinen Rahmen.
        .padding(.trailing, 2)
        .padding(.vertical, 9)
        .frame(minHeight: 56)
        .overlay(alignment: .bottom) { if line { WegRule() } }
    }
}

// MARK: - Felder

/// Feld ohne Kasten: kleine Beschriftung, darunter der Wert, feine Linie. Fehlt eine Pflichtangabe, steht „fehlt“ daneben.
struct WegField<Content: View>: View {
    let title: String
    var missing: Bool
    var line: Bool
    let content: Content

    init(_ title: String, missing: Bool = false, line: Bool = true, @ViewBuilder content: () -> Content) {
        self.title = title
        self.missing = missing
        self.line = line
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).weg(.small).foregroundStyle(W.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            HStack(spacing: 8) {
                content.frame(maxWidth: .infinity, alignment: .leading)
                if missing { MissTag() }
            }
            .frame(minHeight: 32)
        }
        .padding(.top, 9)
        .padding(.bottom, 5)
        .frame(minHeight: 62)
        .overlay(alignment: .bottom) { if line { WegRule() } }
    }
}

/// Eingabezeile eines Felds.
struct WegTextInput: View {
    let title: String
    @Binding var text: String
    var prompt: String = T("classify.field.empty")
    var missing = false

    var body: some View {
        TextField("", text: $text, prompt: Text(prompt).foregroundColor(W.mute), axis: .horizontal)
            .font(W.font(.body))
            .foregroundStyle(W.fg)
            .submitLabel(.done)
            .frame(minHeight: 32)
            .accessibilityLabel(title)
            .accessibilityHint(missing ? T("classify.missing") : "")
    }
}

/// Feld, das ein eigenes Blatt öffnet (Zeit, Tag, Fahrzeug).
struct WegTapField: View {
    let title: String
    let value: String
    var missing = false
    var line = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            WegField(title, missing: missing, line: line) {
                HStack(spacing: 8) {
                    Text(value).weg(.body).foregroundStyle(missing ? W.mute : W.fg)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if !missing { WegChevron() }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(missing ? T("classify.missing") : value)
        .accessibilityAddTraits(.isButton)
    }
}

/// Tachostand als Feld, auf Wunsch mit Kamera (gelesen wird nur auf dem Gerät). `scanHint` = erwarteter Stand.
struct OdometerField: View {
    let title: String
    @Binding var value: Double?
    var missing: Bool
    var scannable: Bool
    var scanHint: Double?
    /// Wird es wahr, bekommt das Feld die Tastatur.
    @Binding var wantsFocus: Bool
    @State private var scanNote: String?
    @FocusState private var typing: Bool

    init(title: String, value: Binding<Double?>, missing: Bool = false, scannable: Bool = false, scanHint: Double? = nil,
         wantsFocus: Binding<Bool> = .constant(false)) {
        self._wantsFocus = wantsFocus
        self.title = title
        self._value = value
        self.missing = missing
        self.scannable = scannable
        self.scanHint = scanHint
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            WegField(title, missing: missing) {
                HStack(spacing: 4) {
                    DigitField(value: $value, prompt: Text(T("classify.field.empty")).foregroundColor(W.mute), grouped: !typing)
                        .font(W.font(.body))
                        .foregroundStyle(W.fg)
                        .focused($typing)
                        .accessibilityLabel(title)
                    if scannable {
                        OdoScanButton(value: $value, hint: scanHint, note: $scanNote, iconOnly: true)
                            .padding(.vertical, -6)
                    }
                }
            }
            if let scanNote { Text(scanNote).wegNote() }
        }
        .onChange(of: wantsFocus) { _, wish in
            guard wish else { return }
            typing = true
            wantsFocus = false
        }
    }
}

/// Zwei Felder nebeneinander, bei großer Schrift untereinander.
struct WegPair<A: View, B: View>: View {
    let first: A
    let second: B
    @Environment(\.dynamicTypeSize) private var typeSize

    init(@ViewBuilder first: () -> A, @ViewBuilder second: () -> B) {
        self.first = first()
        self.second = second()
    }

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        layout {
            first.frame(maxWidth: .infinity, alignment: .leading)
            second.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Kleine Blätter

/// Beginn und Ende einer Fahrt.
struct WhenSheet: View {
    let limits: ClosedRange<Date>
    let onSave: (Date, Date) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var start: Date
    @State private var end: Date

    init(start: Date, end: Date, limits: ClosedRange<Date>, onSave: @escaping (Date, Date) -> Void) {
        self.limits = limits
        self.onSave = onSave
        let first: Date = min(max(start, limits.lowerBound), limits.upperBound)
        _start = State(initialValue: first)
        _end = State(initialValue: min(max(end, first), limits.upperBound))
    }

    var body: some View {
        WegPage(T("editor.when"), onLeave: { dismiss() }) {
            VStack(alignment: .leading, spacing: 0) {
                picker(T("field.start"), $start)
                picker(T("field.end"), $end)
            }
            .wegMargin()
            .padding(.top, 12)
            // Wird der Beginn verschoben, wandert das Ende mit; die Dauer bleibt.
            .onChange(of: start) { old, new in
                let moved: Date = end.addingTimeInterval(new.timeIntervalSince(old))
                end = min(max(moved, new), limits.upperBound)
            }
        } foot: {
            Button(T("classify.gps.take")) {
                onSave(start, max(end, start))
                dismiss()
            }
            .buttonStyle(WegButtonStyle())
        }
        .presentationDetents([.medium, .large])
    }

    private func picker(_ title: String, _ date: Binding<Date>) -> some View {
        DatePicker(selection: date, in: limits, displayedComponents: [.date, .hourAndMinute]) {
            Text(title).weg(.body).foregroundStyle(W.fg)
        }
        .tint(W.ac)
        .environment(\.locale, WegLanguage.locale)
        .frame(minHeight: 62)
        .overlay(alignment: .bottom) { WegRule() }
    }
}

/// Ein Tag, auf Wunsch mit Uhrzeit.
struct DaySheet: View {
    let title: String
    let limits: ClosedRange<Date>
    let withTime: Bool
    let onSave: (Date) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var date: Date

    init(title: String, date: Date, limits: ClosedRange<Date>, withTime: Bool = true, onSave: @escaping (Date) -> Void) {
        self.title = title
        self.limits = limits
        self.withTime = withTime
        self.onSave = onSave
        _date = State(initialValue: min(max(date, limits.lowerBound), limits.upperBound))
    }

    var body: some View {
        WegPage(title, onLeave: { dismiss() }) {
            DatePicker("", selection: $date, in: limits, displayedComponents: withTime ? [.date, .hourAndMinute] : [.date])
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(W.ac)
                .environment(\.locale, WegLanguage.locale)
                .accessibilityLabel(title)
                .padding(.horizontal, 12)
                .padding(.top, 8)
        } foot: {
            Button(T("classify.gps.take")) {
                onSave(date)
                dismiss()
            }
            .buttonStyle(WegButtonStyle())
        }
        .presentationDetents([.large])
    }
}

extension Date {
    /// „Heute, 9:41“, sonst „Mo., 30. Nov., 7:00“.
    var dayAndTime: String { dayWord + ", " + timeShort }
    /// Dasselbe mitten in einer Zeile: „heute, 9:41“.
    var dayAndTimeInside: String { dayWordInside + ", " + timeShort }
}
