import SwiftUI
import SwiftData
import MapKit
import PhotoCore

/// Reiter „Gewässer“: je Gewässer eine Zeile mit dem Fisch, den du dort am häufigsten fängst, Arten und bestem Köder, rechts die Zahl der
/// Fänge. Ohne Karte und ohne Standort. Antippen zeigt die Fänge dort.
struct WatersView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    let onScan: () -> Void

    private var stats: [WaterStat] { CatchInsights.waterStats(catches) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    FangTitle(text: T("tab.waters"), size: 22)
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.bottom, stats.isEmpty ? 18 : 10)
                    if stats.isEmpty {
                        EmptyTape(title: T("waters.empty.title"), message: T("waters.empty.body"),
                                  actionTitle: catches.isEmpty ? T("scan.button") : nil, action: onScan)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(stats) { stat in
                                NavigationLink { WaterCatchesView(stat: stat) } label: { row(stat) }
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
                .padding(.bottom, FangStyle.dockOverhang + 24)
            }
            .fangBackground()
            .fangTopBar(line: false)
            .navigationTitle(T("tab.waters"))
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func row(_ stat: WaterStat) -> some View {
        WaterRow(stat: stat, species: WaterStat.commonSpecies(catches.filter { CatchInsights.speciesKey($0.water) == stat.id }))
    }
}

/// Ein Gewässer als Zeile.
private struct WaterRow: View {
    let stat: WaterStat
    let species: FishSpecies
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 12) {
            if !typeSize.isAccessibilitySize { FishThumb(picture: .drawing(.of(species))) }
            FangRow(title: stat.name, detail: WaterStat.detail(stat), ruled: false) {
                FangValue(text: T("records.bait.count", stat.count))
            }
        }
        .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
        .contentShape(Rectangle())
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
                FangTitle(text: stat.name, subtitle: WaterStat.detail(stat), size: 22)
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                MeasureTape(top: TapeMath.standard)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(items) { item in
                        Button { opened = item } label: { CatchRow(item: item, detail: rowDetail(item), showsLine: true) }
                            .buttonStyle(.plain)
                    }
                    guide.padding(.top, 28)
                }
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 8)
            }
            .padding(.bottom, FangStyle.dockOverhang + 24)
        }
        .fangBackground()
        .fangTopBar()
        .navigationTitle(stat.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        // Der Name steht groß auf der Seite, in der Leiste stünde er doppelt.
        .toolbar { ToolbarItem(placement: .principal) { Text(verbatim: "") } }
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
struct WaterStat: Identifiable, Equatable {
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

    /// Häufigste Art dort, bei Gleichstand die zuletzt gefangene.
    static func commonSpecies(_ catches: [Catch]) -> FishSpecies {
        let groups = Dictionary(grouping: catches) { $0.fishSpecies }
        let best = groups.max { a, b in
            if a.value.count != b.value.count { return a.value.count < b.value.count }
            return (a.value.map(\.date).max() ?? .distantPast) < (b.value.map(\.date).max() ?? .distantPast)
        }
        return best?.key ?? .other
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
