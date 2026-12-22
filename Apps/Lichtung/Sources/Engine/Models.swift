import Foundation

/// Bereiche der Lichtung, in der Reihenfolge der Start-Liste.
enum AreaKind: String, CaseIterable, Identifiable, Codable {
    case expired, series, duplicates, oldScreenshots, videos
    var id: String { rawValue }
}

/// Aussehen eines Beispielbildes im Demo-Modus (ohne Fotozugriff).
struct DemoLook: Hashable {
    /// Kopfzeile eines Beispiel-Screenshots (z. B. "OS 211 VIE-BER"); leer = Foto.
    var head: String = ""
    /// Helligkeit des Beispielfotos 0…1.
    var tone: Double = 0.5
    /// Titel eines Beispielvideos (z. B. „Geburtstag Oma“).
    var label: String = ""
    /// Farbwelt des Beispielfotos (0…6): Bilder einer Serie teilen sie, verschiedene Motive unterscheiden sich.
    var palette: Int = 0
}

/// Ein Bild oder Video der Mediathek mit echter Dateigröße.
struct LibItem: Identifiable, Hashable {
    let id: String
    let bytes: Int64
    let date: Date?
    let isVideo: Bool
    let duration: Double
    let pixelWidth: Int
    let pixelHeight: Int
    var isScreenshot: Bool = false
    var isScreenRecording: Bool = false
    /// In der Fotos-App als Favorit markiert: wird nie zum Löschen vorgeschlagen.
    var isFavorite: Bool = false
    var demo: DemoLook? = nil

    /// Kurzangabe der Qualität: "4K", "1080p", "720p".
    var qualityLabel: String {
        let short = min(pixelWidth, pixelHeight)
        if short >= 2000 { return "4K" }
        if short >= 1000 { return "1080p" }
        if short >= 700 { return "720p" }
        return "\(short)p"
    }
}

/// Abgelaufener Screenshot mit Art, Datum und Grund.
struct ExpiredShot: Identifiable, Hashable {
    let item: LibItem
    let kind: ScreenshotKind
    let expiresOn: Date
    let dateFromText: Bool
    let confidence: Double
    /// Erkannter Kopf des Screenshots (erste sinnvolle Zeile), für die Liste.
    let headline: String
    var id: String { item.id }
    /// Sicher erkannt → vorausgewählt. Unsicher → „vermutlich“, nicht vorausgewählt.
    var isSure: Bool { dateFromText && confidence >= ExpiryParser.sureConfidence }
}

/// Gelesener Screenshot: Ergebnis der Texterkennung. Bleibt auf dem iPhone gemerkt, damit jeder nur einmal gelesen wird.
struct ScreenshotReading: Codable, Equatable {
    var finding: ExpiryFinding?
    var headline: String = ""
}

/// Ein Bild einer Serie mit Messwerten und Grund.
struct SeriesMember: Identifiable, Hashable {
    let item: LibItem
    let metrics: ShotMetrics
    var id: String { item.id }
}

/// Serie ähnlicher Bilder (innerhalb von Sekunden aufgenommen) mit vorgeschlagenem besten Bild.
struct PhotoSeries: Identifiable, Hashable {
    let id: String
    let members: [SeriesMember]
    let keepIndex: Int
    let keepReasons: [ShotReason]

    /// Bestes Bild wählen. Favoriten gehen vor. nil, wenn nichts vorzuschlagen ist (unter 2 Bildern oder nur Favoriten).
    static func make(id: String, members: [SeriesMember]) -> PhotoSeries? {
        guard members.count >= 2, members.contains(where: { !$0.item.isFavorite }) else { return nil }
        let favorites = members.indices.filter { members[$0].item.isFavorite }
        if !favorites.isEmpty {
            let best = SeriesGrouping.best(favorites.map { members[$0].metrics })
            return PhotoSeries(id: id, members: members, keepIndex: favorites[best.index], keepReasons: [.favorite])
        }
        let best = SeriesGrouping.best(members.map(\.metrics))
        return PhotoSeries(id: id, members: members, keepIndex: best.index, keepReasons: best.reasons)
    }

