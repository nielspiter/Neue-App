import SwiftUI
import SwiftData
import PhotoCore

/// Startargumente für automatische Bildschirmfotos (`screenshots.txt`).
enum ScreenshotSupport {
    /// `-shotStage …` ist gesetzt: Die App läuft für ein Foto.
    static var isShot: Bool { UserDefaults.standard.object(forKey: "shotStage") != nil }
    /// `-startTab map|log|sit|me`
    static var startTab: String {
        let raw = UserDefaults.standard.string(forKey: "startTab") ?? "map"
        return ["map", "log", "sit", "me"].contains(raw) ? raw : "map"
    }
    /// `-seedDemo YES` legt das Beispiel-Revier an und ersetzt dabei alte Beispieldaten.
    static var seedDemo: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }
    /// `-shotOpen menu|harvest|harvestFilled|sighting|facility|facilityFilled|seat|seatBest|seatRunning|draw|wind|about|data|editHarvest|logSightings|logSittings`
    static var open: String? { UserDefaults.standard.string(forKey: "shotOpen") }
    /// `-shotHour last`: letzte volle Stunde vor dem Lichtende gewählt.
    static var lastHour: Bool { UserDefaults.standard.string(forKey: "shotHour") == "last" }
    /// `-shotOffline YES`: zeigt die App wie ohne Netz.
    static var offline: Bool { UserDefaults.standard.bool(forKey: "shotOffline") }
    /// `-shotScroll YES`: Bezahlseite bis zum Ende gerollt.
    static var scrolled: Bool { UserDefaults.standard.bool(forKey: "shotScroll") }

    /// Fotos zeigen immer den 20. Dezember des laufenden Jagdjahres, 9:41 wie in der Statusleiste. So passen Licht, Wind und Strecke zusammen.
    static var now: Date {
        let d = Date()
        guard isShot else { return d }
        let year = HuntingYear.startYear(of: d)
        return Calendar.current.date(from: DateComponents(year: year, month: 12, day: 20, hour: 9, minute: 41)) ?? d
    }

    /// Das Beispiel-Revier liegt in Hessen: Fotos rechnen in deutscher Zeit, auch wenn der Rechner woanders steht. Vor allem anderen aufrufen.
    static func prepare() {
        #if DEBUG
        guard isShot else { return }
        setenv("TZ", "Europe/Berlin", 1)
        NSTimeZone.resetSystemTimeZone()
        #endif
    }
}

/// Beispiel-Revier für Bildschirmfotos und den ersten Blick (Vogelsberg, Hessen; frei erfundene Namen und Zahlen).
enum DemoData {
    static let center = Coord(lat: 50.5050, lon: 9.2400)

    private static func p(_ dLat: Double, _ dLon: Double) -> Coord { Coord(lat: center.lat + dLat, lon: center.lon + dLon) }

    static let boundary: [Coord] = [
        p(0.0068, -0.0116), p(0.0084, -0.0061), p(0.0088, 0.0008), p(0.0095, 0.0059), p(0.0075, 0.0121), p(0.0042, 0.0112), p(0.0005, 0.0143),
        p(-0.0041, 0.0143), p(-0.0076, 0.0090), p(-0.0066, 0.0028), p(-0.0090, -0.0008), p(-0.0091, -0.0090), p(-0.0061, -0.0141),
        p(-0.0011, -0.0107), p(0.0023, -0.0138)
    ]

    struct Place {
        /// `demo.<key>` ist der Name in der App-Sprache.
        let key: String
        let kind: FacilityKind
        let coord: Coord
        let winds: [WindDir]

        var name: String { T("demo.\(key)") }
    }

    /// `seat` zeigt den Sitz mit knappem Wind, `seatBest` und der Abschuss den passenden.
    static var photoSeat: String { T("demo.stream") }
    static var bestSeat: String { T("demo.oak") }

    static let seats: [Place] = [
        Place(key: "oak", kind: .pulpit, coord: p(0.0045, -0.0060), winds: [.sw, .w, .s]),
        Place(key: "meadow", kind: .highSeat, coord: p(0.0060, 0.0070), winds: [.n, .ne]),
        Place(key: "stream", kind: .highSeat, coord: p(-0.0020, 0.0040), winds: [.w, .nw]),
        Place(key: "thicket", kind: .highSeat, coord: p(-0.0055, -0.0070), winds: [.sw, .s]),
        Place(key: "bait", kind: .bait, coord: p(-0.0005, -0.0030), winds: []),
        Place(key: "wallow", kind: .water, coord: p(-0.0045, 0.0090), winds: [])
    ]

