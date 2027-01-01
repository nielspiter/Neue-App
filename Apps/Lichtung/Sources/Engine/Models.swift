import Foundation
import PhotoCore

/// Bereiche der Lichtung, in der Reihenfolge der Start-Liste. In „Unscharf“ und „Große Videos“ wählt man selbst; sie zählen nicht zur großen Zahl.
enum AreaKind: String, CaseIterable, Identifiable, Codable {
    case expired, series, duplicates, oldScreenshots, videos, blurry
    var id: String { rawValue }
}

/// Aussehen eines Beispielbildes im Demo-Modus (ohne Fotozugriff).
struct DemoLook: Hashable, Codable {
    /// Kopfzeile eines Beispiel-Screenshots (z. B. "OS 211 VIE-BER"); leer = Foto.
    var head: String = ""
    /// Helligkeit des Beispielfotos 0…1.
    var tone: Double = 0.5
    /// Titel eines Beispielvideos (z. B. „Geburtstag Oma“).
    var label: String = ""
    /// Motiv des Beispielfotos (Nummer in `DemoMotif.all`): Bilder einer Serie teilen es.
    var palette: Int = 0
    /// Mangel, den die Messwerte des Beispiels nennen, damit Bild und Grund zusammenpassen.
    var flaw: ShotReason? = nil
}

/// Ein Bild oder Video der Mediathek.
struct LibItem: Identifiable, Hashable, Codable {
    let id: String
    /// Dateigröße: gemessen, oder geschätzt, solange `isEstimate` gilt.
    var bytes: Int64
    let date: Date?
    let isVideo: Bool
    let duration: Double
    let pixelWidth: Int
    let pixelHeight: Int
    var isScreenshot: Bool = false
    var isScreenRecording: Bool = false
    /// In der Fotos-App als Favorit markiert: wird nie zum Löschen vorgeschlagen.
    var isFavorite: Bool = false
    /// In FotoSaldo bewusst behalten oder als bleibendes Bild gewählt: wird nirgends mehr zum Löschen vorgeschlagen.
    var isKept: Bool = false
    /// Größe nur geschätzt (iOS nennt sie nicht, ohne die Datei zu lesen): immer mit „ca.“ anzeigen.
    var isEstimate: Bool = false
    /// Serienaufnahme: In der Fotos-App ein Stapel, hier nur sein Titelbild. Mit ihm ginge der ganze Stapel, darum wird sie nie
    /// als Kopie oder schwächeres Bild vorgeschlagen, und der Durchgang sagt es dazu.
    var isBurst: Bool = false
    var demo: DemoLook? = nil

    var isProtected: Bool { isFavorite || isKept }

    func sized(_ exact: Int64?) -> LibItem {
        guard let exact else { return self }
        var next = self
        next.bytes = exact
        next.isEstimate = false
        return next
    }

    /// Kurzangabe der Qualität: "4K", "1080p", "720p".
    var qualityLabel: String {
        let short = min(pixelWidth, pixelHeight)
        if short >= 2000 { return "4K" }
        if short >= 1000 { return "1080p" }
        if short >= 700 { return "720p" }
        return "\(short)p"
    }
}

/// Summe von Dateigrößen. `isEstimate`, sobald auch nur eine davon geschätzt ist.
struct ByteSum: Equatable {
    var bytes: Int64 = 0
    var isEstimate = false

    init(bytes: Int64 = 0, isEstimate: Bool = false) {
        self.bytes = bytes
        self.isEstimate = isEstimate
    }

    init(_ items: [LibItem]) {
        for item in items { bytes += item.bytes; if item.isEstimate { isEstimate = true } }
    }

    static func + (a: ByteSum, b: ByteSum) -> ByteSum { ByteSum(bytes: a.bytes + b.bytes, isEstimate: a.isEstimate || b.isEstimate) }
}

/// Was die Person entschieden hat. Gilt in allen Bereichen, nicht nur dort, wo es entschieden wurde
/// (Nachprüfung 22.12.2026, Fehler 2–4), und wird auf diesem iPhone gemerkt.
struct Choices: Codable, Equatable {
    /// Zum Löschen vorgemerkt (Weg-Stapel des Durchgangs). `because` = Bilder desselben Motivs, auf die sich der Hinweis
    /// „ein ähnliches, besseres Bild bleibt“ stützte.
    struct Mark: Codable, Equatable {
        let id: String
        var because: [String] = []
        /// War beim Vormerken schon Favorit, also bewusst entschieden. nil = nein (auch in Daten früherer Fassungen).
        var favorite: Bool? = nil
    }