    var date: Date? { members.first?.item.date }
    var totalBytes: Int64 { members.reduce(0) { $0 + $1.item.bytes } }
    /// Was weg kann, wenn `keep` bleibt. Favoriten sind nie dabei.
    func deletable(keep: Int? = nil) -> [SeriesMember] {
        let k = keep ?? keepIndex
        return members.enumerated().filter { $0.offset != k && !$0.element.item.isFavorite }.map(\.element)
    }
    var deletableBytes: Int64 { deletable().reduce(0) { $0 + $1.item.bytes } }

    /// Platz des vom Nutzer gewählten Bildes; gibt es das Bild nicht mehr, gilt wieder der Vorschlag.
    func index(keeping id: String?) -> Int {
        guard let id, let i = members.firstIndex(where: { $0.id == id }) else { return keepIndex }
        return i
    }

    func rejectReason(_ index: Int, keep: Int) -> ShotReason {
        if members[index].item.isFavorite { return .favorite }
        return SeriesGrouping.rejectReason(members[index].metrics, best: members[keep].metrics)
    }
}

/// Exakt gleiche Bilder: das erste bleibt, die Kopien können weg. Ist ein Favorit dabei, bleibt der Favorit.
struct DuplicateGroup: Identifiable, Hashable {
    let items: [LibItem]

    init(items: [LibItem]) {
        self.items = items.filter(\.isFavorite) + items.filter { !$0.isFavorite }
    }

    var id: String { items.first?.id ?? "" }
    var extras: [LibItem] { items.dropFirst().filter { !$0.isFavorite } }
    var extraBytes: Int64 { extras.reduce(0) { $0 + $1.bytes } }
}

/// Ergebnis einer Durchsicht der Mediathek.
struct LibraryReport {
    var expired: [ExpiredShot] = []
    var series: [PhotoSeries] = []
    var duplicates: [DuplicateGroup] = []
    var videos: [LibItem] = []
    var oldScreenshots: [LibItem] = []
    /// Alle angesehenen Bilder und Videos, neueste zuerst.
    var items: [LibItem] = []
    /// Erster Tag des Monats, der im Durchgang gezeigt wird.
    var passMonth: Date = PassMonth.preset(now: .now)
    /// Bilder und Videos des gewählten Monats (für den Durchgang), neueste zuerst.
    var monthItems: [LibItem] { items(in: passMonth) }
    /// Was in den Screenshots gelesen wurde (Kennung → Ergebnis).
    var readings: [String: ScreenshotReading] = [:]
    /// Screenshots, deren Text noch nicht gelesen wurde.
    var unread: Set<String> = []
    /// In dieser Durchsicht versucht, aber nicht lesbar (z. B. nur in iCloud); wird nicht gleich noch einmal versucht.
    var unreadable: Set<String> = []
    /// So viele Bilder mit zeitlichem Nachbarn wurden aus Zeitgründen nicht auf Serien verglichen (die ältesten).
    var seriesUnchecked = 0
    var scannedAt: Date = .now
    /// Wie viele Bilder und Videos angesehen wurden.
    var scannedCount: Int = 0
    /// Summe der Dateigrößen der angesehenen Bilder und Videos.
    var scannedBytes: Int64 = 0

    func items(in month: Date, calendar: Calendar = .current) -> [LibItem] {
        guard let end = calendar.date(byAdding: .month, value: 1, to: month) else { return [] }
        return items.filter { item in
            guard let d = item.date else { return false }
            return d >= month && d < end
        }
    }

    /// Monate, in denen es Bilder gibt, neuester zuerst.
    func months(calendar: Calendar = .current) -> [Date] {
        var result: [Date] = []
        var start: Date?
        for item in items.sorted(by: { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }) {
            guard let d = item.date else { continue }
            if let s = start, d >= s { continue }
            let s = PassMonth.start(d, calendar: calendar)
            start = s
            result.append(s)
        }
        return result
    }

    /// Vorschläge eines Bereichs (was „Löschen“ dort vorausgewählt hätte). Alte Screenshots und Videos wählt man selbst.
    func proposal(_ area: AreaKind) -> [LibItem] {
        switch area {
        case .expired: return expired.filter(\.isSure).map(\.item)
        case .series: return series.flatMap { $0.deletable().map(\.item) }
        case .duplicates: return duplicates.flatMap(\.extras)
        case .oldScreenshots, .videos: return []
        }
    }

