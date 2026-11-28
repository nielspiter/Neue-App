import SwiftUI
import SwiftData
import PhotoCore

/// Profil mit den gemeinsamen Einstellungen, Haushalt und Abzeichen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var spots: [Spot]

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
