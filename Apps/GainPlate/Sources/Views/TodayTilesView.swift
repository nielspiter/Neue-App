import SwiftUI
import SwiftData
import PhotoCore

// Paket P5, Nr. 25 und 26: Kacheln auf „Heute“ (Rechnung in `TodayTiles.swift`). Tippen wechselt die Anzeige
// (gegessen, offen, Prozent), seitlich wischen blendet eine Kachel aus (mit „Rückgängig“), langes Drücken zeigt
// dieselben Wahlen als Menü. „Alle anzeigen“ klappt die Kacheln hinter den ersten vier auf.

/// Nur Bildschirmfotos (`-p5Tiles YES`): Kacheln an, mit allen Arten.
enum P5Shots {
    static var tiles: Bool { UserDefaults.standard.bool(forKey: "p5Tiles") }
    static var tilesEditor: Bool { UserDefaults.standard.bool(forKey: "p5TilesEditor") }
}

struct TodayTilesSection: View {
    let meals: [Meal]
    let todayMeals: [Meal]
    let weights: [WeightEntry]
    let plan: GainPlan?
    let gate: GateState

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Query(sort: \BodyFatEntry.date, order: .reverse) private var bodyFat: [BodyFatEntry]
    @AppStorage(TodayTileConfig.storageKey) private var raw = ""
    @AppStorage(EverydaySettings.waterOnKey) private var waterOn = EverydaySettings.waterOn
    @AppStorage(EverydaySettings.waterGoalOnKey) private var waterGoalOn = EverydaySettings.waterGoalOn
    @AppStorage(EverydaySettings.waterGoalKey) private var waterGoal = EverydaySettings.waterGoal
    @AppStorage(EverydaySettings.stepGoalOnKey) private var stepGoalOn = EverydaySettings.stepGoalOn
    @AppStorage(EverydaySettings.stepGoalKey) private var stepGoal = EverydaySettings.stepGoal
    @AppStorage(NutrientTargets.storageKey) private var targetsRaw = ""

    /// Zuletzt weggewischte Kachel mit ihrem Platz, für „Rückgängig“.
    struct Removed: Equatable {
        let tile: TodayTile
        let index: Int
    }

    @State private var removed: Removed?
    @State private var showEditor = false
    @State private var dragOffsets: [String: CGFloat] = [:]

    private var config: TodayTileConfig {
        if P5Shots.tiles && raw.isEmpty {
            var demo = TodayTileConfig.standard
            demo.add(TodayTile(.water))
            demo.add(TodayTile(.insight))
            demo.add(TodayTile(.nutrient, nutrientKey: "fiber", mode: .percent))
            return demo
        }
        return TodayTileConfig.decode(raw)
    }

    private var columns: [GridItem] {
        // Paket P7 (Nr. 37): auf dem iPad (reguläre Breite) vier Kacheln nebeneinander, auf dem iPhone wie bisher zwei.
        let count: Int = GPReadable.columns(phone: 2, sizeClass: sizeClass, largeType: typeSize >= .xxLarge)
        return Array(repeating: GridItem(.flexible(), spacing: GPSpace.row), count: count)
    }

