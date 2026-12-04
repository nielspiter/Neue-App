import SwiftUI
import SwiftData
import PhotoCore

/// Start "Am Wasser": Gewässer und Köder für heute einstellen, Fang fotografieren, heutige Bilanz,
/// Saisonziele als Zeitleiste und die letzten Fänge.
struct WaterView: View {
    static let waterKey = "fangbuch.water"

    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @Query(sort: \BlankDay.date, order: .reverse) private var blanks: [BlankDay]
    @AppStorage(WaterView.waterKey) private var water = ""
    @AppStorage(Bait.storageKey) private var baitRaw = Bait.other.rawValue
    @State private var showManual = false
    let onScan: () -> Void
    let onShowLog: () -> Void

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var today: [Catch] { CatchInsights.today(catches) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    sessionCard
                    if !today.isEmpty { todayCard }
                    goals
                    calendarLink
                    if !catches.isEmpty { recent }
                    tip
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.water"))
            .sheet(isPresented: $showManual) { ManualEntryView() }
        }
    }

    // MARK: Heute am Wasser

    private var sessionCard: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("water.session.title")).font(theme.heading(.title2))
                    Text(T("water.session.sub", profile.region.title)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                HStack(spacing: 10) {
                    Image(systemName: "mappin.and.ellipse").foregroundStyle(theme.accent)
                    TextField(T("result.log.water.placeholder"), text: $water)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                }
                .padding(10)
                .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("water.session.bait")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    BaitPicker(
                        selection: Binding(get: { Bait(rawValue: baitRaw) ?? .other }, set: { baitRaw = $0.rawValue }),
                        baits: profile.orderedBaits
                    )
                }
                // Hauptweg in der Karte; auf diesem Reiter gibt es keinen schwebenden Knopf (RootView).
                Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.fill") }
                    .buttonStyle(.primary)
                Button { showManual = true } label: { Label(T("manual.button"), systemImage: "square.and.pencil") }
                    .buttonStyle(.secondary)
                blankDayRow
                if !core.purchases.hasAccess {
                    InfoPill(T("water.free", core.gate.freeScansLeft), systemImage: "camera", tint: theme.accent)
                }
            }
        }
    }

    // MARK: Angeltag ohne Fang

    private var todayBlank: BlankDay? { blanks.first { Calendar.current.isDateInToday($0.date) } }

    /// Tage ohne Fang zählen für die Erfolgsquote (Rekorde, Gewässer). Nur sichtbar, solange heute nichts gefangen ist.
    @ViewBuilder
    private var blankDayRow: some View {
        if let todayBlank {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(theme.accent)
                Text(T("water.blank.saved", todayBlank.displayWater)).font(theme.font(.footnote))
                Spacer()
                Button(T("water.blank.undo")) {
                    context.delete(todayBlank)
                    try? context.save()
                }
                .font(theme.font(.footnote, weight: .semibold))
            }
        } else if today.isEmpty {
            Button {
                context.insert(BlankDay(water: water))
                try? context.save()
            } label: {
                Label(T("water.blank"), systemImage: "moon.zzz")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
            .foregroundStyle(theme.accent)
            .padding(.top, 2)
        }
    }

    // MARK: Heute

    private var todayCard: some View {
        // Längster heute nur aus gemessenen Fängen; sonst die längste Schätzung mit „ca.“ (Messlatte Nr. 37).
        let measured = today.filter(\.lengthMeasured).max { $0.lengthCm < $1.lengthCm }
        let estimated = today.filter { $0.lengthCm > 0 }.max { $0.lengthCm < $1.lengthCm }
        let longestText = measured.map { CatchInsights.cm($0.lengthCm) } ?? estimated.map { $0.displayLength } ?? "–"
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("water.today"))
            HStack(spacing: 10) {
                StatTile(value: "\(today.count)", label: T("water.today.count"), systemImage: "fish.fill")
                StatTile(value: longestText, label: T("water.today.longest"), systemImage: "ruler.fill")
                StatTile(value: "\(today.filter(\.released).count)", label: T("water.today.released"), systemImage: "arrow.uturn.backward")
            }
        }
    }

    // MARK: Saisonziele

    private var goals: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("water.goals"))
            Card {
                RoadmapView(steps: SeasonGoals.steps(catches: catches, onScan: onScan))
            }
        }
    }

    // MARK: Schonzeiten-Kalender

    private var calendarLink: some View {
        NavigationLink {
            SeasonCalendarView(region: profile.region)
        } label: {
            Card {
                HStack(spacing: 12) {
                    Image(systemName: "calendar").font(.title3).foregroundStyle(theme.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("calendar.title")).font(theme.font(.body, weight: .semibold)).foregroundStyle(.primary)
                        Text(T("calendar.sub", profile.region.title)).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Zuletzt

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("water.recent"))
            ForEach(catches.prefix(3)) { item in
                NavigationLink { CatchDetailView(item: item) } label: { CatchRow(item: item) }
                    .buttonStyle(.plain)
            }
            Button(T("water.recent.all"), action: onShowLog)
                .font(theme.font(.subheadline, weight: .semibold))
        }
    }

    private var tip: some View {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 1
        return Label(T("tip.\(day % 7)"), systemImage: "lightbulb.fill")
            .font(theme.font(.footnote))
            .foregroundStyle(.secondary)
            .padding(.top, 4)
    }
}