    /// Beispiel-Vorhersage für Fotos: Südwest 3, eine Stunde vor der letzten Südwest 4, in der letzten vollen Stunde vor dem Lichtende West 4.
    static func hours(after now: Date, calendar: Calendar = .current) -> [WindStore.HourWind] {
        guard let dusk = Astro.day(now, lat: center.lat, lon: center.lon, calendar: calendar).civilDusk,
              let last = calendar.dateInterval(of: .hour, for: dusk)?.start, let first = calendar.dateInterval(of: .hour, for: now)?.start else { return [] }
        return stride(from: first.timeIntervalSince1970, through: last.timeIntervalSince1970, by: 3600).map { time in
            let date = Date(timeIntervalSince1970: time)
            if date == last { return WindStore.HourWind(date: date, direction: .w, strength: 4) }
            return WindStore.HourWind(date: date, direction: .sw, strength: last.timeIntervalSince(date) <= 3600 ? 4 : 3)
        }
    }

    @MainActor
    static func seedIfNeeded(_ context: ModelContext) {
        // Fotos laufen nacheinander in derselben App: Jedes beginnt leer oder mit frischen Beispieldaten in seiner Sprache. Nie außerhalb der Fotos.
        #if DEBUG
        guard ScreenshotSupport.isShot || ScreenshotSupport.seedDemo else { return }
        if ScreenshotSupport.isShot { try? Wipe.entries(in: context) }
        guard ScreenshotSupport.seedDemo, ((try? context.fetchCount(FetchDescriptor<Revier>())) ?? 0) == 0 else { return }
        let revier = Revier(name: T("demo.revier"), boundary: boundary)
        context.insert(revier)
        var ids: [String: UUID] = [:]
        for seat in seats {
            let f = Facility(name: seat.name, kind: seat.kind, at: seat.coord, goodWinds: seat.winds, revierID: revier.id)
            context.insert(f)
            ids[seat.key] = f.id
        }
        let cal = Calendar.current
        let year = HuntingYear.startYear(of: ScreenshotSupport.now)
        func day(_ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
            cal.date(from: DateComponents(year: year, month: m, day: d, hour: h, minute: min)) ?? ScreenshotSupport.now
        }
        // Das Kitz immer vor der Ricke: Führende Muttertiere sind geschützt.
        let harvests: [(Species, Sex, AgeClass, Double?, Date, String, Coord, WindDir)] = [
            // Das Stück lag 180 m vom Sitz: Ort und Sitz sind zweierlei.
            (.schwarzwild, .female, .yearling, 42, day(12, 19, 16, 34), "oak", p(0.0050, -0.0085), .w),
            (.reh, .female, .yearling, 14, day(12, 2, 16, 31), "oak", p(0.0065, -0.0024), .w),
            (.schwarzwild, .male, .yearling, 38, day(11, 28, 16, 48), "stream", p(-0.0002, 0.0056), .nw),
            (.fuchs, .male, .adult, nil, day(11, 21, 7, 40), "thicket", p(-0.0039, -0.0056), .sw),
            (.reh, .female, .adult, 16, day(11, 9, 16, 58), "meadow", p(0.0072, 0.0088), .n),
            (.reh, .female, .young, 9, day(11, 9, 16, 50), "meadow", p(0.0078, 0.0058), .n),
            (.schwarzwild, .female, .young, 21, day(10, 17, 18, 20), "stream", p(-0.0005, 0.0018), .w),
            (.reh, .male, .adult, 17, day(5, 12, 5, 50), "oak", p(0.0057, -0.0085), .s)
        ]
        for (s, x, a, w, d, seat, coord, blows) in harvests {
            let h = Harvest(species: s, sex: x, age: a, date: d, at: coord)
            h.weightKg = w
            h.facilityID = ids[seat]
            h.revierID = revier.id
            h.wind = blows
            context.insert(h)
        }
        let sightings: [(Species, Int, Date, String, Coord)] = [
            (.reh, 3, day(12, 8, 16, 10), "oak", p(0.0016, -0.0045)),
            (.schwarzwild, 2, day(11, 20, 17, 20), "stream", p(-0.0050, 0.0028)),
            (.rotwild, 1, day(12, 1, 7, 30), "thicket", p(-0.0040, -0.0090)),
            (.fuchs, 1, day(11, 30, 16, 45), "meadow", p(0.0030, 0.0088))
        ]
        for (s, n, d, seat, coord) in sightings {
            let v = Sighting(species: s, count: n, date: d, at: coord)
            v.facilityID = ids[seat]
            v.revierID = revier.id
            context.insert(v)
        }
        try? context.save()
        #endif
    }
}

