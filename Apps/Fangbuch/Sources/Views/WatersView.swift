import SwiftUI
import SwiftData
import MapKit
import PhotoCore

/// Reiter „Gewässer“: Groß steht der Name da, darunter hängt der längste selbst gemessene Fisch von dort am Lineal. Jedes
/// Gewässer steht nur einmal da: Als Zeile folgen nur die ohne gemessenen Fisch. Ohne Karte und ohne Standort. Antippen zeigt die Fänge dort.
struct WatersView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var opened: WaterStat?
    let onScan: () -> Void

    private var stats: [WaterStat] { CatchInsights.waterStats(catches) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    FangTabTitle(text: T("tab.waters"), onScan: onScan)
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.bottom, 14)
                    if stats.isEmpty {
                        EmptyTape(title: T("waters.empty.title"), message: T("waters.empty.body"), actionTitle: T("scan.button"), action: onScan)
                    } else {
                        let longest = Dictionary(uniqueKeysWithValues: stats.map { ($0.id, WaterStat.longest(catches, at: $0.id)) })
                        let fish = stats.compactMap { stat in (longest[stat.id] ?? nil).map { shelfItem(stat, $0) } }
                        let rest = stats.filter { (longest[$0.id] ?? nil) == nil }
                        if !fish.isEmpty {
                            HangingShelves(items: fish) { id in opened = stats.first { $0.id == id } }.padding(.bottom, 14)
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(rest) { stat in
                                Button { opened = stat } label: { WaterRow(stat: stat) }
                                    .buttonStyle(.plain)
                            }
                            Text(T("waters.footer"))
                                .font(FangStyle.font(13))
                                .foregroundStyle(FangStyle.sub)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 16)
                        }
                        .padding(.horizontal, FangStyle.gutter)
                    }
                }
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .fangBackground()
            .fangTopBar(line: false)
            .navigationTitle(T("tab.waters"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $opened) { stat in WaterCatchesView(stat: stat) }
        }
    }

    /// Über dem Fisch steht das Gewässer, darunter die Zahl der Fänge und „Längster: Hecht, 78 cm“.
    private func shelfItem(_ stat: WaterStat, _ item: Catch) -> ShelfItem {
        let count = T("records.bait.count", stat.count)
        return ShelfItem(id: stat.id, picture: .of(item), info: item.shownLength, name: stat.name,
                         count: count,
                         detail: T("waters.longest", CatchTable.list(item.displaySpecies, item.lengthLabel.text)),
                         spoken: CatchTable.list(stat.name, T("waters.longest", item.displaySpecies), item.lengthLabel.text, count))
    }
}

/// Ein Gewässer ohne gemessenen Fisch als Zeile: Name, Arten, Köder, Zahl der Fänge.
private struct WaterRow: View {
    let stat: WaterStat

    var body: some View {
        FangRow(title: stat.name, detail: WaterStat.detail(stat)) {
            FangValue(text: T("records.bait.count", stat.count))
        }
        .accessibilityElement(children: .combine)
    }
}

/// Fänge an einem Gewässer als Fangliste, neueste zuerst.
struct WaterCatchesView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var opened: Catch?
    let stat: WaterStat

    private var items: [Catch] {
        catches.filter { CatchInsights.speciesKey($0.water) == stat.id }
    }

    /// „7. Juni, Gummifisch, zurück“: Das Gewässer steht schon oben.
    private func rowDetail(_ item: Catch) -> String {
        CatchTable.list(CatchTable.dayText(item.date), CatchTable.subline(bait: item.bait, released: item.released))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(WaterStat.detail(stat))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.vertical, 14)
                Rectangle().fill(FangStyle.hairline).frame(height: 1).padding(.horizontal, FangStyle.gutter)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(items) { item in
                        Button { opened = item } label: { CatchRow(item: item, detail: rowDetail(item)) }
                            .buttonStyle(.plain)
                    }
                    guide.padding(.top, 28)
                }
                .padding(.horizontal, FangStyle.gutter)
            }
            .padding(.bottom, 24)
        }
        .fangBackground()
        .fangSubpage(stat.name)
        .navigationDestination(item: $opened) { item in CatchDetailView(item: item) }
    }
}

