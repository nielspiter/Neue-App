import SwiftUI
import SwiftData
import PhotoCore

/// Strecke: das Revier als Ausschnitt mit einem Trittsiegel je Eintrag, das jüngste schwarz, daneben Zahl und Wildarten, dann die Liste und die Aufschlüsselung für die Meldung.
/// Streckenliste teilen (Text gratis, Tabelle mit Premium). Vorlage für die amtliche Meldung, keine Meldung an Behörden.
struct LogView: View {
    let onEntry: (EntryKind) -> Void

    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(MapFocus.self) private var focus
    @Environment(SittingLog.self) private var sittings
    @Environment(NetState.self) private var net: NetState?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: Größe der Seite, nach der sich die Karte richtet.
    @State private var page = CGSize.zero
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @Query(sort: \Revier.created) private var reviere: [Revier]
    /// Nur gesetzt, wenn jemand ein Jahr gewählt hat; sonst gilt immer das laufende Jagdjahr (auch nach dem 1. April bei offener App).
    @State private var pickedYear: Int?
    @State private var filter: Species?
    @State private var revierFilter: UUID?
    @State private var editingHarvest: Harvest?
    @State private var editingSighting: Sighting?
    @State private var editingSitting: Sitting?
    /// Nach dem Wischen einige Sekunden da: Der gelöschte Eintrag lässt sich zurückholen. Beim Löschen im Formular wird weiter gefragt.
    @State private var undo: UndoStep?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var showSightings: Bool { focus.logPart == .sightings }
    private var showSittings: Bool { focus.logPart == .sittings }
    private var currentYear: Int { HuntingYear.startYear(of: ScreenshotSupport.now) }
    private var year: Int { pickedYear ?? currentYear }
    private var logFilter: LogFilter { LogFilter(year: year, species: activeSpecies, revierID: activeRevier?.id) }
    private var yearHarvests: [Harvest] {
        let rule = logFilter
        return harvests.filter { rule.matches(date: $0.date, species: $0.species, revierID: $0.revierID) }
    }
    private var yearSightings: [Sighting] {
        let rule = logFilter
        return sightings.filter { rule.matches(date: $0.date, species: $0.species, revierID: $0.revierID) }
    }
    /// Ansitze haben keine Wildart; gezählt wird der Tag des Beginns.
    private var yearSittings: [Sitting] {
        let range = HuntingYear.range(startYear: year), revier = activeRevier?.id
        return sittings.finished.filter { range.contains($0.start) && (revier == nil || $0.revierID == revier) }
    }
    private var activeSpecies: Species? { showSittings ? nil : filter }
    /// Der Revier-Filter fällt weg, wenn das Revier gelöscht wurde.
    private var activeRevier: Revier? { reviere.first { $0.id == revierFilter } }
    private var isFiltered: Bool { activeSpecies != nil || activeRevier != nil }
    private var years: [Int] {
        let used = harvests.map { HuntingYear.startYear(of: $0.date) } + sightings.map { HuntingYear.startYear(of: $0.date) }
            + sittings.finished.map { HuntingYear.startYear(of: $0.start) }
        return Set(used + [currentYear]).sorted(by: >)
    }
    private var tally: [Tally.Line] { Tally.lines(yearHarvests.map { ($0.species, $0.sex, $0.age) }) }
    private var isEmpty: Bool {
        switch focus.logPart {
        case .harvests: return yearHarvests.isEmpty
        case .sightings: return yearSightings.isEmpty
        case .sittings: return yearSittings.isEmpty
        }
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack {
            List {
                Group {
                    PageHead(title: T("tab.log")) {
                        if focus.logPart == .harvests, !yearHarvests.isEmpty { shareMenu }
                        filterMenu
                    }
                    switcher
                    if !isEmpty { if showSittings { sittingSum } else if !isBold { groundPicture } }
                }
                .logRow()
                if isBold, !isEmpty, !showSittings {
                    boldMap
                    boldSum.logRow()
                }
                if isEmpty {
                    emptySection
                } else if showSittings {
                    sittingRows
                } else if showSightings {
                    if isBold { boldSightingRows } else { sightingRows }
                } else {
                    if isBold { boldHarvestRows } else { harvestRows }
                    summary
                }
                Color.clear.frame(height: TabStrip.reserve).logRow()
            }
            .listStyle(.plain)
            .onGeometryChange(for: CGSize.self) { $0.size } action: { page = $0 }
            .environment(\.defaultMinListRowHeight, 1)
            .scrollContentBackground(.hidden)
            .jkCoversStatusBar()
            .background(AppRecipe.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $editingHarvest) { h in HarvestForm(start: nil, facilityID: nil, editing: h) }
            .fullScreenCover(item: $editingSighting) { s in SightingForm(start: nil, facilityID: nil, editing: s) }
            .sheet(item: $editingSitting) { item in
                SittingSheet(sitting: item) { sittings.correct(item.id, start: $0, end: $1) } onDelete: { sittings.remove(item.id) }
            }
            // Beispieldaten kommen erst nach dem ersten Zeichnen an.
            .onChange(of: harvests.count, initial: true) { _, _ in
                if ScreenshotSupport.open == "editHarvest", editingHarvest == nil { editingHarvest = yearHarvests.first }
                if ScreenshotSupport.open == "logSightings" { focus.logPart = .sightings }
                if ScreenshotSupport.open == "logSittings" { showSampleSittings() }
            }
        }
        .overlay {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                if let undo { undoBar(undo).transition(.opacity) }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.height + 12)
            .ignoresSafeArea(edges: .bottom)
        }
        .onDisappear { undo = nil }
    }

    /// „Überläufer gelöscht“ und der Weg zurück.
    private func undoBar(_ step: UndoStep) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(T("log.deleted", step.name)).jk(15).foregroundStyle(AppRecipe.ink)
                .lineLimit(2).frame(maxWidth: .infinity, alignment: .leading)
            Button {
                Haptics.tap()
                animated {
                    if step.restore() {
                        undo = nil
                    } else {
                        // „Rückgängig“ bleibt stehen, die sechs Sekunden beginnen neu.
                        undo = UndoStep(name: step.name, restore: step.restore)
                        focus.reportNotSaved()
                    }
                }
            } label: {
                Text(T("common.undo")).jk(15, .semibold).foregroundStyle(AppRecipe.ink).lineLimit(1).fixedSize()
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 3)
        .jkCard()
        .task(id: step.id) {
            try? await Task.sleep(for: .seconds(6))
            // Mit VoiceOver bleibt die Zeile stehen, bis man sie genutzt hat oder die Seite verlässt.
            guard !Task.isCancelled, !UIAccessibility.isVoiceOverRunning else { return }
            animated { undo = nil }
        }
    }

    private func animated(_ change: () -> Void) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25), change)
    }

    /// Drei Wörter: Das gewählte ist schwarz und fett. Bei sehr großer Schrift untereinander.
    private var switcher: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 22))
        return layout {
            switchField(T("map.layer.harvests"), .harvests)
            switchField(T("map.layer.sightings"), .sightings)
            switchField(T("log.sittings"), .sittings)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func switchField(_ title: String, _ part: LogPart) -> some View {
        let isOn = focus.logPart == part
        return Button { Haptics.tick(); focus.logPart = part } label: {
            Text(title).jk(17, isOn ? .semibold : .regular).foregroundStyle(isOn ? AppRecipe.ink : AppRecipe.muted)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: Kopfzeile

    private var filterMenu: some View {
        Menu {
            Picker(T("log.year"), selection: Binding(get: { year }, set: { pickedYear = $0 == currentYear ? nil : $0 })) {
                ForEach(years, id: \.self) { Text(HuntingYear.title(startYear: $0)).tag($0) }
            }
            if !showSittings {
                Picker(T("form.species"), selection: $filter) {
                    Text(T("log.allSpecies")).tag(Species?.none)
                    ForEach(usedSpecies) { Text($0.title).tag(Optional($0)) }
                }
            }
            if reviere.count > 1 {
                Picker(T("me.reviere"), selection: Binding(get: { activeRevier?.id }, set: { revierFilter = $0 })) {
                    Text(T("log.allReviere")).tag(UUID?.none)
                    ForEach(reviere) { r in Text(r.name).tag(Optional(r.id)) }
                }
            }
        } label: {
            RoundIcon(symbol: "line.3.horizontal.decrease")
                .overlay(alignment: .topTrailing) {
                    if isFiltered || pickedYear != nil { Circle().fill(AppRecipe.ink).frame(width: 10, height: 10).overlay(Circle().stroke(AppRecipe.page, lineWidth: 2)) }
                }
        }
        .accessibilityLabel(T("log.filter"))
        .accessibilityValue(filterNames.joined(separator: ", "))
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
            RoundIcon(symbol: "square.and.arrow.up")
        }
        .accessibilityLabel(T("log.share"))
    }

    // MARK: Bild

    /// Revier, dessen Umriss oben steht: das gefilterte, sonst das mit den meisten Einträgen.
    private var pictured: Revier? {
        if let activeRevier { return activeRevier }
        let used = Tally.perFacility(showSightings ? yearSightings.map(\.revierID) : yearHarvests.map(\.revierID))
        return reviere.filter { $0.boundary.count >= 3 }.max { (used[$0.id] ?? 0) < (used[$1.id] ?? 0) }
    }

    /// Einträge des Bildes mit Ort; ein Filter nach Wildart nimmt die übrigen Punkte weg.
    private var entries: [(species: Species, count: Int, coord: Coord)] {
        showSightings ? yearSightings.map { ($0.species, $0.count, $0.coord) } : yearHarvests.map { ($0.species, 1, $0.coord) }
    }

    /// Rang der Wildarten im ganzen Jahr (nicht im gefilterten), damit beim Filtern alle zur Wahl stehen.
    private var ranks: [SpeciesCount] {
        var rule = logFilter
        rule.species = nil
        let all: [(Species, Int)] = showSightings
            ? sightings.filter { rule.matches(date: $0.date, species: $0.species, revierID: $0.revierID) }.map { ($0.species, $0.count) }
            : harvests.filter { rule.matches(date: $0.date, species: $0.species, revierID: $0.revierID) }.map { ($0.species, 1) }
        return SpeciesCount.ranked(all)
    }

    /// Wo im Revier etwas erlegt oder gesehen wurde, daneben die Zahl des Jagdjahres und die Wildarten zum Filtern.
    @ViewBuilder private var groundPicture: some View {
        let order = self.ranks, places = self.entries
        let total = places.reduce(0) { $0 + $1.count }
        Group {
            if let pictured, !big {
                // Die Namen der Wildarten stehen immer ganz und gleich groß da: Auf schmalen iPhones und in langen Sprachen gibt das Bild nach,
                // zuletzt stehen sie darunter.
                ViewThatFits(in: .horizontal) {
                    beside(pictured, places, total, order, width: 196)
                    beside(pictured, places, total, order, width: 172)
                    beside(pictured, places, total, order, width: 152)
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top, spacing: 20) {
                            cutout(pictured, places, width: 152)
                            yearSum(total)
                        }
                        VStack(alignment: .leading, spacing: 0) { legend(order) }
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    if let pictured { cutout(pictured, places, width: 196) }
                    VStack(alignment: .leading, spacing: 8) {
                        yearSum(total)
                        VStack(alignment: .leading, spacing: 0) { legend(order) }
                    }
                }
            }
        }
        .padding(.top, 14)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func beside(_ revier: Revier, _ places: [(species: Species, count: Int, coord: Coord)], _ total: Int, _ order: [SpeciesCount], width: CGFloat) -> some View {
        HStack(alignment: .top, spacing: 20) {
            cutout(revier, places, width: width)
            VStack(alignment: .leading, spacing: 8) {
                yearSum(total)
                VStack(alignment: .leading, spacing: 0) { legend(order) }
            }
        }
    }

    private func cutout(_ revier: Revier, _ places: [(species: Species, count: Int, coord: Coord)], width: CGFloat) -> some View {
        let inside = places.filter { Geo.contains(revier.boundary, $0.coord) }
        // Die Liste beginnt mit dem Neuesten: Das jüngste Stück ist der schwarze Punkt.
        let spots: [SpotMark] = inside.enumerated().map { SpotMark(coord: $0.element.coord, species: $0.element.species, isLatest: $0.offset == 0) }
        return VStack(alignment: .leading, spacing: 14) {
            RevierCutout(boundary: revier.boundary, spots: spots).frame(width: width, height: width * 204 / 196)
            MapCredit().frame(width: big ? nil : width, alignment: .leading)
        }
    }

    /// Zahl des Jagdjahres. Gibt keine Breite vor (`idealWidth`): Ob neben dem Bild Platz ist, entscheiden allein die Namen der Wildarten.
    private func yearSum(_ total: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(total)").jk(92, .light).foregroundStyle(AppRecipe.ink)
                    // Läuft nur, wenn sich die Zahl ändert, nicht beim ersten Anzeigen.
                    .contentTransition(reduceMotion ? .identity : .numericText(value: Double(total)))
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: total)
                Text(T(showSightings ? "log.seen" : "log.pieces")).jk(18).foregroundStyle(AppRecipe.ink)
            }
            .lineLimit(1).minimumScaleFactor(0.6)
            .accessibilityElement(children: .combine)
            Text(T("log.year") + " " + HuntingYear.title(startYear: year)).jk(15).foregroundStyle(AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let name = activeRevier?.name { Text(name).jk(13).foregroundStyle(AppRecipe.muted) }
        }
        .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity, alignment: .leading)
    }

    /// Drei häufigste Arten einzeln, der Rest als „Andere“; eine einzelne vierte Art heißt bei ihrem Namen. Tipp filtert, zweiter Tipp zeigt wieder alles.
    @ViewBuilder private func legend(_ ranks: [SpeciesCount]) -> some View {
        let named = ranks.count == 4 ? 4 : 3
        ForEach(ranks.prefix(named)) { item in
            let isOn = filter == item.species
            Button { Haptics.tick(); animated { filter = isOn ? nil : item.species } } label: {
                legendRow(item.species, title: item.species.title, count: item.count)
                    .opacity(filter == nil || isOn ? 1 : 0.45)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isOn ? .isSelected : [])
        }
        let rest = ranks.dropFirst(named).reduce(0) { $0 + $1.count }
        if rest > 0 { legendRow(.sonstige, title: T("log.others"), count: rest) }
    }

    private func legendRow(_ species: Species, title: String, count: Int) -> some View {
        HStack(spacing: 7) {
            TrackIcon(species: species, size: 22)
            Text(title).jk(15).lineLimit(1).minimumScaleFactor(0.75)
            Spacer(minLength: 4)
            Text("\(count)").jk(15, .semibold)
        }
        .foregroundStyle(AppRecipe.ink)
        .frame(minHeight: big ? 44 : 32)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: Neue Gestaltung

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Das ganze Revier als Karte über die volle Breite, solange es eine Grenze gibt.
    @ViewBuilder private var boldMap: some View {
        if let border = pictured?.boundary, border.count >= 3, page.width > 0 {
            let places = self.entries
            let marks = places.map { LogMark.Entry(coord: $0.coord, species: $0.species, count: $0.count) }
            // Ein Filter nach Wildart ändert die Höhe nicht, sonst spränge die Seite.
            let height = LogGround.height(page: page.height, entries: filter == nil ? places.count : 9, isLarge: big)
            BoldLogMap(boundary: border, entries: marks, seat: showSightings ? nil : LogSeat(yearHarvests.first, facilities: facilities),
                       size: CGSize(width: page.width, height: height), isOnline: net?.isOnline != false)
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
        }
    }

    /// „8 Stück, Jagdjahr 2026/27“, darunter die Wildarten zum Filtern.
    private var boldSum: some View {
        let order = self.ranks
        let total = entries.reduce(0) { $0 + $1.count }
        return VStack(alignment: .leading, spacing: 0) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    boldTotal(total)
                    boldPeriod.lineLimit(1).fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    boldTotal(total)
                    boldPeriod.fixedSize(horizontal: false, vertical: true)
                }
            }
            if order.count > 1 {
                if big {
                    VStack(alignment: .leading, spacing: 0) { legend(order) }.padding(.top, 8)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) { ForEach(order) { boldSpecies($0) } }
                    }
                    .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
                    .padding(.vertical, 4)
                }
            } else {
                Color.clear.frame(height: 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func boldTotal(_ total: Int) -> some View {
        Text("\(total) " + T(showSightings ? "log.seen" : "log.pieces")).jk(32, .semibold).foregroundStyle(AppRecipe.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            .contentTransition(reduceMotion ? .identity : .numericText(value: Double(total)))
            .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: total)
            .accessibilityAddTraits(.isHeader)
    }

    private var boldPeriod: some View {
        let parts: [String?] = [T("log.year") + " " + HuntingYear.title(startYear: year), activeRevier?.name]
        return Text(parts.compactMap { $0 }.joined(separator: ", ")).jk(17).foregroundStyle(AppRecipe.muted)
    }

    /// „4 Rehwild“: Tipp filtert, zweiter Tipp zeigt wieder alles.
    private func boldSpecies(_ item: SpeciesCount) -> some View {
        let isOn = filter == item.species
        return Button { Haptics.tick(); animated { filter = isOn ? nil : item.species } } label: {
            HStack(spacing: 5) {
                Text("\(item.count)").jk(16, .semibold)
                Text(item.species.title).jk(16, isOn ? .semibold : .regular)
            }
            .foregroundStyle(AppRecipe.ink)
            .lineLimit(1)
            .fixedSize()
            .opacity(filter == nil || isOn ? 1 : 0.45)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var boldHarvestRows: some View {
        let first = yearHarvests.first?.id
        return ForEach(yearHarvests) { h in
            Button { editingHarvest = h } label: {
                BoldLogRow(species: h.species, title: h.entryTitle, detail: BoldLogRow.detail(date: h.date, seat: seatName(h.facilityID), hunt: h.hunt),
                           weight: h.weightKg.map { T("form.kg", WeightInput.text($0)) }, hasPhoto: h.photo != nil, isLatest: h.id == first)
            }
            .buttonStyle(.plain)
            .overlay(alignment: .top) { if h.id != first { JKLine() } }
            .logRow()
            .swipeActions(allowsFullSwipe: false) { deleteButton { remove(h, name: h.entryTitle, copy: { $0.copy() }) } }
        }
    }

    private var boldSightingRows: some View {
        let first = yearSightings.first?.id
        return ForEach(yearSightings) { s in
            Button { editingSighting = s } label: {
                BoldLogRow(species: s.species, title: T("log.sighting.title", s.count, s.species.title),
                           detail: BoldLogRow.detail(date: s.date, seat: seatName(s.facilityID)), isLatest: s.id == first)
            }
            .buttonStyle(.plain)
            .overlay(alignment: .top) { if s.id != first { JKLine() } }
            .logRow()
            .swipeActions(allowsFullSwipe: false) { deleteButton { remove(s, name: T("log.sighting.title", s.count, s.species.title), copy: { $0.copy() }) } }
        }
    }

    // MARK: Leer

    private var emptySection: some View {
        let filtered = isFiltered || pickedYear != nil
        return VStack(alignment: .leading, spacing: 8) {
            // Umriss mit Plätzen: Hier liegen später die Stücke mit ihrem Zeichen. Ohne eigenes Revier ein Beispiel, das auch so heißt.
            GroundOutline(boundary: pictured?.boundary ?? SampleGround.boundary, places: filtered ? .none : showSittings ? .seats : .species)
                .frame(width: filtered ? 190 : 250, height: filtered ? 195 : 256)
                .overlay { if pictured == nil { Text(T("map.example")).jk(15).foregroundStyle(AppRecipe.muted) } }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 14)
            Text(T(filtered ? "log.none.title" : showSittings ? "log.sittings" : "log.empty.title")).jk(26, .semibold).foregroundStyle(AppRecipe.ink)
            Text(filtered ? periodLine : T(showSittings ? "log.sittings.empty" : "log.empty.message")).jk(16).foregroundStyle(AppRecipe.muted)
            if filtered {
                Button(T("log.filter.reset")) {
                    filter = nil
                    revierFilter = nil
                    pickedYear = nil
                }
                .buttonStyle(.jkQuiet)
                .padding(.top, 10)
            } else if showSittings {
                Button(T("log.sittings.open")) { focus.tab = "map" }.buttonStyle(.jkPrimary).padding(.top, 10)
            } else {
                Button(T(showSightings ? "log.first.sighting" : "log.first.harvest")) { onEntry(showSightings ? .sighting : .harvest) }
                    .buttonStyle(.jkPrimary)
                    .padding(.top, 10)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 20)
        .logRow()
    }

    // MARK: Zusammenfassung

    /// „Jagdjahr 2026/27 · 1. April – 31. März“, dazu die gesetzten Filter.
    private var periodLine: String {
        ([T("log.period", HuntingYear.title(startYear: year))] + filterNames).joined(separator: " · ")
    }

    private var filterNames: [String] { [activeSpecies?.title, activeRevier?.name].compactMap { $0 } }

    /// Aufschlüsselung nach Geschlecht und Alter, wie sie in der Meldung steht: Name links, Zahl rechts.
    private var summary: some View {
        Group {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("log.breakdown")).jk(20, .semibold).foregroundStyle(AppRecipe.ink).accessibilityAddTraits(.isHeader)
                Text(periodLine).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 28).padding(.bottom, 8)
            .logRow()
            ForEach(SpeciesCount.ranked(tally.map { ($0.species, $0.count) })) { group in
                speciesBlock(group).padding(.vertical, 10).ruled().logRow()
            }
        }
    }

    private func speciesBlock(_ item: SpeciesCount) -> some View {
        let lines = tally.filter { $0.species == item.species }
        // Bei nur einer Zeile, die nichts Neues sagt („Feldhase, offen“), genügt die Wildart.
        let showsLines = lines.count > 1 || lines.first.map { $0.sex != .unknown || $0.age != .unknown } == true
        return VStack(alignment: .leading, spacing: 3) {
            countRow(item.species.title, item.count).jk(16, .semibold).foregroundStyle(AppRecipe.ink)
            if showsLines {
                ForEach(lines) { line in countRow(GameName.label(line.species, line.sex, line.age), line.count).jk(15).foregroundStyle(AppRecipe.muted) }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func countRow(_ title: String, _ count: Int) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
            Spacer()
            Text("\(count)").monospacedDigit()
        }
    }

    // MARK: Listen

    private var harvestRows: some View {
        ForEach(yearHarvests) { h in
            Button { editingHarvest = h } label: {
                LogRow(date: h.date, title: h.entryTitle, detail: Self.detail(seat: seatName(h.facilityID), hunt: h.hunt, date: h.date), weight: h.weightKg.map { T("form.kg", WeightInput.text($0)) },
                       wind: h.wind, hasPhoto: h.photo != nil)
            }
            .buttonStyle(.plain)
            .ruled()
            .logRow()
            .swipeActions(allowsFullSwipe: false) { deleteButton { remove(h, name: h.entryTitle, copy: { $0.copy() }) } }
        }
    }

    private var sightingRows: some View {
        ForEach(yearSightings) { s in
            Button { editingSighting = s } label: {
                LogRow(date: s.date, title: T("log.sighting.title", s.count, s.species.title), detail: Self.detail(seat: seatName(s.facilityID), date: s.date))
            }
            .buttonStyle(.plain)
            .ruled()
            .logRow()
            .swipeActions(allowsFullSwipe: false) { deleteButton { remove(s, name: T("log.sighting.title", s.count, s.species.title), copy: { $0.copy() }) } }
        }
    }

    /// Zeit draußen im Jagdjahr. Ein Bild gibt es dazu nicht.
    private var sittingSum: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(yearSittings.reduce(0) { $0 + $1.duration(now: $1.start) }.hoursMinutes).jk(44, .light).foregroundStyle(AppRecipe.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(([T("log.year") + " " + HuntingYear.title(startYear: year)] + filterNames).joined(separator: ", ")).jk(15).foregroundStyle(AppRecipe.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 14)
        .padding(.bottom, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var sittingRows: some View {
        ForEach(yearSittings) { s in
            Button { editingSitting = s } label: {
                LogRow(date: s.start, title: s.seatName, detail: s.span, weight: s.duration(now: s.start).hoursMinutes)
            }
            .buttonStyle(.plain)
            .ruled()
            .logRow()
            .swipeActions(allowsFullSwipe: false) { deleteButton { remove(s) } }
        }
    }

    /// Nur für Bildschirmfotos: drei beendete Ansitze an den Beispiel-Sitzen. Gespeichert wird dabei nichts.
    private func showSampleSittings() {
        focus.logPart = .sittings
        guard ScreenshotSupport.isShot, sittings.finished.isEmpty else { return }
        for (i, f) in facilities.filter(\.kind.isSeat).prefix(3).enumerated().reversed() {
            let start = ScreenshotSupport.now.addingTimeInterval(-Double(i * 3 + 1) * 86_400 - 9_000)
            sittings.begin(seatID: f.id, name: f.name, revierID: f.revierID, at: start)
            sittings.finish(at: start.addingTimeInterval(Double(95 + i * 25) * 60))
        }
    }

    /// „Eichenkanzel, 16:31“, ohne Sitz nur die Uhrzeit. Die Jagdart steht nur dabei, wenn es kein Ansitz war: „Drückjagd, 11:20“.
    static func detail(seat: String?, hunt: HuntType = .stand, date: Date) -> String {
        [seat, hunt == .stand ? nil : hunt.title, date.clock].compactMap { $0 }.joined(separator: ", ")
    }

    private func deleteButton(action: @escaping () -> Void) -> some View {
        Button(action: action) { Label(T("common.delete"), systemImage: "trash") }.tint(AppRecipe.bad)
    }

    /// `copy`: gleicher Eintrag außerhalb der Datenbank. „Rückgängig“ setzt davon eine frische Abschrift ein, damit es auch ein zweites Mal geht.
    private func remove<Entry: PersistentModel>(_ item: Entry, name: @autoclosure () -> String, copy: @escaping (Entry) -> Entry) {
        // Zweiter Tipp, während die Zeile noch verschwindet: Einen gelöschten Eintrag zu lesen, bräche die App ab.
        guard !item.isGone else { return }
        let kept = copy(item), title = name()
        animated {
            context.delete(item)
            guard context.saveOrRestore() else { focus.reportNotSaved(); return }
            undo = UndoStep(name: title) {
                context.insert(copy(kept))
                return context.saveOrRestore()
            }
        }
    }

    private func remove(_ sitting: Sitting) {
        animated {
            sittings.remove(sitting.id)
            undo = UndoStep(name: sitting.seatName + ", " + sitting.start.shortDay) { sittings.merge([sitting]).added > 0 }
        }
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

/// Ein eben gelöschter Eintrag und wie er zurückkommt.
private struct UndoStep: Identifiable {
    let id = UUID()
    let name: String
    /// `false`: ließ sich nicht sichern.
    let restore: () -> Bool
}

private extension View {
    /// Zeile ohne Kasten auf dem Grund der App, Rand wie auf allen Seiten.
    func logRow() -> some View {
        listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            .listRowSeparator(.hidden)
    }

    /// Feine Linie über der Zeile, über die ganze Breite.
    func ruled() -> some View { overlay(alignment: .top) { JKLine() } }
}

/// Zeile der Strecke: Tag, Name mit Sitz und Uhrzeit, rechts Gewicht und der Wind von damals. Bei sehr großer Schrift untereinander.
private struct LogRow: View {
    let date: Date
    let title: String
    let detail: String
    var weight: String?
    var wind: WindDir?
    var hasPhoto = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        layout {
            let isToday = Calendar.current.isDate(date, inSameDayAs: ScreenshotSupport.now)
            Text(isToday ? T("sit.day.today") : date.shortDay).jk(17, isToday ? .semibold : .regular)
                .foregroundStyle(isToday ? AppRecipe.ink : AppRecipe.muted)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: big ? nil : 76, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(title).jk(17, .semibold).foregroundStyle(AppRecipe.ink)
                    if hasPhoto {
                        Image(systemName: "photo").jk(12).foregroundStyle(AppRecipe.muted).accessibilityLabel(T("form.photo.label"))
                    }
                }
                Text(detail).jk(15).foregroundStyle(AppRecipe.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            if !big { Spacer(minLength: 0) }
            VStack(alignment: big ? .leading : .trailing, spacing: 1) {
                if let weight { Text(weight).jk(17).monospacedDigit().foregroundStyle(AppRecipe.ink) }
                if let wind {
                    Text(T("map.wind", wind.title)).jk(15).foregroundStyle(AppRecipe.muted)
                        .accessibilityLabel(WindText.spoken(wind, nil))
                }
            }
            .fixedSize()
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Welche Einträge die Strecke zeigt: Jagdjahr, dazu auf Wunsch Wildart und Revier.
struct LogFilter: Equatable {
    var year: Int
    var species: Species?
    var revierID: UUID?

    func matches(date: Date, species entry: Species, revierID entryRevier: UUID?, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard HuntingYear.range(startYear: year, calendar: calendar).contains(date) else { return false }
        if let species, species != entry { return false }
        if let revierID, revierID != entryRevier { return false }
        return true
    }
}

struct SpeciesCount: Identifiable, Equatable {
    var species: Species
    var count: Int
    var id: String { species.rawValue }

    /// Häufigste Art zuerst; bei Gleichstand in der festen Reihenfolge der Wildarten, damit die Farben nicht springen.
    static func ranked(_ items: [(Species, Int)]) -> [SpeciesCount] {
        let sums = items.reduce(into: [Species: Int]()) { $0[$1.0, default: 0] += $1.1 }
        let order = Species.allCases
        return sums.map { SpeciesCount(species: $0.key, count: $0.value) }.sorted {
            if $0.count != $1.count { return $0.count > $1.count }
            return (order.firstIndex(of: $0.species) ?? 0) < (order.firstIndex(of: $1.species) ?? 0)
        }
    }
}
