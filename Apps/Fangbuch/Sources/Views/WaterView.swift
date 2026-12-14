import SwiftUI
import SwiftData
import PhotoCore

/// Start „Heute“ nach Entwurf Start-A1 (entwuerfe/README.md, Platz 1): Knopf „Fang eintragen“ ganz oben wie beim Leitbild,
/// darunter die Am-Wasser-Zeile (Gewässer und Köder für heute), der Schonzeit-Hinweis und die letzten Fänge.
/// Heutige Bilanz, Saisonziele und Tipp folgen darunter.
struct WaterView: View {
    static let waterKey = "fangbuch.water"

    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var water = ""
    @AppStorage(Bait.storageKey) private var baitRaw = Bait.other.rawValue
    @State private var showManual = false
    @State private var editingSession = false
    let onScan: () -> Void
    let onShowLog: () -> Void

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var today: [Catch] { CatchInsights.today(catches) }
    private var bait: Bait { Bait(rawValue: baitRaw) ?? .other }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .padding(.top, -8)
                    catchButtons
                    sessionRow
                    seasonToday
                    if !catches.isEmpty { recent }
                    if !today.isEmpty { todayCard }
                    goals
                    tip
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.today"))
            .sheet(isPresented: $showManual) { ManualEntryView() }
        }
    }

    // MARK: Fang eintragen (ganz oben wie beim Leitbild)

    private var catchButtons: some View {
        VStack(spacing: 10) {
            Button(action: onScan) { Label(T("scan.button"), systemImage: "camera.fill") }
                .buttonStyle(.primary)
            HStack {
                Button { showManual = true } label: { Label(T("manual.button"), systemImage: "square.and.pencil") }
                    .font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                if !core.purchases.hasAccess {
                    InfoPill(T("water.free", core.gate.freeScansLeft), systemImage: "camera", tint: theme.accent)
                }
            }
        }
    }

    // MARK: Am Wasser: Gewässer und Köder für heute

    private var sessionRow: some View {
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "mappin.and.ellipse").font(.title3).foregroundStyle(theme.accent)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(water.isEmpty ? T("water.at.none") : T("water.at", water))
                            .font(theme.font(.body, weight: .semibold))
                        Text(T("water.at.bait", bait == .other ? T("water.at.bait.none") : bait.title))
                            .font(theme.font(.caption))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button(editingSession ? T("water.at.done") : T("water.at.change")) {
                        withAnimation(.easeInOut(duration: 0.2)) { editingSession.toggle() }
                    }
                    .font(theme.font(.subheadline, weight: .semibold))
                }
                if editingSession || water.isEmpty {
                    TextField(T("result.log.water.placeholder"), text: $water)
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .padding(10)
                        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                if editingSession {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("water.session.bait")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        BaitPicker(
                            selection: Binding(get: { bait }, set: { baitRaw = $0.rawValue }),
                            baits: profile.orderedBaits
                        )
                    }
                }
            }
        }
    }

    // MARK: Schonzeit heute (führt zum Kalender)

    private var seasonToday: some View {
        let region = profile.region
        let table = RulesTables.table(for: region)
        return NavigationLink {
            SeasonCalendarView(region: region)
        } label: {
            Card(padding: 14) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "calendar.badge.exclamationmark").font(.title3)
                        .foregroundStyle(table == nil ? Color.secondary : Color.red)
                    VStack(alignment: .leading, spacing: 3) {
                        if let table {
                            Text(T("season.today.title", region.title))
                                .font(theme.font(.body, weight: .semibold)).foregroundStyle(.primary)
                            Text(SeasonToday.sentence(SeasonToday.closed(targets: profile.targets, region: region)))
                                .font(theme.font(.subheadline)).foregroundStyle(.primary)
                            Text(T("season.today.source", table.checked))
                                .font(theme.font(.caption)).foregroundStyle(.secondary)
                        } else {
                            Text(T("calendar.title")).font(theme.font(.body, weight: .semibold)).foregroundStyle(.primary)
                            Text(T("rules.notVerified", region.phrase)).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Heute

    private var todayCard: some View {
        let longest = today.max { $0.lengthCm < $1.lengthCm }
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("water.today"))
            HStack(spacing: 10) {
                StatTile(value: "\(today.count)", label: T("water.today.count"), systemImage: "fish.fill")
                StatTile(value: longest.map { CatchInsights.cm($0.lengthCm) } ?? "–", label: T("water.today.longest"), systemImage: "ruler.fill")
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

    // MARK: Zuletzt

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("water.recent"))
            ForEach(catches.prefix(3)) { item in
                NavigationLink { CatchDetailView(item: item) } label: { CatchRow(item: item, showsDecision: true) }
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

/// Schonzeit-Hinweis auf „Heute“ (reine Logik, getestet).
enum SeasonToday {
    /// Arten, die heute laut geprüfter Tabelle in Schonzeit sind (nicht ganzjährig geschützte). Mit Zielfischen nur diese,
    /// sonst alle Arten der Tabelle. Ohne geprüfte Tabelle leer.
    static func closed(targets: [FishSpecies], region: FishingRegion, now: Date = .now,
                       calendar: Calendar = .current) -> [FishSpecies] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        let pool = targets.isEmpty ? Array(table.rules.keys) : targets
        return pool.filter {
            SeasonCalendarView.status(species: $0, region: region, now: now, calendar: calendar) == .closedSeason
        }
        .sorted { $0.title < $1.title }
    }

    static func sentence(_ species: [FishSpecies]) -> String {
        switch species.count {
        case 0: return T("season.today.none")
        case 1: return T("season.today.one", species[0].title)
        default: return T("season.today.many", ListFormatter.localizedString(byJoining: species.map(\.title)))
        }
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
            Goal(id: "species", target: 5, value: CatchInsights.records(catches).count),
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
    /// Ampel-Wort („Darf mit“, „Zurücksetzen“, „Noch offen“) statt des Behalten-Symbols, wie im Entwurf Start-A1.
    var showsDecision = false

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
                    Text(item.species).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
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
                        if item.measured { Image(systemName: "ruler").font(.caption2) }
                        Text(CatchInsights.cm(item.lengthCm)).font(theme.font(.headline, weight: .bold)).monospacedDigit()
                    }
                    .foregroundStyle(theme.accent)
                    if showsDecision {
                        Text(item.verdict.decision)
                            .font(theme.font(.caption2, weight: .semibold))
                            .padding(.horizontal, 7).padding(.vertical, 3)
                            .foregroundStyle(VerdictBanner.tint(item.verdict, theme: theme))
                            .background(VerdictBanner.tint(item.verdict, theme: theme).opacity(0.12), in: Capsule())
                    } else {
                        Image(systemName: item.released ? "arrow.uturn.backward.circle" : "bag")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel(item.released ? T("result.log.released") : T("result.log.kept"))
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
