import SwiftUI
import SwiftData
import PhotoCore

/// Profil mit den gemeinsamen Einstellungen, Haushalt und Abzeichen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var spots: [Spot]
    @AppStorage(AppLanguage.key) private var language = ""

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    let answers = OnboardingStore.load()
                    KeyValueRow(T("profile.housing"), value: Self.housingText(answers), systemImage: "house.fill")
                    KeyValueRow(T("profile.household"), value: Self.householdText(answers), systemImage: "person.2.fill")
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.home"))
                } footer: {
                    Text(T("profile.home.footer"))
                }
                // Sprache der App, sofort wirksam (koordination/SOLL.md, Nachtrag 04:40).
                Section {
                    Picker(selection: $language) {
                        Text(T("lang.system")).tag("")
                        ForEach(AppLanguage.codes, id: \.self) { code in
                            Text(AppLanguage.nativeName(code)).tag(code)
                        }
                    } label: {
                        Label(T("lang.title"), systemImage: "globe")
                    }
                } footer: {
                    Text(T("lang.footer"))
                }
                // Was gespeichert ist, auf einen Blick (alles nur auf diesem iPhone).
                Section {
                    KeyValueRow(T("profile.data.open"), value: "\(spots.filter { $0.resolvedAt == nil }.count)", systemImage: "mappin.and.ellipse")
                    KeyValueRow(T("profile.data.resolved"), value: "\(spots.filter { $0.resolvedAt != nil }.count)", systemImage: "checkmark.seal")
                    KeyValueRow(T("profile.data.photos"), value: "\(spots.reduce(0) { $0 + $1.checks.count })", systemImage: "photo.stack")
                } header: {
                    Text(T("profile.data"))
                } footer: {
                    Text(T("profile.data.footer"))
                }
                // Ehrliche Grenzen der App, damit niemand eine Einschätzung für ein Gutachten hält.
                Section {
                    Label(T("profile.limits.1"), systemImage: "camera.viewfinder")
                    Label(T("profile.limits.2"), systemImage: "ruler")
                    Label(T("profile.limits.3"), systemImage: "stethoscope")
                } header: {
                    Text(T("profile.limits"))
                }
                Section {
                    BadgeGrid(store: badges)
                        .padding(.vertical, 6)
                } header: {
                    Text(T("profile.badges", "\(badges.unlocked.count)", "\(badges.all.count)"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        for spot in spots { Reminders.cancel(["wandklar.recheck.\(spot.id.uuidString)"]) }
        try? context.delete(model: SpotCheck.self)
        try? context.delete(model: Spot.self)
        try? context.delete(model: ClimateReading.self)
        try? context.save()
        badges.reset()
        Reminders.cancel(AiringLog.reminderIDs)
        AiringLog.reset()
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
