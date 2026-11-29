import SwiftUI
import SwiftData
import PhotoCore

/// Start: Wochen-Ampel der sechs Nährstoffe, größte Lücke als nächster Schritt, Ergänzungen, heutige Teller.
struct WeekView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @Query(sort: \SupplementLog.date, order: .reverse) private var logs: [SupplementLog]
    @Query private var shopping: [ShoppingItem]

    let onScan: () -> Void
    let onOpenShopping: () -> Void

    @State private var selected: Nutrient?
    @State private var showQuick = false

    private var targets: NutrientTargets { targetsStore.current }
    private var week: WeekStatus { WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targets) }
    private var todayPlates: [Plate] { plates.on(.now) }
    private var streak: Int { Streaks.compute(dates: plates.map(\.date)).current }
    /// Verschiedene Pflanzen auf den Tellern dieser Woche (Vorbild: „30 Pflanzen pro Woche“).
    private var plantsThisWeek: Int {
        PlantVariety.count(names: plates.filter { $0.date >= week.weekStart }.map(\.plantNames))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    lightsCard
                    nextStepCard
                    if !targets.supplements.isEmpty { supplementsCard }
                    todaySection
                    MedicalDisclaimer(text: T("disclaimer")).padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
            .screenBackground()
            .navigationTitle(T("tab.week"))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selected) { nutrient in
                NutrientDetailSheet(nutrient: nutrient, coverage: week.coverage(for: nutrient), onScan: onScan)
            }
            .sheet(isPresented: $showQuick) {
                QuickEntryView(prefill: UserDefaults.standard.bool(forKey: "shotQuick") ? T("quick.sentence.example") : "")
            }
            .onAppear {
                if UserDefaults.standard.bool(forKey: "shotQuick") { showQuick = true }
                if let shot = UserDefaults.standard.string(forKey: "shotDetail") { selected = Nutrient(rawValue: shot) }
            }
            .task(id: todayPlates.count) {
                await MealReminder.refresh(todayDates: todayPlates.map(\.date))
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text(weekTitle)
                .font(theme.font(.subheadline, weight: .medium))
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                if streak > 0 {
                    InfoPill(T("week.streak", streak), systemImage: "flame.fill", tint: theme.accentSecondary)
                }
                if plantsThisWeek > 0 {
                    InfoPill(T("week.plants", plantsThisWeek, PlantVariety.weeklyGoal), systemImage: "leaf.fill", tint: theme.accent)
                }
                if !core.purchases.hasAccess {
                    InfoPill(T("week.free", core.gate.freeScansLeft), systemImage: "camera", tint: .secondary)
                }
            }
        }
        .padding(.top, 6)
    }

    private var weekTitle: String {
        let start = week.weekStart
        let end = Calendar.current.date(byAdding: .day, value: 6, to: start) ?? start
        return T("week.range", start.formatted(.dateTime.day().month(.abbreviated)), end.formatted(.dateTime.day().month(.abbreviated)))
    }

    private var lightsCard: some View {
        Card(padding: 20) {
            VStack(spacing: 18) {
                VStack(spacing: 4) {
                    if week.loggedDays == 0 {
                        Text(T("week.empty.title")).font(theme.font(.title2, weight: .bold)).multilineTextAlignment(.center)
                        Text(T("week.empty.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    } else {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(week.greenCount)")
                                .font(.system(size: 56, weight: .heavy, design: theme.fontDesign))
                                .foregroundStyle(theme.gradient)
                                .contentTransition(.numericText())
                            Text(T("week.ofSix")).font(theme.font(.title3, weight: .semibold)).foregroundStyle(.secondary)
                        }
                        Text(T("week.green")).font(theme.font(.headline, weight: .semibold))
                        Text(T("week.basis", week.loggedDays)).font(.caption).foregroundStyle(.secondary)
                        if week.uncertainCount > 0 {
                            Label(T("week.uncertain", week.uncertainCount, week.plateCount), systemImage: "questionmark.circle")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 16) {
                    ForEach(week.coverage, id: \.nutrient) { coverage in
                        Button {
                            Haptics.tap()
                            selected = coverage.nutrient
                        } label: {
                            NutrientLight(coverage: coverage, target: targets.daily[coverage.nutrient])
                        }
                        .buttonStyle(.plain)
                    }
                }
                Text(T("week.tapHint")).font(.caption2).foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity)
        }
    }

    /// Der Nutzer soll immer wissen, was als Nächstes kommt: die größte Lücke und wie man sie schließt.
    @ViewBuilder
    private var nextStepCard: some View {
        if week.loggedDays == 0 || todayPlates.isEmpty {
            // Fotografieren geht über den runden Knopf der Menüleiste; hier steht der andere Weg, damit nichts doppelt ist.
            stepCard(
                icon: "camera.fill", label: T("next.label"),
                title: todayPlates.isEmpty && week.loggedDays > 0 ? T("next.today") : T("next.first"),
                detail: T("next.first.d"),
                button: (T("quick.open"), { showQuick = true })
            )
        } else if let gap = week.gaps.first {
            let food = GapFoods.foods(for: gap.nutrient).first { !targets.ownedFoods.contains($0.id) }
            let onList = shopping.contains { !$0.done && $0.nutrient == gap.nutrient }
            stepCard(
                icon: gap.nutrient.systemImage, label: T("next.gap.label"),
                title: T("next.gap", gap.nutrient.title),
                detail: food.map { T("next.gap.food", $0.title, $0.detail) } ?? gap.nutrient.why,
                button: onList ? (T("next.openList"), onOpenShopping) : (T("next.addGaps"), addGapsToList)
            )
        } else {
            stepCard(
                icon: "checkmark.seal.fill", label: T("next.label"),
                title: T("next.allGreen"), detail: T("next.allGreen.d"),
                button: (T("next.openList"), onOpenShopping)
            )
        }
    }

    private func stepCard(icon: String, label: String, title: String, detail: String, button: (String, () -> Void)) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 46, height: 46)
                        .background(theme.gradient, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                        Text(title).font(theme.font(.headline, weight: .bold))
                    }
                }
                Text(detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                Button(button.0, action: button.1).buttonStyle(.primary)
            }
        }
    }

    private var supplementsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(T("supp.today"))
                ForEach(targets.supplements) { supplement in
                    let done = takenToday(supplement)
                    Button {
                        toggle(supplement)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                .font(.title2)
                                .foregroundStyle(done ? theme.accent : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(supplement.title).font(theme.font(.subheadline, weight: .semibold))
                                if supplement == .b12 && targets.b12Weekly {
                                    Text(weeklyB12Taken ? T("supp.weekly.done") : T("supp.weekly.open"))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Image(systemName: supplement.systemImage).foregroundStyle(supplement.covers.tint)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(done ? .isSelected : [])
                }
            }
        }
    }

    private var weeklyB12Taken: Bool {
        logs.contains { $0.supplement == .b12 && Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .weekOfYear) }
    }

    private func takenToday(_ supplement: Supplement) -> Bool {
        logs.contains { $0.supplement == supplement && Calendar.current.isDateInToday($0.date) }
    }

    private func toggle(_ supplement: Supplement) {
        if let existing = logs.first(where: { $0.supplement == supplement && Calendar.current.isDateInToday($0.date) }) {
            context.delete(existing)
        } else {
            context.insert(SupplementLog(supplement: supplement))
            Haptics.success()
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, targets: targets)
    }

    private func addGapsToList() {
        let existing = Set(shopping.filter { !$0.done }.map(\.foodID))
        let foods = GapFoods.suggestions(for: week, perGap: 2, skipping: existing.union(targets.ownedFoods))
        for food in foods {
            context.insert(ShoppingItem(title: food.title, detail: food.detail, nutrient: food.nutrient, source: "gap", foodID: food.id))
        }
        try? context.save()
        Haptics.success()
        onOpenShopping()
    }

    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("week.today"), trailing: todayPlates.isEmpty ? nil : T("week.platesCount", todayPlates.count))
            Button {
                showQuick = true
            } label: {
                Label(T("quick.open"), systemImage: "text.badge.plus")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.secondary)
            if todayPlates.isEmpty {
                Card {
                    EmptyStateView(systemImage: "camera.viewfinder", title: T("week.noPlates.title"), message: T("week.noPlates.body"))
                }
            } else {
                ForEach(todayPlates) { plate in
                    NavigationLink {
                        PlateDetailView(plate: plate)
                    } label: {
                        PlateRow(plate: plate)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            context.delete(plate)
                            try? context.save()
                        } label: {
                            Label(T("common.delete"), systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}

/// Erklärung eines Nährstoffs: Wochenschnitt, Ziel, warum wichtig, gute Quellen.
struct NutrientDetailSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(TargetsStore.self) private var targetsStore
    let nutrient: Nutrient
    let coverage: Coverage?
    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        NutrientLight(coverage: coverage ?? Coverage(nutrient: nutrient, ratio: 0, light: .empty, averagePerDay: 0))
                            .frame(width: 96)
                        VStack(alignment: .leading, spacing: 4) {
                            Text((coverage?.light ?? .empty).label).font(theme.font(.headline, weight: .bold))
                            Text(nutrient.photoEstimable
                                 ? T("detail.avg", nutrient.estimate(coverage?.averagePerDay ?? 0), nutrient.format(targetsStore.current.daily[nutrient]))
                                 : T("detail.avg.words"))
                                .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                    }
                    Card {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(T("detail.why")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                            Text(nutrient.why).font(theme.font(.subheadline))
                        }
                    }
                    SectionHeader(T("detail.sources"))
                    ForEach(GapFoods.foods(for: nutrient)) { food in
                        KeyValueRow(food.title, value: food.detail, systemImage: "leaf")
                    }
                    if nutrient == .b12 || nutrient == .iodine || nutrient == .iron {
                        Text(T("detail.blood")).font(.footnote).foregroundStyle(.secondary)
                    }
                    Button {
                        dismiss()
                        onScan()
                    } label: {
                        Label(T("next.scan"), systemImage: "camera.fill")
                    }
                    .buttonStyle(.primary)
                }
                .padding(20)
            }
            .navigationTitle(nutrient.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
