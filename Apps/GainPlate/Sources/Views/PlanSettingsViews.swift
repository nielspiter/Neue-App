import SwiftUI
import SwiftData
import Charts
import PhotoCore

// MARK: Wochenbudget

/// Wochenbudget (Abgleich MacroFactor Nr. 14, 129): Summe der Woche und kcal zwischen den Tagen verschieben,
/// ohne die Summe zu ändern. Wirkt über `GainPlan.targets(on:)` auf Heute, Tagebuch, Wochenplan und Einblicke.
struct WeekBudgetView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    /// Betrag der Vorlagen (kcal mehr an den gewählten Tagen).
    @State private var amount: Double = 300
    /// Hinweis, wenn das Einschalten den Trainingstag-Zuschlag ausgeschaltet hat (G-29).
    @State private var note: String?

    var body: some View {
        ScrollView {
            if let plan = planStore.plan {
                VStack(alignment: .leading, spacing: 16) {
                    PurposeHeader(text: T("gx.budget.purpose"))
                    if !Protection.allowsBudgetShift(plan: plan) {
                        GoalSafetyCard(plan: plan)
                        Card {
                            Text(T("gx.budget.protected")).font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    } else {
                        totalCard(plan)
                        if plan.style == .manual {
                            Card {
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
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(T("gx.budget.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Summe und Woche als Säulen

    private func totalCard(_ plan: GainPlan) -> some View {
        let week = WeekBudget.week(of: .now, plan: plan)
        let average = week.total / 7
        let calendar = Calendar.current
        let logged = loggedThisWeek(week.days.map { $0.date })
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("gx.budget.week")).font(.caption).foregroundStyle(.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(week.total.whole).font(theme.font(.largeTitle, weight: .bold)).monospacedDigit()
                        Text("kcal").font(.title3).foregroundStyle(.secondary)
                    }
                    Text(T("gx.budget.avg", average.insightStep(10).whole))
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Chart {
                    ForEach(Array(week.days.enumerated()), id: \.offset) { _, day in
                        let isToday = calendar.isDateInToday(day.date)
                        BarMark(x: .value("Tag", day.date, unit: .day), y: .value("kcal", day.kcal))
                            .foregroundStyle(theme.accent.opacity(isToday ? 0.9 : 0.45))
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
                    Text(T("gx.budget.sameSum")).font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if logged.days > 0 {
                    Divider()
                    Text(T("gx.budget.logged", logged.kcal.insightStep(50).whole, logged.days))
                        .font(.footnote).foregroundStyle(.secondary)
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
        let training = plan.trainingWeekdays ?? []
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                Toggle(isOn: Binding(get: { on }, set: { value in setShift(value ? WeekBudget.zero() : nil) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("gx.budget.shift"))
                        Text(T("gx.budget.shift.d")).font(.footnote).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .tint(theme.accent)
                if !on && TrainingBudget.extraActive(plan) {
                    Text(T("g29.exclusive.extraOn")).font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if on {
                    Divider()
                    Stepper(value: $amount, in: 100...WeekBudget.maxShift, step: WeekBudget.step) {
                        LabeledContent(T("gx.budget.amount"), value: "+\(amount.whole) kcal")
                    }
                    HStack(spacing: 8) {
                        ForEach(WeekBudget.availablePresets(plan: plan)) { preset in
                            presetButton(presetTitle(preset), preset, plan)
                        }
                    }
                    Text(T("gx.budget.presets.d")).font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    // Zwei getrennte Regler (G-29): der Trainingstag-Zuschlag kommt oben drauf, hier wird nur umverteilt.
                    if let note {
                        Label(note, systemImage: "info.circle")
                            .font(.footnote)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !training.isEmpty {
                        Text(plan.isMaintaining ? T("g29.budget.training.maintain") : T("g29.budget.training.gain"))
                            .font(.footnote).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private func presetTitle(_ preset: WeekBudget.Preset) -> String {
        switch preset {
        case .weekend: return T("gx.budget.preset.weekend")
        case .training: return T("gx.budget.preset.training")
        case .even: return T("gx.budget.preset.even")
        }
    }

    private func presetButton(_ title: String, _ preset: WeekBudget.Preset, _ plan: GainPlan) -> some View {
        Button(title) {
            let limits = WeekBudget.limits(dayBase: WeekBudget.dayBase(plan: plan))
            setShift(WeekBudget.preset(preset, amount: amount, trainingWeekdays: plan.trainingWeekdays ?? [], limits: limits))
            Haptics.tick()
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
    }

    private func daysCard(_ plan: GainPlan) -> some View {
        let base = WeekBudget.dayBase(plan: plan)
        let limits = WeekBudget.limits(dayBase: base)
        let shifts = plan.weekShift ?? WeekBudget.zero()
        return Card {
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
                                Text(signed(shift)).font(.caption).foregroundStyle(.secondary).monospacedDigit()
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    .accessibilityValue(T("gx.budget.day.a11y", (base[i] + shift).whole, signed(shift)))
                }
                Text(T("gx.budget.days.d")).font(.footnote).foregroundStyle(.secondary)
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
        // Zuschlag und Umverteilung nie zugleich (G-29): Einschalten nimmt den Zuschlag zurück und sagt es.
        let result = TrainingBudget.settingShift(shifts, on: plan)
        planStore.plan = result.plan
        if result.turnedOffExtra { note = T("g29.exclusive.extraOff") }
    }
}

// MARK: Wochen-Abgleich einstellen

/// Einstellungen des Wochen-Abgleichs (Abgleich MacroFactor Nr. 138, 142, 144): Wochentag, Bausteine, Pause.
struct WeeklyCheckSettingsView: View {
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
        let protected = !Protection.allowsGoalSuggestion(plan: plan)
        List {
            Section {
                PurposeHeader(text: T("gx.check.purpose"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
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
                    rowText(T("gx.check.adjust"), protected ? T("gx.check.adjust.protected")
                            : plan?.style == .manual ? T("gx.check.adjust.manual") : T("gx.check.adjust.d"))
                }
                .disabled(protected || plan?.style == .manual)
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
            Text(detail).font(.footnote).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: Verbrauch einstellen

/// Wahlmöglichkeiten zum Verbrauch (Abgleich MacroFactor Nr. 119, 123, 124): neue Basis ab Datum, eigene
/// Start-Schätzung, fester Wert. Nur auf dem iPhone; wirkt auf Einblicke (Verbrauch, Bilanz) und den Gewichtstrend.
struct ExpenditureSettingsView: View {
    @Environment(\.theme) private var theme
    @AppStorage(ExpenditureSettings.storageKey) private var data = Data()

    private var settings: ExpenditureSettings { ExpenditureSettings.decode(data) }

    private func update(_ change: (inout ExpenditureSettings) -> Void) {
        var s = settings
        change(&s)
        data = s.encoded
    }

    var body: some View {
        let s = settings
        List {
            Section {
                PurposeHeader(text: T("gx.exp.purpose"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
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
            if !s.isDefault {
                Section {
                    Button(T("gx.exp.reset")) { data = ExpenditureSettings().encoded }
                }
            }
        }
        .tint(theme.accent)
        .navigationTitle(T("gx.exp.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
