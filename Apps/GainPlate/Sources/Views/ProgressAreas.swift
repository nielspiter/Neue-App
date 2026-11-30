import SwiftUI
import SwiftData
import Charts
import PhotoCore

// Fortschritt nach Navigationskarte Fassung 3 (B4, F4) mit dem Urteil zur Karte: Gewicht, Wochen-Abgleich und Essverlauf
// stehen direkt auf dem Reiter; Gewicht im Detail und vier ruhige Gruppen sind eigene Seiten aus den vorhandenen Karten.
// Eine Bilanz, eine Nährstoff-Übersicht, ein Gewichts-Editor (`WeightEntrySheet`); alles andere sind Verknüpfungen.

extension View {
    /// Ziele aller Verknüpfungen innerhalb von „Fortschritt“ (Bereiche, Einblicke, Nährstoffe, Rückblick).
    func progressDestinations() -> some View {
        self
            .navigationDestination(for: ProgressArea.self) { area in
                ProgressAreaView(area: area)
            }
            .navigationDestination(for: InsightMetric.self) { metric in
                InsightDetailView(metric: metric)
            }
            .navigationDestination(for: ProgressPage.self) { page in
                switch page {
                case .nutrients: NutrientOverviewView()
                case .yearReview: YearReviewView()
                }
            }
    }
}

// MARK: - Kopf: Gewicht

