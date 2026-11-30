import SwiftUI
import SwiftData
import Charts
import PhotoCore
import PhotoCoreHealth

/// Fortschritt: Gewichtskurve, Fahrplan zum Zielgewicht, Kennzahlen, Abzeichen.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date) private var meals: [Meal]

    @State private var showWeight = false
    /// „Alle Wiegungen“: berichtigen, löschen, nachtragen (G-21).
    @State private var showWeighIns = false
    /// Zukunft (Plan-Linie bis zum Ziel) nur auf Wunsch; sonst die letzten vier Wochen groß (Urteil Astra 2, Punkt 9).
    @State private var showsPlan = false
    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0
    @State private var showWeeklyHelp = false
    /// Einstellungen des Abgleichs (Wochentag, Bausteine, Pause) und des Verbrauchs (neue Basis).
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    /// „Jetzt prüfen“: Abgleich vor dem gewählten Tag zeigen.
    @State private var checkEarly = false
    private var checkSettings: WeeklyCheckSettings { WeeklyCheckSettings.decode(checkSettingsData) }
    /// Wiegungen ab der gewählten neuen Basis (alle, wenn keine gesetzt).
    private var basisWeights: [(date: Date, kg: Double)] {
        ExpenditureSettings.decode(expSettingsData).weights(weights.map { (date: $0.date, kg: $0.kg) })
    }
    /// Geöffnete Detailseite der Einblicke.
    @State private var insightPath: [InsightMetric] = []
    /// Zyklus-Karte nur, wenn im Profil eingeschaltet (ab Werk aus).
    @AppStorage(BodyMath.cycleEnabledKey) private var cycleEnabled = false

    private var weeklyCheck: WeeklyCheck? {
        guard let plan = planStore.plan else { return nil }
        return WeeklyCheck.evaluate(plan: plan, weights: basisWeights, mealDates: meals.map(\.date),
                                    incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()),
                                    settings: checkSettings)
    }

    private var trend: [(date: Date, kg: Double)] { WeightTrend.smooth(basisWeights) }

    /// Beginn der Standardansicht: vier Wochen zurück.
    private var recentStart: Date { Calendar.current.date(byAdding: .day, value: -28, to: .now) ?? .now }
    private var recentWeights: [WeightEntry] { weights.filter { $0.date >= recentStart } }
    /// Mit Plan alle Wiegungen, sonst nur die letzten vier Wochen (der Trend ist trotzdem aus allen Wiegungen gerechnet).
    private var chartWeights: [WeightEntry] { showsPlan ? weights : recentWeights }
    private var chartTrend: [(date: Date, kg: Double)] { showsPlan ? trend : trend.filter { $0.date >= recentStart } }
    private var chartDomain: ClosedRange<Date> {
        let now = Date.now
        guard showsPlan, let plan = planStore.plan else { return recentStart...now }
        let start = min(plan.startDate, weights.first?.date ?? plan.startDate, now)
        let end = max(plan.goalDate, now)
        return start...end
    }
    /// Aktuelles Gewicht = letzter Trendwert (ruhiger als die letzte Tageszahl).
    private var current: Double? { trend.last?.kg ?? planStore.plan?.startWeight }
    private var gained: Double {
        guard let plan = planStore.plan, let current else { return 0 }
        return current - plan.startWeight
    }

    var body: some View {
        NavigationStack(path: $insightPath) {
            ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    chartCard
                    // Einblicke (Vorbild MacroFactor): Verbrauch, Gewichtstrend, Bilanz, Zielfortschritt, Nährwerte.
                    InsightsSection().id("insights")
                    weeklyCard
                    PeriodCard().id("period")
                    // Körper (Zeilen 2, 121, 157–167 des Abgleichs): Health-Angebot, Körperfett, Maße, Fotos, Schritte, Zyklus.
                    HealthOfferCard().id("healthOffer")
                    BodyFatCard().id("bodyfat")
                    MeasuresCard().id("measures")
                    ProgressPhotosCard().id("photos")
                    StepsCard().id("steps")
                    if cycleEnabled { CycleCard().id("cycle") }
                    // Körper › Einstellungen (Maße, Zyklus), vorher im Profil (Navigationskarte Fassung 3, D-28).
                    BodySettingsLink().id("bodySettings")
                    stats
                    if planStore.plan != nil {
                        SectionHeader(T("progress.roadmap"))
                        RoadmapView(steps: roadmapSteps)
                    }
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .onAppear {
                // Nur für Bildschirmfotos (`-showWeighIns YES`).
                if ScreenshotSupport.showsWeighIns { showWeighIns = true }
                // Nur für Bildschirmfotos (`-scrollTo measures`).
                if let target = ScreenshotSupport.scrollTarget {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { reader.scrollTo(target, anchor: .top) }
                }
                // Nur für Bildschirmfotos (`-openInsight weightTrend`); im Schutzfall nur erlaubte Seiten.
                if let metric = ScreenshotSupport.openInsight, insightPath.isEmpty,
                   Protection.insightMetrics(plan: planStore.plan).contains(metric) {
                    insightPath = [metric]
                }
            }
            .navigationDestination(for: InsightMetric.self) { metric in
                InsightDetailView(metric: metric)
            }
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
            // Kein Plus oben: „Gewicht eintragen“ steht schon in der Karte (kein doppelter Knopf).
            .sheet(isPresented: $showWeight) {
                WeightEntrySheet(initial: current ?? 70)
            }
            .sheet(isPresented: $showWeighIns) {
                NavigationStack { WeightLogView() }
            }
        }
    }

    /// Waage und Essen getrennt (G-12), unabhängig davon, ob es einen Vorschlag gibt.
    private var weeklyFacts: WeeklyFacts? {
        WeeklyFacts.make(weights: basisWeights, mealDates: meals.map(\.date),
                         incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
    }

    /// Wochen-Abgleich: Ziel an das echte Gewicht anpassen (nur Vorschlag, der Nutzer entscheidet).
    /// Oben immer, was die Waage zeigt und an wie vielen Tagen Essen erfasst ist; darunter der Vorschlag oder der Grund,
    /// warum es keinen gibt. In Schutzfällen nie ein Vorschlag (G-14).
    @ViewBuilder private var weeklyCard: some View {
        if planStore.plan != nil {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(T("weekly.title"), systemImage: "arrow.triangle.2.circlepath")
                            .font(theme.font(.headline, weight: .bold))
                        Spacer(minLength: 8)
                        // Einstellungen: Wochentag, Bausteine, Pause (Abgleich MacroFactor Nr. 138, 142, 144).
                        NavigationLink {
                            WeeklyCheckSettingsView()
                        } label: {
                            Image(systemName: "slider.horizontal.3")
                                .font(.body.weight(.semibold))
                                .frame(minWidth: 44, minHeight: 32)
                        }
                        .tint(theme.accent)
                        .accessibilityLabel(T("gx.check.title"))
                    }
                    GoalModeBadge(plan: planStore.plan)
                    if let facts = weeklyFacts {
                        weeklyFactsView(facts)
                    }
                    // Baustein Wiegen: direkt hier eintragen (Nr. 140). Bei Essstörung kein Anstoß zum Wiegen.
                    if checkSettings.showsScale && Protection.showsWeighHabit(plan: planStore.plan) {
                        Button { showWeight = true } label: {
                            Label(T("gx.weekly.weigh"), systemImage: "scalemass")
                                .font(.footnote.weight(.semibold))
                        }
                        .buttonStyle(.borderless)
                        .tint(theme.accent)
                    }
                    if let check = weeklyCheck {
                        if check.kind == .protected {
                            // Schutz geht vor: nur die neutrale Angabe oben, kein Vergleich mit dem Plan, kein Vorschlag.
                            Text(T("weekly.protected")).font(.system(.subheadline))
                                .fixedSize(horizontal: false, vertical: true)
                        } else {
                            Text(T("weekly.actual", signed(check.actualPerWeek), signed(check.plannedPerWeek)))
                                .font(.system(.subheadline))
                                .fixedSize(horizontal: false, vertical: true)
                            if checkSettings.isDue(lastHandled: weeklyHandled) || checkEarly {
                                weeklyDecision(check)
                            } else {
                                Text(T("weekly.done")).font(.system(.subheadline)).foregroundStyle(.secondary)
                                weeklyNextLine
                                // Früher prüfen (Nr. 138): zeigt den Abgleich schon vor dem gewählten Tag.
                                Button(T("gx.weekly.now")) { withAnimation(.snappy) { checkEarly = true } }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                    .tint(theme.accent)
                            }
                            // Eigene Zeile mit festem Umbruch: die Quelle war abgeschnitten (Urteil Runde 1, Punkt 10).
                            Label(SourceNote(.calculated, source: T("weekly.source")).text, systemImage: "function")
                                .font(.caption).foregroundStyle(.secondary)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else if !Protection.allowsGoalSuggestion(plan: planStore.plan) {
                        Text(T("weekly.protected")).font(.system(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        weeklyCountdown(weeklyProgress)
                    }
                    // Erklärung nur ohne Schutzfall: Sie spricht von Vorschlägen für ein neues Ziel (G-14).
                    if Protection.allowsGoalSuggestion(plan: planStore.plan) {
                        Button {
                            showWeeklyHelp = true
                        } label: {
                            Label(T("weekly.how"), systemImage: "questionmark.circle")
                                .font(.footnote.weight(.semibold))
                        }
                        .buttonStyle(.borderless)
                        .tint(theme.accent)
                    }
                }
            }
            .id("weekly")
            .sheet(isPresented: $showWeeklyHelp) {
                WeeklyCheckExplainer()
            }
        }
    }

    /// Zähler bis zum ersten möglichen Abgleich (gleiche Regeln wie `WeeklyCheck.evaluate`).
    private var weeklyProgress: WeeklyCheckProgress {
        WeeklyCheckProgress.make(weights: weights.map { (date: $0.date, kg: $0.kg) }, mealDates: meals.map(\.date))
    }

    /// Statt eines Satzes ein sichtbarer Stand: Tage bis zum Abgleich, Balken, Wiegungen und Tage mit Einträgen.
    @ViewBuilder private func weeklyCountdown(_ progress: WeeklyCheckProgress) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Group {
                if !progress.hasWeighIn {
                    Text(T("weekly.count.start"))
                } else if progress.daysLeft == 0 {
                    Text(T("weekly.count.ready"))
                } else if progress.daysLeft == 1 {
                    Text(weeklyHandled > 0 ? T("weekly.count.next.one") : T("weekly.count.first.one"))
                } else {
                    Text(weeklyHandled > 0 ? T("weekly.count.next", progress.daysLeft) : T("weekly.count.first", progress.daysLeft))
                }
            }
            .font(.system(.subheadline, weight: .semibold))
            .fixedSize(horizontal: false, vertical: true)
            if progress.hasWeighIn {
                ProgressView(value: progress.fraction)
                    .tint(theme.accent)
                    .accessibilityLabel(T("weekly.count.day", progress.day, progress.totalDays))
                Text(T("weekly.count.day", progress.day, progress.totalDays))
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Label {
                Text(T("weekly.count.weighins", progress.weighIns, progress.neededWeighIns))
                    .font(.system(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: progress.weighInsMet ? "checkmark.circle.fill" : "scalemass")
                    .foregroundStyle(theme.accent)
            }
            Label {
                Text(T("weekly.count.logged", progress.loggedDays, progress.neededLoggedDays))
                    .font(.system(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: progress.loggedDays >= progress.neededLoggedDays ? "checkmark.circle.fill" : "fork.knife")
                    .foregroundStyle(theme.accent)
            }
            Text(T("weekly.need"))
                .font(.footnote).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Vorschlag, „passt“ oder der Grund, warum es keinen Vorschlag gibt.
    @ViewBuilder private func weeklyDecision(_ check: WeeklyCheck) -> some View {
        switch check.kind {
        case .protected:
            EmptyView()
        case .manualProgram:
            // Manuelles Programm: kein Vorschlag, die Ziele bleiben beim Nutzer.
            Text(T("weekly.manual")).font(.system(.subheadline))
                .fixedSize(horizontal: false, vertical: true)
        case .locked:
            // Ziel gesperrt (G-29): klar sagen, dass nichts geändert wird, und wo man es löst.
            Text(T("g29.weekly.locked")).font(.system(.subheadline))
                .fixedSize(horizontal: false, vertical: true)
        case .paused:
            Text(T("gx.weekly.paused", (checkSettings.pausedUntil ?? .now).formatted(.dateTime.day().month(.wide))))
                .font(.system(.subheadline))
                .fixedSize(horizontal: false, vertical: true)
        case .adjustmentOff:
            Text(T("gx.weekly.adjustOff")).font(.system(.subheadline))
                .fixedSize(horizontal: false, vertical: true)
        case .keep:
            Text(T("weekly.keep", check.newTarget.whole)).font(.system(.subheadline, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
            weeklyBasis(check)
        case .tooFewLoggedDays:
            // Lückenhaftes Tagebuch: kein Vorschlag, nur der Grund.
            Text(T("weekly.gaps")).font(.system(.subheadline, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
            Text(T("weekly.gaps.d", String(check.loggedDays), String(check.periodDays), String(check.neededLoggedDays)))
                .font(.system(.subheadline)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        case .raise, .lower:
            Text(check.kind == .raise
                 ? T("weekly.raise", abs(check.deltaKcal).whole, check.newTarget.whole)
                 : T("weekly.lower", abs(check.deltaKcal).whole, check.newTarget.whole))
                .font(.system(.subheadline, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
            // Vor dem Übernehmen: bisher → neu, Zeitraum und worauf der Vorschlag beruht.
            Text(T("weekly.compare", check.oldTarget.whole, check.newTarget.whole))
                .font(.system(.subheadline, weight: .semibold).monospacedDigit())
                .fixedSize(horizontal: false, vertical: true)
            weeklyBasis(check)
            HStack {
                Button(T("weekly.apply")) {
                    if let plan = planStore.plan {
                        planStore.pendingReason = .weeklyCheck
                        planStore.plan = check.applied(to: plan)
                    }
                    weeklyHandled = Date().timeIntervalSince1970
                    checkEarly = false
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accent)
                Button(T("weekly.later")) {
                    weeklyHandled = Date().timeIntervalSince1970
                    checkEarly = false
                }
                    .buttonStyle(.bordered)
            }
        }
    }

    /// Zwei getrennte Zeilen: Waage (Veränderung, Zeitraum, Wiegungen) und Essen (nur, was erfasst ist).
    @ViewBuilder private func weeklyFactsView(_ facts: WeeklyFacts) -> some View {
        if checkSettings.showsScale { weeklyScaleLine(facts) }
        if checkSettings.showsFood { weeklyFoodLines(facts) }
    }

    /// Wann der nächste Abgleich kommt (fester Wochentag oder sieben Tage nach dem letzten).
    @ViewBuilder private var weeklyNextLine: some View {
        if let next = checkSettings.nextDue(lastHandled: weeklyHandled) {
            Text(T("gx.weekly.next", next.formatted(.dateTime.weekday(.wide).day().month(.abbreviated))))
                .font(.footnote).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private func weeklyScaleLine(_ facts: WeeklyFacts) -> some View {
        Label {
            Group {
                if let change = facts.changeKg {
                    let kg = (change >= 0 ? "+" : "") + change.oneDecimal
                    if facts.spanDays < 14 {
                        Text(T("weekly.scale.days", kg, facts.spanDays, facts.weighIns))
                    } else {
                        Text(T("weekly.scale.weeks", kg, Int((Double(facts.spanDays) / 7).rounded()), facts.weighIns))
                    }
                } else {
                    Text(T("weekly.scale.single", facts.lastKg.oneDecimal, facts.weighIns))
                }
            }
            .font(.system(.subheadline))
            .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "scalemass")
        }
    }

    @ViewBuilder private func weeklyFoodLines(_ facts: WeeklyFacts) -> some View {
        Label {
            Text(facts.unknownDays > 0
                 ? T("weekly.food", facts.loggedDays, facts.periodDays)
                 : T("weekly.food.all", facts.periodDays))
                .font(.system(.subheadline))
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "fork.knife")
        }
        // Als „nicht alles eingetragen“ markierte Tage zählen im Abgleich nicht (G-A3).
        if facts.markedIncomplete > 0 {
            Text(T("weekly.food.incomplete", facts.markedIncomplete))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Worauf der Vorschlag beruht: Zeitraum und dass nur die Waage zählt.
    private func weeklyBasis(_ check: WeeklyCheck) -> some View {
        let from = check.periodStart.formatted(.dateTime.day().month(.abbreviated))
        let to = check.periodEnd.formatted(.dateTime.day().month(.abbreviated))
        return Text(T("weekly.basis", from, to, String(check.weighIns)))
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func signed(_ value: Double) -> String { (value >= 0 ? "+" : "") + value.formatted(.number.precision(.fractionLength(0...2))) }

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("progress.current")).font(.caption).foregroundStyle(.secondary)
                        Text(Units.massText(current ?? 0)).font(theme.font(.title, weight: .bold)).monospacedDigit()
                    }
                    Spacer()
                    if planStore.plan != nil {
                        Text(Units.massText(gained, signed: true))
                            .font(theme.font(.headline, weight: .bold))
                            .foregroundStyle(gained >= 0 ? theme.accent : .secondary)
                    }
                }
                if showsPlan || recentWeights.count >= 2 {
                    Chart {
                        // Wie bei MacroFactor: Tageswerte als kleine Punkte, der ruhige Trend als Linie.
                        ForEach(chartWeights) { entry in
                            PointMark(x: .value("Datum", entry.date), y: .value("kg", Units.displayMass(entry.kg)))
                                .foregroundStyle(theme.accent.opacity(0.45))
                                .symbolSize(28)
                        }
                        ForEach(Array(chartTrend.enumerated()), id: \.offset) { _, point in
                            LineMark(x: .value("Datum", point.date), y: .value("kg", Units.displayMass(point.kg)), series: .value("s", "trend"))
                                .foregroundStyle(theme.accent)
                                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                                .interpolationMethod(.catmullRom)
                        }
                        if showsPlan, let plan = planStore.plan {
                            RuleMark(y: .value(T("progress.target"), Units.displayMass(plan.targetWeight)))
                                .foregroundStyle(theme.accentSecondary)
                                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                                .annotation(position: .top, alignment: .leading) {
                                    Text(T("progress.targetValue", plan.targetWeight.oneDecimal)).font(.caption2).foregroundStyle(.secondary)
                                }
                            // Gerade Rechenlinie, kein erwarteter Körperverlauf: darum beschriftet als „Plan“.
                            LineMark(x: .value("Datum", plan.startDate), y: .value("Plan", Units.displayMass(plan.startWeight)), series: .value("s", "plan"))
                                .foregroundStyle(Color.secondary.opacity(0.5))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                            LineMark(x: .value("Datum", plan.goalDate), y: .value("Plan", Units.displayMass(plan.targetWeight)), series: .value("s", "plan"))
                                .foregroundStyle(Color.secondary.opacity(0.5))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                                .annotation(position: .bottom, alignment: .trailing) {
                                    Text(T("chart.plan")).font(.caption2).foregroundStyle(.secondary)
                                }
                        }
                    }
                    .chartXScale(domain: chartDomain)
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 220)
                    Text(showsPlan ? T("progress.chart.plan.d") : T("progress.chart.recent"))
                        .font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(T("progress.chart.empty"))
                        .font(.subheadline).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if planStore.plan != nil {
                    Button {
                        withAnimation(.snappy) { showsPlan.toggle() }
                    } label: {
                        Label(showsPlan ? T("progress.plan.hide") : T("progress.plan.show"),
                              systemImage: showsPlan ? "chevron.up" : "chart.line.uptrend.xyaxis")
                            .frame(minHeight: 44)
                    }
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accent)
                }
                Button { showWeight = true } label: {
                    Label(T("weight.add"), systemImage: "scalemass.fill")
                }
                .buttonStyle(.secondary)
                if !weights.isEmpty {
                    // Frühere Wiegungen berichtigen oder löschen (G-21).
                    Button { showWeighIns = true } label: {
                        Label(T("weight.list.open"), systemImage: "list.bullet")
                            .frame(minHeight: 44)
                    }
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accent)
                }
            }
        }
    }

    private var stats: some View {
        let streak = Streaks.compute(dates: meals.map(\.date))
        let daysLogged = Set(meals.map { Calendar.current.startOfDay(for: $0.date) }).count
        // Serien nur, wo der Schutz-Zustand sie erlaubt (G-31): nicht im Schutzfall, nicht in der Pause.
        let showsStreak = Protection.showsStreak(plan: planStore.plan)
        return HStack(spacing: 10) {
            if showsStreak {
                StatTile(value: "\(streak.current)", label: T("progress.streak"), systemImage: "flame.fill")
                StatTile(value: "\(streak.best)", label: T("progress.bestStreak"), systemImage: "medal.fill")
            }
            StatTile(value: "\(daysLogged)", label: T("progress.days"), systemImage: "calendar")
        }
    }

    private var roadmapSteps: [RoadmapStep] {
        guard let plan = planStore.plan else { return [] }
        let currentWeight = current ?? plan.startWeight
        let milestones = planStore.milestones(currentWeight: currentWeight)
        var steps: [RoadmapStep] = [
            RoadmapStep(id: "start", title: T("road.start", plan.startWeight.oneDecimal),
                        detail: T("road.start.d", plan.startDate.formatted(date: .abbreviated, time: .omitted)), state: .done)
        ]
        var currentAssigned = false
        for (index, milestone) in milestones.enumerated() {
            let isGoal = index == milestones.count - 1
            let state: RoadmapStep.Status
            if milestone.reached {
                state = .done
            } else if !currentAssigned {
                state = .current
                currentAssigned = true
            } else {
                state = .upcoming
            }
            let weeks = Int(((milestone.weight - plan.startWeight) / plan.weeklyGainKg).rounded(.up))
            let eta = Calendar.current.date(byAdding: .weekOfYear, value: weeks, to: plan.startDate) ?? plan.startDate
            let toGo = max(milestone.weight - currentWeight, 0)
            steps.append(RoadmapStep(
                id: "m\(index)",
                title: isGoal ? T("road.goal", milestone.weight.oneDecimal) : T("road.stage", index + 1, milestone.weight.oneDecimal),
                detail: state == .done ? T("road.reached") : state == .current
                    ? T("road.current.d", toGo.oneDecimal, eta.formatted(.dateTime.day().month(.wide)))
                    : T("road.eta", eta.formatted(.dateTime.day().month(.wide))),
                state: state,
                actionTitle: state == .current ? T("weight.add") : nil,
                action: state == .current ? { showWeight = true } : nil
            ))
        }
        return steps
    }
}

/// Gewicht eintragen, auch für einen früheren Tag; mit `entry` eine vorhandene Wiegung berichtigen oder löschen (G-21).
struct WeightEntrySheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges

    @State private var kg: Double
    @State private var date = Date()
    /// Vorhandene Wiegung, die berichtigt wird; `nil` = neue Wiegung.
    private let entry: WeightEntry?
    /// Ergebnis des Health-Abrufs: Stand des übernommenen Werts oder ein Hinweis, dass nichts kam.
    @State private var healthNote: String?
    @State private var readingHealth = false

    init(initial: Double, entry: WeightEntry? = nil) {
        self.entry = entry
        if let entry {
            _kg = State(initialValue: (entry.kg * 10).rounded() / 10)
            _date = State(initialValue: entry.date)
        } else {
            _kg = State(initialValue: (initial * 2).rounded() / 2)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(Units.massNumber(kg))
                        .font(.system(size: 60, weight: .bold, design: theme.fontDesign))
                        .monospacedDigit()
                        .contentTransition(.numericText(value: kg))
                    Text(Units.massSymbol).font(theme.font(.title2, weight: .semibold)).foregroundStyle(.secondary)
                }
                HStack(spacing: 18) {
                    stepper("minus", -0.1)
                    Slider(value: $kg, in: 35...200, step: 0.1).tint(theme.accent)
                    stepper("plus", 0.1)
                }
                DatePicker(T("weight.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                if HealthReader.isAvailable { healthButton }
                Text(T("weight.hint")).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Spacer()
                Button(T("common.save")) {
                    let value = (kg * 10).rounded() / 10
                    if let entry {
                        entry.kg = value
                        entry.date = date
                    } else {
                        context.insert(WeightEntry(date: date, kg: value))
                    }
                    try? context.save()
                    Haptics.success()
                    Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
                    dismiss()
                }
                .buttonStyle(.primary)
                if let entry {
                    Button(T("common.delete"), role: .destructive) {
                        context.delete(entry)
                        try? context.save()
                        Haptics.success()
                        dismiss()
                    }
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: 44)
                }
            }
            .padding(24)
            .navigationTitle(entry == nil ? T("weight.add") : T("weight.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// Letztes Gewicht aus Apple Health übernehmen (nur lesen, nur auf Tippen). Der Wert landet wie ein
    /// selbst eingetragener nur im Verlauf auf dem iPhone und wird nirgends hin gesendet.
    private var healthButton: some View {
        VStack(spacing: 6) {
            Button {
                Task { await readFromHealth() }
            } label: {
                Label(T("weight.health"), systemImage: "heart.text.square")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(readingHealth)
            if let healthNote {
                Text(healthNote).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
        }
    }

    private func readFromHealth() async {
        readingHealth = true
        defer { readingHealth = false }
        guard let reading = await HealthReader.latestBodyMass(), (35...200).contains(reading.value) else {
            healthNote = T("weight.health.none")
            return
        }
        withAnimation(.snappy) { kg = (reading.value * 10).rounded() / 10 }
        date = min(reading.date, Date())
        healthNote = T("weight.health.taken", reading.date.formatted(date: .abbreviated, time: .omitted))
        Haptics.success()
    }

    private func stepper(_ symbol: String, _ delta: Double) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.snappy) { kg = min(max(kg + delta, 35), 200) }
        } label: {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .frame(width: 46, height: 46)
                .background(theme.accent.opacity(0.12), in: Circle())
                .foregroundStyle(theme.accent)
        }
        .buttonRepeatBehavior(.enabled)
    }
}

/// „Wie funktioniert der Abgleich?“: vier einfache Sätze, nur ohne Schutzfall erreichbar.
struct WeeklyCheckExplainer: View {
    @Environment(\.dismiss) private var dismiss

    private var steps: [String] { [T("weekly.how.1"), T("weekly.how.2"), T("weekly.how.3"), T("weekly.how.4")] }

    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(steps.enumerated()), id: \.offset) { item in
                    Label {
                        Text(item.element)
                            .fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "\(item.offset + 1).circle.fill")
                    }
                }
            }
            .navigationTitle(T("weekly.how"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("weekly.how.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
