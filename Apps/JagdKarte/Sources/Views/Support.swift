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
    /// `-shotOpen layers|menu|harvest|harvestFilled|harvestDrop|sighting|facility|facilityFilled|seat|seatBest|seatRunning|seatTomorrow|draw|drawDrop|drawFile|wind|about|data|editHarvest|logSightings|logSittings`
    static var open: String? { UserDefaults.standard.string(forKey: "shotOpen") }
    /// `-shotHour last`: letzte volle Stunde vor dem Lichtende gewählt.
    static var lastHour: Bool { UserDefaults.standard.string(forKey: "shotHour") == "last" }
    /// `-shotOffline YES`: zeigt die App wie ohne Netz.
    static var offline: Bool { UserDefaults.standard.bool(forKey: "shotOffline") }
    /// `-shotScroll YES`: Bezahlseite bis zum Ende gerollt.
    static var scrolled: Bool { UserDefaults.standard.bool(forKey: "shotScroll") }
    /// `-shotGround 50.505/9.252`: Mitte des Beispiel-Reviers für dieses Foto. So lässt sich eine Gegend suchen, in der Apple keinen Ortsnamen anschneidet.
    static var ground: Coord? {
        guard isShot, let raw = UserDefaults.standard.string(forKey: "shotGround") else { return nil }
        let parts = raw.split(separator: "/").compactMap { Double($0) }
        return parts.count == 2 ? Coord(lat: parts[0], lon: parts[1]) : nil
    }

    /// Fotos zeigen immer den 20. Dezember des laufenden Jagdjahres, 9:41 wie in der Statusleiste. So passen Licht, Wind und Strecke zusammen.
    static var now: Date {
        let d = Date()
        guard isShot else { return d }
        let year = HuntingYear.startYear(of: d)
        // `-shotNight YES`: 19:30, nach dem Büchsenlicht.
        let isNight = UserDefaults.standard.bool(forKey: "shotNight")
        let time = DateComponents(year: year, month: 12, day: 20, hour: isNight ? 19 : 9, minute: isNight ? 30 : 41)
        return LanguageChoice.calendar().date(from: time) ?? d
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
    static let center = ScreenshotSupport.ground ?? Coord(lat: 50.5050, lon: 9.2520)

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
    static func hours(after now: Date, calendar: Calendar = TextLanguage.calendar) -> [WindStore.HourWind] {
        guard let dusk = Astro.day(now, lat: center.lat, lon: center.lon, calendar: calendar).civilDusk,
              let last = calendar.dateInterval(of: .hour, for: dusk)?.start, let first = calendar.dateInterval(of: .hour, for: now)?.start else { return [] }
        return stride(from: first.timeIntervalSince1970, through: last.timeIntervalSince1970, by: 3600).map { time in
            let date = Date(timeIntervalSince1970: time)
            let left = last.timeIntervalSince(date) / 3600
            if date == last { return WindStore.HourWind(date: date, direction: .w, strength: 4, temperature: 3, rainChance: 0.6) }
            return WindStore.HourWind(date: date, direction: .sw, strength: left <= 1 ? 4 : 3, temperature: 6 - abs(left - 3) / 2, rainChance: left <= 3 ? 0.3 : 0.1)
        }
    }

    /// Dazu der Wert zum Lichtende von morgen: Nordost 2.
    static func tomorrow(after now: Date, calendar: Calendar = TextLanguage.calendar) -> [WindStore.HourWind] {
        guard let day = calendar.date(byAdding: .day, value: 1, to: now),
              let dusk = Astro.day(day, lat: center.lat, lon: center.lon, calendar: calendar).civilDusk,
              let hour = calendar.dateInterval(of: .hour, for: dusk)?.start else { return [] }
        return [WindStore.HourWind(date: hour, direction: .ne, strength: 2, temperature: 1, rainChance: 0.1)]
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
        // `-shotMany YES`: acht weitere Sitze, dicht gestellt.
        if UserDefaults.standard.bool(forKey: "shotMany") {
            let spots: [(Double, Double, [WindDir])] = [
                (0.0062, -0.0020, [.sw]), (0.0018, -0.0085, [.n]), (0.0022, 0.0010, [.w, .sw]), (0.0030, 0.0095, [.se]),
                (-0.0012, 0.0105, [.nw]), (-0.0035, -0.0030, [.s, .sw]), (-0.0078, -0.0040, [.e]), (-0.0028, -0.0105, [.w])
            ]
            for (i, spot) in spots.enumerated() {
                let name = FacilityKind.highSeat.title + " \(i + 1)"
                context.insert(Facility(name: name, kind: .highSeat, at: p(spot.0, spot.1), goodWinds: spot.2, revierID: revier.id))
            }
        }
        let cal = LanguageChoice.calendar()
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
        // `-shotFew YES`: nur das jüngste Stück.
        let few = UserDefaults.standard.bool(forKey: "shotFew")
        for (s, x, a, w, d, seat, coord, blows) in few ? Array(harvests.prefix(1)) : harvests {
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

/// Pflicht-Hinweis von Apple Wetter: Zeichen und Verweis auf die Datenquellen, überall dort, wo Werte von Apple Wetter stehen.
struct WeatherCredit: View {
    /// Auf Luftbildern in voller Schriftfarbe, Grau ginge dort unter.
    var isStrong = false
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
        .foregroundStyle(isStrong ? AppRecipe.ink : AppRecipe.muted)
        .fixedSize(horizontal: true, vertical: false)
    }

    private var fallback: some View {
        Text("\u{F8FF} Weather").fontWeight(.semibold).foregroundStyle(AppRecipe.ink)
    }
}

/// Hinweis unter gezeichneten Revieren: Das Kartenbild kommt von Apple, der Zuschnitt schneidet dessen eigenes Zeichen ab.
struct MapCredit: View {
    /// Auf Luftbildern in voller Schriftfarbe, Grau ginge dort unter.
    var isStrong = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Die Herkunft steht immer ganz da: Bei sehr großer Schrift lieber zwei Zeilen als ein gekürzter Name.
        Text(T("map.credit")).jk(11, isStrong ? .medium : .regular).foregroundStyle(isStrong ? AppRecipe.ink : AppRecipe.muted)
            .lineLimit(typeSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.7)
    }
}

/// Zeichen einer Einrichtung auf der Karte. Jeder Sitz trägt seine Geruchsfahne in der Farbe seines Urteils und seinen Namen; der empfohlene
/// dazu Hochsitz, Haken und schwarzen Ring. Unter jedem anderen Sitz steht eine Zeile, warum er jetzt passt oder nicht; passt er nicht, sind Zeichen
/// und Schrift kleiner und blasser. Andere Einrichtungen (Kirrung, Suhle …) sind eine kleine helle Scheibe mit ihrem Zeichen, erst auf Wunsch; ihr
/// Name steht in der Übersicht nur, wo ringsum frei ist, sonst kommt er beim Hineinzoomen (`isNamed`).
/// Die Tippfläche ist größer als das Zeichen (Handschuhe).
struct FacilityPin: View {
    let facility: Facility
    let wind: WindDir?
    /// Der Tag dieses Sitzes ab der gewählten Stunde.
    let outlook: SeatOutlook
    /// Der Sitz, von dem unten die Rede ist.
    var isChosen = false
    /// Keine Empfehlung: Der gewählte Sitz passt nicht, er ist nur am nächsten dran (neue Gestaltung).
    var isNearest = false
    /// Die Karte fragt gerade nach dem Wind (neue Gestaltung): jeder Sitz hell und gleich, ohne Urteil.
    var isNeutral = false
    /// Passt nicht, während ein anderer empfohlen wird: tritt zurück.
    var isQuiet = false
    /// Neue Gestaltung, neben einer Empfehlung: passt nicht, nur ein kleines Kreuz im Kreis ohne Fahne, mit Namen nur bei freiem Platz (`Role`).
    var isFaint = false
    /// Dazu viele Sitze im Bild: noch kleiner und ohne Namen (`Role.silent`).
    var isDot = false
    /// Neue Gestaltung, neben einer Empfehlung: passt knapp, kleiner als die passenden und mit leichterem Namen (`Role`).
    var isMild = false
    /// Neue Gestaltung, neben einer Empfehlung: passt auch, etwas größer (`Role`).
    var isRaised = false
    /// Nur der Name, ohne Zeile darunter: In der Übersicht stehen schon viele andere Zeichen.
    var isBrief = false
    /// Neue Gestaltung, viele Sitze im Bild: höchstens der Name, alle Namen gleich groß.
    var isBare = false
    /// Dazu auf dem kleinen iPhone: Zeichen und Namen eine Stufe kleiner.
    var isTight = false
    /// Neue Gestaltung: Wo es eng ist, wird auch der Name des gewählten Sitzes etwas kleiner (`SeatNames`).
    var isFramed = false
    /// Neue Gestaltung, kein Büchsenlicht: Ein Haken heißt dann nur, dass der Wind passt.
    var isDark = false
    /// Lage der Beschriftung unter dem Zeichen, `nil` = keine oder kein Platz.
    var name: NameLayout.Spot?
    /// Geruchsfahne in Bildpunkten, `nil` = keine.
    var plume: ScentPlumeView?
    /// Mitte von „Dein Geruch“ gegenüber dem Zeichen (neue Gestaltung), `nil` = ohne.
    var scentTag: CGPoint?
    /// So weit rückt das Zeichen zur Seite, wenn es sonst auf einem Nachbarn läge.
    var shift = CGPoint.zero
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Halber Durchmesser der Scheibe ohne Ring und Rand.
    static func disc(isChosen: Bool, isQuiet: Bool, hasFit: Bool, isTight: Bool = false, isFaint: Bool = false, isMild: Bool = false,
                     isRaised: Bool = false, isDot: Bool = false, large: Bool) -> CGFloat {
        if isDot, !large { return isMild ? (isTight ? 6 : 7) : isTight ? 4 : 5 }
        if isFaint { return large ? 11 : isTight ? 6 : 7 }
        if isMild { return large ? 14 : isTight ? 9 : 10 }
        if isRaised, !large { return isTight ? 11 : 13 }
        if isTight, !large { return isChosen ? 18 : isQuiet ? 8 : hasFit ? 10 : 14 }
        if isChosen { return large ? 28 : 22 }
        if isQuiet { return large ? 13 : 9 }
        // Ohne Wind gibt es kein Urteil: Dann steht der Hochsitz da und braucht mehr Platz.
        return large ? 17 : hasFit ? 12 : 17
    }

    /// Halber Durchmesser mit Ring oder Rand.
    static func radius(isSeat: Bool, isChosen: Bool, isQuiet: Bool, hasFit: Bool, isTight: Bool = false, isFaint: Bool = false,
                       isMild: Bool = false, isRaised: Bool = false, isDot: Bool = false, large: Bool) -> CGFloat {
        guard isSeat else { return large ? 16 : 11 }
        let inner: CGFloat = disc(isChosen: isChosen, isQuiet: isQuiet, hasFit: hasFit, isTight: isTight, isFaint: isFaint, isMild: isMild, isRaised: isRaised,
                                 isDot: isDot, large: large)
        return inner + (isChosen ? 6 : 2)
    }

    /// Wie stark ein Sitz neben den anderen auftritt.
    struct Role: Equatable {
        var isQuiet = false
        var isFaint = false
        var isMild = false
        var isRaised = false
        var isDot = false

        /// Viele Sitze im Bild, und dieser gehört nicht zu den benannten (`SeatNames.leading`): ohne Namen und deutlich kleiner. Das Zeichen bleibt
        /// Haken, halber Kreis oder Kreuz. Ohne Urteil (`hasFit`) bleibt der Hochsitz, wie er ist.
        func silent(hasFit: Bool) -> Role {
            guard hasFit else { return self }
            return isFaint ? Role(isFaint: true, isDot: true) : Role(isMild: true, isDot: true)
        }
    }

    /// Bisher treten knappe und unpassende neben der Empfehlung gleich weit zurück. In der neuen Gestaltung (`isBold`) bleibt von den unpassenden nur ein
    /// kleines Kreuz im Kreis, sein Name nur, wo nach allen anderen noch Platz ist; passende und knappe tragen immer ihren Namen, die passenden groß und
    /// halbfett, die knappen kleiner und leichter (`isMild`), damit sie nicht mit ihnen konkurrieren. Nah herangezoomt (`near`)
    /// zählen auch die unpassenden wieder mit, und der gerade geöffnete (`isOpen`) tritt nie zurück. Passt keiner, bleiben alle gleich.
    static func role(_ fit: WindFit, isChosen: Bool, isOpen: Bool, hasChoice: Bool, isBold: Bool, near: Bool) -> Role {
        let stepsBack: Bool = isQuiet(fit, isChosen: isChosen, hasChoice: hasChoice)
        guard isBold else { return Role(isQuiet: stepsBack) }
        guard hasChoice, !isChosen else { return Role() }
        switch fit {
        case .good: return Role(isRaised: true)
        case .borderline: return Role(isMild: true)
        case .bad: return isOpen ? Role() : near ? Role(isQuiet: true) : Role(isFaint: true)
        case .unknown: return Role()
        }
    }

    /// Knappe und unpassende Sitze treten zurück, aber nur neben einer Empfehlung. Passt keiner, bleiben alle gleich.
    static func isQuiet(_ fit: WindFit, isChosen: Bool, hasChoice: Bool) -> Bool { hasChoice && !isChosen && (fit == .borderline || fit == .bad) }

    /// Wer seinen Platz für den Namen vor allen anderen bekommt: Sitze immer, Kirrung, Suhle und Co. erst nah herangezoomt, sonst wird es um die Sitze
    /// eng. In der Übersicht heißen sie nur dort beim Namen, wo nichts überlappt (`NameLayout.extras`).
    static func isNamed(isSeat: Bool, near: Bool) -> Bool { isSeat || near }

    /// Schriftgröße der Namen von Kirrung, Suhle und Co.
    static let otherName: CGFloat = 13

    /// Eine Zeile der Beschriftung.
    struct Line: Equatable {
        let text: String
        let size: CGFloat
        var isNote = false
        /// Name eines knappen Sitzes neben einer Empfehlung: ebenso dunkel, aber nicht fett.
        var isLight = false

        var weight: UIFont.Weight { isLight ? .regular : isNote ? .medium : .semibold }
        var face: Font.Weight { isLight ? .regular : isNote ? .medium : .semibold }
        var box: CGSize { (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]) }
    }

    /// Name, darunter eine Zeile in derselben Richtung wie das Zeichen: „Passt bis 16 Uhr“, „Passt ab 16 Uhr“, „Braucht N/NO“.
    /// Beim gewählten Sitz steht alles Weitere im Blatt.
    static func lines(_ f: Facility, outlook: SeatOutlook, wind: WindDir?, isChosen: Bool, isQuiet: Bool = false, isBrief: Bool = false,
                      isBare: Bool = false, isTight: Bool = false, isDark: Bool = false, isFaint: Bool = false, isMild: Bool = false, isRaised: Bool = false,
                      large: Bool) -> [Line] {
        // Bei sehr großer Schrift nur die Namen: Farbe und Zeichen sagen, ob der Wind passt, der Rest steht nach dem Antippen.
        // Kirrung, Suhle und Kamera heißen immer beim Namen, etwas kleiner als die Sitze, aber ebenso dunkel.
        guard f.kind.isSeat else { return [Line(text: f.name, size: large ? 18 : otherName)] }
        if isFaint { return [Line(text: f.name, size: large ? 18 : otherName, isNote: true)] }
        // Zwischen vielen Sitzen sticht nur der empfohlene hervor; die übrigen Namen sind kleiner, leichter und grau.
        let isBack: Bool = isQuiet || (isBare && !isChosen && !isMild)
        if isTight, !large { return [Line(text: f.name, size: isChosen ? 15 : isQuiet ? 13 : 14, isNote: isBack, isLight: isMild)] }
        let crowded: CGFloat = isChosen ? 19 : isQuiet || isMild ? 14 : 15
        let usual: CGFloat = isBare ? crowded : isChosen ? 19 : isQuiet ? 14 : isRaised ? 16 : 15
        var result = [Line(text: f.name, size: large ? (isQuiet ? 20 : 22) : usual, isNote: isBack, isLight: isMild)]
        // Zwischen vielen Zeichen (`isBrief`) steht der Grund nur, wo der Wind jetzt nicht ganz passt.
        let isGood: Bool = outlook.fit == .good
        let hidesNote: Bool = isBare || (isBrief && isGood)
        let words: String? = isDark && isGood ? T("fit.windOnly") : SeatText.mapLine(outlook, good: f.goodWinds, wind: wind)
        if !isChosen, !hidesNote, !large, let note = words {
            result.append(Line(text: note, size: isQuiet ? 13 : 14, isNote: true))
        }
        return result
    }

    /// Wo die ganze Beschriftung keinen Platz hat: nur der Name, bei sehr großer Schrift der Name kleiner.
    private static let smallName: CGFloat = 18
    /// Dasselbe in der neuen Gestaltung bei üblicher Schrift; betrifft nur den gewählten Sitz, die übrigen sind ohnehin kleiner.
    private static let framedName: CGFloat = 16
    static func shortened(_ lines: [Line], isFramed: Bool = false, large: Bool) -> [Line] {
        let most: CGFloat = large ? smallName : isFramed ? framedName : .infinity
        return lines.prefix(1).map { Line(text: $0.text, size: min($0.size, most), isNote: $0.isNote, isLight: $0.isLight) }
    }
    static func shortSize(_ lines: [Line], isFramed: Bool = false, large: Bool) -> CGSize { size(shortened(lines, isFramed: isFramed, large: large)) }

    static func size(_ lines: [Line]) -> CGSize {
        let boxes = lines.map(\.box)
        return CGSize(width: boxes.map(\.width).max() ?? 0, height: boxes.map(\.height).reduce(0, +))
    }

    var body: some View {
        let isSeat = facility.kind.isSeat, large = typeSize.isAccessibilitySize
        let fit = isSeat ? outlook.fit : .unknown
        let disc = Self.disc(isChosen: isChosen, isQuiet: isQuiet, hasFit: fit != .unknown, isTight: isTight, isFaint: isFaint,
                             isMild: isMild, isRaised: isRaised, isDot: isDot, large: large)
        let touch: CGFloat = isChosen ? (large ? 70 : 56) : 52
        Group {
            if !isSeat {
                // Nie ein stummer Punkt: Findet der Name keinen Platz, sagt das Zeichen, was hier steht.
                let side: CGFloat = large ? 30 : 21
                Image(systemName: facility.kind.symbol).font(.system(size: large ? 14 : 10, weight: .semibold)).foregroundStyle(AppRecipe.ink)
                    .frame(width: side, height: side)
                    .background(AppRecipe.page, in: Circle())
                    .overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: large ? 2 : 1.5))
            } else if isNeutral, fit == .unknown {
                SeatIcon(size: 17, line: 2.1).foregroundStyle(AppRecipe.ink)
                    .frame(width: 29, height: 29)
                    .background(AppRecipe.page, in: Circle())
                    .overlay(Circle().strokeBorder(AppRecipe.ink, lineWidth: 2))
            } else if isFaint {
                FaintCross(radius: disc + 2)
            } else if isChosen || fit == .unknown {
                SeatPin(fit: fit, radius: disc, markLeads: SeatPin.markLeads(wind), isChosen: isChosen)
            } else {
                Canvas { ctx, size in WindArt.seat(ctx, at: CGPoint(x: size.width / 2, y: size.height / 2), radius: disc, fit: fit, isQuiet: isQuiet) }
                    .frame(width: 2 * disc + 8, height: 2 * disc + 8)
            }
        }
        .frame(width: touch, height: touch)
        .contentShape(Circle())
        .background { plume }
        .overlay { if let name { caption(name, large) } }
        .overlay {
            if let scentTag {
                Text(T("welcome.scent")).font(.system(size: ScentTag.size, weight: .semibold)).foregroundStyle(AppRecipe.color(fit))
                    .lineLimit(1).fixedSize()
                    .modifier(Halo())
                    .offset(x: scentTag.x, y: scentTag.y)
                    .allowsHitTesting(false)
            }
        }
        .offset(x: shift.x, y: shift.y)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(isSeat, fit))
    }

    private func caption(_ spot: NameLayout.Spot, _ large: Bool) -> some View {
        let all = Self.lines(facility, outlook: outlook, wind: wind, isChosen: isChosen, isQuiet: isQuiet, isBrief: isBrief,
                             isBare: isBare, isTight: isTight, isDark: isDark, isFaint: isFaint, isMild: isMild, isRaised: isRaised, large: large)
        let lines = spot.isShort ? Self.shortened(all, isFramed: isFramed, large: large) : all
        return VStack(spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.offset) { item in
                Text(item.element.text)
                    .font(.system(size: item.element.size, weight: item.element.face))
                    .foregroundStyle(item.element.isNote || (item.element.isLight && isBare) ? AppRecipe.caption : AppRecipe.ink)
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
        let lead: String? = isChosen ? T(isNearest ? "map.nearest" : "sit.best") : nil
        let state: String = isDark && fit == .good ? MapHeadline.dark(outlook) : SeatText.now(outlook) ?? fit.title
        let parts: [String?] = [lead, facility.name, facility.kind.title, isSeat ? state : nil, isSeat ? note : nil]
        return parts.compactMap { $0 }.joined(separator: ", ")
    }
}

