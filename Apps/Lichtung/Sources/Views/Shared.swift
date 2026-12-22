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

    /// Gruppe in der Liste „Abgelaufen“.
    var group: ExpiredGroup {
        switch self {
        case .boardingPass, .reservation: return .travel
        case .parcelCode: return .parcels
        case .ticket, .voucher: return .tickets
        case .oneTimeCode, .other: return .codes
        }
    }
}

enum ExpiredGroup: String, CaseIterable, Identifiable {
    case travel, parcels, tickets, codes
    var id: String { rawValue }
    var title: String { T("group.\(rawValue)") }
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
        if !dateFromText && kind != .oneTimeCode { return T("why.estimated", kind.title) }
        if dateFromText && !isSure { return T("why.unsure", day) }
        switch kind {
        case .boardingPass: return T("why.boardingPass", day)
        case .parcelCode: return T("why.parcelCode", day)
        case .ticket: return T("why.ticket", day)
        case .reservation: return T("why.reservation", day)
        case .voucher: return T("why.voucher", day)
        case .oneTimeCode: return T("why.oneTimeCode")
        case .other: return T("why.other", day)
        }
    }

    var displayTitle: String { headline.isEmpty ? kind.title : headline }

    /// Woher die Einschätzung kommt: gelesenes Datum, unsicher gelesenes Datum oder gar kein Datum.
    var sourceText: String {
        let key = isSure ? "expired.source.text" : (dateFromText ? "expired.source.guess" : "expired.source.none")
        return T(key, Fmt.size(item))
    }
}

/// Seitenkopf: kleine Zeile in Versalien und große Überschrift.
struct PageHead: View {
    let kicker: String?
    let title: String
    var detail: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let kicker { Text(kicker).lFont(.label).foregroundStyle(LStyle.mute) }
            Text(title).lFont(.head(28)).foregroundStyle(LStyle.fg)
                .accessibilityAddTraits(.isHeader)
            if let detail { Text(detail).textRole(.note).foregroundStyle(LStyle.mute) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Hinweis, solange die Mediathek gelesen wird.
struct ScanningCard: View {
    @Environment(LibraryStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("scan.running")).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
            LengthBar(fraction: store.progress, color: LStyle.ac, height: 6)
            Text(T("scan.running.detail")).textRole(.note).foregroundStyle(LStyle.mute)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .lCard()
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

/// Titel der Löschleiste: „5 gewählt · 8,5 MB“ oder „Nichts gewählt“.
func selectionTitle(_ chosen: [LibItem]) -> String {
    chosen.isEmpty ? T("bar.none") : T("bar.selected", chosen.count, Fmt.size(chosen))
}

/// Gemeinsames Löschen aus allen Ansichten: Abo-Stand holen, löschen, Fehler melden.
@MainActor
func deleteItems(_ items: [LibItem], area: AreaKind?, store: LibraryStore, core: CoreServices) async -> Bool {
    let ok = await store.delete(items, area: area, premium: core.purchases.hasAccess)
    if ok { core.notePositiveMoment() }
    return ok
}
