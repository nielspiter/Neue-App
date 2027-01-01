import SwiftUI
import SwiftData
import StoreKit
import UniformTypeIdentifiers
import PhotoCore

/// Eine Unterseite von „Ich“.
enum MePage: String, Hashable {
    case values, goal, reminders, data, premium, sources
}

/// „Ich“: oben die beiden Werte, mit denen die App rechnet, darunter eine Zeile je Thema. Was man selten braucht (Daten mit
/// dem Löschen, Quellen), liegt auf eigenen Unterseiten; der Bericht steht im Verlauf. Eigene Ansicht statt `CoreSettingsView`, weil Calendula nichts
/// überträgt und dessen Datenschutz-Block von Fotos spricht.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(CycleStore.self) private var store
    @Environment(AppLock.self) private var lock
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreNote: String?
    @State private var isRestoring = false
    @State private var shared: SharedFile?
    @State private var showImport = false
    @State private var importNote: String?
    @State private var isReadingHealth = false
    /// Offene Unterseiten. `-shotPage data` öffnet eine davon für Bildschirmfotos.
    @State private var path: [MePage] = MePage(rawValue: UserDefaults.standard.string(forKey: "shotPage") ?? "").map { [$0] } ?? []

    private var settings: CycleSettings { store.settings }
    private var spans: [PeriodSpan] { store.spans(logs) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    AppTitle(T("tab.me"))
                    NoteText(T("me.privacy.short")).padding(.top, 6)
                    figures.padding(.top, 14)
                    ownRows
                    moreRows
                }
                .padding(.horizontal, Metrics.gutter)
                .padding(.top, 8)
                .padding(.bottom, Metrics.pageBottom)
            }
            .shotScroll()
            .clearsTabBar()
            .appBackground()
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: MePage.self) { page(for: $0) }
        }
        .tint(Palette.ink)
        .onChange(of: path, initial: true) { _, path in
            if path.isEmpty { store.deepTabs.remove("me") } else { store.deepTabs.insert("me") }
        }
    }

    // MARK: Kopf

    /// Zyklus und Periode in Tagen. Antippen zeigt, woher die Werte kommen, und lässt selbst gesetzte ändern.
    private var figures: some View {
        let f = store.forecast(spans)
        return NavigationLink(value: MePage.values) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
                                                      : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
            layout {
                VStack(spacing: 5) {
                    BloomView(radius: 26)
                    RoundedRectangle(cornerRadius: 2.5).fill(Palette.stem).frame(width: 5, height: 22)
                }
                figure(f.cycleLength, T("me.cycle"))
                figure(f.periodLength, T("legend.period"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func figure(_ days: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                SmallFigure(days)
                Text(T("unit.days")).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
            }
            Text(label).font(Typo.label).foregroundStyle(Palette.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Zeilen

    private func link(_ page: MePage, _ title: String, value: String? = nil) -> some View {
        NavigationLink(value: page) { RowLabel(title: title, value: value) }
            .buttonStyle(.plain)
    }

    private var ownRows: some View {
        @Bindable var store = store
        return VStack(alignment: .leading, spacing: 0) {
            link(.goal, T("me.goal"), value: settings.goal == .conceive ? T("q.goal.conceive") : T("q.goal.track"))
            if settings.paused {
                Button { self.store.settings.paused = false } label: { RowLabel(title: T("paused.resume"), color: Palette.coralText, chevron: false) }
                    .buttonStyle(.plain)
            }
            if FertileWindow.enabled {
                if store.hidesFertileForPill(logs) {
                    NoteText(T("fertile.pill")).padding(.vertical, 12).ruled()
                } else {
                    ToggleRow(title: T("me.showFertile"), detail: T("me.display.note"), isOn: $store.settings.showFertile)
                }
            }
            link(.reminders, T("me.reminders"), value: reminderState)
            lockRow
            languageRow
        }
    }

    @ViewBuilder private var lockRow: some View {
        ToggleRow(title: T("me.lock"), detail: T("me.lock.d"),
                  isOn: Binding(get: { lock.rule.isEnabled }, set: { isOn in Task { await lock.setEnabled(isOn) } }))
        if lock.hasNoPasscode { NoteText(T("me.lock.none")).padding(.vertical, 12).ruled() }
    }

    private var moreRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            link(.data, T("me.data"))
            if core.purchases.hasAccess {
                link(.premium, T("me.premium"), value: T("me.premium.on"))
            } else {
                Button { store.showsPaywall = true } label: { RowLabel(title: T("me.premium.get")) }
                    .buttonStyle(.plain)
            }
            link(.sources, T("me.hints"))
            if LookVariant.isTestBuild { lookRow }
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookRow: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            RowLabel(title: T("look.title"), value: chosen.title)
        }
        .buttonStyle(.plain)
    }

    private var reminderState: String {
        let plan = store.plan
        let count = [plan.periodSoon, plan.fertile, plan.pill].filter { $0 }.count
        guard count > 0, !settings.paused, store.notificationsAllowed else { return T("me.state.off") }
        return count == 1 ? T("me.state.one") : T("me.state.some", count)
    }

    private var languageRow: some View {
        Menu {
            Picker(T("me.language"), selection: $language) {
                ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
            }
        } label: {
            RowLabel(title: T("me.language"), value: (AppLanguageChoice(rawValue: language) ?? .system).nativeName)
        }
        .buttonStyle(.plain)
    }

    // MARK: Unterseiten

    @ViewBuilder private func page(for page: MePage) -> some View {
        switch page {
        case .values: subpage(T("me.values")) { valuesGroup }
        case .goal:
            subpage(T("me.goal")) {
                GoalPicker(goal: Binding(get: { store.settings.goal }, set: { store.settings.goal = $0 }))
            }
        case .reminders:
            subpage(T("me.reminders")) { reminderGroup }
        case .data:
            subpage(T("me.data")) {
                dataGroup
                deleteGroup.padding(.top, 28)
            }
            .sheet(item: $shared, onDismiss: { SharedFile.removeAll() }) { file in
                ShareSheet(items: [file.url])
                    .ignoresSafeArea()
                    .presentationDetents([.medium, .large])
            }
            .fileImporter(isPresented: $showImport, allowedContentTypes: [.commaSeparatedText, .plainText]) { result in
                importNote = readBackup(result)
            }
            .confirmationDialog(T("me.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("me.delete"), role: .destructive) {
                    path = []
                    store.eraseEverything(in: context, core: core, badges: badges)
                    if !Diary.didFail { lock.reset() }
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
        case .premium:
            subpage(T("me.premium")) { accountGroup }
                .manageSubscriptionsSheet(isPresented: $showManage)
        case .sources:
            subpage(T("me.hints")) {
                sourcesGroup
                if !core.purchases.hasAccess {
                    SectionTitle(T("me.premium")).padding(.top, 28).padding(.bottom, 10)
                    accountGroup
                }
                aboutGroup.padding(.top, 28)
            }
            .manageSubscriptionsSheet(isPresented: $showManage)
        }
    }

    private func subpage<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        SubPage(title) {
            VStack(alignment: .leading, spacing: 0) { content() }
                .padding(.top, 18)
        }
    }

    // MARK: Werte

    /// Berechnete Werte sind reine Anzeige; selbst gesetzte haben − und +.
    private var valuesGroup: some View {
        @Bindable var store = store
        let f = store.forecast(spans)
        let cycles = f.recentCycles.count
        let periods = min(CycleMath.periodLengths(spans, today: store.today).count, CycleMath.maxCyclesForAverage)
        return VStack(alignment: .leading, spacing: 0) {
            lengthRow(T("me.cycle"), days: f.cycleLength,
                      source: cycles == 1 ? T("me.calc.cycles.one") : cycles > 0 ? T("me.calc.cycles", cycles) : T("me.calc.own"),
                      value: cycles > 0 ? nil : $store.settings.usualCycle, range: 21...45)
            lengthRow(T("legend.period"), days: f.periodLength,
                      source: periods == 1 ? T("me.calc.periods.one") : periods > 0 ? T("me.calc.periods", periods) : T("me.calc.own"),
                      value: periods > 0 ? nil : $store.settings.usualPeriod, range: 2...10)
        }
    }

    private func lengthRow(_ title: String, days: Int, source: String, value: Binding<Int>?, range: ClosedRange<Int>) -> some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.body).foregroundStyle(Palette.ink)
                Text(source).font(Typo.label).foregroundStyle(Palette.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(NoBreak.all(T("hist.days", days)))
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            if let value {
                stepButton("minus", label: T("me.less"), enabled: value.wrappedValue > range.lowerBound) { value.wrappedValue -= 1 }
                stepButton("plus", label: T("me.more"), enabled: value.wrappedValue < range.upperBound) { value.wrappedValue += 1 }
            }
        }
        .padding(.vertical, 10)
        .frame(minHeight: 66)
        .ruled()
        .accessibilityElement(children: value == nil ? .combine : .contain)
    }

    private func stepButton(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        IconButton(systemImage: symbol, label: label) {
            action()
            Haptics.tick()
        }
        .background(Palette.soft, in: Circle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
    }

    // MARK: Erinnerungen

    private var reminderGroup: some View {
        let plan = store.plan
        let next = plan.dates(for: store.forecast(spans), settings: settings, showsFertile: store.showsFertile(logs))
        return VStack(alignment: .leading, spacing: 0) {
            NotificationPreview(plan: plan)
            NoteText(T("me.rem.preview")).padding(.top, 10).padding(.bottom, 22)
            ToggleRow(title: T("me.rem.period"), detail: nextText(next.period), isOn: reminder(\.periodSoon)) {
                BloomView(radius: 13).frame(width: 32)
            }
            if FertileWindow.enabled, settings.showFertile, !store.hidesFertileForPill(logs) {
                ToggleRow(title: T("me.rem.fertile"), detail: nextText(next.fertile), isOn: reminder(\.fertile)) {
                    FertileSign().frame(width: 32)
                }
            }
            ToggleRow(title: T("me.rem.pill"), isOn: reminder(\.pill)) { PillSign().frame(width: 32) }
            if plan.pill {
                timePicker
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .tint(Palette.action)
                    .frame(minHeight: 54)
                    .ruled()
            }
            if plan.isAnyOn {
                ToggleRow(title: T("me.rem.discreet"), detail: T("me.rem.discreet.d"),
                          isOn: Binding(get: { store.plan.discreet }, set: { store.plan.discreet = $0 }))
            }
            if plan.isAnyOn, !store.notificationsAllowed {
                Button {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                } label: {
                    RowLabel(title: T("me.rem.blocked"), detail: T("me.rem.blocked.d"), color: Palette.coralText)
                }
                .buttonStyle(.plain)
            }
            NoteText(settings.paused ? T("me.reminders.paused") : T("me.reminders.footer")).padding(.top, 16).ruled()
        }
    }

    /// Nur was wirklich kommt: Ohne erlaubte Mitteilungen steht kein Datum da.
    private func nextText(_ date: Date?) -> String? {
        guard store.notificationsAllowed, let date else { return nil }
        return T("me.rem.next", NoBreak.all(date.dayMonthLong))
    }

    /// Schalter einer Erinnerung. Beim Einschalten fragt das iPhone nach der Erlaubnis; geplant wird in `RootView`.
    private func reminder(_ path: WritableKeyPath<ReminderPlan, Bool>) -> Binding<Bool> {
        Binding(get: { store.plan[keyPath: path] }, set: { isOn in
            store.plan[keyPath: path] = isOn
            if isOn { Task { _ = await store.askForPermission() } }
        })
    }

    // MARK: Daten

    /// Sichern und einlesen; Löschen getrennt darunter.
    private var dataGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                shared = SharedFile.make(Data(TableRegion.adapted(CycleReport.csv(logs: logs.map(\.value), facts: store.facts)).utf8), name: T("report.file.csv"))
                importNote = shared == nil ? T("file.failed") : nil
            } label: {
                RowLabel(title: T("me.backup"), value: "CSV")
            }
            .buttonStyle(.plain)
            .disabled(logs.isEmpty)
            .opacity(logs.isEmpty ? 0.6 : 1)
            Button {
                importNote = nil
                showImport = true
            } label: {
                RowLabel(title: T("me.import"))
            }
            .buttonStyle(.plain)
            if HealthSync.isAvailable {
                Button { readHealth() } label: { RowLabel(title: T("health.import"), detail: T("health.detail")) }
                    .buttonStyle(.plain)
                    .disabled(isReadingHealth)
            }
            NoteText(importNote ?? T("me.backup.note")).padding(.top, 14).ruled()
        }
    }

    private func readHealth() {
        importNote = nil
        isReadingHealth = true
        Task {
            let result = await store.importHealth(in: context)
            isReadingHealth = false
            importNote = result.note
            if result == .saveFailed { store.noteChange() }
            if case .added = result { Haptics.success() }
        }
    }

    /// Gewählte Datei lesen und neue Tage übernehmen. Rückgabe: Satz für die Nutzerin.
    private func readBackup(_ result: Result<URL, Error>) -> String? {
        guard case .success(let url) = result else { return T("me.import.unopened") }
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        // Nicht lesbar (etwa noch in iCloud) heißt nicht „keine Sicherung“.
        guard let data = try? Data(contentsOf: url) else { return T("me.import.unopened") }
        guard let file = CycleReport.read(csv: CycleReport.text(data), today: store.today) else {
            return T("me.import.failed")
        }
        let added = Diary.importDays(file.values, today: store.today, in: context)
        guard store.noteChange() else { return nil }
        Haptics.success()
        let done = added == 0 ? T("me.import.none") : added == 1 ? T("me.import.one") : T("me.import.done", added)
        guard file.unread > 0 else { return done }
        return done + " " + (file.unread == 1 ? T("me.import.unread.one") : T("me.import.unread", file.unread))
    }

    private var deleteGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { confirmDelete = true } label: {
                RowLabel(title: T("me.delete"), color: Palette.coralText, chevron: false)
            }
            .buttonStyle(.plain)
            NoteText(T("me.delete.note")).padding(.top, 14).ruled()
        }
    }

    // MARK: Abo

    private var accountGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            if core.purchases.hasAccess {
                Text(T("me.premium.active"))
                    .font(Typo.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .padding(.bottom, 14)
            }
            Button { showManage = true } label: { RowLabel(title: T("me.manage")) }
                .buttonStyle(.plain)
            Button {
                restoreNote = nil
                isRestoring = true
                Task {
                    let outcome = await core.purchases.restorePurchases()
                    isRestoring = false
                    restoreNote = restoreText(outcome)
                }
            } label: { RowLabel(title: T("me.restore")) }
                .buttonStyle(.plain)
                .disabled(isRestoring)
            if let restoreNote { NoteText(restoreNote).padding(.top, 12).ruled() }
        }
    }

    /// Abgebrochen: kein Satz. Nicht erreichbar heißt nicht „kein Kauf“.
    private func restoreText(_ outcome: Purchases.RestoreOutcome) -> String? {
        switch outcome {
        case .restored: return T("me.restore.ok")
        case .notFound: return T("me.restore.none")
        case .unreachable: return T("me.restore.unreachable")
        case .cancelled: return nil
        }
    }

    // MARK: Quellen

    /// Woher die Aussagen und Rechenregeln stammen (Apple-Regel 1.4.1).
    private var sourcesGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("me.sources")).padding(.bottom, 10)
            ForEach(Array(HealthSource.all.enumerated()), id: \.offset) { _, source in
                Button { openURL(source.url) } label: { RowLabel(title: source.publisher, detail: source.title) }
                    .buttonStyle(.plain)
            }
            NoteText(T("me.sources.note")).padding(.top, 14).ruled()
        }
    }

    private var aboutGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("me.about")).padding(.bottom, 10)
            Button { openURL(core.config.legal.privacy) } label: { RowLabel(title: T("me.privacy.link")) }
                .buttonStyle(.plain)
            Button { openURL(core.config.legal.terms) } label: { RowLabel(title: T("me.terms")) }
                .buttonStyle(.plain)
            if let support = core.config.legal.support {
                Button { openURL(support) } label: { RowLabel(title: T("me.support")) }
                    .buttonStyle(.plain)
            }
            NoteText(T("me.about.note")).padding(.top, 14).ruled()
        }
    }

    private var timePicker: some View {
        DatePicker(T("me.rem.pill.time"), selection: Binding(
            get: {
                Calendar.current.date(bySettingHour: store.plan.pillHour, minute: store.plan.pillMinute, second: 0, of: .now) ?? .now
            },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                var plan = store.plan
                plan.pillHour = c.hour ?? 20
                plan.pillMinute = c.minute ?? 0
                store.plan = plan
            }), displayedComponents: .hourAndMinute)
    }
}

