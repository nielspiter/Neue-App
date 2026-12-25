import SwiftUI
import PhotoCore

/// Abschnitte eines Zeitraums auf die Minute genau (Übergabe mitten am Tag). Die Häuserzeile rechnet in ganzen Nächten.
enum BandCanvas {
    struct Segment: Equatable {
        let role: ParentRole
        /// In Tagesspalten, mit Bruchteil bis zur Übergabezeit.
        let start: CGFloat
        let end: CGFloat
    }

    /// Anteil des Tages bis zu einer Uhrzeit (0 … 1).
    static func fraction(_ minutes: Int) -> CGFloat {
        CGFloat(min(max(minutes, 0), 24 * 60)) / CGFloat(24 * 60)
    }

    /// Abschnitte des Bandes. Beginnt der Zeitraum an einem Übergabetag, steht vorn noch das vorige Zuhause.
    static func segments(_ calculator: PlanCalculator, _ range: DayRange) -> [Segment] {
        let changes = calculator.changeovers(in: range)
        var result: [Segment] = []
        var role = changes.first?.from ?? calculator.caretaker(on: range.start)
        var begin: CGFloat = 0
        for change in changes {
            let x = CGFloat(range.start.days(until: change.day)) + fraction(change.minutes)
            if x > begin { result.append(Segment(role: role, start: begin, end: x)) }
            role = change.to
            begin = x
        }
        result.append(Segment(role: role, start: begin, end: CGFloat(range.count)))
        return result
    }
}

/// Vorschau im Assistenten: 14 Tage als Häuserzeile mit Fenstern, erster und letzter Tag darunter.
struct PreviewBand: View {
    let calculator: PlanCalculator
    let range: DayRange
    let otherName: String

    var body: some View {
        VStack(spacing: 6) {
            RangeBand(calculator: calculator, range: range, height: 96,
                      names: ParentNames(me: T("bar.me"), other: otherName), showsWindows: true)
            HStack {
                Text(Fmt.dayShort(range.start))
                Spacer(minLength: 8)
                Text(Fmt.dayShort(range.end))
            }
            .font(Style.text(.footnote))
            .foregroundStyle(Style.mute)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(calculator.changeovers(in: range)
            .map { T("today.bar.change", Fmt.dayShort($0.day), Fmt.time($0.minutes)) }.joined(separator: ", "))
    }
}

/// Öffnet die Bezahlseite als Vollbild, auch aus einem Blatt heraus. Es gibt nur diese eine Bezahlseite.
struct PlusPagePresenter: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $isPresented) {
            PlusView { isPresented = false }
                .environment(core)
                .environment(store)
        }
    }
}

extension View {
    func plusPage(isPresented: Binding<Bool>) -> some View { modifier(PlusPagePresenter(isPresented: isPresented)) }
}

/// Eingabe einer Uhrzeit als Minuten nach Mitternacht.
struct MinutesPicker: View {
    let title: String
    @Binding var minutes: Int

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { CivilDay(2000, 1, 1).date(minutes: minutes) },
            set: { date in
                let parts = CivilDay.calendar.dateComponents([.hour, .minute], from: date)
                minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
            }
        ), displayedComponents: .hourAndMinute)
    }
}

/// Eingabe eines Tages.
struct DayPicker: View {
    let title: String
    @Binding var day: CivilDay

    var body: some View {
        DatePicker(title, selection: Binding(
            get: { day.date(minutes: 12 * 60) },
            set: { day = CivilDay($0) }
        ), displayedComponents: .date)
    }
}

/// Schalter „ich / der andere Elternteil“.
struct ParentPicker: View {
    @Environment(DataStore.self) private var store
    let title: String
    @Binding var role: ParentRole

    var body: some View {
        Picker(title, selection: $role) {
            ForEach(ParentRole.allCases, id: \.self) { role in
                Text(store.name(role)).tag(role)
            }
        }
    }
}

/// Haken einer Liste: leeres oder dunkles Feld, wächst mit der Schrift.
struct CheckMark: View {
    let isOn: Bool

    var body: some View {
        Image(systemName: isOn ? "checkmark.square.fill" : "square")
            .font(Style.text(.title3))
            .foregroundStyle(isOn ? Style.ink : Style.mute)
            .accessibilityHidden(true)
    }
}

/// Pfeil am Ende einer antippbaren Zeile; wächst mit der Schrift.
struct RowArrow: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(Style.text(.footnote, weight: .semibold))
            .foregroundStyle(Style.mute)
            .accessibilityHidden(true)
    }
}

/// Inhalt einer Zeile: Text, darunter eine Erklärung, rechts ein Wert (bei großer Schrift darunter), am Ende ein Pfeil.
struct RowFace: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String
    var detail: String?
    var value: String?
    var showsArrow = true

    var body: some View {
        let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(spacing: 10))
        HStack(spacing: 10) {
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(text).font(Style.text(.body)).foregroundStyle(Style.ink)
                    if let detail {
                        Text(detail).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if let value {
                    Text(value)
                        .font(Style.text(.subheadline))
                        .foregroundStyle(Style.mute)
                        .multilineTextAlignment(typeSize >= .xxxLarge ? .leading : .trailing)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            if showsArrow { RowArrow() }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }
}

/// Zeile mit Text und Pfeil, die etwas öffnet.
struct ArrowRow: View {
    let text: String
    var detail: String?
    var value: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) { RowFace(text: text, detail: detail, value: value) }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
    }
}

/// Titel eines Reiters: überall 34 pt, links, auf gleicher Höhe.
struct ScreenTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Style.hero)
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}