/// Kopf von „Fortschritt“: Trend mit Zeitraum und Grundlage, Veränderung je Woche, kleine Kurve, „Gewicht eintragen“.
/// Mit zu wenigen Wiegungen „Noch kein belastbarer Trend“ statt einer großen Zahl.
struct WeightHeaderCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    @State private var showWeight = false

    private var basisWeights: [(date: Date, kg: Double)] {
        let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
        return ExpenditureSettings.decode(expSettingsData).weights(list)
    }

    private var recentStart: Date { Calendar.current.date(byAdding: .day, value: -28, to: .now) ?? .now }

    var body: some View {
        let trend = WeightTrend.smooth(basisWeights)
        let recentTrend = trend.filter { $0.date >= recentStart }
        let recentCount = weights.filter { $0.date >= recentStart }.count
        let reliable = basisWeights.count >= ProgressHeadline.minWeighIns
        let change = Protection.showsBodyChanges(plan: planStore.plan) ? ProgressHeadline.weeklyChange(trend: trend) : nil
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("casc3.prog.weight")).font(.caption).foregroundStyle(.secondary)
                if reliable, let current = trend.last?.kg {
                    HStack(alignment: .firstTextBaseline) {
                        Text(Units.massText(current)).font(theme.font(.title, weight: .bold)).monospacedDigit()
                        Spacer(minLength: 8)
                        if let change {
                            Text(T("casc3.prog.perWeek", Units.massText(change, signed: true)))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                    Text(T("casc3.prog.basis", recentCount))
                        .font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if recentTrend.count >= 2 {
                        sparkline(recentTrend)
                    }
                } else {
                    Text(T("casc3.prog.noTrend")).font(theme.font(.headline, weight: .semibold))
                    Text(T("casc3.prog.noTrend.d")).font(.subheadline).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Hauptaktion der Seite; derselbe Editor wie überall (WeightEntrySheet).
                Button { showWeight = true } label: {
                    Label(T("weight.add"), systemImage: "scalemass.fill")
                }
                .buttonStyle(.secondary)
                NavigationLink(value: ProgressArea.weight) {
                    HStack {
                        Text(T("casc3.prog.weightDetail")).font(.subheadline.weight(.semibold))
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .sheet(isPresented: $showWeight) {
            WeightEntrySheet(initial: trend.last?.kg ?? planStore.plan?.startWeight ?? 70)
        }
    }

    private func sparkline(_ points: [(date: Date, kg: Double)]) -> some View {
        Chart {
            ForEach(Array(points.enumerated()), id: \.offset) { _, point in
                LineMark(x: .value("Datum", point.date), y: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(theme.accent)
                    .interpolationMethod(.catmullRom)
            }
        }
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .frame(height: 56)
        .accessibilityHidden(true)
    }
}

// MARK: - Gewicht im Detail

/// Kurve mit Plan-Linie auf Wunsch, „Frühere Wiegung nachtragen“ direkt unter der Kurve, „Alle Wiegungen“.
struct WeightChartCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()

    @State private var showWeight = false
    /// „Alle Wiegungen“: berichtigen, löschen, nachtragen (G-21).
    @State private var showWeighIns = false
    /// Zukunft (Plan-Linie bis zum Ziel) nur auf Wunsch; sonst die letzten vier Wochen groß (Urteil Astra 2, Punkt 9).
    @State private var showsPlan = false

    private var basisWeights: [(date: Date, kg: Double)] {
        let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
        return ExpenditureSettings.decode(expSettingsData).weights(list)
    }
    private var trend: [(date: Date, kg: Double)] { WeightTrend.smooth(basisWeights) }
    private var recentStart: Date { Calendar.current.date(byAdding: .day, value: -28, to: .now) ?? .now }
    private var recentWeights: [WeightEntry] { weights.filter { $0.date >= recentStart } }
    private var chartWeights: [WeightEntry] { showsPlan ? weights : recentWeights }
    private var chartTrend: [(date: Date, kg: Double)] { showsPlan ? trend : trend.filter { $0.date >= recentStart } }
    private var chartDomain: ClosedRange<Date> {
        let now = Date.now
        guard showsPlan, let plan = planStore.plan else { return recentStart...now }
        let start = min(plan.startDate, weights.first?.date ?? plan.startDate, now)
        let end = max(plan.goalDate, now)
        return start...end
    }
    private var current: Double? { trend.last?.kg ?? planStore.plan?.startWeight }
    private var gained: Double {
        guard let plan = planStore.plan, let current else { return 0 }
        return current - plan.startWeight
    }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("progress.current")).font(.caption).foregroundStyle(.secondary)
                        Text(Units.massText(current ?? 0)).font(theme.font(.title, weight: .bold)).monospacedDigit()
                    }
                    Spacer()
                    if planStore.plan != nil, Protection.showsBodyChanges(plan: planStore.plan) {
                        Text(Units.massText(gained, signed: true))
                            .font(theme.font(.headline, weight: .bold))
                            .foregroundStyle(.secondary)
                    }
                }
                if showsPlan || recentWeights.count >= 2 {
                    chart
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
                // Direkt unter der Kurve: eine frühere Wiegung nachtragen (Datum im selben Editor).
                Button { showWeight = true } label: {
                    Label(T("casc3.weight.backfill"), systemImage: "calendar.badge.plus")
                        .frame(minHeight: 44)
                }
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(theme.accent)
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
        .sheet(isPresented: $showWeight) {
            WeightEntrySheet(initial: current ?? 70)
        }
        .sheet(isPresented: $showWeighIns) {
            NavigationStack { WeightLogView() }
        }
        .onAppear {
            // Nur für Bildschirmfotos (`-showWeighIns YES`).
            if ScreenshotSupport.showsWeighIns { showWeighIns = true }
        }
    }

    private var chart: some View {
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
    }
}

// MARK: - Grundlage des Abgleichs

/// „Grundlage ansehen“: jede Wiegung mit Datum und „zählt“ oder dem Grund, warum nicht. Bei Essstörung ohne kg-Werte.
struct WeighInBasisView: View {
    @Environment(\.dismiss) private var dismiss
    let rows: [WeighInBasis.Row]
    let showsKg: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("casc3.basis.intro"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if rows.isEmpty {
                    Text(T("weight.list.empty")).foregroundStyle(.secondary)
                } else {
                    Section {
                        ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                            rowView(row)
                        }
                    }
                }
            }
            .navigationTitle(T("casc3.basis.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func rowView(_ row: WeighInBasis.Row) -> some View {
        let counted = row.status == .counted
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: counted ? "checkmark.circle.fill" : "minus.circle")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.date.formatted(date: .abbreviated, time: .omitted))
                Text(reason(row.status)).font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if showsKg {
                Text(Units.massText(row.kg)).monospacedDigit().foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func reason(_ status: WeighInBasis.Status) -> String {
        switch status {
        case .counted: return T("casc3.basis.counted")
        case .beforeBasis: return T("casc3.basis.beforeBasis")
        case .outsidePeriod: return T("casc3.basis.outside")
        }
    }
}

