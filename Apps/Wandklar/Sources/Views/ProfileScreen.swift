import SwiftUI
import SwiftData
import PhotoCore

/// Profil: eine Liste, in der jede Zeile etwas öffnet. Angaben, von denen die Sicherheitsregeln abhängen, stehen oben und
/// lassen sich einzeln ändern; Abo, Datenschutz, Hilfe und Löschen kommen aus dem Kern.
struct ProfileScreen: View {
    enum Page: String, Hashable { case housing, household, reminders, language, badges, subscription, data }

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(ReminderCenter.self) private var reminders
    @Query private var spots: [Spot]
    @AppStorage(AppLanguage.key) private var language = ""
    @AppStorage(AiringLog.activeKey) private var airingActive = false
    /// Neu gelesen, sobald eine Unterseite geschlossen wird.
    @State private var answers = OnboardingStore.load()
    @State private var path: [Page] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("tab.profile")).padding(.top, 14).padding(.bottom, 14)
                    kringel
                    group {
                        row(.housing, T("profile.housing"), Self.housingText(answers))
                        row(.household, T("profile.household"), Self.householdText(answers), last: true)
                    }
                    Text(T("profile.home.footer"))
                        .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8).padding(.bottom, 18)
                    group {
                        row(.reminders, T("profile.reminders"), remindersOn ? T("common.on") : T("common.off"))
                        row(.language, T("lang.title"), language.isEmpty ? T("lang.system") : AppLanguage.nativeName(language))
                        row(.badges, T("profile.badges.row"), T("profile.badges.value", "\(badges.unlocked.count)", "\(badges.all.count)"), last: true)
                    }
                    .padding(.bottom, 18)
                    group {
                        row(.subscription, T("profile.subscription"), "")
                        row(.data, T("profile.data.row"), "", last: true)
                    }
                    // Ehrliche Grenzen der App, damit niemand eine Einschätzung für ein Gutachten hält.
                    Text(T("profile.limits.text"))
                        .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 18)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, 24)
            }
            .statusBarShield()
            .wandBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                destination(page)
                    .toolbar(.visible, for: .navigationBar)
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
        .onChange(of: path) { _, _ in answers = OnboardingStore.load() }
        .onAppear {
            // Nur für Bildschirmfotos: `-openProfile data` öffnet gleich diese Unterseite.
            if let shot = UserDefaults.standard.string(forKey: "openProfile").flatMap(Page.init(rawValue:)), path.isEmpty { path = [shot] }
        }
    }

    /// Die eigenen Kringel als reine Linien, höchstens vier. Ohne gespeicherte Stelle steht hier nichts.
    @ViewBuilder private var kringel: some View {
        let own = Array(spots.compactMap { $0.latest?.outline }.prefix(4))
        if !own.isEmpty {
            HStack(alignment: .bottom, spacing: 14) {
                ForEach(Array(own.enumerated()), id: \.offset) { _, outline in
                    KringelCutout(image: nil, outline: outline, scale: KringelCutout.scale(for: [outline], maxWidth: 76, maxHeight: 60))
                }
            }
            .padding(.bottom, 18)
        }
    }

    /// „An“ nur, wenn iOS Mitteilungen erlaubt und wirklich etwas geplant ist.
    private var remindersOn: Bool {
        reminders.isAllowed && (airingActive || spots.contains { !CheckReminder.items(for: $0).isEmpty })
    }

    private func group(@ViewBuilder _ rows: () -> some View) -> some View {
        VStack(spacing: 0) {
            Hairline()
            rows()
        }
    }

    private func row(_ page: Page, _ title: String, _ value: String, last: Bool = false) -> some View {
        NavigationLink(value: page) { LinkRow(title: title, value: value, last: last) }
            .buttonStyle(.plain)
    }

    @ViewBuilder private func destination(_ page: Page) -> some View {
        switch page {
        case .housing:
            AnswerPage(id: "housing", title: T("q.housing.title"), note: T("q.housing.sub"), options: ["rent", "own_flat", "own_house"], multiple: false)
        case .household:
            AnswerPage(id: "household", title: T("q.household.title"), note: T("q.household.sub"),
                       options: ["kids", "lungs", "pregnant", "immune", "none"], multiple: true)
        case .reminders: ReminderPage()
        case .language: LanguagePage()
        case .badges:
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PageTitle(text: T("profile.badges.row"))
                    BadgeGrid(store: badges)
                }
                .padding(Style.gutter)
            }
            .wandBackground()
        case .subscription: corePage([.subscription, .help, .legal, .privacy, .health, .app])
        case .data: corePage([.privacy, .health, .help, .legal, .subscription, .app])
        }
    }

    private func corePage(_ order: [CoreSettingsLayout.Block]) -> some View {
        CoreSettingsView(layout: CoreSettingsLayout(order: order), onDeleteAllData: deleteAll) { EmptyView() }
            .scrollContentBackground(.hidden)
            .wandBackground()
    }

    private func deleteAll() {
        LocalData.deleteAll(context: context, badges: badges, reminders: reminders)
        answers = OnboardingAnswers()
    }

    static func housingText(_ answers: OnboardingAnswers) -> String {
        let value = answers["housing"] ?? ""
        return ["rent", "own_flat", "own_house"].contains(value) ? T("q.housing.\(value)") : T("profile.unknown")
    }

    static func householdText(_ answers: OnboardingAnswers) -> String {
        let list = answers.list("household").filter { ["kids", "lungs", "pregnant", "immune"].contains($0) }
        if list.isEmpty { return answers.list("household").contains("none") ? T("q.household.none") : T("profile.unknown") }
        return list.map { T("q.household.\($0)") }.joined(separator: ", ")
    }
}

