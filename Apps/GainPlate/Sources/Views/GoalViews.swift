import SwiftUI
import SwiftData
import PhotoCore

/// Zeile mit Zweck („wozu“): Titel, eine Zeile darunter, wofür der Punkt da ist, und rechts der aktuelle Stand.
/// So sieht man in Listen sofort, warum es einen Menüpunkt gibt und wohin er führt.
struct PurposeRow: View {
    @Environment(\.theme) private var theme
    let title: String
    let purpose: String
    let systemImage: String
    var value: String? = nil

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: systemImage)
                .font(.body)
                .foregroundStyle(Color.surfaceSecondary)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(GPText.body.font)
                Text(purpose).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if let value {
                Text(value).font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

/// Eine Zeile oben auf einer Unterseite: wozu sie da ist.
struct PurposeHeader: View {
    let text: String

    var body: some View {
        Text(text)
            .font(GPText.body.font)
            .foregroundStyle(Color.surfaceSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }
}

/// Hinweis mit Hilfe-Adressen in einem Schutzfall, gleich wie im Programm (G-14).
struct GoalSafetyCard: View {
    @Environment(\.theme) private var theme
    let plan: GainPlan
    @State private var showHelp = false

    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Protection(plan: plan).safetyTexts, id: \.self) { text in
                    Text(text).font(GPText.caption.font).fixedSize(horizontal: false, vertical: true)
                }
                Button(T("safety.help")) { showHelp = true }
                    .font(.footnote.weight(.semibold))
                    .buttonStyle(.borderless)
                    .tint(Color.primary)
            }
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView(onClose: { showHelp = false }) }
        }
    }
}

// MARK: Ziel und Tempo