/// Auswahlpille (Geschlecht, Alter, Windrichtung): gewählt mit schwarzem Rand, sonst ruhig grau.
struct SelectChip: View {
    let title: String
    let selected: Bool
    /// Ganze Breite der Rasterzelle ausfüllen.
    var fills = false
    let action: () -> Void

    var body: some View {
        Button { Haptics.tick(); action() } label: {
            Text(title).jk(15, selected ? .semibold : .medium)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 11)
                .padding(.vertical, 8)
                .frame(maxWidth: fills ? .infinity : nil, minHeight: 44)
                .foregroundStyle(AppRecipe.ink)
                .jkChoice(selected, radius: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Wind in Kurzform: „SW 3“, ohne gewählte Stärke nur „SW“.
enum WindText {
    static func short(_ dir: WindDir, _ strength: Int?) -> String {
        strength.map { "\(dir.title)\u{00A0}\($0)" } ?? dir.title
    }

    /// „aus SW 3“: Überall steht dabei, dass die Richtung die Herkunft des Windes ist. Französisch kürzt vor E und O („d’O“).
    static func from(_ dir: WindDir, _ strength: Int? = nil, language: String = LanguageChoice.effective) -> String {
        word(dir, language: language) + short(dir, strength)
    }

    /// Nur das Wort davor, mit geschütztem Leerzeichen: „aus “.
    static func word(_ dir: WindDir, language: String = LanguageChoice.effective) -> String {
        language == "fr" && [.e, .w].contains(dir) ? "d’" : T("wind.from.short") + "\u{00A0}"
    }

    /// Vorgelesen: „Wind aus Südwesten, Stärke 3“.
    static func spoken(_ dir: WindDir, _ strength: Int?) -> String {
        strength.map { T("wind.spoken.strength", dir.longTitle, $0) } ?? T("wind.spoken", dir.longTitle)
    }
}

/// Zustand mit Zeichen und Wort: „passt bis 16:59“.
struct FitLabel: View {
    let fit: WindFit
    let text: String
    var size: CGFloat = 15

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: size > 20 ? 7 : 6) {
            if let symbol = fit.symbol { Image(systemName: symbol).accessibilityHidden(true) }
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .jk(size, .semibold)
        .foregroundStyle(AppRecipe.color(fit))
    }
}

extension Astro.LightStatus {
    /// „Büchsenlicht bis 16:00“, vor Tagesanbruch „ab 7:38“, abends „wieder ab 7:38“.
    var line: String {
        switch self {
        case .before(let dawn): return T("light.from", dawn.clock)
        case .until(let dusk): return T("light.until", dusk.clock)
        case .over(let next): return next.map { T("light.again", $0.clock) } ?? T("light.over")
        }
    }
}

/// Pflicht-Hinweis von Apple Wetter: Zeichen und Verweis auf die Datenquellen, überall dort, wo Apple-Wind steht.
struct WeatherCredit: View {
    @Environment(WindStore.self) private var wind
    @Environment(\.colorScheme) private var scheme
    private static let legalPage = URL(string: "https://weatherkit.apple.com/legal-attribution.html")!

    var body: some View {
        HStack(spacing: 8) {
            if let a = wind.attribution {
                AsyncImage(url: scheme == .dark ? a.combinedMarkDarkURL : a.combinedMarkLightURL) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    fallback
                }
                .frame(height: 12)
                .accessibilityLabel("Apple Weather")
            } else {
                fallback
            }
            Link(destination: wind.attribution?.legalPageURL ?? Self.legalPage) {
                Text(T("wind.legal")).underline()
                    // Tippfläche 44, ohne die Zeile höher zu machen.
                    .padding(.vertical, 14).padding(.trailing, 10)
                    .contentShape(Rectangle())
                    .padding(.vertical, -14)
            }
        }
        .jk(11)
        .foregroundStyle(AppRecipe.muted)
        .fixedSize(horizontal: true, vertical: false)
    }

    private var fallback: some View {
        Text("\u{F8FF} Weather").fontWeight(.semibold).foregroundStyle(AppRecipe.ink)
    }
}

/// Hinweis unter gezeichneten Revieren: Das Kartenbild kommt von Apple, der Zuschnitt schneidet dessen eigenes Zeichen ab.
struct MapCredit: View {
    var body: some View {
        Text(T("map.credit")).jk(11).foregroundStyle(AppRecipe.muted).lineLimit(1).minimumScaleFactor(0.7)
    }
}

/// Zeichen einer Einrichtung auf der Karte. Der empfohlene Sitz trägt Hochsitz, Haken und schwarzen Ring; alle anderen nur ihr Urteil als Zeichen,
/// einen kurzen Pfeil für den Zug des Geruchs und den Namen; was sich heute noch ändert, erst aus der Nähe. Andere Einrichtungen sind ein kleiner Ring,
/// bei sehr großer Schrift eine Scheibe mit ihrem Zeichen. Die Tippfläche ist größer als das Zeichen (Handschuhe).
struct FacilityPin: View {
    let facility: Facility
    let wind: WindDir?
    /// Der Tag dieses Sitzes ab der gewählten Stunde.
    let outlook: SeatOutlook
    /// Der Sitz, von dem unten die Rede ist.
    var isChosen = false
    /// Nah genug für die zweite Zeile und die Namen der anderen Einrichtungen.
    var isNear = false
    /// Lage der Beschriftung unter dem Zeichen, `nil` = kein Platz.
    var name: NameLayout.Spot?
    /// Geruchsfahne in Bildpunkten, `nil` = keine.
    var plume: ScentPlumeView?
    /// Alle anderen Sitze: nur wohin der Geruch zieht, `nil` = kein Pfeil.
    var drift: CGVector?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Halber Durchmesser der Scheibe ohne Ring und Rand.
    static func disc(isChosen: Bool, hasFit: Bool, large: Bool) -> CGFloat {
        if isChosen { return large ? 28 : 22 }
        // Ohne Wind gibt es kein Urteil: Dann steht der Hochsitz da und braucht mehr Platz.
        return large ? 17 : hasFit ? 12 : 17
    }