/// Eine Frage aus dem Fragebogen einzeln ändern. Gespeichert wird sofort; eine leere Auswahl gibt es nicht,
/// damit der Schutz für empfindliche Menschen nie still wegfällt.
struct AnswerPage: View {
    let id: String
    let title: String
    let note: String
    let options: [String]
    let multiple: Bool
    @State private var chosen: Set<String> = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                PageTitle(text: title)
                Text(note).font(Style.text()).foregroundStyle(Style.mute).fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    ForEach(options, id: \.self) { option in
                        Button { tap(option) } label: {
                            CheckRow(title: T("q.\(id).\(option)"), checked: chosen.contains(option), last: option == options.last)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(Style.gutter)
        }
        .wandBackground()
        .onAppear { chosen = Set(OnboardingStore.load().list(id)) }
    }

    private func tap(_ option: String) {
        chosen = Self.selection(chosen, tapping: option, multiple: multiple)
        var answers = OnboardingStore.load()
        answers[id] = options.filter(chosen.contains).joined(separator: ",")
        OnboardingStore.save(answers)
        Haptics.tick()
    }

    /// „Nichts davon“ und die anderen Antworten schließen sich aus. Die letzte Antwort bleibt stehen.
    static func selection(_ current: Set<String>, tapping option: String, multiple: Bool) -> Set<String> {
        guard multiple, option != "none" else { return [option] }
        var next = current.subtracting(["none"])
        if next.contains(option) { next.remove(option) } else { next.insert(option) }
        return next.isEmpty ? [option] : next
    }
}

/// Zeile zum Auswählen mit Haken.
struct CheckRow: View {
    let title: String
    let checked: Bool
    var last = false

    var body: some View {
        HStack(spacing: 12) {
            Text(title).font(Style.text(17)).foregroundStyle(Style.ink)
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                .opacity(checked ? 1 : 0)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .overlay(alignment: .bottom) { if !last { Hairline() } }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(checked ? .isSelected : [])
    }
}

/// Was wirklich geplant ist: Kontrollfotos mit Datum und die Lüftungszeiten.
struct ReminderPage: View {
    @Environment(\.modelContext) private var context
    @Environment(ReminderCenter.self) private var reminders
    @Query(sort: \Spot.nextCheckAt) private var spots: [Spot]

    private var open: [Spot] { spots.filter { !$0.isResolved && $0.nextCheckAt != nil } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PageTitle(text: T("profile.reminders"))
                if reminders.isDenied {
                    ReminderHint().softCard()
                } else if !reminders.isAllowed {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("rem.ask")).font(Style.text()).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true)
                        Button(T("rem.allow")) {
                            let center = reminders, all = Array(spots)
                            Task { _ = await center.enable(spots: all) }
                        }
                        .buttonStyle(.chalkPrimary)
                    }
                    .softCard()
                }
                ReportCard(title: T("rem.checks")) {
                    if open.isEmpty {
                        Text(T("rem.checks.none")).font(Style.text()).foregroundStyle(Style.mute).fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(open) { spot in
                        Toggle(isOn: Binding(get: { spot.remindsMe && reminders.isAllowed }, set: { set(spot, $0) })) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(spot.title).font(Style.text(17)).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true)
                                Text(status(spot)).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .tint(Style.ink)
                        .disabled(reminders.isDenied)
                        .frame(minHeight: 52)
                    }
                }
                ReportCard(title: T("tab.air")) { AiringReminderToggle(showsHint: false) }
            }
            .padding(Style.gutter)
        }
        .wandBackground()
    }

    private func status(_ spot: Spot) -> String {
        guard let next = spot.nextCheckAt else { return "" }
        if spot.isCheckDue { return T("spot.next.due") }
        return CheckReminder.items(for: spot).isEmpty || !reminders.isAllowed ? T("rem.noDate", next.dayAndMonth) : T("rem.at", next.dayAndMonth)
    }

    private func set(_ spot: Spot, _ on: Bool) {
        spot.remindsMe = on
        try? context.save()
        let center = reminders, all = Array(spots)
        Task { if on { _ = await center.enable(spots: all) } else { await center.sync(spots: all) } }
    }
}

/// Sprache der App, gilt sofort überall. Nur der Weg zurück zur Sprache des iPhones braucht einen Neustart; das steht dann da.
struct LanguagePage: View {
    @AppStorage(AppLanguage.key) private var language = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                PageTitle(text: T("lang.title"))
                VStack(spacing: 0) {
                    ForEach([""] + AppLanguage.codes, id: \.self) { code in
                        Button { AppLanguage.choose(code) } label: {
                            CheckRow(title: code.isEmpty ? T("lang.system") : AppLanguage.nativeName(code),
                                     checked: language == code, last: code == AppLanguage.codes.last)
                        }
                        .buttonStyle(.plain)
                    }
                }
                if AppLanguage.needsRestart {
                    Text(T("lang.restart")).font(Style.text(16, bold: true)).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("lang.footer")).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Style.gutter)
        }
        .wandBackground()
    }
}
