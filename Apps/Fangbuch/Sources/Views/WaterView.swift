import SwiftUI
import SwiftData
import PhotoCore

/// Start „Heute“ nach Entwurf v3 Heute, Platz 1 (Grundstil „Chartreuse und Tusche“): Wochentag und großes Datum, darunter
/// Gewässer und Köder für heute, die Messbrett-Leiste, das Schonzeit-Band der eigenen Zielfische und die heutige Seite des
/// Fangbuchs als linierte Tabelle (Zeit · Art · cm · Köder · ✓/↩). Unten breit der Chartreuse-Knopf „Fang eintragen“,
/// „ohne Foto eintragen“ als Textlink. Saisonziele und Tipp folgen unter der Tabelle.
struct WaterView: View {
    static let waterKey = "fangbuch.water"

    @Environment(CoreServices.self) private var core
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var water = ""
    @AppStorage(Bait.storageKey) private var baitRaw = Bait.other.rawValue
    @State private var showManual = false
    @State private var editingSession = false
    @State private var opened: Catch?
    let onScan: () -> Void
    let onShowLog: () -> Void

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var today: [Catch] { CatchInsights.today(catches) }
    private var bait: Bait { Bait(rawValue: baitRaw) ?? .other }
    private var baitText: String { T("today.bait", bait == .other ? T("water.at.bait.none") : bait.title) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    sessionRow
                    DayLine(today: today, best: CatchInsights.bestWindows(CatchInsights.hourCounts(catches), limit: 1).first)
                    FangRuler()
                    seasonToday
                    todayTable
                    if !catches.isEmpty {
                        FangLink(title: T("water.recent.all"), action: onShowLog)
                    }
                    goals
                    tip
                }
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .fangBackground()
            .safeAreaInset(edge: .bottom, spacing: 0) { catchButtons }
            .navigationTitle(T("tab.today"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $opened) { item in CatchDetailView(item: item) }
            .sheet(isPresented: $showManual) { ManualEntryView() }
        }
    }

    // MARK: Kopf: Wochentag und Datum

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).locale(FangLanguage.locale)))
                .font(FangStyle.label(13))
            Text(Date.now.formatted(.dateTime.day().month(.wide).locale(FangLanguage.locale)))
                .font(FangStyle.display(60, relativeTo: .largeTitle))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
        }
        .foregroundStyle(FangStyle.ink)
        .accessibilityElement(children: .combine)
    }

    // MARK: Am Wasser: Gewässer und Köder für heute

    private var sessionRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                (Text(water.isEmpty ? T("water.at.none") : water).font(FangStyle.text(.body, bold: true)) + Text(" · " + baitText).font(FangStyle.text(.body)))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                FangLink(title: editingSession ? T("water.at.done") : T("water.at.change")) {
                    withAnimation(.easeInOut(duration: 0.2)) { editingSession.toggle() }
                }
            }
            if editingSession || water.isEmpty {
                TextField(T("result.log.water.placeholder"), text: $water)
                    .font(FangStyle.text(.body))
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .padding(.vertical, 10)
                    .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            }
            if editingSession {
                VStack(alignment: .leading, spacing: 6) {
                    FangLabel(T("water.session.bait"))
                    BaitPicker(
                        selection: Binding(get: { bait }, set: { baitRaw = $0.rawValue }),
                        baits: profile.orderedBaits
                    )
                }
            }
        }
    }

    // MARK: Schonzeit heute als Band (führt zum Kalender)

    private var seasonToday: some View {
        let region = profile.region
        let table = RulesTables.table(for: region)
        let closed = SeasonToday.closed(targets: profile.targets, region: region)
        let shown = closed.isEmpty ? profile.targets : closed
        let segments = SeasonToday.segments(for: shown, region: region)
        return NavigationLink {
            SeasonCalendarView(region: region)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    if table != nil, !closed.isEmpty {
                        HatchBox()
                            .frame(width: 22, height: 14)
                    }
                    Text(table == nil ? T("calendar.title") : SeasonToday.sentence(closed))
                        .font(FangStyle.text(.body, bold: true))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                }
                if let table {
                    MonthInitialsRow()
                    SeasonBand(segments: segments, today: SeasonBandMath.middle(MonthDay(date: .now)), height: 22)
                        .accessibilityHidden(true)
                    Text(T("season.today.source", table.checked))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                } else {
                    Text(T("rules.notVerified", region.phrase))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                }
            }
            .foregroundStyle(FangStyle.ink)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Heutige Seite des Fangbuchs

    private var todayTable: some View {
        let rows = today.sorted { $0.date < $1.date }
        let empty = max(TodayPage.minimumRows - rows.count, 0)
        return VStack(alignment: .leading, spacing: 0) {
            FangLabel(T("today.page"), trailing: T("today.sheet", TodayPage.sheetNumber(catches)))
                .padding(.bottom, 6)
            CatchTableHeader()
            ForEach(rows) { item in
                Button { opened = item } label: { CatchTableRow(item: item) }
                    .buttonStyle(.plain)
            }
            ForEach(0..<empty, id: \.self) { index in
                CatchTableRow(item: nil, placeholder: rows.isEmpty && index == 0 ? T("today.empty") : nil)
                    .accessibilityHidden(!(rows.isEmpty && index == 0))
            }
            if !rows.isEmpty {
                Text(TodayPage.summary(rows))
                    .font(FangStyle.text(.subheadline))
                    .foregroundStyle(FangStyle.ink)
                    .padding(.top, 10)
            }
        }
    }

    /// „Heute noch 5 Bestimmungen“: nur mit Abo oder Testwoche und nur kurz vor der Grenze (`FairCap.showsHint`).
    private var capHint: String? {
        if FairCap.shotHint { return FairCap.hintText(left: 5) }
        let inTrial: Bool = FangbuchTrial.isInTrial
        let usage: AnalysisUsage = AnalysisQuota.standard.usage()
        guard FairCap.showsHint(hasAccess: core.purchases.hasAccess, inTrial: inTrial, usage: usage) else { return nil }
        return FairCap.hintText(left: FairCap.left(inTrial: inTrial, usage: usage))
    }

    // MARK: Fang eintragen (unten, breit)

    private var catchButtons: some View {
        VStack(spacing: 2) {
            Button(action: onScan) {
                Label(T("today.catch"), systemImage: "camera")
            }
            .buttonStyle(FangPrimaryButtonStyle())
            .accessibilityHint(T("scan.button"))
            HStack(spacing: 12) {
                FangLink(title: T("manual.button"), systemImage: "pencil") { showManual = true }
                if !core.purchases.hasAccess {
                    Spacer(minLength: 0)
                    Text(T("water.free", core.gate.freeScansLeft))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                        .lineLimit(2)
                        .multilineTextAlignment(.trailing)
                } else if let capHint {
                    // Faire Obergrenze (`FairCap`): erst kurz vor der Grenze ein kleiner, ruhiger Satz.
                    Spacer(minLength: 0)
                    Text(capHint)
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                        .lineLimit(2)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 10)
        // Der runde Fang-Knopf der Menüleiste ragt über die Leiste hinaus; ohne diesen Abstand verdeckt er den Knopf (Fotos 15.12.).
        .padding(.bottom, FangStyle.dockOverhang)
        .background {
            FangStyle.paper
                .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
        }
    }

    // MARK: Saisonziele

    private var goals: some View {
        VStack(alignment: .leading, spacing: 10) {
            FangLabel(T("water.goals"), ruled: true)
            RoadmapView(steps: SeasonGoals.steps(catches: catches, onScan: onScan))
        }
        .padding(.top, 8)
    }

    private var tip: some View {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 1
        return Text(T("tip.\(day % 7)"))
            .font(FangStyle.text(.footnote))
            .foregroundStyle(FangStyle.sub)
            .padding(.top, 4)
    }
}

/// Kompakte Tageslinie auf „Heute“: 24 Stunden als feine Linie, die beste Beißzeit aus allen eigenen Fängen als Petrol-Strich,
/// heutige Fänge als Punkte, die aktuelle Uhrzeit als kurzer Strich (ersetzt die große Rekord-Karte, Prüfer v4).
struct DayLine: View {
    let today: [Catch]
    let best: CatchInsights.BiteWindow?
    var now: Date = .now

    /// Lage einer Uhrzeit auf der Linie (0 bis 1, reine Logik, getestet).
    static func position(_ date: Date, calendar: Calendar = .current) -> Double {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return min(max((Double(parts.hour ?? 0) * 60 + Double(parts.minute ?? 0)) / 1440, 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            FangLabel(T("today.line"))
            GeometryReader { geo in
                let width = geo.size.width
                ZStack(alignment: .leading) {
                    Rectangle().fill(FangStyle.hairline).frame(height: 2)
                    if let best {
                        let start = Double(best.start) / 24
                        let length = Double(best.end - best.start) / 24
                        // Über Mitternacht: zwei Stücke.
                        Capsule().fill(FangStyle.petrol)
                            .frame(width: width * min(length, 1 - start), height: 6)
                            .offset(x: width * start)
                        if start + length > 1 {
                            Capsule().fill(FangStyle.petrol)
                                .frame(width: width * (start + length - 1), height: 6)
                        }
                    }
                    ForEach(today) { item in
                        Circle().fill(FangStyle.ink)
                            .frame(width: 9, height: 9)
                            .overlay(Circle().stroke(FangStyle.paper, lineWidth: 1.5))
                            .offset(x: width * Self.position(item.date) - 4.5)
                    }
                    Rectangle().fill(FangStyle.bad)
                        .frame(width: 1.5, height: 14)
                        .offset(x: width * Self.position(now) - 0.75)
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 16)
            HStack {
                ForEach([0, 6, 12, 18, 24], id: \.self) { hour in
                    Text(verbatim: String(hour))
                    if hour < 24 { Spacer(minLength: 0) }
                }
            }
            .font(FangStyle.label(12))
            .foregroundStyle(FangStyle.sub)
            .monospacedDigit()
            Text(best.map { T("today.line.best", $0.startLabel, $0.endLabel) } ?? T("today.line.none"))
                .font(FangStyle.text(.footnote))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("today.line") + ", " + (best.map { T("today.line.best", $0.startLabel, $0.endLabel) } ?? T("today.line.none")))
    }
}

/// Heutige Seite der Fangliste (reine Logik, getestet).
enum TodayPage {
    /// So viele linierte Zeilen hat die Seite mindestens (leere Zeilen wie im Papier-Fangbuch).
    static let minimumRows = 4

    /// „Blatt“ der heutigen Seite: Zahl der Angeltage, heute mitgezählt.
    static func sheetNumber(_ catches: [Catch], now: Date = .now, calendar: Calendar = .current) -> Int {
        let days = CatchInsights.fishingDays(catches, calendar: calendar)
        return CatchInsights.today(catches, now: now, calendar: calendar).isEmpty ? days + 1 : days
    }

    /// „3 Fänge · 1 entnommen · 2 zurück · längster: Hecht 64 cm“.
    static func summary(_ today: [Catch]) -> String {
        let kept = today.filter { !$0.released }.count
        var text = T("today.sum", today.count, kept, today.count - kept)
        if let longest = today.filter({ $0.lengthCm > 0 }).max(by: { $0.lengthCm < $1.lengthCm }) {
            text += " · " + T("today.sum.longest", longest.displaySpecies, longest.displayLength)
        }
        return text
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

    /// Gemeinsame Schonzeit der Arten auf dem Jahresband (ohne ganzjährig geschützte Arten und ohne Gewässer-Sonderregeln).
    static func segments(for species: [FishSpecies], region: FishingRegion, now: Date = .now) -> [ClosedRange<Double>] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        let parts = species.compactMap { table.rule(for: $0) }
            .filter { !$0.isProtected }
            .flatMap { SeasonBandMath.segments($0.seasons) }
        return SeasonBandMath.merged(parts)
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
