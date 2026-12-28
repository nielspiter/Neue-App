import SwiftUI
import SwiftData
import PhotoCore

/// Alle bisher bestimmten Unkräuter mit der ersten Lösung und der besten Zeit dafür.
struct WeedsView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    @Query private var marks: [CareMark]
    @Query private var entries: [DiaryEntry]
    @AppStorage(Stand.key) private var stand = 0
    let onScan: (CheckMode, String) -> Void

    @State private var path: [Route] = []

    var body: some View {
        let finds = WeedFind.collect(checks)
        let tasks = LawnBook(checks: checks, marks: marks, entries: entries, stand: stand).tasks
        NavigationStack(path: $path) {
            Group {
                if typeSize.isAccessibilitySize { page(finds, tasks) } else { page(finds, tasks).bottomBar(fade: 12) { button } }
            }
            .rasenPage()
            .toolbar(.hidden, for: .navigationBar)
            .rasenRoutes(onScan: onScan)
        }
        .onAppear {
            // Nur für Bildschirmfotos (`-shotWeed YES`): das erste Unkraut im Einzelnen.
            if path.isEmpty, UserDefaults.standard.bool(forKey: "shotWeed"), let first = finds.first { path = [.weed(first.id)] }
        }
    }

    private func page(_ finds: [WeedFind], _ tasks: [CareTask]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TitleText(T("weeds.title"))
                Text(finds.isEmpty ? T("weeds.empty.body") : T("weeds.legend")).font(.body).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                if typeSize.isAccessibilitySize { button.padding(.top, 16) }
                ForEach(finds) { find in
                    NavigationLink(value: Route.weed(find.id)) { WeedTile(find: find, tasks: tasks) }
                        .buttonStyle(.plain)
                        .padding(.top, find.id == finds.first?.id ? 14 : 28)
                }
                if finds.isEmpty, let sample = WeedFind.example {
                    WeedTile(find: sample, tasks: tasks, isExample: true)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel(T("example"))
                        .padding(.top, 18)
                    Text(T("weeds.legend")).font(.footnote).foregroundStyle(Rasen.mute).wholeLine().padding(.top, 8)
                }
                principles.padding(.top, 34)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Rasen.margin)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }

    private var button: some View {
        Button { onScan(.weed, "") } label: { Label(T("weeds.scan"), systemImage: "camera") }
            .buttonStyle(PillStyle())
            .accessibilityIdentifier("weeds.scan")
    }

    private var principles: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("weeds.principle.title")).wholeLine()
            ForEach(WeedMethod.allCases, id: \.self) { method in
                VStack(alignment: .leading, spacing: 0) {
                    if method != .natural { Hairline().padding(.bottom, 10) }
                    Text(T("method.\(method.rawValue)")).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                    Text(T("method.\(method.rawValue).d")).font(.subheadline).foregroundStyle(Rasen.mute)
                }
                .padding(.top, method == .natural ? 10 : 0)
                .padding(.bottom, 10)
                .wholeLine()
            }
            Text(T("weeds.nochem")).font(.footnote).foregroundStyle(Rasen.mute).wholeLine().padding(.top, 6)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Ein Fund: Foto, Name, erste Lösung, Zeitleiste.
private struct WeedTile: View {
    let find: WeedFind
    let tasks: [CareTask]
    /// Mitgeliefertes Beispiel auf der leeren Seite.
    var isExample = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WidePhoto(data: find.photo, showsExample: isExample || DemoPhoto.isSeeded)
            Text(find.weed.name).font(.title2.weight(.semibold)).tracking(-0.3).foregroundStyle(Rasen.ink).wholeLine().padding(.top, 10)
            // Wie sicher und ob giftig, schon in der Liste.
            Text([T("confidence.\(find.weed.confidence)"), find.weed.warning.short].compactMap { $0 }.joined(separator: ", "))
                .font(.subheadline.weight(find.weed.warning == .unknown ? .regular : .semibold))
                .foregroundStyle(find.weed.warning == .unknown ? Rasen.mute : Rasen.warn)
                .wholeLine()
            if let first = find.weed.solutions.first {
                Text(first.step).font(.body).foregroundStyle(Rasen.ink).multilineTextAlignment(.leading).wholeLine()
                if let note = StepNotes.plants([find.weed], digs: first.kind == .byHand) { StepNoteList(notes: [note]).wholeLine().padding(.top, 2) }
                SeasonBar(months: WeedSeason.months(for: first.kind, tasks: tasks)).wholeLine().padding(.top, 10)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
    }
}

