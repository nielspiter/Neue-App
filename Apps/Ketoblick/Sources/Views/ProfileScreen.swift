import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Tagesbudget und Ziele, Erinnerungen, Hilfe und die gemeinsamen Einstellungen des Kerns.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @AppStorage("keto.reminders.meals") private var mealReminders = false
    @AppStorage("keto.reminders.week") private var weekReminder = false
    @State private var showHelp = false

    private static let reminderIDs = ["keto.lunch", "keto.dinner", "keto.week"]

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                budgetSection
                remindersSection
                helpSection
            }
            .navigationTitle(T("tab.profile"))
            .sheet(isPresented: $showHelp) {
                NavigationStack {
                    HelpResourcesView()
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button(T("common.done")) { showHelp = false }
                            }
                        }
                }
            }
        }
    }

    @ViewBuilder
    private var budgetSection: some View {
        if let plan = planStore.plan {
            Section {
                Stepper(value: Binding(
                    get: { plan.netCarbBudget },
                    set: { planStore.plan?.netCarbBudget = $0 }
                ), in: (plan.pregnancyCaution ? 100 : 15)...150, step: 5) {
                    LabeledContent(T("profile.budget"), value: "\(plan.netCarbBudget.whole) g")
                }
                Stepper(value: Binding(
                    get: { plan.proteinTarget },
                    set: { planStore.plan?.proteinTarget = $0 }
                ), in: 40...250, step: 5) {
                    LabeledContent(T("macro.protein"), value: "\(plan.proteinTarget.whole) g")
                }
                Stepper(value: Binding(
                    get: { plan.fatTarget },
                    set: { planStore.plan?.fatTarget = $0 }
                ), in: 40...250, step: 5) {
                    LabeledContent(T("macro.fat"), value: "\(plan.fatTarget.whole) g")
                }
                LabeledContent(T("profile.style"), value: T("plan.style.\(plan.style.rawValue)"))
                Button(T("profile.redo")) {
                    OnboardingStore.reset()
                }
            } header: {
                Text(T("profile.goals"))
            } footer: {
                Text(plan.pregnancyCaution ? T("profile.budget.pregnant") : T("profile.budget.footer"))
            }
        }
    }

    private var remindersSection: some View {
        Section {
            Toggle(T("profile.rem.meals"), isOn: $mealReminders)
                .onChange(of: mealReminders) { _, on in
                    Task { await updateMealReminders(on) }
                }
            Toggle(T("profile.rem.week"), isOn: $weekReminder)
                .onChange(of: weekReminder) { _, on in
                    Task { await updateWeekReminder(on) }
                }
        } header: {
            Text(T("profile.reminders"))
        } footer: {
            Text(T("profile.reminders.footer"))
        }
    }

    private var helpSection: some View {
        Section {
            Button(T("profile.help")) { showHelp = true }
        } footer: {
            Text(T("profile.help.footer"))
        }
    }

    private func updateMealReminders(_ on: Bool) async {
        Reminders.cancel(["keto.lunch", "keto.dinner"])
        guard on else { return }
        guard await Reminders.requestPermission() else {
            mealReminders = false
            return
        }
        await Reminders.scheduleDaily(id: "keto.lunch", hour: 12, minute: 15, title: "Ketoblick", body: T("rem.lunch"))
        await Reminders.scheduleDaily(id: "keto.dinner", hour: 18, minute: 30, title: "Ketoblick", body: T("rem.dinner"))
    }

    private func updateWeekReminder(_ on: Bool) async {
        Reminders.cancel(["keto.week"])
        guard on else { return }
        guard await Reminders.requestPermission() else {
            weekReminder = false
            return
        }
        await Reminders.scheduleWeekly(id: "keto.week", weekday: 1, hour: 18, title: "Ketoblick", body: T("rem.week"))
    }

    private func deleteAll() {
        try? context.delete(model: KetoMeal.self)
        try? context.save()
        planStore.plan = nil
        badges.reset()
        mealReminders = false
        weekReminder = false
        Reminders.cancel(Self.reminderIDs)
    }
}
