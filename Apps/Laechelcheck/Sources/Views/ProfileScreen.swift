import SwiftUI
import SwiftData
import PhotoCore

/// Unterseiten von „Ich“. Die Namen gelten auch als Startargument `-startPage`.
enum ProfileRoute: String, Hashable {
    case rhythm, whitening, dentist, badges, settings
}

/// Ich: das neueste Foto als Kopf, darunter das leere Blatt für das nächste mit seinem Datum, dann alles, was man einstellen
/// kann, je eine Zeile mit dem heutigen Stand.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SmileCheck.date, order: .reverse) private var checks: [SmileCheck]
    @Binding var path: [ProfileRoute]

    @AppStorage(PhotoRhythm.daysKey) private var photoDays = 7
    @AppStorage(WhiteningPlan.methodKey) private var methodRaw = WhiteningMethod.none.rawValue
    @AppStorage(BrushLog.remindersKey) private var brushReminders = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var isBrushDenied = false

    var body: some View {
        NavigationStack(path: $path) {
            page
                .toolbar(.hidden, for: .navigationBar)
                .navigationTitle(T("tab.profile"))
                .navigationDestination(for: ProfileRoute.self) { route in
                    switch route {
                    case .rhythm: RhythmPage()
                    case .whitening: WhiteningPage()
                    case .dentist: DentistPage()
                    case .badges: BadgesPage()
                    case .settings: SettingsPage(onDeleteAll: deleteAll)
                    }
                }
        }
    }

    private var page: some View {
        PhotoTopPage {
            VStack(alignment: .leading, spacing: 0) {
                if let newest = checks.first {
                    CheckStrip(check: newest, height: 160, note: since, label: photoCount)
                } else {
                    TitleText(T("tab.profile")).padding(.horizontal, Smile.margin).padding(.top, 14).padding(.bottom, 14)
                }
                nextSheet
            }
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                rows
                Text(T("me.safety")).font(.footnote).foregroundStyle(Smile.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }
            .padding(.horizontal, Smile.margin)
            .padding(.top, 10)
            .padding(.bottom, 24)
        }
    }

    /// Wie auf „Heute“: Ein Foto, das nicht zählt, verschiebt den Termin nicht.
    private var nextSheet: some View {
        let last = TrendSet.comparable(checks).first?.date
        let next = PhotoRhythm.nextPhoto(after: last, days: photoDays)
        let day = next.flatMap { $0 > .now ? Day.short($0) : nil } ?? T("tab.today")
        return SheetButton(label: day, height: 84, title: checks.isEmpty ? T("sheet.first.title") : T("sheet.next.title"),
                           detail: Self.rhythmText(photoDays)) { path.append(.rhythm) }
    }

    private var photoCount: String { checks.count == 1 ? T("me.photos.one") : T("me.photos.many", checks.count) }
    private var since: String? { checks.last.map { T("me.since", Day.short($0.date)) } }

    @ViewBuilder
    private var rows: some View {
        planRows
        Rule()
        dataRows
    }

    @ViewBuilder
    private var planRows: some View {
        row(T("diary.whitening"), value: whiteningText) { path.append(.whitening) }
        Rule()
        row(T("profile.dentist.next"), value: dentistText) { path.append(.dentist) }
        Rule()
        brushToggle
    }

    @ViewBuilder
    private var dataRows: some View {
        row(T("me.badges"), value: T("me.badges.count", badges.unlocked.count, badges.all.count)) { path.append(.badges) }
        Rule()
        ShareLink(item: HistoryTable(csv: HistoryExport.csv(checks)), preview: SharePreview(T("export.title"))) {
            label(T("export.action"), value: nil, symbol: "square.and.arrow.up")
        }
        .buttonStyle(.plain)
        .disabled(checks.isEmpty)
        .opacity(checks.isEmpty ? 0.4 : 1)
        Rule()
        row(T("me.premium"), value: premiumText) {
            // Aktiv: Verwalten und Kündigen stehen in den Einstellungen.
            if core.purchases.hasAccess { path.append(.settings) } else { core.isPaywallPresented = true }
        }
        Rule()
        row(T("me.settings"), value: nil) { path.append(.settings) }
        if LookVariant.isTestBuild {
            Rule()
            lookMenu
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung von „Heute“.
    private var lookMenu: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            label(T("look.title"), value: chosen.title, symbol: "chevron.right")
        }
        .accessibilityLabel(T("look.title"))
        .accessibilityValue(chosen.title)
        .accessibilityIdentifier("me.lookVariant")
    }

    private var premiumText: String {
        if core.purchases.hasAccess { return T("me.premium.on") }
        let left = core.gate.freeScansLeft
        return left == 1 ? T("me.premium.free.one") : T("me.premium.free.many", left)
    }

    private var dentistText: String {
        guard let due = DentistPlan.upcoming else { return T("me.dentist.open") }
        return DentistPlan.isDue(due) ? T("me.dentist.due") : DentistPlan.monthText(due, isEstimate: DentistPlan.isEstimate)
    }

    private var whiteningText: String {
        WhiteningPlan.isAllowed ? (WhiteningMethod(rawValue: methodRaw) ?? WhiteningMethod.none).title : T("me.whitening.minor")
    }

    private var brushToggle: some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: $brushReminders) {
                Text(T("me.brush")).font(.body).foregroundStyle(Smile.ink).fixedSize(horizontal: false, vertical: true)
            }
            .tint(Smile.accent)
            .onChange(of: brushReminders) { _, isOn in Task { await setBrushReminders(isOn) } }
            if isBrushDenied {
                Text(T("reminder.denied")).font(.footnote).foregroundStyle(Smile.lamp).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 6)
        .frame(minHeight: 52)
    }

    private func row(_ title: String, value: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) { label(title, value: value, symbol: "chevron.right") }.buttonStyle(.plain)
    }

    private func label(_ title: String, value: String?, symbol: String?) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        return HStack(spacing: 10) {
            layout {
                Text(title).font(.body).foregroundStyle(Smile.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let value {
                    Text(value).font(.body).foregroundStyle(Smile.mute)
                        .multilineTextAlignment(isLarge ? .leading : .trailing)
                        .layoutPriority(1)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            if let symbol { RowSymbol(name: symbol) }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    static func rhythmText(_ days: Int) -> String {
        switch days {
        case 28: return T("profile.photo.monthly")
        case 14: return T("profile.photo.biweekly")
        default: return T("profile.photo.weekly")
        }
    }

    private func setBrushReminders(_ isOn: Bool) async {
        Reminders.cancel(BrushLog.reminderIDs)
        isBrushDenied = false
        guard isOn else { return }
        guard await Reminders.requestPermission() else {
            brushReminders = false
            // Erst nach dem Zurückstellen, denn das Ausschalten löscht den Hinweis.
            try? await Task.sleep(nanoseconds: 200_000_000)
            isBrushDenied = true
            return
        }
        for (slot, id) in zip(BrushLog.Slot.allCases, BrushLog.reminderIDs) {
            await Reminders.scheduleDaily(id: id, hour: slot.reminderHour, minute: 0,
                                          title: T("reminder.brush.title"), body: T("reminder.brush.\(slot.rawValue)"))
        }
    }

    private func deleteAll() {
        path = []
        AppReset.wipe(context: context, badges: badges)
    }

    static func goalText(_ answers: OnboardingAnswers) -> String {
        let value = answers["goal"] ?? ""
        if value == "whitening", !Adult.isAdult(answers) { return T("goal.minor") }
        return ["whitening", "stains", "care", "curious"].contains(value) ? T("q.goal.\(value)") : T("profile.unknown")
    }

    static func habitsText(_ answers: OnboardingAnswers) -> String {
        let list = answers.list("habits").compactMap { StainKind(rawValue: $0)?.title }
        return list.isEmpty ? T("q.habits.none") : list.joined(separator: ", ")
    }
}