/// Wann eine Lösung am besten passt, aus dem Pflegekalender: ausstechen, wenn „Unkraut ausstechen“ dran ist, düngen in den Düngemonaten.
enum WeedSeason {
    static func months(for method: WeedMethod, tasks: [CareTask]) -> [Int] {
        let ids: Set<String>
        switch method {
        case .byHand: ids = ["weeds_dig"]
        case .natural: ids = ["feed_spring", "feed_summer", "feed_autumn"]
        case .care: ids = []
        }
        return Set(tasks.filter { ids.contains($0.id) }.flatMap(\.months)).sorted()
    }
}

/// Zwölf Monate als Leiste: grün = beste Zeit, Punkt = heute. Ohne passende Monate erscheint nichts.
struct SeasonBar: View {
    let months: [Int]

    var body: some View {
        if !months.isEmpty {
            VStack(spacing: 5) {
                HStack(spacing: 3) {
                    ForEach(1...12, id: \.self) { month in
                        Capsule().fill(months.contains(month) ? Rasen.halm : Rasen.line).frame(height: 8)
                    }
                }
                HStack(spacing: 3) {
                    ForEach(1...12, id: \.self) { month in
                        let isNow = month == Heute.month
                        VStack(spacing: 2) {
                            Text(MonthName.letter(month)).font(.caption.weight(isNow ? .semibold : .medium))
                                .foregroundStyle(isNow ? Rasen.ink : Rasen.mute)
                            Circle().fill(isNow ? Rasen.ink : Color.clear).frame(width: 5, height: 5)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.large)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("weeds.best", MonthSpan.text(months)))
        }
    }
}

/// Ein Unkraut mit allem, was die App dazu weiß.
struct WeedDetailView: View {
    let find: WeedFind

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                WidePhoto(data: find.photo, height: 220)
                WeedInfo(weed: find.weed)
                Text(seen).font(.subheadline).foregroundStyle(Rasen.mute)
            }
            .padding(.horizontal, Rasen.margin)
            .padding(.vertical, 12)
        }
        .rasenSubpage("")
    }

    private var seen: String {
        let day = find.lastSeen.shortDay
        return find.count == 1 ? T("weeds.seen.one", day) : T("weeds.seen", find.count, day)
    }
}

/// Ein Unkraut, zusammengefasst über alle Prüfungen.
struct WeedFind: Identifiable {
    var id: String { weed.name.lowercased() }
    var weed: Weed
    var count: Int
    var lastSeen: Date
    var photo: Data?

    /// Beispiel für die leere Seite: der Löwenzahn aus dem Beispiel-Befund.
    @MainActor static var example: WeedFind? {
        guard let photo = DemoPhoto.data("demo-loewenzahn"), let weed = ScreenshotSupport.demo()?.weeds.last else { return nil }
        return WeedFind(weed: weed, count: 1, lastSeen: Heute.now, photo: photo)
    }

    /// Neueste Beschreibung je Name, gezählt über alle Prüfungen (Prüfungen neueste zuerst).
    static func collect(_ checks: [LawnCheck]) -> [WeedFind] {
        var result: [String: WeedFind] = [:]
        var order: [String] = []
        for check in checks.sorted(by: { $0.date > $1.date }) {
            for weed in check.analysis?.weeds ?? [] {
                let key = weed.name.lowercased()
                if var existing = result[key] {
                    existing.count += 1
                    result[key] = existing
                } else {
                    result[key] = WeedFind(weed: weed, count: 1, lastSeen: check.date, photo: check.photo)
                    order.append(key)
                }
            }
        }
        return order.compactMap { result[$0] }
    }
}
