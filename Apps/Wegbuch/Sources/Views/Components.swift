import SwiftUI
import PhotoCore

/// Text der Frist („noch 3 Tage“, „läuft heute ab“ …).
enum DueText {
    static func short(_ days: Int) -> String {
        if days < 0 { return T("due.over") }
        if days == 0 { return T("due.today") }
        return days == 1 ? T("due.one") : T("due.days", days)
    }

    /// Frist als Wort: „Heute“, „Morgen“, „in 3 Tagen“, „Überfällig“.
    static func word(_ days: Int) -> String {
        if days < 0 { return T("due.word.over") }
        if days == 0 { return T("due.word.today") }
        return days == 1 ? T("due.word.tomorrow") : T("due.word.days", days)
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
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(W.ac2, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
    }
}

/// Vermerke an einer Fahrt: nach Frist, unvollständig, Tacho passt nicht. Untereinander, damit nichts abschneidet.
struct TripFlags: View {
    let trip: Trip
    /// Anfangsstand liegt unter dem Ende einer früheren Fahrt (`Rules.odoConflicts`).
    var conflict = false

    var body: some View {
        if !trip.deleted {
            if Rules.classifiedLate(trip) { Text(T("trip.late")).weg(.note).foregroundStyle(W.mute) }
            if conflict { WegWarning(T("trip.conflict")) }
            if trip.purpose != nil && !Rules.missing(trip).isEmpty { WegWarning(T("trip.incomplete")) }
        }
    }
}

/// Texte rund um eine Fahrt.
enum TripText {
    static func route(_ trip: Trip) -> String {
        let parts = [trip.from, trip.to].filter { !$0.trimmed.isEmpty }
        // Der Pfeil bleibt beim Ziel, nie allein am Zeilenende.
        return parts.isEmpty ? T("trip.noRoute") : parts.joined(separator: " →\u{00A0}")
    }

    static func when(_ trip: Trip) -> String {
        "\(trip.start.dayShort) · \(trip.start.timeShort)–\(trip.end.timeShort)"
    }