    /// Was in einem Bereich weg könnte: die Vorschläge, bei alten Screenshots und Videos alles zum Selbst-Wählen.
    func candidates(_ area: AreaKind) -> [LibItem] {
        switch area {
        case .oldScreenshots: return oldScreenshots
        case .videos: return videos
        default: return proposal(area)
        }
    }

    func bytes(_ area: AreaKind) -> Int64 {
        candidates(area).reduce(0) { $0 + $1.bytes }
    }

    /// Anzahl, die in der Zeile steht (Screenshots, Serien, Kopien, Videos).
    func count(_ area: AreaKind) -> Int {
        switch area {
        case .expired: return expired.count
        case .series: return series.count
        case .duplicates: return duplicates.reduce(0) { $0 + $1.extras.count }
        case .oldScreenshots: return oldScreenshots.count
        case .videos: return videos.count
        }
    }

    /// Bereiche, die in die große Zahl zählen: alles außer großen Videos (die wählt man selbst).
    static let counted: [AreaKind] = [.expired, .series, .duplicates, .oldScreenshots]

    /// Summe der Vorschläge; ein Bild, das in mehreren Bereichen steht, zählt nur einmal (Hinweis Astra).
    var proposedBytes: Int64 {
        var seen = Set<String>()
        var sum: Int64 = 0
        for area in Self.counted {
            for item in candidates(area) where seen.insert(item.id).inserted { sum += item.bytes }
        }
        return sum
    }

    /// Gründe, warum Bilder im Durchgang zur Löschung vorgeschlagen werden (ohne Eintrag = kein Vorschlag).
    func passHints() -> [String: PassHint] {
        var hints: [String: PassHint] = [:]
        for g in duplicates { for item in g.extras { hints[item.id] = .duplicate } }
        for s in series {
            for i in s.members.indices where i != s.keepIndex && !s.members[i].item.isFavorite {
                hints[s.members[i].id] = .series(s.rejectReason(i, keep: s.keepIndex))
            }
        }
        for shot in expired { hints[shot.id] = .expired(shot) }
        return hints
    }

    func passReason(for id: String) -> PassHint? { passHints()[id] }

    /// Reihenfolge im Durchgang: zuerst Abgelaufenes, dann Serien und Kopien, dann der Rest.
    var passOrder: [LibItem] { passOrder(hints: passHints()) }

    func passOrder(hints: [String: PassHint]) -> [LibItem] {
        func rank(_ item: LibItem) -> Int {
            guard let hint = hints[item.id] else { return 2 }
            switch hint {
            case .expired: return 0
            case .series, .duplicate: return 1
            }
        }
        // Drei Töpfe statt Sortieren: Die Reihenfolge innerhalb jedes Topfes bleibt „neueste zuerst“.
        var buckets: [[LibItem]] = [[], [], []]
        for item in monthItems { buckets[rank(item)].append(item) }
        return buckets[0] + buckets[1] + buckets[2]
    }

    /// Screenshots neu einordnen: abgelaufen, alt (über 1 Jahr) oder noch gültig. Ungelesene werden gekennzeichnet,
    /// Favoriten nie vorgeschlagen.
    mutating func placeScreenshots(now: Date, calendar: Calendar = .current) {
        let yearAgo = calendar.date(byAdding: .year, value: -1, to: now) ?? now
        expired = []
        oldScreenshots = []
        unread = []
        for item in items where item.isScreenshot && !item.isVideo && !item.isFavorite {
            if let reading = readings[item.id] {
                if let f = reading.finding {
                    if f.isExpired(now: now, calendar: calendar) {
                        expired.append(ExpiredShot(item: item, kind: f.kind, expiresOn: f.expiresOn, dateFromText: f.dateFromText,
                                                   confidence: f.confidence, headline: reading.headline))
                    }
                    continue
                }
            } else {
                unread.insert(item.id)
            }
            if let d = item.date, d < yearAgo { oldScreenshots.append(item) }
        }
        expired.sort { $0.expiresOn > $1.expiresOn }
    }

