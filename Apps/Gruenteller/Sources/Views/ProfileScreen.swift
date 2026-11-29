import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Tagesziele, Ergänzungen, Erinnerungen und die gemeinsamen Einstellungen des Kerns.
struct ProfileScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @AppStorage("gruen.rem.supplement") private var supplementReminder = false
    @AppStorage("gruen.rem.shopping") private var shoppingReminder = false
    @AppStorage("gruen.rem.blood") private var bloodReminder = false
    @AppStorage("gruen.bloodCheckDone") private var bloodCheckDone = false
    @AppStorage(MealReminder.settingKey) private var mealReminder = false
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]

    /// Einkaufstag (1 = Sonntag … 7 = Samstag, 0 = keiner). Früher im Fragebogen gefragt, jetzt nur hier.
    @AppStorage("gruen.shopDay") private var shopDay = 0
    private var shopWeekday: Int { shopDay > 0 ? shopDay : (OnboardingStore.load().int("shopDay") ?? 0) }

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                targetsSection
                supplementsSection
                remindersSection
            }
            .navigationTitle(T("tab.profile"))
            // Platz unter der letzten Zeile, damit der Foto-Knopf der Menüleiste nichts verdeckt.
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 44) }
        }
    }

    @ViewBuilder
    private var targetsSection: some View {
        if let targets = targetsStore.targets {
            Section {
                Stepper(value: Binding(
                    get: { targets.daily.protein },
                    set: { targetsStore.targets?.daily.protein = $0 }
                ), in: 30...250, step: 5) {
                    LabeledContent(Nutrient.protein.title, value: Nutrient.protein.format(targets.daily.protein))
                }
                Stepper(value: Binding(
                    get: { targets.daily.iron },
                    set: { targetsStore.targets?.daily.iron = $0 }
                ), in: 5...30, step: 1) {
                    LabeledContent(Nutrient.iron.title, value: Nutrient.iron.format(targets.daily.iron))
                }
                ForEach([Nutrient.calcium, .iodine, .b12, .omega3]) { nutrient in
                    LabeledContent(nutrient.title, value: nutrient.format(targets.daily[nutrient]))
                }
                Button(T("profile.redo")) { OnboardingStore.reset() }
            } header: {
                Text(T("profile.targets"))
            } footer: {
                Text(T("plan.source"))
            }
        }
    }

    @ViewBuilder
    private var supplementsSection: some View {
        if let targets = targetsStore.targets {
            Section {
                ForEach(Supplement.allCases) { supplement in
                    Toggle(isOn: Binding(
                        get: { targets.supplements.contains(supplement) },
                        set: { on in
                            var list = targetsStore.targets?.supplements ?? []
                            list.removeAll { $0 == supplement }
                            if on { list.append(supplement) }
                            targetsStore.targets?.supplements = Supplement.allCases.filter { list.contains($0) }
                        }
                    )) {
                        Label(supplement.title, systemImage: supplement.systemImage)
                    }
                }
                if targets.supplements.contains(.b12) {
                    Toggle(T("profile.b12weekly"), isOn: Binding(
                        get: { targets.b12Weekly },
                        set: { targetsStore.targets?.b12Weekly = $0 }
                    ))
                }
            } header: {
                Text(T("profile.supplements"))
            } footer: {
                Text(T("profile.supplements.footer"))
            }
        }
    }

    private var remindersSection: some View {
        Section {
            Toggle(T("profile.rem.supplement"), isOn: $supplementReminder)
                .onChange(of: supplementReminder) { _, on in Task { await updateSupplementReminder(on) } }
            Picker(T("profile.shopDay"), selection: Binding(get: { shopWeekday }, set: { shopDay = $0 })) {
                Text(T("profile.shopDay.none")).tag(0)
                ForEach([2, 3, 4, 5, 6, 7, 1], id: \.self) { day in
                    Text(Calendar.current.weekdaySymbols[day - 1]).tag(day)
                }
            }
            .onChange(of: shopDay) { _, _ in Task { await updateShoppingReminder(shoppingReminder) } }
            if shopWeekday > 0 {
                Toggle(T("profile.rem.shopping"), isOn: $shoppingReminder)
                    .onChange(of: shoppingReminder) { _, on in Task { await updateShoppingReminder(on) } }
            }
            Toggle(T("profile.rem.meal"), isOn: $mealReminder)
                .onChange(of: mealReminder) { _, on in Task { await updateMealReminder(on) } }
            Toggle(T("profile.rem.blood"), isOn: $bloodReminder)
                .onChange(of: bloodReminder) { _, on in Task { await updateBloodReminder(on) } }
        } header: {
            Text(T("profile.reminders"))
        } footer: {
            Text(T("profile.reminders.footer"))
        }
    }

    private func updateSupplementReminder(_ on: Bool) async {
        Reminders.cancel(["gruen.supplement"])
        guard on else { return }
        guard await Reminders.requestPermission() else { supplementReminder = false; return }
        if targetsStore.current.b12Weekly {
            await Reminders.scheduleWeekly(id: "gruen.supplement", weekday: 1, hour: 9, title: "Grünteller", body: T("rem.supplement.weekly"))
        } else {
            await Reminders.scheduleDaily(id: "gruen.supplement", hour: 8, minute: 30, title: "Grünteller", body: T("rem.supplement"))
        }
    }

    /// Am Abend vor dem Einkaufstag (Wochentag: 1 = Sonntag … 7 = Samstag).
    private func updateShoppingReminder(_ on: Bool) async {
        Reminders.cancel(["gruen.shopping"])
        guard on, shopWeekday > 0 else { return }
        guard await Reminders.requestPermission() else { shoppingReminder = false; return }
        let dayBefore = shopWeekday == 1 ? 7 : shopWeekday - 1
        await Reminders.scheduleWeekly(id: "gruen.shopping", weekday: dayBefore, hour: 19, title: "Grünteller", body: T("rem.shopping"))
    }

    private func updateMealReminder(_ on: Bool) async {
        if on, !(await Reminders.requestPermission()) { mealReminder = false }
        await MealReminder.refresh(todayDates: plates.on(.now).map(\.date))
    }

    private func updateBloodReminder(_ on: Bool) async {
        Reminders.cancel(["gruen.blood"])
        guard on else { return }
        guard await Reminders.requestPermission() else { bloodReminder = false; return }
        await Reminders.scheduleOnce(id: "gruen.blood", afterDays: 180, hour: 10, title: "Grünteller", body: T("rem.blood"))
    }

    private func deleteAll() {
        try? context.delete(model: Plate.self)
        try? context.delete(model: SupplementLog.self)
        try? context.delete(model: ShoppingItem.self)
        try? context.save()
        targetsStore.targets = nil
        badges.reset()
        supplementReminder = false
        shoppingReminder = false
        bloodReminder = false
        bloodCheckDone = false
        mealReminder = false
        Reminders.cancel(["gruen.supplement", "gruen.shopping", "gruen.blood", MealReminder.id])
    }
}