/// Sitz, der jetzt nicht passt, neben einer Empfehlung (neue Gestaltung): ein kleiner heller Kreis mit Rand und Kreuz in der Farbe, die „passt nicht“ überall hat. Ein Kartenzeichen wie
/// die anderen, nur kleiner; ein nacktes Kreuz sähe aus wie ein Knopf zum Schließen.
struct FaintCross: View {
    /// Halber Durchmesser samt Rand.
    let radius: CGFloat

    private struct Arms: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            return path
        }
    }

    var body: some View {
        let tone: Color = AppRecipe.flagColor(.bad)
        let arm: CGFloat = radius * 0.7
        Circle().fill(AppRecipe.page)
            .overlay(Circle().strokeBorder(tone, lineWidth: 1.25))
            .overlay {
                Arms().stroke(tone, style: StrokeStyle(lineWidth: radius * 0.22, lineCap: .round)).frame(width: arm, height: arm)
            }
            .frame(width: 2 * radius, height: 2 * radius)
    }
}

/// Die ganze Geruchsfahne eines Sitzes auf der Karte: ein weicher Verlauf und drei Windfäden, wie in allen Bildern der App. Als Kartenflächen
/// übereinander waren auf dem Gerät Stufen zu sehen, darum hängt sie als eine Zeichnung am Sitz.
struct ScentPlumeView: View {
    /// Vom Sitz bis zur Spitze der Fahne auf dem Bildschirm; enthält Maßstab und Drehung der Karte.
    let reach: CGVector
    let color: Color
    let threadColor: Color
    /// Deckkraft: Neben dem gewählten Sitz treten die übrigen Fahnen etwas zurück.
    var strength = 1.0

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
        .opacity(strength)
        .frame(width: size.width, height: size.height)
        .offset(x: reach.dx / 2, y: reach.dy / 2)
        .fixedSize()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Platz für die Fahnen bei dicht stehenden Sitzen.
enum PlumeRoom {
    /// Kürzer wird keine Fahne: So weit schaut sie über den Rand ihres Zeichens hinaus.
    static let least: CGFloat = 16
    /// So lang ist eine Fahne neben dem empfohlenen Sitz, gemessen an ihrer vollen Länge.
    static let quietShare: CGFloat = 0.5
    /// So viel länger ist die Fahne des empfohlenen Sitzes in der Übersicht, höchstens bis `leadLongest` Punkte. Nah herangezoomt hat sie ihre echte Länge.
    static let leadShare: CGFloat = 1.7
    static let leadLongest: CGFloat = 150