    /// „24 km“, ohne bekannte Strecke „–“.
    static func km(_ trip: Trip) -> String {
        trip.distance > 0 ? trip.distance.kmShort + "\u{00A0}" + T("unit.km") : "–"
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
    @Environment(\.dynamicTypeSize) private var typeSize

    init(title: String, value: Binding<Double?>, scannable: Bool = false, scanHint: Double? = nil) {
        self.title = title
        self._value = value
        self.scannable = scannable
        self.scanHint = scanHint
    }

    var body: some View {
        let stacked: Bool = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 8))
        VStack(alignment: .leading, spacing: 2) {
            layout {
                Text(title).weg(.body)
                    .fixedSize(horizontal: false, vertical: true)
                if !stacked { Spacer(minLength: 8) }
                HStack(spacing: 8) {
                    DigitField(value: $value)
                        .multilineTextAlignment(stacked ? .leading : .trailing)
                        .font(W.font(.figure).monospacedDigit())
                        .minimumScaleFactor(0.6)
                        .frame(minWidth: 80, maxWidth: stacked ? .infinity : 160)
                        .accessibilityLabel(title)
                    Text(T("unit.km")).weg(.note).foregroundStyle(W.mute)
                        .accessibilityHidden(true)
                    if scannable {
                        OdoScanButton(value: $value, hint: scanHint, note: $scanNote, iconOnly: true)
                    }
                }
            }
            if let scanNote {
                Text(scanNote).weg(.note).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Eingabe eines Tachostands am Zählwerk: Beim Tippen drehen sich die Walzen mit.
struct OdoEntry: View {
    @Binding var value: Double?
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            OdoCounter(value: value)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(caption).weg(.label).foregroundStyle(W.mute)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    DigitField(value: $value, prompt: Text(T("setup.odo.prompt")))
                        .font(W.font(.rowTitle).monospacedDigit())
                        .foregroundStyle(W.fg)
                        .accessibilityLabel(caption)
                    Text(T("unit.km")).weg(.body).foregroundStyle(W.mute)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
            }
        }
        .padding(.vertical, 8)
    }
}

/// Leiste „3 eingeordnet · Rückgängig“ (5 Sekunden, `PendingSorts`). Die Linie unten läuft in dieser Zeit ab. Beim
/// Aufrufer mit `.id(…)` an den Beginn der Frist binden, damit sie bei jeder neuen Einordnung neu startet.
struct UndoBar: View {
    let count: Int
    let onUndo: () -> Void
    @State private var elapsed = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: W.radius, style: .continuous)
        Button(action: onUndo) {
            HStack(spacing: 8) {
                Text(TN("undo.sorted", count)).weg(.bodyStrong).foregroundStyle(W.ac)
                Spacer(minLength: 8)
                Text(T("undo.action")).weg(.bodyStrong).underline().foregroundStyle(W.ac)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(W.acTint)
            .overlay(alignment: .bottomLeading) {
                Rectangle()
                    .fill(W.ac)
                    .frame(height: 3)
                    .scaleEffect(x: elapsed ? 0.001 : 1, y: 1, anchor: .leading)
            }
            .clipShape(shape)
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

/// Vorschläge zum Antippen unter einem Eingabefeld (Anlass, Geschäftspartner). Leer = nichts anzeigen.
struct SuggestionChips: View {
    let items: [String]
    let onPick: (String) -> Void

    var body: some View {
        if !items.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items, id: \.self) { item in
                        Button { onPick(item) } label: {
                            Text(item).weg(.noteStrong).lineLimit(1).foregroundStyle(W.fg)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(W.soft, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("chips.pick.a11y", item))
                    }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }
}

/// Die drei Zwecke nebeneinander, bei großer Schrift untereinander. Der Vorschlag ist blau umrandet, der gewählte
/// Zweck (nur beim Einordnen) blau gefüllt.
struct PurposePicker: View {
    let highlighted: Purpose
    var filled = false
    let onPick: (Purpose) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        layout {
            ForEach(Purpose.allCases) { purpose in option(purpose) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func option(_ purpose: Purpose) -> some View {
        let isOn: Bool = purpose == highlighted
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        let ink: Color = isOn ? (filled ? W.onAc : W.ac) : W.fg
        let fill: Color = isOn ? (filled ? W.ac : W.acTint) : Color.clear
        return Button { onPick(purpose) } label: {
            Text(T(purpose.titleKey))
                .font(.custom("SofiaSans-Bold", size: 16, relativeTo: .callout))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
                .foregroundStyle(ink)
                .padding(.horizontal, 6)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 48, maxHeight: .infinity)
                .background(fill, in: shape)
                .overlay(shape.strokeBorder(isOn ? W.ac : W.stroke, lineWidth: isOn ? 2 : 1))
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn && filled ? [.isSelected] : [])
        .accessibilityValue(isOn && !filled ? T("classify.purpose.a11y", T(purpose.titleKey)) : "")
    }
}

/// Zeile „Bezeichnung … Wert“; passt das nicht nebeneinander, untereinander.
struct WegLine: View {
    let title: String
    let value: String

    init(_ title: String, _ value: String) {
        self.title = title
        self.value = value
    }

    var body: some View {
        let label = Text(title).weg(.body).foregroundStyle(W.mute)
        let shown = Text(value).weg(.bodyStrong).foregroundStyle(W.fg)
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
        .padding(.vertical, 11)
        .overlay(alignment: .bottom) { WegRule() }
        .accessibilityElement(children: .combine)
    }
}

/// Zeile in Listen: Bezeichnung links, Wert rechts, Pfeil; bei großer Schrift untereinander.
struct WegValueRow: View {
    let title: String
    let value: String
    var arrow = true
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ title: String, _ value: String, arrow: Bool = true, action: @escaping () -> Void) {
        self.title = title
        self.value = value
        self.arrow = arrow
        self.action = action
    }

    var body: some View {
        let stacked: Bool = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        Button(action: action) {
            HStack(spacing: 8) {
                layout {
                    Text(title).foregroundStyle(W.fg)
                        .multilineTextAlignment(.leading)
                        .layoutPriority(1)
                    if !stacked { Spacer(minLength: 0) }
                    if !value.isEmpty {
                        Text(value).foregroundStyle(W.mute)
                            .multilineTextAlignment(stacked ? .leading : .trailing)
                    }
                }
                .weg(.body)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if arrow { WegChevron() }
            }
            .frame(minHeight: 30)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}