/// Zielgewicht und Tempo ändern, ohne den Fragebogen neu zu machen (Abgleich MacroFactor Nr. 10, 131, 132).
/// Grenzen wie im Fragebogen (BMI 27), Tempo mit empfohlenem Bereich. Ohne Schutzfall folgt das kcal-Ziel dem Tempo.
struct GoalEditorView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]

    @State private var target: Double = 0
    @State private var pace: Double = 0
    @State private var restart = false
    @State private var loaded = false
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    /// Pause (B5): `PL-ZIEL` fragt zuerst „Pause beenden?“.
    @State private var askEndPause = false
    /// Ausgang (131, G-33): nach „Übernehmen“ „So sehen deine Tagesziele jetzt aus“ (`PL-TZ`).
    @State private var saved = false

    /// Aktuelles Gewicht: letzter Trendwert, sonst das Startgewicht.
    private func currentKg(_ plan: GainPlan) -> Double {
        WeightTrend.smooth(weights.map { (date: $0.date, kg: $0.kg) }).last?.kg ?? plan.startWeight
    }

    /// GP-0343 (H3): Sollbereich wie auf „Heute“ (nur mit Schalter), sonst `nil`.
    private func rangeForPace(_ plan: GainPlan) -> Z2TargetRange.Range? {
        guard Z2TargetRange.isOn() else { return nil }
        return Z2TargetRange.current(plan: plan, latest: Z2TargetRange.weighing(weights.last),
                                     protection: GateState.current(plan: plan).protection)
    }

    var body: some View {
        ScrollView {
            if let plan = planStore.plan {
                let current = currentKg(plan)
                // GP-0343 (H3): mit Sollbereich nur Tempi, deren Tagesziel im Bereich bleibt.
                let kcalRange = rangeForPace(plan)
                let paceLimits = Z2TargetRange.paceRange(plan: plan, within: kcalRange)
                let preview = GoalChange.preview(plan: plan, targetWeight: target, pace: pace, currentKg: current,
                                                 targetRange: kcalRange, protectionKg: TargetPriority.weightKg(
                                                    plan: plan, weights: weights.map { (date: $0.date, kg: $0.kg) }))
                let locked: Bool = !ProtectionGate.mayTrigger(.changeGoal, GateState(goalLocked: plan.isGoalLocked))
                VStack(alignment: .leading, spacing: 16) {
                    PurposeHeader(text: T("gx.goal.purpose"))
                    // Sperre (B5): nur lesen, mit Grund und „Sperre ansehen“.
                    if locked { Card(padding: GPSpace.outer) { GoalLockNotice() } }
                    if Protection.showsSafetyNote(plan: plan) { GoalSafetyCard(plan: plan) }
                    HealthNote()
                    OwnTargetQuestions()
                    if !NewSurfaceWording.showsGoalAndPace(plan: plan) {
                        // Neue Oberfläche, Halten oder Körperumbau: kein Zielgewicht, kein Tempo (Prüfliste P16).
                        Card(padding: GPSpace.outer) {
                            Text(T("ns.goal.hold.info"))
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    } else {
                    // GP-0065 (D235): Stufe 2 mit `-z2Pace YES` zeigt Tempo als Zahl mit Schieber und Kasten „etwa am …“;
                    // ohne Argument, in Stufe 1, im Schutzfall und außerhalb des Aufbauens bleibt alles wie bisher.
                    let z2Pace: Bool = Z2Pace.shows(plan: plan, state: GateState.current(plan: plan), on: Z2Pace.isOn())
                    Group {
                        targetCard(plan, current: current, preview: preview)
                        if z2Pace {
                            Z2PaceCard(plan: plan, preview: preview, currentKg: current,
                                       value: Binding(get: { preview.pace }, set: { pace = $0 }), paceLimits: paceLimits)
                        } else {
                            paceCard(plan, preview: preview, limits: paceLimits)
                        }
                        resultCard(plan, preview: preview,
                                   showsEta: Z2Pace.showsEta(z2Pace: z2Pace, stage2: SurfaceStyle.isStage2(), plan: plan))
                        restartCard(current: current)
                    }
                    .disabled(locked)
                    if saved {
                        savedCard
                    } else if !locked {
                        Button(T("gx.goal.save")) {
                            planStore.plan = GoalChange.apply(preview, to: plan, currentKg: current, restart: restart)
                            HealthAnswer.noteTargetWeight(planStore.plan)
                            Haptics.success()
                            withAnimation { saved = true }
                        }
                        .surfacePrimaryButton()
                        .disabled(!changed(plan, preview))
                    }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .onAppear {
                    guard !loaded else { return }
                    target = plan.targetWeight
                    pace = plan.weeklyGainKg
                    loaded = true
                    if WeeklyCheckSettings.decode(checkSettingsData).isPaused(now: .now) { askEndPause = true }
                }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .alert(T("prot4.pause.ask"), isPresented: $askEndPause) {
            Button(T("prot4.plan.endPause")) {
                var settings = WeeklyCheckSettings.decode(checkSettingsData)
                settings.pausedUntil = nil
                checkSettingsData = settings.encoded
            }
            Button(T("prot4.pause.keep"), role: .cancel) {}
        } message: {
            Text(T("prot4.pause.ask.d"))
        }
        .navigationTitle(T("gx.goal.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Nach dem Speichern: was jetzt gilt und der benannte nächste Schritt zu den Tageszielen.
    private var savedCard: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("own4.goal.saved"), systemImage: "checkmark.circle")
                    .font(GPText.section.font)
                Text(GoalText.validFrom(restart: false))
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                NavigationLink {
                    DailyTargetsView()
                } label: {
                    Label(T("own4.goal.toTargets"), systemImage: "arrow.right")
                        .font(GPText.section.font)
                }
                Button(T("bk9.close")) { dismiss() }
                    .font(GPText.body.font)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func changed(_ plan: GainPlan, _ preview: GoalChange.Preview) -> Bool {
        restart || abs(preview.targetWeight - plan.targetWeight) > 0.01 || abs(preview.pace - plan.weeklyGainKg) > 0.001
    }

    private func targetCard(_ plan: GainPlan, current: Double, preview: GoalChange.Preview) -> some View {
        let range = GoalLimits.guardedTargetRange(plan: plan, currentKg: current)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("gx.goal.target")).font(GPText.section.font).foregroundStyle(Color.surfaceSecondary)
                Stepper(value: Binding(get: { preview.targetWeight }, set: { target = $0 }),
                        in: range, step: GoalLimits.targetStep) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(preview.targetWeight.oneDecimal)
                            .font(theme.font(.largeTitle, weight: .bold))
                            .monospacedDigit()
                            .contentTransition(.numericText(value: preview.targetWeight))
                        Text("kg").font(.title3).foregroundStyle(Color.surfaceSecondary)
                    }
                }
                Text(T(plan.isLosing ? "all1.goal.target.range" : "gx.goal.target.range", range.lowerBound.oneDecimal, range.upperBound.oneDecimal, current.oneDecimal))
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                // Paket P9 (G-A12): ruhig sagen, warum das Ziel nicht tiefer geht.
                if let reason = preview.guardReason {
                    Text(T(reason == .targetUnderBMI ? "p9.goal.underBMI" : "p9.goal.belowCurrent"))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func paceCard(_ plan: GainPlan, preview: GoalChange.Preview, limits: ClosedRange<Double>) -> some View {
        let range = Z2TargetRange.sliderRange(limits, plan: plan)
        let recommended = GoalLimits.recommendedPace(plan: plan)
        let value = preview.pace.formatted(.number.precision(.fractionLength(2)))
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("gx.goal.pace")).font(GPText.section.font).foregroundStyle(Color.surfaceSecondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(value)
                        .font(theme.font(.largeTitle, weight: .bold))
                        .monospacedDigit()
                    Text(T("gx.goal.pace.unit")).font(.title3).foregroundStyle(Color.surfaceSecondary)
                }
                PaceTrack(value: Binding(get: { preview.pace }, set: { pace = $0 }), range: range, recommended: recommended)
                    .disabled(!Z2TargetRange.sliderMovable(limits))
                Text(T("gx.goal.pace.recommended",
                       recommended.lowerBound.formatted(.number.precision(.fractionLength(2))),
                       recommended.upperBound.formatted(.number.precision(.fractionLength(2)))))
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if !preview.paceRecommended {
                    Label(preview.pace > recommended.upperBound
                          ? T(plan.isLosing ? "all1.goal.pace.fast" : "gx.goal.pace.fast") : T("gx.goal.pace.slow"),
                          systemImage: "info.circle")
                        .font(GPText.caption.font)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if Protection(plan: plan).isActive {
                    Text(T("gx.goal.pace.calm")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// `showsEta`: aus, wenn die Tempo-Karte von Stufe 2 das Datum schon im Kasten zeigt (GP-0065).
    private func resultCard(_ plan: GainPlan, preview: GoalChange.Preview, showsEta: Bool = true) -> some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("gx.goal.result")).font(GPText.section.font)
                if showsEta {
                    LabeledContent(T("gx.goal.eta"),
                                   value: T("gx.goal.eta.value", preview.weeks,
                                            preview.goalDate.formatted(.dateTime.month(.wide).year())))
                }
                if !Protection.goalChangeAdjustsKcal(plan: plan) {
                    Text(T("gx.goal.kcal.protected")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else if plan.style == .manual {
                    Text(T("gx.goal.kcal.manual")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    LabeledContent(T("gx.goal.kcal"),
                                   value: T("gx.goal.kcal.value", plan.kcalTarget.whole, preview.kcalTarget.whole))
                        .monospacedDigit()
                    OwnCarbsLine(move: TargetPriority.carbsMove(from: plan, to: GoalChange.apply(preview, to: plan, currentKg: plan.startWeight,
                                                                                                 restart: false)), plan: plan)
                        .font(GPText.caption.font)
                    Text(T(plan.isLosing ? "all1.goal.kcal.d" : "gx.goal.kcal.d")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if preview.targetCapped {
                    Text(T(plan.isLosing ? "all1.goal.capped" : "gx.goal.capped")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // „Gilt ab …“ vor dem Speichern (G-33): ab heute, frühere Tage und Einträge bleiben, wie sie waren.
                Divider()
                Label(GoalText.validFrom(restart: restart), systemImage: "calendar")
                    .font(GPText.caption.font)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func restartCard(current: Double) -> some View {
        Card(padding: GPSpace.outer) {
            Toggle(isOn: $restart) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("gx.goal.restart"))
                    Text(T("gx.goal.restart.d", current.oneDecimal)).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(theme.accent)
        }
    }
}

/// Tempo-Regler mit hinterlegtem empfohlenem Bereich (ruhige Fläche, keine Ampel).
struct PaceTrack: View {
    @Environment(\.theme) private var theme
    @Binding var value: Double
    let range: ClosedRange<Double>
    let recommended: ClosedRange<Double>
    /// Vorlesehinweis (nur Stufe 2, D251); leer = unverändert wie Stufe 1.
    var hint: String = ""

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                let width = geo.size.width
                let span = max(range.upperBound - range.lowerBound, 0.01)
                let low = CGFloat((min(max(recommended.lowerBound, range.lowerBound), range.upperBound) - range.lowerBound) / span)
                let high = CGFloat((min(max(recommended.upperBound, range.lowerBound), range.upperBound) - range.lowerBound) / span)
                Capsule()
                    .fill(theme.accent.opacity(0.14))
                    .frame(width: max((high - low) * width, 0), height: 6)
                    .offset(x: low * width)
            }
            .frame(height: 6)
            Slider(value: $value, in: range, step: GoalLimits.paceStep)
                .tint(theme.accent)
                .accessibilityLabel(T("gx.goal.pace"))
                .accessibilityValue(T("gx.goal.pace.a11y", value.formatted(.number.precision(.fractionLength(2)))))
                .accessibilityHint(hint)
        }
    }
}

// MARK: Zielverlauf

/// Frühere Ziele und Planänderungen mit Datum (Abgleich MacroFactor Nr. 131). Nur auf dem iPhone.
/// `PL-ZV` mit Filter (F8, 93): alle / Tagesziel / Nährstoff. Aus `FS-NAE-D` „Frühere Ziele“ vorgefiltert auf einen
/// Nährstoff. Schutzmatrix V3: zahlenarm Fassungen mit Datum ohne Zahlen, Schutzfall nur Datum und Art (ohne Nährstoffe).
struct GoalHistoryView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var records: [GoalRecord] = []
    @State private var nutrientChanges: [NutrientTargetChange] = []
    @State private var filter: GoalTimeline.Filter
    /// Vorgefiltert auf einen Nährstoff (aus `FS-NAE-D`); „Alle Nährstoffe“ hebt es auf.
    @State private var nutrientKey: String?

    init(filter: GoalTimeline.Filter = .all, nutrientKey: String? = nil) {
        _filter = State(initialValue: nutrientKey == nil ? filter : .nutrients)
        _nutrientKey = State(initialValue: nutrientKey)
    }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    var body: some View {
        let state: GateState = gate
        let goals: [GoalRecord] = GoalHistory.display(records, plan: planStore.plan)
        let filters: [GoalTimeline.Filter] = GoalTimeline.filters(state)
        let active: GoalTimeline.Filter = filters.contains(filter) ? filter : .all
        let items: [GoalTimeline.Item] = GoalTimeline.items(records: goals, nutrientChanges: nutrientChanges,
                                                            filter: active, nutrientKey: nutrientKey, state: state)
        let values: Bool = GoalTimeline.showsValues(state)
        List {
            Section {
                PurposeHeader(text: T("gx.history.purpose"))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
            }
            Section {
                Picker(T("own4.zv.filter"), selection: $filter) {
                    ForEach(filters) { item in Text(item.title).tag(item) }
                }
                .pickerStyle(.segmented)
                if active == .nutrients, let nutrientKey, let spec = NutrientCatalog.spec(nutrientKey) {
                    HStack {
                        Text(T("own4.zv.only", NutrientCatalog.title(spec))).font(GPText.body.font)
                        Spacer()
                        Button(T("own4.zv.allNutrients")) { self.nutrientKey = nil }
                            .font(GPText.section.font)
                            .buttonStyle(.borderless)
                    }
                }
            }
            Section {
                if items.isEmpty {
                    Text(T("own4.zv.empty")).foregroundStyle(Color.surfaceSecondary)
                }
                ForEach(items) { item in
                    switch item.kind {
                    case .goal(let record): row(record, calm: !values)
                    case .nutrient(let change): nutrientRow(change, values: values)
                    }
                }
            } footer: {
                Text(T("gx.history.footer"))
            }
        }
        .navigationTitle(T("gx.history.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            records = GoalHistory.load()
            nutrientChanges = NutrientTargets.history()
        }
    }

    /// Geändertes Nährstoffziel; ohne Zahlen nur Datum und Art.
    private func nutrientRow(_ change: NutrientTargetChange, values: Bool) -> some View {
        let spec: NutrientSpec = NutrientCatalog.spec(change.key) ?? NutrientCatalog.alcohol
        let target = NutrientTarget(low: change.low, high: change.high)
        let detail: String
        if target.isEmpty {
            detail = T("own4.zv.nutrient.off")
        } else if values {
            detail = NutrientTargets.text(target, unit: spec.unit)
        } else {
            detail = T("own4.zv.nutrient.changed")
        }
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: "leaf")
                .foregroundStyle(Color.surfaceSecondary)
                .frame(width: 24)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("own4.zv.nutrient.title", NutrientCatalog.title(spec))).font(GPText.section.font)
                    Spacer(minLength: 8)
                    Text(change.date.formatted(.dateTime.day().month(.abbreviated).year()))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                }
                Text(detail)
                    .font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    private func row(_ record: GoalRecord, calm: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol(record.kind))
                .foregroundStyle(Color.surfaceSecondary)
                .frame(width: 24)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline) {
                    Text(title(record.kind)).font(GPText.section.font)
                    Spacer(minLength: 8)
                    Text(record.date.formatted(.dateTime.day().month(.abbreviated).year()))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                }
                Text(detail(record, calm: calm))
                    .font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    private func symbol(_ kind: GoalRecord.Kind) -> String {
        switch kind {
        case .newPlan: return "flag"
        case .restart: return "arrow.counterclockwise"
        case .goal: return "scope"
        case .pace: return "speedometer"
        case .kcal: return "slider.horizontal.3"
        case .weeklyCheck: return "arrow.triangle.2.circlepath"
        case .program: return "chart.bar.xaxis"
        case .budget: return "calendar"
        case .training: return "figure.strengthtraining.traditional"
        case .phase: return "equal.circle"
        case .lock: return "lock"
        }
    }

    private func title(_ kind: GoalRecord.Kind) -> String {
        switch kind {
        case .newPlan: return T("gx.history.k.newPlan")
        case .restart: return T("gx.history.k.restart")
        case .goal: return T("gx.history.k.goal")
        case .pace: return T("gx.history.k.pace")
        case .kcal: return T("gx.history.k.kcal")
        case .weeklyCheck: return T("gx.history.k.weekly")
        case .program: return T("gx.history.k.program")
        case .budget: return T("gx.history.k.budget")
        case .training: return T("gx.history.k.training")
        case .phase: return T("g29.history.k.phase")
        case .lock: return T("g29.history.k.lock")
        }
    }

    private func pace(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0...2))) }

    /// Was sich geändert hat (davor → danach). In einem Schutzfall ohne kcal-Zahlen.
    private func detail(_ r: GoalRecord, calm: Bool) -> String {
        // Zahlenarm und Schutzfall (V3 `PL-ZV`): nur Datum und Art der Änderung, keine Zahlen.
        if calm { return T("own4.zv.calm") }
        let goalLine = T("gx.history.goalLine", r.targetWeight.oneDecimal, pace(r.weeklyGainKg))
        switch r.kind {
        case .goal:
            if let from = r.fromTargetWeight { return T("gx.history.goalFrom", from.oneDecimal, r.targetWeight.oneDecimal) }
            return goalLine
        case .pace:
            if let from = r.fromWeeklyGainKg { return T("gx.history.paceFrom", pace(from), pace(r.weeklyGainKg)) }
            return goalLine
        case .kcal, .weeklyCheck:
            if calm { return T("gx.history.kcalCalm") }
            if let from = r.fromKcalTarget { return T("gx.history.kcalFrom", from.whole, r.kcalTarget.whole) }
            return T("gx.history.kcalNow", r.kcalTarget.whole)
        case .program:
            let style = ProgramStyle(rawValue: r.style ?? "") ?? .guided
            return T("gx.history.programLine", style.title)
        case .budget:
            return T("gx.history.budgetLine")
        case .training:
            return T("gx.history.trainingLine")
        case .phase:
            switch GoalPhase(rawValue: r.phase ?? "") ?? .gain {
            case .maintain: return r.focus == RecompGoal.raw ? T("recomp.history") : T("g29.history.maintainLine")
            case .define: return T("dec5.history.defineLine")
            case .gain: return T("g29.history.gainLine")
            case .lose: return T("all1.history.loseLine")
            }
        case .lock:
            return r.locked == true ? T("g29.history.lockedLine") : T("g29.history.unlockedLine")
        case .newPlan, .restart:
            return goalLine
        }
    }
}
