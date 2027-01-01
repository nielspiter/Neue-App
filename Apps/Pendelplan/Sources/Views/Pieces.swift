import SwiftUI
import PhotoCore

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
        .environment(\.calendar, TextLanguage.calendar)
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
        // Gregorianisch, auch wenn das iPhone (Region Saudi-Arabien) einen anderen Kalender führt.
        .environment(\.calendar, TextLanguage.calendar)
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
            .font(Style.text(.title2))
            .foregroundStyle(isOn ? Style.ink : Style.quiet)
            .accessibilityHidden(true)
    }
}

/// Auswahlkreis: gefüllter Ring in `ink` = gewählt.
struct RadioMark: View {
    let isOn: Bool
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 24

    var body: some View {
        Circle()
            .strokeBorder(isOn ? Style.ink : Style.quiet, lineWidth: isOn ? side * 0.31 : 1.6)
            .frame(width: side, height: side)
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

/// Inhalt einer Zeile: optional ein Haus, Text, darunter eine Erklärung, rechts ein Wert (bei großer Schrift darunter),
/// am Ende ein Pfeil.
struct RowFace: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String
    var detail: String?
    var value: String?
    var mark: HouseMark?
    var isStrong = false
    var showsArrow = true

    var body: some View {
        let stacked = typeSize >= .xxxLarge
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
        HStack(spacing: 12) {
            if let mark { mark }
            layout {
                words
                if let value {
                    Text(value)
                        .font(Style.number(.body))
                        .foregroundStyle(Style.mute)
                        .multilineTextAlignment(stacked ? .leading : .trailing)
                        .keepsWords(value, width: 290)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            if showsArrow { RowArrow() }
        }
        .padding(.vertical, 8)
        .frame(minHeight: Style.rowHeight)
        .contentShape(Rectangle())
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(text)
                .font(Style.text(.body, weight: isStrong ? .semibold : .regular))
                .foregroundStyle(Style.ink)
                .keepsWords(text, width: 290)
            if let detail {
                Text(detail).font(Style.text(.subheadline)).foregroundStyle(Style.mute)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zeile, die etwas öffnet.
struct ArrowRow: View {
    let text: String
    var detail: String?
    var value: String?
    var mark: HouseMark?
    var isStrong = false
    let action: () -> Void

    var body: some View {
        Button(action: action) { RowFace(text: text, detail: detail, value: value, mark: mark, isStrong: isStrong) }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
    }
}

/// „Allergien eintragen“ mit Plus: So steht eine leere Angabe da, nie als „keine Angabe“.
struct AddRow: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(text)
                    .font(Style.text(.body, weight: .semibold))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .keepsWords(text, width: 290)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "plus").font(Style.text(.body, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(Style.ink)
            .padding(.vertical, 8)
            .frame(minHeight: Style.rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Auswahlzeile mit Kreis.
struct ChoiceRow: View {
    let title: String
    var detail: String?
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            HStack(spacing: 14) {
                RadioMark(isOn: isOn)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Style.text(.body, weight: isOn ? .semibold : .regular))
                        .foregroundStyle(Style.ink)
                        .keepsWords(title, width: 290)
                    if let detail {
                        Text(detail).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 6)
            .frame(minHeight: Style.rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .rowRule()
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Kopf eines Ablaufs: Kreuz oder Zurück als runder Knopf, „2 von 5“ in der Mitte oder, ohne Knopf rechts, am rechten Rand.
struct FlowBar: View {
    enum Leading { case close, back }

    var leading: Leading?
    var title: String = ""
    /// Rechts, z. B. „Später“.
    var trailing: String?
    var onLeading: () -> Void = {}
    var onTrailing: () -> Void = {}

    var body: some View {
        ZStack(alignment: trailing == nil ? .trailing : .center) {
            Text(title)
                .font(Style.number(.subheadline))
                .foregroundStyle(Style.mute)
                .lineLimit(1)
            HStack(spacing: 0) {
                if let leading {
                    RoundButton(symbol: leading == .close ? "xmark" : "chevron.left",
                                label: leading == .close ? T("common.close") : T("common.back"), action: onLeading)
                }
                Spacer(minLength: 0)
                if let trailing { TextButton(trailing, action: onTrailing) }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, Style.gutter)
        .frame(minHeight: Style.tap)
        .background(Style.background)
    }
}

/// „Beispiel“ auf ruhiger Fläche, damit das Muster nie wie ein echter Brief wirkt.
struct SampleTag: View {
    var body: some View {
        Text(T("sample.tag"))
            .font(Style.text(.footnote, weight: .semibold))
            .foregroundStyle(Style.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(Style.soft, in: Capsule())
    }
}

/// Angefangene Eingaben gehen nie durch Wegwischen verloren: Wurde etwas geändert, schließt nur noch „Abbrechen“ oder „Sichern“.
private struct KeepsDraft<Value: Equatable>: ViewModifier {
    let value: Value
    let also: Bool
    @State private var first: Value?

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(also || (first != nil && first != value))
            .onAppear { if first == nil { first = value } }
    }
}

extension View {
    func keepsDraft<Value: Equatable>(_ value: Value, also: Bool = false) -> some View { modifier(KeepsDraft(value: value, also: also)) }
    func undoBar() -> some View { safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() } }
}

/// Unter dem Inhalt: was gerade gelöscht oder beantwortet wurde und „Rückgängig“. Läuft nicht von selbst ab; das Kreuz nimmt es weg.
struct UndoBar: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let offer = store.undoOffer {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                : AnyLayout(HStackLayout(spacing: 12))
            layout {
                Text(offer.text)
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 12) {
                    Button {
                        Haptics.tick()
                        store.undo()
                    } label: {
                        Text(T("undo.action"))
                            .font(Style.text(.body, weight: .semibold))
                            .foregroundStyle(Style.ink)
                            .underline()
                            .frame(minHeight: Style.tap)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Button { store.dismissUndo() } label: {
                        Image(systemName: "xmark")
                            .font(Style.text(.subheadline, weight: .semibold))
                            .foregroundStyle(Style.mute)
                            .frame(width: Style.tap, height: Style.tap)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.close"))
                }
            }
            .padding(.leading, Style.gutter)
            .padding(.trailing, 8)
            .padding(.vertical, 4)
            .background(Style.background)
            .overlay(alignment: .top) { Rectangle().fill(Style.hairline).frame(height: 1) }
            .onAppear { AccessibilityNotification.Announcement("\(offer.text). \(T("undo.action"))").post() }
        }
    }
}

extension View {
    /// Sagt in einem Satz, was nicht ging. Liegt im Hintergrund, damit er neben einem anderen Hinweis derselben Seite erscheint.
    func tellsProblem(_ problem: Binding<String?>) -> some View {
        background {
            Color.clear.alert(problem.wrappedValue ?? "", isPresented: Binding(
                get: { problem.wrappedValue != nil },
                set: { if !$0 { problem.wrappedValue = nil } }
            )) {
                Button(T("common.ok"), role: .cancel) {}
            }
        }
    }
}
