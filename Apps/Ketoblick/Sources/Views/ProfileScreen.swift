import SwiftUI
import SwiftData
import PhotoCore

/// Ich: die Dose mit dem Tagesbudget zum Verstellen, Richtwerte, Erinnerungen, Hilfe und die Einstellungen des Kerns.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @AppStorage("keto.reminders.meals") private var mealReminders = false
    @AppStorage("keto.reminders.week") private var weekReminder = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showHelp = false
    @State private var deleteFailed = false
    @State private var notificationsOff = false
    @Environment(\.openURL) private var openURL
    /// Mit der Praxis vereinbarte Grenze, wie sie im Feld steht.
    @State private var practiceText = ""
    @State private var practiceInvalid = false
    /// Wert unter 50 g, der noch bestätigt werden muss.
    @State private var practiceToConfirm: Double? = UserDefaults.standard.bool(forKey: "shotPracticeConfirm") ? 30 : nil
    @State private var showMeds = false
    @State private var showBody = UserDefaults.standard.bool(forKey: "shotBody")

    private static let reminderIDs = ["keto.lunch", "keto.dinner", "keto.week"]

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .health, .help, .legal]), onDeleteAllData: deleteAll) {
                boxSection
                practiceSection
                goalSection
                medsSection
                remindersSection
                helpSection
                if LookVariant.isTestBuild { lookSection }
            }
            // Zeilen und Dose stehen auf derselben Kante; die Zeile der Dose ist breiter als sie, damit ihr Schatten Platz hat.
            .contentMargins(.horizontal, 4, for: .scrollContent)
            .contentMargins(.top, 8, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .bottomGround()
            .pageGround()
            .navigationTitle(T("tab.profile"))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showHelp) { HelpSheet() }
            .saveFailedAlert($deleteFailed)
        }
    }

    // MARK: Dose mit Budget

    private static let range: ClosedRange<Double> = 15...150

    private func changeBudget(by step: Double) {
        guard let plan = planStore.plan, !plan.insulinCaution else { return }
        let range = Self.range
        let new = min(max(plan.netCarbBudget + step, range.lowerBound), range.upperBound)
        guard new != plan.netCarbBudget else { return }
        var changed = plan
        changed.netCarbBudget = new
        changed.ownBudget = true
        planStore.plan = changed
        Haptics.tick()
    }

    /// Titel auf derselben Kante wie auf „Heute“ und „Verlauf“, darunter die Dose.
    private var boxSection: some View {
        Section {
            PageTitle(T("tab.profile"))
                .listRowInsets(EdgeInsets(top: 0, leading: Metric.margin - 4, bottom: 4, trailing: Metric.margin - 4))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            if let plan = planStore.plan, plan.limit != nil, !plan.insulinCaution {
                budgetBox(plan)
                    .listRowInsets(EdgeInsets(top: 8, leading: Metric.margin - 4, bottom: 30, trailing: Metric.margin - 4))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
        } footer: {
            if let plan = planStore.plan, !plan.allowsLimit || !plan.insulinCaution {
                Text(plan.limit != nil ? T("profile.budget.footer") : plan.pregnancyCaution ? T("profile.budget.pregnant") : T("profile.budget.meds"))
            }
        }
    }

    /// Mit Insulin schlägt die App keine Grenze vor; ein mit der Praxis vereinbarter Wert lässt sich eintragen.
    @ViewBuilder
    private var practiceSection: some View {
        if let plan = planStore.plan, plan.allowsLimit, plan.insulinCaution {
            Section {
                if let limit = plan.practiceLimit {
                    LabeledContent(T("profile.budget"), value: T("unit.g", limit.whole))
                    Button(T("practice.remove"), role: .destructive) { setPractice(nil) }
                } else {
                    LabeledContent(T("profile.budget")) {
                        HStack(spacing: 4) {
                            TextField("–", text: $practiceText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .accessibilityLabel(T("practice.title"))
                            Text("g")
                        }
                    }
                    Button(T("common.save")) {
                        switch KetoPlan.practiceEntry(practiceText) {
                        case .invalid: practiceInvalid = true
                        case .confirm(let value): practiceToConfirm = value
                        case .accepted(let value): setPractice(value)
                        }
                    }
                    .background {
                        // Zweiter Hinweis an einer eigenen Ansicht: Zwei am selben Knopf stören sich.
                        Color.clear.alert(T("practice.confirm.title"), isPresented: Binding(get: { practiceToConfirm != nil }, set: { if !$0 { practiceToConfirm = nil } }),
                                          presenting: practiceToConfirm) { value in
                            Button(T("practice.confirm.yes")) { setPractice(value) }
                            Button(T("common.cancel"), role: .cancel) {}
                        } message: { value in
                            Text(T("practice.confirm.body", value.whole))
                        }
                    }
                    .alert(T("practice.invalid"), isPresented: $practiceInvalid) { Button(T("common.done"), role: .cancel) {} }
                }
            } header: {
                Text(T("practice.title"))
            } footer: {
                Text(T("practice.footer"))
            }
        }
    }

    /// Neues Mittel oder abgesetzt: direkt ändern, ohne den ganzen Fragebogen.
    @ViewBuilder
    private var medsSection: some View {
        if let plan = planStore.plan {
            Section {
                Button(T("meds.change")) { showMeds = true }
                    .sheet(isPresented: $showMeds) { MedsSheet(plan: plan) }
            } header: {
                Text(T("meds.title"))
            } footer: {
                Text(T("meds.footer"))
            }
        }
    }

    private func setPractice(_ value: Double?) {
        guard var plan = planStore.plan else { return }
        plan.practiceLimit = value
        planStore.plan = plan
        practiceText = ""
    }

    private func budgetBox(_ plan: KetoPlan) -> some View {
        let range = Self.range
        return LunchBox(tiles: [], budget: plan.netCarbBudget, style: .light) { _, _ in EmptyView() } free: { _ in
            VStack(spacing: 2) {
                HStack(spacing: 18) {
                    stepButton("minus", isOn: plan.netCarbBudget > range.lowerBound) { changeBudget(by: -5) }
                    Text(plan.netCarbBudget.whole)
                        .font(.system(size: 104, weight: .light))
                        .tracking(-3)
                        .monospacedDigit()
                        .contentTransition(.numericText(value: plan.netCarbBudget))
                        .animation(.snappy, value: plan.netCarbBudget)
                    stepButton("plus", isOn: plan.netCarbBudget < range.upperBound) { changeBudget(by: 5) }
                }
                Text(T("box.perDay")).font(.body)
            }
            .foregroundStyle(Tone.text)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 14)
        }
        .frame(height: 180)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("profile.budget"))
        .accessibilityValue(T("unit.g", plan.netCarbBudget.whole))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: changeBudget(by: 5)
            case .decrement: changeBudget(by: -5)
            @unknown default: break
            }
        }
    }

    private func stepButton(_ symbol: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(isOn ? Tone.text : Tone.ring)
                .frame(width: 44, height: 44)
                .background(Tone.raised, in: Circle())
                .shadow(color: .black.opacity(0.14), radius: 3, y: 1)
                .contentShape(Circle())
        }
        // In einer Liste nur der Knopf selbst, nicht die ganze Zeile.
        .buttonStyle(.borderless)
        .disabled(!isOn)
    }

    // MARK: Richtwerte

    @ViewBuilder
    private var goalSection: some View {
        if let plan = planStore.plan {
            Section {
                if let protein = plan.shownProtein {
                    Stepper(value: Binding(get: { protein }, set: { setProtein($0) }), in: 40...250, step: 5) {
                        LabeledContent(T("macro.protein"), value: T("unit.g", protein.whole))
                    }
                }
                if let fat = plan.shownFat {
                    Stepper(value: Binding(get: { fat }, set: { setFat($0) }), in: 40...250, step: 5) {
                        LabeledContent(T("macro.fat"), value: T("unit.g", fat.whole))
                    }
                }
                if plan.limit != nil, !plan.insulinCaution { LabeledContent(T("profile.style"), value: T("plan.style.\(plan.style.rawValue)")) }
                Button(T("body.title")) { showBody = true }
                    .sheet(isPresented: $showBody) { BodySheet(plan: plan) }
                Button(T("profile.redo")) { OnboardingStore.reset() }
            } header: {
                Text(T("profile.goals"))
            } footer: {
                if plan.showsBodyHint { Text(T("body.footer")) }
            }
        }
    }

    private func setProtein(_ value: Double) {
        guard var plan = planStore.plan else { return }
        plan.proteinTarget = value
        plan.ownProtein = true
        planStore.plan = plan
    }

    private func setFat(_ value: Double) {
        guard var plan = planStore.plan else { return }
        plan.fatTarget = value
        plan.ownFat = true
        planStore.plan = plan
    }

    @ViewBuilder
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
        if notificationsOff {
            Section {
                Text(T("rem.denied"))
                Button(T("rem.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
        }
    }

    /// Fragt erst beim Einschalten. Bei Nein sagt die Seite, was fehlt und wo man es ändert, statt den Schalter nur zurückzustellen.
    private func allowed() async -> Bool {
        let ok = await Reminders.requestPermission()
        notificationsOff = !ok
        return ok
    }

    private var helpSection: some View {
        Section {
            Button(T("profile.help")) { showHelp = true }
        } footer: {
            Text(T("profile.help.footer"))
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookSection: some View {
        Section {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .accessibilityIdentifier("lookVariant")
        }
    }

    private func updateMealReminders(_ on: Bool) async {
        Reminders.cancel(["keto.lunch", "keto.dinner"])
        guard on else { return }
        guard await allowed() else {
            mealReminders = false
            return
        }
        // Während der Frage von iOS wieder ausgeschaltet.
        guard mealReminders else { return }
        await Reminders.scheduleDaily(id: "keto.lunch", hour: 12, minute: 15, title: "Ketoblick", body: T("rem.lunch"))
        await Reminders.scheduleDaily(id: "keto.dinner", hour: 18, minute: 30, title: "Ketoblick", body: T("rem.dinner"))
    }

    private func updateWeekReminder(_ on: Bool) async {
        Reminders.cancel(["keto.week"])
        guard on else { return }
        guard await allowed() else {
            weekReminder = false
            return
        }
        guard weekReminder else { return }
        await Reminders.scheduleWeekly(id: "keto.week", weekday: 1, hour: 18, title: "Ketoblick", body: T("rem.week"))
    }

    private func deleteAll() {
        // Bleibt etwas liegen, sagt die App es, statt „gelöscht“ zu behaupten.
        let isDone = Storage.commit(save: {
            try context.deleteEach(KetoMeal.self)
            try context.save()
        }, undo: { context.rollback() })
        guard isDone else {
            deleteFailed = true
            return
        }
        // Sonst holte „Rückgängig“ gelöschte Daten zurück.
        UndoCenter.shared.clear()
        planStore.plan = nil
        badges.reset()
        mealReminders = false
        weekReminder = false
        lookRaw = LookVariant.classic.rawValue
        Reminders.cancel(Self.reminderIDs)
    }
}