    /// Fahne eines Sitzes neben dem empfohlenen: kürzer, Richtung bleibt. Die volle Länge zeigt seine Seite.
    static func quiet(_ reach: CGVector, start: CGFloat) -> CGVector {
        let whole = hypot(reach.dx, reach.dy)
        guard whole > 0.1 else { return reach }
        let share = max(whole * quietShare, min(whole, start + least)) / whole
        return CGVector(dx: reach.dx * share, dy: reach.dy * share)
    }

    /// Zwischen vielen Sitzen: nur so lang, dass man die Richtung sieht. Die große Fahne des empfohlenen zeigt sie deutlich.
    static func stub(_ reach: CGVector, start: CGFloat) -> CGVector {
        let whole = hypot(reach.dx, reach.dy)
        guard whole > start + stubLength else { return reach }
        let share = (start + stubLength) / whole
        return CGVector(dx: reach.dx * share, dy: reach.dy * share)
    }
    static let stubLength: CGFloat = 10

    /// Fahne des empfohlenen Sitzes: in der Übersicht deutlich größer, aber nie über ein anderes Zeichen hinweg verlängert. Nie kürzer als die echte.
    static func leading(_ reach: CGVector, from seat: CGPoint, start: CGFloat, others: [(point: CGPoint, radius: CGFloat)]) -> CGVector {
        let whole = hypot(reach.dx, reach.dy)
        guard whole > 0.1, whole < leadLongest else { return reach }
        let share = min(whole * leadShare, leadLongest) / whole
        let longer = trimmed(CGVector(dx: reach.dx * share, dy: reach.dy * share), from: seat, start: start, others: others)
        return hypot(longer.dx, longer.dy) > whole ? longer : reach
    }

