import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Fortschritt: Gewichtskurve, Fahrplan zum Zielgewicht, Kennzahlen, Abzeichen.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date) private var meals: [Meal]

    @State private var showWeight = false

    private var current: Double? { weights.last?.kg ?? planStore.plan?.startWeight }
    private var gained: Double {
        guard let plan = planStore.plan, let current else { return 0 }
        return current - plan.startWeight
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    chartCard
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
            .background(Color.screenBackground)
            .navigationTitle(T("tab.progress"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showWeight = true } label: { Image(systemName: "plus.circle.fill").font(.title3) }
                        .accessibilityLabel(T("weight.add"))
                }
            }
            .sheet(isPresented: $showWeight) {
                WeightEntrySheet(initial: current ?? 70)
            }
        }
    }

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("progress.current")).font(.caption).foregroundStyle(.secondary)
                        Text("\((current ?? 0).oneDecimal) kg").font(theme.font(.title, weight: .bold)).monospacedDigit()
                    }
                    Spacer()
                    if planStore.plan != nil {
                        Text((gained >= 0 ? "+" : "") + "\(gained.oneDecimal) kg")
                            .font(theme.font(.headline, weight: .bold))
                            .foregroundStyle(gained >= 0 ? theme.accent : .secondary)
                    }
                }
                if weights.count >= 2 || planStore.plan != nil {
                    Chart {
                        ForEach(weights) { entry in
                            LineMark(x: .value("Datum", entry.date), y: .value("kg", entry.kg), series: .value("s", "weight"))
                                .foregroundStyle(theme.accent)
                                .interpolationMethod(.catmullRom)
                            PointMark(x: .value("Datum", entry.date), y: .value("kg", entry.kg))
                                .foregroundStyle(theme.accent)
                        }
                        if let plan = planStore.plan {
                            RuleMark(y: .value(T("progress.target"), plan.targetWeight))
                                .foregroundStyle(theme.accentSecondary)
                                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                                .annotation(position: .top, alignment: .leading) {
                                    Text(T("progress.targetValue", plan.targetWeight.oneDecimal)).font(.caption2).foregroundStyle(.secondary)
                                }
                            LineMark(x: .value("Datum", plan.startDate), y: .value("Plan", plan.startWeight), series: .value("s", "plan"))
                                .foregroundStyle(Color.secondary.opacity(0.5))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                            LineMark(x: .value("Datum", plan.goalDate), y: .value("Plan", plan.targetWeight), series: .value("s", "plan"))
                                .foregroundStyle(Color.secondary.opacity(0.5))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                        }
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 190)
                }
                Button { showWeight = true } label: {
                    Label(T("weight.add"), systemImage: "scalemass.fill")
                }
                .buttonStyle(.secondary)
            }
        }
    }

    private var stats: some View {
        let streak = Streaks.compute(dates: meals.map(\.date))
        let daysLogged = Set(meals.map { Calendar.current.startOfDay(for: $0.date) }).count
        return HStack(spacing: 10) {
            StatTile(value: "\(streak.current)", label: T("progress.streak"), systemImage: "flame.fill")
            StatTile(value: "\(streak.best)", label: T("progress.bestStreak"), systemImage: "medal.fill")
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

/// Gewicht eintragen.
struct WeightEntrySheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges

    @State private var kg: Double
    @State private var date = Date()

    init(initial: Double) {
        _kg = State(initialValue: (initial * 2).rounded() / 2)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(kg.oneDecimal)
                        .font(.system(size: 60, weight: .bold, design: theme.fontDesign))
                        .monospacedDigit()
                        .contentTransition(.numericText(value: kg))
                    Text("kg").font(theme.font(.title2, weight: .semibold)).foregroundStyle(.secondary)
                }
                HStack(spacing: 18) {
                    stepper("minus", -0.1)
                    Slider(value: $kg, in: 35...200, step: 0.1).tint(theme.accent)
                    stepper("plus", 0.1)
                }
                DatePicker(T("weight.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                Text(T("weight.hint")).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Spacer()
                Button(T("common.save")) {
                    context.insert(WeightEntry(date: date, kg: (kg * 10).rounded() / 10))
                    try? context.save()
                    Haptics.success()
                    Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
                    dismiss()
                }
                .buttonStyle(.primary)
            }
            .padding(24)
            .navigationTitle(T("weight.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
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