    /// Halber Durchmesser mit Ring oder Rand.
    static func radius(isSeat: Bool, isChosen: Bool, hasFit: Bool, large: Bool) -> CGFloat {
        guard isSeat else { return large ? 16 : 6.5 }
        return disc(isChosen: isChosen, hasFit: hasFit, large: large) + (isChosen ? 6 : 2)
    }

    /// Eine Zeile der Beschriftung.
    struct Line: Equatable {
        let text: String
        let size: CGFloat
        var isNote = false

        var weight: UIFont.Weight { isNote ? .medium : .semibold }
        var box: CGSize { (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]) }
    }

    /// Name, darunter eine Zeile in derselben Richtung wie das Zeichen: „Passt bis 16 Uhr“, „Passt ab 16 Uhr“, „Braucht N/NO“.
    /// Beim gewählten Sitz steht alles Weitere im Blatt.
    static func lines(_ f: Facility, outlook: SeatOutlook, wind: WindDir?, isChosen: Bool, isNear: Bool, large: Bool) -> [Line] {
        // Bei sehr großer Schrift nur die Namen: Farbe und Zeichen sagen, ob der Wind passt, der Rest steht nach dem Antippen.
        // Kirrung, Suhle und Kamera heißen erst aus der Nähe: Von weitem zählen nur die Sitze.
        guard f.kind.isSeat else { return !isNear ? [] : [Line(text: f.name, size: large ? 18 : 11.5)] }
        var result = [Line(text: f.name, size: large ? 22 : isChosen ? 17 : 14)]
        if !isChosen, !large, isNear, let note = SeatText.mapLine(outlook, good: f.goodWinds, wind: wind) {
            result.append(Line(text: note, size: 13, isNote: true))
        }
        return result
    }

    /// Wo die ganze Beschriftung keinen Platz hat: nur der Name, bei sehr großer Schrift der Name kleiner.
    private static let smallName: CGFloat = 18
    static func shortened(_ lines: [Line], large: Bool) -> [Line] {
        lines.prefix(1).map { large ? Line(text: $0.text, size: min($0.size, smallName)) : $0 }
    }
    static func shortSize(_ lines: [Line], large: Bool) -> CGSize { size(shortened(lines, large: large)) }

    static func size(_ lines: [Line]) -> CGSize {
        let boxes = lines.map(\.box)
        return CGSize(width: boxes.map(\.width).max() ?? 0, height: boxes.map(\.height).reduce(0, +))
    }

