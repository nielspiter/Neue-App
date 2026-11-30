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
    enum Focus: String { case budget, check, expenditure, redo }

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

    /// Überschrift eines Abschnitts: Name und darunter in einem Satz, wozu er da ist.
    private func groupHeader(_ title: String, _ purpose: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
                .textCase(nil)
            Text(purpose)
                .font(.footnote)
                .foregroundStyle(.secondary)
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
    /// Hinweis, wenn der Trainingstag-Zuschlag die Umverteilung ausgeschaltet hat (G-29).
    @State private var trainingNote: String?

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
                    let result = TrainingBudget.settingWeekdays(Array(days), on: current)
                    planStore.plan = result.plan
                    if result.turnedOffShift { trainingNote = T("g29.exclusive.shiftOff") }
                }
            ))
            // Ist „Wochensumme umverteilen“ aktiv, ist der Zuschlag gesperrt, mit Grund und Weg (C0 `PL-TRAIN`).
            let shiftLocked: Bool = TrainingBudget.shiftActive(plan)
            Stepper(value: Binding(
                get: { plan.trainingExtraKcal ?? 0 },
                set: { kcal in
                    guard let current = planStore.plan else { return }
                    let result = TrainingBudget.settingExtra(kcal, on: current)
                    planStore.plan = result.plan
                    if result.turnedOffShift { trainingNote = T("g29.exclusive.shiftOff") }
                }
            ), in: 0...600, step: 50) {
                LabeledContent(T("training.extra"), value: "+" + Units.energyText(plan.trainingExtraKcal ?? 0))
            }
            .disabled(shiftLocked)
            if shiftLocked {
                VStack(alignment: .leading, spacing: 6) {
                    Label(T("prot4.train.locked"), systemImage: "lock")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    NavigationLink {
                        GoalFineTuneView(focus: .budget)
                    } label: {
                        Text(T("prot4.train.toWeek")).font(.footnote.weight(.semibold))
                    }
                }
            }
            // Zuschlag und Umverteilung nie zugleich (G-29): sagen, was eben ausgeschaltet wurde oder gerade gilt.
            if let trainingNote {
                Label(trainingNote, systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else if shiftLocked && !(plan.trainingWeekdays ?? []).isEmpty {
                Label(T("g29.exclusive.shiftOn"), systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text(T("training.title"))
        } footer: {
            let extra: Double = plan.trainingExtraKcal ?? 0
            let base: Double = plan.kcalTarget
            let active: Bool = !(plan.trainingWeekdays ?? []).isEmpty && extra > 0
            let first: String = active ? T("training.footer.on", (base + extra).whole, base.whole) : T("training.footer.off")
            // Zuschlag oben drauf (G-29): kein anderer Tag bekommt deshalb weniger; Umverteilen ist ein eigener Regler.
            Text(first + " " + T("g29.training.onTop"))
        }
    }
}

/// Plan › Mein Ziel › „Tagesziele“: Kalorien und Eiweiß (im geführten Programm direkt hier), darunter
/// „Wer die Zahlen festlegt“ (Programm: Geführt, Gemeinsam, Selbst) mit den Zielen je Wochentag.
struct DailyTargetsView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        List {
            Section {
                PurposeHeader(text: T("plan3.goal.targets.row"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            if let plan = planStore.plan {
                if plan.isGoalLocked {
                    Section { GoalLockNotice() }
                }
                if plan.style == .guided {
                    Section {
                        Stepper(value: Binding(
                            get: { plan.kcalTarget },
                            set: { planStore.plan?.kcalTarget = $0 }
                        ), in: 1500...6000, step: 50) {
                            LabeledContent(T("macro.kcal"), value: Units.energyText(plan.kcalTarget))
                        }
                        .disabled(plan.isGoalLocked)
                        Stepper(value: Binding(
                            get: { plan.proteinTarget },
                            set: { planStore.plan?.proteinTarget = $0 }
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
                Section {
                    NavigationLink {
                        ProgramScreen()
                    } label: {
                        PurposeRow(title: T("plan3.goal.who"), purpose: T("plan3.goal.who.d"),
                                   systemImage: "chart.bar.xaxis", value: plan.style.title)
                    }
                }
            }
        }
        .tint(theme.accent)
        .navigationTitle(T("plan3.goal.targets"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