// MARK: - Wochen-Abgleich

/// Wochen-Abgleich direkt auf „Fortschritt“: Waage und Essen getrennt, Zähler bis zum ersten Abgleich, Vorschlag oder
/// Grund, „Grundlage ansehen“. In Schutzfällen nie ein Vorschlag (G-14). Einstellungen nur als Verknüpfung zum
/// Stammplatz in Plan (D-27).
struct WeeklyCheckCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date) private var meals: [Meal]

    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    @State private var showWeeklyHelp = false
    @State private var showWeight = false
    @State private var showBasis = false
    /// „Jetzt prüfen“: Abgleich vor dem gewählten Tag zeigen.
    @State private var checkEarly = false

    private var checkSettings: WeeklyCheckSettings { WeeklyCheckSettings.decode(checkSettingsData) }
    private var expSettings: ExpenditureSettings { ExpenditureSettings.decode(expSettingsData) }
    private var allWeights: [(date: Date, kg: Double)] { weights.map { (date: $0.date, kg: $0.kg) } }
    /// Wiegungen ab der gewählten neuen Basis (alle, wenn keine gesetzt).
    private var basisWeights: [(date: Date, kg: Double)] { expSettings.weights(allWeights) }

    private var weeklyCheck: WeeklyCheck? {
        guard let plan = planStore.plan else { return nil }
        let mealDates: [Date] = meals.map(\.date)
        return WeeklyCheck.evaluate(plan: plan, weights: basisWeights, mealDates: mealDates,
                                    incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()),
                                    settings: checkSettings)
    }

    /// Waage und Essen getrennt (G-12), unabhängig davon, ob es einen Vorschlag gibt.
    private var weeklyFacts: WeeklyFacts? {
        let mealDates: [Date] = meals.map(\.date)
        return WeeklyFacts.make(weights: basisWeights, mealDates: mealDates,
                                incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
    }

    /// Zähler bis zum ersten möglichen Abgleich (gleiche Regeln wie `WeeklyCheck.evaluate`).
    private var weeklyProgress: WeeklyCheckProgress {
        let mealDates: [Date] = meals.map(\.date)
        return WeeklyCheckProgress.make(weights: allWeights, mealDates: mealDates)
    }

    private var basisRows: [WeighInBasis.Row] {
        let period: (start: Date, end: Date)? = weeklyCheck.map { (start: $0.periodStart, end: $0.periodEnd) }
        return WeighInBasis.rows(weights: allWeights, basisSince: expSettings.dataSince, period: period)
    }

    var body: some View {
        if planStore.plan != nil {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("weekly.title"), systemImage: "arrow.triangle.2.circlepath")
                        .font(theme.font(.headline, weight: .bold))
                    Text(T("casc3.check.purpose")).font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    GoalModeBadge(plan: planStore.plan)
                    if let facts = weeklyFacts {
                        weeklyFactsView(facts)
                    }
                    // Baustein Wiegen: derselbe Editor (Nr. 140). Bei Essstörung kein Anstoß zum Wiegen.
                    if checkSettings.showsScale && Protection.showsWeighHabit(plan: planStore.plan) {
                        Button { showWeight = true } label: {
                            Label(T("gx.weekly.weigh"), systemImage: "scalemass")
                                .font(.footnote.weight(.semibold))
                        }
                        .buttonStyle(.borderless)
                        .tint(theme.accent)
                    }
                    checkBody
                    footerLinks
                }
            }
            .id("weekly")
            .sheet(isPresented: $showWeeklyHelp) { WeeklyCheckExplainer() }
            .sheet(isPresented: $showWeight) {
                WeightEntrySheet(initial: weights.last?.kg ?? planStore.plan?.startWeight ?? 70)
            }
            .sheet(isPresented: $showBasis) {
                WeighInBasisView(rows: basisRows, showsKg: Protection.showsWeighHabit(plan: planStore.plan))
            }
            .onAppear {
                // Nur für Bildschirmfotos (`-openWeighBasis YES`).
                if ScreenshotSupport.opensWeighBasis {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showBasis = true }
                }
            }
        }
    }

    @ViewBuilder private var checkBody: some View {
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
    }

    /// Grundlage, Erklärung (nur ohne Schutzfall) und die Verknüpfung zu den Einstellungen in Plan.
    @ViewBuilder private var footerLinks: some View {
        if !weights.isEmpty {
            Button { showBasis = true } label: {
                Label(T("casc3.basis.open"), systemImage: "list.bullet.clipboard")
                    .font(.footnote.weight(.semibold))
            }
            .buttonStyle(.borderless)
            .tint(theme.accent)
        }
        // Erklärung nur ohne Schutzfall: Sie spricht von Vorschlägen für ein neues Ziel (G-14).
        if Protection.allowsGoalSuggestion(plan: planStore.plan) {
            Button { showWeeklyHelp = true } label: {
                Label(T("weekly.how"), systemImage: "questionmark.circle")
                    .font(.footnote.weight(.semibold))
            }
            .buttonStyle(.borderless)
            .tint(theme.accent)
        }
        // Stammplatz der Einstellungen ist Plan › Feineinstellungen zum Ziel; hier nur eine Verknüpfung.
        NavigationLink {
            WeeklyCheckSettingsView()
        } label: {
            Label(T("casc3.check.settingsLink"), systemImage: "arrow.up.forward.square")
                .font(.footnote.weight(.semibold))
        }
        .tint(theme.accent)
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
}