    /// Die Fahne eines Sitzes, gekürzt vor dem ersten Zeichen, das sie sonst verdecken würde. Richtung und Farbe bleiben.
    /// `start`: Rand des eigenen Zeichens, vom Mittelpunkt aus.
    static func trimmed(_ reach: CGVector, from seat: CGPoint, start: CGFloat, others: [(point: CGPoint, radius: CGFloat)]) -> CGVector {
        let whole = hypot(reach.dx, reach.dy)
        guard whole > 0.1 else { return reach }
        let length: CGFloat = max(free(reach, from: seat, others: others), min(whole, start + least))
        return CGVector(dx: reach.dx / whole * length, dy: reach.dy / whole * length)
    }

    /// Dasselbe ohne Mindestlänge (neue Gestaltung, Übersicht): Die Fahne liegt nie über einem anderen Zeichen. Steht eines direkt davor, bleibt
    /// von ihr nichts übrig; die Richtung zeigen dann die übrigen Fahnen.
    static func clear(_ reach: CGVector, from seat: CGPoint, others: [(point: CGPoint, radius: CGFloat)]) -> CGVector {
        let whole = hypot(reach.dx, reach.dy)
        guard whole > 0.1 else { return reach }
        let length: CGFloat = max(free(reach, from: seat, others: others), 0)
        return CGVector(dx: reach.dx / whole * length, dy: reach.dy / whole * length)
    }

