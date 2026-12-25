import SwiftUI
import SwiftData
import PhotoCore

/// Startargumente für automatische Bildschirmfotos (`screenshots.txt`).
enum ScreenshotSupport {
    /// `-startTab map|log|sit|me`
    static var startTab: String {
        let raw = UserDefaults.standard.string(forKey: "startTab") ?? "map"
        return ["map", "log", "sit", "me"].contains(raw) ? raw : "map"
    }
    /// `-seedDemo YES` legt das Beispiel-Revier an (nur wenn noch nichts gespeichert ist).
    static var seedDemo: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }
    /// `-shotOpen menu|harvest|harvestFilled|sighting|facility|seat|draw|wind|about|editHarvest|logSightings`
    static var open: String? { UserDefaults.standard.string(forKey: "shotOpen") }
    /// Bildschirmfotos zeigen 9:41 in der Statusleiste: Restzeiten und „Stand“ damit rechnen (Designprüfung D5).
    static var now: Date {
        let d = Date()
        guard UserDefaults.standard.object(forKey: "shotStage") != nil else { return d }
        return Calendar.current.date(bySettingHour: 9, minute: 41, second: 0, of: d) ?? d
    }
}

/// „W, NW oder SW“ in der App-Sprache.
func orList(_ items: [String]) -> String {
    guard items.count > 1 else { return items.first ?? "" }
    return items.dropLast().joined(separator: ", ") + " " + T("list.or") + " " + items[items.count - 1]
}

/// Beispiel-Revier für Bildschirmfotos und den ersten Blick (Vogelsberg, Hessen; frei erfundene Namen und Zahlen).
enum DemoData {
    static let center = Coord(lat: 50.5050, lon: 9.2400)

    private static func p(_ dLat: Double, _ dLon: Double) -> Coord { Coord(lat: center.lat + dLat, lon: center.lon + dLon) }

    static let boundary: [Coord] = [
        p(0.0080, -0.0120), p(0.0095, 0.0060), p(0.0040, 0.0140), p(-0.0060, 0.0125), p(-0.0090, -0.0020), p(-0.0030, -0.0135)
    ]

    struct Place {
        /// `demo.<key>` ist der Name in der App-Sprache.
        let key: String
        let kind: FacilityKind
        let coord: Coord
        let winds: [WindDir]

        var name: String { T("demo.\(key)") }
    }

    /// Der Sitz auf den Fotos der Sitzkarte und des Abschusses.
    static var photoSeat: String { T("demo.stream") }

    static let seats: [Place] = [
        Place(key: "oak", kind: .pulpit, coord: p(0.0045, -0.0060), winds: [.sw, .w, .s]),
        Place(key: "meadow", kind: .highSeat, coord: p(0.0060, 0.0070), winds: [.n, .ne]),
        Place(key: "stream", kind: .highSeat, coord: p(-0.0020, 0.0040), winds: [.w, .nw]),
        Place(key: "thicket", kind: .highSeat, coord: p(-0.0055, -0.0070), winds: [.sw, .s]),
        Place(key: "bait", kind: .bait, coord: p(-0.0005, -0.0030), winds: []),
        Place(key: "camera", kind: .camera, coord: p(-0.0045, 0.0090), winds: [])
    ]

    @MainActor
    static func seedIfNeeded(_ context: ModelContext) {
        #if DEBUG
        // Fotos laufen nacheinander in derselben App: Leere Seiten brauchen einen leeren Speicher, andere Sprachen eigene Namen.
        if UserDefaults.standard.object(forKey: "shotStage") != nil, let old = try? context.fetch(FetchDescriptor<Revier>()).first,
           !ScreenshotSupport.seedDemo || old.name != T("demo.revier") {
            try? Wipe.entries(in: context)
        }
        #endif
        guard ScreenshotSupport.seedDemo else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<Revier>())) ?? 0
        guard existing == 0 else { return }
        let revier = Revier(name: T("demo.revier"), boundary: boundary)
        context.insert(revier)
        var ids: [String: UUID] = [:]
        for seat in seats {
            let f = Facility(name: seat.name, kind: seat.kind, at: seat.coord, goodWinds: seat.winds, revierID: revier.id)
            context.insert(f)
            ids[seat.key] = f.id
        }
        let cal = Calendar.current
        func day(_ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
            cal.date(from: DateComponents(year: HuntingYear.startYear(of: Date()), month: m, day: d, hour: h, minute: min)) ?? Date()
        }
        // Einträge über bzw. unter dem Namen des Sitzes, damit sie ihn auf dem Foto nicht verdecken (Fotos 20.12.).
        let harvests: [(Species, Sex, AgeClass, Double?, Date, String, Coord, HuntType)] = [
            (.reh, .male, .yearling, 14, day(12, 2, 16, 31), "oak", p(0.0061, -0.0047), .stand),
            (.schwarzwild, .male, .yearling, 38, day(11, 28, 17, 5), "stream", p(-0.0004, 0.0054), .stand),
            (.fuchs, .male, .adult, nil, day(11, 21, 7, 40), "thicket", p(-0.0039, -0.0056), .stand),
            (.reh, .female, .adult, 16, day(11, 9, 16, 50), "meadow", p(0.0076, 0.0083), .stand),
            (.reh, .female, .young, 9, day(11, 9, 16, 58), "meadow", p(0.0078, 0.0058), .stand),
            (.schwarzwild, .female, .young, 21, day(10, 17, 19, 20), "stream", p(-0.0003, 0.0026), .stand),
            (.reh, .male, .adult, 17, day(5, 12, 5, 50), "oak", p(0.0063, -0.0075), .stand)
        ]
        for (s, x, a, w, d, seat, coord, hunt) in harvests {
            let h = Harvest(species: s, sex: x, age: a, date: d, at: coord)
            h.weightKg = w
            h.facilityID = ids[seat]
            h.revierID = revier.id
            h.hunt = hunt
            context.insert(h)
        }
        let sightings: [(Species, Int, Date, String, Coord)] = [
            (.reh, 3, day(12, 8, 16, 10), "oak", p(0.0016, -0.0045)),
            (.schwarzwild, 2, day(12, 8, 17, 20), "stream", p(-0.0050, 0.0028)),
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
    }
}

