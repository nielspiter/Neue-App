import SwiftUI
import PhotoCore

/// Datum und Zahlen in der gewählten Sprache.
enum Fmt {
    private static func formatter(_ template: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = LichtLanguage.locale
        f.setLocalizedDateFormatFromTemplate(template)
        return f
    }

    /// "3.11." / "11/3"
    static func dayMonth(_ date: Date) -> String { formatter("dM").string(from: date) }
    /// "12. Okt.", ohne Umbruch zwischen Tag und Monat
    static func dayMonthShort(_ date: Date) -> String { glued(formatter("dMMM").string(from: date)) }
    /// "12. Oktober"
    static func dayMonthLong(_ date: Date) -> String { glued(formatter("dMMMM").string(from: date)) }
    /// "Montag, 12. Okt.", in früheren Jahren mit Jahr
    static func weekday(_ date: Date, now: Date = .now) -> String {
        let sameYear = Calendar.current.isDate(date, equalTo: now, toGranularity: .year)
        let text = formatter(sameYear ? "EEEEdMMM" : "EEEEdMMMy").string(from: date)
        return text.prefix(1).uppercased() + text.dropFirst()
    }
    private static func glued(_ text: String) -> String { text.replacingOccurrences(of: " ", with: "\u{00A0}") }
    /// "Dezember 2026"
    static func monthYear(_ date: Date) -> String { formatter("MMMMyyyy").string(from: date) }
    /// "Dezember"
    static func month(_ date: Date) -> String { formatter("MMMM").string(from: date) }
    /// "Dez."
    static func monthShort(_ date: Date) -> String { formatter("MMM").string(from: date) }
    /// "9:40"
    static func time(_ date: Date) -> String { formatter("Hm").string(from: date) }
    /// "14.12., 10:02"
    static func dayTime(_ date: Date) -> String { dayMonth(date) + ", " + time(date) }

    static func number(_ n: Int) -> String {
        let f = NumberFormatter()
        f.locale = LichtLanguage.locale
        f.numberStyle = .decimal
        return f.string(from: NSNumber(value: n)) ?? "\(n)"
    }

    static func bytes(_ b: Int64) -> String { ByteFormat.string(b) }

    /// Größe zum Anzeigen: gemessen ohne, geschätzt immer mit „ca.“.
    static func size(_ sum: ByteSum) -> String { sum.isEstimate ? T("size.approx", bytes(sum.bytes)) : bytes(sum.bytes) }
    static func size(_ items: [LibItem]) -> String { size(ByteSum(items)) }
    static func size(_ item: LibItem) -> String { size(ByteSum(bytes: item.bytes, isEstimate: item.isEstimate)) }

    /// "9:40", an anderen Tagen "14.12., 10:02"
    static func stamp(_ date: Date) -> String { Calendar.current.isDateInToday(date) ? time(date) : dayTime(date) }
}

extension ScreenshotKind {
    var title: String { T("kind.\(rawValue)") }
}

extension ShotReason {
    var label: String { T("reason.\(rawValue)") }
}

extension AreaKind {
    var title: String { T("area.\(rawValue)") }
}

extension ExpiredShot {
    /// Grund in einem Satz: „Flug am 3.11. – vorbei“.
    var reasonText: String {
        // Nur das Datum zeigen, das im Bild steht, nie eines mit zugerechneten Tagen.
        let day = Fmt.dayMonth(readDate ?? expiresOn)
        if kind == .oneTimeCode { return T("why.oneTimeCode") }
        if !dateFromText { return T("why.estimated") }
        // Nur Bordkarten und Tickets können sicher sein (`SureRule`). Alles andere sagt, was im Bild steht, ohne „vorbei“ zu behaupten.
        guard isSure else { return T("why.unsure", day) }
        switch kind {
        case .boardingPass: return T("why.boardingPass", day)
        case .ticket: return T("why.ticket", day)
        default: return T("why.unsure", day)
        }
    }

    var displayTitle: String { headline.isEmpty ? kind.title : headline }
}

/// Texte mit Anzahl: Bei genau einem gilt der eigene Wortlaut „….one“ („1 Bild“ statt „1 Bilder und Videos“).
func TCount(_ key: String, _ n: Int) -> String { String(format: T(n == 1 ? key + ".one" : key), locale: LichtLanguage.locale, arguments: [n]) }

/// Fuß jeder Auswahl in einer Zeile: links der Betrag mit doppelter Linie und die Anzahl, rechts der Löschknopf.
struct DeleteFoot: View {
    let items: [LibItem]
    var title: String? = nil
    let busy: Bool
    let action: () -> Void