    var body: some View {
        let isSeat = facility.kind.isSeat, large = typeSize.isAccessibilitySize
        let fit = isSeat ? outlook.fit : .unknown
        let disc = Self.disc(isChosen: isChosen, hasFit: fit != .unknown, large: large)
        let touch: CGFloat = isChosen ? (large ? 70 : 56) : 52
        Group {
            if !isSeat, large {
                // Findet der Name keinen Platz, sagt das Zeichen, was hier steht.
                Image(systemName: facility.kind.symbol).font(.system(size: 14, weight: .semibold)).foregroundStyle(AppRecipe.ink)
                    .frame(width: 30, height: 30)
                    .background(AppRecipe.page, in: Circle())
                    .overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: 2))
            } else if !isSeat {
                Circle().fill(AppRecipe.page).overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: 2)).frame(width: 13, height: 13)
            } else if isChosen || fit == .unknown {
                SeatPin(fit: fit, radius: disc, markLeads: SeatPin.markLeads(wind), isChosen: isChosen)
            } else {
                Canvas { ctx, size in WindArt.seat(ctx, at: CGPoint(x: size.width / 2, y: size.height / 2), radius: disc, fit: fit) }
                    .frame(width: 2 * disc + 8, height: 2 * disc + 8)
            }
        }
        .frame(width: touch, height: touch)
        .contentShape(Circle())
        .background {
            plume
            if let drift { DriftArrow(reach: drift, start: Self.radius(isSeat: isSeat, isChosen: false, hasFit: fit != .unknown, large: large), color: AppRecipe.flagColor(fit)) }
        }
        .overlay { if let name { caption(name, large) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(isSeat, fit))
    }

    private func caption(_ spot: NameLayout.Spot, _ large: Bool) -> some View {
        let all = Self.lines(facility, outlook: outlook, wind: wind, isChosen: isChosen, isNear: isNear, large: large)
        let lines = spot.isShort ? Self.shortened(all, large: large) : all
        return VStack(spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.offset) { item in
                Text(item.element.text)
                    .font(.system(size: item.element.size, weight: item.element.isNote ? .medium : .semibold))
                    .foregroundStyle(item.element.isNote ? AppRecipe.caption : AppRecipe.ink)
            }
        }
        .lineLimit(1)
        .fixedSize()
        .modifier(Halo())
        .offset(x: spot.offset.x, y: spot.offset.y)
        .allowsHitTesting(false)
    }

    private func spoken(_ isSeat: Bool, _ fit: WindFit) -> String {
        let note = SeatText.mapNote(outlook, good: facility.goodWinds, wind: wind)
        let parts: [String?] = [isChosen ? T("sit.best") : nil, facility.name, facility.kind.title, isSeat ? SeatText.now(outlook) ?? fit.title : nil, isSeat ? note : nil]
        return parts.compactMap { $0 }.joined(separator: ", ")
    }
}

/// Die ganze Geruchsfahne eines Sitzes auf der Karte: ein weicher Verlauf und drei Windfäden, wie in allen Bildern der App. Als Kartenflächen
/// übereinander waren auf dem Gerät Stufen zu sehen, darum hängt sie als eine Zeichnung am Sitz.
struct ScentPlumeView: View {
    /// Vom Sitz bis zur Spitze der Fahne auf dem Bildschirm; enthält Maßstab und Drehung der Karte.
    let reach: CGVector
    let color: Color
    let threadColor: Color

    /// Kürzer ist nichts zu erkennen. Ganz nah wäre die Zeichnung größer als nötig, dann zeigt sie nur die ersten 900 Punkte.
    static let shortest: CGFloat = 6
    static let longest: CGFloat = 900

    static func capped(_ reach: CGVector) -> CGVector? {
        let length = hypot(reach.dx, reach.dy)
        guard length.isFinite, length >= shortest else { return nil }
        guard length > longest else { return reach }
        return CGVector(dx: reach.dx / length * longest, dy: reach.dy / length * longest)
    }

    /// Grober Umriss der Fahne: Dort steht kein Name.
    static func outline(at seat: CGPoint, reach: CGVector) -> [CGPoint] {
        let length = hypot(reach.dx, reach.dy), bearing = atan2(Double(reach.dy), Double(reach.dx)) * 180 / .pi + 90
        let points: [(CGFloat, CGFloat)] = [(0, 0), (0.7, -0.24), (0.95, -0.1), (0.95, 0.1), (0.7, 0.24)]
        return points.map { WindArt.place(CGPoint(x: $0.0, y: $0.1), from: seat, length: length, bearing: bearing) }
    }

