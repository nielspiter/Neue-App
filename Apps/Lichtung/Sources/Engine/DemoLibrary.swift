import CoreGraphics
import Foundation
import PhotoCore

/// Die Motive der Beispielfotos (Herkunft: Resources/DemoPhotos/LIZENZEN.md).
struct DemoMotif {
    let name: String
    /// Scharfe Aufnahmen derselben Serie; leer = nur ein Bild.
    var frames: [Int] = []
    /// Die verwackelte Aufnahme der Serie.
    var blurred: Int? = nil
    /// Dieselbe Aufnahme so stark verwackelt, dass man es auch im Kleinbild sieht: für Seiten, die den Grund nennen.
    var shaken: Int? = nil
    /// Es gibt dieselbe Szene falsch belichtet: „-dunkel“ verrauscht, „-hell“ mit ausgefressenen Lichtern.
    var hasDark = false
    var hasBright = false
    /// Das einzige Bild ist selbst verwackelt.
    var isShaky = false
    /// Mitte des Motivs, 0 bis 1.
    let focus: CGPoint

    static let cake = 0, boat = 1, dog = 2, mountains = 3, balcony = 4, concert = 5, bike = 6, bread = 7, snow = 8
    static let pasta = 9, beetle = 10, breakfast = 11, salad = 12, dandelion = 13
    static let beach = 14, market = 15, lake = 16, dinner = 17, hike = 18, shakyBike = 19, shakyCandles = 20

    /// So viele Motive (die ersten) werden frei verteilt. Die drei dahinter sind Standbilder der Beispielvideos.
    static let spreadCount = 16
    /// Die verwackelten am Ende stehen nur dort, wo auch „unscharf“ steht.
    static let sharpCount = 19

    static let all = [
        DemoMotif(name: "demo-torte", frames: [1, 2, 3, 4], blurred: 5, hasDark: true, hasBright: true, focus: CGPoint(x: 0.5, y: 0.6)),
        DemoMotif(name: "demo-segelboot", frames: [1, 3, 4, 2], hasDark: true, focus: CGPoint(x: 0.67, y: 0.38)),
        DemoMotif(name: "demo-hund", frames: [1, 2, 3], blurred: 4, shaken: 5, hasDark: true, hasBright: true, focus: CGPoint(x: 0.5, y: 0.42)),
        DemoMotif(name: "demo-berge", hasDark: true, focus: CGPoint(x: 0.45, y: 0.5)),
        DemoMotif(name: "demo-balkon", hasBright: true, focus: CGPoint(x: 0.42, y: 0.55)),
        DemoMotif(name: "demo-konzert", focus: CGPoint(x: 0.6, y: 0.55)),
        DemoMotif(name: "demo-rad", hasBright: true, focus: CGPoint(x: 0.5, y: 0.62)),
        DemoMotif(name: "demo-brot", hasBright: true, focus: CGPoint(x: 0.5, y: 0.58)),
        DemoMotif(name: "demo-schnee", focus: CGPoint(x: 0.45, y: 0.5)),
        DemoMotif(name: "demo-pasta", hasDark: true, focus: CGPoint(x: 0.4, y: 0.4)),
        DemoMotif(name: "demo-kaefer", focus: CGPoint(x: 0.47, y: 0.55)),
        DemoMotif(name: "demo-fruehstueck", focus: CGPoint(x: 0.52, y: 0.5)),
        DemoMotif(name: "demo-salat", focus: CGPoint(x: 0.5, y: 0.5)),
        DemoMotif(name: "demo-pusteblume", focus: CGPoint(x: 0.45, y: 0.55)),
        DemoMotif(name: "demo-strand", focus: CGPoint(x: 0.58, y: 0.39)),
        DemoMotif(name: "demo-markt", hasBright: true, focus: CGPoint(x: 0.5, y: 0.5)),
        DemoMotif(name: "demo-steg", focus: CGPoint(x: 0.52, y: 0.45)),
        DemoMotif(name: "demo-abendessen", focus: CGPoint(x: 0.5, y: 0.72)),
        DemoMotif(name: "demo-wanderung", focus: CGPoint(x: 0.45, y: 0.62)),
        DemoMotif(name: "demo-rad-verwackelt", isShaky: true, focus: CGPoint(x: 0.55, y: 0.46)),
        DemoMotif(name: "demo-kerzen-verwackelt", isShaky: true, focus: CGPoint(x: 0.52, y: 0.57)),
    ]

