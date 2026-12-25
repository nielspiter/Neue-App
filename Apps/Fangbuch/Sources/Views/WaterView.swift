import SwiftUI
import SwiftData
import PhotoCore

/// Start „Heute“: Der letzte eigene Fang hängt groß am Lineal, darunter seine Länge. Danach die weiteren Fänge des Tages, Gewässer und
/// Köder, eine Zeile Schonzeiten und der Weg ins Fangbuch. Der einzige volle Knopf ist die Kamera in der Menüleiste.
struct WaterView: View {
    static let waterKey = "fangbuch.water"

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var water = ""
    @AppStorage(Bait.storageKey) private var baitRaw = Bait.other.rawValue
    @State private var showManual = false
    @State private var editing = false
    /// Heute: stellt sich um Mitternacht und beim Zurückkehren neu.
    @State private var now = FangClock.now
    let onScan: () -> Void
    @Binding var opened: Catch?
    @Binding var showsCalendar: Bool

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
    private var today: [Catch] { CatchInsights.today(catches, now: now) }
    private var bait: Bait { Bait(rawValue: baitRaw) ?? .other }

    /// Der Fang oben: der neueste von heute, sonst der letzte überhaupt.
    private var hero: Catch? { today.max { $0.date < $1.date } ?? catches.first }
    /// Weitere Fänge von heute, neueste zuerst.
    private var others: [Catch] {
        today.filter { $0.persistentModelID != hero?.persistentModelID }.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        title
                        if let hero { heroBlock(hero) } else { empty }
                        rows
                        Spacer(minLength: 12)
                        footer
                    }
                    .frame(minHeight: geo.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .fangBackground()
            .fangTopBar(line: false)
            .navigationTitle(T("tab.today"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $opened) { item in CatchDetailView(item: item) }
            .navigationDestination(isPresented: $showsCalendar) {
                SeasonCalendarView(region: profile.region, targets: profile.targets)
            }
            .sheet(isPresented: $showManual) { ManualEntryView() }
            .sheet(isPresented: $editing) {
                EntrySheet(water: $water, bait: Binding(get: { bait }, set: { baitRaw = $0.rawValue }))
            }
            .keepsFresh($now)
        }
    }

