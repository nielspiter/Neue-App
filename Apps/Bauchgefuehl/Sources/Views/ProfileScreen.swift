import SwiftUI
import SwiftData
import PhotoCore

/// Alles löschen, was diese App gespeichert hat. Die Rückfrage (`core.settings.delete.message`) nennt genau das.
@MainActor
enum DataEraser {
    static let keys = [
        Pregnancy.dueDayKey, Pregnancy.legacyDueKey, Pregnancy.dietKey, Pregnancy.toxoKey, PregnancyPhase.key,
        SupplementLog.key, SupplementLog.reminderKey, SupplementLog.reminderHourKey,
        Warning.numberKey, CareStep.doneKey
    ]

    /// - Parameter phase: Zustand danach. Nach dem Ende `.cleared`, sonst neu wie am ersten Tag.
    static func eraseAll(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard, phase: PregnancyPhase = .active) {
        eraseEntries(context: context)
        badges.reset()
        keys.forEach { defaults.removeObject(forKey: $0) }
        if phase.isClosed { defaults.set(phase.rawValue, forKey: PregnancyPhase.key) }
        ReportBuilder.cleanUp()
        CachedResults.clear()
        Task { await OwnReminders.cancelAll() }
    }

    static func eraseEntries(context: ModelContext) {
        for model in Storage.models { erase(model, context) }
        try? context.save()
    }

    private static func erase<Model: PersistentModel>(_ model: Model.Type, _ context: ModelContext) {
        try? context.delete(model: model)
    }
}

/// Der Kern merkt sich Antworten des KI-Dienstes bis zu 14 Tage, damit dasselbe Foto dasselbe Ergebnis zeigt.
/// Wer eine Prüfung löscht, meint auch diese Kopie. Sie lässt sich keiner Prüfung zuordnen, darum gehen alle.
enum CachedResults {
    /// Ordner wie im Kern (`ResultCache.directory`).
    static var folder: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
    }

    static func clear() {
        guard let folder else { return }
        try? FileManager.default.removeItem(at: folder)
    }
}

/// Ich: der Termin an der Bauchlinie, darunter eine Zeile je Einstellung.
struct ProfileScreen: View {
    enum Page: Hashable { case number, diet, toxo, language, badges, legal }

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(DayClock.self) private var day
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @AppStorage(Pregnancy.dietKey) private var diet = "mixed"
    @AppStorage(Pregnancy.toxoKey) private var toxo = "unknown"
    @AppStorage(Warning.numberKey) private var number = ""
    @State private var editsDue = false
    @State private var asksEnd = false
    @State private var asksDelete = false

    private var due: Date? { CalendarDay.date(dueDay) }

