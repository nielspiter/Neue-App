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
    /// `-shotOpen menu|harvest|sighting|facility|seat|draw|wind`
    static var open: String? { UserDefaults.standard.string(forKey: "shotOpen") }
    /// `-shotEmpty YES`: leeres Lager nur im Speicher (Zustand „kein Revier“, auch wenn vorher ein Foto das Beispiel angelegt hat).
    static var empty: Bool { UserDefaults.standard.bool(forKey: "shotEmpty") }
    /// `-shotSpecies reh` und `-shotPiece YES`: Schritte im Abschuss-Formular schon beantwortet.
    static var species: Species? { UserDefaults.standard.string(forKey: "shotSpecies").flatMap(Species.init(rawValue:)) }
    static var piece: Bool { UserDefaults.standard.bool(forKey: "shotPiece") }
    /// `-shotTomorrow YES`: Ansitz für morgen.
    static var tomorrow: Bool { UserDefaults.standard.bool(forKey: "shotTomorrow") }
    /// `-shotZoom 0.4`: Karte näher am Revier (1 = ganzes Revier).
    static var zoom: Double? { UserDefaults.standard.object(forKey: "shotZoom") == nil ? nil : UserDefaults.standard.double(forKey: "shotZoom") }
}

/// Gewähltes Revier und was dazu gehört (Karte, Ansitz und Wetter zeigen denselben Ort).
enum Ground {
    static let storageKey = "map.revier"

    static func current(_ reviere: [Revier], _ raw: String) -> Revier? {
        reviere.first { $0.id.uuidString == raw } ?? reviere.first
    }

    /// Ort des Reviers: Mitte der Grenze, ohne Grenze der erste Sitz; sonst `nil` (nie ein Beispiel-Ort).
    static func place(_ revier: Revier?, _ facilities: [Facility]) -> Coord? {
        revier?.center ?? facilities.first { $0.kind.isSeat }?.coord
    }

    /// Sitze des gewählten Reviers (und solche ohne Revier), nach Wind sortiert.
    static func seats(_ facilities: [Facility], in revier: Revier?, wind: WindDir?) -> [Facility] {
        facilities.filter { $0.kind.isSeat && (revier == nil || $0.revierID == nil || $0.revierID == revier?.id) }
            .sorted { ($0.fit(wind), $0.name) < ($1.fit(wind), $1.name) }
    }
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
            cal.date(from: DateComponents(year: 2026, month: m, day: d, hour: h, minute: min)) ?? Date()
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

/// Auswahl-Knopf (Wildart, Geschlecht …): gewählt schwarz mit weißer Schrift, sonst weiß mit feinem Rand.
struct SelectChip: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).jkRole(.bodyStrong)
                .lineLimit(1).minimumScaleFactor(0.7)
                .padding(.horizontal, 14)
                .frame(minWidth: 44, minHeight: 44)
                .foregroundStyle(selected ? AppRecipe.onInk : Color.primary)
                .background(selected ? AppRecipe.ink : Color(uiColor: .secondarySystemGroupedBackground), in: Capsule())
                .overlay(Capsule().strokeBorder(selected ? Color.clear : AppRecipe.chipEdge, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Beantwortete Frage im Formular: eine Zeile, antippen zum Ändern.
struct AnsweredRow: View {
    let title: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title).foregroundStyle(.secondary)
                Spacer(minLength: 8)
                Text(value).jkRole(.bodyStrong).foregroundStyle(.primary).multilineTextAlignment(.trailing)
                Image(systemName: "pencil").font(.footnote).foregroundStyle(.secondary).accessibilityHidden(true)
            }
            .frame(minHeight: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Zeichen einer Einrichtung auf der Karte: Sitze als Punkt von 32 pt mit Rand in der Wind-Farbe, alles andere kleiner und neutral.
/// Der Name steht frei daneben, mit Haken, Welle oder Kreuz für alle, die die Farben nicht unterscheiden.
struct FacilityPin: View {
    let facility: Facility
    let wind: WindDir?
    var selected = false
    var name: MapLayout.Spot?
    var nameWidth: CGFloat = 0
    /// Einträge, die hier liegen (nur bei gezeigter Ebene).
    var entries = 0

    static func radius(_ f: Facility, selected: Bool) -> CGFloat { f.kind.isSeat ? (selected ? 19 : 16) : 12 }

    var body: some View {
        let seat = facility.kind.isSeat
        let fit = seat ? facility.fit(wind) : .unknown
        let color = seat && fit != .unknown ? AppRecipe.flag(fit) : AppRecipe.ink
        let r = Self.radius(facility, selected: selected)
        ZStack {
            Circle().fill(Color(uiColor: .systemBackground))
            Circle().strokeBorder(color, lineWidth: seat ? 3 : 1.5)
            Image(systemName: facility.kind.symbol)
                .font(.system(size: seat ? 13 : 10, weight: .semibold))
                .foregroundStyle(AppRecipe.ink)
        }
        .frame(width: r * 2, height: r * 2)
        .overlay(alignment: .topTrailing) {
            if entries > 0 {
                Text("\(entries)").font(.system(size: 10, weight: .bold)).foregroundStyle(AppRecipe.onSignal)
                    .frame(minWidth: 16, minHeight: 16)
                    .background(AppRecipe.signal, in: Circle())
                    .offset(x: 5, y: -5)
            }
        }
        .overlay {
            if let name {
                MapName(text: facility.name, fit: seat ? fit : .unknown)
                    .offset(offset(name, radius: r))
            }
        }
        .frame(width: 44, height: 44)
        .contentShape(Circle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(facility.name), \(facility.kind.title)\(seat ? ", " + fit.title : "")")
    }

    private func offset(_ spot: MapLayout.Spot, radius: CGFloat) -> CGSize {
        let r = MapLayout.nameRect(.init(id: facility.id, center: .zero, radius: radius, nameWidth: nameWidth), spot)
        return CGSize(width: r.midX, height: r.midY)
    }
}

/// Name auf der Karte: 13 pt mit 3 pt breitem hellem Rand (im Dunkeln dunkel), damit er über Linien und Wald lesbar bleibt.
struct MapName: View {
    let text: String
    let fit: WindFit

    static func width(_ text: String, fit: WindFit) -> CGFloat {
        let font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width) + (symbol(fit) == nil ? 4 : 19)
    }

    static func symbol(_ fit: WindFit) -> String? {
        switch fit {
        case .good: return "checkmark"
        case .borderline: return "alternatingcurrent"
        case .bad: return "xmark"
        case .unknown: return nil
        }
    }

    private static let edge: [CGSize] = (0..<12).map {
        let a = Double($0) * .pi / 6
        return CGSize(width: cos(a) * 1.5, height: sin(a) * 1.5)
    }

    private var label: some View {
        HStack(spacing: 3) {
            if let s = Self.symbol(fit) { Image(systemName: s).font(.system(size: 10, weight: .heavy)) }
            Text(text).font(.system(size: 13, weight: .semibold))
        }
        .fixedSize()
    }

    var body: some View {
        ZStack {
            ForEach(Array(Self.edge.enumerated()), id: \.offset) { item in
                label.foregroundStyle(Color(uiColor: .systemBackground)).offset(item.element)
            }
            label.foregroundStyle(.primary)
        }
        .accessibilityHidden(true)
    }
}

/// Runder Punkt für Abschuss (Gelb, Fadenkreuz) und Sichtung (Schwarz, Auge); mehrere an einer Stelle als Zahl.
struct EntryDot: View {
    let color: Color
    let symbol: String
    var foreground: Color = .white
    var size: CGFloat = 20
    var count = 1

    var body: some View {
        Group {
            if count > 1 {
                Text("\(count)").font(.system(size: 11, weight: .bold))
            } else {
                Image(systemName: symbol).font(.system(size: size * 0.45, weight: .bold))
            }
        }
        .foregroundStyle(foreground)
        .frame(width: size, height: size)
        .background(color, in: Circle())
        .overlay(Circle().stroke(.white, lineWidth: 1.5))
    }
}

extension Date {
    var shortDay: String { formatted(.dateTime.day().month(.abbreviated)) }
    var clock: String { formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: LanguageChoice.locale)) }
}

