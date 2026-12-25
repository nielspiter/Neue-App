import SwiftUI
import SwiftData
import PhotoCore

/// Start „Heute“: Der letzte eigene Fang liegt groß an der Wasserlinie (Foto, Maßband, Fisch in seiner Länge). Darunter Gewässer und
/// Köder für heute, die weiteren Fänge des Tages, die Schonzeit der Zielfische und die leisen Wege. Der einzige volle Knopf ist
/// der runde in der Menüleiste.
struct WaterView: View {
    static let waterKey = "fangbuch.water"

    @Environment(CoreServices.self) private var core
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var water = ""
    @AppStorage(Bait.storageKey) private var baitRaw = Bait.other.rawValue
    @State private var showManual = false
    @State private var editingSession = false
    @State private var opened: Catch?
    /// Heute: stellt sich um Mitternacht und beim Zurückkehren neu.
    @State private var now = Date.now
    let onShowLog: () -> Void

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var today: [Catch] { CatchInsights.today(catches, now: now) }
    private var bait: Bait { Bait(rawValue: baitRaw) ?? .other }
    private var baitText: String { T("today.bait", bait == .other ? T("water.at.bait.none") : bait.title) }

    /// Der Fang oben: der neueste von heute, sonst der letzte überhaupt.
    private var hero: Catch? { today.max { $0.date < $1.date } ?? catches.first }
    /// Weitere Fänge von heute, neueste zuerst.
    private var others: [Catch] {
        today.filter { $0.persistentModelID != hero?.persistentModelID }.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.top, 10)
                        .padding(.bottom, 14)
                    heroBlock
                    VStack(alignment: .leading, spacing: 28) {
                        sessionRow
                        if !others.isEmpty { othersBlock }
                        seasonToday
                        links
                    }
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 14)
                }
                // Der runde Fang-Knopf ragt über die Leiste: Die letzte Zeile lässt sich ganz darüber schieben.
                .padding(.bottom, FangStyle.dockOverhang + 24)
            }
            .fangBackground()
            .fangTopBar(line: false)
            .navigationTitle(T("tab.today"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $opened) { item in CatchDetailView(item: item) }
            .sheet(isPresented: $showManual) { ManualEntryView() }
            .keepsFresh($now)
        }
    }

    // MARK: Kopf: Wochentag und Datum in einer Zeile

    private var header: some View {
        Text(now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(FangLanguage.locale)))
            .font(FangStyle.display(20, relativeTo: .title3))
            .foregroundStyle(FangStyle.ink)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Der eigene Fang

    @ViewBuilder private var heroBlock: some View {
        if let hero {
            Button { opened = hero } label: {
                CatchHero(image: FangPhoto.image(hero.photo), photoHeight: 230, species: hero.fishSpecies, name: hero.displaySpecies,
                          length: hero.lengthCm, measured: hero.measured,
                          number: CatchTable.cmText(lengthCm: hero.lengthCm, measured: hero.measured),
                          unit: hero.lengthCm > 0 ? T("table.cm") : "",
                          details: [hero.whenAndWhere(now: now)])
            }
            .buttonStyle(.plain)
        } else {
            EmptyWater(title: T("log.empty.title"), message: T("today.empty.body"))
        }
    }

    private var othersBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            FangLabel(T("today.others"))
            ForEach(others) { item in
                Button { opened = item } label: {
                    CatchRow(item: item, detail: item.whenAndWhere(now: now))
                }
                .buttonStyle(.plain)
            }
            Text(TodayPage.summary(today))
                .font(FangStyle.text(.subheadline))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
    }

    // MARK: Am Wasser: Gewässer und Köder für heute

    private var sessionRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            FangStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(water.isEmpty ? T("water.at.none") : water)
                        .font(FangStyle.text(.body, bold: true))
                        .foregroundStyle(FangStyle.ink)
                    Text(baitText)
                        .font(FangStyle.text(.subheadline))
                        .foregroundStyle(FangStyle.sub)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
                Spacer(minLength: 4)
                FangLink(title: editingSession ? T("water.at.done") : T("water.at.change")) {
                    withAnimation(.easeInOut(duration: 0.2)) { editingSession.toggle() }
                }
            }
            .frame(minHeight: 60)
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
        // Am Bodensee und an der Küste sagt die Landestabelle nichts: dann kein Band, sondern der Hinweis.
        let excluded = WaterScope.exclusion(water: water, region: region)
        let table = excluded == nil ? RulesTables.table(for: region) : nil
        let closed = SeasonToday.closed(targets: profile.targets, region: region, now: now)
        let extra = SeasonToday.hints(targets: profile.targets, region: region, now: now)
        let shown = closed.isEmpty ? profile.targets : closed
        let segments = SeasonToday.segments(for: shown, region: region)
        return NavigationLink {
            SeasonCalendarView(region: region)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(table == nil ? T("calendar.title") : SeasonToday.headline(closed, targets: profile.targets, region: region, now: now))
                        .font(FangStyle.text(.body, bold: true))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
                }
                if let table {
                    // Ohne Zielfische und ohne laufende Schonzeit gibt es nichts einzuzeichnen: Ein leeres Band sähe nach „frei“ aus.
                    if !shown.isEmpty {
                        MonthInitialsRow()
                        SeasonBand(segments: segments, areaSegments: SeasonToday.areaSegments(for: shown, region: region),
                                   today: SeasonBandMath.middle(MonthDay(date: now)))
                            .accessibilityHidden(true)
                    }
                    ForEach(extra, id: \.self) { line in
                        Text(line)
                            .font(FangStyle.text(.footnote, bold: true))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(SeasonToday.footer(shown, table: table))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(excluded.map { T($0) } ?? T("rules.notVerified", region.phrase))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                }
            }
            .foregroundStyle(FangStyle.ink)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// „Heute noch 5 Bestimmungen“: nur mit Abo oder Testwoche und nur kurz vor der Grenze (`FairCap.showsHint`).
    private var capHint: String? {
        if FairCap.shotHint { return FairCap.hintText(left: 5) }
        let inTrial: Bool = FangbuchTrial.isInTrial
        let usage: AnalysisUsage = AnalysisQuota.standard.usage()
        guard FairCap.showsHint(hasAccess: core.purchases.hasAccess, inTrial: inTrial, usage: usage) else { return nil }
        return FairCap.hintText(left: FairCap.left(inTrial: inTrial, usage: usage))
    }

    // MARK: Leise Wege unter der Fangliste

    /// „Ohne Foto eintragen“, ganzes Fangbuch und der Stand der Bestimmungen: als Text, damit der runde Fang-Knopf der einzige bleibt.
    private var links: some View {
        VStack(alignment: .leading, spacing: 0) {
            FangLink(title: T("manual.button")) { showManual = true }
            if !catches.isEmpty {
                FangLink(title: T("water.recent.all"), action: onShowLog)
            }
            if let line = core.purchases.hasAccess ? capHint : T("water.free", core.gate.freeScansLeft) {
                Text(line)
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
    }
}

/// Lage einer Uhrzeit auf der 24-Stunden-Linie unter „Beißzeit“ (0 bis 1, reine Logik, getestet).
enum DayLine {
    static func position(_ date: Date, calendar: Calendar = .current) -> Double {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return min(max((Double(parts.hour ?? 0) * 60 + Double(parts.minute ?? 0)) / 1440, 0), 1)
    }
}

extension Catch {
    /// „Heute, 06:00 · Ammersee · zurück“, an anderen Tagen mit Datum. Tag und Uhrzeit bleiben in einer Zeile.
    func whenAndWhere(now: Date = .now, calendar: Calendar = .current) -> String {
        let time = CatchTable.timeText(date)
        let when = calendar.isDate(date, inSameDayAs: now) ? T("calendar.today", time) : CatchTable.dayText(date) + ", " + time
        let place = water.trimmingCharacters(in: .whitespacesAndNewlines)
        return [when.glued, place, released ? T("table.released") : ""].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Heutige Seite der Fangliste (reine Logik, getestet).
enum TodayPage {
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
    /// Was die Aussage „keiner ist geschont“ einschränkt: Zielfische, deren Schonzeit heute nur in bestimmten Gewässern gilt,
    /// und Zielfische, die gar nicht in der Regel-Tabelle stehen. Nie weglassen, sonst wirkt der Satz zu günstig.
    static func hints(targets: [FishSpecies], region: FishingRegion, now: Date = .now, calendar: Calendar = RuleCheck.calendar) -> [String] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        let area = targets.filter { SeasonCalendarView.status(species: $0, region: region, now: now, calendar: calendar) == .checkArea }
        let unknown = targets.filter { $0 != .other && table.rule(for: $0) == nil }
        var lines: [String] = []
        if !area.isEmpty { lines.append(T("season.today.area", names(area))) }
        if !unknown.isEmpty { lines.append(T("season.today.unknown", names(unknown))) }
        return lines
    }

    /// Woher die gezeigten Regeln kommen: der Vergleichstag nur für belegte Arten, die übrigen mit Namen als „nicht bestätigt“.
    static func proofLines(_ species: [FishSpecies], table: RegionTable) -> [String] {
        let listed = species.filter { table.rule(for: $0) != nil }
        let open = listed.filter { table.proof(for: $0) == nil }
        var lines: [String] = []
        // Datumsangaben „22.12.2026“ sind nach Jahr, Monat, Tag zu vergleichen; genannt wird der älteste Vergleich.
        let dates = listed.compactMap { table.proof(for: $0)?.checked }
        let oldest = dates.min {
            (RegionTable.date($0, endOfDay: false) ?? .distantPast) < (RegionTable.date($1, endOfDay: false) ?? .distantPast)
        }
        if let oldest { lines.append(T("season.today.proven", oldest)) }
        if !open.isEmpty { lines.append(T("season.today.unproven", names(open))) }
        return lines
    }

    /// Fußzeile unter dem Band: Stand der Belege und wo die Tabelle nicht gilt. Ist in der Tabelle gar nichts belegt, steht das
    /// einmal für alle Werte da, mit der amtlichen Stelle, statt Art für Art.
    static func footer(_ species: [FishSpecies], table: RegionTable) -> String {
        var lines = table.hasProofs ? proofLines(species, table: table) : [table.coverageText]
        if let scope = table.scopeNote { lines.append(T(scope)) }
        return lines.joined(separator: "\n")
    }

    /// Satz über dem Band. „Keiner hat Schonzeit“ nur, wenn jede gefragte Art belegt ist; sonst steht dort nur, was das Band zeigt
    /// („Schonzeiten Bayern“), keine zu günstige Aussage.
    static func headline(_ closed: [FishSpecies], targets: [FishSpecies], region: FishingRegion, now: Date = .now) -> String {
        guard closed.isEmpty else { return sentence(closed, targets: targets) }
        guard let table = RulesTables.table(for: region, now: now) else { return T("calendar.title") }
        let asked = targets.isEmpty ? Array(table.rules.keys) : targets
        let sure = asked.allSatisfy { table.proof(for: $0) != nil }
        return sure ? sentence([], targets: targets) : T("bite.seasons", region.title)
    }

    static func names(_ species: [FishSpecies]) -> String {
        species.sorted(by: FishSpecies.byTitle).map(\.title).joined(separator: ", ")
    }

    static func areaSegments(for species: [FishSpecies], region: FishingRegion, now: Date = .now) -> [ClosedRange<Double>] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        return SeasonBandMath.merged(species.compactMap { table.rule(for: $0) }.flatMap { SeasonBandMath.areaSegments($0.seasons) })
    }

    /// Arten, die heute laut Tabelle in Schonzeit sind. Mit Zielfischen nur diese (dann auch ganzjährig geschonte),
    /// sonst alle Arten der Tabelle mit laufender Schonzeit. Ohne Tabelle leer.
    static func closed(targets: [FishSpecies], region: FishingRegion, now: Date = .now,
                       calendar: Calendar = RuleCheck.calendar) -> [FishSpecies] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        let pool = targets.isEmpty ? Array(table.rules.keys) : targets
        return pool.filter {
            let status = SeasonCalendarView.status(species: $0, region: region, now: now, calendar: calendar)
            return status == .closedSeason || (!targets.isEmpty && status == .protected)
        }
        .sorted(by: FishSpecies.byTitle)
    }

    static func sentence(_ species: [FishSpecies], targets: [FishSpecies]? = nil) -> String {
        switch species.count {
        case 0: return targets?.isEmpty == true ? T("season.today.none.all") : T("season.today.none")
        case 1: return T("season.today.one", species[0].title)
        default:
            let list = ListFormatter()
            list.locale = FangLanguage.locale
            let titles = species.map(\.title)
            return T("season.today.many", list.string(from: titles) ?? titles.joined(separator: ", "))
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

/// Ziele für die Saison (reine Logik, getestet).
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
            Goal(id: "species", target: 5, value: CatchInsights.speciesCount(catches)),
            Goal(id: "waters", target: 3, value: CatchInsights.waters(catches).count),
            Goal(id: "catches", target: 25, value: catches.count)
        ]
    }
}