    var body: some View {
        let length = hypot(reach.dx, reach.dy)
        // Nur so groß wie die Fahne selbst, samt ihrer Breite.
        let side = length * 0.3
        let size = CGSize(width: abs(reach.dx) + 2 * side, height: abs(reach.dy) + 2 * side)
        let seat = CGPoint(x: (size.width - reach.dx) / 2, y: (size.height - reach.dy) / 2)
        let bearing = atan2(Double(reach.dy), Double(reach.dx)) * 180 / .pi + 90
        // Formen statt `Canvas`: Dessen Bild behielt an der Karte manchmal die alte Größe, dann war die Fahne senkrecht abgeschnitten.
        ZStack {
            WindArt.shape(at: seat, length: length, bearing: bearing)
                .fill(LinearGradient(gradient: WindArt.fade(color), startPoint: UnitPoint(x: seat.x / size.width, y: seat.y / size.height),
                                     endPoint: UnitPoint(x: (seat.x + reach.dx) / size.width, y: (seat.y + reach.dy) / size.height)))
            if length > 40 {
                Path { path in
                    for thread in ScentPlume.threads {
                        path.addLines(thread.map { WindArt.place($0, from: seat, length: length, bearing: bearing) })
                    }
                }
                .stroke(threadColor, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: size.width, height: size.height)
        .offset(x: reach.dx / 2, y: reach.dy / 2)
        .fixedSize()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Kurzer Pfeil statt der Fahne an jedem Sitz, von dem gerade nicht die Rede ist: Er zeigt, wohin der Geruch zieht, und verdeckt nichts.
struct DriftArrow: View {
    /// Richtung auf dem Bildschirm; die Länge zählt nicht.
    let reach: CGVector
    /// Rand des Zeichens, vom Mittelpunkt aus.
    let start: CGFloat
    let color: Color

    static let gap: CGFloat = 5
    static let length: CGFloat = 15

    /// So weit reicht der Pfeil vom Sitz aus: Dort steht kein Name.
    static func reach(_ direction: CGVector, from start: CGFloat) -> CGVector {
        let whole = max(hypot(direction.dx, direction.dy), 0.1), far = start + gap + length + 3
        return CGVector(dx: direction.dx / whole * far, dy: direction.dy / whole * far)
    }

    var body: some View {
        let line = Line(angle: atan2(reach.dy, reach.dx), start: start + Self.gap, end: start + Self.gap + Self.length)
        ZStack {
            line.stroke(AppRecipe.page, style: StrokeStyle(lineWidth: 6.5, lineCap: .round, lineJoin: .round))
            line.stroke(color, style: StrokeStyle(lineWidth: 2.8, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 2, height: 2)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private struct Line: Shape {
        let angle: CGFloat
        let start: CGFloat
        let end: CGFloat

        func path(in rect: CGRect) -> Path {
            func point(_ length: CGFloat, _ turn: CGFloat, from p: CGPoint) -> CGPoint {
                CGPoint(x: p.x + length * cos(angle + turn), y: p.y + length * sin(angle + turn))
            }
            let mid = CGPoint(x: rect.midX, y: rect.midY)
            let tip = point(end, 0, from: mid)
            var path = Path()
            path.move(to: point(start, 0, from: mid))
            path.addLine(to: tip)
            path.addLines([point(-7, 0.73, from: tip), tip, point(-7, -0.73, from: tip)])
            return path
        }
    }
}

/// Runder Sitz mit Hochsitz-Zeichen und Zustandsmarke; der gewählte mit schwarzem Ring.
struct SeatPin: View {
    let fit: WindFit
    var radius: CGFloat = 16
    /// Marke oben links; zieht die Fahne dorthin, steht sie oben rechts.
    var markLeads = true
    var showsMark = true
    var isChosen = false

    /// Wind aus Südost, Ost oder Süd: Die Fahne zieht nach Nordwest, West oder Nord.
    static func markLeads(_ wind: WindDir?) -> Bool { wind.map { ![.se, .e, .s].contains($0) } ?? true }

    var body: some View {
        Circle().fill(fit == .unknown ? AppRecipe.ink : AppRecipe.flagColor(fit))
            .overlay(Circle().strokeBorder(AppRecipe.page, lineWidth: radius * 0.156))
            .overlay { SeatIcon(size: radius * 1.375, line: 2.1).foregroundStyle(AppRecipe.page) }
            .frame(width: 2 * radius, height: 2 * radius)
            .background {
                if isChosen {
                    let wide = radius > 24
                    Circle().fill(AppRecipe.page).overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: wide ? 4 : 3.5)).padding(-6)
                }
            }
            .overlay(alignment: markLeads ? .topLeading : .topTrailing) {
                if showsMark, let symbol = fit.symbol {
                    let size = max(14, radius * 0.66)
                    Image(systemName: symbol).resizable()
                        .foregroundStyle(AppRecipe.color(fit))
                        .background(AppRecipe.page, in: Circle())
                        .frame(width: size, height: size)
                        .padding(2)
                        .background(AppRecipe.page, in: Circle())
                        // So weit außen, dass sie das Dach des Hochsitzes nicht berührt.
                        .offset(x: markLeads ? -8 : 8, y: -7)
                }
            }
    }
}

/// Weißer Rand (etwa 3 pt) um Schrift auf der Karte, wie auf gedruckten Karten.
struct Halo: ViewModifier {
    func body(content: Content) -> some View {
        let bg = AppRecipe.page
        content
            .shadow(color: bg, radius: 0, x: 1.5, y: 0).shadow(color: bg, radius: 0, x: -1.5, y: 0)
            .shadow(color: bg, radius: 0, x: 0, y: 1.5).shadow(color: bg, radius: 0, x: 0, y: -1.5)
            .shadow(color: bg, radius: 1.5)
    }
}

/// Wo die Namen auf der Karte stehen: unter dem Zeichen, sonst zur Seite gerückt oder darüber. Nichts überdeckt sich, nichts ragt aus dem Bild.
enum NameLayout {
    struct Item {
        var id: UUID
        var isSeat: Bool
        /// Mitte des Zeichens.
        var point: CGPoint
        var radius: CGFloat
        /// Größe des Namens.
        var size: CGSize
    }

    /// Wo eine Beschriftung steht und ob nur der Name Platz hat.
    struct Spot: Equatable {
        var offset: CGPoint
        var isShort = false
    }

    /// Erst mit Urteil und Grund; wo das nicht passt oder auf einer Fahne oder der Grenze läge, nur der Name (`short`).
    static func spots(_ items: [Item], short: [UUID: CGSize], in bounds: CGRect, avoiding borders: [[CGPoint]] = [], plumes: [[CGPoint]] = [],
                      strict: Bool = false) -> [UUID: Spot] {
        let full = place(items, in: bounds, avoiding: borders, plumes: plumes, strict: strict)
        let tight = Set(items.filter { item in
            guard let spot = full[item.id] else { return true }
            let box = CGRect(x: item.point.x + spot.x - item.size.width / 2, y: item.point.y + spot.y - item.size.height / 2,
                             width: item.size.width, height: item.size.height)
            return plumes.contains { covers($0, box) } || borders.contains { crosses($0, box) }
        }.map(\.id))
        guard !tight.isEmpty else { return full.mapValues { Spot(offset: $0) } }
        let second = items.map { item -> Item in
            var item = item
            if tight.contains(item.id) { item.size = short[item.id] ?? item.size }
            return item
        }
        let placed = place(second, in: bounds, avoiding: borders, plumes: plumes, strict: strict)
        return Dictionary(uniqueKeysWithValues: placed.map { ($0.key, Spot(offset: $0.value, isShort: tight.contains($0.key))) })
    }

    /// Versatz der Namensmitte gegenüber dem Zeichen; fehlt der Eintrag, hat der Name keinen Platz.
    /// `borders`: Reviergrenzen (geschlossene Linienzüge). Ein Name steht nur darauf, wenn es sonst keinen Platz gibt,
    /// mit `strict` nie. `plumes`: Umrisse der Geruchsfahnen, sie bleiben frei, solange es einen anderen Platz abseits der Grenze gibt.
    static func place(_ items: [Item], in bounds: CGRect, avoiding borders: [[CGPoint]] = [], plumes: [[CGPoint]] = [],
                      strict: Bool = false) -> [UUID: CGPoint] {
        var taken = items.map { CGRect(x: $0.point.x - $0.radius, y: $0.point.y - $0.radius, width: 2 * $0.radius, height: 2 * $0.radius) }
        var result: [UUID: CGPoint] = [:]
        // Ohne Namen bleibt das Zeichen selbst frei, mehr nicht.
        let named = items.filter { $0.size.width > 0 }
        for item in named.filter(\.isSeat) + named.filter({ !$0.isSeat }) {
            let down = item.radius + 5 + item.size.height / 2
            let side = max(item.size.width / 2 - item.radius, 0)
            let tries = [CGPoint(x: 0, y: down), CGPoint(x: -side / 2, y: down), CGPoint(x: side / 2, y: down), CGPoint(x: -side, y: down),
                         CGPoint(x: side, y: down), CGPoint(x: 0, y: -down - 4), CGPoint(x: -side, y: -down - 4), CGPoint(x: side, y: -down - 4),
                         CGPoint(x: -item.radius - 8 - item.size.width / 2, y: 0), CGPoint(x: item.radius + 8 + item.size.width / 2, y: 0)]
            func box(_ offset: CGPoint) -> CGRect {
                CGRect(x: item.point.x + offset.x - item.size.width / 2, y: item.point.y + offset.y - item.size.height / 2,
                       width: item.size.width, height: item.size.height)
            }
            /// Ins Bild geschoben, solange das Zeichen selbst darin liegt.
            func inside(_ offset: CGPoint) -> CGPoint {
                guard bounds.contains(item.point), item.size.width < bounds.width else { return offset }
                let b = box(offset)
                let dx = max(bounds.minX - b.minX, 0) + min(bounds.maxX - b.maxX, 0)
                return CGPoint(x: offset.x + dx, y: offset.y)
            }
            let options = tries.map(inside)
            // Etwas Luft ringsum, damit kein fremder Punkt am Namen klebt.
            let clear = options.filter { offset in !taken.contains { $0.intersects(box(offset).insetBy(dx: -5, dy: -2)) } }
            // Zuerst die Plätze, die oben und unten ganz im Freien liegen.
            let open = clear.filter { box($0).minY >= bounds.minY && box($0).maxY <= bounds.maxY } + clear
            let inland = open.filter { offset in !borders.contains { crosses($0, box(offset).insetBy(dx: -4, dy: -3)) } }
            let calm = inland.first { offset in !plumes.contains { covers($0, box(offset)) } }
            guard let spot = calm ?? inland.first ?? (strict ? nil : open.first) else { continue }
            result[item.id] = spot
            taken.append(box(spot))
        }
        return result
    }

    /// Liegt die Fläche ganz oder teilweise unter dem Rechteck?
    static func covers(_ area: [CGPoint], _ box: CGRect) -> Bool {
        guard area.count >= 3 else { return false }
        if crosses(area, box) { return true }
        var path = Path()
        path.addLines(area)
        path.closeSubpath()
        return path.contains(CGPoint(x: box.midX, y: box.midY))
    }

    /// Läuft der geschlossene Linienzug durch das Rechteck?
    static func crosses(_ border: [CGPoint], _ box: CGRect) -> Bool {
        border.indices.contains { i in
            let a = border[i], b = border[(i + 1) % border.count]
            // Die Strecke wird an jeder Seite des Rechtecks gekürzt; bleibt etwas übrig, liegt es darin.
            var from: CGFloat = 0, to: CGFloat = 1
            let dx = b.x - a.x, dy = b.y - a.y
            for (step, room) in [(-dx, a.x - box.minX), (dx, box.maxX - a.x), (-dy, a.y - box.minY), (dy, box.maxY - a.y)] {
                if step == 0 {
                    if room < 0 { return false }
                } else if step < 0 {
                    from = max(from, room / step)
                } else {
                    to = min(to, room / step)
                }
            }
            return from <= to
        }
    }
}

/// Weicher Rand links und rechts auf der laufenden Karte: Dort schneidet Apple Orts- und Flussnamen ab. Nach unten läuft er vor Apples Angabe aus.
/// Nicht auf der Sitzseite: Dort sah er wie ein Rahmen aus.
struct EdgeFade: View {
    var body: some View {
        HStack(spacing: 0) {
            LinearGradient(colors: [AppRecipe.page, AppRecipe.page.opacity(0)], startPoint: .leading, endPoint: .trailing).frame(width: 24)
            Spacer(minLength: 0)
            LinearGradient(colors: [AppRecipe.page.opacity(0), AppRecipe.page], startPoint: .leading, endPoint: .trailing).frame(width: 24)
        }
        .mask {
            VStack(spacing: 0) {
                Color.black
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 72)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Runder Punkt für Abschuss (Fadenkreuz) und Sichtung (Auge) auf der Karte.
struct EntryDot: View {
    let color: Color
    let symbol: String
    var foreground: Color = .white
    var size: CGFloat = 22

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.45, weight: .bold))
            .foregroundStyle(foreground)
            .frame(width: size, height: size)
            .background(color, in: Circle())
            .overlay(Circle().stroke(AppRecipe.page, lineWidth: 2))
    }
}

/// Abschuss auf der laufenden Karte: weißer Punkt mit dem Trittsiegel der Art, wie in der Strecke.
struct TrackDot: View {
    let species: Species

    var body: some View {
        TrackIcon(species: species, size: 17)
            .frame(width: 24, height: 24)
            .background(AppRecipe.card, in: Circle())
            .overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: 1))
    }
}

extension Date {
    /// „20. Dez.“, der Tag bricht nie vom Monat ab.
    var shortDay: String {
        formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }
    /// „2. Dezember“
    var longDay: String {
        formatted(.dateTime.day().month(.wide).locale(LanguageChoice.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }
    var clock: String { formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: LanguageChoice.locale)) }
}
