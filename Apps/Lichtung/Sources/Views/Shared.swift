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
    /// "12. Okt."
    static func dayMonthShort(_ date: Date) -> String { formatter("dMMM").string(from: date) }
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

/// Summe der Auswahl über der Abrisskante: „5 gewählt“, Hinweis mit Erklärung, Betrag mit doppelter Linie.
struct SelectionTotal: View {
    let items: [LibItem]
    var title: String? = nil
    var note: String? = nil
    var onInfo: (() -> Void)? = nil

    var body: some View {
        TotalRow(title: title ?? (items.isEmpty ? T("bar.none") : T("total.selected", items.count)),
                 value: items.isEmpty ? ByteFormat.zero() : Fmt.size(items), note: note, action: onInfo)
    }
}

/// Der eine Löschknopf unter der Abrisskante: „5 löschen …“. Die Punkte heißen: iOS fragt noch einmal.
struct DeleteButton: View {
    let count: Int
    let busy: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(count == 0 ? T("action.delete") : T("delete.n", Fmt.number(count))).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
        }
        .buttonStyle(LButtonStyle())
        .disabled(count == 0 || busy)
        .accessibilityIdentifier("bar.delete")
    }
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
            .alert(T("delete.failed.title"), isPresented: Binding(get: { active && store.deleteFailed }, set: { store.deleteFailed = $0 })) {
                Button(T("action.ok"), role: .cancel) {}
            } message: {
                Text(T("delete.failed.body"))
            }
            .alert(T("delete.changed.title"), isPresented: Binding(get: { active && store.libraryChanged }, set: { store.libraryChanged = $0 })) {
                Button(T("action.ok"), role: .cancel) {}
            } message: {
                Text(T("delete.changed.body"))
            }
            .alert(T("wipe.title"), isPresented: Binding(get: { active && store.wipe != nil }, set: { if !$0 { store.wipe = nil } })) {
                // Der Alarm leert `wipe` beim Schließen, darum hier festhalten.
                if let warning = store.wipe {
                    Button(T("wipe.keepOne")) { answer(warning, keepOne: true) }
                    Button(T("wipe.all"), role: .destructive) { answer(warning, keepOne: false) }
                    Button(T("action.cancel"), role: .cancel) {}
                }
            } message: {
                Text(T("wipe.body", store.wipe?.keep.count ?? 0))
            }
    }
}

extension View {
    func lichtSheets(active: Bool) -> some View { modifier(LichtSheets(active: active)) }
}

extension LichtSheets {
    private func answer(_ warning: WipeWarning, keepOne: Bool) {
        Task {
            // Erst den Alarm schließen, dann fragt iOS nach.
            try? await Task.sleep(nanoseconds: 400_000_000)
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