// MARK: - Weg und Abzeichen

/// Weg in Etappen (mit Plan), Abzeichen, Zahlen und die freiwillige Serie (ab Werk aus, im Schutzfall nie).
struct JourneySection: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date) private var meals: [Meal]
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    @AppStorage(ProgressDefaults.streaksKey) private var streaksShown = false
    @State private var showWeight = false

    private var current: Double? {
        let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
        let basis = ExpenditureSettings.decode(expSettingsData).weights(list)
        return WeightTrend.smooth(basis).last?.kg ?? planStore.plan?.startWeight
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if planStore.plan != nil {
                SectionHeader(T("progress.roadmap"))
                RoadmapView(steps: roadmapSteps)
            }
            SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
            Card { BadgeGrid(store: badges) }
            stats
            // Serie: freiwillig, ab Werk aus; im Schutzfall gar nicht angeboten.
            if Protection.showsStreak(plan: planStore.plan) {
                Card(padding: 14) {
                    Toggle(isOn: $streaksShown) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("casc3.streak.toggle"))
                            Text(T("casc3.streak.toggle.d")).font(.caption).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showWeight) {
            WeightEntrySheet(initial: current ?? 70)
        }
    }

    private var stats: some View {
        let streak = Streaks.compute(dates: meals.map(\.date))
        let daysLogged = Set(meals.map { Calendar.current.startOfDay(for: $0.date) }).count
        let showsStreak = ProgressDefaults.showsStreak(enabled: streaksShown, plan: planStore.plan)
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
            let title = isGoal ? T("road.goal", milestone.weight.oneDecimal) : T("road.stage", index + 1, milestone.weight.oneDecimal)
            let detail: String
            if state == .done {
                detail = T("road.reached")
            } else if state == .current {
                detail = T("road.current.d", toGo.oneDecimal, eta.formatted(.dateTime.day().month(.wide)))
            } else {
                detail = T("road.eta", eta.formatted(.dateTime.day().month(.wide)))
            }
            let actionTitle: String? = state == .current ? T("weight.add") : nil
            let action: (() -> Void)? = state == .current ? { showWeight = true } : nil
            steps.append(RoadmapStep(id: "m\(index)", title: title, detail: detail, state: state,
                                     actionTitle: actionTitle, action: action))
        }
        return steps
    }
}

