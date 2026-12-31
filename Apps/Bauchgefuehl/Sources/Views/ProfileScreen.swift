import SwiftUI
import SwiftData
import PhotoCore

/// Alles löschen, was diese App gespeichert hat. Die Rückfrage (`core.settings.delete.message`) nennt genau das.
@MainActor
enum DataEraser {
    static let keys = [
        Pregnancy.dueDayKey, Pregnancy.legacyDueKey, Pregnancy.dietKey, Pregnancy.toxoKey, PregnancyPhase.key,
        SupplementLog.key, SupplementLog.reminderKey, SupplementLog.reminderHourKey, ReminderText.detailsKey,
        Warning.numberKey, CareStep.doneKey
    ]

    /// - Parameter phase: Zustand danach. Nach dem Ende `.cleared`, sonst neu wie am ersten Tag.
    /// - Returns: `false`: Es ließ sich nicht löschen. Dann ist alles noch da, und die App sagt es (`SaveNotice`).
    @discardableResult
    static func eraseAll(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard, phase: PregnancyPhase = .active,
                         by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        guard eraseEntries(context: context, by: write) else { return false }
        NotificationCenter.default.post(name: UndoCenter.erased, object: nil)
        badges.reset()
        keys.forEach { defaults.removeObject(forKey: $0) }
        // Nur in Testversionen gesetzt: die gewählte Gestaltung.
        defaults.removeObject(forKey: LookVariant.storageKey)
        defaults.removeObject(forKey: BauchzeitBild.knowsGripKey)
        if phase.isClosed { defaults.set(phase.rawValue, forKey: PregnancyPhase.key) }
        ReportBuilder.cleanUp()
        CachedResults.clear()
        Task { await OwnReminders.cancelAll() }
        return true
    }

    /// `write` nur für Tests.
    @discardableResult
    static func eraseEntries(context: ModelContext, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        context.keep { context in
            for model in Storage.models { try erase(model, context) }
            if let write { try write(context) } else { try context.save() }
        }
    }

    private static func erase<Model: PersistentModel>(_ model: Model.Type, _ context: ModelContext) throws {
        try context.deleteEach(model)
    }
}

/// Diese App fragt immer neu (`reusesAnswers` aus). Frühere Fassungen haben Antworten bis zu 14 Tage aufgehoben:
/// Wer eine Prüfung löscht, meint auch solche Reste. Sie lassen sich keiner Prüfung zuordnen, darum gehen alle.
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

/// Ich: Im Bauch liegt, was du eingetragen hast, darüber der Termin. Was selten gebraucht wird, steht unter „Einstellungen“.
struct ProfileScreen: View {
    enum Page: Hashable { case number, diet, toxo, settings, language, badges, legal }

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @AppStorage(Pregnancy.dietKey) private var diet = "mixed"
    @AppStorage(Pregnancy.toxoKey) private var toxo = "unknown"
    @AppStorage(Warning.numberKey) private var number = ""
    @AppStorage(ReminderText.detailsKey) private var detailedReminders = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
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

    /// Schon geplante Mitteilungen bekommen sofort den neuen Text.
    private func rewriteReminders() {
        let appointments = (try? context.fetch(FetchDescriptor<Appointment>())) ?? []
        Task {
            await AppointmentReminder.refresh(appointments)
            await SupplementLog.refreshText()
        }
    }

    private func deleteAll() {
        guard DataEraser.eraseAll(context: context, badges: badges) else { return }
        core.resetOnboarding()
    }

    // MARK: Kopf

    /// Die volle Rundung wie auf „Essen“: Sie ist hier Fläche für die Angaben, nicht die Woche.
    private func picture(width: CGFloat, top: CGFloat) -> some View {
        let wide: CGFloat = width / 393
        return ZStack(alignment: .topLeading) {
            BellyLine(girth: 1, apexY: top + 272, unit: 3.6, unitX: 3.9 * wide)
                .fill(Pass.belly)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                title
                dueBlock
            }
            .padding(.leading, 208 * wide).padding(.trailing, 12).padding(.top, top + 1)
            VStack(alignment: .leading, spacing: 4) {
                entry(.number, T("profile.number"), number.isEmpty ? T("call.add") : number, width: 244 * wide)
                entry(.diet, T("profile.diet"), T("diet.\(diet)"), width: 240 * wide)
                entry(.toxo, T("profile.toxo"), T("toxo.\(toxo)"), width: 200 * wide)
            }
            .padding(.leading, Pass.side).padding(.top, top + 198)
        }
        .frame(width: width, height: top + 418, alignment: .topLeading)
        .clipped()
    }

    private var title: some View {
        Text(T("tab.profile")).font(Pass.head(35, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }

    /// Eine Angabe im Bauch: klein, was es ist, groß, was eingetragen ist.
    private func entry(_ page: Page, _ title: String, _ value: String, width: CGFloat) -> some View {
        NavigationLink(value: page) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Pass.body(14, relativeTo: .footnote))
                HStack(spacing: 6) {
                    Text(value).font(Pass.head(19, relativeTo: .headline)).monospacedDigit()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .bold)).accessibilityHidden(true)
                }
            }
            .foregroundStyle(Color.white)
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(width: width, height: 58, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private var largeHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            title
            dueBlock
        }
        .padding(.horizontal, Pass.side)
    }

    private var dueBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let due {
                Text(due.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale).gregorian))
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
            // In den größten Schriften ist der Bauch zu schmal für die Angaben.
            if typeSize.isAccessibilitySize {
                link(.number, T("profile.number"), number)
                PassRule()
                link(.diet, T("profile.diet"), T("diet.\(diet)"))
                PassRule()
                link(.toxo, T("profile.toxo"), T("toxo.\(toxo)"))
                PassRule()
            }
            SupplementReminderRows().padding(.vertical, 4)
            PassRule()
            premium.buttonStyle(.plain)
            PassRule()
            link(.settings, T("closing.settings"), "")
            PassRule()
            Button { asksEnd = true } label: { PassRow(title: T("profile.end"), minHeight: 51) }.buttonStyle(.plain)
            Text(T("profile.end.footer")).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Selten gebraucht: Sprache, Abzeichen, Rechtliches, alles löschen.
    private var settings: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                link(.language, T("profile.language"), AppLanguage.selected.nativeName)
                PassRule()
                Toggle(T("rem.details"), isOn: $detailedReminders)
                    .font(Pass.body(17)).foregroundStyle(Pass.ink).tint(Pass.toggle)
                    .frame(minHeight: 51)
                    .onChange(of: detailedReminders) { _, _ in rewriteReminders() }
                Text(T("rem.details.footer")).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
                PassRule()
                link(.badges, T("profile.badges"), T("status.of", badges.all.filter { badges.isUnlocked($0.id) }.count, badges.all.count))
                PassRule()
                link(.legal, T("profile.legal"), "")
                PassRule()
                if LookVariant.isTestBuild {
                    lookMenu
                    PassRule()
                }
                Button { asksDelete = true } label: { PassRow(title: CoreText.current("settings.delete"), minHeight: 51) }
                    .buttonStyle(.plain)
            }
            .padding(.horizontal, Pass.side).padding(.vertical, 12)
        }
        .passBackground()
        .navigationTitle(T("closing.settings"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung von „Heute“.
    private var lookMenu: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            PassRow(title: T("look.title"), value: chosen.title, minHeight: 51)
        }
        .accessibilityLabel(T("look.title"))
        .accessibilityValue(chosen.title)
        .accessibilityIdentifier("profile.lookVariant")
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
        case .settings: settings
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
