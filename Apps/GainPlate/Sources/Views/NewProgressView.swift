import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Schlanke „Fortschritt“-Seite der neuen Oberfläche (Paket P12): Gewicht mit Kurve und Zielmonat, Kalorien der Woche,
/// Serie und, nur wenn es heute einen gibt, der Wochen-Vorschlag des lernenden Verbrauchs. Aussehen nur über
/// `SurfaceStyle.current`. Die alte Seite (`ProgressScreen`) bleibt für Fassung 1 bestehen.
/// Schutzfall und zahlenarme Ansicht: keine Gewichtszahlen, keine Kurve, keine Kalorien-Balken (`ProtectionGate`);
/// dort steht die ruhige Gewichtskarte der alten Seite (`WeightHeaderCard`).
struct NewProgressView: View {
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @AppStorage(WeeklyCheck.storageKey) private var weeklyHandled: Double = 0
    @AppStorage(WeeklyCheckSettings.storageKey) private var checkSettingsData = Data()
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    @State private var showWeight = false
    @State private var weightRange: NewProgressSummary.WeightRange = .quarter

    private var style: SurfaceStyle { SurfaceStyle.current }

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
    }

    private var summary: NewProgressSummary {
        NewProgressSummary.make(plan: planStore.plan, weights: weights, meals: meals, gate: gate,
                                checkSettings: WeeklyCheckSettings.decode(checkSettingsData),
                                expenditure: ExpenditureSettings.decode(expSettingsData),
                                weeklyHandled: weeklyHandled,
                                incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
    }

    var body: some View {
        let data: NewProgressSummary = summary
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: style.spacing.m) {
                    Text(T("tab.progress"))
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(style.primaryText.color)
                    if data.showsWeightNumbers {
                        weightCard(data)
                    } else {
                        // Schutzfall und zahlenarm: die ruhige Karte der alten Seite, ohne Zahl und ohne Kurve.
                        WeightHeaderCard()
                    }
                    if data.showsWeekCard { weekCard(data) }
                    if NewProgressSummary.showsStreaks, let days = data.streak { streakCard(days) }
                    if data.hasSuggestion { WeeklyCheckCard() }
                }
                .padding(.horizontal, style.spacing.m)
                .padding(.vertical, style.spacing.m)
                .gpReadableWidth()
            }
            .background(style.background.color)
            .toolbar(.hidden, for: .navigationBar)
            .progressDestinations()
        }
        .sheet(isPresented: $showWeight) {
            WeightEntrySheet(initial: weights.last?.kg ?? planStore.plan?.startWeight ?? 70)
        }
    }

    // MARK: Gewicht

    private func weightCard(_ data: NewProgressSummary) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("np12.weight.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            if let kg = data.currentKg {
                Text(Units.massText(kg))
                    .font(.system(size: 40, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            } else {
                Text(T("np12.weight.none"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let goal = data.goalKg {
                Text(T("np12.weight.goal", Units.massText(goal)))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            if let month = data.targetMonth {
                Text(T("np12.weight.expected", month.formatted(.dateTime.month(.wide).year())))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let progress = data.goalProgress {
                // Weg zum Ziel als Balken (Branchenstandard), am Trend gemessen.
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    ProgressView(value: progress)
                        .tint(style.kcalAccent.color)
                        .accessibilityHidden(true)
                    Text(T("ns.goal.progress", "\(Int((progress * 100).rounded()))"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                }
                .accessibilityElement(children: .combine)
            }
            weightChart(data)
            Button { showWeight = true } label: {
                Label(T("weight.add"), systemImage: "scalemass")
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    @ViewBuilder private func weightChart(_ data: NewProgressSummary) -> some View {
        let shown: [NewProgressSummary.WeightPoint] = data.rangePoints(weightRange)
        if data.weightPoints.count >= 2 {
            Picker(T("ns.range.title"), selection: $weightRange) {
                ForEach(NewProgressSummary.WeightRange.allCases) { r in Text(T(r.titleKey)).tag(r) }
            }
            .pickerStyle(.segmented)
        }
        if shown.count >= 2 {
            Chart(shown) { point in
                LineMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(style.kcalAccent.color)
                    .interpolationMethod(.monotone)
                PointMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(style.kcalAccent.color)
                    .symbolSize(20)
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .frame(height: 140)
            .accessibilityHidden(true)
            if let change = data.rangeChange(weightRange) {
                // Veränderung im gewählten Zeitraum (Branchenstandard), ohne Wertung.
                Text(T("ns.range.change", Units.massText(change, signed: true)))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
            }
        } else {
            Text(T("np12.weight.chart.empty"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Woche

    private func weekCard(_ data: NewProgressSummary) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("np12.week.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            if data.showsWeekNumbers {
                Text(T("np12.week.sub"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                weekChart(data)
            } else {
                Text(T("np12.week.calm"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                calmDays(data)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func dayLabel(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated))
    }

    private func weekChart(_ data: NewProgressSummary) -> some View {
        Chart {
            ForEach(data.week) { day in
                BarMark(x: .value("Tag", dayLabel(day.date)), y: .value("kcal", day.eaten))
                    .foregroundStyle(style.kcalAccent.color.opacity(day.isToday ? 1 : 0.7))
                    .cornerRadius(4)
            }
            ForEach(data.week) { day in
                LineMark(x: .value("Tag", dayLabel(day.date)), y: .value("Ziel", day.target),
                         series: .value("Reihe", "ziel"))
                    .foregroundStyle(style.secondaryText.color)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
            }
        }
        .chartYScale(domain: 0...(data.weekMax * 1.1))
        .frame(height: 160)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("np12.week.title"))
    }

    /// Ohne Zahlen: nur Punkte, an welchen Tagen etwas eingetragen ist.
    private func calmDays(_ data: NewProgressSummary) -> some View {
        HStack(spacing: style.spacing.s) {
            ForEach(data.week) { day in
                VStack(spacing: style.spacing.xs) {
                    Image(systemName: day.hasEntries ? "circle.fill" : "circle")
                        .foregroundColor(day.hasEntries ? style.kcalAccent.color : style.secondaryText.color)
                    Text(dayLabel(day.date))
                        .font(.caption2)
                        .foregroundColor(style.secondaryText.color)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("np12.week.calm"))
    }

    // MARK: Serie

    private func streakCard(_ days: Int) -> some View {
        HStack(spacing: style.spacing.s) {
            Image(systemName: "flame")
                .font(.title2)
                .foregroundColor(style.kcalAccent.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(T("np12.streak.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                Text(days == 0 ? T("np12.streak.none") : days == 1 ? T("np12.streak.one") : T("np12.streak.many", days))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