    /// So viel Luft bleibt zwischen Fahne und Grenze oder Kartenrand.
    static let air: CGFloat = 8

    /// Neue Gestaltung, Übersicht: Die Fahne wird kürzer, bis sie mit ihrer ganzen Breite in den Grenzen liegt, in denen der Sitz steht, und im freien
    /// Kartenfeld (`field`). Für einen Sitz dicht an der Grenze bleibt so mitunter nichts übrig, höchstens bis `least` läuft sie darüber hinaus.
    static func inside(_ reach: CGVector, from seat: CGPoint, borders: [[CGPoint]], field: CGRect, least: CGFloat = 0) -> CGVector {
        let whole: CGFloat = hypot(reach.dx, reach.dy)
        guard whole > 0.1 else { return reach }
        guard field.contains(seat) else { return .zero }
        let frame: [CGPoint] = [CGPoint(x: field.minX, y: field.minY), CGPoint(x: field.maxX, y: field.minY),
                                CGPoint(x: field.maxX, y: field.maxY), CGPoint(x: field.minX, y: field.maxY)]
        let walls: [[CGPoint]] = borders.filter { holds($0, seat) } + [frame]
        var share: CGFloat = 1
        for i in stride(from: 0, to: ScentPlume.outline.count, by: 4) {
            let rim: CGPoint = ScentPlume.outline[i]
            let dx: CGFloat = rim.x * reach.dx - rim.y * reach.dy
            let dy: CGFloat = rim.x * reach.dy + rim.y * reach.dx
            let far: CGFloat = hypot(dx, dy)
            guard far > 0.1 else { continue }
            let way = CGVector(dx: dx / far, dy: dy / far)
            for wall in walls { share = min(share, (distance(to: wall, from: seat, way) - air) / far) }
        }
        let kept: CGFloat = max(share, min(least / whole, 1), 0)
        return CGVector(dx: reach.dx * kept, dy: reach.dy * kept)
    }

