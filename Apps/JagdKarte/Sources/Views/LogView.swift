import SwiftUI
import SwiftData
import PhotoCore

/// Strecke: Jagdjahr, Umschalter Abschüsse/Sichtungen, Zählung je Wildart, Liste nach Monaten,
/// Streckenliste teilen (Text gratis, Tabelle mit Premium). Vorlage für die amtliche Meldung, keine Meldung an Behörden.
struct LogView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(MapFocus.self) private var focus
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @State private var showSightings = false
    /// Nur gesetzt, wenn jemand ein Jahr gewählt hat; sonst gilt immer das laufende Jagdjahr (auch nach dem 1. April bei offener App).
    @State private var pickedYear: Int?
    @State private var filter: Species?
    @State private var revierFilter: UUID?
    @State private var editingHarvest: Harvest?
    @State private var editingSighting: Sighting?

    private var currentYear: Int { HuntingYear.startYear(of: Date()) }
    private var year: Int { pickedYear ?? currentYear }
    private var logFilter: LogFilter { LogFilter(year: year, species: filter, revierID: activeRevier?.id) }
    private var yearHarvests: [Harvest] {
        let rule = logFilter
        return harvests.filter { rule.matches(date: $0.date, species: $0.species, revierID: $0.revierID) }
    }
    private var yearSightings: [Sighting] {
        let rule = logFilter
        return sightings.filter { rule.matches(date: $0.date, species: $0.species, revierID: $0.revierID) }
    }
    /// Der Revier-Filter fällt weg, wenn das Revier gelöscht wurde.
    private var activeRevier: Revier? { reviere.first { $0.id == revierFilter } }
    private var isFiltered: Bool { filter != nil || activeRevier != nil }
    private var years: [Int] {
        let used = harvests.map { HuntingYear.startYear(of: $0.date) } + sightings.map { HuntingYear.startYear(of: $0.date) }
        return Set(used + [currentYear]).sorted(by: >)
    }
    private var tally: [Tally.Line] { Tally.lines(yearHarvests.map { ($0.species, $0.sex, $0.age) }) }
    private var isEmpty: Bool { showSightings ? yearSightings.isEmpty : yearHarvests.isEmpty }

    var body: some View {
        NavigationStack {
            List {
                Group {
                    Picker(T("tab.log"), selection: $showSightings) {
                        Text(T("log.harvests.count", yearHarvests.count)).tag(false)
                        Text(T("log.sightings.count", yearSightings.reduce(0) { $0 + $1.count })).tag(true)
                    }
                    .pickerStyle(.segmented)
                    .controlSize(.large)
                    .padding(.vertical, 6)
                    if !isEmpty { groundPicture }
                }
                .logRow()
                if isEmpty {
                    emptySection
                } else if showSightings {
                    sightingRows
                } else {
                    summary
                    harvestRows
                }
            }
            .listStyle(.plain)
            .jkPage()
            .navigationTitle(T("tab.log"))
            .toolbar {
                if !showSightings, !yearHarvests.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) { shareMenu }
                }
                ToolbarItem(placement: .topBarTrailing) { filterMenu }
            }
            .sheet(item: $editingHarvest) { h in HarvestForm(start: nil, facilityID: nil, editing: h) }
            .sheet(item: $editingSighting) { s in SightingForm(start: nil, facilityID: nil, editing: s) }
            // Beispieldaten kommen erst nach dem ersten Zeichnen an.
            .onChange(of: harvests.count, initial: true) { _, _ in
                if ScreenshotSupport.open == "editHarvest", editingHarvest == nil { editingHarvest = yearHarvests.first }
                if ScreenshotSupport.open == "logSightings" { showSightings = true }
            }
        }
    }

    // MARK: Kopfzeile

    private var filterMenu: some View {
        Menu {
            Picker(T("log.year"), selection: Binding(get: { year }, set: { pickedYear = $0 == currentYear ? nil : $0 })) {
                ForEach(years, id: \.self) { Text(HuntingYear.title(startYear: $0)).tag($0) }
            }
            Picker(T("form.species"), selection: $filter) {
                Text(T("log.allSpecies")).tag(Species?.none)
                ForEach(usedSpecies) { Text($0.title).tag(Optional($0)) }
            }
            if reviere.count > 1 {
                Picker(T("me.reviere"), selection: Binding(get: { activeRevier?.id }, set: { revierFilter = $0 })) {
                    Text(T("log.allReviere")).tag(UUID?.none)
                    ForEach(reviere) { r in Text(r.name).tag(Optional(r.id)) }
                }
            }
        } label: {
            Label(T("log.filter"), systemImage: isFiltered || pickedYear != nil ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
        }
    }

    private var usedSpecies: [Species] {
        let used = Set(harvests.map(\.species)).union(sightings.map(\.species))
        return Species.allCases.filter { used.contains($0) || $0 == filter }
    }

    private var shareMenu: some View {
        Menu {
            ShareLink(item: shareText) { Label(T("log.share"), systemImage: "text.alignleft") }
            if core.purchases.hasAccess {
                ShareLink(item: csvFile, preview: SharePreview(listTitle)) { Label(T("log.csv"), systemImage: "tablecells") }
            } else {
                Button { focus.showsPremium = true } label: { Label(T("log.csv.locked"), systemImage: "lock") }
            }
        } label: {
            Label(T("log.share"), systemImage: "square.and.arrow.up")
        }
    }

    // MARK: Bild

    /// Revier, dessen Umriss oben steht: das gefilterte, sonst das mit den meisten Einträgen.
    private var pictured: Revier? {
        if let activeRevier { return activeRevier }
        let used = Tally.perFacility(showSightings ? yearSightings.map(\.revierID) : yearHarvests.map(\.revierID))
        return reviere.filter { $0.boundary.count >= 3 }.max { (used[$0.id] ?? 0) < (used[$1.id] ?? 0) }
    }

    /// Wo im Revier etwas erlegt oder gesehen wurde, dazu groß die Zahl des Jagdjahres.
    @ViewBuilder private var groundPicture: some View {
        let total = showSightings ? yearSightings.reduce(0) { $0 + $1.count } : yearHarvests.count
        let number = VStack(alignment: .leading, spacing: 0) {
            Text("\(total)").font(JKFont.display(56)).monospacedDigit().foregroundStyle(AppRecipe.ink)
            Text(T(showSightings ? "log.seen" : "log.pieces")).font(JKFont.body).foregroundStyle(Color.readableSecondary)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
        VStack(alignment: .leading, spacing: 10) {
            if let pictured {
                let places = showSightings ? yearSightings.map(\.coord) : yearHarvests.map(\.coord)
                RevierPicture(boundary: pictured.boundary, spots: places.filter { Geo.contains(pictured.boundary, $0) }, padding: 20)
                    .frame(height: 230)
                    .overlay(alignment: .bottomLeading) { number.padding(.leading, 20).padding(.bottom, 12) }
                    .padding(.horizontal, -20)
            } else {
                number
            }
            Text(periodLine).font(JKFont.note).foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 6)
    }

    // MARK: Leer

    private var emptySection: some View {
        let filtered = isFiltered || pickedYear != nil
        return VStack(alignment: .leading, spacing: 8) {
            RevierPicture(boundary: pictured?.boundary ?? RevierPicture.sampleBoundary, isPlaceholder: pictured == nil)
                .frame(height: 240)
                .padding(.horizontal, -20)
                .padding(.bottom, 14)
            Text(T(filtered ? "log.none.title" : "log.empty.title")).font(JKFont.heading(28)).foregroundStyle(AppRecipe.ink)
            Text(filtered ? periodLine : T("log.empty.message")).font(JKFont.body).foregroundStyle(Color.readableSecondary)
            if filtered {
                Button(T("log.filter.reset")) {
                    filter = nil
                    revierFilter = nil
                    pickedYear = nil
                }
                .buttonStyle(.jkOutline)
                .padding(.top, 10)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .logRow()
    }

    // MARK: Zusammenfassung

    /// „Jagdjahr 2026/27 · 1. April – 31. März“, dazu die gesetzten Filter.
    private var periodLine: String {
        ([T("log.period", HuntingYear.title(startYear: year))] + filterNames).joined(separator: " · ")
    }

    private var filterNames: [String] { [filter?.title, activeRevier?.name].compactMap { $0 } }

    private var summary: some View {
        let groups = Dictionary(grouping: tally, by: \.species)
            .map { SpeciesCount(species: $0.key, count: $0.value.reduce(0) { $0 + $1.count }) }
            .sorted { ($1.count, $0.species.title) < ($0.count, $1.species.title) }
        return ForEach(groups) { group in
            speciesBlock(group).padding(.vertical, 8).logRow(separator: true)
        }
    }

    /// Eine Wildart mit ihrer Aufschlüsselung, wie sie in der Meldung steht: Name links, Zahl rechts.
    private func speciesBlock(_ item: SpeciesCount) -> some View {
        let lines = tally.filter { $0.species == item.species }
        // Bei nur einer Zeile, die nichts Neues sagt („Feldhase, offen“), genügt die Wildart.
        let showsLines = lines.count > 1 || lines.first.map { $0.sex != .unknown || $0.age != .unknown } == true
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(item.species.title).font(JKFont.heading(20))
                Spacer()
                Text("\(item.count)").font(JKFont.heading(20)).monospacedDigit()
            }
            if showsLines {
                ForEach(lines) { line in
                    HStack(alignment: .firstTextBaseline) {
                        Text(countLabel(line))
                        Spacer()
                        Text("\(line.count)").monospacedDigit()
                    }
                    .font(JKFont.sub)
                    .foregroundStyle(Color.readableSecondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Weidmännischer Name, dazu die Altersklasse, wenn der Name sie nicht schon enthält („Rehbock, Jährling“).
    private func countLabel(_ line: Tally.Line) -> String {
        guard line.species.isHoofed else { return line.sex.title }
        let name = GameName.name(line.species, line.sex, line.age)
        let age = line.age.title(for: line.species)
        // Nur Jährling/mehrjährig ergänzen; Jungwild hat eigene Namen („Rehkitz“, „Frischling“) – sonst stünde es doppelt.
        guard [.yearling, .adult].contains(line.age), !name.localizedCaseInsensitiveContains(age) else { return name }
        return "\(name), \(age)"
    }

    // MARK: Listen

    private var harvestRows: some View {
        ForEach(MonthGroup.make(yearHarvests, date: \.date)) { group in
            Group {
                monthHeader(group.month)
                ForEach(group.items) { h in
                    Button { editingHarvest = h } label: {
                        LogRow(date: h.date, title: h.displayName, detail: harvestDetail(h), hasPhoto: h.photo != nil)
                    }
                    .buttonStyle(.plain)
                    .logRow(separator: true)
                    .swipeActions(allowsFullSwipe: false) { deleteButton(h) }
                }
            }
        }
    }

    private func harvestDetail(_ h: Harvest) -> String {
        // Altersklasse nur, wenn der weidmännische Name sie nicht schon nennt.
        let age = h.age.title(for: h.species)
        let showsAge = h.age != .unknown && !h.displayName.localizedCaseInsensitiveContains(age)
        let sex = !h.species.isHoofed && h.sex != .unknown ? h.sex.title : nil
        let parts = [showsAge ? age : nil, sex, h.weightKg.map { T("form.kg", WeightInput.text($0)) }, seatName(h.facilityID), h.hunt.title]
        return parts.compactMap { $0 }.joined(separator: " · ")
    }

    private var sightingRows: some View {
        ForEach(MonthGroup.make(yearSightings, date: \.date)) { group in
            Group {
                monthHeader(group.month)
                ForEach(group.items) { s in
                    Button { editingSighting = s } label: {
                        LogRow(date: s.date, title: T("log.sighting.title", s.count, s.species.title),
                               detail: [s.date.clock, seatName(s.facilityID)].compactMap { $0 }.joined(separator: " · "))
                    }
                    .buttonStyle(.plain)
                    .logRow(separator: true)
                    .swipeActions(allowsFullSwipe: false) { deleteButton(s) }
                }
            }
        }
    }

    private func deleteButton(_ item: some PersistentModel) -> some View {
        Button(role: .destructive) {
            context.delete(item)
            try? context.save()
        } label: {
            Label(T("common.delete"), systemImage: "trash")
        }
    }

    private func monthHeader(_ month: Date) -> some View {
        Text(monthTitle(month)).font(JKFont.heading(20)).foregroundStyle(AppRecipe.ink)
            .padding(.top, 26).padding(.bottom, 2)
            .accessibilityAddTraits(.isHeader)
            .logRow()
    }

    private func monthTitle(_ month: Date) -> String {
        month.formatted(.dateTime.month(.wide).year().locale(LanguageChoice.locale))
    }

    private func seatName(_ id: UUID?) -> String? {
        id.flatMap { id in facilities.first { $0.id == id }?.name }
    }

    // MARK: Teilen

    /// Mit gesetztem Filter steht er im Titel, damit eine Teil-Liste nie wie die ganze Strecke aussieht.
    private var listTitle: String {
        ([T("log.share.title", HuntingYear.title(startYear: year))] + filterNames).joined(separator: " · ")
    }

    private var csvFile: CSVFile {
        CSVFile(text: Tally.csv(title: listTitle, lines: tally), name: "VentoMap-\(year)-\((year + 1) % 100).csv")
    }

    private var shareText: String {
        var lines = [listTitle]
        for l in tally {
            let age = l.age == .unknown ? "" : " · " + l.age.title(for: l.species)
            let sex = l.sex == .unknown ? "" : " · " + l.sex.title
            lines.append("\(l.count) × \(l.species.title)\(sex)\(age)")
        }
        lines.append(T("log.share.total", yearHarvests.count))
        lines.append(T("log.share.note"))
        return lines.joined(separator: "\n")
    }
}

private extension View {
    /// Zeile ohne Kasten auf dem Grund der App, Rand wie auf allen Seiten.
    func logRow(separator: Bool = false) -> some View {
        listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
            .listRowSeparator(separator ? .visible : .hidden)
            .listRowSeparatorTint(AppRecipe.hairline)
    }
}

/// Zeile in der Strecke: Tag links, daneben Name und Einzelheiten. Bei sehr großer Schrift untereinander.
private struct LogRow: View {
    let date: Date
    let title: String
    let detail: String
    var hasPhoto = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 14))
        layout {
            Text(date.formatted(.dateTime.day(.twoDigits).locale(LanguageChoice.locale)))
                .font(JKFont.heading(22)).monospacedDigit()
                .frame(minWidth: 34, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(title).font(JKFont.bodyStrong).foregroundStyle(AppRecipe.ink)
                    if hasPhoto {
                        Image(systemName: "photo").font(.footnote).foregroundStyle(Color.readableSecondary)
                            .accessibilityLabel(T("form.photo.label"))
                    }
                }
                if !detail.isEmpty { Text(detail).font(JKFont.sub).foregroundStyle(Color.readableSecondary) }
            }
            .fixedSize(horizontal: false, vertical: true)
            if !typeSize.isAccessibilitySize {
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Color.readableSecondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Welche Einträge die Strecke zeigt: Jagdjahr, dazu auf Wunsch Wildart und Revier.
struct LogFilter: Equatable {
    var year: Int
    var species: Species?
    var revierID: UUID?

    func matches(date: Date, species entry: Species, revierID entryRevier: UUID?, calendar: Calendar = .current) -> Bool {
        guard HuntingYear.range(startYear: year, calendar: calendar).contains(date) else { return false }
        if let species, species != entry { return false }
        if let revierID, revierID != entryRevier { return false }
        return true
    }
}

/// Einträge eines Monats, neuester Monat zuerst; die Reihenfolge im Monat bleibt.
struct MonthGroup<Item>: Identifiable {
    var month: Date
    var items: [Item]
    var id: Date { month }

    static func make(_ items: [Item], date: (Item) -> Date, calendar: Calendar = .current) -> [MonthGroup<Item>] {
        let groups = Dictionary(grouping: items) { item in
            calendar.date(from: calendar.dateComponents([.year, .month], from: date(item))) ?? date(item)
        }
        return groups.map { MonthGroup(month: $0.key, items: $0.value) }.sorted { $0.month > $1.month }
    }
}

struct SpeciesCount: Identifiable {
    var species: Species
    var count: Int
    var id: String { species.rawValue }
}