    /// „Behalten“ im Durchgang und „Alle behalten“ in einer Serie.
    var kept: Set<String> = []
    /// In einer Serie selbst als bleibendes Bild gewählt.
    var keepers: Set<String> = []
    var trash: [Mark] = []
    /// Von der Vorauswahl ausgenommen: verschonte Kopien und abgewählte „sichere“ Tickets. Steht weiter in der Liste, ist aber nicht gewählt.
    /// nil = keine (auch in Daten früherer Fassungen, die sonst nicht mehr lesbar wären).
    var spared: Set<String>? = nil

    var trashIDs: Set<String> { Set(trash.map(\.id)) }
    var protected: Set<String> { kept.union(keepers) }

    mutating func keep(_ ids: [String]) {
        trash.removeAll { ids.contains($0.id) }
        kept.formUnion(ids)
    }

    mutating func mark(_ id: String, because: [String], favorite: Bool = false) {
        kept.remove(id)
        keepers.remove(id)
        trash.removeAll { $0.id == id }
        trash.append(Mark(id: id, because: because, favorite: favorite ? true : nil))
    }

    /// Dieses Bild bleibt in seiner Serie; die frühere Wahl gilt nicht mehr.
    mutating func choose(_ id: String, among members: [String]) {
        keepers.subtract(members)
        trash.removeAll { $0.id == id }
        keepers.insert(id)
    }

    mutating func spare(_ id: String, _ stays: Bool) {
        var next = spared ?? []
        if stays { next.insert(id) } else { next.remove(id) }
        spared = next.isEmpty ? nil : next
    }

    func isSpared(_ id: String) -> Bool { spared?.contains(id) ?? false }

    /// Vormerkung zurücknehmen, ohne etwas anderes zu entscheiden.
    mutating func unmark(_ ids: Set<String>) { trash.removeAll { ids.contains($0.id) } }

    /// Gelöschte Bilder vergessen.
    mutating func forget(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }
        trash.removeAll { ids.contains($0.id) }
        kept.subtract(ids)
        keepers.subtract(ids)
        for id in ids where isSpared(id) { spare(id, false) }
    }

    // MARK: Speicher (UserDefaults)

    static let key = "lichtung.choices"
    /// Frühere Fassungen merkten „behalten“ unter zwei eigenen Schlüsseln.
    private static let oldKeys = ["lichtung.pass.kept", "lichtung.series.kept"]

    static func load(_ defaults: UserDefaults) -> Choices {
        if let data = defaults.data(forKey: key), let saved = try? JSONDecoder().decode(Choices.self, from: data) { return saved }
        var result = Choices()
        for old in oldKeys { result.kept.formUnion(defaults.stringArray(forKey: old) ?? []) }
        return result
    }

    func save(_ defaults: UserDefaults) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.key)
        for old in Self.oldKeys { defaults.removeObject(forKey: old) }
    }
}

/// Abgelaufener Screenshot mit Art, Datum und Grund.
struct ExpiredShot: Identifiable, Hashable, Codable {
    var item: LibItem
    let kind: ScreenshotKind
    let expiresOn: Date
    let dateFromText: Bool
    let confidence: Double
    /// Erkannter Kopf des Screenshots (erste sinnvolle Zeile), für die Liste.
    let headline: String
    /// Das Datum, wie es im Bild steht (bei Abholcodes ohne die zugegebenen Tage).
    var readDate: Date? = nil
    var id: String { item.id }
    /// Sicher erkannt → vorausgewählt. Unsicher → „vermutlich“, nicht vorausgewählt.
    var isSure: Bool { dateFromText && confidence >= ExpiryParser.sureConfidence }
}

/// Gelesener Screenshot: Ergebnis der Texterkennung. Bleibt auf dem iPhone gemerkt, damit jeder nur einmal gelesen wird.
struct ScreenshotReading: Codable, Equatable {
    var finding: ExpiryFinding?
    var headline: String = ""
    /// Der späteste Tag, der irgendwo im Bild steht. Liegt er in der Zukunft, ist es kein „alter Screenshot“ (Nachprüfung, Fehler 4.2).
    var latest: Date? = nil
}

/// Ein Bild einer Serie mit Messwerten und Grund.
struct SeriesMember: Identifiable, Hashable, Codable {
    var item: LibItem
    let metrics: ShotMetrics
    var id: String { item.id }
}

