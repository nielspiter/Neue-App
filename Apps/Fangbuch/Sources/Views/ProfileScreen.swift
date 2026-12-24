import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Ich“ (eigener Bereich wie im Leitbild): oben Fangbuch und Rekorde, darunter Bundesland, Zielfische,
/// Schonzeit-Erinnerungen, Lieblingsköder und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    enum MeLink: Hashable { case log, records, backup }

    @Environment(\.modelContext) private var context
    @Query private var catches: [Catch]
    @State private var path: [MeLink] = []
    @Environment(BadgeStore.self) private var badges
    @AppStorage(FangLanguage.key) private var language = ""
    @State private var profile = AnglerProfile(answers: OnboardingStore.load())
    let onScan: () -> Void

    private var clubRules: [(FishSpecies, ClubRule)] {
        FishSpecies.selectable.compactMap { species in ClubRules.rule(for: species).map { (species, $0) } }
    }

    /// Kopf nach Entwurf v3 Ich (Platz 1): „Dein Fangbuch · nur auf diesem iPhone“, groß „41 Fänge“,
    /// darunter „9 Arten · seit Mai 2026“ und die Messbrett-Leiste. Ohne Fänge ein Satz zum Anfangen.
    private var summaryHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("me.head.kicker"))
                .font(FangStyle.label(13))
            if let head = Self.headline(catches) {
                Text(head.count)
                    .font(FangStyle.display(56, relativeTo: .largeTitle))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(head.detail)
                    .font(FangStyle.display(24, relativeTo: .title2, bold: true))
            } else {
                Text(T("me.summary.empty"))
                    .font(FangStyle.text(.body))
                    .padding(.vertical, 6)
            }
            FangRuler().padding(.top, 6)
        }
        .foregroundStyle(FangStyle.ink)
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    /// Zahl und Zeile für den Kopf: („41 Fänge“, „9 Arten · seit Mai 2026“), ohne Fänge `nil`.
    static func headline(_ catches: [Catch]) -> (count: String, detail: String)? {
        guard let first = catches.map(\.date).min() else { return nil }
        let since = first.formatted(.dateTime.month(.wide).year().locale(FangLanguage.locale))
        return (T("me.head.count", catches.count), T("me.head.detail", CatchInsights.speciesCount(catches), since))
    }

    /// „41 Fänge · 9 Arten · seit Mai 2026“; ohne Fänge ein Satz zum Anfangen.
    static func summary(_ catches: [Catch]) -> String {
        guard let first = catches.map(\.date).min() else { return T("me.summary.empty") }
        let since = first.formatted(.dateTime.month(.wide).year().locale(FangLanguage.locale))
        return T("me.summary", catches.count, CatchInsights.speciesCount(catches), since)
    }

    var body: some View {
        NavigationStack(path: $path) {
            // Entwurf Profil-A1: Kopf mit Fänge · Arten, dann Gruppen Regeln, Fangbuch, Konto (Abo-Block des Kerns danach).
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    summaryHeader
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
                }
                Section {
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(FangLanguage.codes, id: \.self) { Text(FangLanguage.nativeName($0)).tag($0) }
                    } label: {
                        Label(T("settings.language"), systemImage: "character.bubble")
                    }
                }
                Section {
                    Picker(T("profile.region"), selection: $profile.region) {
                        ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                    }
                    NavigationLink {
                        SeasonCalendarView(region: profile.region)
                    } label: {
                        Label(T("calendar.title"), systemImage: "calendar")
                    }
                    // Ohne belegte Schonzeit gibt es keine Erinnerung, also auch keinen Schalter.
                    if profile.region.hasProvenRules { SeasonReminderToggle(profile: profile) }
                    ForEach(clubRules, id: \.0) { entry in
                        LabeledContent {
                            Text(entry.1.summary)
                        } label: {
                            Label(T("me.club", entry.0.title), systemImage: "person.3")
                        }
                    }
                } header: {
                    Text(T("me.section.rules"))
                } footer: {
                    if let table = RulesTables.table(for: profile.region) {
                        Link(table.coverageText, destination: table.sourceURL)
                            .font(.footnote)
                            .multilineTextAlignment(.leading)
                    } else {
                        Text(T("rules.notVerified", profile.region.phrase))
                    }
                }
                Section {
                    NavigationLink(value: MeLink.log) {
                        Label(T("me.log"), systemImage: "book.closed")
                    }
                    .badge(catches.count)
                    NavigationLink(value: MeLink.records) {
                        Label(T("me.records"), systemImage: "trophy")
                    }
                    .badge(CatchInsights.speciesCount(catches))
                    NavigationLink(value: MeLink.backup) {
                        Label(T("backup.title"), systemImage: "externaldrive")
                    }
                    LabeledContent {
                        Text(T("me.badges.count", badges.unlocked.count, badges.all.count))
                    } label: {
                        Label(T("me.badges"), systemImage: "rosette")
                    }
                } header: {
                    Text(T("me.section.book"))
                } footer: {
                    Text(T("me.book.footer"))
                }
                Section {
                    ForEach(FishSpecies.targets) { species in
                        Toggle(isOn: toggle(species, in: \.targets)) { Text(species.title) }
                    }
                } header: {
                    Text(T("profile.section.targets"))
                } footer: {
                    if profile.region.hasProvenRules { Text(T("profile.targets.footer")) }
                }
                Section {
                    ForEach(Bait.allCases.filter { $0 != .other }) { bait in
                        Toggle(isOn: toggle(bait, in: \.baits)) { Label(bait.title, systemImage: bait.symbol) }
                    }
                } header: {
                    Text(T("profile.section.baits"))
                } footer: {
                    Text(T("profile.baits.footer"))
                }
            }
            .scrollContentBackground(.hidden)
            .fangBackground()
            .fangTopBar(line: false)
            .navigationTitle(T("tab.me"))
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                // Nach dem Einlesen einer Sicherung stehen Bundesland, Zielfische und Köder neu im Speicher.
                profile = AnglerProfile(answers: OnboardingStore.load())
                if let link = ScreenshotSupport.startLink, path.isEmpty { path = [link] }
            }
            .navigationDestination(for: MeLink.self) { link in
                switch link {
                case .log: LogView(onScan: onScan, embedded: true)
                case .records: RecordsView(onScan: onScan, embedded: true)
                case .backup: BackupView()
                }
            }
            .onChange(of: profile) { _, new in
                var answers = OnboardingStore.load()
                new.apply(to: &answers)
                OnboardingStore.save(answers)
                // Neues Bundesland ohne belegte Schonzeit: Der Schalter verschwindet, also auch die alten Termine.
                if !new.region.hasProvenRules, UserDefaults.standard.bool(forKey: SeasonReminders.enabledKey) {
                    Task { await SeasonReminders.reschedule(profile: new, port: .silent) }
                }
            }
        }
    }

    private func toggle<Item: Equatable>(_ item: Item, in path: WritableKeyPath<AnglerProfile, [Item]>) -> Binding<Bool> {
        Binding(
            get: { profile[keyPath: path].contains(item) },
            set: { on in
                if on {
                    if !profile[keyPath: path].contains(item) { profile[keyPath: path].append(item) }
                } else {
                    profile[keyPath: path].removeAll { $0 == item }
                }
            }
        )
    }

    private func deleteAll() {
        do {
            try CatchStore.deleteEverything(context: context, badges: badges)
            FangLanguage.syncSystem()
        } catch {
            UserDefaults.standard.set(true, forKey: LocalData.deleteFailedKey)
        }
    }
}

/// Was die App neben den Fängen auf dem iPhone merkt.
enum LocalData {
    /// Wird mit „Alle Daten löschen“ entfernt. Die Zähler der Bestimmungen (`AnalysisQuota`) bleiben, das sagt der Löschdialog.
    static let keys = [WaterView.waterKey, Bait.storageKey, ClubRules.storageKey, SeasonReminders.enabledKey, FangLanguage.key]

    /// Merker für die Meldung „Nicht gelöscht“ (nur bis zum Schließen der Meldung an).
    static let deleteFailedKey = "fangbuch.deleteFailed"

    static func clear(_ defaults: UserDefaults = .standard) {
        for key in keys { defaults.removeObject(forKey: key) }
    }
}