    /// Neue Lese-Ergebnisse übernehmen. `tried` = alle, die dafür geöffnet wurden.
    mutating func take(_ fresh: [String: ScreenshotReading], tried: [LibItem], now: Date, calendar: Calendar = .current) {
        readings.merge(fresh) { _, new in new }
        for item in tried where fresh[item.id] == nil { unreadable.insert(item.id) }
        placeScreenshots(now: now, calendar: calendar)
    }

    /// Die nächsten ungelesenen Screenshots, neueste zuerst.
    func nextUnread(limit: Int) -> [LibItem] {
        Array(items.lazy.filter { unread.contains($0.id) && !unreadable.contains($0.id) }.prefix(limit))
    }

    /// Alle Kennungen, die irgendwo im Bericht vorkommen.
    var knownIDs: Set<String> {
        var ids = Set<String>()
        for item in items { ids.insert(item.id) }
        for s in series { for m in s.members { ids.insert(m.id) } }
        for g in duplicates { for item in g.items { ids.insert(item.id) } }
        return ids
    }

    /// Abgleich mit der Mediathek: Was dort fehlt, verschwindet; neue Favoriten werden nicht mehr vorgeschlagen.
    /// `library`: Kennung → Favorit, nur vorhandene Bilder.
    mutating func sync(with library: [String: Bool]) {
        let missing: Set<String> = knownIDs.filter { library[$0] == nil }
        func updated(_ item: LibItem) -> LibItem {
            var next = item
            next.isFavorite = library[item.id] ?? item.isFavorite
            return next
        }
        items = items.map(updated)
        videos = videos.map(updated)
        series = series.compactMap { s in
            PhotoSeries.make(id: s.id, members: s.members.map { SeriesMember(item: updated($0.item), metrics: $0.metrics) })
        }
        duplicates = duplicates.map { DuplicateGroup(items: $0.items.map(updated)) }.filter { !$0.extras.isEmpty }
        expired.removeAll { library[$0.id] == true }
        oldScreenshots.removeAll { library[$0.id] == true }
        if !missing.isEmpty { remove(missing) }
    }

    mutating func remove(_ ids: Set<String>) {
        expired.removeAll { ids.contains($0.id) }
        series = series.compactMap { s in
            let left = s.members.filter { !ids.contains($0.id) }
            if left.count == s.members.count { return s }
            return PhotoSeries.make(id: s.id, members: left)
        }
        duplicates = duplicates.compactMap { g in
            let left = DuplicateGroup(items: g.items.filter { !ids.contains($0.id) })
            return left.extras.isEmpty ? nil : left
        }
        videos.removeAll { ids.contains($0.id) }
        oldScreenshots.removeAll { ids.contains($0.id) }
        items.removeAll { ids.contains($0.id) }
        unread.subtract(ids)
        for id in ids { readings[id] = nil }
    }
}

/// Monat des Durchgangs.
enum PassMonth {
    static func start(_ date: Date, calendar: Calendar = .current) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }

    /// In den ersten 7 Tagen der Vormonat (die Erinnerung am 1. meint ihn), sonst der laufende Monat.
    static func preset(now: Date, calendar: Calendar = .current) -> Date {
        let current = start(now, calendar: calendar)
        guard calendar.component(.day, from: now) <= 7 else { return current }
        return calendar.date(byAdding: .month, value: -1, to: current) ?? current
    }
}

/// Hinweis im Durchgang.
enum PassHint: Hashable {
    case expired(ExpiredShot)
    case series(ShotReason)
    case duplicate
}

/// Was gerade gelöscht wurde (für die Bilanz).
struct DeletionResult: Identifiable, Equatable {
    let id = UUID()
    let bytes: Int64
    let count: Int
    let area: AreaKind?
    let date: Date
    /// Posten des Auszugs („Bordkarte VIE → BER −4 MB“).
    var lines: [DeletionLine] = []
    /// Was danach noch als Vorschlag übrig ist („Kann noch weg“).
    var remaining: Int64 = 0
}

/// Ein Posten im Auszug der Bilanz.
struct DeletionLine: Hashable {
    let title: String
    let bytes: Int64
}
