import SwiftUI
import PhotoCore

/// Die Uhr der Ansichten: in den Beispieldaten der 14. Dezember 2026, sonst jetzt. So passen Monat, „heute“ und Abbuchungstag auf
/// jedem Bildschirmfoto zusammen.
enum LichtClock {
    static var now: Date { DemoLibrary.isOn ? DemoLibrary.today : CoreClock.now }
}

/// Datum und Zahlen in der gewählten Sprache.
enum Fmt {
    /// Führt das iPhone einen anderen Kalender (Region Saudi-Arabien oder Thailand), stünden sonst fremde Monate und Jahre da, während die App
    /// gregorianisch zählt.
    static func gregorian(_ locale: Locale) -> Locale {
        guard locale.calendar.identifier != .gregorian else { return locale }
        var parts = Locale.Components(locale: locale)
        parts.calendar = .gregorian
        return Locale(components: parts)
    }

    private static func formatter(_ template: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = gregorian(LichtLanguage.locale)
        f.calendar = TextLanguage.calendar
        f.setLocalizedDateFormatFromTemplate(template)
        return f
    }

    /// "3.11." / "11/3"
    static func dayMonth(_ date: Date) -> String { formatter("dM").string(from: date) }
    /// "12. Okt.", ohne Umbruch zwischen Tag und Monat
    static func dayMonthShort(_ date: Date) -> String { glued(formatter("dMMM").string(from: date)) }
    /// "12. Oktober"
    static func dayMonthLong(_ date: Date) -> String { glued(formatter("dMMMM").string(from: date)) }
    /// "12. Oktober", in früheren Jahren mit Jahr
    static func day(_ date: Date, now: Date = LichtClock.now) -> String {
        isSameYear(date, now) ? dayMonthLong(date) : glued(formatter("dMMMMy").string(from: date))
    }
    /// "Montag, 12. Okt.", in früheren Jahren mit Jahr. Umbrochen wird höchstens nach dem Wochentag.
    static func weekday(_ date: Date, now: Date = LichtClock.now) -> String { weekday(date, "EEEE", now) }
    /// "Mo., 12. Okt."
    static func weekdayShort(_ date: Date, now: Date = LichtClock.now) -> String { weekday(date, "EEE", now) }

    private static func weekday(_ date: Date, _ name: String, _ now: Date) -> String {
        let text = formatter(name + (isSameYear(date, now) ? "dMMM" : "dMMMy")).string(from: date)
        let whole = text.prefix(1).uppercased() + String(text.dropFirst())
        guard let comma = whole.range(of: ", ") else { return whole }
        return String(whole[..<comma.upperBound]) + glued(String(whole[comma.upperBound...]))
    }
    private static func isSameYear(_ a: Date, _ b: Date) -> Bool { TextLanguage.calendar.isDate(a, equalTo: b, toGranularity: .year) }
    private static func glued(_ text: String) -> String { text.replacingOccurrences(of: " ", with: "\u{00A0}") }
    /// "Dezember 2026"
    static func monthYear(_ date: Date) -> String { formatter("MMMMyyyy").string(from: date) }
    /// "Dezember"; allein stehend, darum im Polnischen im Nominativ
    static func month(_ date: Date) -> String { formatter("LLLL").string(from: date) }
    /// „gelöscht seit September“, in früheren Jahren mit Jahr
    static func since(_ date: Date, now: Date = LichtClock.now) -> String { isSameYear(date, now) ? month(date) : monthYear(date) }
    /// "Dez."
    static func monthShort(_ date: Date) -> String { formatter("LLL").string(from: date) }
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
    static func stamp(_ date: Date) -> String {
        Calendar.current.isDate(date, inSameDayAs: LichtClock.now) ? time(date) : dayTime(date)
    }
}

extension ScreenshotKind {
    var title: String { T("kind.\(rawValue)") }
}

extension ShotReason {
    var label: String { T("reason.\(rawValue)") }
    /// Der Rest von „Bleibt …“ unter dem bleibenden Bild: „als schärfstes Bild“.
    var keeps: String { T("keeps.\(rawValue)") }
}

extension AreaKind {
    var title: String { T("area.\(rawValue)") }

    /// Neue Gestaltung: „Abgelaufen“ allein ließ offen, was; dort steht, was darin gesammelt ist.
    func name(isClear: Bool) -> String { isClear && self == .expired ? T("area.expired.clear") : title }
}

extension ExpiredShot {
    /// Nur das Datum, das im Bild steht, nie eines mit zugerechneten Tagen.
    private var day: String { Fmt.dayMonth(readDate ?? expiresOn) }

    /// Grund in einem Satz, für den Durchgang: „Flug am 3.12., vorbei“.
    var reasonText: String {
        if kind == .oneTimeCode { return T("why.oneTimeCode") }
        // Nur Bordkarten und Tickets können sicher sein (`SureRule`). Alles andere sagt, was im Bild steht, ohne „vorbei“ zu behaupten.
        guard dateFromText, isSure else { return shortReason }
        switch kind {
        case .boardingPass: return T("why.boardingPass", day)
        case .ticket: return T("why.ticket", day)
        default: return shortReason
        }
    }

    /// Dasselbe unter dem Bild, wo die Überschrift „Sicher vorbei“ schon alles sagt: „Flug am 3.12.“
    var shortReason: String {
        guard dateFromText else { return T("why.estimated") }
        guard isSure else { return T("why.unsure", day) }
        switch kind {
        case .boardingPass: return T("why.short.boardingPass", day)
        case .ticket: return T("why.short.ticket", day)
        default: return T("why.unsure", day)
        }
    }