    /// Liegt der Punkt in der Fläche?
    private static func holds(_ area: [CGPoint], _ p: CGPoint) -> Bool {
        guard area.count >= 3 else { return false }
        var isIn = false, last: CGPoint = area[area.count - 1]
        for corner in area {
            if (corner.y > p.y) != (last.y > p.y) {
                let part: CGFloat = (p.y - corner.y) / (last.y - corner.y)
                if p.x < corner.x + part * (last.x - corner.x) { isIn.toggle() }
            }
            last = corner
        }
        return isIn
    }

    /// Wie weit es von `p` in Richtung `way` (Länge 1) bis zum ersten Rand der Fläche ist.
    private static func distance(to area: [CGPoint], from p: CGPoint, _ way: CGVector) -> CGFloat {
        guard var last = area.last else { return .infinity }
        var nearest: CGFloat = .infinity
        for corner in area {
            let ex: CGFloat = corner.x - last.x, ey: CGFloat = corner.y - last.y
            let dx: CGFloat = last.x - p.x, dy: CGFloat = last.y - p.y
            let turn: CGFloat = way.dx * ey - way.dy * ex
            if abs(turn) > 0.000_001 {
                let along: CGFloat = (dx * ey - dy * ex) / turn
                let side: CGFloat = (dx * way.dy - dy * way.dx) / turn
                if along >= 0, side >= 0, side <= 1 { nearest = min(nearest, along) }
            }
            last = corner
        }
        return nearest
    }

    /// Länge bis vor das erste Zeichen im Weg, höchstens die ganze.
    private static func free(_ reach: CGVector, from seat: CGPoint, others: [(point: CGPoint, radius: CGFloat)]) -> CGFloat {
        let whole = hypot(reach.dx, reach.dy)
        let ux = reach.dx / whole, uy = reach.dy / whole
        let slope = CGFloat(tan(ScentFlag.halfAngle * .pi / 180))
        var length = whole
        for other in others {
            let dx = other.point.x - seat.x, dy = other.point.y - seat.y
            let along = dx * ux + dy * uy, across = abs(dx * uy - dy * ux)
            guard along > 0, across < along * slope + other.radius + 3 else { continue }
            length = min(length, along - other.radius - 4)
        }
        return length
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

    private static let markShift = CGSize(width: 8, height: 7)
    private static func markSize(_ radius: CGFloat) -> CGFloat { max(14, radius * 0.66) }

    /// Fläche der Marke um einen Sitz bei `seat`: Sie ragt über den Ring hinaus, dort steht kein Name.
    static func markBox(at seat: CGPoint, radius: CGFloat, markLeads: Bool) -> CGRect {
        let side: CGFloat = markSize(radius) + 4, out: CGFloat = radius + markShift.width
        return CGRect(x: markLeads ? seat.x - out : seat.x + out - side, y: seat.y - radius - markShift.height, width: side, height: side)
    }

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
                    let size = Self.markSize(radius)
                    Image(systemName: symbol).resizable()
                        .foregroundStyle(AppRecipe.color(fit))
                        .background(AppRecipe.page, in: Circle())
                        .frame(width: size, height: size)
                        .padding(2)
                        .background(AppRecipe.page, in: Circle())
                        // So weit außen, dass sie das Dach des Hochsitzes nicht berührt.
                        .offset(x: markLeads ? -Self.markShift.width : Self.markShift.width, y: -Self.markShift.height)
                }
            }
    }
}

