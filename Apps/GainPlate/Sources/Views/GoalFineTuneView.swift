import SwiftUI
import PhotoCore

/// Plan › Mein Ziel › „Feineinstellungen zum Ziel“ (Navigationskarte Fassung 3, Teil B5 und F Schritt 1): Wochenbudget,
/// Wochen-Abgleich und Rechnung für den Verbrauch als Abschnitte einer Seite statt drei eigener Seiten, dazu
/// „Fragebogen neu beantworten“. Für Kenner, nichts davon ist nötig: wer die Seite nie öffnet, hat eine vollständige App.
struct GoalFineTuneView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    /// Abschnitt, zu dem die Seite beim Öffnen springt (Bildschirmfotos und Treffer der Einstellungssuche).
    var focus: Focus? = nil

    /// Fester Anker eines Abschnitts (`FunctionRoute.anchor`).
    enum Focus: String { case budget, check, expenditure, floor, redo }

    private var locked: Bool { planStore.plan?.isGoalLocked ?? false }

    var body: some View {
        ScrollViewReader { reader in
            List {
                Section {
                    PurposeHeader(text: T("plan3.fine.purpose"))
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
                }
                // Sperre (B5): Zielberechnung nur lesen, mit Grund und „Sperre ansehen“.
                if locked {
                    Section { GoalLockNotice() }
                }
                Section {
                    WeekBudgetContent(showsPurpose: false)
                        .disabled(locked)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                        .id(Focus.budget.rawValue)
                } header: {
                    groupHeader(T("gx.budget.title"), T("gx.budget.purpose"))
                }
                Section {
                    EmptyView()
                } header: {
                    groupHeader(T("plan3.fine.check"), T("gx.check.purpose"))
                        .id(Focus.check.rawValue)
                }
                WeeklyCheckSections()
                    .disabled(locked)
                Section {
                    EmptyView()
                } header: {
                    groupHeader(T("plan3.fine.exp"), T("gx.exp.purpose"))
                        .id(Focus.expenditure.rawValue)
                }
                ExpenditureSections()
                    .disabled(locked)
                // Untergrenze (Nr. 12, entschieden 30.11.2026): bleibt immer, nur die Stufe ist wählbar, nie „keine“.
                Section {
                    floorPicker
                        .disabled(locked)
                } header: {
                    groupHeader(T("dec5.floor.title"), T("dec5.floor.purpose"))
                        .id(Focus.floor.rawValue)
                } footer: {
                    Text(T(LoseRules.visibleKey("dec5.floor.d")))
                }
                Section {
                    Button(T("profile.redo")) {
                        OnboardingStore.reset()
                    }
                } header: {
                    groupHeader(T("plan3.fine.redo"), T("plan3.fine.redo.d"))
                        .id(Focus.redo.rawValue)
                }
            }
            .tint(theme.accent)
            .onAppear {
                guard let focus else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    withAnimation { reader.scrollTo(focus.rawValue, anchor: .top) }
                }
            }
        }
        .navigationTitle(T("plan3.fine.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Stufe der Untergrenze; jede Wahl sagt in einem Satz, was sie bewirkt.
    private var floorPicker: some View {
        let current: KcalFloor = planStore.plan.map { KcalFloor.level($0) } ?? .standard
        return ForEach(KcalFloor.allCases) { level in
            Button {
                guard var plan = planStore.plan else { return }
                plan.kcalFloorLevel = level == .standard ? nil : level.rawValue
                planStore.plan = plan
                Haptics.tick()
            } label: {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("dec5.floor.\(level.rawValue)")).foregroundStyle(.primary)
                        Text(T("dec5.floor.\(level.rawValue).d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    if level == current {
                        Image(systemName: "checkmark").foregroundStyle(theme.accent)
                            .accessibilityLabel(T("dec5.floor.chosen"))
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Überschrift eines Abschnitts: Name und darunter in einem Satz, wozu er da ist.
    private func groupHeader(_ title: String, _ purpose: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
                .textCase(nil)
            Text(purpose)
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .textCase(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
    }
}

/// Plan › Mein Ziel › „Trainingstage“: Tage wählen und Zuschlag oben drauf (vorher ein Abschnitt im Profil).
/// Im manuellen Programm gibt es keinen Zuschlag; die Seite sagt dann, wo die Ziele je Tag stehen.
struct TrainingDaysView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        List {
            Section {
                PurposeHeader(text: T("plan3.goal.training.row"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            if let plan = planStore.plan {
                if plan.style == .manual {
                    Section {
                        Text(T("plan3.goal.training.manual"))
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                        NavigationLink(T("program.title")) { ProgramScreen() }
                    }
                } else {
                    trainingSection(plan)
                }
            }
        }
        .tint(theme.accent)
        .navigationTitle(T("training.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Trainingstage mit eigenem Ziel (Vorbild MacroFactor). Ruhetage bleiben beim Grundziel.
    private func trainingSection(_ plan: GainPlan) -> some View {
        Section {
            WeekdayPicker(selected: Binding(
                get: { Set(plan.trainingWeekdays ?? []) },
                set: { days in
                    guard let current = planStore.plan else { return }
                    planStore.plan = TrainingBudget.settingWeekdays(Array(days), on: current)
                }
            ))
            // Nur Zuschlag oben drauf (Entscheidung 30.11.2026, Punkt 4): nie gesperrt, nie umverteilt.
            Stepper(value: Binding(
                get: { plan.trainingExtraKcal ?? 0 },
                set: { kcal in
                    guard let current = planStore.plan else { return }
                    planStore.plan = TrainingBudget.settingExtra(kcal, on: current)
                }
            ), in: 0...600, step: 50) {
                LabeledContent(T("training.extra"), value: "+" + Units.energyText(plan.trainingExtraKcal ?? 0))
            }
            // Gilt zugleich eine eigene Wochenverteilung, sagt ein Satz, wie beides zusammenwirkt.
            if TrainingBudget.shiftActive(plan) && plan.usesWeekShift {
                Label(T("dec5.train.withShift"), systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text(T("training.title"))
        } footer: {
            let extra: Double = plan.trainingExtraKcal ?? 0
            let base: Double = plan.kcalTarget
            let active: Bool = !(plan.trainingWeekdays ?? []).isEmpty && extra > 0
            let first: String = active ? T("training.footer.on", (base + extra).whole, base.whole) : T("training.footer.off")
            // Zuschlag oben drauf: kein anderer Tag bekommt deshalb weniger, die Woche wird nie umverteilt.
            Text(first + " " + T("dec5.train.onTop"))
        }
    }
}

/// Plan › Mein Ziel › „Tagesziele“: Kalorien und Eiweiß (im geführten Programm direkt hier), darunter
/// „Wer die Zahlen festlegt“ (Programm: Geführt, Gemeinsam, Selbst) mit den Zielen je Wochentag.
struct DailyTargetsView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @AppStorage(NutrientTargets.storageKey) private var targetsRaw = ""
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    /// Anker `more` (Suche „Nährstoffziel“, 92): gleich zu „Weitere Nährstoffziele“.
    let focus: String?
    @State private var editing: NutrientKeyItem?

    init(focus: String? = nil) {
        self.focus = focus
    }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                  planLocked: planStore.plan?.isGoalLocked ?? false)
    }

    @AppStorage(SafetyNotice.storageKey) private var safetyNotice = ""

    /// N8: Was hier eingestellt wird, gilt als selbst gesetzt.
    private func setOwn(_ field: NutritionGoalField, _ change: (inout GainPlan) -> Void) {
        guard var plan = planStore.plan else { return }
        change(&plan)
        planStore.plan = OwnTargets.marking([field], in: plan)
    }

    var body: some View {
        ScrollViewReader { reader in
        List {
            Section {
                PurposeHeader(text: T("plan3.goal.targets.row"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            Section { HealthNote(inList: true) }
            if let plan = planStore.plan, !OwnTargets.questions(plan).isEmpty {
                Section { OwnTargetQuestions(inList: true) }
            }
            // N10: Hebt der Schutz ein hier eingetragenes Tagesziel an, steht der Grund gleich da.
            if !safetyNotice.isEmpty { Section { SafetyNoticeCard() } }
            if let plan = planStore.plan {
                if plan.isGoalLocked {
                    Section { GoalLockNotice() }
                }
                if plan.style == .guided && NewSurface.isOn {
                    // Neue Oberfläche: vier Zeilen, die Rechnung geht immer auf (`NutritionGoalEdit`).
                    if Z2GoalCards.isOn() {
                        // Stufe 2 (D258): Karten mit Einheit, „Speichern“ unten, Rückgängig.
                        Z2GoalCardsSection(plan: plan)
                    } else {
                        NewNutritionGoalsSection(plan: plan)
                    }
                } else if plan.style == .guided {
                    Section {
                        Stepper(value: Binding(
                            get: { plan.kcalTarget },
                            set: { value in setOwn(.kcal) { $0.kcalTarget = value } }
                        ), in: 1500...6000, step: 50) {
                            LabeledContent(T("macro.kcal"), value: Units.energyText(plan.kcalTarget))
                        }
                        .disabled(plan.isGoalLocked)
                        Stepper(value: Binding(
                            get: { plan.proteinTarget },
                            set: { value in setOwn(.protein) { $0.proteinTarget = value } }
                        ), in: 40...300, step: 5) {
                            LabeledContent(T("macro.protein"), value: "\(plan.proteinTarget.whole) g")
                        }
                        .disabled(plan.isGoalLocked)
                    } header: {
                        Text(T("plan3.goal.targets.base"))
                    } footer: {
                        if Protection.showsSafetyNote(plan: plan) { Text(T("protect.profile.footer")) }
                    }
                } else {
                    Section {
                        Text(T("plan3.goal.targets.inProgram"))
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                // GP-0355 (I32): Programmstil ab Werk der Testversion im Archiv (bleibt, wenn schon ein anderer Stil gilt).
                if Z2ProfileTen.showsProgramStyle(plan: plan) {
                Section {
                    NavigationLink {
                        ProgramScreen()
                    } label: {
                        PurposeRow(title: T("plan3.goal.who"), purpose: T("plan3.goal.who.d"),
                                   systemImage: "chart.bar.xaxis", value: plan.style.title)
                    }
                } footer: {
                    // „Speichern“ wirkt ab heute (C0 `PL-TZ`: Ziele ab Datum).
                    Text(ValidFrom.today())
                }
                }
            }
            if !Z2ProfileTen.showsMoreNutrients(focus: focus) {
                // GP-0355 (I33): „Weitere Nährstoffziele“ ab Werk der Testversion im Archiv.
                EmptyView()
            } else if NewSurface.isOn && focus != "more" {
                // Neue Oberfläche: die lange Nährstoffliste auf einer eigenen Seite statt direkt hier.
                Section {
                    NavigationLink {
                        List { moreSection }
                            .tint(theme.accent)
                            .navigationTitle(T("own4.tz.more"))
                            .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        Text(T("own4.tz.more"))
                    }
                }
            } else {
                moreSection
            }
            // GP-0355 (I32): „Zielverlauf“ ab Werk der Testversion im Archiv.
            if Z2ProfileTen.showsGoalHistory() {
            Section {
                // Weiter: „Zielverlauf“ (C0 `PL-TZ`), gefiltert auf die Tagesziele.
                NavigationLink {
                    GoalHistoryView(filter: .dailyTargets)
                } label: {
                    PurposeRow(title: T("plan3.page.goalHistory"), purpose: T("own4.tz.history.d"),
                               systemImage: "clock.arrow.circlepath")
                }
            }
            }
        }
        .onAppear {
            guard focus == "more" else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { reader.scrollTo("more", anchor: .top) }
        }
        }
        .tint(theme.accent)
        .navigationTitle(T("plan3.goal.targets"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editing) { item in
            NutrientTargetEditor(key: item.id)
        }
    }

    /// `PL-TZ#Weitere` „Weitere Nährstoffziele“ (92): der eine Ort für eigene Nährstoff-Ziele. `FS-NAE-D`
    /// „Ziel ändern“ öffnet denselben Editor mit dem Nährstoff. Im Schutzfall ausgeblendet; zahlenarm ein ruhiger Satz.
    @ViewBuilder
    private var moreSection: some View {
        let state: GateState = gate
        if ProtectionGate.shows(.nutrients, state) {
            Section {
                if ProtectionGate.showsNumbers(.nutrients, state) {
                    let overrides: [String: NutrientTarget] = NutrientTargets.overrides(targetsRaw)
                    ForEach(NutrientCatalog.all, id: \.key) { spec in
                        moreRow(spec, overrides: overrides)
                    }
                } else {
                    Text(T("own4.tz.more.calm"))
                        .font(.subheadline)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } header: {
                Text(T("own4.tz.more"))
            } footer: {
                Text(T("own4.tz.more.d"))
            }
            .id("more")
        }
    }

    private func moreRow(_ spec: NutrientSpec, overrides: [String: NutrientTarget]) -> some View {
        let target: NutrientTarget? = NutrientTargets.effective(spec.key, overrides: overrides, plan: planStore.plan)
        let own: Bool = overrides[spec.key] != nil
        let value: String = target.map { NutrientTargets.text($0, unit: spec.unit) } ?? T("nutrx.target.none")
        return Button {
            editing = NutrientKeyItem(id: spec.key)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(NutrientCatalog.title(spec)).foregroundStyle(.primary)
                    if own {
                        Text(T("own4.tz.more.own")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    }
                }
                Spacer(minLength: 8)
                Text(value).font(.subheadline).foregroundStyle(Color.surfaceSecondary).monospacedDigit()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(planStore.plan?.isGoalLocked ?? false)
    }
}