// MARK: - Körper-Einstellungen

/// „Was verfolgt wird“ (Fortschritt › Körper › Einstellungen): Apple Health, Maße, Zyklus, Fortschrittsfotos.
/// Stammplatz der Körper-Einstellungen (D-28); App und Daten darf hierher verknüpfen.
struct BodySettingsPage: View {
    @AppStorage(ProgressDefaults.bodyPhotosKey) private var photosShown = false

    var body: some View {
        List {
            Section {
                Text(T("casc3.bodySettings.purpose"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            BodySettingsSection()
            Section {
                Toggle(isOn: $photosShown) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("casc3.photos.toggle"))
                        Text(T("casc3.photos.toggle.d")).font(.caption).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .navigationTitle(T("casc3.bodySettings.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Bereichsseiten

/// Eine Seite je Bereich: Zweck-Zeile oben, die vorhandenen Karten, unten Einstellungen oder der nächste Schritt.
struct ProgressAreaView: View {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query private var photos: [ProgressPhoto]
    @AppStorage(BodyMath.cycleEnabledKey) private var cycleEnabled = false
    @AppStorage(ProgressDefaults.bodyPhotosKey) private var photosShown = false
    @AppStorage(HealthSettings.readSteps) private var readSteps = false

    let area: ProgressArea

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    PurposeHeader(text: area.purpose)
                    content
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .onAppear {
                // Nur für Bildschirmfotos (`-scrollTo measures`).
                if let target = ScreenshotSupport.scrollTarget {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { reader.scrollTo(target, anchor: .top) }
                }
            }
        }
        .screenBackground()
        .navigationTitle(area.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private var content: some View {
        switch area {
        case .weight:
            WeightChartCard()
            InsightsSection(metrics: [.weightTrend, .goalProgress], showsNutrientCard: false, showsReviewLink: false)
        case .body:
            bodyContent
        case .energy:
            InsightsSection(metrics: [.expenditure, .energyBalance], showsNutrientCard: false, showsReviewLink: false)
            linkCard(title: T("casc3.energy.how"), purpose: T("casc3.energy.how.d"), systemImage: "function") {
                SourcesMethodsView()
            }
        case .everyday:
            if readSteps {
                StepsCard().id("steps")
            } else {
                linkCard(title: T("casc3.steps.connect"), purpose: T("casc3.steps.connect.d"), systemImage: "figure.walk") {
                    HealthSettingsView()
                }
            }
            HabitsCard(meals: meals, plan: planStore.plan).id("habits")
        case .review:
            PeriodCard().id("period")
            NavigationLink(value: ProgressPage.yearReview) {
                Card(padding: 14) {
                    HStack {
                        PurposeRow(title: T("gx.review.title"), purpose: T("gx.review.row"), systemImage: "calendar.badge.clock")
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            .buttonStyle(.plain)
        case .journey:
            JourneySection()
        }
    }

    @ViewBuilder private var bodyContent: some View {
        HealthOfferCard().id("healthOffer")
        BodyFatCard().id("bodyfat")
        MeasuresCard().id("measures")
        // Fortschrittsfotos ab Werk aus; wer schon Fotos hat, sieht sie weiter.
        if ProgressDefaults.showsBodyPhotos(enabled: photosShown, photoCount: photos.count) {
            ProgressPhotosCard().id("photos")
        }
        if cycleEnabled { CycleCard().id("cycle") }
        // Einstellungen unten: was verfolgt wird (Stammplatz der Körper-Einstellungen).
        linkCard(title: T("casc3.bodySettings.title"), purpose: T("casc3.bodySettings.row"), systemImage: "slider.horizontal.3") {
            BodySettingsPage()
        }
    }

    private func linkCard<Destination: View>(title: String, purpose: String, systemImage: String,
                                             @ViewBuilder destination: @escaping () -> Destination) -> some View {
        NavigationLink {
            destination()
        } label: {
            Card(padding: 14) {
                HStack {
                    PurposeRow(title: title, purpose: purpose, systemImage: systemImage)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
