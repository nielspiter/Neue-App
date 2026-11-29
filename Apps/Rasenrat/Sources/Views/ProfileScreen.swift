import SwiftUI
import SwiftData
import PhotoCore
import UniformTypeIdentifiers

/// Profil: Angaben zum Rasen ändern, Abzeichen, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var profile = LawnProfile(answers: OnboardingStore.load())
    @State private var backupURL: URL?
    @State private var importing = false
    @State private var restoreMessage: String?

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.use"), selection: $profile.use) {
                        ForEach(LawnUse.allCases) { use in
                            Label(T("use.\(use.rawValue)"), systemImage: use.symbol).tag(use)
                        }
                    }
                    Picker(T("profile.sun"), selection: $profile.sun) {
                        ForEach(Sun.allCases) { sun in Text(T("sun.\(sun.rawValue)")).tag(sun) }
                    }
                    Picker(T("profile.soil"), selection: $profile.soil) {
                        ForEach(Soil.allCases) { soil in Text(T("soil.\(soil.rawValue)")).tag(soil) }
                    }
                    Picker(T("profile.climate"), selection: $profile.climate) {
                        ForEach(Climate.allCases) { climate in Text(T("climate.\(climate.rawValue)")).tag(climate) }
                    }
                    Picker(T("profile.mower"), selection: $profile.mower) {
                        ForEach(Mower.allCases) { mower in Text(T("mower.\(mower.rawValue)")).tag(mower) }
                    }
                    Stepper(value: $profile.area, in: 10...3000, step: 10) {
                        HStack {
                            Text(T("profile.area"))
                            Spacer()
                            Text("\(Int(profile.area)) m²").foregroundStyle(.secondary).monospacedDigit()
                        }
                    }
                } header: {
                    Text(T("profile.section.lawn"))
                } footer: {
                    Text(T("profile.lawn.footer"))
                }
                Section {
                    if let backupURL {
                        ShareLink(item: backupURL) {
                            Label(T("backup.share"), systemImage: "square.and.arrow.up")
                        }
                    } else {
                        Button {
                            backupURL = try? Backup.writeFile(context: context)
                        } label: {
                            Label(T("backup.make"), systemImage: "externaldrive.badge.plus")
                        }
                    }
                    Button { importing = true } label: {
                        Label(T("backup.restore"), systemImage: "arrow.down.doc")
                    }
                } header: {
                    Text(T("backup.section"))
                } footer: {
                    Text(T("backup.footer"))
                }
                Section(T("profile.badges")) {
                    BadgeGrid(store: badges)
                        .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
                }
            }
            .navigationTitle(T("tab.profile"))
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                restore(result)
            }
            .alert(T("backup.restore"), isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
                Button(T("common.done")) { restoreMessage = nil }
            } message: {
                Text(restoreMessage ?? "")
            }
            .onChange(of: profile) { _, new in
                var answers = OnboardingStore.load()
                new.apply(to: &answers)
                OnboardingStore.save(answers)
            }
        }
    }

    private func restore(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let backup = try? Backup.decode(data) else {
            restoreMessage = T("backup.failed")
            return
        }
        let counts = backup.restore(into: context)
        profile = LawnProfile(answers: OnboardingStore.load())
        Achievements.evaluate(context: context, badges: badges)
        restoreMessage = counts.total == 0 ? T("backup.nothing") : T("backup.done", counts.checks, counts.marks + counts.entries)
    }

    private func deleteAll() {
        try? context.delete(model: LawnCheck.self)
        try? context.delete(model: CareMark.self)
        try? context.delete(model: DiaryEntry.self)
        PackValue.reset()
        backupURL = nil
        try? context.save()
        badges.reset()
        CareReminders.cancelAll()
        UserDefaults.standard.removeObject(forKey: CareReminders.storageKey)
    }
}

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab calendar`).
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func demo() -> LawnAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoLawn", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return (try? JSONDecoder().decode(LawnAnalysis.self, from: data))?.cleaned
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<LawnCheck>())) ?? 0) == 0,
              let demo = demo() else { return }
        let calendar = Calendar.current
        func ago(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: .now) ?? .now }

        // Erfundener Verlauf: Die Stelle am Zaun wird über die Wochen besser.
        let history: [(days: Int, moss: TraitLevel, density: TraitLevel, headline: String)] = [
            (days: 63, moss: .weak, density: .weak, headline: T("demo.h.1")),
            (days: 42, moss: .weak, density: .fair, headline: T("demo.h.2")),
            (days: 21, moss: .fair, density: .fair, headline: T("demo.h.3"))
        ]
        for entry in history {
            var analysis = demo
            analysis.headline = entry.headline
            analysis.traits.moss.level = entry.moss
            analysis.traits.density.level = entry.density
            analysis.weeds = []
            let check = LawnCheck(analysis: analysis, mode: .lawn, spot: T("demo.spot"), photo: nil)
            check.date = ago(entry.days)
            context.insert(check)
        }
        let latest = LawnCheck(analysis: demo, mode: .lawn, spot: T("demo.spot"), photo: nil)
        latest.date = ago(2)
        context.insert(latest)

        let month = calendar.component(.month, from: .now)
        let year = calendar.component(.year, from: .now)
        let profile = LawnProfile(answers: OnboardingStore.load())
        let tasks = CareCalendar.tasks(profile: profile, problems: Set(demo.problems.map(\.kind)), southern: Hemisphere.isSouthern())
        // Alles aus den Vormonaten gilt als erledigt.
        for task in tasks where task.months.allSatisfy({ $0 < month }) {
            context.insert(CareMark(taskID: task.id, year: year))
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}
