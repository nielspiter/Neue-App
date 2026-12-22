import Foundation

/// Beispieldaten für Bildschirmfotos (`-seedDemo YES`), ohne Fotozugriff.
/// Bordkarte VIE→BER, Abholcode Paketshop 418-22, Konzert Stadthalle 12.5., zusammen 2,4 GB.
enum DemoLibrary {
    static var isOn: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    private static let mb: Int64 = 1_000_000

    static func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0, _ s: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min, second: s)) ?? .now
    }

    private static func shot(_ id: String, _ kb: Int64, _ date: Date, head: String) -> LibItem {
        LibItem(id: id, bytes: kb * 1000, date: date, isVideo: false, duration: 0, pixelWidth: 1179, pixelHeight: 2556,
                isScreenshot: true, demo: DemoLook(head: head, tone: 0.8))
    }

    private static func photo(_ id: String, _ bytes: Int64, _ date: Date, tone: Double) -> LibItem {
        LibItem(id: id, bytes: bytes, date: date, isVideo: false, duration: 0, pixelWidth: 4032, pixelHeight: 3024,
                demo: DemoLook(head: "", tone: tone, palette: palette(for: id)))
    }

    /// Feste Farbwelt je Motiv (Serie, Kopien-Gruppe) bzw. je Bild im Durchgang; ohne `hashValue`, damit sie bei jedem Start gleich ist.
    static func palette(for id: String) -> Int {
        let parts = id.split(separator: "-")
        let key = id.hasPrefix("demo-month") || parts.count < 2 ? id : parts.dropLast().joined(separator: "-")
        return key.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0xFFFF } % 7
    }

    static func report(now: Date = .now) -> LibraryReport {
        var r = LibraryReport()
        let year = Calendar.current.component(.year, from: now)
        // Monat des Durchgangs: Bordkarte und Code liegen darin, damit sie dort vorkommen und sicher vorbei sind.
        let passStart = PassMonth.preset(now: now)
        r.passMonth = passStart
        func inPass(_ day: Int) -> Date { Calendar.current.date(byAdding: .day, value: day - 1, to: passStart) ?? passStart }

        // Abgelaufene Screenshots (14). Art, Datum und „sicher“ kommen aus der echten Erkennung, nicht aus einer Vorgabe:
        // Was hier „sicher vorbei“ heißt, würde die App bei einem gleichen Screenshot auch so sagen.
        let expired: [(head: String, title: String, text: String, day: Date, kb: Int64)] = [
            ("OS 211 VIE-BER", T("demo.boarding"), "Bordkarte\nFlug OS 211\nVIE nach BER\n#\nGate C36\nSitz 14A\n06:55", inPass(3), 2_100),
            ("OS 212 BER-VIE", T("demo.boarding2"), "Bordkarte\nFlug OS 212\nBER nach VIE\n#\nGate B7\nSitz 9C\n18:20", date(year, 11, 6), 2_000),
            ("ÖBB WIEN-GRAZ", T("demo.train"), "Fahrkarte\nWien nach Graz\nAbfahrt # 08:58\nWagen 23 Platz 61", date(year, 10, 18), 1_800),
            ("KINO 7 REIHE F", T("demo.cinema"), "Kino Ticket\nVorstellung # 20:15\nSaal 7 Reihe F Platz 12", date(year, 10, 4), 2_200),
            ("STADTHALLE 12.5.", T("demo.concert"), "Stadthalle Wien\nKonzert Ticket\nEinlass # 19:00\nReihe 7 Platz 12", date(year, 5, 12), 3_000),
            ("CODE 482913", T("demo.code"), "Ihr Bestätigungscode lautet 482913", inPass(4), 400),
            ("PAKETSHOP 418-22", T("demo.parcel"), "Paketshop\nAbholcode 418-22\nabholbereit bis #", date(year, 11, 23), 900),
            ("SENDUNG 00340", T("demo.tracking"), "Sendungsnummer 00340\nAbholung bis #", date(year, 11, 14), 1_100),
            ("TISCH 19:30", T("demo.table"), "Trattoria\nReservierung für 2\nTisch am # 19:30", date(year, 11, 14), 1_000),
            ("HOTEL BERGEN", T("demo.hotel"), "Hotel Bergen\nReservierung\nAbreise #", date(year, 11, 6), 1_400),
            ("GUTSCHEIN -20 %", T("demo.voucher"), "Gutschein Buchhandlung\n20 % Rabatt\neinlösbar bis #", date(year, 10, 31), 1_300),
            ("PACKSTATION 105", T("demo.parcel2"), "Packstation 105\nAbholcode 4471\nLagerfrist bis #", date(year, 10, 5), 900),
            ("PARKSCHEIN A14", T("demo.parking"), "Parkticket Altstadt", date(year, 4, 2), 600),
            ("MUSEUM 2 ERW.", T("demo.museum"), "Museum Eintrittskarte\n#\n2 Erwachsene", date(year, 8, 22), 1_900),
        ]
        r.expired = expired.enumerated().compactMap { i, e in
            let captured = Calendar.current.date(byAdding: .day, value: -2, to: e.day) ?? e.day
            let c = Calendar.current.dateComponents([.year, .month, .day], from: e.day)
            let written = String(format: "%02d.%02d.%04d", c.day ?? 1, c.month ?? 1, c.year ?? 2026)
            guard let f = ExpiryParser.evaluate(text: e.text.replacingOccurrences(of: "#", with: written), captured: captured) else { return nil }
            return ExpiredShot(item: shot("demo-exp-\(i)", e.kb, captured, head: e.head), kind: f.kind, expiresOn: f.expiresOn,
                               dateFromText: f.dateFromText, confidence: f.confidence, headline: e.title, readDate: f.readDate)
        }

        // 41 Serien, zusammen ca. 1,48 GB, die erste ist „Seeufer, 12. Okt.“ mit 7 Bildern.
        var series: [PhotoSeries] = []
        let seeufer: [ShotMetrics] = [
            ShotMetrics(sharpness: 410, faceQuality: 0.41, eyesOpen: 1, faces: 1, brightness: 0.5),
            ShotMetrics(sharpness: 820, faceQuality: 0.48, eyesOpen: 0, faces: 1, brightness: 0.5),
            ShotMetrics(sharpness: 1260, faceQuality: 0.71, eyesOpen: 1, faces: 1, brightness: 0.52),
            ShotMetrics(sharpness: 300, faceQuality: 0.35, eyesOpen: 1, faces: 1, brightness: 0.47),
            ShotMetrics(sharpness: 1180, faceQuality: 0.66, eyesOpen: 1, faces: 1, brightness: 0.5),
            ShotMetrics(sharpness: 990, faceQuality: 0.52, eyesOpen: 0, faces: 1, brightness: 0.49),
            ShotMetrics(sharpness: 520, faceQuality: 0.44, eyesOpen: 1, faces: 1, brightness: 0.5),
        ]
        func makeSeries(_ id: String, _ start: Date, _ metrics: [ShotMetrics], _ each: Int64) -> PhotoSeries {
            let members = metrics.enumerated().map { i, m in
                SeriesMember(item: photo("\(id)-\(i)", each + Int64(i) * 37_000, start.addingTimeInterval(Double(i) * 1.5),
                                         tone: 0.35 + Double(i % 3) * 0.08), metrics: m)
            }
            let best = SeriesGrouping.best(metrics)
            return PhotoSeries.make(id: id, members: members)
                ?? PhotoSeries(id: id, members: members, keepIndex: best.index, keepReasons: best.reasons)
        }
        series.append(makeSeries("demo-ser-0", date(year, 10, 12, 16, 4), seeufer, 3_400_000))
        for k in 1..<41 {
            let count = 2 + (k % 4)
            let metrics = (0..<count).map { i in
                ShotMetrics(sharpness: Double(400 + ((i * 37 + k * 11) % 9) * 110), faceQuality: k % 3 == 0 ? nil : 0.5,
                            eyesOpen: 1, faces: k % 3 == 0 ? 0 : 1, brightness: 0.5)
            }
            let m = 1 + (k % 11)
            series.append(makeSeries("demo-ser-\(k)", date(year, m, 1 + (k % 27), 10 + (k % 8), k % 60), metrics, 10_000_000))
        }
        r.series = series

        // 63 exakte Kopien (ca. 640 MB)
        r.duplicates = (0..<21).map { g in
            let d = date(year, 1 + (g % 11), 3 + g, 9)
            let size = Int64(13_400_000 + g * 260_000)
            return DuplicateGroup(items: (0..<4).map { photo("demo-dup-\(g)-\($0)", size, d, tone: 0.45) })
        }

        // Alte Screenshots (älter als 1 Jahr, ohne Datum), ca. 250 MB
        let oldHeads = ["NOTIZ", "KARTE", "CHAT", "REZEPT", "SHOP", "SPIEL", "WETTER"]
        r.oldScreenshots = (0..<212).map { i in
            shot("demo-old-\(i)", 1_700 + Int64(i % 5), date(year - 2, 1 + (i % 12), 1 + (i % 28)), head: oldHeads[i % oldHeads.count])
        }
        // Bildschirmfoto „ungelesen“: Ein Teil ist noch nicht gelesen.
        if UserDefaults.standard.bool(forKey: "shotUnread") {
            r.unread = Set(r.oldScreenshots.enumerated().filter { $0.offset % 3 == 1 }.map(\.element.id))
            r.items = r.oldScreenshots
        }

        // Große Videos (9, zusammen 6,5 GB) – die wählt man selbst.
        let vids: [(String, Int64, Double, Int, Date, Bool, String)] = [
            ("vid-oma", 1_840, 252, 2160, date(year, 6, 22), false, T("demo.v.birthday")),
            ("vid-hochzeit", 1_210, 400, 2160, date(year, 9, 7), false, T("demo.v.wedding")),
            ("vid-kita", 890, 545, 1080, date(year, 7, 12), false, T("demo.v.kita")),
            ("vid-screen", 760, 680, 1080, date(year, 10, 3), true, ""),
            ("vid-konzert", 720, 178, 2160, date(year, 5, 12), false, T("demo.v.concert")),
            ("vid-grado", 640, 72, 1080, date(year, 8, 14), false, T("demo.v.beach")),
            ("vid-schulweg", 410, 210, 1080, date(year, 9, 2), false, T("demo.v.timelapse")),
            ("vid-garten", 330, 160, 1080, date(year, 4, 19), false, T("demo.v.garden")),
            ("vid-rad", 310, 140, 1080, date(year, 6, 1), false, T("demo.v.bike")),
        ]
        r.videos = vids.map { v in
            LibItem(id: "demo-\(v.0)", bytes: v.1 * mb, date: v.4, isVideo: true, duration: v.2, pixelWidth: v.3 * 16 / 9,
                    pixelHeight: v.3, isScreenRecording: v.5,
                    demo: DemoLook(head: v.5 ? "SPIEL" : "", tone: 0.3, label: v.6, palette: Self.motif[v.0] ?? 0))
        }

        // Durchgang: 112 Bilder im Monat, Bordkarte und Code zuerst.
        var month: [LibItem] = [r.expired[0].item, r.expired[5].item]
        // Gleichmäßig vom Monatsanfang bis jetzt (höchstens bis Monatsende), nichts in der Zukunft.
        let monthEnd = Calendar.current.date(byAdding: .month, value: 1, to: passStart) ?? now
        let step = min(now, monthEnd).timeIntervalSince(passStart) / 112
        for i in 0..<110 {
            month.append(photo("demo-month-\(i)", Int64(2_200_000 + (i % 7) * 400_000), passStart.addingTimeInterval(Double(110 - i) * step),
                               tone: 0.3 + Double(i % 5) * 0.1))
        }
        r.items += month
        r.scannedCount = 8_412
        r.scannedBytes = 38_000_000_000
        r.scannedIsEstimate = true
        r.scannedAt = now
        return r
    }

    /// Aufgeräumte Mediathek ohne einen einzigen Vorschlag (Bildschirmfoto, `-shotState empty`).
    static func empty(now: Date = .now) -> LibraryReport {
        var r = LibraryReport()
        r.passMonth = PassMonth.preset(now: now)
        r.items = (0..<14).map { photo("demo-month-\($0)", 2_600_000, r.passMonth.addingTimeInterval(Double(14 - $0) * 3_600), tone: 0.4) }
        r.scannedCount = 1_204
        r.scannedBytes = 3_900_000_000
        r.scannedIsEstimate = true
        r.scannedAt = now
        return r
    }

    /// Welches Beispielfoto zu welchem Beispielvideo passt (Nummer in `DemoThumb.photos`).
    private static let motif = ["vid-oma": 5, "vid-hochzeit": 0, "vid-kita": 4, "vid-konzert": 3, "vid-grado": 6, "vid-schulweg": 1,
                                "vid-garten": 6, "vid-rad": 2]

    /// Bilanz-Beispiel: 6,1 GB seit September.
    static func ledger(now: Date = .now) -> Ledger {
        var l = Ledger()
        let cal = Calendar.current
        let year = cal.component(.year, from: now)
        l.record(bytes: 1_600_000_000, count: 210, area: .series, now: date(year, 9, 20))
        l.record(bytes: 1_400_000_000, count: 160, area: .duplicates, now: date(year, 10, 11))
        l.record(bytes: 1_200_000_000, count: 3, area: .videos, now: date(year, 11, 2))
        l.record(bytes: 38_000_000, count: 12, area: .expired, now: now)
        l.record(bytes: 980_000_000, count: 118, area: .series, now: now)
        l.record(bytes: 890_000_000, count: 2, area: .videos, now: now)
        return l
    }

    /// Beispiel-Löschung für das Bildschirmfoto der Bilanz (`-shotBalance YES`).
    static func deletion(remaining: ByteSum) -> DeletionResult {
        DeletionResult(bytes: 1_908_000_000, count: 132, area: nil, date: .now, lines: [
            DeletionLine(title: T("balance.line.count", AreaKind.series.title, 118), bytes: 980_000_000),
            DeletionLine(title: T("balance.line.count", T("balance.line.videos"), 2), bytes: 890_000_000),
            DeletionLine(title: T("demo.concert"), bytes: 5_100_000),
            DeletionLine(title: T("demo.boarding"), bytes: 4_200_000),
            DeletionLine(title: T("demo.parcel"), bytes: 3_100_000),
            DeletionLine(title: T("balance.line.count", AreaKind.expired.title, 9), bytes: 25_600_000),
        ], remaining: remaining)
    }
}
