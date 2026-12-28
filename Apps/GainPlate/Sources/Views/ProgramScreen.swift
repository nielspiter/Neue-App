import SwiftUI
import SwiftData
import PhotoCore

/// Farben je Nährwert im Programm: dieselben wie überall in der App (`GPNutrient`, Etappe 2).
enum ProgramColors {
    static var kcal: Color { GPNutrient.kcal.color }
    static var protein: Color { GPNutrient.protein.color }
    static var fat: Color { GPNutrient.fat.color }
    static var carbs: Color { GPNutrient.carbs.color }
}

/// Ein Tag der Wochenansicht.
private struct ProgramDay: Identifiable {
    let weekday: Int
    let macros: DayMacros
    var id: Int { weekday }
}

/// Programm (Vorbild MacroFactor „Strategie“, für Zunehmen angepasst): Woche als sieben Säulen, Programmstil
/// (Geführt, Kooperativ, Manuell) und Ziele je Wochentag mit Eiweiß in g je kg und Verhältnis Kohlenhydrate zu Fett.
/// Alles bleibt im Plan auf dem iPhone (`PlanStore`).
struct ProgramScreen: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @State private var selectedWeekday = Calendar.current.component(.weekday, from: .now)
    @State private var showHelp = false
    /// Paket P9: Gesundheitsfrage am Regler (erst nach Freigabe des Abnehmens, `EffectProtection.handLossReleased`).
    @AppStorage(LoseHealthCheck.storageKey) private var loseHealth: String = ""

    /// Kalender-Wochentage (1 = Sonntag), Montag zuerst.
    private let order = [2, 3, 4, 5, 6, 7, 1]
    private let columnHeight: CGFloat = 150

    /// Zuletzt gewogenes Gewicht: Bezug für „g je kg“, sobald der Nutzer etwas einstellt.
    private var currentWeight: Double? {
        guard let kg = weights.last?.kg, kg > 0 else { return nil }
        return kg
    }

    var body: some View {
        ScrollView {
            if let plan = planStore.plan {
                VStack(alignment: .leading, spacing: 16) {
                    if Protection.showsSafetyNote(plan: plan) {
                        safetyCard(plan)
                    }
                    weekCard(plan)
                    styleCard(plan)
                    if plan.style.userSetsMacros {
                        editorCard(plan)
                    } else {
                        guidedCard(plan)
                    }
                    Text(weeklyNote(plan))
                        .font(.footnote)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 4)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                // Paket P7 (Nr. 37): auf dem iPad eine lesbare Spalte statt der ganzen Breite.
                .gpReadableWidth()
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(T("program.title"))
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView(onClose: { showHelp = false }) }
        }
    }

    // MARK: Hinweis im Schutzfall

    /// Im Schutzfall darf der Nutzer seine Ziele ändern, der Hinweis mit Hilfe-Adressen steht aber immer darüber (G-14).
    private func safetyCard(_ plan: GainPlan) -> some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Protection(plan: plan).safetyTexts, id: \.self) { text in
                    Text(text).font(.footnote)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("protect.profile.footer")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("safety.help")) { showHelp = true }
                    .font(.footnote.weight(.semibold))
                    .buttonStyle(.borderless)
                    .tint(theme.accent)
            }
        }
    }

    // MARK: Woche als Säulen

    private func weekCard(_ plan: GainPlan) -> some View {
        let days = order.map { ProgramDay(weekday: $0, macros: plan.targets(on: date(for: $0))) }
        let maxKcal = max(days.map(\.macros.kcal).max() ?? 1, 1)
        let selectable = plan.style.userSetsMacros && !plan.usesSameTargetsEveryDay
        let since = (plan.style == .guided ? plan.startDate : (plan.programSince ?? plan.startDate))
            .formatted(.dateTime.day().month(.abbreviated))
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(programName(plan.style)).font(theme.font(.headline, weight: .bold))
                    Text(T("program.since", since)).font(.caption).foregroundStyle(Color.surfaceSecondary)
                }
                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(days) { day in
                        column(day, maxKcal: maxKcal, selectable: selectable)
                    }
                }
                legend
            }
        }
    }

    private func column(_ day: ProgramDay, maxKcal: Double, selectable: Bool) -> some View {
        let m = day.macros
        let total = columnHeight * CGFloat(min(m.kcal / maxKcal, 1))
        let energy = max(m.protein * 4 + m.fat * 9 + m.carbs * 4, 1)
        let selected = selectable && day.weekday == selectedWeekday
        let isToday = day.weekday == Calendar.current.component(.weekday, from: .now)
        return VStack(spacing: 6) {
            Text(m.kcal.whole)
                .font(.system(size: 10, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.vertical, 3)
                .frame(maxWidth: .infinity)
                .background(ProgramColors.kcal.opacity(0.22), in: Capsule())
            VStack(spacing: 2) {
                block(m.protein, letter: T("program.short.protein"), color: ProgramColors.protein,
                      height: total * CGFloat(m.protein * 4 / energy))
                block(m.fat, letter: T("program.short.fat"), color: ProgramColors.fat,
                      height: total * CGFloat(m.fat * 9 / energy))
                block(m.carbs, letter: T("program.short.carbs"), color: ProgramColors.carbs,
                      height: total * CGFloat(m.carbs * 4 / energy))
            }
            .frame(height: columnHeight, alignment: .bottom)
            Text(Calendar.current.veryShortWeekdaySymbols[day.weekday - 1])
                .font(.caption.weight(selected || isToday ? .bold : .regular))
                .frame(width: 28, height: 28)
                .background(selected ? Color.primary : Color.clear, in: Circle())
                .foregroundStyle(selected ? Color(uiColor: .systemBackground) : (isToday ? Color.primary : Color.secondary))
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            guard selectable else { return }
            selectedWeekday = day.weekday
            Haptics.tick()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("program.a11y.day", Calendar.current.weekdaySymbols[day.weekday - 1],
                              m.kcal.whole, m.protein.whole, m.fat.whole, m.carbs.whole))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    @ViewBuilder
    private func block(_ grams: Double, letter: String, color: Color, height: CGFloat) -> some View {
        let h = max(height - 2, 0)
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(color.opacity(0.3))
            .frame(height: h)
            .overlay {
                if h >= 16 {
                    Text("\(grams.whole) \(letter)")
                        .font(.system(size: 10, weight: .semibold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.horizontal, 2)
                }
            }
    }

    private var legend: some View {
        HStack(spacing: 12) {
            legendItem(T("macro.kcal"), ProgramColors.kcal)
            legendItem(T("macro.protein"), ProgramColors.protein)
            legendItem(T("macro.fat"), ProgramColors.fat)
            legendItem(T("macro.carbsShort"), ProgramColors.carbs)
        }
        .font(.caption2)
        .foregroundStyle(Color.surfaceSecondary)
    }

    private func legendItem(_ name: String, _ color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color.opacity(0.6)).frame(width: 7, height: 7)
            Text(name).lineLimit(1).minimumScaleFactor(0.7)
        }
    }

    // MARK: Programmstil

    private func styleCard(_ plan: GainPlan) -> some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("program.style.title")).font(theme.font(.headline, weight: .bold))
                ForEach(ProgramStyle.allCases) { style in
                    styleRow(style, chosen: plan.style == style)
                }
            }
        }
    }

    private func styleRow(_ style: ProgramStyle, chosen: Bool) -> some View {
        Button {
            guard let old = planStore.plan else { return }
            var plan: GainPlan = old
            if let weight = currentWeight { plan.programWeightKg = weight }
            plan.setStyle(style)
            planStore.plan = offered(plan, from: old)
            Haptics.tick()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: style.symbol)
                    .font(.title3)
                    .foregroundStyle(Color.surfaceSecondary)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(style.title).font(.body.weight(.semibold))
                    Text(style.detail).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: chosen ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(chosen ? Color.primary : Color.secondary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(chosen ? Color.primary : Color.secondary.opacity(0.25), lineWidth: chosen ? 2 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    // MARK: Geführt

    private func guidedCard(_ plan: GainPlan) -> some View {
        let today = plan.targets(on: .now)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("program.guided.title")).font(theme.font(.headline, weight: .bold))
                LabeledContent(T("macro.kcal"), value: "\(today.kcal.whole) kcal")
                LabeledContent(T("macro.protein"), value: "\(today.protein.whole) g")
                LabeledContent(T("macro.fat"), value: "\(today.fat.whole) g")
                LabeledContent(T("macro.carbs"), value: "\(today.carbs.whole) g")
                Text(T(Stage2Wording.key("program.guided.d")))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Ziele je Tag (Kooperativ und Manuell)

    private func editorCard(_ plan: GainPlan) -> some View {
        let same = plan.usesSameTargetsEveryDay
        let weekday = same ? Calendar.current.component(.weekday, from: .now) : selectedWeekday
        let day = plan.dayTarget(weekday: weekday)
        let macros = plan.targets(on: date(for: weekday))
        let weight = plan.referenceWeightKg
        let locked = !same && day.locked
        let maxShare = ProgramRules.maxCarbShare(kcal: macros.kcal, proteinPerKg: day.proteinPerKg, weightKg: weight)
        let share = min(day.carbShare, maxShare)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 14) {
                Picker(T("program.days"), selection: Binding(
                    get: { same },
                    set: { value in edit { plan in plan.setSameTargetsEveryDay(value, from: weekday) } }
                )) {
                    Text(T("program.same")).tag(true)
                    Text(T("program.perDay")).tag(false)
                }
                .pickerStyle(.segmented)
                .labelsHidden()

                HStack(spacing: 8) {
                    Text(same ? T("program.allDays") : Calendar.current.weekdaySymbols[weekday - 1])
                        .font(theme.font(.headline, weight: .bold))
                    Spacer(minLength: 4)
                    Button(T("program.resetAll")) {
                        edit { plan in
                            let old: GainPlan = plan
                            plan.resetAllDays()
                            plan = offered(plan, from: old)
                        }
                        Haptics.tick()
                    }
                    .buttonStyle(.bordered).tint(Color.primary)
                    .controlSize(.small)
                    if !same {
                        Button {
                            edit { plan in plan.setLocked(!day.locked, weekday: weekday) }
                            Haptics.tick()
                        } label: {
                            Image(systemName: day.locked ? "lock.fill" : "lock.open")
                        }
                        .buttonStyle(.bordered).tint(Color.primary)
                        .controlSize(.small)
                        .accessibilityLabel(day.locked ? T("program.unlock") : T("program.lock"))
                    }
                }
                if !same {
                    Text(locked ? T("program.locked") : T("program.tapDay"))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Group {
                    kcalRow(plan, day: day, macros: macros)
                    Divider()
                    proteinRow(day: day, macros: macros)
                    Divider()
                    ratioRow(share: share, maxShare: maxShare, macros: macros, weight: weight)
                    // Paket P8 (Nr. 45): Vorlagen setzen nur den Regler „Kohlenhydrate zu Fett“; nie im Schutzfall.
                    // Beim Abnehmen unter BMI 22 ohne „Sehr wenig Kohlenhydrate“ (`DietPreset.offered`).
                    let presets: [DietPreset] = DietPreset.offered(plan: plan, currentKg: currentWeight)
                    if !presets.isEmpty {
                        Divider()
                        DietPresetRow(share: share, maxShare: maxShare, presets: presets) { preset in
                            editDay { target in target.carbShare = preset.share(limitedTo: maxShare) }
                            Haptics.tick()
                        }
                    }
                }
                .disabled(locked)
                .opacity(locked ? 0.5 : 1)
            }
        }
    }

    @ViewBuilder
    private func kcalRow(_ plan: GainPlan, day: DayTarget, macros: DayMacros) -> some View {
        if plan.style.userSetsKcal {
            // Paket P9 (G-A9): Untergrenze, Sperre im Schutzfall und Spielraum (höchstens 10 Prozent unter dem Verbrauch,
            // `EffectProtection.handLeeway`) gelten auch im manuellen Programm.
            let released: Bool = EffectProtection.handLossReleased
            let health: String? = loseHealth.isEmpty ? nil : loseHealth
            VStack(alignment: .leading, spacing: 6) {
                Stepper(value: Binding(
                    get: { day.kcal },
                    set: { value in editDay { target in target.kcal = value } }
                ), in: EffectProtection.manualKcalRange(plan: plan, dayKcal: day.kcal, currentKg: plan.referenceWeightKg,
                                                         healthAnswer: health, released: released),
                   step: ProgramRules.kcalStep) {
                    LabeledContent(T("macro.kcal"), value: "\(day.kcal.whole) kcal")
                }
                if EffectProtection.setsKcalByHand(plan) {
                    handLimitNote(plan, released: released)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                LabeledContent(T("macro.kcal"), value: "\(macros.kcal.whole) kcal")
                Text(T("program.kcal.app"))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Paket P9: ein ruhiger Satz am Regler, warum er nicht tiefer geht. Erst wenn Abnehmen freigegeben ist, einmal die
    /// Gesundheitsfrage; danach gelten die Grenzen des Abnehmens.
    @ViewBuilder
    private func handLimitNote(_ plan: GainPlan, released: Bool) -> some View {
        if Protection(plan: plan).isActive {
            Text(T("p9.program.protected"))
                .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        } else if !released {
            Text(T("p9.program.leeway"))
                .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        } else if loseHealth != LoseHealthCheck.none && loseHealth != LoseHealthCheck.applies {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("p9.program.healthIntro"))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("all1.q.health.title")).font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("all1.q.health.sub")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Button(T("all1.q.health.none")) { HealthProtein.answer(LoseHealthCheck.none, planStore: planStore) }
                    Button(T("all1.q.health.applies")) { HealthProtein.answer(LoseHealthCheck.applies, planStore: planStore) }
                }
                .buttonStyle(.bordered)
                .tint(Color.primary)
            }
        } else {
            Text(T("p9.program.released"))
                .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func proteinRow(day: DayTarget, macros: DayMacros) -> some View {
        let perKg = day.proteinPerKg.formatted(.number.precision(.fractionLength(2)))
        let low = ProgramRules.proteinRange.lowerBound.formatted(.number.precision(.fractionLength(1)))
        let high = ProgramRules.proteinRange.upperBound.formatted(.number.precision(.fractionLength(1)))
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(T("macro.protein")).font(.subheadline.weight(.semibold))
                Spacer()
                Text(T("program.protein.value", perKg, macros.protein.whole))
                    .font(.subheadline)
                    .monospacedDigit()
            }
            Slider(value: Binding(
                get: { day.proteinPerKg },
                set: { value in editDay { target in target.proteinPerKg = (value * 100).rounded() / 100 } }
            ), in: ProgramRules.proteinRange, step: ProgramRules.proteinStep)
            .tint(ProgramColors.protein)
            .accessibilityLabel(T("macro.protein"))
            .accessibilityValue(T("program.protein.value", perKg, macros.protein.whole))
            Text(T("program.protein.range", low, high))
                .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func ratioRow(share: Double, maxShare: Double, macros: DayMacros, weight: Double) -> some View {
        let percent = Int((share * 100).rounded())
        let carbsPerKg = (macros.carbs / max(weight, 1)).formatted(.number.precision(.fractionLength(1)))
        let fatPerKg = (macros.fat / max(weight, 1)).formatted(.number.precision(.fractionLength(1)))
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(T("program.ratio")).font(.subheadline.weight(.semibold))
                Spacer()
                Text(T("program.ratio.value", String(percent)))
                    .font(.subheadline)
                    .monospacedDigit()
            }
            Slider(value: Binding(
                get: { share },
                set: { value in editDay { target in target.carbShare = (value * 100).rounded() / 100 } }
            ), in: 0...max(maxShare, 0.01), step: 0.01)
            .tint(ProgramColors.carbs)
            .accessibilityLabel(T("program.ratio"))
            .accessibilityValue(T("program.ratio.value", String(percent)))
            HStack {
                Text(T("program.ratio.carbs", macros.carbs.whole, carbsPerKg))
                Spacer()
                Text(T("program.ratio.fat", macros.fat.whole, fatPerKg))
            }
            .font(.caption)
            .foregroundStyle(Color.surfaceSecondary)
            .monospacedDigit()
            Text(T("program.ratio.d"))
                .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Texte und Hilfen

    private func programName(_ style: ProgramStyle) -> String {
        switch style {
        case .guided: return T("program.name.guided")
        case .cooperative: return T("program.name.cooperative")
        case .manual: return T("program.name.manual")
        }
    }

    /// Was der Wochen-Abgleich in diesem Stil darf; im Schutzfall nie ein Vorschlag.
    private func weeklyNote(_ plan: GainPlan) -> String {
        guard Protection.allowsGoalSuggestion(plan: plan) else { return T("program.weekly.protected") }
        switch plan.style {
        case .guided: return T("program.weekly.guided")
        case .cooperative: return T("program.weekly.cooperative")
        case .manual: return T("program.weekly.manual")
        }
    }

    /// Nächster Tag (heute eingeschlossen) mit diesem Wochentag.
    private func date(for weekday: Int) -> Date {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        for offset in 0..<7 {
            if let day = calendar.date(byAdding: .day, value: offset, to: today),
               calendar.component(.weekday, from: day) == weekday {
                return calendar.date(byAdding: .hour, value: 12, to: day) ?? day
            }
        }
        return today
    }

    /// Werte der App (Stil wechseln, zurücksetzen) liegen gleich in den Grenzen des Schutzes (N14).
    private func offered(_ next: GainPlan, from plan: GainPlan) -> GainPlan {
        TargetPriority.offered(next, from: plan, currentKg: TargetPriority.weightKg(
            plan: plan, weights: weights.map { (date: $0.date, kg: $0.kg) }))
    }

    private func edit(_ change: (inout GainPlan) -> Void) {
        guard var plan = planStore.plan else { return }
        change(&plan)
        planStore.plan = plan
    }

    /// Ändert den gewählten Tag (bei „gleiche Ziele“ alle Tage) und merkt sich das aktuelle Gewicht als Bezug für g je kg.
    private func editDay(_ change: (inout DayTarget) -> Void) {
        guard var plan = planStore.plan else { return }
        if let weight = currentWeight { plan.programWeightKg = weight }
        let weekday = plan.usesSameTargetsEveryDay ? Calendar.current.component(.weekday, from: .now) : selectedWeekday
        plan.updateDay(weekday: weekday, change)
        planStore.plan = plan
    }
}
