import SwiftUI
import SwiftData
import MapKit
import PhotoCore

/// Reiter „Gewässer“: Jedes Gewässer ist eine Zeile mit großem Namen, daneben Zahl der Fänge und Tag des letzten. Darunter trägt das
/// neueste eigene Foto die Zeile; ohne Foto liegt dort klein der längste selbst gemessene Fisch am Lineal, alle im selben Maßstab. Ab vier
/// Gewässern stehen Foto oder Fisch klein neben dem Namen. Ohne eigene Standortabfrage. Antippen zeigt die Fänge dort.
/// Haben Fänge einen Ort, führt oben ein Knopf zur eigenen Karte (`SpotMapView`).
struct WatersView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var opened: WaterStat?
    @State private var showsMap = false
    let onScan: () -> Void

    /// Punkte je Zentimeter, für alle Zeilen gleich: Der längste Fisch wird höchstens 170 Punkte lang.
    private static func scale(_ rows: [WaterLine]) -> CGFloat {
        min(170 / CGFloat(max(rows.compactMap { $0.longest?.lengthCm }.max() ?? 1, 1)), 2)
    }

    var body: some View {
        let rows = CatchInsights.waterStats(catches).map {
            WaterLine(stat: $0, longest: WaterStat.longest(catches, at: $0.id), pictured: WaterStat.newestPhoto(catches, at: $0.id))
        }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    FangTabTitle(text: T("tab.waters"), onScan: onScan)
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.bottom, 14)
                    if !CatchSpot.all(catches).isEmpty {
                        Button { showsMap = true } label: {
                            Label(T("map.button"), systemImage: "map")
                        }
                        .buttonStyle(FangOutlineButtonStyle())
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.bottom, 8)
                    }
                    if rows.isEmpty {
                        EmptyTape(title: T("waters.empty.title"), message: T("waters.empty.body"), actionTitle: T("scan.button"), action: onScan)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(rows) { row in
                                Button { opened = row.stat } label: { WaterRow(row: row, scale: Self.scale(rows), isCompact: rows.count > 3) }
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
            .navigationDestination(isPresented: $showsMap) { SpotMapView() }
        }
    }
}

/// Was eine Zeile zeigt.
private struct WaterLine: Identifiable {
    let stat: WaterStat
    let longest: Catch?
    let pictured: Catch?
    var id: String { stat.id }
}

/// Ein Gewässer als Zeile. Bei großer Schrift nur Worte, damit jeder Name im ersten Bild steht.
private struct WaterRow: View {
    let row: WaterLine
    let scale: CGFloat
    let isCompact: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    private var count: String { T("records.bait.count", row.stat.count) }
    private var last: String { T("waters.last", CatchTable.shortDay(row.stat.lastDate, calendar: row.stat.clock)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if typeSize.isAccessibilitySize {
                name(24)
                quiet(CatchTable.list(count, last))
            } else if isCompact {
                compact
            } else {
                head
                if let item = row.pictured {
                    photo(item)
                } else if let item = row.longest {
                    WaterFish(item: item, scale: scale)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var head: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            name(24).frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 0) {
                Text(count).font(FangStyle.font(17)).foregroundStyle(FangStyle.ink)
                quiet(last)
            }
            .lineLimit(1)
            .fixedSize()
        }
    }

    private var compact: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                name(22)
                quiet(CatchTable.list(count, last))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let item = row.pictured, let photo = CatchPhoto(item.photo, width: 88, height: 59) {
                photo
            } else if let item = row.longest {
                FishView(picture: .of(item), width: min(88, 56 / FishPicture.of(item).ratio)).frame(width: 88, height: 62)
            }
        }
    }

    /// Das eigene Foto über die ganze Zeile. Zeigt es einen Fisch, steht darunter zuerst, welcher das ist; danach der längste von hier.
    @ViewBuilder private func photo(_ item: Catch) -> some View {
        if let image = FangPhoto.image(item.photo) {
            MeasuredPhoto(image: image, ends: item.analysis?.ends, height: 150)
                .clipShape(RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous))
        }
        VStack(alignment: .leading, spacing: 0) {
            if item.photoShowsFish, item.uid != row.longest?.uid {
                Text(Self.words(item)).font(FangStyle.font(15)).foregroundStyle(FangStyle.ink)
            }
            if let longest = row.longest {
                Text(T("waters.longest", Self.words(longest))).font(FangStyle.font(15)).foregroundStyle(FangStyle.ink)
            }
        }
    }

    /// „Flussbarsch, 36 cm“, ohne Länge nur die Art.
    private static func words(_ item: Catch) -> String {
        CatchTable.list(item.displaySpecies, item.lengthCm > 0 ? item.lengthLabel.text.glued : "")
    }

    private func name(_ size: CGFloat) -> some View {
        Text(row.stat.name)
            .font(FangStyle.font(size, .semibold))
            .foregroundStyle(FangStyle.ink)
            .wholeWords(row.stat.name)
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
    }
}