/// Wind-Kompass je Sitz (Markenzeichen nach Blindtest Runde 1, `entwuerfe/v4/blindtest.md`): Kreis mit den guten Windrichtungen
/// des Sitzes als Sektoren und dem heutigen Wind als Pfeil (zeigt, wohin die Witterung zieht). Die Farbe der Sektoren ist das einzige
/// Ampel-Signal: passt = Sektor unter dem Pfeil gefüllt, sonst nur angedeutet.
/// `daylight`: Rest des heutigen Büchsenlichts (0…1) als Außenbogen, 6 pt, im Uhrzeigersinn ab oben.
struct WindCompass: View {
    let good: [WindDir]
    let wind: WindDir?
    var size: CGFloat = 44
    var daylight: Double?

    var body: some View {
        dial.overlay {
            if let daylight {
                ZStack {
                    Circle().stroke(AppRecipe.hairline, lineWidth: 6)
                    Circle().trim(from: 0, to: min(max(daylight, 0), 1))
                        .stroke(AppRecipe.light, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .padding(-13)
                .accessibilityHidden(true)
            }
        }
        .padding(daylight == nil ? 0 : 16)
    }

    private var dial: some View {
        let fit = WindFit.rate(wind: wind, good: good)
        return Canvas { ctx, sz in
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
                    ctx.draw(Text(d.title).font(.system(size: max(10, r * 0.13), weight: .bold)).foregroundColor(.primary), at: p)
                }
            }
            if let w = wind {
                let a = Angle.degrees(w.scentDegrees - 90).radians
                let tip = CGPoint(x: c.x + cos(a) * r * 0.8, y: c.y + sin(a) * r * 0.8)
                let tail = CGPoint(x: c.x - cos(a) * r * 0.55, y: c.y - sin(a) * r * 0.55)
                var shaft = Path(); shaft.move(to: tail); shaft.addLine(to: tip)
                ctx.stroke(shaft, with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: max(2, r * 0.05), lineCap: .round))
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