extension WaterCatchesView {
    /// Köder je Art an diesem Gewässer (wie „BiteGuide“ beim Marktführer, aber aus den eigenen Fängen) und Route in Karten.
    @ViewBuilder
    var guide: some View {
        let baits = WaterGuide.baits(items)
        VStack(alignment: .leading, spacing: 8) {
            FangLabel(T("waters.baits"), ruled: true)
            if baits.isEmpty {
                Text(T("waters.baits.none"))
                    .font(FangStyle.text(.body))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(baits, id: \.species) { entry in
                    Text(T("waters.baits.row", entry.species, entry.bait.title, entry.count))
                        .font(FangStyle.text(.body))
                        .foregroundStyle(FangStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let center = WaterGuide.center(items) {
                Button {
                    let item = MKMapItem(placemark: MKPlacemark(coordinate: center))
                    item.name = stat.name
                    item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDefault])
                } label: {
                    Text(T("waters.route"))
                }
                .buttonStyle(FangOutlineButtonStyle())
                .padding(.top, 4)
                Text(T("waters.route.hint"))
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.bottom, 20)
    }
}

/// Köder je Art und ungefährer Ort eines Gewässers aus den eigenen Fängen (reine Logik, getestet).
enum WaterGuide {
    struct Entry: Equatable {
        let species: String
        let bait: Bait
        let count: Int
    }

    /// Je bestätigter Art mit mindestens zwei Fängen der meist benutzte Köder (nie „Sonstiges“), häufigste Art zuerst.
    static func baits(_ catches: [Catch]) -> [Entry] {
        let groups = Dictionary(grouping: catches.filter { $0.speciesConfirmed && $0.bait != .other }) {
            CatchInsights.speciesKey($0.speciesName)
        }
        return groups.compactMap { _, group -> (Entry, Int)? in
            guard group.count >= 2, let name = group.first?.speciesName else { return nil }
            let counts = Dictionary(group.map { ($0.bait, 1) }, uniquingKeysWith: +)
            guard let best = counts.max(by: { $0.value == $1.value ? $0.key.rawValue > $1.key.rawValue : $0.value < $1.value })
            else { return nil }
            return (Entry(species: name, bait: best.key, count: best.value), group.count)
        }
        .sorted { $0.1 == $1.1 ? $0.0.species < $1.0.species : $0.1 > $1.1 }
        .map(\.0)
    }

    /// Mittelpunkt der gespeicherten (gerundeten) Fangorte, `nil` ohne Ort.
    static func center(_ catches: [Catch]) -> CLLocationCoordinate2D? {
        let points = catches.compactMap { item -> (Double, Double)? in
            guard let lat = item.latitude, let lon = item.longitude else { return nil }
            return (lat, lon)
        }
        guard !points.isEmpty else { return nil }
        let n = Double(points.count)
        return CLLocationCoordinate2D(latitude: points.map(\.0).reduce(0, +) / n, longitude: points.map(\.1).reduce(0, +) / n)
    }
}

/// Auswertung je Gewässer (reine Logik, getestet).
struct WaterStat: Identifiable, Hashable {
    /// Vergleichsschlüssel des Namens (Groß/Klein und Akzente egal).
    let id: String
    let name: String
    let count: Int
    let speciesCount: Int
    let bestBait: Bait?
    let lastDate: Date

    /// „5 Arten, meist Gummifisch“ (ohne besten Köder nur die Arten).
    static func detail(_ stat: WaterStat) -> String {
        guard let bait = stat.bestBait else { return T("waters.row.species", stat.speciesCount) }
        return T("waters.row.sub", stat.speciesCount, bait.title)
    }

    /// Längster selbst gemessener Fang mit bestätigter Art an einem Gewässer, sonst `nil` (reine Logik, getestet).
    static func longest(_ catches: [Catch], at id: String) -> Catch? {
        catches.filter { CatchInsights.speciesKey($0.water) == id && $0.countsAsRecord && $0.lengthCm > 0 }
            .max { $0.lengthCm < $1.lengthCm }
    }
}

extension CatchInsights {
    /// Eigene Gewässer mit Fängen, zuletzt beangeltes zuerst. Fänge ohne Gewässer zählen nicht.
    /// Art zählt nur bestätigt; bester Köder erst ab zwei Fängen am Gewässer und nie „Sonstiges“.
    static func waterStats(_ catches: [Catch]) -> [WaterStat] {
        let named = catches.filter { !speciesKey($0.water).isEmpty }
        let groups = Dictionary(grouping: named) { speciesKey($0.water) }
        return groups.compactMap { key, group -> WaterStat? in
            guard let newest = group.max(by: { $0.date < $1.date }) else { return nil }
            let species = Set(group.filter(\.speciesConfirmed).map { speciesKey($0.speciesName) })
            let baits = Dictionary(group.filter { $0.bait != .other }.map { ($0.bait, 1) }, uniquingKeysWith: +)
            let best = group.count >= 2
                ? baits.max { $0.value == $1.value ? $0.key.rawValue > $1.key.rawValue : $0.value < $1.value }?.key
                : nil
            return WaterStat(id: key, name: newest.water.trimmingCharacters(in: .whitespaces), count: group.count,
                             speciesCount: species.count, bestBait: best, lastDate: newest.date)
        }
        .sorted { $0.lastDate == $1.lastDate ? $0.name < $1.name : $0.lastDate > $1.lastDate }
    }
}