    private var title: some View {
        Text(now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(FangLanguage.locale)))
            .font(FangStyle.font(22, .semibold))
            .foregroundStyle(FangStyle.ink)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 10)
            .padding(.bottom, typeSize.isAccessibilitySize ? 8 : 18)
    }

    // MARK: Der eigene Fang

    private func heroBlock(_ item: Catch) -> some View {
        Button { opened = item } label: {
            VStack(alignment: .leading, spacing: 0) {
                CatchPicture(item: item)
                CatchHeadline(item: item, now: now, isRecord: CatchInsights.isRecord(item, among: catches))
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, typeSize.isAccessibilitySize ? 4 : 18)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var empty: some View {
        EmptyTape(species: SeasonToday.exampleSpecies(region: profile.region, now: now), title: T("today.empty.title"),
                  message: T("today.empty.body"), actionTitle: T("manual.button")) { showManual = true }
    }

    // MARK: Zeilen

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(FangStyle.hairline).frame(height: 1)
            ForEach(others) { item in
                Button { opened = item } label: {
                    CatchRow(item: item, detail: CatchTable.list(CatchTable.timeText(item.date), item.water), minHeight: 68)
                }
                .buttonStyle(.plain)
            }
            sessionRow
            seasonRow
            if !catches.isEmpty {
                NavigationLink {
                    LogView(onScan: onScan, embedded: true)
                } label: {
                    FangRow(title: T("today.all", catches.count), ruled: false) { FangChevron() }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 14)
    }

    /// Gewässer und Köder für heute, sie stehen beim nächsten Fang schon da.
    private var sessionRow: some View {
        let known = !water.trimmingCharacters(in: .whitespaces).isEmpty
        return Button { editing = true } label: {
            if known {
                FangRow(title: T("today.water", water), detail: T("today.bait", bait == .other ? T("water.at.bait.none") : bait.title)) {
                    FangChange(word: T("water.at.change"))
                }
            } else {
                FangRow(title: T("water.at.none"), detail: T("today.water.empty")) { FangChevron() }
            }
        }
        .buttonStyle(.plain)
    }

    private var seasonRow: some View {
        SeasonRow(profile: profile, water: water, now: now)
    }

    /// „Heute noch 5 Bestimmungen“: nur mit Abo oder Testwoche und nur kurz vor der Grenze (`FairCap.showsHint`).
    private var capHint: String? {
        if FairCap.shotHint { return FairCap.hintText(left: 5) }
        let inTrial: Bool = FangbuchTrial.isInTrial
        let usage: AnalysisUsage = AnalysisQuota.standard.usage()
        guard FairCap.showsHint(hasAccess: core.purchases.hasAccess, inTrial: inTrial, usage: usage) else { return nil }
        return FairCap.hintText(left: FairCap.left(inTrial: inTrial, usage: usage))
    }

    // MARK: Leise Wege unten

    @ViewBuilder private var footer: some View {
        let line = core.purchases.hasAccess ? capHint : FreePhotos.text(core)
        if catches.isEmpty {
            if let line {
                Text(line)
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.bottom, 10)
            }
        } else {
            FangStack(spacing: 8) {
                FangLink(title: T("today.manual")) { showManual = true }
                Spacer(minLength: 16)
                if let line {
                    Text(line)
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.sub)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.bottom, typeSize.isAccessibilitySize ? 10 : 4)
        }
    }
}

/// Zahl der freien Fotos in Worten.
@MainActor
enum FreePhotos {
    static func text(_ core: CoreServices) -> String {
        let left = ScreenshotSupport.shownFreePhotos ?? core.gate.freeScansLeft
        return left >= core.gate.freeScans ? T("free.start", left) : T("free.left", left)
    }
}

/// Bild eines Fangs: freigestellt oder gezeichnet am Lineal. Gibt es nur ein Foto, das sich nicht freistellen ließ, steht das Foto groß da,
/// auf „Heute“ ohne Lineal: Ein angeschnittener Fisch passte sonst nicht zum Maß. In der Fangansicht steht das Lineal darunter wie auf der Fangkarte.
struct CatchPicture: View {
    let item: Catch
    var showsMinimum = false
    /// Lineal mit Länge und Schonmaß auch unter einem Foto.
    var tapeUnderPhoto = false
    var photoHeight: CGFloat = 230
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if item.cutout == nil, let photo = FangPhoto.image(item.photo) {
            Color.clear
                .frame(height: typeSize.isAccessibilitySize ? 156 : photoHeight)
                .frame(maxWidth: .infinity)
                .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                .clipped()
                .accessibilityHidden(true)
            if tapeUnderPhoto, item.lengthCm > 0 {
                MeasureTape(top: TapeMath.top(length: item.lengthCm, range: range, minSize: minSize), length: item.lengthCm, range: range,
                            minSize: minSize)
                    .padding(.top, 8)
            }
        } else {
            FishAtTape(picture: .of(item), length: item.lengthCm, range: range, minSize: minSize)
        }
    }

    private var minSize: Double { showsMinimum ? item.minSizeCm : 0 }

    private var range: ClosedRange<Double>? {
        if case .estimated(let low, _, let high) = item.lengthInfo, low < high { return low...high }
        return nil
    }
}