    /// Gibt es zu „unscharf“ wirklich eine verwackelte Aufnahme?
    var showsBlur: Bool { isShaky || blurred != nil }

    static func at(_ palette: Int) -> DemoMotif { all[((palette % all.count) + all.count) % all.count] }

    /// Gibt es eine Aufnahme, die diesen Mangel wirklich zeigt?
    func shows(_ flaw: ShotReason) -> Bool {
        switch flaw {
        case .blurry: return showsBlur
        case .tooDark: return hasDark
        case .tooBright: return hasBright
        default: return false
        }
    }

    /// Datei zum Bild Nummer `variant` einer Serie. Mit Mangel ist es die Aufnahme, die ihn wirklich hat.
    func file(_ variant: Int, flaw: ShotReason?, clearly: Bool = false) -> String {
        if flaw == .tooDark, hasDark { return "\(name)-dunkel" }
        if flaw == .tooBright, hasBright { return "\(name)-hell" }
        return file(variant, blurry: flaw == .blurry, clearly: clearly)
    }

    /// „Unscharf“ zeigt die Aufnahme, die wirklich verwackelt ist.
    func file(_ variant: Int, blurry: Bool = false, clearly: Bool = false) -> String {
        guard !frames.isEmpty else { return name }
        if blurry, clearly, let shaken { return "\(name)-\(shaken)" }
        if blurry, let blurred { return "\(name)-\(blurred)" }
        return "\(name)-\(frames[variant % frames.count])"
    }

    /// Wie oft die Aufnahmen schon durch sind: Erst dann wird ein Bild wiederholt, mit anderem Ausschnitt.
    func round(_ variant: Int) -> Int { frames.isEmpty ? variant % 4 : (variant / frames.count) % 4 }
}

/// Beispieldaten für Bildschirmfotos (`-seedDemo YES`), ohne Fotozugriff.
/// Bordkarte VIE→BER, Abholcode Paketshop 418-22, Konzert Stadthalle 12.5., zusammen 2,43 GB.
enum DemoLibrary {
    static var isOn: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    private static let mb: Int64 = 1_000_000

