import SwiftUI
import SwiftData
import Charts
import PhotoCore

// MARK: Wochenbudget

/// Wochenbudget (Abgleich MacroFactor Nr. 14, 129): Summe der Woche und kcal zwischen den Tagen verschieben,
/// ohne die Summe zu ändern. Wirkt über `GainPlan.targets(on:)` auf Heute, Tagebuch, Wochenplan und Einblicke.
struct WeekBudgetView: View {
    var body: some View {
        ScrollView {
            WeekBudgetContent()
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(T("gx.budget.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Inhalt des Wochenbudgets (Karten). Steht als eigene Seite und als Abschnitt in „Feineinstellungen zum Ziel“.
struct WeekBudgetContent: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    /// Zweck-Zeile oben; im Abschnitt der Feineinstellungen steht sie schon in der Überschrift.
    var showsPurpose: Bool = true
    /// Betrag der Vorlagen (kcal mehr an den gewählten Tagen).
    @State private var amount: Double = 300

    var body: some View {
        Group {
            if let plan = planStore.plan {
                VStack(alignment: .leading, spacing: 16) {
                    if showsPurpose { PurposeHeader(text: T("gx.budget.purpose")) }
                    if !Protection.allowsBudgetShift(plan: plan) {
                        GoalSafetyCard(plan: plan)
                        Card(padding: GPSpace.outer) {
                            Text(T("gx.budget.protected")).font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    } else {
                        totalCard(plan)
                        // Paket P4: nicht gegessene kcal auf den nächsten Tag (ab Werk aus).
                        RolloverCard(plan: plan)
                        if plan.style == .manual {
                            Card(padding: GPSpace.outer) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(T("gx.budget.manual")).font(.subheadline)
                                        .fixedSize(horizontal: false, vertical: true)
                                    NavigationLink(T("program.title")) { ProgramScreen() }
                                        .font(.subheadline.weight(.semibold))
                                        .tint(theme.accent)
                                }
                            }
                        } else {
                            shiftCard(plan)
                            if plan.usesWeekShift || plan.weekShift != nil { daysCard(plan) }
                        }
                    }
                }
            }
        }
    }

    // MARK: Summe und Woche als Säulen

    private func totalCard(_ plan: GainPlan) -> some View {
        let week = WeekBudget.week(of: .now, plan: plan)
        let average = week.total / 7
        let calendar = Calendar.current
        let logged = loggedThisWeek(week.days.map { $0.date })
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("gx.budget.week")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(week.total.whole).font(theme.font(.largeTitle, weight: .bold)).monospacedDigit()
                        Text("kcal").font(.title3).foregroundStyle(Color.surfaceSecondary)
                    }
                    Text(T("gx.budget.avg", average.insightStep(10).whole))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                }
                Chart {
                    ForEach(Array(week.days.enumerated()), id: \.offset) { _, day in
                        let isToday = calendar.isDateInToday(day.date)
                        BarMark(x: .value("Tag", day.date, unit: .day), y: .value("kcal", day.kcal))
                            .foregroundStyle(GPNutrient.kcal.color.opacity(isToday ? 0.9 : 0.45))
                            .cornerRadius(4)
                    }
                    RuleMark(y: .value("Schnitt", average))
                        .foregroundStyle(Color.secondary)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                    }
                }
                .chartYAxis(.hidden)
                .frame(height: 130)
                .accessibilityLabel(T("gx.budget.chart.a11y", week.total.whole))
                if plan.usesWeekShift {
                    Text(T("gx.budget.sameSum")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if logged.days > 0 {
                    Divider()
                    // Einzahl „an 1 Tag“ (Befund 3 der Bildschirmfotos Welle 2–4).
                    Text(BudgetText.logged(kcal: logged.kcal.insightStep(50).whole, days: logged.days))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Diese Woche erfasst (nur Tage mit Einträgen; offene Tage sind unbekannt, keine Restzahl).
    private func loggedThisWeek(_ days: [Date]) -> (kcal: Double, days: Int) {
        let calendar = Calendar.current
        var kcal = 0.0, count = 0
        for day in days where day <= .now {
            let list = meals.filter { calendar.isDate($0.date, inSameDayAs: day) }
            guard !list.isEmpty else { continue }
            kcal += list.totals.kcal
            count += 1
        }
        return (kcal, count)
    }

    // MARK: Verschieben

    private func shiftCard(_ plan: GainPlan) -> some View {
        let on = plan.weekShift != nil
        let trainingOn: Bool = TrainingBudget.extraActive(plan)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                Toggle(isOn: Binding(get: { on }, set: { value in setShift(value ? WeekBudget.zero() : nil) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("gx.budget.shift"))
                        Text(T("gx.budget.shift.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .tint(theme.accent)
                // Training verteilt die Woche nie um (Entscheidung 30.11.2026, Punkt 4): hier steht nur die eigene Wahl.
                Text(trainingOn ? T("dec5.budget.training.on") : T(Stage2Wording.key("dec5.budget.training.off")))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if on {
                    Divider()
                    Stepper(value: $amount, in: 100...WeekBudget.maxShift, step: WeekBudget.step) {
                        LabeledContent(T("gx.budget.amount"), value: "+\(amount.whole) kcal")
                    }
                    HStack(spacing: 8) {
                        ForEach(WeekBudget.presets) { preset in
                            presetButton(presetTitle(preset), preset, plan)
                        }
                    }
                    Text(T("gx.budget.presets.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func presetTitle(_ preset: WeekBudget.Preset) -> String {
        switch preset {
        case .weekend: return T("gx.budget.preset.weekend")
        case .even: return T("gx.budget.preset.even")
        }
    }

    private func presetButton(_ title: String, _ preset: WeekBudget.Preset, _ plan: GainPlan) -> some View {
        Button(title) {
            let limits = WeekBudget.limits(dayBase: WeekBudget.dayBase(plan: plan))
            setShift(WeekBudget.preset(preset, amount: amount, limits: limits))
            Haptics.tick()
        }
        .buttonStyle(.bordered).tint(Color.primary)
        .controlSize(.small)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
    }

    private func daysCard(_ plan: GainPlan) -> some View {
        let base = WeekBudget.dayBase(plan: plan)
        let limits = WeekBudget.limits(dayBase: base)
        let shifts = plan.weekShift ?? WeekBudget.zero()
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("gx.budget.days")).font(theme.font(.headline, weight: .semibold))
                ForEach(WeekBudget.order, id: \.self) { weekday in
                    let i = weekday - 1
                    let shift = shifts.indices.contains(i) ? shifts[i] : 0
                    Stepper(onIncrement: {
                        setShift(WeekBudget.adjusting(plan.weekShift, weekday: weekday, by: WeekBudget.step, limits: limits))
                    }, onDecrement: {
                        setShift(WeekBudget.adjusting(plan.weekShift, weekday: weekday, by: -WeekBudget.step, limits: limits))
                    }) {
                        HStack {
                            Text(Calendar.current.weekdaySymbols[i])
                            Spacer(minLength: 8)
                            VStack(alignment: .trailing, spacing: 0) {
                                Text("\((base[i] + shift).whole) kcal").monospacedDigit()
                                Text(signed(shift)).font(.caption).foregroundStyle(Color.surfaceSecondary).monospacedDigit()
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    .accessibilityValue(T("gx.budget.day.a11y", (base[i] + shift).whole, signed(shift)))
                }
                Text(T("gx.budget.days.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
        }
    }

    private func signed(_ value: Double) -> String {
        value == 0 ? "±0" : (value > 0 ? "+" : "−") + abs(value).whole
    }

    private func setShift(_ shifts: [Double]?) {
        guard let plan = planStore.plan else { return }
        // Eigene Verteilung; der Trainingstag-Zuschlag bleibt unverändert oben drauf.
        planStore.plan = TrainingBudget.settingShift(shifts, on: plan)
    }
}

// MARK: Wochen-Abgleich einstellen

/// Einstellungen des Wochen-Abgleichs (Abgleich MacroFactor Nr. 138, 142, 144): Wochentag, Bausteine, Pause.
struct WeeklyCheckSettingsView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        let plan = planStore.plan
        List {
            Section {
                PurposeHeader(text: T("gx.check.purpose"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            WeeklyCheckSections()
            Section {
                NavigationLink {
                    GoalModeView()
                } label: {
                    PurposeRow(title: T("g29.title"), purpose: T("g29.row"), systemImage: "lock",
                               value: GoalModeText.short(plan))
                }
                NavigationLink {
                    ExpenditureSettingsView()
                } label: {
                    PurposeRow(title: T("gx.exp.title"), purpose: T("gx.exp.row"), systemImage: "flame")
                }
            } header: {
                Text(T("gx.check.more"))
            }
        }
        .tint(theme.accent)
        .navigationTitle(T("gx.check.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Abschnitte des Wochen-Abgleichs (Wann, Bausteine, Pause). Stehen auf der eigenen Seite und in
/// „Feineinstellungen zum Ziel“ (Stammplatz nach Navigationskarte Fassung 3).
struct WeeklyCheckSections: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @AppStorage(WeeklyCheckSettings.storageKey) private var data = Data()
    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0

    private var settings: WeeklyCheckSettings { WeeklyCheckSettings.decode(data) }

    private func binding<V>(_ path: WritableKeyPath<WeeklyCheckSettings, V>) -> Binding<V> {
        Binding(get: { settings[keyPath: path] }, set: { value in
            var s = settings
            s[keyPath: path] = value
            data = s.encoded
        })
    }

    var body: some View {
        let plan = planStore.plan
        let protected: Bool = !Protection.allowsGoalSuggestion(plan: plan)
        let manual: Bool = plan?.style == .manual
        Group {
            Section {
                Picker(T("gx.check.day"), selection: binding(\.weekday)) {
                    Text(T("gx.check.day.auto")).tag(Int?.none)
                    ForEach(WeekBudget.order, id: \.self) { day in
                        Text(Calendar.current.weekdaySymbols[day - 1]).tag(Int?.some(day))
                    }
                }
            } header: {
                Text(T("gx.check.when"))
            } footer: {
                Text(nextText)
            }
            Section {
                Toggle(isOn: binding(\.showsScale)) {
                    rowText(T("gx.check.scale"), T("gx.check.scale.d"))
                }
                Toggle(isOn: binding(\.showsFood)) {
                    rowText(T("gx.check.food"), T("gx.check.food.d"))
                }
                Toggle(isOn: binding(\.adjustsTarget)) {
                    rowText(T("gx.check.adjust"), T("gx.check.adjust.d"))
                }
                .disabled(protected || manual)
                // Ausgegraut nie ohne Grund (Befund 4 der Bildschirmfotos): Grund in voller Stärke unter dem Schalter,
                // im manuellen Programm mit dem Weg dorthin, wo man das ändert.
                if protected || manual {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(protected ? T("gx.check.adjust.protected") : T("gx.check.adjust.manual"),
                              systemImage: "info.circle")
                            .font(.footnote)
                            .fixedSize(horizontal: false, vertical: true)
                        if manual && !protected {
                            NavigationLink(T("plan3.fix.adjust.program")) { ProgramScreen() }
                                .font(.footnote.weight(.semibold))
                                .tint(theme.accent)
                        }
                    }
                    .padding(.vertical, 2)
                }
            } header: {
                Text(T("gx.check.modules"))
            }
            Section {
                Toggle(isOn: Binding(
                    get: { settings.isPaused() },
                    set: { on in
                        var s = settings
                        s.pausedUntil = on ? Calendar.current.date(byAdding: .day, value: 7, to: .now) : nil
                        data = s.encoded
                    }
                )) {
                    rowText(T("gx.check.pause"), T("gx.check.pause.d"))
                }
                if settings.isPaused() {
                    DatePicker(T("gx.check.pause.until"), selection: Binding(
                        get: { settings.pausedUntil ?? .now },
                        set: { value in
                            var s = settings
                            s.pausedUntil = value
                            data = s.encoded
                        }
                    ), in: Date.now..., displayedComponents: .date)
                }
            } header: {
                Text(T("gx.check.pause.title"))
            }
        }
    }

    private var nextText: String {
        let s = settings
        if weeklyHandled <= 0 { return T("gx.check.next.now") }
        let days = s.daysUntilDue(lastHandled: weeklyHandled)
        guard let next = s.nextDue(lastHandled: weeklyHandled) else { return T("gx.check.next.now") }
        if days == 0 { return T("gx.check.next.today") }
        return T("gx.check.next", next.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)), days)
    }

    private func rowText(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(detail).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: Verbrauch einstellen

/// Wahlmöglichkeiten zum Verbrauch (Abgleich MacroFactor Nr. 119, 123, 124): neue Basis ab Datum, eigene
/// Start-Schätzung, fester Wert. Nur auf dem iPhone; wirkt auf Einblicke (Verbrauch, Bilanz) und den Gewichtstrend.
struct ExpenditureSettingsView: View {
    @Environment(\.theme) private var theme

    var body: some View {
        List {
            Section {
                PurposeHeader(text: T("gx.exp.purpose"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            ExpenditureSections()
        }
        .tint(theme.accent)
        .navigationTitle(T("gx.exp.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Abschnitte zur Rechnung für den Verbrauch (neue Basis, Startwert, fester Wert). Eigene Seite und Abschnitt in
/// „Feineinstellungen zum Ziel“.
struct ExpenditureSections: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ExpenditureSettings.storageKey) private var data = Data()
    @AppStorage(HealthSettings.readSteps) private var readsSteps = false
    /// Schnitt der Schritte der letzten 14 Tage (nur zur Anzeige; gemerkt in `StepsActivity`).
    @State private var stepsAverage: Double? = StepsActivity.stored()

    private var settings: ExpenditureSettings { ExpenditureSettings.decode(data) }

    private func update(_ change: (inout ExpenditureSettings) -> Void) {
        var s = settings
        change(&s)
        data = s.encoded
    }

    var body: some View {
        let s = settings
        Group {
            Section {
                Toggle(T("gx.exp.since"), isOn: Binding(
                    get: { s.dataSince != nil },
                    set: { on in update { $0.dataSince = on ? Calendar.current.startOfDay(for: .now) : nil } }
                ))
                if let since = s.dataSince {
                    DatePicker(T("gx.exp.since.date"), selection: Binding(
                        get: { since },
                        set: { value in update { $0.dataSince = Calendar.current.startOfDay(for: value) } }
                    ), in: ...Date.now, displayedComponents: .date)
                }
            } footer: {
                Text(T("gx.exp.since.d"))
            }
            Section {
                Toggle(T("gx.exp.start"), isOn: Binding(
                    get: { s.startKcal != nil },
                    set: { on in update { $0.startKcal = on ? 2500 : nil } }
                ))
                if let start = s.startKcal {
                    Stepper(value: Binding(get: { start }, set: { value in update { $0.startKcal = value } }),
                            in: ExpenditureSettings.kcalRange, step: 50) {
                        LabeledContent(T("gx.exp.value"), value: "\(start.whole) kcal")
                    }
                }
            } footer: {
                Text(T("gx.exp.start.d"))
            }
            Section {
                Toggle(T("gx.exp.fixed"), isOn: Binding(
                    get: { s.fixedKcal != nil },
                    set: { on in update { $0.fixedKcal = on ? (s.startKcal ?? 2500) : nil } }
                ))
                if let fixed = s.fixedKcal {
                    Stepper(value: Binding(get: { fixed }, set: { value in update { $0.fixedKcal = value } }),
                            in: ExpenditureSettings.kcalRange, step: 50) {
                        LabeledContent(T("gx.exp.value"), value: "\(fixed.whole) kcal")
                    }
                }
            } footer: {
                Text(T("gx.exp.fixed.d"))
            }
            stepsSection(s)
            anticipateSection(s)
            if !s.isDefault {
                Section {
                    Button(T("gx.exp.reset")) { data = ExpenditureSettings().encoded }
                }
            }
        }
        .task(id: s.countsSteps && readsSteps) {
            guard s.countsSteps, readsSteps else { return }
            let days: [HealthMerge.Reading] = await HealthBridge.dailySteps(days: StepsActivity.days)
            let average: Double? = HealthMerge.averageSteps(days)
            StepsActivity.store(average)
            stepsAverage = average
        }
    }

    /// „Schritte berücksichtigen“ (121, entschieden 30.11.2026): sichtbarer Schalter mit Erklärung, ab Werk aus.
    /// Im Schutzfall nicht einschaltbar und nie wirksam, auch wenn früher eingeschaltet (V3).
    @ViewBuilder
    private func stepsSection(_ s: ExpenditureSettings) -> some View {
        let gate: GateState = GateState.current(plan: planStore.plan)
        let allowed: Bool = ProtectionGate.mayTrigger(.stepsInExpenditure, gate)
        Section {
            Toggle(T("dec5.steps.toggle"), isOn: Binding(
                get: { s.countsSteps && allowed },
                set: { on in update { $0.usesSteps = on ? true : nil } }
            ))
            .disabled(!allowed)
            if !allowed {
                Text(T("dec5.steps.protected")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else if s.countsSteps && !readsSteps {
                Text(T("dec5.steps.needHealth")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                NavigationLink(T("dec5.steps.toHealth")) { HealthSettingsView() }
                    .font(.footnote.weight(.semibold))
            } else if s.countsSteps, let average = stepsAverage {
                let factor: Double = StepsActivity.factor(averageSteps: average)
                Text(T("dec5.steps.now", average.whole, factor.formatted(.number.precision(.fractionLength(2)))))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text(T("dec5.steps.title"))
        } footer: {
            Text(T("dec5.steps.d"))
        }
    }

    /// „Ziel vorausdenken“ (122, entschieden 30.11.2026): sichtbarer Schalter mit Erklärung, ab Werk aus.
    @ViewBuilder
    private func anticipateSection(_ s: ExpenditureSettings) -> some View {
        let extra: Double = planStore.plan.map { GoalAnticipation.kcal(plan: $0) } ?? 0
        Section {
            Toggle(T("dec5.ahead.toggle"), isOn: Binding(
                get: { s.anticipatesGoal },
                set: { on in update { $0.anticipates = on ? true : nil } }
            ))
            if s.anticipatesGoal {
                Text(extra > 0 ? T("dec5.ahead.now", extra.whole) : T(LoseRules.visibleKey("dec5.ahead.inactive")))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text(T("dec5.ahead.title"))
        } footer: {
            Text(T(LoseRules.visibleKey("dec5.ahead.d")))
        }
    }
}

/// Texte des Wochenbudgets mit Ein- und Mehrzahl.
enum BudgetText {
    /// „Bisher erfasst: ≈ 2.100 kcal an 1 Tag“ bzw. „… an 3 Tagen“.
    static func logged(kcal: String, days: Int) -> String {
        days == 1 ? T("plan3.fix.budget.loggedOne", kcal) : T("gx.budget.logged", kcal, days)
    }
}
