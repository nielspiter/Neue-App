import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Ich“: Kopf mit der eigenen Bilanz, dann drei ruhige Gruppen: Fangbuch, Regeln und Vorlieben, Sprache. Zielfische und
/// Lieblingsköder haben eigene Seiten. Danach Abo, Datenschutz und Löschen aus dem Kern. Keine Zeichen, Werte rechts in einer Farbe.
struct ProfileScreen: View {
    enum MeLink: Hashable { case log, records, backup, targets, baits }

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

    /// Kopf: „41 Fänge“, darunter „9 Arten · seit Mai 2026“. Ohne Fänge ein Satz zum Anfangen.
    private var summaryHeader: some View {
        let head = Self.headline(catches)
        return FangTitle(text: head?.count ?? T("tab.me"), subtitle: head?.detail ?? T("me.summary.empty"))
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
                        .listRowSeparator(.hidden)
                }
                bookSection
                rulesSection
                Section {
                    Picker(T("settings.language"), selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(FangLanguage.codes, id: \.self) { Text(FangLanguage.nativeName($0)).tag($0) }
                    }
                    .tint(FangStyle.sub)
                }
            }
            // Alle Zeilen ohne Zeichen, auch die des Kerns: eine Liste, ein Rand.
            .labelStyle(.titleOnly)
            .contentMargins(.horizontal, 4, for: .scrollContent)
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
                case .targets:
                    ChoicePage(title: T("profile.section.targets"), footer: profile.region.hasProvenRules ? T("profile.targets.footer") : nil,
                               items: FishSpecies.targets, selection: $profile.targets, species: { $0 }, name: \.title)
                case .baits:
                    ChoicePage(title: T("profile.section.baits"), footer: T("profile.baits.footer"),
                               items: Bait.allCases.filter { $0 != .other }, selection: $profile.baits, species: { _ in nil }, name: \.title)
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

    private var bookSection: some View {
        Section {
            NavigationLink(value: MeLink.log) { valueRow(T("me.log"), String(catches.count)) }
            NavigationLink(value: MeLink.records) { valueRow(T("me.records.short"), "") }
            NavigationLink(value: MeLink.backup) { valueRow(T("backup.title"), "") }
        } footer: {
            Text(T("me.book.footer"))
        }
    }

    private var rulesSection: some View {
        Section {
            Picker(T("profile.region"), selection: $profile.region) {
                ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
            }
            .tint(FangStyle.sub)
            NavigationLink {
                SeasonCalendarView(region: profile.region)
            } label: {
                valueRow(T("calendar.title"), "")
            }
            // Ohne belegte Schonzeit gibt es keine Erinnerung, also auch keinen Schalter.
            if profile.region.hasProvenRules { SeasonReminderToggle(profile: profile) }
            NavigationLink(value: MeLink.targets) { valueRow(T("profile.section.targets"), String(profile.targets.count)) }
            NavigationLink(value: MeLink.baits) { valueRow(T("profile.section.baits"), String(profile.baits.count)) }
            ForEach(clubRules, id: \.0) { entry in
                valueRow(T("me.club", entry.0.title), entry.1.summary)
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
    }

    private func valueRow(_ title: String, _ value: String) -> some View {
        FangStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title).font(FangStyle.text(.body)).foregroundStyle(FangStyle.ink)
            Spacer(minLength: 0)
            if !value.isEmpty {
                Text(value).font(FangStyle.text(.body)).foregroundStyle(FangStyle.sub).monospacedDigit()
            }
        }
        .accessibilityElement(children: .combine)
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

/// Auswahl mehrerer Dinge auf eigener Seite (Zielfische, Lieblingsköder): große Zeilen, Haken rechts, Fische mit Zeichnung.
struct ChoicePage<Item: Hashable>: View {
    let title: String
    let footer: String?
    let items: [Item]
    @Binding var selection: [Item]
    /// Fisch zur Zeile, `nil` = nur Text.
    let species: (Item) -> FishSpecies?
    let name: (Item) -> String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                FangTitle(text: title, subtitle: footer).padding(.bottom, 12)
                ForEach(items, id: \.self) { item in
                    row(item)
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 8)
            .padding(.bottom, FangStyle.dockOverhang + 24)
        }
        .fangBackground()
        .fangTopBar()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar { ToolbarItem(placement: .principal) { Text(verbatim: "") } }
    }

    private func row(_ item: Item) -> some View {
        let chosen = selection.contains(item)
        return Button {
            Haptics.tick()
            if chosen { selection.removeAll { $0 == item } } else { selection.append(item) }
        } label: {
            HStack(spacing: 14) {
                if let fish = species(item) { FishThumb(species: fish) }
                Text(name(item)).font(FangStyle.text(.body, bold: chosen)).wholeWords(name(item))
                Spacer(minLength: 0)
                Image(systemName: "checkmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(FangStyle.chartreuse)
                    .opacity(chosen ? 1 : 0)
            }
            .foregroundStyle(FangStyle.ink)
            .frame(minHeight: 56)
            .padding(.vertical, 6)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(chosen ? .isSelected : [])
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