/// Dünne Zahl, 44 groß.
private struct SmallFigure: View {
    let value: Int
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 44

    init(_ value: Int) { self.value = value }

    var body: some View {
        Text(verbatim: "\(value)")
            .font(.system(size: size, weight: .light))
            .foregroundStyle(Palette.ink)
    }
}

/// Zeigt genau die Mitteilung, die kommt, mit dem Symbol der App.
struct NotificationPreview: View {
    let plan: ReminderPlan
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 44

    var body: some View {
        let text = plan.preview
        HStack(spacing: 14) {
            icon
                .frame(width: min(side, 64), height: min(side, 64))
                .clipShape(RoundedRectangle(cornerRadius: min(side, 64) * 0.23, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(text.title).font(Typo.bodyStrong)
                Text(text.body).font(Typo.body)
            }
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(Palette.soft, in: RoundedRectangle(cornerRadius: Metrics.goal, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var icon: some View {
        if let image = Self.appIcon {
            Image(uiImage: image).resizable().scaledToFit()
        } else {
            Palette.coral.overlay { BloomView(radius: 15, color: Palette.bg) }
        }
    }

    private static var appIcon: UIImage? {
        let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any]
        let primary = icons?["CFBundlePrimaryIcon"] as? [String: Any]
        guard let name = (primary?["CFBundleIconFiles"] as? [String])?.last else { return nil }
        return UIImage(named: name)
    }
}

/// Kapsel mit zwei Hälften, schräg.
private struct PillSign: View {
    var body: some View {
        HStack(spacing: 0) {
            UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 6).fill(Palette.stemSoft)
            UnevenRoundedRectangle(bottomTrailingRadius: 6, topTrailingRadius: 6).fill(Palette.stem)
        }
        .frame(width: 24, height: 12)
        .rotationEffect(.degrees(-45))
        .accessibilityHidden(true)
    }
}

/// Öffentliche Gesundheitsseiten, auf die sich die Texte und Rechenregeln stützen (gelesen im Dezember 2026).
struct HealthSource {
    let publisher: String
    let title: String
    let url: URL

    static var all: [HealthSource] { [
        HealthSource(publisher: "gesundheit.gv.at", title: T("source.cycle"),
                     url: URL(string: "https://www.gesundheit.gv.at/leben/frauengesundheit/weiblicher-zyklus.html")!),
        HealthSource(publisher: "NHS", title: T("source.fertile"),
                     url: URL(string: "https://www.nhs.uk/conditions/periods/fertility-in-the-menstrual-cycle/")!),
        HealthSource(publisher: "NHS", title: T("source.late"),
                     url: URL(string: "https://www.nhs.uk/symptoms/missed-or-late-periods/")!),
        HealthSource(publisher: "NHS", title: T("source.irregular"),
                     url: URL(string: "https://www.nhs.uk/symptoms/irregular-periods/")!)
    ] }
}