/// Serie ähnlicher Bilder (innerhalb von Sekunden aufgenommen) mit vorgeschlagenem besten Bild.
struct PhotoSeries: Identifiable, Hashable, Codable {
    let id: String
    let members: [SeriesMember]
    let keepIndex: Int
    let keepReasons: [ShotReason]

    /// Bestes Bild wählen. Die eigene Wahl geht vor, dann Favoriten, dann bewusst Behaltenes.
    /// nil, wenn nichts vorzuschlagen ist (unter 2 Bildern oder nur geschützte).
    static func make(id: String, members: [SeriesMember], chosen: Set<String> = []) -> PhotoSeries? {
        guard members.count >= 2, members.contains(where: { !$0.item.isProtected }) else { return nil }
        let best = SeriesGrouping.best(members.map(\.metrics))
        if let own = members.firstIndex(where: { chosen.contains($0.id) }) {
            return PhotoSeries(id: id, members: members, keepIndex: own, keepReasons: own == best.index ? best.reasons : [.yourChoice])
        }
        let favorites = members.indices.filter { members[$0].item.isFavorite }
        let kept = members.indices.filter { members[$0].item.isKept }
        for (group, reason) in [(favorites, ShotReason.favorite), (kept, ShotReason.kept)] where !group.isEmpty {
            let first = SeriesGrouping.best(group.map { members[$0].metrics })
            return PhotoSeries(id: id, members: members, keepIndex: group[first.index], keepReasons: [reason])
        }
        return PhotoSeries(id: id, members: members, keepIndex: best.index, keepReasons: best.reasons)
    }

    var date: Date? { members.first?.item.date }
    var totalBytes: Int64 { members.reduce(0) { $0 + $1.item.bytes } }
    /// Was weg kann. Favoriten und Behaltenes sind nie dabei.
    func deletable() -> [SeriesMember] {
        members.enumerated().filter { $0.offset != keepIndex && !$0.element.item.isProtected }.map(\.element)
    }

    func rejectReason(_ index: Int) -> ShotReason {
        if members[index].item.isFavorite { return .favorite }
        if members[index].item.isKept { return .kept }
        return SeriesGrouping.rejectReason(members[index].metrics, best: members[keepIndex].metrics)
    }
}

/// Bilder mit gleichem Dateiinhalt: das erste bleibt, die Kopien können weg. Favoriten und Behaltenes bleiben immer.
struct DuplicateGroup: Identifiable, Hashable, Codable {
    var items: [LibItem]

    init(items: [LibItem]) {
        self.items = items.filter(\.isProtected) + items.filter { !$0.isProtected }
    }

    var id: String { items.first?.id ?? "" }
    var extras: [LibItem] { items.dropFirst().filter { !$0.isProtected } }

    /// Was in einem Album liegt, zuerst (in den meisten Alben ganz vorn), sonst in der gegebenen Reihenfolge: Mit einer Kopie ginge auch
    /// ihr Platz im Album verloren, darum bleibt sie und die lose Fassung kann weg (Nachprüfung 27.12.2026, K7).
    static func albumsFirst(_ items: [LibItem], albums: (String) -> Int) -> [LibItem] {
        let counts = items.map { albums($0.id) }
        return items.indices.sorted { counts[$0] == counts[$1] ? $0 < $1 : counts[$0] > counts[$1] }.map { items[$0] }
    }
}

/// Ergebnis einer Durchsicht der Mediathek.
struct LibraryReport: Codable {
    var expired: [ExpiredShot] = []
    var series: [PhotoSeries] = []
    var duplicates: [DuplicateGroup] = []
    var videos: [LibItem] = []
    var oldScreenshots: [LibItem] = []
    /// Einzelne verwackelte Fotos (`BlurCheck`), neueste zuerst. Nur zum Prüfen, nie vorausgewählt.
    var blurry: [LibItem] = []
    /// So viele Einzelfotos wurden aus Zeitgründen noch nicht auf Schärfe angesehen.
    var blurUnchecked = 0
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
    /// So viele Bilder konnten nicht auf Kopien geprüft werden (Zeit oder nur in iCloud).
    var copiesUnchecked = 0
    /// Bilder, die dasselbe zeigen (Serie und Kopien zusammen), das beste zuerst. Bleibt stehen, auch wenn welche gelöscht werden:
    /// Die letzte Prüfung vor dem Löschen sieht daran, ob von einem Motiv noch etwas übrig ist.
    var motifs: [[String]] = []
    /// Verschonte Kopien und abgewählte Tickets: stehen weiter auf ihren Seiten, zählen aber nicht mehr zu „können weg“ (F4).
    /// nil = keine (auch in gespeicherten Durchsichten früherer Fassungen).
    var spared: Set<String>? = nil
    var scannedAt: Date = .now
    /// Wie viele Bilder und Videos angesehen wurden.
    var scannedCount: Int = 0
    /// Summe der Dateigrößen der angesehenen Bilder und Videos, meist zum Teil geschätzt.
    var scannedBytes: Int64 = 0
    var scannedIsEstimate = false

