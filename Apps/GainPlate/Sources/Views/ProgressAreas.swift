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
                // Tiefe Auswertungen: Premium „Besser planen“ (`PremiumGate`).
                PremiumLocked(feature: .deepInsights) { InsightDetailView(metric: metric) }
            }
            .navigationDestination(for: ProgressPage.self) { page in
                switch page {
                // Schutzprüfung (V3): im Schutzfall ausgeblendet, zahlenarm ohne Zahlen.
                case .nutrients: GatedNutrientsPage()
                case .yearReview: YearReviewView()
                }
            }
            .navigationDestination(for: NutrientKeyItem.self) { item in
                NutrientDetailView(key: item.id)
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
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var showWeight = false
    @State private var showHelp = false

    private var basisWeights: [(date: Date, kg: Double)] {
        let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
        return ExpenditureSettings.decode(expSettingsData).weights(list)
    }

    private var recentStart: Date { Calendar.app.date(byAdding: .day, value: -28, to: .now) ?? .now }

    /// Zentrale Schutzprüfung (F5): Schutzfall ohne Trend und ohne Ergebniszahl; zahlenarm die Richtung in Worten.
    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    var body: some View {
        let state: GateState = gate
        if state.protection {
            protectedCard
        } else if state.numberFree {
            wordsCard
        } else {
            numbersCard
        }
    }

    /// Schutzfall (E 1: „Wo trägst du ein Gewicht ein, und wo findest du Hilfe?“): kein Trend, keine Zahl.
    private var protectedCard: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("casc3.prog.weight")).font(GPText.section.font)
                Text(T("prot4.prog.protected"))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                // Im Schutzfall ruhig gewichtet (Urteil Aufgaben-1): freiwillig möglich, aber nicht die auffälligste Taste.
                Button { showWeight = true } label: {
                    Label(T("weight.add"), systemImage: "scalemass")
                        .font(GPText.section.font)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.borderless)
                .foregroundStyle(Color.surfaceSecondary)
                Button(T("prot4.help.link")) { showHelp = true }
                    .font(GPText.section.font)
                    .buttonStyle(.borderless)
                    .frame(minHeight: 44)
            }
        }
        .sheet(isPresented: $showWeight) {
            WeightEntrySheet(initial: weights.last?.kg ?? planStore.plan?.startWeight ?? 70)
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView(onClose: { showHelp = false }) }
        }
    }

    /// Zahlenarm: Richtung in Worten, kein Datum, keine Zahl; das Gewicht selbst nur auf der Seite Gewicht.
    private var wordsCard: some View {
        let trend = WeightTrend.smooth(basisWeights)
        let reliable: Bool = basisWeights.count >= ProgressHeadline.minWeighIns
        let change: Double? = ProgressHeadline.weeklyChange(trend: trend)
        let words: String = reliable ? ProgressHeadline.directionWords(change) : T("casc3.prog.noTrend")
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("casc3.prog.weight")).font(GPText.section.font)
                Text(words).font(GPText.section.font)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("prot4.prog.words.d")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button { showWeight = true } label: {
                    Label(T("weight.add"), systemImage: "scalemass.fill")
                }
                .surfaceSecondaryButton()
                NavigationLink(value: ProgressArea.weight) {
                    HStack {
                        Text(T("casc3.prog.weightDetail")).font(GPText.section.font)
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

    @ViewBuilder private var numbersCard: some View {
        let trend = WeightTrend.smooth(basisWeights)
        let recentTrend = trend.filter { $0.date >= recentStart }
        let recentCount = weights.filter { $0.date >= recentStart }.count
        let reliable = basisWeights.count >= ProgressHeadline.minWeighIns
        let change = Protection.showsBodyChanges(plan: planStore.plan) ? ProgressHeadline.weeklyChange(trend: trend) : nil
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("casc3.prog.weight")).font(GPText.section.font)
                if reliable, let current = trend.last?.kg {
                    HStack(alignment: .firstTextBaseline) {
                        Text(Units.massText(current)).textRole(.figure)
                        Spacer(minLength: 8)
                        if let change {
                            Text(T("casc3.prog.perWeek", Units.massText(change, signed: true)))
                                .font(GPText.section.font)
                                .foregroundStyle(Color.surfaceSecondary)
                                .monospacedDigit()
                        }
                    }
                    Text(T("casc3.prog.basis", recentCount))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if recentTrend.count >= 2 {
                        sparkline(recentTrend)
                    }
                } else {
                    Text(T("casc3.prog.noTrend")).font(GPText.section.font)
                    Text(T("casc3.prog.noTrend.d")).font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Hauptaktion der Seite (die eine Akzent-Taste, Etappe 2); derselbe Editor wie überall (WeightEntrySheet).
                Button { showWeight = true } label: {
                    Label(T("weight.add"), systemImage: "scalemass.fill")
                }
                .surfacePrimaryButton()
                NavigationLink(value: ProgressArea.weight) {
                    HStack {
                        Text(T("casc3.prog.weightDetail")).font(GPText.section.font)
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
                    .foregroundStyle(GPData.weight)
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
    private var recentStart: Date { Calendar.app.date(byAdding: .day, value: -28, to: .now) ?? .now }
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
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("progress.current")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        Text(Units.massText(current ?? 0)).font(GPText.title.font).monospacedDigit()
                    }
                    Spacer()
                    if planStore.plan != nil, Protection.showsBodyChanges(plan: planStore.plan) {
                        Text(Units.massText(gained, signed: true))
                            .font(GPText.section.font)
                            .foregroundStyle(Color.surfaceSecondary)
                    }
                }
                if showsPlan || recentWeights.count >= 2 {
                    chart
                    Text(showsPlan ? T("progress.chart.plan.d") : T("progress.chart.recent"))
                        .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(T("progress.chart.empty"))
                        .font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if planStore.plan != nil, !Protection(plan: planStore.plan).isActive {
                    Button {
                        withAnimation(.snappy) { showsPlan.toggle() }
                    } label: {
                        Label(showsPlan ? T("progress.plan.hide") : T("progress.plan.show"),
                              systemImage: showsPlan ? "chevron.up" : "chart.line.uptrend.xyaxis")
                            .frame(minHeight: 44)
                    }
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
                }
                // Direkt unter der Kurve: eine frühere Wiegung nachtragen (Datum im selben Editor).
                Button { showWeight = true } label: {
                    Label(T("casc3.weight.backfill"), systemImage: "calendar.badge.plus")
                        .frame(minHeight: 44)
                }
                .font(GPText.section.font)
                .foregroundStyle(.primary)
                if !weights.isEmpty {
                    // Frühere Wiegungen berichtigen oder löschen (G-21).
                    Button { showWeighIns = true } label: {
                        Label(T("weight.list.open"), systemImage: "list.bullet")
                            .frame(minHeight: 44)
                    }
                    .font(GPText.section.font)
                    .foregroundStyle(.primary)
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
                    .foregroundStyle(GPData.weight.opacity(0.45))
                    .symbolSize(28)
            }
            ForEach(Array(chartTrend.enumerated()), id: \.offset) { _, point in
                LineMark(x: .value("Datum", point.date), y: .value("kg", Units.displayMass(point.kg)), series: .value("s", "trend"))
                    .foregroundStyle(GPData.weight)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
                    .interpolationMethod(.catmullRom)
            }
            if showsPlan, let plan = planStore.plan {
                RuleMark(y: .value(T("progress.target"), Units.displayMass(plan.targetWeight)))
                    .foregroundStyle(GPData.reference)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    .annotation(position: .top, alignment: .leading) {
                        Text(T("progress.targetValue", plan.targetWeight.oneDecimal)).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    }
                // Gerade Rechenlinie, kein erwarteter Körperverlauf: darum beschriftet als „Plan“.
                LineMark(x: .value("Datum", plan.startDate), y: .value("Plan", Units.displayMass(plan.startWeight)), series: .value("s", "plan"))
                    .foregroundStyle(Color.secondary.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                LineMark(x: .value("Datum", plan.goalDate), y: .value("Plan", Units.displayMass(plan.targetWeight)), series: .value("s", "plan"))
                    .foregroundStyle(Color.secondary.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                    .annotation(position: .bottom, alignment: .trailing) {
                        Text(T("chart.plan")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    }
            }
        }
        .chartXScale(domain: chartDomain)
        .chartYScale(domain: .automatic(includesZero: false))
        // Paket P5 (Nr. 28): verschieben und zoomen.
        .chartZoomPan(start: chartDomain.lowerBound, end: chartDomain.upperBound)
        .frame(height: 220)
    }
}

// MARK: - Grundlage des Abgleichs

/// „Grundlage ansehen“ (`FS-ABG-GR`): jede Wiegung und jeder Tag mit „berücksichtigt“ oder „nicht berücksichtigt,
/// weil …“, auch außerhalb des Prüfzeitraums (F-A 4). Bei Essstörung und zahlenarm ohne kg-Werte. Mit `highlight`
/// ist eine eben gespeicherte Wiegung markiert (aus `FS-WIEG` „Im Wochen-Abgleich ansehen“).
struct WeighInBasisView: View {
    @Environment(\.dismiss) private var dismiss
    let rows: [WeighInBasis.Row]
    let showsKg: Bool
    var days: [WeighInBasis.DayRow] = []
    var periodText: String? = nil
    var nextCheck: Date? = nil
    var highlight: Date? = nil
    /// In einem Blatt mit eigener Navigation (aus `FS-WIEG`) keine zweite.
    var embedded: Bool = false

    var body: some View {
        if embedded {
            list
        } else {
            NavigationStack { list }
                .presentationDetents([.medium, .large])
        }
    }

    /// Die markierte Wiegung ins Bild rollen, auch wenn sie weit unten steht (z. B. außerhalb des Zeitraums, Bild 24i).
    private var list: some View {
        ScrollViewReader { reader in
            listContent
                .onAppear {
                    guard let target = rows.first(where: isHighlighted) else { return }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation { reader.scrollTo(target.date, anchor: .center) }
                    }
                }
        }
    }

    private var listContent: some View {
        List {
            Section {
                Text(T("casc3.basis.intro"))
                    .font(GPText.body.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let periodText {
                    LabeledContent(T("prot4.basis.periodTitle"), value: periodText)
                        .font(GPText.body.font)
                }
            }
            if rows.isEmpty {
                Text(T("weight.list.empty")).foregroundStyle(Color.surfaceSecondary)
            } else {
                Section {
                    ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                        rowView(row).id(row.date)
                    }
                } header: {
                    Text(T("prot4.basis.weighIns"))
                }
            }
            if !days.isEmpty {
                Section {
                    ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                        dayView(day)
                    }
                } header: {
                    Text(T("prot4.basis.days"))
                } footer: {
                    Text(T("prot4.basis.days.d"))
                }
            }
        }
        .navigationTitle(T("casc3.basis.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !embedded {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
    }

    private func isHighlighted(_ row: WeighInBasis.Row) -> Bool {
        guard let highlight else { return false }
        return abs(row.date.timeIntervalSince(highlight)) < 1
    }

    private func rowView(_ row: WeighInBasis.Row) -> some View {
        let counted: Bool = row.status == .counted
        let marked: Bool = isHighlighted(row)
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: counted ? "checkmark.circle.fill" : "minus.circle")
                .foregroundStyle(Color.surfaceSecondary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.date.shown(date: .abbreviated, time: .omitted))
                    .fontWeight(marked ? .semibold : .regular)
                Text(reason(row.status)).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if marked {
                    Text(T("prot4.basis.thisOne")).font(GPText.caption.font)
                }
            }
            Spacer(minLength: 8)
            if showsKg {
                Text(Units.massText(row.kg)).monospacedDigit().foregroundStyle(Color.surfaceSecondary)
            }
        }
        .listRowBackground(marked ? Color.secondary.opacity(0.12) : Color(uiColor: .secondarySystemGroupedBackground))
        .accessibilityElement(children: .combine)
    }

    private func dayView(_ row: WeighInBasis.DayRow) -> some View {
        let counted: Bool = row.status == .counted
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: counted ? "checkmark.circle.fill" : "minus.circle")
                .foregroundStyle(Color.surfaceSecondary)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.day.shown(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                Text(dayReason(row.status)).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func reason(_ status: WeighInBasis.Status) -> String {
        WeighInBasis.reasonText(status, periodText: periodText, nextCheck: nextCheck)
    }

    private func dayReason(_ status: WeighInBasis.DayStatus) -> String {
        switch status {
        case .counted: return T("prot4.basis.counted")
        case .notLogged: return T("prot4.basis.day.notLogged")
        case .incomplete: return T("prot4.basis.day.incomplete")
        }
    }
}

/// `FS-ABG-GR` mit eigenem Laden aus Waage, Tagebuch und Einstellungen. Geöffnet aus `FS-WIEG` nach dem Speichern
/// („Im Wochen-Abgleich ansehen“) mit der eben gespeicherten Wiegung markiert, auch außerhalb der Prüfwoche.
struct WeeklyBasisScreen: View {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date) private var meals: [Meal]
    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0
    /// N6: Eine geänderte Gesundheits-Angabe rechnet den Abgleich sofort neu.
    @AppStorage(LoseHealthCheck.storageKey) private var healthAnswer = ""
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    let highlight: Date?

    private var settings: WeeklyCheckSettings { WeeklyCheckSettings.decode(checkSettingsData) }
    private var exp: ExpenditureSettings { ExpenditureSettings.decode(expSettingsData) }
    private var allWeights: [(date: Date, kg: Double)] { weights.map { (date: $0.date, kg: $0.kg) } }
    private var mealDates: [Date] { meals.map(\.date) }
    private var incomplete: Set<String> { DayCompleteness.incompleteDays(DayCompleteness.load()) }

    private var check: WeeklyCheck? {
        guard let plan = planStore.plan else { return nil }
        return WeeklyCheck.evaluate(plan: plan, weights: exp.weights(allWeights), mealDates: mealDates,
                                    incompleteDays: incomplete, settings: settings,
                                    healthFlag: healthAnswer == LoseHealthCheck.applies,
                                    protectionKg: TargetPriority.weightKg(plan: plan, weights: allWeights))
    }

    var body: some View {
        let period: (start: Date, end: Date) = WeighInBasis.period(check: check)
        let rows: [WeighInBasis.Row] = WeighInBasis.rows(weights: allWeights, basisSince: exp.dataSince, period: period)
        let days: [WeighInBasis.DayRow] = WeighInBasis.days(mealDates: mealDates, incompleteDays: incomplete,
                                                            period: period)
        let gate: GateState = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
        let showsKg: Bool = Protection.showsWeighHabit(plan: planStore.plan) && !gate.numberFree
        WeighInBasisView(rows: rows, showsKg: showsKg, days: days, periodText: WeighInBasis.periodText(period),
                         nextCheck: settings.nextDue(lastHandled: weeklyHandled), highlight: highlight, embedded: true)
    }
}

// MARK: - Wochen-Abgleich

/// Wochen-Abgleich direkt auf „Fortschritt“: Waage und Essen getrennt, Zähler bis zum ersten Abgleich, Vorschlag oder
/// Grund, „Grundlage ansehen“. In Schutzfällen nie ein Vorschlag (G-14). Einstellungen nur als Verknüpfung zum
/// Stammplatz in Plan (D-27).
struct WeeklyCheckCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(CoreServices.self) private var core
    /// Erklärung „Ziel an die Waage anpassen“ (Premium, `PremiumGate`); öffnet nur auf Tipp.
    @State private var showPremiumInfo = false
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date) private var meals: [Meal]

    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0
    /// N6: Eine geänderte Gesundheits-Angabe rechnet den Abgleich sofort neu.
    @AppStorage(LoseHealthCheck.storageKey) private var healthAnswer = ""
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
                                    settings: checkSettings, healthFlag: healthAnswer == LoseHealthCheck.applies,
                                    protectionKg: TargetPriority.weightKg(plan: plan, weights: allWeights))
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

    /// Prüfzeitraum: der des Abgleichs, sonst das Fenster, das er betrachtet (auch vor dem ersten Abgleich ein Nachweis).
    private var basisPeriod: (start: Date, end: Date) { WeighInBasis.period(check: weeklyCheck) }

    private var basisRows: [WeighInBasis.Row] {
        WeighInBasis.rows(weights: allWeights, basisSince: expSettings.dataSince, period: basisPeriod)
    }

    /// Waage und Tagebuch je Tag (154): berücksichtigt oder Grund.
    private var basisDays: [WeighInBasis.DayRow] {
        let mealDates: [Date] = meals.map(\.date)
        return WeighInBasis.days(mealDates: mealDates,
                                 incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()),
                                 period: basisPeriod)
    }

    private var periodText: String { WeighInBasis.periodText(basisPeriod) }

    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var showHelp = false

    /// Zentrale Schutzprüfung (F5): Schutzfall ausgesetzt mit Hilfe, zahlenarm ohne Zahlen.
    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    var body: some View {
        if planStore.plan != nil {
            if gate.numberFree {
                calmCard
            } else {
                fullCard
            }
        }
    }

    /// Zahlenarm und Schutzfall: kein Vorschlag mit Zahlen, keine Ergebniszahl; Grundlage ohne kg.
    private var calmCard: some View {
        let protection: Bool = gate.protection
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("weekly.title"), systemImage: "arrow.triangle.2.circlepath")
                    .font(GPText.section.font)
                Text(T("casc3.check.purpose")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                GoalModeBadge(plan: planStore.plan)
                Text(protection ? T("prot4.check.protected") : T("prot4.check.calm"))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                if protection {
                    Button(T("prot4.help.link")) { showHelp = true }
                        .font(.footnote.weight(.semibold))
                        .buttonStyle(.borderless)
                } else {
                    footerLinks
                }
            }
        }
        .id("weekly")
        .sheet(isPresented: $showBasis) {
            WeighInBasisView(rows: basisRows, showsKg: false, days: basisDays, periodText: periodText,
                             nextCheck: checkSettings.nextDue(lastHandled: weeklyHandled))
        }
        .sheet(isPresented: $showHelp) {
            NavigationStack { HelpResourcesView(onClose: { showHelp = false }) }
        }
    }

    @ViewBuilder private var fullCard: some View {
        if planStore.plan != nil {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("weekly.title"), systemImage: "arrow.triangle.2.circlepath")
                        .font(GPText.section.font)
                    Text(T("casc3.check.purpose")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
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
                        .tint(Color.primary)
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
                WeighInBasisView(rows: basisRows, showsKg: Protection.showsWeighHabit(plan: planStore.plan),
                                 days: basisDays, periodText: periodText,
                                 nextCheck: checkSettings.nextDue(lastHandled: weeklyHandled))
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
                Text(T("weekly.protected")).font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                // Paket P9 (G-A10): Gewicht fällt deutlich. Im Schutzfall ändert GainPlate keine Zahl, nennt aber ruhig,
                // mit wem man das bespricht.
                if check.fastLoss || check.fallingBrake {
                    Label(T("p9.weekly.protectedFalling"), systemImage: "stethoscope")
                        .font(GPText.body.font)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text(T("weekly.actual", signed(check.actualPerWeek), signed(check.plannedPerWeek)))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
                if let note = FastLossRaiseNote.recent(plan: planStore.plan) {
                    // Zu schnelle Abnahme: GainPlate hat selbst angehoben (Schutzregel), kein Knopf zum Überspringen.
                    // Paket P9 (G-A10): dasselbe beim Halten und Definieren, mit eigenem Grund.
                    Label(T(note.reasonKey), systemImage: "stethoscope")
                        .font(GPText.body.font)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("all1.weekly.raised", note.deltaKcal.whole, note.newTarget.whole))
                        .font(GPText.section.font)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T(note.changeKey)).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else if checkSettings.isDue(lastHandled: weeklyHandled) || checkEarly {
                    // Der Vorschlag, der das Ziel anpasst, gehört zu Premium. Die Woche selbst bleibt gratis.
                    if (check.kind == .raise || check.kind == .lower) && !PremiumGate.hasAccess(core) {
                        weeklyPremiumLine(check)
                    } else {
                        weeklyDecision(check)
                    }
                } else {
                    Text(T("weekly.done")).font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                    weeklyNextLine
                    // Früher prüfen (Nr. 138): zeigt den Abgleich schon vor dem gewählten Tag.
                    Button(T("gx.weekly.now")) { withAnimation(.snappy) { checkEarly = true } }
                        .buttonStyle(.bordered).tint(Color.primary)
                        .controlSize(.small)
                        .tint(Color.primary)
                }
                // Eigene Zeile mit festem Umbruch: die Quelle war abgeschnitten (Urteil Runde 1, Punkt 10).
                Label(SourceNote(.calculated, source: T("weekly.source")).text, systemImage: "function")
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else if !Protection.allowsGoalSuggestion(plan: planStore.plan) {
            Text(T("weekly.protected")).font(GPText.body.font)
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
            .tint(Color.primary)
        }
        // Erklärung nur ohne Schutzfall: Sie spricht von Vorschlägen für ein neues Ziel (G-14).
        if Protection.allowsGoalSuggestion(plan: planStore.plan) {
            Button { showWeeklyHelp = true } label: {
                Label(T("weekly.how"), systemImage: "questionmark.circle")
                    .font(.footnote.weight(.semibold))
            }
            .buttonStyle(.borderless)
            .tint(Color.primary)
        }
        // Stammplatz der Einstellungen ist Plan › Feineinstellungen zum Ziel; hier nur eine Verknüpfung.
        NavigationLink {
            WeeklyCheckSettingsView()
        } label: {
            Label(T("casc3.check.settingsLink"), systemImage: "arrow.up.forward.square")
                .font(.footnote.weight(.semibold))
        }
        .tint(Color.primary)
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
            .font(GPText.section.font)
            .fixedSize(horizontal: false, vertical: true)
            if progress.hasWeighIn {
                ProgressView(value: progress.fraction)
                    .tint(Color.primary)
                    .accessibilityLabel(T("weekly.count.day", progress.day, progress.totalDays))
                Text(T("weekly.count.day", progress.day, progress.totalDays))
                    .font(GPText.caption.font.monospacedDigit())
                    .foregroundStyle(Color.surfaceSecondary)
            }
            Label {
                Text(T("weekly.count.weighins", progress.weighIns, progress.neededWeighIns))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: progress.weighInsMet ? "checkmark.circle.fill" : "scalemass")
                    .foregroundStyle(Color.surfaceSecondary)
            }
            Label {
                Text(T("weekly.count.logged", progress.loggedDays, progress.neededLoggedDays))
                    .font(GPText.body.font)
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: progress.loggedDays >= progress.neededLoggedDays ? "checkmark.circle.fill" : "fork.knife")
                    .foregroundStyle(Color.surfaceSecondary)
            }
            Text(T("weekly.need"))
                .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Vorschlag, „passt“ oder der Grund, warum es keinen Vorschlag gibt.
    /// Ohne Premium: kein Vorschlag. Ein Hinweis auf Premium nur, wenn die Woche nach Plan oder besser lief, nie nach
    /// Gewichtsverlust oder verfehltem Ziel und nie im Schutzfall.
    @ViewBuilder private func weeklyPremiumLine(_ check: WeeklyCheck) -> some View {
        let hint: Bool = PremiumGate.allowsHintInWeeklyCheck(actualPerWeek: check.actualPerWeek,
                                                             plannedPerWeek: check.plannedPerWeek,
                                                             gate: GateState.current(plan: planStore.plan))
        Text(T("pay5.weekly.own"))
            .font(GPText.body.font)
            .fixedSize(horizontal: false, vertical: true)
        if hint {
            Button {
                showPremiumInfo = true
            } label: {
                HStack(spacing: 6) {
                    Text(T("pay5.weekly.more"))
                    PremiumMark()
                }
                .font(.footnote.weight(.semibold))
            }
            .buttonStyle(.borderless)
            .tint(Color.primary)
            .sheet(isPresented: $showPremiumInfo) {
                PremiumExplainSheet(feature: .weeklyAdjust)
            }
        }
    }

    @ViewBuilder private func weeklyDecision(_ check: WeeklyCheck) -> some View {
        // Abnehmen deutlich schneller als geplant (Auflage 2): ruhig, mit ärztlichem Rat, ohne Lob.
        if check.fastLoss {
            Label(T("all1.weekly.fastLoss"), systemImage: "stethoscope")
                .font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
        } else if check.fallingBrake {
            // Paket P9 (G-A10): Bremse beim Halten oder Definieren.
            Label(T("p9.weekly.falling"), systemImage: "stethoscope")
                .font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
        }
        switch check.kind {
        case .protected:
            EmptyView()
        case .manualProgram:
            // Manuelles Programm: kein Vorschlag, die Ziele bleiben beim Nutzer.
            Text(T("weekly.manual")).font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
        case .locked:
            // Ziel gesperrt (G-29): klar sagen, dass nichts geändert wird, und wo man es löst.
            Text(T(Stage2Wording.key("g29.weekly.locked"))).font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
        case .paused:
            Text(T("gx.weekly.paused", (checkSettings.pausedUntil ?? .now).shown(.dateTime.day().month(.wide))))
                .font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
        case .adjustmentOff:
            Text(T("gx.weekly.adjustOff")).font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
        case .defineEnded:
            // Definieren ist um (Punkt 9): kein neues Ziel, nur der klare Weg zurück zum Aufbau.
            Text(T("dec5.weekly.defineEnded")).font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("dec5.define.back")) {
                if let plan = planStore.plan {
                    planStore.plan = TargetPriority.offered(GoalModes.endDefining(plan), from: plan,
                                                            currentKg: TargetPriority.weightKg(plan: plan, weights: allWeights))
                }
                weeklyHandled = Date().timeIntervalSince1970
                checkEarly = false
                Haptics.success()
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.accent)
        case .keep:
            // GP-0347 (Paket-D-Wortlaut): an der Untergrenze ein eigener ruhiger Satz statt „Passt“ (nie im Schutzfall).
            Text(T(check.keepKey(goal: Z2TargetRange.goal(of: planStore.plan)), check.newTarget.whole))
                .font(GPText.section.font)
                .fixedSize(horizontal: false, vertical: true)
            weeklyBasis(check)
        case .unclearLoss:
            // Ungeklärter Gewichtsverlust (Entscheidung 2.12.2026): kein höheres Ziel, ein ruhiger Hinweis.
            Text(T("weekly.loss")).font(GPText.section.font)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("weekly.loss.d", Units.massText(abs(check.actualPerWeek))))
                .font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        case .tooFewWeighIns:
            Text(T("weekly.weighIns")).font(GPText.section.font)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("weekly.weighIns.d", String(check.weighIns), String(WeeklyCheck.minWeighIns)))
                .font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        case .tooFewLoggedDays:
            // Lückenhaftes Tagebuch: kein Vorschlag, nur der Grund.
            Text(T("weekly.gaps")).font(GPText.section.font)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("weekly.gaps.d", String(check.loggedDays), String(check.periodDays), String(check.neededLoggedDays)))
                .font(GPText.body.font).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        case .raise, .lower:
            Text(check.kind == .raise
                 ? T("weekly.raise", abs(check.deltaKcal).whole, check.newTarget.whole)
                 : T("weekly.lower", abs(check.deltaKcal).whole, check.newTarget.whole))
                .font(GPText.section.font)
                .fixedSize(horizontal: false, vertical: true)
            // Vor dem Übernehmen: bisher → neu, Zeitraum und worauf der Vorschlag beruht.
            Text(T("weekly.compare", check.oldTarget.whole, check.newTarget.whole))
                .font(GPText.section.font.monospacedDigit())
                .fixedSize(horizontal: false, vertical: true)
            // „Ziel vorausdenken“ (122): sichtbar sagen, welcher Teil vorausgedacht ist, nie eine verborgene Korrektur.
            if check.anticipatedKcal > 0 {
                Text(T("dec5.weekly.ahead", check.anticipatedKcal.whole))
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let plan = planStore.plan {
                OwnCarbsLine(move: TargetPriority.carbsMove(from: plan, to: check.applied(to: plan)), plan: plan)
                    .font(GPText.caption.font)
            }
            weeklyBasis(check)
            HStack {
                Button(T("weekly.apply")) {
                    if let plan = planStore.plan {
                        planStore.pendingReason = .weeklyCheck
                        let next: GainPlan = check.applied(to: plan)
                        planStore.plan = next
                        // GP-0343 (H4): merken, ob dieses Ziel zum Schutz angehoben wurde (Satz auf „Heute“).
                        Z2TargetRange.noteWeeklyResult(braking: check.fallingBrake || check.fastLoss,
                                                       newTarget: next.kcalTarget)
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
                .buttonStyle(.bordered).tint(Color.primary)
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
            Text(T("gx.weekly.next", next.shown(.dateTime.weekday(.wide).day().month(.abbreviated))))
                .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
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
            .font(GPText.body.font)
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
                .font(GPText.body.font)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "fork.knife")
        }
        // Als „nicht alles eingetragen“ markierte Tage zählen im Abgleich nicht (G-A3).
        if facts.markedIncomplete > 0 {
            Text(T("weekly.food.incomplete", facts.markedIncomplete))
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Worauf der Vorschlag beruht: Zeitraum und dass nur die Waage zählt.
    private func weeklyBasis(_ check: WeeklyCheck) -> some View {
        let from = check.periodStart.shown(.dateTime.day().month(.abbreviated))
        let to = check.periodEnd.shown(.dateTime.day().month(.abbreviated))
        return Text(T("weekly.basis", from, to, String(check.weighIns)))
            .font(GPText.caption.font)
            .foregroundStyle(Color.surfaceSecondary)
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
    @AppStorage(ProtectionDefaults.badgesKey) private var badgesStored = ProtectionDefaults.badges
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var showWeight = false

    private var gate: GateState { GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers) }

    private var current: Double? {
        let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
        let basis = ExpenditureSettings.decode(expSettingsData).weights(list)
        return WeightTrend.smooth(basis).last?.kg ?? planStore.plan?.startWeight
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Etappen sind eine Prognose: im Schutzfall keine Prozent-Etappen (V3).
            if planStore.plan != nil, ProtectionGate.shows(.forecast, gate) {
                GPSectionTitle(T("progress.roadmap"))
                RoadmapView(steps: roadmapSteps)
            }
            // Abzeichen (FS-ABZ): Inhalt nennen statt zählen (D-30); im Schutzfall überall aus, gesammelte bleiben.
            if ProtectionGate.badgesOn(stored: badgesStored, gate) {
                GPSectionTitle(T("progress.badges"), trailing: T("prot4.badges.contents"))
                Card(padding: GPSpace.outer) { BadgeGrid(store: badges) }
            } else if gate.protection {
                ProtectedPlaceholder(text: T("prot4.badges.protected"))
            }
            stats
            // Einstellungen der Seite: Abzeichen an/aus (ab Werk an). Im Schutzfall nicht einschaltbar.
            if ProtectionGate.mayTrigger(.enableBadges, gate) {
                Card(padding: GPSpace.outer) {
                    Toggle(isOn: $badgesStored) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("prot4.badges.toggle"))
                            Text(T("prot4.badges.toggle.d")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            // Serien (153) sind offen (A 3): kein Schalter und keine Anzeige bis zur Entscheidung. Der Code bleibt
            // (`streakToggle`), wird aber nicht gezeigt.
            if ProtectionGate.shows(.streaks, gate) { streakToggle }
        }
        .sheet(isPresented: $showWeight) {
            WeightEntrySheet(initial: current ?? 70)
        }
    }

    /// Früherer Serien-Schalter; offen (153), nur noch hinter der Schutzprüfung, die ihn nie zeigt.
    private var streakToggle: some View {
        Card(padding: GPSpace.outer) {
            Toggle(isOn: $streaksShown) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("casc3.streak.toggle"))
                    Text(T("casc3.streak.toggle.d")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var stats: some View {
        let streak = Streaks.compute(dates: meals.map(\.date))
        let daysLogged = Set(meals.map { Calendar.app.startOfDay(for: $0.date) }).count
        // Serien sind offen (153): nie sichtbar, auch wenn der Schalter früher an war.
        let showsStreak = ProgressDefaults.showsStreak(enabled: streaksShown, plan: planStore.plan)
            && ProtectionGate.shows(.streaks, gate)
        return HStack(spacing: 10) {
            if showsStreak {
                StatTile(value: "\(streak.current)", label: T("progress.streak"))
                StatTile(value: "\(streak.best)", label: T("progress.bestStreak"))
            }
            StatTile(value: "\(daysLogged)", label: T("progress.days"))
        }
    }

    private var roadmapSteps: [RoadmapStep] {
        guard let plan = planStore.plan else { return [] }
        let currentWeight = current ?? plan.startWeight
        let milestones = planStore.milestones(currentWeight: currentWeight)
        var steps: [RoadmapStep] = [
            RoadmapStep(id: "start", title: T("road.start", plan.startWeight.oneDecimal),
                        detail: T("road.start.d", plan.startDate.shown(date: .abbreviated, time: .omitted)), state: .done)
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
            let weeks = plan.weeklyGainKg > 0 ? Int((abs(milestone.weight - plan.startWeight) / plan.weeklyGainKg).rounded(.up)) : 0
            let eta = Calendar.app.date(byAdding: .weekOfYear, value: weeks, to: plan.startDate) ?? plan.startDate
            let toGo = plan.isLosing ? max(currentWeight - milestone.weight, 0) : max(milestone.weight - currentWeight, 0)
            let title = isGoal ? T("road.goal", milestone.weight.oneDecimal) : T("road.stage", index + 1, milestone.weight.oneDecimal)
            let detail: String
            if state == .done {
                detail = T("road.reached")
            } else if state == .current {
                detail = T("road.current.d", toGo.oneDecimal, eta.shown(.dateTime.day().month(.wide)))
            } else {
                detail = T("road.eta", eta.shown(.dateTime.day().month(.wide)))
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
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProgressDefaults.bodyPhotosKey) private var photosShown = false

    var body: some View {
        List {
            Section {
                Text(T("casc3.bodySettings.purpose"))
                    .font(GPText.body.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            BodySettingsSection()
            // Körperfotos einschalten: im Schutzfall nicht möglich (V3 Nr. 3); gespeicherte Fotos bleiben.
            if ProtectionGate.mayTrigger(.enableBodyPhotos, GateState.current(plan: planStore.plan)) {
                Section {
                    Toggle(isOn: $photosShown) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("casc3.photos.toggle"))
                            Text(T("casc3.photos.toggle.d")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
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
    @AppStorage(ProtectionDefaults.balanceKey) private var balanceStored = ProtectionDefaults.balance
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    let area: ProgressArea

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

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
            // Schutzfall: kein Trend, keine Prognose (V3); eine gewünschte Wiegung bleibt sachlich möglich.
            if ProtectionGate.shows(.progressTrend, gate) {
                InsightsSection(metrics: [.weightTrend, .goalProgress], showsNutrientCard: false, showsReviewLink: false)
            }
        case .body:
            bodyContent
        case .energy:
            energyContent
            linkCard(title: T("casc3.energy.how"), purpose: T("casc3.energy.how.d"), systemImage: "function") {
                SourcesMethodsView()
            }
        case .everyday:
            // F10 (E-33, E-34): Wasser nur eingeschaltet; Schritte aus Apple Health, sonst von Hand. Ziele ab Werk aus.
            WaterCard().id("water")
            if readSteps {
                StepsCard().id("steps")
            } else {
                ManualStepsCard().id("steps")
                linkCard(title: T("casc3.steps.connect"), purpose: T("casc3.steps.connect.d"), systemImage: "figure.walk") {
                    HealthSettingsView()
                }
            }
            HabitsCard(meals: meals, plan: planStore.plan).id("habits")
            EverydaySettingsCard().id("everydaySettings")
        case .review:
            PeriodCard().id("period")
            NavigationLink(value: ProgressPage.yearReview) {
                Card(padding: GPSpace.outer) {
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

    /// `FS-VB` Verbrauch und Bilanz: Bilanz ab Werk aus (V4); „Bilanz einschalten“ mit Erklärung, im Schutzfall nicht
    /// möglich und die ganze Seite ausgeblendet; zahlenarm nur die Erklärung.
    @ViewBuilder private var energyContent: some View {
        let state: GateState = gate
        if !ProtectionGate.shows(.expenditure, state) {
            ProtectedPlaceholder(text: T("prot4.energy.protected"))
        } else if !ProtectionGate.showsNumbers(.expenditure, state) {
            ProtectedPlaceholder(text: T("prot4.energy.calm"))
        } else {
            let balanceOn: Bool = ProtectionGate.balanceOn(stored: balanceStored, state)
            let metrics: [InsightMetric] = balanceOn ? [InsightMetric.expenditure, InsightMetric.energyBalance]
                : [InsightMetric.expenditure]
            InsightsSection(metrics: metrics, showsNutrientCard: false, showsReviewLink: false)
            if balanceOn {
                Card(padding: GPSpace.outer) { BalanceSummaryView(meals: meals, plan: planStore.plan) }
                Button(T("prot4.balance.off")) { balanceStored = false }
                    .font(.footnote.weight(.semibold))
                    .buttonStyle(.borderless)
            } else if ProtectionGate.mayTrigger(.enableBalance, state) {
                Card(padding: GPSpace.outer) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("prot4.balance.title")).font(GPText.section.font)
                        Text(T("prot4.balance.d")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("prot4.balance.on")) { balanceStored = true }
                            .font(GPText.section.font)
                            .buttonStyle(.bordered).tint(Color.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    @ViewBuilder private var bodyContent: some View {
        HealthOfferCard().id("healthOffer")
        BodyFatCard().id("bodyfat")
        MeasuresCard().id("measures")
        // Fortschrittsfotos ab Werk aus; wer schon Fotos hat, sieht sie weiter.
        // Schutzfall: Fotos und Vergleiche ausgeblendet, Daten bleiben gespeichert (V3).
        if ProgressDefaults.showsBodyPhotos(enabled: photosShown, photoCount: photos.count),
           ProtectionGate.shows(.bodyPhotos, gate) {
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
            Card(padding: GPSpace.outer) {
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