/// Saisonziele für die Zeitleiste (reine Logik, getestet über `progress`).
enum SeasonGoals {
    struct Goal: Equatable {
        let id: String
        let target: Int
        let value: Int
        var done: Bool { value >= target }
    }

    static func goals(_ catches: [Catch]) -> [Goal] {
        [
            Goal(id: "first", target: 1, value: catches.count),
            Goal(id: "measured", target: 1, value: catches.filter(\.measured).count),
            Goal(id: "species", target: 5, value: CatchInsights.records(catches).filter { $0.key != CatchInsights.unconfirmedKey }.count),
            Goal(id: "waters", target: 3, value: CatchInsights.waters(catches).count),
            Goal(id: "catches", target: 25, value: catches.count)
        ]
    }

    @MainActor
    static func steps(catches: [Catch], onScan: @escaping () -> Void) -> [RoadmapStep] {
        let all = goals(catches)
        let currentIndex = all.firstIndex { !$0.done }
        return all.enumerated().map { index, goal in
            let state: RoadmapStep.Status = goal.done ? .done : (index == currentIndex ? .current : .upcoming)
            return RoadmapStep(
                id: goal.id,
                title: T("goal.\(goal.id)"),
                detail: goal.done ? T("goal.done") : T("goal.progress", min(goal.value, goal.target), goal.target),
                state: state,
                actionTitle: state == .current ? T("scan.button") : nil,
                action: state == .current ? onScan : nil
            )
        }
    }
}

/// Zeile für einen Fang.
struct CatchRow: View {
    @Environment(\.theme) private var theme
    let item: Catch

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                Group {
                    if let data = item.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        ZStack { theme.accent.opacity(0.12); Image(systemName: "fish").foregroundStyle(theme.accent) }
                    }
                }
                .frame(width: 54, height: 54)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.displaySpecies).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    HStack(spacing: 6) {
                        Image(systemName: item.bait.symbol)
                        Text(item.bait.title)
                        Text("·")
                        Text(item.displayWater).lineLimit(1)
                    }
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                    Text(item.date.formatted(date: .abbreviated, time: .shortened)).font(.caption2).foregroundStyle(.tertiary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 3) {
                        if item.lengthMeasured { Image(systemName: "ruler").font(.caption2) }
                        Text(item.displayLength).font(theme.font(.headline, weight: .bold)).monospacedDigit()
                    }
                    .foregroundStyle(theme.accent)
                    Image(systemName: item.released ? "arrow.uturn.backward.circle" : "bag")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel(item.released ? T("result.log.released") : T("result.log.kept"))
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