/// Auswahl-Knopf (Wildart, Windrichtung …): gefüllt, wenn gewählt.
struct SelectChip: View {
    let title: String
    let selected: Bool
    /// Haken vor dem gewählten Wort. In Rastern mit fester Breite aus, damit nichts springt.
    var showsCheck = true
    /// Ganze Breite der Rasterzelle ausfüllen.
    var fills = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if selected, showsCheck { Image(systemName: "checkmark").font(.footnote.weight(.bold)) }
                Text(title).font(selected ? JKFont.bodyStrong : JKFont.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, fills ? 4 : 14)
            .padding(.vertical, 8)
            .frame(maxWidth: fills ? .infinity : nil, minHeight: 50)
            // Ausgewählt Tinte mit weißer Schrift, sonst weiß mit feinem Rand: die Wahl ist eindeutig, nichts wirkt gesperrt.
            .foregroundStyle(selected ? AppRecipe.onInk : Color.primary)
            .background(selected ? AppRecipe.ink : AppRecipe.card, in: RoundedRectangle(cornerRadius: 25, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 25, style: .continuous).strokeBorder(selected ? Color.clear : AppRecipe.chipLine, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Wind in Kurzform: „SW 3“, ohne gewählte Stärke nur „SW“.
enum WindText {
    static func short(_ dir: WindDir, _ strength: Int?) -> String {
        strength.map { "\(dir.title) \($0)" } ?? dir.title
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
            Spacer(minLength: 8)
            Link(T("wind.legal"), destination: wind.attribution?.legalPageURL ?? Self.legalPage)
                .font(JKFont.note).underline()
                .foregroundStyle(Color.readableSecondary)
        }
    }

    private var fallback: some View {
        Text("\u{F8FF} Weather").font(.footnote.weight(.semibold)).foregroundStyle(Color.primary)
    }
}

/// Zeichen einer Einrichtung auf der Karte: Sitze gefüllt in der Windfarbe mit Haken, Welle oder Kreuz (auch ohne Farben lesbar),
/// andere Einrichtungen klein und weiß. Die Tippfläche ist größer als das Zeichen, damit sie mit Handschuhen zu treffen ist.
struct FacilityPin: View {
    let facility: Facility
    let wind: WindDir?
    var selected = false
    var showName = true

    /// Durchmesser des Zeichens; `MapScreen` rechnet damit, welche Namen Platz haben.
    static func size(isSeat: Bool, selected: Bool) -> CGFloat { isSeat ? (selected ? 42 : 34) : (selected ? 32 : 26) }

    var body: some View {
        let isSeat = facility.kind.isSeat
        let fit = isSeat ? facility.fit(wind) : .unknown
        let size = Self.size(isSeat: isSeat, selected: selected)
        Circle()
            .fill(isSeat ? (fit == .unknown ? AppRecipe.ink : AppRecipe.flagColor(fit)) : AppRecipe.card)
            .overlay(Circle().strokeBorder(isSeat ? AppRecipe.card : AppRecipe.ink, lineWidth: isSeat ? 3 : 2))
            .overlay {
                Image(systemName: fit.symbol ?? facility.kind.symbol)
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundStyle(isSeat ? AppRecipe.card : AppRecipe.ink)
            }
            .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
            .frame(width: size, height: size)
            .frame(width: 52, height: 52)
            .contentShape(Circle())
            .overlay(alignment: .top) {
                if showName {
                    Text(facility.name).font(.custom(JKFont.strong, fixedSize: 14)).foregroundStyle(AppRecipe.ink)
                        .lineLimit(1)
                        .fixedSize()
                        .modifier(Halo())
                        .offset(y: 26 + size / 2 + 3)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(facility.name), \(facility.kind.title)\(isSeat ? ", " + fit.title : "")")
    }
}

/// Weißer Rand (etwa 3 pt) um Schrift auf der Karte, wie auf gedruckten Karten.
struct Halo: ViewModifier {
    func body(content: Content) -> some View {
        let bg = AppRecipe.card
        content
            .shadow(color: bg, radius: 0, x: 1.5, y: 0).shadow(color: bg, radius: 0, x: -1.5, y: 0)
            .shadow(color: bg, radius: 0, x: 0, y: 1.5).shadow(color: bg, radius: 0, x: 0, y: -1.5)
            .shadow(color: bg, radius: 1.5)
    }
}

/// Runder Punkt für Abschuss (Gelb, Kreuz) und Sichtung (Schwarz, Auge).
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
            .overlay(Circle().stroke(.white, lineWidth: 2))
    }
}

extension Date {
    var shortDay: String { formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale)) }
    var clock: String { formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: LanguageChoice.locale)) }
}