    /// Serien und Kopien-Gruppen, die ein Bild gemeinsam haben, zu Motiven verbinden.
    func linkedMotifs() -> [[String]] {
        var groups: [[String]] = series.map { s in
            let keep = s.members[s.keepIndex].id
            return [keep] + s.members.map(\.id).filter { $0 != keep }
        }
        groups += duplicates.map { $0.items.map(\.id) }
        var result: [[String]] = []
        var place: [String: Int] = [:]
        for group in groups {
            let hits = Set(group.compactMap { place[$0] }).sorted()
            guard let target = hits.first else {
                for id in group { place[id] = result.count }
                result.append(group)
                continue
            }
            var merged = result[target]
            for other in hits.dropFirst() { merged += result[other]; result[other] = [] }
            var seen = Set(merged)
            merged += group.filter { seen.insert($0).inserted }
            result[target] = merged
            for id in merged { place[id] = target }
        }
        return result.filter { $0.count > 1 }
    }

    /// Der Bericht, wie ihn die App zeigt: Behaltenes und Vorgemerktes aus allen Bereichen genommen, eigene Wahl beachtet.
    /// In einer Serie zählt nur, was nicht schon auf dem Weg-Stapel liegt: So kann nie das vorgemerkte Bild als „bleibt“ gelten.
    func applying(_ choices: Choices) -> LibraryReport {
        let away = choices.trashIDs, stays = choices.protected
        func open(_ item: LibItem) -> Bool { !item.isFavorite && !away.contains(item.id) && !stays.contains(item.id) }
        func marked(_ item: LibItem) -> LibItem {
            var next = item
            next.isKept = stays.contains(item.id)
            return next
        }
        var r = self
        r.spared = choices.spared
        r.expired = expired.filter { open($0.item) }
        r.oldScreenshots = oldScreenshots.filter(open)
        r.videos = videos.filter(open)
        r.blurry = blurry.filter(open)
        r.series = series.compactMap { s in
            let members = s.members.filter { !away.contains($0.id) }.map { SeriesMember(item: marked($0.item), metrics: $0.metrics) }
            return PhotoSeries.make(id: s.id, members: members, chosen: choices.keepers)
        }
        r.duplicates = duplicates.compactMap { g in
            let group = DuplicateGroup(items: g.items.filter { !away.contains($0.id) }.map(marked))
            return group.extras.isEmpty ? nil : group
        }
        // Größte Serie zuerst. Bei gleicher Größe bleibt die Reihenfolge der Durchsicht.
        let sizes = r.series.map { ByteSum($0.deletable().map(\.item)).bytes }
        let order = r.series.indices.sorted { a, b in sizes[a] == sizes[b] ? a < b : sizes[a] > sizes[b] }
        let found = r.series
        r.series = order.map { found[$0] }
        // Kopien ebenso: was am meisten bringt, steht oben.
        let weights = r.duplicates.map { ByteSum($0.extras).bytes }
        let groups = r.duplicates
        r.duplicates = groups.indices.sorted { a, b in weights[a] == weights[b] ? a < b : weights[a] > weights[b] }.map { groups[$0] }
        return r
    }

    /// Gemessene Größen überall eintragen.
    mutating func apply(sizes: [String: Int64]) {
        items = items.map { $0.sized(sizes[$0.id]) }
        for i in expired.indices { expired[i].item = expired[i].item.sized(sizes[expired[i].id]) }
        oldScreenshots = oldScreenshots.map { $0.sized(sizes[$0.id]) }
        videos = videos.map { $0.sized(sizes[$0.id]) }
        blurry = blurry.map { $0.sized(sizes[$0.id]) }
        series = series.map { s in
            PhotoSeries(id: s.id, members: s.members.map { SeriesMember(item: $0.item.sized(sizes[$0.id]), metrics: $0.metrics) },
                        keepIndex: s.keepIndex, keepReasons: s.keepReasons)
        }
        for i in duplicates.indices { duplicates[i].items = duplicates[i].items.map { $0.sized(sizes[$0.id]) } }
    }

