import SwiftUI
import SwiftData
import PhotoCore

/// Strecke (Entwürfe v3 Platz 1 „Große Zahlen“, heller Stil): Jagdjahr, Umschalter Abschüsse/Sichtungen, Balken je Wildart, Liste nach Monaten,
/// Streckenliste teilen (Text gratis, CSV mit Premium). Vorlage für die amtliche Meldung, keine Meldung an Behörden.
struct LogView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Query(sort: \Harvest.date, order: .reverse) private var harvests: [Harvest]
    @Query(sort: \Sighting.date, order: .reverse) private var sightings: [Sighting]
    @Query(sort: \Facility.name) private var facilities: [Facility]
    @State private var showSightings = false
    @State private var year = HuntingYear.startYear(of: Date())
    @State private var filter: Species?
    @State private var editingHarvest: Harvest?

    private var yearRange: Range<Date> { HuntingYear.range(startYear: year) }
    private var yearHarvests: [Harvest] { harvests.filter { yearRange.contains($0.date) && (filter == nil || $0.species == filter) } }
    private var yearSightings: [Sighting] { sightings.filter { yearRange.contains($0.date) && (filter == nil || $0.species == filter) } }
    private var years: [Int] {
        let all = Set(harvests.map { HuntingYear.startYear(of: $0.date) } + sightings.map { HuntingYear.startYear(of: $0.date) } + [HuntingYear.startYear(of: Date())])
        return all.sorted(by: >)
    }
    private var tally: [Tally.Line] { Tally.lines(yearHarvests.map { ($0.species, $0.sex, $0.age) }) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("", selection: $showSightings) {
                        Text(T("log.harvests.count", yearHarvests.count)).tag(false)
                        Text(T("log.sightings.count", yearSightings.reduce(0) { $0 + $1.count })).tag(true)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
                if !showSightings, !yearHarvests.isEmpty { summary }
                if showSightings { sightingRows } else { harvestRows }
                if (showSightings ? yearSightings.isEmpty : yearHarvests.isEmpty) {
                    Section {
                        JKHint(title: T("log.empty.title"), message: T("log.empty.message"))
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle(T("tab.log"))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker(T("log.year"), selection: $year) {
                            ForEach(years, id: \.self) { Text(HuntingYear.title(startYear: $0)).tag($0) }
                        }
                    } label: { Label(HuntingYear.title(startYear: year), systemImage: "calendar") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(T("log.allSpecies")) { filter = nil }
                        ForEach(Species.allCases.filter { s in harvests.contains { $0.species == s } || sightings.contains { $0.species == s } }) { s in
                            Button(s.title) { filter = s }
                        }
                    } label: { Label(filter?.title ?? T("log.allSpecies"), systemImage: "line.3.horizontal.decrease.circle") }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !showSightings, !yearHarvests.isEmpty { shareBar }
            }
            .sheet(item: $editingHarvest) { h in HarvestForm(start: nil, facilityID: nil, editing: h) }
        }
    }

    // MARK: Zusammenfassung

    private var summary: some View {
        let perSpecies = Dictionary(grouping: yearHarvests, by: \.species)
            .map { SpeciesCount(species: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
        let maxCount = perSpecies.first?.count ?? 1
        return Section {
            // Entwürfe v3 Platz 1 „Strecke · Große Zahlen“ im hellen Stil: Stückzahl groß und leicht, darunter je Wildart ein feiner
            // Balken mit der Aufschlüsselung nach Geschlecht und Altersklasse (Vorlage für die Meldung, Verbesserung aus der Bewertung).
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(yearHarvests.count)").font(JKFont.display(56)).monospacedDigit()
                    Text(T("log.pieces")).jkRole(.bodyStrong).foregroundStyle(.secondary)
                }
                ForEach(perSpecies) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(item.species.title).jkRole(.bodyStrong)
                            Spacer()
                            Text("\(item.count)").jkRole(.bodyStrong).monospacedDigit()
                        }
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color(uiColor: .tertiarySystemFill))
                                Capsule().fill(AppRecipe.signal).frame(width: max(8, g.size.width * CGFloat(item.count) / CGFloat(maxCount)))
                            }
                        }
                        .frame(height: 8)
                        .accessibilityHidden(true)
                        // Runde 3, Nr. 3: Aufschlüsselung als kleine Zählfelder (weidmännischer Name + Zahl) statt grauem Fließtext.
                        FlowLayout(spacing: 6) {
                            ForEach(tally.filter { $0.species == item.species }) { line in
                                HStack(spacing: 6) {
                                    Text(countLabel(line)).jkRole(.note)
                                    Text("\(line.count)").jkRole(.note).fontWeight(.semibold).monospacedDigit()
                                }
                                .padding(.horizontal, 10).padding(.vertical, 5)
                                .overlay(Capsule().strokeBorder(Color(uiColor: .separator), lineWidth: 0.75))
                            }
                        }
                        .accessibilityLabel(breakdown(item.species))
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.vertical, 6)
        } footer: {
            Text(T("log.year.footer", HuntingYear.title(startYear: year)))
        }
    }

    /// Name für ein Zählfeld: weidmännischer Name, dazu die Altersklasse, wenn der Name sie nicht schon enthält („Rehbock, Jährling“).
    private func countLabel(_ line: Tally.Line) -> String {
        let name = GameName.name(line.species, line.sex, line.age)
        let age = line.age.title(for: line.species)
        // Nur Jährling/mehrjährig ergänzen; Jungwild hat eigene Namen („Rehkitz“, „Frischling“) – sonst stünde es doppelt.
        guard [.yearling, .adult].contains(line.age), !name.localizedCaseInsensitiveContains(age) else { return name }
        return "\(name), \(age)"
    }

    /// „männl. Jährling 2 · weibl. Kitz 1“ für eine Wildart, aus der Streckenliste.
    private func breakdown(_ species: Species) -> String {
        tally.filter { $0.species == species }
            .map { [$0.sex.title, $0.age == .unknown ? nil : $0.age.title(for: species), "\($0.count)"].compactMap { $0 }.joined(separator: " ") }
            .joined(separator: " · ")
    }

    // MARK: Listen

    private var harvestRows: some View {
        ForEach(monthGroups(yearHarvests.map(\.date)), id: \.self) { month in
            Section(month.formatted(.dateTime.month(.wide).year().locale(LanguageChoice.locale))) {
                ForEach(yearHarvests.filter { Calendar.current.isDate($0.date, equalTo: month, toGranularity: .month) }) { h in
                    Button { editingHarvest = h } label: {
                        row(date: h.date, title: h.displayName,
                            // Altersklasse nur, wenn der weidmännische Name sie nicht schon nennt (v5-Nachbau: „Überläufer“ stand doppelt).
                            detail: [h.age == .unknown || h.displayName.localizedCaseInsensitiveContains(h.age.title(for: h.species))
                                        ? nil : h.age.title(for: h.species),
                                     h.weightKg.map { T("form.kg", $0.oneDecimal) },
                                     seatName(h.facilityID)].compactMap { $0 }.joined(separator: " · "),
                            tag: h.hunt.title)
                    }
                    .foregroundStyle(.primary)
                }
                .onDelete { idx in
                    let items = yearHarvests.filter { Calendar.current.isDate($0.date, equalTo: month, toGranularity: .month) }
                    idx.forEach { context.delete(items[$0]) }
                    try? context.save()
                }
            }
        }
    }

    private var sightingRows: some View {
        ForEach(monthGroups(yearSightings.map(\.date)), id: \.self) { month in
            Section(month.formatted(.dateTime.month(.wide).year().locale(LanguageChoice.locale))) {
                ForEach(yearSightings.filter { Calendar.current.isDate($0.date, equalTo: month, toGranularity: .month) }) { s in
                    row(date: s.date, title: T("log.sighting.title", s.count, s.species.title),
                        detail: [s.date.clock, seatName(s.facilityID)].compactMap { $0 }.joined(separator: " · "), tag: nil)
                }
                .onDelete { idx in
                    let items = yearSightings.filter { Calendar.current.isDate($0.date, equalTo: month, toGranularity: .month) }
                    idx.forEach { context.delete(items[$0]) }
                    try? context.save()
                }
            }
        }
    }

    private func row(date: Date, title: String, detail: String, tag: String?) -> some View {
        HStack(spacing: PremiumMetrics.row) {
            VStack(spacing: 0) {
                Text(date.formatted(.dateTime.day(.twoDigits).locale(LanguageChoice.locale))).font(JKFont.heading(22)).monospacedDigit()
                Text(date.formatted(.dateTime.month(.abbreviated).locale(LanguageChoice.locale))).jkRole(.note).foregroundStyle(.secondary)
            }
            .frame(width: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).jkRole(.bodyStrong)
                if !detail.isEmpty { Text(detail).jkRole(.note).foregroundStyle(.secondary) }
            }
            Spacer()
            if let tag {
                Text(tag).jkRole(.note).foregroundStyle(.secondary)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Color(uiColor: .tertiarySystemFill), in: Capsule())
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func monthGroups(_ dates: [Date]) -> [Date] {
        let cal = Calendar.current
        let months = Set(dates.compactMap { cal.date(from: cal.dateComponents([.year, .month], from: $0)) })
        return months.sorted(by: >)
    }

    private func seatName(_ id: UUID?) -> String? {
        id.flatMap { id in facilities.first { $0.id == id }?.name }
    }

    // MARK: Teilen

    private var listTitle: String { T("log.share.title", HuntingYear.title(startYear: year)) }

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

    private var shareBar: some View {
        HStack(spacing: PremiumMetrics.tight) {
            ShareLink(item: shareText) {
                Label(T("log.share"), systemImage: "square.and.arrow.up").lineLimit(1).minimumScaleFactor(0.8).frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            if core.purchases.hasAccess {
                ShareLink(item: Tally.csv(title: listTitle, lines: tally)) { Text(T("log.csv")).lineLimit(1) }
                    .buttonStyle(.secondary)
                    .fixedSize()
            } else {
                Button { core.isPaywallPresented = true } label: { Label(T("log.csv"), systemImage: "lock").lineLimit(1) }
                    .buttonStyle(.secondary)
                    .fixedSize()
            }
        }
        .padding(.horizontal, PremiumMetrics.outer)
        .padding(.top, PremiumMetrics.tight)
        // Abstand nach unten, damit der runde Plus-Knopf der Menüleiste die Knöpfe nicht überdeckt (v5-Nachbau).
        .padding(.bottom, PremiumMetrics.tight + 22)
        .background(.bar)
    }
}

struct SpeciesCount: Identifiable {
    var species: Species
    var count: Int
    var id: String { species.rawValue }
}