    static func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0, _ s: Int = 0) -> Date {
        TextLanguage.calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min, second: s)) ?? .now
    }

    /// Uhrzeit der Statusleiste auf den Bildschirmfotos, damit „Stand“ dazu passt.
    static func clock(_ day: Date = DemoLibrary.today) -> Date { TextLanguage.calendar.date(bySettingHour: 9, minute: 41, second: 0, of: day) ?? day }

    private static func shot(_ id: String, _ kb: Int64, _ date: Date, head: String) -> LibItem {
        LibItem(id: id, bytes: kb * 1000, date: date, isVideo: false, duration: 0, pixelWidth: 1179, pixelHeight: 2556,
                isScreenshot: true, demo: DemoLook(head: head, tone: 0.8))
    }

    private static func photo(_ id: String, _ bytes: Int64, _ date: Date, tone: Double, flaw: ShotReason? = nil, motif: Int? = nil) -> LibItem {
        LibItem(id: id, bytes: bytes, date: date, isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024,
                demo: DemoLook(head: "", tone: tone, palette: motif ?? palette(for: id), flaw: flaw))
    }

    /// Festes Motiv je Serie, Kopien-Gruppe oder Bild im Durchgang; ohne `hashValue`, damit es bei jedem Start gleich ist.
    static func palette(for id: String) -> Int {
        let parts = id.split(separator: "-")
        // Große Serien, die in der Liste oben stehen, zeigen wirklich verschiedene Aufnahmen; die größte ist der Hund.
        if id.hasPrefix("demo-ser-"), parts.count > 2, let k = Int(parts[2]) {
            if k == 0 { return DemoMotif.dog }
            if k % 4 > 1 { return [DemoMotif.cake, DemoMotif.boat][(k / 4) % 2] }
            return DemoMotif.mountains + (k * 5) % (DemoMotif.spreadCount - DemoMotif.mountains)
        }
        let key = id.hasPrefix("demo-month") || parts.count < 2 ? id : parts.dropLast().joined(separator: "-")
        let sum = key.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0xFFFF }
        let pick = sum % DemoMotif.spreadCount
        // Der Hund gehört zur größten Serie und kommt sonst nicht vor.
        return pick == DemoMotif.dog ? DemoMotif.beach : pick
    }

    /// Fester Tag der Beispieldaten: Montag, 14. Dezember 2026, 9:41. So passen Datum, Monat und Summen auf allen Seiten zusammen.
    static var today: Date { date(2026, 12, 14, 9, 41) }

    static func report(now: Date = DemoLibrary.today) -> LibraryReport {
        var r = LibraryReport()
        let year = TextLanguage.calendar.component(.year, from: now)
        // Monat des Durchgangs: Bordkarte und Code liegen darin, damit sie dort vorkommen und sicher vorbei sind.
        let passStart = PassMonth.preset(now: now)
        r.passMonth = passStart
        func inPass(_ day: Int) -> Date { TextLanguage.calendar.date(byAdding: .day, value: day - 1, to: passStart) ?? passStart }

        // Abgelaufene Screenshots (14). Art, Datum und „sicher“ kommen aus der echten Erkennung, nicht aus einer Vorgabe:
        // Was hier „sicher vorbei“ heißt, würde die App bei einem gleichen Screenshot auch so sagen.
        let expired: [(head: String, title: String, text: String, day: Date, kb: Int64)] = [
            ("OS 211 VIE-BER", T("demo.boarding"), "Bordkarte\nFlug OS 211\nVIE nach BER\n#\nGate C36\nSitz 14A\n06:55", inPass(3), 2_100),
            ("OS 212 BER-VIE", T("demo.boarding2"), "Bordkarte\nFlug OS 212\nBER nach VIE\n#\nGate B7\nSitz 9C\n18:20", date(year, 11, 6), 2_000),
            ("ZUG WIEN-GRAZ", T("demo.train"), "Fahrkarte\nWien nach Graz\nAbfahrt # 08:58\nWagen 23 Platz 61", date(year, 10, 18), 1_800),
            ("KINO 7 REIHE F", T("demo.cinema"), "Kino Ticket\nVorstellung # 20:15\nSaal 7 Reihe F Platz 12", date(year, 10, 4), 2_200),
            ("STADTHALLE 12.5.", T("demo.concert"), "Stadthalle Wien\nKonzert Ticket\nEinlass # 19:00\nReihe 7 Platz 12", date(year, 5, 12), 3_000),
            ("CODE 482913", T("demo.code"), "Ihr Bestätigungscode lautet 482913", inPass(4), 400),
            ("PAKETSHOP 418-22", T("demo.parcel"), "Paketshop\nAbholcode 418-22\nabholbereit bis #", date(year, 11, 23), 900),
            ("SENDUNG 7731", T("demo.tracking"), "Paketshop\nAbholcode 7731\nabholbereit bis #", date(year, 11, 14), 1_100),
            ("TISCH 19:30", T("demo.table"), "Trattoria\nReservierung für 2\nTisch am # 19:30", date(year, 11, 14), 1_000),
            ("HOTEL BERGEN", T("demo.hotel"), "Hotel Bergen\nReservierung\nAbreise #", date(year, 11, 6), 1_400),
            ("GUTSCHEIN -20 %", T("demo.voucher"), "Gutschein Buchhandlung\n20 % Rabatt\neinlösbar bis #", date(year, 10, 31), 1_300),
            ("PACKSTATION 105", T("demo.parcel2"), "Packstation 105\nAbholcode 4471\nLagerfrist bis #", date(year, 10, 5), 900),
            ("PARKSCHEIN A14", T("demo.parking"), "Parkticket Altstadt", date(year, 4, 2), 600),
            ("MUSEUM 2 ERW.", T("demo.museum"), "Museum Eintrittskarte\n#\n2 Erwachsene", date(year, 8, 22), 1_900),
        ]
        r.expired = expired.enumerated().compactMap { i, e in
            let captured = TextLanguage.calendar.date(byAdding: .day, value: -2, to: e.day) ?? e.day
            let c = TextLanguage.calendar.dateComponents([.year, .month, .day], from: e.day)
            let written = String(format: "%02d.%02d.%04d", c.day ?? 1, c.month ?? 1, c.year ?? 2026)
            guard let f = ExpiryParser.evaluate(text: e.text.replacingOccurrences(of: "#", with: written), captured: captured) else { return nil }
            return ExpiredShot(item: shot("demo-exp-\(i)", e.kb, captured, head: e.head), kind: f.kind, expiresOn: f.expiresOn,
                               dateFromText: f.dateFromText, confidence: f.confidence, headline: e.title, readDate: f.readDate)
        }

        // 41 Serien, zusammen ca. 1 GB zu löschen. Die größte (12. Okt., 7 Bilder) zeigt jeden Grund so, wie er im Bild zu sehen ist:
        // Nichts behauptet „Augen zu“, wo offene Augen zu sehen sind.
        var series: [PhotoSeries] = []
        func shotMetrics(_ sharpness: Double, _ brightness: Double) -> ShotMetrics {
            ShotMetrics(sharpness: sharpness, faceQuality: nil, eyesOpen: 0, faces: 0, brightness: brightness)
        }
        let park = [shotMetrics(410, 0.5), shotMetrics(1180, 0.5), shotMetrics(1260, 0.52), shotMetrics(820, 0.08),
                    shotMetrics(1100, 0.5), shotMetrics(990, 0.95), shotMetrics(300, 0.47)]
        func makeSeries(_ id: String, _ start: Date, _ metrics: [ShotMetrics], _ each: Int64) -> PhotoSeries {
            let best = SeriesGrouping.best(metrics)
            let members = metrics.enumerated().map { i, m -> SeriesMember in
                let reason = SeriesGrouping.rejectReason(m, best: metrics[best.index])
                let isFlawed = i != best.index && [ShotReason.blurry, .tooDark, .tooBright].contains(reason)
                return SeriesMember(item: photo("\(id)-\(i)", each + Int64(i) * 37_000, start.addingTimeInterval(Double(i) * 1.5),
                                                tone: 0.35 + Double(i % 3) * 0.08, flaw: isFlawed ? reason : nil), metrics: m)
            }
            return PhotoSeries.make(id: id, members: members)
                ?? PhotoSeries(id: id, members: members, keepIndex: best.index, keepReasons: best.reasons)
        }
        series.append(makeSeries("demo-ser-0", date(year, 10, 12, 16, 4), park, 8_000_000))
        for k in 1..<41 {
            let count = 2 + (k % 4)
            // Verschieden scharf, aber keines verwackelt: „Unscharf“ zeigt nur die größte Serie.
            let metrics = (0..<count).map { i -> ShotMetrics in
                let step = (i * 37 + k * 11) % 9
                return shotMetrics(Double(1_100 + step * 55), 0.5)
            }
            let m = 1 + (k % 11)
            series.append(makeSeries("demo-ser-\(k)", date(year, m, 1 + (k % 27), 10 + (k % 8), k % 60), metrics, 10_000_000))
        }
        r.series = series

        // 63 exakte Kopien in 21 Gruppen, zusammen 1.008 MB: (Kopien, Kilobyte je Bild, Monat, Tag, Motiv)
        let copies: [(extras: Int, kb: Int64, month: Int, day: Int, motif: Int)] = [
            (5, 24400, 10, 23, 7), (4, 22400, 8, 2, 14), (3, 26100, 5, 17, 6), (6, 12200, 11, 8, 9),
            (2, 28300, 2, 14, 8), (3, 18300, 7, 29, 1), (4, 13100, 9, 12, 12), (3, 16700, 3, 6, 11),
            (2, 24000, 6, 21, 15), (5, 9000, 10, 3, 4), (3, 14200, 4, 25, 13), (1, 26900, 1, 9, 8),
            (4, 9200, 8, 18, 5), (2, 17700, 11, 21, 0), (3, 11100, 5, 4, 10), (1, 28700, 7, 11, 4),
            (4, 7600, 2, 27, 7), (2, 14500, 9, 30, 6), (1, 26300, 3, 22, 9), (3, 8200, 6, 5, 5),
            (2, 11950, 1, 24, 11)
        ]
        r.duplicates = copies.enumerated().map { g, c in
            let taken = date(year, c.month, c.day, 9 + g % 10, (g * 17) % 60)
            return DuplicateGroup(items: (0...c.extras).map { i in
                photo("demo-dup-\(g)-\(i)", c.kb * 1000, taken, tone: 0.45, motif: c.motif)
            })
        }

        // Alte Screenshots (älter als 1 Jahr, ohne Datum), 361 MB
        let oldHeads = ["NOTIZ", "KARTE", "CHAT", "REZEPT", "SHOP", "SPIEL", "WETTER"]
        r.oldScreenshots = (0..<212).map { i in
            shot("demo-old-\(i)", 1_700 + Int64(i % 5), date(year - 2, 1 + (i % 12), 1 + (i % 28)), head: oldHeads[i % oldHeads.count])
        }
        // Bildschirmfoto „ungelesen“: Ein Teil ist noch nicht gelesen.
        if UserDefaults.standard.bool(forKey: "shotUnread") {
            r.unread = Set(r.oldScreenshots.enumerated().filter { $0.offset % 3 == 1 }.map(\.element.id))
            r.items = r.oldScreenshots
        }

        // Große Videos (9, zusammen 7,11 GB) – die wählt man selbst.
        let vids: [(String, Int64, Double, Int, Date, String)] = [
            ("vid-steg", 1_840, 252, 2160, date(year, 6, 22), T("demo.v.lake")),
            ("vid-essen", 1_210, 400, 2160, date(year, 9, 7), T("demo.v.wedding")),
            ("vid-markt", 890, 545, 1080, date(year, 7, 12), T("demo.v.market")),
            ("vid-berg", 760, 680, 1080, date(year, 10, 3), T("demo.v.hike")),
            ("vid-konzert", 720, 178, 2160, date(year, 5, 12), T("demo.v.concert")),
            ("vid-grado", 640, 72, 1080, date(year, 8, 14), T("demo.v.beach")),
            ("vid-schulweg", 410, 210, 1080, date(year, 9, 2), T("demo.v.timelapse")),
            ("vid-garten", 330, 160, 1080, date(year, 4, 19), T("demo.v.garden")),
            ("vid-rad", 310, 140, 1080, date(year, 6, 1), T("demo.v.bike")),
        ]
        r.videos = vids.map { v in
            LibItem(id: "demo-\(v.0)", bytes: v.1 * mb, date: v.4, isVideo: true, duration: v.2, pixelWidth: v.3 * 16 / 9,
                    pixelHeight: v.3,
                    demo: DemoLook(head: "", tone: 0.3, label: v.5, palette: Self.motif[v.0] ?? 0))
        }

        // Verwackelte Einzelfotos: jedes zeigt wirklich eine unscharfe Aufnahme.
        let shaken: [(motif: Int, kb: Int64, taken: Date)] = [
            (DemoMotif.shakyBike, 3_900, date(year, 11, 24, 16, 5)), (DemoMotif.shakyCandles, 4_200, date(year, 10, 31, 21, 40)),
            (DemoMotif.dog, 3_700, date(year, 8, 9, 10, 12)), (DemoMotif.cake, 4_000, date(year, 3, 15, 15, 30)),
        ]
        r.blurry = shaken.enumerated().map { i, s in photo("demo-blur-\(i)", s.kb * 1000, s.taken, tone: 0.4, flaw: .blurry, motif: s.motif) }

        // Durchgang: 112 Bilder im Monat, Bordkarte und Code zuerst.
        var month: [LibItem] = [r.expired[0].item, r.expired[5].item]
        // Gleichmäßig vom Monatsanfang bis jetzt (höchstens bis Monatsende), nichts in der Zukunft.
        let monthEnd = TextLanguage.calendar.date(byAdding: .month, value: 1, to: passStart) ?? now
        let step = min(now, monthEnd).timeIntervalSince(passStart) / 112
        for i in 0..<110 {
            let special = monthSpecials[i]
            month.append(photo("demo-month-\(i)", special?.bytes ?? Int64(2_200_000 + (i % 7) * 400_000),
                               passStart.addingTimeInterval(Double(110 - i) * step),
                               tone: 0.3 + Double(i % 5) * 0.1, flaw: special?.flaw, motif: special?.motif))
        }
        r.items += month
        r.scannedCount = 8_412
        r.scannedBytes = 38_000_000_000
        r.scannedIsEstimate = true
        r.scannedAt = clock(now)
        return r
    }

    /// Aufgeräumte Mediathek ohne einen einzigen Vorschlag (Bildschirmfoto, `-shotState empty`).
    static func empty(now: Date = DemoLibrary.today) -> LibraryReport {
        var r = LibraryReport()
        r.passMonth = PassMonth.preset(now: now)
        // Vierzehn verschiedene Motive: Gleiche Bilder nebeneinander sähen aus wie übersehene Kopien.
        let motifs = [11, 1, 6, 12, 3, 0, 9, 15, 13, 7, 4, 14, 8, 5]
        r.items = motifs.enumerated().map { i, motif in
            photo("demo-month-\(i)", 2_600_000, r.passMonth.addingTimeInterval(Double(14 - i) * 3_600), tone: 0.4, motif: motif)
        }
        r.scannedCount = 1_204
        r.scannedBytes = 3_900_000_000
        r.scannedIsEstimate = true
        r.scannedAt = clock(now)
        return r
    }

    /// Welches Beispielfoto zu welchem Beispielvideo passt (Nummer in `DemoMotif.all`).
    private static let motif = ["vid-steg": DemoMotif.lake, "vid-essen": DemoMotif.dinner, "vid-markt": DemoMotif.market, "vid-berg": DemoMotif.hike,
                                "vid-konzert": DemoMotif.concert, "vid-grado": DemoMotif.boat, "vid-schulweg": DemoMotif.beetle,
                                "vid-garten": DemoMotif.balcony, "vid-rad": DemoMotif.bike]

    /// Beispiel für „Ich“: 6,10 GB seit September.
    static func ledger(now: Date = DemoLibrary.today) -> Ledger {
        var l = Ledger()
        let cal = TextLanguage.calendar
        let year = cal.component(.year, from: now)
        l.record(bytes: 2_200_000_000, count: 148, area: .series, now: date(year, 9, 20))
        l.record(bytes: 1_900_000_000, count: 142, area: .duplicates, now: date(year, 10, 11))
        l.record(bytes: 1_720_000_000, count: 4, area: .videos, now: date(year, 11, 2))
        // Laufender Monat: 38 Bilder, so viele wie auch im Gratis-Zähler stehen.
        l.record(bytes: 24_000_000, count: 12, area: .expired, now: now)
        l.record(bytes: 256_000_000, count: 26, area: .series, now: now)
        return l
    }

    /// Bilder im Durchgang, die auf den Fotos zu sehen sind: Größe, Motiv, Mangel. Zusammen mit Bordkarte und Code sind neun
    /// Vorgemerkte 29 MB groß und alle zwölf 36 MB. Jedes vorgemerkte Foto zeigt, warum es geht; kein gutes Bild steht auf dem Stapel.
    private static let monthSpecials: [Int: (bytes: Int64, motif: Int, flaw: ShotReason?)] = [
        4: (3_900_000, DemoMotif.shakyBike, .blurry), 5: (4_100_000, DemoMotif.bread, .tooBright),
        6: (3_600_000, DemoMotif.boat, .tooDark), 11: (3_800_000, DemoMotif.market, .tooBright),
        15: (3_700_000, DemoMotif.cake, .blurry), 18: (3_500_000, DemoMotif.mountains, .tooDark),
        22: (3_900_000, DemoMotif.shakyCandles, .blurry), 23: (3_400_000, DemoMotif.snow, nil),
        39: (2_200_000, DemoMotif.bike, .tooBright), 64: (2_500_000, DemoMotif.pasta, .tooDark), 95: (2_300_000, DemoMotif.balcony, .tooBright),
    ]

    /// Plätze im Durchgang, die vorgemerkt sind: nach 25 Entscheidungen neun, am Ende zwölf.
    static let markedPlaces = [0, 1, 6, 7, 8, 13, 17, 20, 24]
    static let markedAtTheEnd = markedPlaces + [41, 66, 97]
    static let decidedPlaces = 25

    /// Was auf dem Bildschirmfoto „Gelöscht“ (`-shotBalance YES`) gelöscht wurde: alle Vorschläge aus den Serien.
    static func deleted(_ r: LibraryReport) -> [LibItem] { r.proposal(.series) }

    /// Für dasselbe Foto: zuerst je Motiv ein Bild, dann der Rest. Sonst stünden zwei fast gleiche Torten unter „beste Bilder“.
    static func varied(_ items: [LibItem]) -> [LibItem] {
        var seen = Set<Int>()
        var first: [LibItem] = [], rest: [LibItem] = []
        for item in items {
            let motif = item.demo?.palette ?? 0
            if seen.insert(motif).inserted { first.append(item) } else { rest.append(item) }
        }
        return first + rest
    }
}