    var body: some View {
        SumFoot(value: items.isEmpty ? ByteFormat.zero() : Fmt.size(items),
                title: title ?? (items.isEmpty ? T("bar.none") : T("total.selected", items.count))) {
            DeleteButton(count: items.count, busy: busy, action: action)
        }
    }
}

/// Der eine Löschknopf: „5 löschen“.
struct DeleteButton: View {
    let count: Int
    let busy: Bool
    var kind: LButtonStyle.Kind = .filled
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(count == 0 ? T("action.delete") : T("delete.n", Fmt.number(count))).lineLimit(1)
        }
        .buttonStyle(LButtonStyle(kind: kind))
        .disabled(count == 0 || busy)
        .accessibilityIdentifier("bar.delete")
    }
}

/// Was nach dem Löschen kommt; steht am Ende jeder Liste, nicht im Weg.
struct AfterNote: View {
    var body: some View {
        Text(T("expired.hint")).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
    }
}

/// Eine Geste überall: Antippen wählt, Halten vergrößert.
private struct PickGesture: ViewModifier {
    let on: Bool
    let tap: () -> Void
    let hold: () -> Void

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture(perform: tap)
            .onLongPressGesture(minimumDuration: 0.35, perform: hold)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { tap() }
            .accessibilityAction(named: Text(T("viewer.open"))) { hold() }
    }
}

extension View {
    func pick(on: Bool, tap: @escaping () -> Void, hold: @escaping () -> Void) -> some View {
        modifier(PickGesture(on: on, tap: tap, hold: hold))
    }

    /// Kann weg: blass und fast ohne Farbe, das Bleibende daneben voll.
    func fadedAway(_ away: Bool) -> some View { saturation(away ? 0.25 : 1).opacity(away ? 0.55 : 1) }
}

/// Zeigt die Bilanz- und Limit-Blätter (je Darstellungsebene einmal, damit sie auch über dem Durchgang erscheinen).
struct LichtSheets: ViewModifier {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    let active: Bool

    func body(content: Content) -> some View {
        content
            .sheet(item: Binding(get: { active ? store.lastDeletion : nil }, set: { store.lastDeletion = $0 })) { result in
                BalanceView(result: result)
                    .environment(store)
                    .environment(core)
            }
            .sheet(isPresented: Binding(get: { active && store.limitReached }, set: { store.limitReached = $0 })) {
                LimitSheet()
                    .environment(store)
                    .environment(core)
            }
            .saldoDialog(Binding(get: { active && store.deleteFailed }, set: { store.deleteFailed = $0 }),
                         title: T("delete.failed.title"), message: T("delete.failed.body"))
            .saldoDialog(Binding(get: { active && store.libraryChanged }, set: { store.libraryChanged = $0 }),
                         title: T("delete.changed.title"), message: T("delete.changed.body"))
            .sheet(item: Binding(get: { active ? store.wipe : nil }, set: { store.wipe = $0 })) { warning in
                SaldoDialog(title: T("wipe.title"), message: T("wipe.body", warning.keep.count),
                            pictures: warning.items.filter { warning.keep.contains($0.id) }, choices: [
                                DialogChoice(title: T("wipe.keepOne"), kind: .filled) { answer(warning, keepOne: true) },
                                DialogChoice(title: T("wipe.all"), kind: .danger) { answer(warning, keepOne: false) },
                                DialogChoice(title: T("action.cancel"), kind: .outline) {}
                            ])
            }
    }
}

extension View {
    func lichtSheets(active: Bool) -> some View { modifier(LichtSheets(active: active)) }
}

extension LichtSheets {
    private func answer(_ warning: WipeWarning, keepOne: Bool) {
        Task {
            // Erst das Blatt schließen, dann fragt iOS nach.
            try? await Task.sleep(nanoseconds: 700_000_000)
            if await store.resolveWipe(warning, keepOne: keepOne) { core.notePositiveMoment() }
        }
    }
}

/// Gemeinsames Löschen aus allen Ansichten: Abo-Stand holen, löschen, Fehler melden.
@MainActor
func deleteItems(_ items: [LibItem], area: AreaKind?, store: LibraryStore, core: CoreServices) async -> Bool {
    let ok = await store.delete(items, area: area, premium: core.purchases.hasAccess)
    if ok { core.notePositiveMoment() }
    return ok
}
