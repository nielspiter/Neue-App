import SwiftUI
import SwiftData
import PhotoCore

/// Etappen: Tage im Budget, zusammengezählt (1, 3, 7, 14, 30). Die laufende steht als Dose oben,
/// darunter die übrigen, ein Tipp zur aktuellen Phase und die Abzeichen.
struct JourneyView: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]

    let onScan: () -> Void

    private var greenDays: Int { KetoStats.greenDays(meals, limits: planStore.limits) }
    private var streak: Int { KetoStats.greenStreak(meals, limits: planStore.limits) }
    private var daysSinceStart: Int {
        guard let start = planStore.plan?.startDate else { return 1 }
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: .now)).day ?? 0
        return max(days, 0) + 1
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                PageTitle(T("journey.road")).padding(.bottom, -8)
                current
                stages
                // Mit Schutz-Hinweis oder unbekanntem Gewicht keine allgemeinen Tipps zu Salz, Müdigkeit oder Eiweiß.
                if planStore.allowsLess { phaseTip }
                VStack(alignment: .leading, spacing: 14) {
                    SectionTitle(T("journey.badges"))
                    Text(T("journey.badges.count", badges.unlocked.count, badges.all.count)).font(.body).foregroundStyle(Tone.mute)
                    BadgeGrid(store: badges)
                }
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .bottomGround()
        .background(Tone.ground.ignoresSafeArea())
        .subpage(T("journey.road"))
    }

    // MARK: Laufende Etappe

    private var currentIndex: Int? { Journey.currentIndex(greenDays: greenDays) }
    /// Ziel der laufenden Etappe; sind alle geschafft, bleibt die letzte Dose voll stehen.
    private var goal: Int { currentIndex.map { Journey.milestones[$0] } ?? Journey.milestones[Journey.milestones.count - 1] }

    private var current: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(currentTitle)
            Text(currentDetail).foregroundStyle(Tone.mute).padding(.top, 2)
            StageBox(goal: goal, days: KetoStats.fittingDays(meals, limits: planStore.limits), meals: meals)
                .padding(.top, 20)
            Text(streakText).padding(.top, 26)
            Button(T("scan.food"), action: onScan).buttonStyle(MainButtonStyle()).padding(.top, 16)
        }
        .font(.body)
        .foregroundStyle(Tone.text)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var currentTitle: String {
        guard currentIndex != nil else { return T("journey.all") }
        return goal == 1 ? T("journey.next.one") : T("journey.next", goal)
    }

    private var currentDetail: String {
        guard currentIndex != nil else { return T("journey.count", greenDays) }
        let left = goal - greenDays
        return left == 1 ? T("journey.left.one") : T("journey.left", left)
    }

    private var streakText: String {
        switch streak {
        case 0: return T("journey.streak.off")
        case 1: return T("journey.streak.one")
        default: return T("journey.streak.on", streak)
        }
    }

    // MARK: Übrige Etappen

    private var stages: some View {
        VStack(spacing: 0) {
            ForEach(others, id: \.self) { stage in
                if stage != others.first { Hairline() }
                row(stage)
            }
        }
    }

    /// Alle außer der laufenden, die oben als Dose steht.
    private var others: [Int] { Journey.milestones.filter { currentIndex == nil || $0 != goal } }

    private func row(_ stage: Int) -> some View {
        let isDone = greenDays >= stage
        return ValueRow(T("journey.m\(stage)"), detail: isDone ? T("journey.reached") : T("journey.m\(stage).d")) {
            if isDone {
                Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Tone.ink).accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Tipp zur Phase, nach Tagen seit dem Start.
    private var phaseTip: some View {
        let key: String
        switch daysSinceStart {
        case ...3: key = "tip.start"
        case 4...10: key = "tip.adapt"
        case 11...30: key = "tip.routine"
        default: key = "tip.long"
        }
        return VStack(alignment: .leading, spacing: 6) {
            SectionTitle(T("\(key).title"))
            Text(T("journey.day", daysSinceStart)).font(.body).foregroundStyle(Tone.mute)
            Text(T(key)).font(.body).foregroundStyle(Tone.text).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Die laufende Etappe als Dose: ein Fach je Tag. Jeder Tag im Budget füllt ein Fach mit dem, was an ihm gegessen wurde.
private struct StageBox: View {
    let goal: Int
    /// Tage im Budget, ältester zuerst.
    let days: [Date]
    let meals: [KetoMeal]

    private var rows: Int { goal <= 7 ? 1 : goal <= 14 ? 2 : 3 }
    private var columns: Int { max(goal / rows, 1) }
    private var spacing: CGFloat { goal <= 7 ? 6 : 4 }

    var body: some View {
        LunchBox(tiles: [], budget: Double(goal), style: .light) { _, _ in
            EmptyView()
        } free: { _ in
            grid.padding(10)
        }
        .frame(height: rows == 1 ? 150 : 190)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("journey.badges.count", min(days.count, goal), goal))
    }

    private var grid: some View {
        VStack(spacing: spacing) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<columns, id: \.self) { column in
                        slot(row * columns + column)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func slot(_ index: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: rows == 1 ? 12 : 7, style: .continuous)
        if days.indices.contains(index) {
            filled(days[index]).clipShape(shape)
        } else {
            shape.strokeBorder(Tone.ring, lineWidth: 1.5)
        }
    }

    /// Fotos des Tages untereinander, eine Mahlzeit ohne Foto als schmaler Streifen in der Farbe des Essens; in kleinen Fächern nur die größte, möglichst mit Foto.
    private func filled(_ day: Date) -> some View {
        let all = meals.on(day).tiles
        let tiles = all.filter { $0.image != nil }
        let shown = rows == 1 ? Array(all.prefix(3)) : Array((tiles.isEmpty ? all : tiles).sorted { $0.net > $1.net }.prefix(1))
        return VStack(spacing: 2) {
            ForEach(shown) { tile in
                if let image = tile.image {
                    Color.clear
                        .overlay { Image(uiImage: image).resizable().scaledToFill() }
                        .clipped()
                } else {
                    plain(tile.name, height: tiles.isEmpty ? nil : 24)
                }
            }
        }
    }

    private func plain(_ name: String, height: CGFloat?) -> some View {
        Food.color(for: name)
            .overlay {
                Image(systemName: Food.symbol(for: name)).font(.system(size: 11)).foregroundStyle(Food.ink)
            }
            .frame(height: height)
    }
}
