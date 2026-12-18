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
    var isSure: Bool { dateFromText && confidence >= 0.8 }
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

    var date: Date? { members.first?.item.date }
    var totalBytes: Int64 { members.reduce(0) { $0 + $1.item.bytes } }
    func deletable(keep: Int? = nil) -> [SeriesMember] {
        let k = keep ?? keepIndex
        return members.enumerated().filter { $0.offset != k }.map(\.element)
    }
    var deletableBytes: Int64 { deletable().reduce(0) { $0 + $1.item.bytes } }

    /// Gründe für ein vom Nutzer gewähltes Bild (für den Stempel).
    func reasons(for index: Int) -> [ShotReason] {
        if index == keepIndex { return keepReasons }
        return []
    }

    func rejectReason(_ index: Int, keep: Int) -> ShotReason {
        SeriesGrouping.rejectReason(members[index].metrics, best: members[keep].metrics)
    }
}

/// Exakt gleiche Bilder: das erste bleibt, die Kopien können weg.
struct DuplicateGroup: Identifiable, Hashable {
    let items: [LibItem]
    var id: String { items.first?.id ?? UUID().uuidString }
    var extras: [LibItem] { Array(items.dropFirst()) }
    var extraBytes: Int64 { extras.reduce(0) { $0 + $1.bytes } }
}

/// Ergebnis einer Durchsicht der Mediathek.
struct LibraryReport {
    var expired: [ExpiredShot] = []
    var series: [PhotoSeries] = []
    var duplicates: [DuplicateGroup] = []
    var videos: [LibItem] = []
    var oldScreenshots: [LibItem] = []
    /// Bilder und Videos des laufenden Monats (für den Durchgang), neueste zuerst.
    var monthItems: [LibItem] = []
    var scannedAt: Date = .now
    /// Wie viele Bilder und Videos angesehen wurden.
    var scannedCount: Int = 0
    /// Summe der Dateigrößen der angesehenen Bilder und Videos.
    var scannedBytes: Int64 = 0

    /// Vorschläge eines Bereichs (was „Löschen“ dort vorausgewählt hätte).
    func proposal(_ area: AreaKind) -> [LibItem] {
        switch area {
        case .expired: return expired.filter(\.isSure).map(\.item)
        case .series: return series.flatMap { $0.deletable().map(\.item) }
        case .duplicates: return duplicates.flatMap(\.extras)
        case .oldScreenshots: return oldScreenshots
        case .videos: return []
        }
    }

    func bytes(_ area: AreaKind) -> Int64 {
        if area == .videos { return videos.reduce(0) { $0 + $1.bytes } }
        return proposal(area).reduce(0) { $0 + $1.bytes }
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
            for item in proposal(area) where seen.insert(item.id).inserted { sum += item.bytes }
        }
        return sum
    }

    /// Grund, warum ein Bild im Durchgang zur Löschung vorgeschlagen wird (nil = kein Vorschlag).
    func passReason(for id: String) -> PassHint? {
        if let shot = expired.first(where: { $0.id == id }) { return .expired(shot) }
        for s in series {
            if let i = s.members.firstIndex(where: { $0.id == id }), i != s.keepIndex {
                return .series(s.rejectReason(i, keep: s.keepIndex))
            }
        }
        if duplicates.contains(where: { $0.extras.contains { $0.id == id } }) { return .duplicate }
        return nil
    }

    /// Reihenfolge im Durchgang: zuerst Abgelaufenes, dann Serien und Kopien, dann der Rest.
    var passOrder: [LibItem] {
        func rank(_ item: LibItem) -> Int {
            guard let hint = passReason(for: item.id) else { return 2 }
            switch hint {
            case .expired: return 0
            case .series, .duplicate: return 1
            }
        }
        return monthItems.enumerated().sorted { a, b in
            let ra = rank(a.element), rb = rank(b.element)
            return ra == rb ? a.offset < b.offset : ra < rb
        }.map(\.element)
    }

    mutating func remove(_ ids: Set<String>) {
        expired.removeAll { ids.contains($0.id) }
        series = series.compactMap { s in
            let left = s.members.filter { !ids.contains($0.id) }
            guard left.count >= 2 else { return nil }
            if left.count == s.members.count { return s }
            let best = SeriesGrouping.best(left.map(\.metrics))
            return PhotoSeries(id: s.id, members: left, keepIndex: best.index, keepReasons: best.reasons)
        }
        duplicates = duplicates.compactMap { g in
            let left = g.items.filter { !ids.contains($0.id) }
            return left.count >= 2 ? DuplicateGroup(items: left) : nil
        }
        videos.removeAll { ids.contains($0.id) }
        oldScreenshots.removeAll { ids.contains($0.id) }
        monthItems.removeAll { ids.contains($0.id) }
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
