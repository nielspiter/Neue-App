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

    @MainActor
    static func seedIfNeeded(_ context: ModelContext) {
        guard ScreenshotSupport.seedDemo else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<Revier>())) ?? 0
        guard existing == 0 else { return }
        let c = center
        func p(_ dLat: Double, _ dLon: Double) -> Coord { Coord(lat: c.lat + dLat, lon: c.lon + dLon) }
        let revier = Revier(name: "Hirschberg", boundary: [
            p(0.0080, -0.0120), p(0.0095, 0.0060), p(0.0040, 0.0140), p(-0.0060, 0.0125), p(-0.0090, -0.0020), p(-0.0030, -0.0135)
        ])
        context.insert(revier)
        let seats: [(String, FacilityKind, Coord, [WindDir])] = [
            ("Eichenkanzel", .pulpit, p(0.0045, -0.0060), [.sw, .w, .s]),
            ("Wiesenleiter", .highSeat, p(0.0060, 0.0070), [.n, .ne]),
            ("Bachsitz", .highSeat, p(-0.0020, 0.0040), [.w, .nw]),
            ("Dickungsrand", .highSeat, p(-0.0055, -0.0070), [.sw, .s]),
            ("Kirrung Buche", .bait, p(-0.0005, -0.0030), []),
            ("Wildkamera Suhle", .camera, p(-0.0045, 0.0090), [])
        ]
        var ids: [String: UUID] = [:]
        for (name, kind, coord, winds) in seats {
            let f = Facility(name: name, kind: kind, at: coord, goodWinds: winds, revierID: revier.id)
            context.insert(f)
            ids[name] = f.id
        }
        let cal = Calendar.current
        func day(_ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
            cal.date(from: DateComponents(year: HuntingYear.startYear(of: Date()), month: m, day: d, hour: h, minute: min)) ?? Date()
        }
        // Einträge über bzw. unter dem Namen des Sitzes, damit sie ihn auf dem Foto nicht verdecken (Fotos 20.12.).
        let harvests: [(Species, Sex, AgeClass, Double?, Date, String, Coord, HuntType)] = [
            (.reh, .male, .yearling, 14, day(12, 2, 16, 31), "Eichenkanzel", p(0.0061, -0.0047), .stand),
            (.schwarzwild, .male, .yearling, 38, day(11, 28, 17, 5), "Bachsitz", p(-0.0004, 0.0054), .stand),
            (.fuchs, .male, .adult, nil, day(11, 21, 7, 40), "Dickungsrand", p(-0.0039, -0.0056), .stand),
            (.reh, .female, .adult, 16, day(11, 9, 16, 50), "Wiesenleiter", p(0.0076, 0.0083), .stand),
            (.reh, .female, .young, 9, day(11, 9, 16, 58), "Wiesenleiter", p(0.0078, 0.0058), .stand),
            (.schwarzwild, .female, .young, 21, day(10, 17, 19, 20), "Bachsitz", p(-0.0003, 0.0026), .stand),
            (.reh, .male, .adult, 17, day(5, 12, 5, 50), "Eichenkanzel", p(0.0063, -0.0075), .stand)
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
            (.reh, 3, day(12, 8, 16, 10), "Eichenkanzel", p(0.0016, -0.0045)),
            (.schwarzwild, 2, day(12, 8, 17, 20), "Bachsitz", p(-0.0050, 0.0028)),
            (.rotwild, 1, day(12, 1, 7, 30), "Dickungsrand", p(-0.0040, -0.0090)),
            (.fuchs, 1, day(11, 30, 16, 45), "Wiesenleiter", p(0.0030, 0.0088))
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
            .frame(maxWidth: fills ? .infinity : nil, minHeight: 44)
            // Ausgewählt Tinte mit weißer Schrift, sonst weiß mit feinem Rand: die Wahl ist eindeutig, nichts wirkt gesperrt.
            .foregroundStyle(selected ? AppRecipe.onInk : Color.primary)
            .background(selected ? AppRecipe.ink : Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(selected ? Color.clear : AppRecipe.chipLine, lineWidth: 1))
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

/// Zeichen einer Einrichtung auf der Karte (Designprüfung D3): Sitz als runder Punkt 32 pt mit Rand in der Wind-Farbe,
/// andere Einrichtungen kleiner. Name 13 pt mit weißem Rand; vor dem Sitznamen Haken, Welle oder Kreuz (lesbar ohne Farben, D2).
struct FacilityPin: View {
    let facility: Facility
    let wind: WindDir?
    var selected = false
    var showName = true

    var body: some View {
        let fit = facility.kind.isSeat ? facility.fit(wind) : .unknown
        let color = facility.kind.isSeat ? AppRecipe.color(fit) : AppRecipe.ink
        let size: CGFloat = facility.kind.isSeat ? (selected ? 38 : 32) : (selected ? 30 : 24)
        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .fill(Color(uiColor: .systemBackground))
                    .frame(width: size, height: size)
                    .overlay(Circle().stroke(color, lineWidth: facility.kind.isSeat ? 3 : 2))
                    .shadow(color: .black.opacity(0.18), radius: 2, y: 1)
                Image(systemName: facility.kind.symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(color)
            }
            if showName {
                HStack(spacing: 3) {
                    if facility.kind.isSeat, let symbol = fit.symbol {
                        Image(systemName: symbol).font(.system(size: 10, weight: .heavy)).foregroundStyle(color)
                    }
                    Text(facility.name).font(.custom(JKFont.strong, fixedSize: 13)).foregroundStyle(.primary)
                }
                .lineLimit(1)
                .modifier(Halo())
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(facility.name), \(facility.kind.title)\(facility.kind.isSeat ? ", " + fit.title : "")")
    }
}

/// Weißer Rand (etwa 3 pt) um Schrift auf der Karte, wie auf gedruckten Karten.
struct Halo: ViewModifier {
    func body(content: Content) -> some View {
        let bg = Color(uiColor: .systemBackground)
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

/// Wind-Kompass je Sitz (Markenzeichen nach Blindtest Runde 1, `entwuerfe/v4/blindtest.md`): Kreis mit den guten Windrichtungen
/// des Sitzes als Sektoren und dem heutigen Wind als Pfeil (zeigt, wohin die Witterung zieht). Die Farbe der Sektoren ist das einzige
/// Ampel-Signal: passt = Sektor unter dem Pfeil gefüllt, sonst nur angedeutet.
struct WindCompass: View {
    let good: [WindDir]
    let wind: WindDir?
    var size: CGFloat = 44

    var body: some View {
        let fit = WindFit.rate(wind: wind, good: good)
        Canvas { ctx, sz in
            let c = CGPoint(x: sz.width / 2, y: sz.height / 2)
            let r = min(sz.width, sz.height) / 2 - 1
            let ring = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
            ctx.fill(ring, with: .color(Color(uiColor: .secondarySystemGroupedBackground)))
            for d in good {
                // Kompass: 0° = Norden oben, im Uhrzeigersinn; Sektor ±22,5° um die Richtung, aus der der Wind kommt.
                let start = Angle.degrees(d.degrees - 22.5 - 90), end = Angle.degrees(d.degrees + 22.5 - 90)
                var p = Path()
                p.move(to: c)
                p.addArc(center: c, radius: r, startAngle: start, endAngle: end, clockwise: false)
                p.closeSubpath()
                // Blindtest R5: Sektoren zeigen immer die GUTEN Richtungen in Grün (Rot für „gut“ war missverständlich); passt der Wind, leuchtet sein Sektor.
                ctx.fill(p, with: .color(AppRecipe.good.opacity(d == wind ? 0.9 : 0.28)))
            }
            ctx.stroke(ring, with: .color(AppRecipe.hairline), lineWidth: 1)
            // Nordstrich
            if r < 40 {  // große Scheibe trägt „N“ statt Strich (v7: Strich strich das N durch)
                var n = Path(); n.move(to: CGPoint(x: c.x, y: c.y - r)); n.addLine(to: CGPoint(x: c.x, y: c.y - r + r * 0.25))
                ctx.stroke(n, with: .color(.secondary), lineWidth: max(1, r * 0.02))
            }
            // Runde 4, Nr. 4: ab mittlerer Größe Himmelsrichtungen, damit die Scheibe ohne Vorwissen lesbar ist.
            if r >= 40 {
                for d in [WindDir.n, .e, .s, .w] {
                    let a = Angle.degrees(d.degrees - 90).radians
                    let p = CGPoint(x: c.x + cos(a) * r * 0.78, y: c.y + sin(a) * r * 0.78)
                    ctx.draw(Text(d.title).font(.custom(JKFont.strong, fixedSize: max(10, r * 0.16))).foregroundColor(.primary), at: p)
                }
            }
            if let w = wind {
                let a = Angle.degrees(w.scentDegrees - 90).radians
                let tip = CGPoint(x: c.x + cos(a) * r * 0.8, y: c.y + sin(a) * r * 0.8)
                let tail = CGPoint(x: c.x - cos(a) * r * 0.55, y: c.y - sin(a) * r * 0.55)
                var shaft = Path(); shaft.move(to: tail); shaft.addLine(to: tip)
                ctx.stroke(shaft, with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: min(max(2, r * 0.05), 2.5), lineCap: .round))
                let l = a + .pi * 0.82, rr = r * 0.32
                var head = Path()
                head.move(to: tip)
                head.addLine(to: CGPoint(x: tip.x + cos(l) * rr, y: tip.y + sin(l) * rr))
                head.addLine(to: CGPoint(x: tip.x + cos(a - .pi * 0.82) * rr, y: tip.y + sin(a - .pi * 0.82) * rr))
                head.closeSubpath()
                ctx.fill(head, with: .color(AppRecipe.ink))
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel(fit.title)
    }
}

/// Markenzeichen Windfahne (Designprüfung D18): weißer Kreis mit 40°-Keil in die Richtung, in die die Witterung zieht.
struct WindFlagBadge: View {
    let wind: WindDir?
    var fit: WindFit = .good
    var size: CGFloat = 44

    var body: some View {
        Canvas { ctx, sz in
            let c = CGPoint(x: sz.width / 2, y: sz.height / 2), r = min(sz.width, sz.height) / 2 - 1
            let ring = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
            ctx.fill(ring, with: .color(Color(uiColor: .systemBackground)))
            ctx.stroke(ring, with: .color(Color(uiColor: .separator)), lineWidth: 1)
            if let wind {
                let a = Angle.degrees(wind.scentDegrees - 90).radians, half = Angle.degrees(20).radians
                for (outer, alpha) in [(0.92, 0.28), (0.6, 0.6)] {
                    var p = Path()
                    p.move(to: c)
                    p.addArc(center: c, radius: r * outer, startAngle: .radians(a - half), endAngle: .radians(a + half), clockwise: false)
                    p.closeSubpath()
                    ctx.fill(p, with: .color(AppRecipe.flagColor(fit == .unknown ? .good : fit).opacity(alpha)))
                }
            }
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - 3, y: c.y - 3, width: 6, height: 6)), with: .color(AppRecipe.ink))
        }
        .frame(width: size, height: size)
    }
}