/// Weißer Rand (etwa 3 pt) um Schrift auf der Karte, wie auf gedruckten Karten. Vier weiche Schatten übereinander statt verschobener harter Kopien:
/// Die ergaben an runden Buchstaben sichtbare Stufen.
struct Halo: ViewModifier {
    func body(content: Content) -> some View {
        let bg = AppRecipe.page
        content
            .shadow(color: bg, radius: 0.9).shadow(color: bg, radius: 0.9)
            .shadow(color: bg, radius: 0.9).shadow(color: bg, radius: 1.2)
    }
}

/// Wo die Namen auf der Karte stehen: unter dem Zeichen, sonst zur Seite gerückt oder darüber. Nichts überdeckt sich, nichts ragt aus dem Bild.
enum NameLayout {
    struct Item {
        var id: UUID
        var isSeat: Bool
        /// Mitte des Zeichens.
        var point: CGPoint
        /// Wo es wirklich steht, falls das Zeichen dichten Nachbarn ausweicht (neue Gestaltung).
        var home: CGPoint?
        var radius: CGFloat
        /// Größe des Namens.
        var size: CGSize
        /// Marke, die über das Zeichen hinausragt (`SeatPin.markBox`).
        var mark: CGRect?
        /// Passt jetzt nicht oder ist kein Sitz: Sein Name darf bei Platzmangel eher fehlen (neue Gestaltung).
        var isMinor = false
        /// Passt nicht, während ein anderer empfohlen wird: Sein Name kommt zuletzt, nur auf wirklich freien Platz (neue Gestaltung).
        var isSpare = false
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
        // Wer keine Beschriftung haben soll, braucht auch keinen Platz dafür.
        let named = items.filter { $0.size.width > 0 }
        let tight = Set(named.filter { item in
            guard let spot = full[item.id] else { return true }
            let box = CGRect(x: item.point.x + spot.x - item.size.width / 2, y: item.point.y + spot.y - item.size.height / 2,
                             width: item.size.width, height: item.size.height)
            return plumes.contains { covers($0, box) } || borders.contains { crosses($0, box) }
        }.map(\.id))
        guard !tight.isEmpty else { return full.mapValues { Spot(offset: $0) } }
        func shortened(_ ids: Set<UUID>) -> [UUID: Spot] {
            let smaller = items.map { item -> Item in
                var item = item
                if ids.contains(item.id) { item.size = short[item.id] ?? item.size }
                return item
            }
            let placed = place(smaller, in: bounds, avoiding: borders, plumes: plumes, strict: strict)
            return Dictionary(uniqueKeysWithValues: placed.map { ($0.key, Spot(offset: $0.value, isShort: ids.contains($0.key))) })
        }
        let some = shortened(tight)
        // Stehen die Sitze so dicht, dass einer ohne Namen bliebe, zählen die Namen mehr als die Zeilen darunter.
        let seats = named.filter(\.isSeat).map(\.id)
        guard seats.contains(where: { some[$0] == nil }) else { return some }
        let all = shortened(Set(items.map(\.id)))
        func count(_ spots: [UUID: Spot]) -> Int { seats.filter { spots[$0] != nil }.count }
        return count(all) > count(some) ? all : some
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
            let beside = item.radius + 8 + item.size.width / 2, half = item.size.height / 2
            let tries = [CGPoint(x: 0, y: down), CGPoint(x: -side / 2, y: down), CGPoint(x: side / 2, y: down), CGPoint(x: -side, y: down),
                         CGPoint(x: side, y: down), CGPoint(x: 0, y: -down - 4), CGPoint(x: -side, y: -down - 4), CGPoint(x: side, y: -down - 4),
                         CGPoint(x: -beside, y: 0), CGPoint(x: beside, y: 0), CGPoint(x: -beside, y: half), CGPoint(x: beside, y: half),
                         CGPoint(x: -beside, y: -half), CGPoint(x: beside, y: -half)]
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
            // Etwas Luft ringsum, damit kein fremder Punkt am Namen klebt. Bei sehr großer Schrift brauchen Kirrung und Suhle mehr davon:
            // Lieber steht dort nur ihr Zeichen als ein Name dicht an einem Sitz.
            let isRoomy = strict && !item.isSeat
            let air = isRoomy ? CGSize(width: 14, height: 10) : CGSize(width: 5, height: 2)
            let others = isRoomy ? taken.filter { !$0.contains(item.point) } : taken
            let clear = options.filter { offset in !others.contains { $0.intersects(box(offset).insetBy(dx: -air.width, dy: -air.height)) } }
            // Zuerst die Plätze, die oben und unten ganz im Freien liegen.
            let open = clear.filter { box($0).minY >= bounds.minY && box($0).maxY <= bounds.maxY } + clear
            let inland = open.filter { offset in !borders.contains { crosses($0, box(offset).insetBy(dx: -4, dy: -3)) } }
            let calm = inland.first { offset in !plumes.contains { covers($0, box(offset)) } }
            let found: CGPoint? = calm ?? inland.first ?? (strict ? nil : open.first)
            guard let spot = found else { continue }
            result[item.id] = spot
            taken.append(box(spot))
        }
        return result
    }

    /// Namen für Kirrung, Suhle und Co. in der Übersicht: nur, wo ringsum nichts liegt, kein Zeichen, Name, keine Fahne und keine Grenze. Sonst fehlt der
    /// Eintrag und es bleibt beim Zeichen. `boxes`: alles, was schon auf der Karte steht, auch die Zeichen dieser Einrichtungen selbst.
    static func extras(_ items: [Item], around boxes: [CGRect], in bounds: CGRect, avoiding borders: [[CGPoint]], plumes: [[CGPoint]]) -> [UUID: Spot] {
        var taken = boxes
        var result: [UUID: Spot] = [:]
        for item in items where item.size.width > 0 {
            // Das eigene Zeichen darf dicht am Namen stehen, alles andere braucht deutlich Luft.
            let others = taken.filter { !$0.contains(item.point) }
            let down = item.radius + 5 + item.size.height / 2
            let beside = item.radius + 8 + item.size.width / 2
            let tries = [CGPoint(x: 0, y: down), CGPoint(x: 0, y: -down), CGPoint(x: beside, y: 0), CGPoint(x: -beside, y: 0)]
            for offset in tries {
                let box = CGRect(x: item.point.x + offset.x - item.size.width / 2, y: item.point.y + offset.y - item.size.height / 2,
                                 width: item.size.width, height: item.size.height)
                let wide = box.insetBy(dx: -10, dy: -8)
                guard bounds.contains(box), !others.contains(where: { $0.intersects(wide) }) else { continue }
                guard !borders.contains(where: { crosses($0, wide) }), !plumes.contains(where: { covers($0, wide) }) else { continue }
                result[item.id] = Spot(offset: offset)
                taken.append(box)
                break
            }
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

/// Weicher Auslauf unter dem Kopf auf Luftbildern: Dort sähe die harte Kante der hellen Karte wie ein aufgeklebter Balken aus.
enum HeadFade {
    /// Bis hierhin (Anteil der Höhe) steht Schrift darauf.
    static let text: CGFloat = 0.74
    static let stops: [Gradient.Stop] = [
        .init(color: AppRecipe.page, location: 0), .init(color: AppRecipe.page.opacity(0.93), location: 0.66), .init(color: AppRecipe.page.opacity(0.76), location: 0.76),
        .init(color: AppRecipe.page.opacity(0.42), location: 0.86), .init(color: AppRecipe.page.opacity(0.14), location: 0.94), .init(color: AppRecipe.page.opacity(0), location: 1)
    ]
}

/// Eigene Sichtung auf der laufenden Karte: das blanke Trittsiegel aus dem Einstieg, ohne Scheibe, damit sie nie wie ein Abschuss aussieht.
/// Arten ohne bestätigtes Siegel zeigen ein Auge.
struct SightingTrace: View {
    let species: Species
    let day: Date

    var body: some View {
        Group {
            if species.sign != nil {
                TrackIcon(species: species, size: 19)
            } else {
                Image(systemName: "eye").font(.system(size: 13, weight: .semibold)).foregroundStyle(AppRecipe.ink)
            }
        }
        .frame(width: 22, height: 22)
        .modifier(Halo())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([T("entry.sighting"), species.title, day.longDay].joined(separator: ", "))
    }
}

/// Wo Sichtungen in der Übersicht stehen: neben Zeichen und Namen, nie darauf, und nicht dicht an dicht. Wer keinen Platz hat, erscheint beim Hineinzoomen.
enum TraceLayout {
    static let half: CGFloat = 10
    /// Weiter rückt keine zur Seite, damit sie an ihrem Ort bleibt.
    static let step: CGFloat = 16
    /// So weit sind zwei Sichtungen mindestens auseinander.
    static let gap: CGFloat = 36
    /// So viel Luft bleibt in der Übersicht zu Zeichen und Namen: Eine Pfote klebt nie unter einer Zeile.
    static let air: CGFloat = 8

    /// Versatz je Sichtung, die jüngste zuerst gesetzt. `gap` 0 = alle bleiben stehen, auch dicht nebeneinander.
    static func offsets(_ places: [(id: UUID, point: CGPoint)], around boxes: [CGRect], gap: CGFloat = TraceLayout.gap,
                        air: CGFloat = 0) -> [UUID: CGPoint] {
        let s = step * 0.7
        let tries: [CGPoint] = [
            .zero, CGPoint(x: 0, y: step), CGPoint(x: 0, y: -step), CGPoint(x: step, y: 0), CGPoint(x: -step, y: 0),
            CGPoint(x: s, y: s), CGPoint(x: -s, y: s), CGPoint(x: s, y: -s), CGPoint(x: -s, y: -s)
        ]
        var result: [UUID: CGPoint] = [:], taken: [CGPoint] = []
        for place in places {
            let free = tries.first { offset in
                let p = CGPoint(x: place.point.x + offset.x, y: place.point.y + offset.y)
                let box = CGRect(x: p.x - half, y: p.y - half, width: 2 * half, height: 2 * half).insetBy(dx: -air, dy: -air)
                return !boxes.contains { $0.intersects(box) } && !taken.contains { hypot($0.x - p.x, $0.y - p.y) < gap }
            }
            guard let offset = free else { continue }
            result[place.id] = offset
            taken.append(CGPoint(x: place.point.x + offset.x, y: place.point.y + offset.y))
        }
        return result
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
    /// Jeder Tag, den die App nennt, läuft hierüber: in der gewählten Sprache und im gregorianischen Kalender.
    func text(_ style: Date.FormatStyle, locale: Locale = LanguageChoice.locale, device: Calendar = .current) -> String {
        var own = style
        own.locale = locale
        own.calendar = LanguageChoice.calendar(device: device)
        return formatted(own).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// „20. Dez.“, der Tag bricht nie vom Monat ab.
    var shortDay: String { text(.dateTime.day().month(.abbreviated)) }
    /// „2. Dezember“
    var longDay: String { text(.dateTime.day().month(.wide)) }
    var clock: String { formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: LanguageChoice.locale)) }
}