    var displayTitle: String { headline.isEmpty ? kind.title : headline }
}

/// Texte mit Anzahl: Bei genau einem gilt der eigene Wortlaut „….one“ („1 Bild“ statt „1 Bilder und Videos“).
func TCount(_ key: String, _ n: Int) -> String { String(format: T(n == 1 ? key + ".one" : key), locale: LichtLanguage.locale, arguments: [n]) }

/// Fuß einer Auswahl: links der Betrag, rechts der Löschknopf mit Anzahl. Steht der Betrag schon auf der Seite, bleibt nur der Knopf.
struct DeleteFoot: View {
    let items: [LibItem]
    var showsAmount = true
    let busy: Bool
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if showsAmount, !items.isEmpty {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 16))
            layout {
                Text(Fmt.size(items)).lFont(.amount).foregroundStyle(LStyle.fg).lineLimit(1).minimumScaleFactor(0.6)
                    .frame(minWidth: 112, alignment: .leading)
                DeleteButton(count: items.count, busy: busy, action: action)
            }
        } else {
            DeleteButton(count: items.count, busy: busy, action: action)
        }
    }
}

/// Der eine Löschknopf: Papierkorb und „5 löschen“.
struct DeleteButton: View {
    let count: Int
    let busy: Bool
    var id = "bar.delete"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: "trash").accessibilityHidden(true)
                Text(count == 0 ? T("bar.none") : T("delete.n", Fmt.number(count))).lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(LButtonStyle(kind: .delete))
        .disabled(count == 0 || busy)
        .accessibilityIdentifier(id)
    }
}

/// Was nach dem Löschen kommt; steht am Ende jeder Liste, nicht im Weg.
struct AfterNote: View {
    var body: some View { Hint(T("expired.hint")).padding(.top, 20) }
}

/// Nebentext in Grau, bricht um.
struct Hint: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).lFont(.small).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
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
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { tap() }
            .accessibilityAction(named: Text(T("viewer.open"))) { hold() }
    }
}

extension View {
    /// `label` danach mit `accessibilityLabel` setzen: Was im Bild steht, liest VoiceOver sonst nicht.
    func pick(on: Bool, tap: @escaping () -> Void, hold: @escaping () -> Void) -> some View {
        modifier(PickGesture(on: on, tap: tap, hold: hold))
    }
}

/// Zeigt „Gelöscht“, das Limit-Blatt und die Meldungen (je Darstellungsebene einmal, damit sie auch über dem Durchgang erscheinen).
struct LichtSheets: ViewModifier {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    let active: Bool

    func body(content: Content) -> some View {
        content
            .fullScreenCover(item: Binding(get: { active ? store.lastDeletion : nil }, set: { store.lastDeletion = $0 })) { result in
                BalanceView(result: result)
                    .environment(store)
                    .environment(core)
            }
            .sheet(isPresented: Binding(get: { active && store.limitReached }, set: { store.limitReached = $0 })) {
                LimitSheet()
                    .shotReady(.limit)
                    .environment(store)
                    .environment(core)
            }
            .saldoDialog(Binding(get: { active && store.deleteFailed }, set: { store.deleteFailed = $0 }),
                         title: T("delete.failed.title"), message: T("delete.failed.body"))
            .saldoDialog(Binding(get: { active && store.libraryChanged }, set: { store.libraryChanged = $0 }),
                         title: T("delete.changed.title"), message: T("delete.changed.body"))
            .sheet(item: Binding(get: { active ? store.bothKept : nil }, set: { store.bothKept = $0 })) { both in
                SaldoDialog(title: T("shrink.both.title"), message: T("shrink.both.body"), choices: [
                    DialogChoice(title: T("shrink.both.keep"), kind: .filled),
                    DialogChoice(title: T("shrink.both.remove"), kind: .danger) { remove(both) }
                ])
            }
            .sheet(item: Binding(get: { active ? store.wipe : nil }, set: { store.wipe = $0 })) { warning in
                SaldoDialog(title: T("wipe.title"), message: T("wipe.body", warning.keep.count),
                            pictures: warning.items.filter { warning.keep.contains($0.id) }, choices: [
                                DialogChoice(title: T("wipe.keepOne"), kind: .filled) { answer(warning, keepOne: true) },
                                DialogChoice(title: T("wipe.all"), kind: .danger) { answer(warning, keepOne: false) },
                                DialogChoice(title: T("action.cancel"), kind: .soft) {}
                            ])
            }
    }

    private func remove(_ both: BothKept) {
        Task {
            // Erst das Blatt schließen, dann fragt iOS nach.
            try? await Task.sleep(nanoseconds: 700_000_000)
            _ = await store.removeCopy(both)
        }
    }

    private func answer(_ warning: WipeWarning, keepOne: Bool) {
        Task {
            // Erst das Blatt schließen, dann fragt iOS nach.
            try? await Task.sleep(nanoseconds: 700_000_000)
            if await store.resolveWipe(warning, keepOne: keepOne) { core.notePositiveMoment() }
        }
    }
}

extension View {
    func lichtSheets(active: Bool) -> some View { modifier(LichtSheets(active: active)) }
}

/// Gemeinsames Löschen aus allen Ansichten: Abo-Stand holen, löschen, Fehler melden.
@MainActor
func deleteItems(_ items: [LibItem], area: AreaKind?, store: LibraryStore, core: CoreServices) async -> Bool {
    let ok = await store.delete(items, area: area, premium: core.purchases.hasAccess)
    if ok { core.notePositiveMoment() }
    return ok
}