/// Der längste Fisch eines Gewässers liegt klein am Lineal, rechts daneben seine Länge und Art.
private struct WaterFish: View {
    let item: Catch
    let scale: CGFloat
    /// So weit läuft die Latte über ihre letzte Zahl hinaus.
    private static let rest: CGFloat = 12

    var body: some View {
        let top = HangMath.shelfTop(item.lengthCm)
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                FishView(picture: .of(item), width: CGFloat(item.lengthCm) * scale).padding(.leading, FangStyle.gutter)
                LyingScale(top: top, scale: scale, step: 20)
            }
            .frame(width: FangStyle.gutter + CGFloat(top) * scale + Self.rest)
            // Das Lineal beginnt wie überall am Bildschirmrand, sein Nullpunkt liegt unter dem Namen.
            .padding(.leading, -FangStyle.gutter)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                BigNumber(number: item.lengthLabel.number, unit: T("table.cm"), size: 34)
                Text(T("waters.longest", item.displaySpecies))
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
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
        CatchTable.list(CatchTable.dayText(item.date, calendar: item.clock), CatchTable.subline(bait: item.bait, released: item.released))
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

    /// Je bestätigter Art mit mindestens zwei Fängen der meist benutzte Köder (nie „Sonstiges“, bei Gleichstand keiner), häufigste Art zuerst.
    static func baits(_ catches: [Catch]) -> [Entry] {
        let groups = Dictionary(grouping: catches.filter { $0.speciesConfirmed && $0.bait != .other }) {
            CatchInsights.speciesKey($0.speciesName)
        }
        return groups.compactMap { _, group -> (Entry, Int)? in
            guard group.count >= 2, let name = group.first?.speciesName else { return nil }
            let counts = Dictionary(group.map { ($0.bait, 1) }, uniquingKeysWith: +)
            let first = CatchInsights.leaders(counts.map { ($0.key, $0.value) })
            guard first.count == 1, let count = counts[first[0]] else { return nil }
            return (Entry(species: name, bait: first[0], count: count), group.count)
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
    /// Uhr am Wasser des letzten Fangs.
    var clock: Calendar = WaterTime.central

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

    /// Fang, dessen Foto für das Gewässer steht: das neueste von Hand hinzugefügte, denn das kann das Wasser selbst zeigen, sonst das neueste
    /// ausgewertete mit dem Fisch (reine Logik, getestet).
    static func newestPhoto(_ catches: [Catch], at id: String) -> Catch? {
        let pictured = catches.filter { CatchInsights.speciesKey($0.water) == id && !($0.photo ?? Data()).isEmpty }
        return (pictured.filter { !$0.photoShowsFish }.max { $0.date < $1.date }) ?? pictured.max { $0.date < $1.date }
    }
}

extension CatchInsights {
    /// Eigene Gewässer mit Fängen, zuletzt beangeltes zuerst. Fänge ohne Gewässer zählen nicht.
    /// Art zählt nur bestätigt; bester Köder erst ab zwei Fängen am Gewässer, nie bei Gleichstand und nie „Sonstiges“.
    static func waterStats(_ catches: [Catch]) -> [WaterStat] {
        let named = catches.filter { !speciesKey($0.water).isEmpty }
        let groups = Dictionary(grouping: named) { speciesKey($0.water) }
        return groups.compactMap { key, group -> WaterStat? in
            guard let newest = group.max(by: { $0.date < $1.date }) else { return nil }
            let species = Set(group.filter(\.speciesConfirmed).map { speciesKey($0.speciesName) })
            let baits = Dictionary(group.filter { $0.bait != .other }.map { ($0.bait, 1) }, uniquingKeysWith: +)
            let first = leaders(baits.map { ($0.key, $0.value) })
            let best = group.count >= 2 && first.count == 1 ? first[0] : nil
            return WaterStat(id: key, name: newest.water.trimmingCharacters(in: .whitespaces), count: group.count,
                             speciesCount: species.count, bestBait: best, lastDate: newest.date, clock: newest.clock)
        }
        .sorted { $0.lastDate == $1.lastDate ? $0.name < $1.name : $0.lastDate > $1.lastDate }
    }
}