    var body: some View {
        GeometryReader { proxy in
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if typeSize.isAccessibilitySize {
                            largeHeader.padding(.top, proxy.safeAreaInsets.top + 8)
                        } else {
                            picture(width: proxy.size.width, top: proxy.safeAreaInsets.top)
                        }
                        rows.padding(.horizontal, Pass.side).padding(.top, 6).padding(.bottom, 28)
                    }
                }
                .scrollIndicators(.hidden)
                .clearTop()
                .ignoresSafeArea(edges: .top)
                .background(Pass.background.ignoresSafeArea())
                .toolbar(.hidden, for: .navigationBar)
                .navigationTitle(T("tab.profile"))
                .navigationDestination(for: Page.self) { destination($0) }
            }
        }
        .sheet(isPresented: $editsDue) { DueDateSheet() }
        .sheet(isPresented: $asksEnd) { EndPregnancySheet() }
        .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $asksDelete, titleVisibility: .visible) {
            Button(CoreText.current("settings.delete.confirm"), role: .destructive, action: deleteAll)
        } message: {
            Text(CoreText.current("settings.delete.message"))
        }
        #if DEBUG
        // Nur Bildschirmfoto: dieselbe Rückfrage, die sonst erst nach einem Tipp erscheint.
        .onAppear { if UserDefaults.standard.bool(forKey: "shotDeleteAsk") { asksDelete = true } }
        #endif
    }

    private func deleteAll() {
        DataEraser.eraseAll(context: context, badges: badges)
        core.resetOnboarding()
    }

    // MARK: Kopf

    private func picture(width: CGFloat, top: CGFloat) -> some View {
        let wide: CGFloat = width / 393
        let girth: CGFloat = due.map { date in
            let found = Pregnancy.progress(due: date, now: day.now)
            return Growing.share(week: found.week, day: found.day)
        } ?? 0
        let unit: CGFloat = 2.12
        return ZStack(alignment: .topLeading) {
            BellyPicture(girth: girth, apexY: top + 15 + (62 + 3 * girth) * unit, unit: unit, unitX: unit * wide, showsWeek40: due != nil)
            Text(T("tab.profile")).font(Pass.head(35, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
                .padding(.leading, 120 * wide).padding(.top, top + 1)
            dueBlock.padding(.leading, 208 * wide).padding(.trailing, 12).padding(.top, top + 74)
        }
        .frame(width: width, height: top + 231, alignment: .topLeading)
        .clipped()
    }

    private var largeHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("tab.profile")).font(Pass.head(35, relativeTo: .largeTitle)).foregroundStyle(Pass.ink).accessibilityAddTraits(.isHeader)
            dueBlock
        }
        .padding(.horizontal, Pass.side)
    }

    private var dueBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let due {
                Text(due.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale)))
                    .font(Pass.number(28, relativeTo: .title)).foregroundStyle(Pass.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                Text(T("profile.due")).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
            }
            Button(due == nil ? T("home.nodue.button") : T("profile.change")) { editsDue = true }
                .buttonStyle(PassLinkStyle())
                .accessibilityHint(T("home.editdue"))
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Zeilen

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                link(.number, T("profile.number"), number)
                PassRule()
                link(.diet, T("profile.diet"), T("diet.\(diet)"))
                PassRule()
                link(.toxo, T("profile.toxo"), T("toxo.\(toxo)"))
                PassRule()
                SupplementReminderRows().padding(.vertical, 4)
                PassRule()
                link(.language, T("profile.language"), AppLanguage.selected.nativeName)
                PassRule()
            }
            VStack(alignment: .leading, spacing: 0) {
                premium
                PassRule()
                link(.badges, T("profile.badges"), T("status.of", badges.all.filter { badges.isUnlocked($0.id) }.count, badges.all.count))
                PassRule()
                link(.legal, T("profile.legal"), "")
                PassRule()
                Button { asksDelete = true } label: { PassRow(title: CoreText.current("settings.delete"), minHeight: 51) }
                PassRule()
                Button { asksEnd = true } label: { PassRow(title: T("profile.end"), minHeight: 51) }
                Text(T("profile.end.footer")).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .buttonStyle(.plain)
        }
    }

    private func link(_ page: Page, _ title: String, _ value: String) -> some View {
        NavigationLink(value: page) { PassRow(title: title, value: value, minHeight: 51) }.buttonStyle(.plain)
    }

    /// Mit Abo zu Kündigen und Wiederherstellen, ohne Abo zur Bezahlseite.
    @ViewBuilder
    private var premium: some View {
        if core.purchases.hasAccess {
            link(.legal, "Premium", T("profile.premium.on"))
        } else {
            Button { core.isPaywallPresented = true } label: { PassRow(title: "Premium", minHeight: 51) }
        }
    }

    @ViewBuilder
    private func destination(_ page: Page) -> some View {
        switch page {
        case .number: NumberView()
        case .diet:
            ChoiceView(title: T("profile.diet"), footer: T("profile.food"), prefix: "diet",
                       options: ["mixed", "pescetarian", "vegetarian", "vegan"], selection: $diet)
        case .toxo:
            ChoiceView(title: T("profile.toxo"), footer: T("profile.toxo.footer"), prefix: "toxo",
                       options: ["unknown", "immune", "not_immune"], selection: $toxo)
        case .language:
            List { LanguageSection() }
                .passBackground()
                .navigationTitle(T("profile.language"))
                .navigationBarTitleDisplayMode(.inline)
        case .badges:
            List { Section { BadgeGrid(store: badges) } }
                .passBackground()
                .navigationTitle(T("profile.badges"))
                .navigationBarTitleDisplayMode(.inline)
        case .legal:
            // Abo kündigen, Käufe wiederherstellen, Zustimmung, Hilfe und Rechtliches kommen unverändert aus dem Kern.
            CoreSettingsView(onDeleteAllData: { DataEraser.eraseAll(context: context, badges: badges) }) { EmptyView() }
                .passBackground()
                .tint(Pass.ink)
                .navigationTitle(T("profile.legal"))
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// Eine Auswahl auf eigener Seite.
struct ChoiceView: View {
    let title: String
    let footer: String
    /// Texte unter `<prefix>.<option>`.
    let prefix: String
    let options: [String]
    @Binding var selection: String

    var body: some View {
        List {
            Section {
                Picker(title, selection: $selection) {
                    ForEach(options, id: \.self) { Text(T("\(prefix).\($0)")).tag($0) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } footer: {
                Text(footer)
            }
        }
        .tint(Pass.ink)
        .passBackground()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Sprache der App, wirkt sofort.
struct LanguageSection: View {
    @AppStorage(AppLanguage.storageKey) private var language = AppLanguage.system.rawValue

    var body: some View {
        Section {
            Picker(T("profile.language"), selection: $language) {
                ForEach(AppLanguage.allCases) { Text($0.nativeName).tag($0.rawValue) }
            }
        } footer: {
            Text(T("profile.language.footer"))
        }
    }
}