    func items(in month: Date, calendar: Calendar = TextLanguage.calendar) -> [LibItem] {
        guard let end = calendar.date(byAdding: .month, value: 1, to: month) else { return [] }
        return items.filter { item in
            guard let d = item.date else { return false }
            return d >= month && d < end
        }
    }

    /// Je Monat mit Bildern: wie viele im Durchgang noch offen sind (weder behalten noch vorgemerkt). 0 = erledigt.
    func openByMonth(decided: Set<String>, calendar: Calendar = TextLanguage.calendar) -> [Date: Int] {
        var result: [Date: Int] = [:]
        var start = Date.distantFuture, end = Date.distantPast
        for item in items {
            guard let d = item.date else { continue }
            // Der Kalender wird nur beim Wechsel des Monats gefragt, damit auch 20.000 Bilder schnell gezählt sind.
            if d < start || d >= end {
                start = PassMonth.start(d, calendar: calendar)
                end = calendar.date(byAdding: .month, value: 1, to: start) ?? d
            }
            result[start, default: 0] += decided.contains(item.id) ? 0 : 1
        }
        return result
    }

    /// Monate, in denen es Bilder gibt, neuester zuerst.
    func months(calendar: Calendar = TextLanguage.calendar) -> [Date] {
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

    /// Vorschläge eines Bereichs (was „Löschen“ dort vorausgewählt hätte). Alte Screenshots, Unscharfes und Videos wählt man selbst.
    func proposal(_ area: AreaKind) -> [LibItem] {
        func open(_ item: LibItem) -> Bool { spared?.contains(item.id) != true }
        switch area {
        case .expired: return expired.filter(\.isSure).map(\.item).filter(open)
        case .series: return series.flatMap { $0.deletable().map(\.item) }
        case .duplicates: return duplicates.flatMap(\.extras).filter(open)
        case .oldScreenshots, .videos, .blurry: return []
        }
    }

    /// Was in einem Bereich weg könnte: die Vorschläge, bei alten Screenshots (nur gelesene) und Videos alles zum Selbst-Wählen.
    func candidates(_ area: AreaKind) -> [LibItem] {
        switch area {
        case .oldScreenshots: return oldScreenshots.filter { !unread.contains($0.id) }
        case .videos: return videos
        case .blurry: return blurry
        default: return proposal(area)
        }
    }

    /// Bereiche, die in die große Zahl zählen: alles außer großen Videos und Unscharfem (das wählt man selbst).
    static let counted: [AreaKind] = [.expired, .series, .duplicates, .oldScreenshots]

    /// Die eine Rechenregel für alle Summen (Start, Feld, „Gelöscht“): Jedes Bild zählt einmal, im ersten Bereich, in dem es
    /// steht. Darum ergeben die Zeilen ohne Videos genau die große Zahl.
    func sum(_ area: AreaKind) -> ByteSum { ByteSum(photos(area)) }

    /// Die Bilder hinter dieser Summe, jedes einmal: So viele Striche hat der Bereich im Strichband.
    func photos(_ area: AreaKind) -> [LibItem] {
        guard Self.counted.contains(area) else { return candidates(area) }
        var seen = Set<String>()
        for other in Self.counted {
            let fresh = candidates(other).filter { seen.insert($0.id).inserted }
            if other == area { return fresh }
        }
        return []
    }

    /// „Können weg“: Summe der gezählten Bereiche, ohne große Videos.
    var proposed: ByteSum { Self.counted.reduce(ByteSum()) { $0 + sum($1) } }
    var proposedBytes: Int64 { proposed.bytes }

    /// Wie viele Bilder hinter der großen Zahl stehen, jedes einmal gezählt.
    var proposedCount: Int { Set(Self.counted.flatMap { candidates($0).map(\.id) }).count }

    func bytes(_ area: AreaKind) -> Int64 { sum(area).bytes }

    /// Anzahl, die in der Zeile steht (Screenshots, Serien, Kopien, Videos).
    func count(_ area: AreaKind) -> Int {
        switch area {
        case .expired: return expired.count
        case .series: return series.count
        case .duplicates: return duplicates.reduce(0) { $0 + $1.extras.count }
        case .oldScreenshots: return oldScreenshots.count
        case .videos: return videos.count
        case .blurry: return blurry.count
        }
    }

    /// Gründe, warum Bilder im Durchgang zur Löschung vorgeschlagen werden (ohne Eintrag = kein Vorschlag).
    func passHints() -> [String: PassHint] {
        var hints: [String: PassHint] = [:]
        for g in duplicates { for item in g.extras { hints[item.id] = .duplicate } }
        for s in series {
            for i in s.members.indices where i != s.keepIndex && !s.members[i].item.isProtected {
                hints[s.members[i].id] = .series(s.rejectReason(i))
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

    /// Dieselbe Reihenfolge weiterführen, während der Durchgang offen ist: Was schon da war, behält seinen Platz, Gelöschtes fällt heraus,
    /// Neues kommt ans Ende. So rutscht nie ein anderes Bild unter den Finger (Nachprüfung 27.12.2026, K6).
    static func steady(_ shown: [LibItem], fresh: [LibItem]) -> [LibItem] {
        let now = Dictionary(fresh.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let old = Set(shown.map(\.id))
        return shown.compactMap { now[$0.id] } + fresh.filter { !old.contains($0.id) }
    }

    /// Screenshots neu einordnen: abgelaufen, alt (über 1 Jahr) oder noch gültig. Ungelesene werden gekennzeichnet,
    /// Favoriten nie vorgeschlagen.
    mutating func placeScreenshots(now: Date, calendar: Calendar = TextLanguage.calendar) {
        let yearAgo = calendar.date(byAdding: .year, value: -1, to: now) ?? now
        expired = []
        oldScreenshots = []
        unread = []
        for item in items where item.isScreenshot && !item.isVideo && !item.isFavorite {
            if let reading = readings[item.id] {
                // Steht irgendwo im Bild noch ein Tag in der Zukunft, wird es nirgends zum Löschen angeboten.
                if let latest = reading.latest, !ExpiryFinding.isOver(latest, now: now, calendar: calendar) { continue }
                if let f = reading.finding {
                    if f.isExpired(now: now, calendar: calendar) {
                        expired.append(ExpiredShot(item: item, kind: f.kind, expiresOn: f.expiresOn, dateFromText: f.dateFromText,
                                                   confidence: f.confidence, headline: reading.headline, readDate: f.readDate))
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
    mutating func take(_ fresh: [String: ScreenshotReading], tried: [LibItem], now: Date, calendar: Calendar = TextLanguage.calendar) {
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
        blurry.removeAll { library[$0.id] == true }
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
        blurry.removeAll { ids.contains($0.id) }
        oldScreenshots.removeAll { ids.contains($0.id) }
        items.removeAll { ids.contains($0.id) }
        unread.subtract(ids)
        for id in ids { readings[id] = nil }
    }
}

/// Monat des Durchgangs.
enum PassMonth {
    static func start(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }

    /// In den ersten 7 Tagen der Vormonat (die Erinnerung am 1. meint ihn), sonst der laufende Monat.
    static func preset(now: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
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

/// Von manchen Motiven bliebe kein Bild übrig: Die App fragt, statt still zu löschen.
struct WipeWarning: Equatable, Identifiable {
    var id: String { items.map(\.id).joined(separator: "|") }
    let items: [LibItem]
    /// Je Motiv das Bild, das sich zum Behalten anbietet.
    let keep: [String]
    let premium: Bool
}

/// Was gerade gelöscht wurde.
struct DeletionResult: Identifiable, Equatable {
    /// Ein Abschnitt des Strichbands: was von einem Bereich gelöscht wurde und was davon noch weg könnte.
    struct Area: Equatable {
        /// nil = Bilder und Videos, die in keinem gezählten Bereich standen.
        let kind: AreaKind?
        var freed: Int64 = 0
        var remaining: Int64 = 0
        /// Dasselbe in Bildern.
        var freedCount = 0
        var remainingCount = 0
        var total: Int64 { freed + remaining }
    }

    let id = UUID()
    let bytes: Int64
    let count: Int
    let area: AreaKind?
    let date: Date
    /// Flächen, die größte zuerst.
    var areas: [Area] = []
    /// Aus jeder Serie, aus der gelöscht wurde, das Bild, das geblieben ist.
    var kept: [LibItem] = []
    /// Was danach noch als Vorschlag übrig ist („Kann noch weg“), nach derselben Rechenregel wie auf dem Start.
    var remaining = ByteSum()
    var isEstimate = false
    /// So viele aus dem Auftrag ließ iOS nicht löschen; sie sind noch da.
    var refused = 0
}