    var body: some View {
        let current: TodayTileConfig = config
        let input: TodayTileInput = makeInput(current)
        let shown: [TodayTile] = current.shown(gate)
        let hidden: Int = current.hiddenCount(gate)
        VStack(alignment: .leading, spacing: GPSpace.tight) {
            GPSectionTitle(T("p5.tiles.title"))
            if shown.isEmpty {
                Button {
                    showEditor = true
                } label: {
                    GPLinkRow(systemImage: "square.grid.2x2", title: T("p5.tiles.empty"), detail: T("p5.tiles.empty.d"))
                        .gpCard(vertical: GPSpace.row)
                }
                .buttonStyle(.plain)
            } else {
                LazyVGrid(columns: columns, alignment: .leading, spacing: GPSpace.row) {
                    ForEach(shown) { tile in
                        tileView(tile, content: TodayTileRules.content(tile, input: input, state: gate))
                    }
                }
            }
            if let removed {
                undoRow(removed)
            }
            HStack(spacing: GPSpace.row) {
                if hidden > 0 || current.showAll {
                    Button {
                        update { $0.showAll.toggle() }
                        Haptics.tap()
                    } label: {
                        Text(current.showAll ? T("p5.tiles.less") : T("p5.tiles.all", hidden))
                    }
                }
                Spacer(minLength: 0)
                Button {
                    showEditor = true
                } label: {
                    Label(T("p5.tiles.edit"), systemImage: "slider.horizontal.3")
                }
            }
            .font(GPText.caption.font)
            .frame(minHeight: 32)
        }
        .sheet(isPresented: $showEditor) {
            TodayTilesEditor()
                .presentationDetents([.large])
        }
        .onAppear {
            if P5Shots.tilesEditor {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showEditor = true }
            }
        }
    }

    // MARK: Kachel

    private func tileView(_ tile: TodayTile, content: TodayTileContent) -> some View {
        let numbers: Bool = ProtectionGate.showsNumbers(tile.kind.gatedOutput, gate)
        let modes: [TodayTileMode] = numbers ? TodayTileRules.modes(for: tile.kind, hasTarget: true) : []
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: tile.kind.symbol)
                    .font(.caption)
                    .foregroundStyle(Color.surfaceSecondary)
                    .accessibilityHidden(true)
                Text(content.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.surfaceSecondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            if !content.value.isEmpty {
                Text(content.value)
                    .font(GPText.section.font)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            Text(content.detail)
                .font(.caption)
                .foregroundStyle(Color.surfaceSecondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            if let fill = content.fill {
                ProgressView(value: fill)
                    .tint(Color.secondary)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 86, alignment: .topLeading)
        .gpCard(vertical: GPSpace.row)
        .contentShape(Rectangle())
        .offset(x: dragOffsets[tile.id] ?? 0)
        .opacity(1 - min(abs(dragOffsets[tile.id] ?? 0) / 240, 0.6))
        .onTapGesture {
            guard modes.count > 1 else { return }
            update { $0.setMode(TodayTileRules.next(after: tile.mode, in: modes), for: tile.id) }
            Haptics.tick()
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 24)
                .onChanged { value in
                    let dx: CGFloat = value.translation.width
                    if abs(dx) > abs(value.translation.height) { dragOffsets[tile.id] = dx }
                }
                .onEnded { value in
                    let dx: CGFloat = value.translation.width
                    let swiped: Bool = abs(dx) > 90 && abs(dx) > abs(value.translation.height) * 1.5
                    withAnimation(.easeOut(duration: 0.2)) { dragOffsets[tile.id] = nil }
                    if swiped { remove(tile) }
                }
        )
        .contextMenu {
            if modes.count > 1 {
                Picker(T("p5.tile.mode"), selection: modeBinding(tile)) {
                    ForEach(modes) { mode in Text(mode.title).tag(mode) }
                }
            }
            Button(role: .destructive) {
                remove(tile)
            } label: {
                Label(T("p5.tile.hide"), systemImage: "eye.slash")
            }
            Button {
                showEditor = true
            } label: {
                Label(T("p5.tiles.edit"), systemImage: "slider.horizontal.3")
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint(modes.count > 1 ? T("p5.tile.a11y.hint") : "")
        .accessibilityAction(named: Text(T("p5.tile.hide"))) { remove(tile) }
    }

    private func undoRow(_ item: Removed) -> some View {
        HStack(spacing: GPSpace.row) {
            Text(T("p5.tile.removed", TodayTileRules.title(item.tile)))
                .font(.caption)
                .foregroundStyle(Color.surfaceSecondary)
                .lineLimit(2)
            Spacer(minLength: 0)
            Button(T("p5.tile.undo")) {
                update { $0.restore(item.tile, at: item.index) }
                withAnimation { removed = nil }
                Haptics.tap()
            }
            .font(GPText.caption.font)
        }
        .padding(.horizontal, 4)
    }

    private func modeBinding(_ tile: TodayTile) -> Binding<TodayTileMode> {
        Binding(get: { tile.mode }, set: { mode in update { $0.setMode(mode, for: tile.id) } })
    }

    private func remove(_ tile: TodayTile) {
        let current: TodayTileConfig = config
        guard let index = current.tiles.firstIndex(where: { $0.id == tile.id }) else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            update { $0.remove(id: tile.id) }
            removed = Removed(tile: tile, index: index)
        }
        Haptics.tap()
    }

    private func update(_ change: (inout TodayTileConfig) -> Void) {
        var next: TodayTileConfig = config
        change(&next)
        raw = next.encoded
    }

    // MARK: Werte für heute

    private func makeInput(_ current: TodayTileConfig) -> TodayTileInput {
        let calendar = Calendar.current
        let today: Date = calendar.startOfDay(for: .now)
        var input = TodayTileInput()
        input.totals = todayMeals.totals
        let span = todayMeals.kcalSpan
        input.kcalLow = span.low
        input.kcalHigh = span.high
        input.hasEntries = !todayMeals.isEmpty
        input.estimate = todayMeals.hasEstimates
        input.proteinEstimate = todayMeals.hasProteinEstimates
        input.targets = DayTargets.make(plan: plan, on: today)
        input.hasPlan = plan != nil

        let list: [(date: Date, kg: Double)] = weights.map { (date: $0.date, kg: $0.kg) }
        let latest = list.filter { $0.kg > 0 }.max { $0.date < $1.date }
        input.latestKg = latest?.kg
        let trend: [(date: Date, kg: Double)] = WeightTrend.smooth(list)
        if let last = trend.last,
           let weekAgo = calendar.date(byAdding: .day, value: -7, to: last.date),
           let before = trend.last(where: { $0.date <= weekAgo }) {
            input.trendChangeKg = last.kg - before.kg
        }
        input.latestBodyFat = bodyFat.first(where: { $0.percent > 0 })?.percent

        input.steps = EverydayLog.standard.manualSteps(on: .now)
        input.stepGoal = EverydayRules.showsStepGoal(stored: stepGoalOn, gate) ? stepGoal : nil
        input.waterOn = waterOn
        input.glasses = EverydayLog.standard.glasses(on: .now)
        input.waterGoal = EverydayRules.showsWaterGoal(stored: waterGoalOn, gate) ? waterGoal : nil

        let keys: [String] = current.tiles.compactMap(\.nutrientKey)
        if !keys.isEmpty {
            let entries: [NutrientEntry] = todayMeals.map { NutrientEntry($0) }
            let overrides: [String: NutrientTarget] = NutrientTargets.overrides(targetsRaw)
            for key in keys {
                input.nutrients[key] = NutrientMath.total(key, entries: entries)
                input.nutrientTargets[key] = NutrientTargets.effective(key, overrides: overrides, plan: plan)
            }
        }

        if current.tiles.contains(where: { $0.kind == .insight }),
           let start = calendar.date(byAdding: .day, value: -7, to: today) {
            // Paket P9 (G-A11): markierte, unvollständige Tage zählen im Wochenschnitt nicht.
            let intake: [IntakeDay] = IntakeDay.make(meals: meals.filter { $0.date >= start },
                                                     incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
            let avg: InsightAverage = InsightMath.average(intake, nutrient: .kcal, from: start, now: .now)
            input.weekAverageKcal = avg.value
            input.weekLoggedDays = avg.loggedDays
            input.weekHasEstimates = avg.hasEstimates
        }
        return input
    }
}

// MARK: - Kacheln bearbeiten

/// Kacheln an/aus, Reihenfolge, Anzeige je Kachel, hinzufügen und entfernen. Stammplatz: „Übersicht anpassen“.
struct TodayTilesEditor: View {
    /// Im Blatt mit „Fertig“; als Seite in einer Navigation ohne eigene Navigation.
    var asSheet = true

    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @AppStorage(TodayTileConfig.storageKey) private var raw = ""
    @AppStorage(TodayTileConfig.enabledKey) private var enabled = false
    @AppStorage(NutrientPins.storageKey) private var pinsRaw = ""

    private var config: TodayTileConfig { TodayTileConfig.decode(raw) }

    var body: some View {
        if asSheet {
            NavigationStack {
                content
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("layout.done")) { dismiss() }
                        }
                    }
            }
        } else {
            content
        }
    }

    private var content: some View {
        let current: TodayTileConfig = config
        let addable: [TodayTile] = current.addable(pinned: NutrientPins.decode(pinsRaw))
        return List {
            Section {
                Toggle(T("p5.tiles.enabled"), isOn: $enabled)
            } footer: {
                Text(T("p5.tiles.purpose"))
            }
            if enabled {
                Section {
                    ForEach(current.tiles) { tile in
                        row(tile)
                    }
                    .onMove { from, to in update { $0.move(fromOffsets: from, toOffset: to) } }
                    .onDelete { offsets in
                        update { c in
                            for index in offsets.sorted(by: >) where c.tiles.indices.contains(index) {
                                c.tiles.remove(at: index)
                            }
                        }
                    }
                } header: {
                    Text(T("p5.tiles.shown"))
                } footer: {
                    Text(T("p5.tiles.shown.footer") + (Protection(plan: planStore.plan).isActive ? " " + T("p5.tiles.protect") : ""))
                }
                if !addable.isEmpty {
                    Section {
                        ForEach(addable) { tile in
                            Button {
                                update { $0.add(tile) }
                                Haptics.tap()
                            } label: {
                                Label(TodayTileRules.title(tile), systemImage: "plus.circle")
                            }
                        }
                    } header: {
                        Text(T("p5.tiles.add"))
                    } footer: {
                        Text(T("p5.tiles.add.footer"))
                    }
                }
                Section {
                    Toggle(T("p5.tiles.showAllToggle"), isOn: showAllBinding)
                    Button(T("layout.reset")) {
                        raw = ""
                        Haptics.tap()
                    }
                    .disabled(current == .standard)
                }
            }
        }
        .navigationTitle(T("p5.tiles.editTitle"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton() }
        }
    }

    private func row(_ tile: TodayTile) -> some View {
        let modes: [TodayTileMode] = TodayTileRules.modes(for: tile.kind, hasTarget: true)
        return HStack {
            Label(TodayTileRules.title(tile), systemImage: tile.kind.symbol)
            Spacer(minLength: 8)
            if modes.count > 1 {
                Picker(T("p5.tile.mode"), selection: modeBinding(tile)) {
                    ForEach(modes) { mode in Text(mode.title).tag(mode) }
                }
                .labelsHidden()
                .pickerStyle(.menu)
            }
        }
    }

    private var showAllBinding: Binding<Bool> {
        Binding(get: { config.showAll }, set: { on in update { $0.showAll = on } })
    }

    private func modeBinding(_ tile: TodayTile) -> Binding<TodayTileMode> {
        Binding(get: { tile.mode }, set: { mode in update { $0.setMode(mode, for: tile.id) } })
    }

    private func update(_ change: (inout TodayTileConfig) -> Void) {
        var next: TodayTileConfig = config
        change(&next)
        raw = next.encoded
    }
}