/// Große Länge links, rechts Art, wann und wo. Bei großer Schrift untereinander.
struct CatchHeadline: View {
    let item: Catch
    let now: Date
    var isRecord = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .bottom, spacing: 12))
        layout {
            if item.lengthCm > 0 {
                BigNumber(number: CatchTable.cmText(lengthCm: item.lengthCm, measured: item.measured), unit: T("table.cm"),
                          size: large ? 68 : 76)
                    .layoutPriority(1)
            } else {
                Text(T("length.none")).font(FangStyle.font(28, .semibold)).foregroundStyle(FangStyle.sub)
            }
            if !large { Spacer(minLength: 0) }
            VStack(alignment: large ? .leading : .trailing, spacing: 0) {
                Text(item.displaySpecies)
                    .font(FangStyle.font(large ? 20 : 17, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(item.displaySpecies)
                Text(whenText)
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                if isRecord {
                    // Eine Auszeichnung, kein Verweis: darum in Schriftfarbe mit dem Zeichen der Rekorde.
                    HStack(spacing: 5) {
                        Image(systemName: "trophy.fill").font(.system(size: 12)).accessibilityHidden(true)
                        Text(T("record.new")).font(FangStyle.font(15, .semibold))
                    }
                    .foregroundStyle(FangStyle.ink)
                }
            }
            .multilineTextAlignment(large ? .leading : .trailing)
            .padding(.bottom, large ? 0 : 5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Heute nur die Uhrzeit, sonst der Tag.
    private var whenText: String {
        let isToday = Calendar.current.isDate(item.date, inSameDayAs: now)
        return CatchTable.list(isToday ? CatchTable.timeText(item.date) : CatchTable.whenText(item.date, now: now), item.water)
    }
}

/// Eine Zeile Schonzeiten, führt zum Kalender.
struct SeasonRow: View {
    /// „laut Tabelle“ steht einmal im Titel und nur dort, wo die Zeile darunter wirklich aus einer Tabelle kommt (reine Logik, getestet).
    static func title(region: FishingRegion, excluded: Bool, now: Date = FangClock.now) -> String {
        guard !excluded, RulesTables.table(for: region, now: now) != nil else { return T("calendar.title") }
        return T("season.row.title", region.title)
    }

    let profile: AnglerProfile
    var water = ""
    let now: Date
    var ruled = true

    var body: some View {
        // Am Bodensee und an der Küste sagt die Landestabelle nichts: dann steht hier der Hinweis.
        let excluded = WaterScope.exclusion(water: water, region: profile.region)
        NavigationLink {
            SeasonCalendarView(region: profile.region, targets: profile.targets)
        } label: {
            FangRow(title: Self.title(region: profile.region, excluded: excluded != nil, now: now),
                    detail: excluded.map { T($0) } ?? SeasonToday.line(targets: profile.targets, region: profile.region, now: now),
                    ruled: ruled) { FangChevron() }
        }
        .buttonStyle(.plain)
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
    /// „Heute, 09:12, Loisach“, an anderen Tagen mit Datum (reine Logik, getestet).
    func whenAndWhere(now: Date = FangClock.now, calendar: Calendar = .current) -> String {
        CatchTable.list(CatchTable.whenText(date, now: now, calendar: calendar), water)
    }
}

/// Schonzeit-Hinweis auf „Heute“ (reine Logik, getestet).
enum SeasonToday {
    /// Was die Aussage „keiner ist geschont“ einschränkt: Zielfische, deren Schonzeit heute nur in bestimmten Gewässern gilt,
    /// und Zielfische, die gar nicht in der Regel-Tabelle stehen. Nie weglassen, sonst wirkt der Satz zu günstig.
    static func hints(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now, calendar: Calendar = RuleCheck.calendar) -> [String] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        let area = targets.filter { SeasonCalendarView.status(species: $0, region: region, now: now, calendar: calendar) == .checkArea }
        let unknown = targets.filter { $0 != .other && table.rule(for: $0) == nil }
        var lines: [String] = []
        if !area.isEmpty { lines.append(T("season.today.area", names(area))) }
        if !unknown.isEmpty { lines.append(T("season.today.unknown", names(unknown))) }
        return lines
    }

    /// Die nächste Schonzeit unter den Zielfischen (ohne Zielfische: aller Arten der Tabelle), die heute noch nicht läuft.
    static func next(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now,
                     calendar: Calendar = RuleCheck.calendar) -> (species: FishSpecies, from: MonthDay)? {
        guard let table = RulesTables.table(for: region, now: now) else { return nil }
        let pool = targets.isEmpty ? Array(table.rules.keys) : targets
        let today = MonthDay(date: now, calendar: calendar)
        var best: (species: FishSpecies, from: MonthDay, date: Date)?
        for species in pool.sorted(by: FishSpecies.byTitle) {
            for season in table.rule(for: species)?.seasons ?? [] where season.area == nil && !season.contains(today) {
                guard let from = season.from, let date = from.next(after: now, calendar: calendar) else { continue }
                if best == nil || date < best!.date { best = (species, from, date) }
            }
        }
        return best.map { ($0.species, $0.from) }
    }

    /// Eine Zeile zur Schonzeit: was heute geschont ist, sonst die nächste Schonzeit. Nie „keiner ist geschont“.
    /// Woher das stammt, sagt jede Seite einmal selbst (Titel der Zeile, Fußzeile, amtliche Stelle).
    static func line(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now,
                     calendar: Calendar = RuleCheck.calendar) -> String {
        guard RulesTables.table(for: region, now: now) != nil else { return T("region.notVerified") }
        var lines: [String] = []
        let resting = closed(targets: targets, region: region, now: now, calendar: calendar)
        if !resting.isEmpty {
            lines.append(T("season.row.closed", names(resting)))
        } else if let coming = next(targets: targets, region: region, now: now, calendar: calendar) {
            lines.append(T("season.row.next", coming.species.title, coming.from.text.glued))
        } else {
            lines.append(T("season.row.table"))
        }
        // Zielfische mit Gewässer-Schonzeit oder ohne Eintrag nie unterschlagen.
        lines += hints(targets: targets, region: region, now: now, calendar: calendar)
        return lines.joined(separator: "\n")
    }

    /// Dieselben Aussagen einzeln, ohne den Verweis auf die Tabelle: für Seiten, auf denen die Tabelle schon steht (getestet).
    static func statements(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now,
                           calendar: Calendar = RuleCheck.calendar) -> [String] {
        line(targets: targets, region: region, now: now, calendar: calendar).components(separatedBy: "\n")
            .filter { $0 != T("season.row.table") }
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

    static func names(_ species: [FishSpecies]) -> String {
        species.sorted(by: FishSpecies.byTitle).map(\.title).joined(separator: ", ")
    }

    /// Arten, die heute laut Tabelle in Schonzeit sind. Mit Zielfischen nur diese (dann auch ganzjährig geschonte),
    /// sonst alle Arten der Tabelle mit laufender Schonzeit. Ohne Tabelle leer.
    static func closed(targets: [FishSpecies], region: FishingRegion, now: Date = FangClock.now,
                       calendar: Calendar = RuleCheck.calendar) -> [FishSpecies] {
        guard let table = RulesTables.table(for: region, now: now) else { return [] }
        let pool = targets.isEmpty ? Array(table.rules.keys) : targets
        return pool.filter {
            let status = SeasonCalendarView.status(species: $0, region: region, now: now, calendar: calendar)
            return status == .closedSeason || (!targets.isEmpty && status == .protected)
        }
        .sorted(by: FishSpecies.byTitle)
    }

    /// Art für den Umriss der leeren Seite: nie eine, die laut Tabelle gerade geschont ist.
    static func exampleSpecies(region: FishingRegion, now: Date = FangClock.now) -> FishSpecies {
        let choices: [FishSpecies] = [.perch, .roach, .bream, .carp]
        let resting = closed(targets: choices, region: region, now: now)
        return choices.first { !resting.contains($0) } ?? .roach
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
