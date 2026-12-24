import SwiftUI

/// Der „Jetzt“-Zeitpunkt der App. Nur in Debug-Bauten verschiebbar (`-shotNow <Sekunden seit 1970>`), damit Bildschirmfotos
/// jeden Tag denselben Himmel zeigen.
enum SkyClock {
    static var now: Date {
        #if DEBUG
        let fixed = UserDefaults.standard.double(forKey: "shotNow")
        if fixed > 0 { return Date(timeIntervalSince1970: fixed) }
        #endif
        return .now
    }
}

/// Nur für Bildschirmfotos (`-shotBottom YES`): Seite beginnt am unteren Ende.
enum ShotArgs {
    static var anchor: UnitPoint? { UserDefaults.standard.bool(forKey: "shotBottom") ? .bottom : nil }
}

/// Alles, was der Himmelsbogen zeigt, fertig gerechnet (Markenzeichen, D1). Auf „Heute“ und „Himmel“ dieselbe Figur.
struct SkyArcModel: Equatable {
    var date: Date
    var place: SkyPlace
    var sun: SkyDay.ArcPlace
    var moon: SkyDay.ArcPlace
    var sunPass: SkyDay.Pass
    var moonPass: SkyDay.Pass
    var phase: MoonPhase
    var brightSide: Double
    var moonSign: Sign
    /// Planeten über dem Horizont (nur „Himmel“).
    var planets: [Planet: SkyDay.ArcPlace]

    init(date: Date, place: SkyPlace, withPlanets: Bool = false) {
        let lat = place.latitude, lon = place.longitude
        self.date = date
        self.place = place
        sun = SkyDay.arcPlace(.sun, at: date, latitude: lat, longitude: lon)
        moon = SkyDay.arcPlace(.moon, at: date, latitude: lat, longitude: lon)
        sunPass = SkyDay.pass(.sun, at: date, latitude: lat, longitude: lon)
        moonPass = SkyDay.pass(.moon, at: date, latitude: lat, longitude: lon)
        phase = MoonPhase(at: date)
        brightSide = MoonPhase.brightSide(at: date, latitude: lat, longitude: lon)
        moonSign = Sign(longitude: Ephemeris.position(of: .moon, jdUT: Ephemeris.julianDay(date)).longitude)
        var found: [Planet: SkyDay.ArcPlace] = [:]
        if withPlanets {
            for body in DailyReading.bodies where body != .sun && body != .moon {
                let at = SkyDay.arcPlace(body, at: date, latitude: lat, longitude: lon)
                if at.isUp { found[body] = at }
            }
        }
        planets = found
    }

    /// Ergebnis je Minute und Ort merken: Die Suche nach Auf- und Untergang läuft nicht bei jedem Neuzeichnen neu.
    @MainActor private static var cache: [String: SkyArcModel] = [:]
    @MainActor static func cached(date: Date, place: SkyPlace, withPlanets: Bool = false) -> SkyArcModel {
        let key = "\(Int(date.timeIntervalSince1970 / 60))|\(place.latitude)|\(place.longitude)|\(place.timeZone.identifier)|\(place.birthPlace ?? "")|\(place.lastSeen?.timeIntervalSince1970 ?? 0)|\(withPlanets)"
        if let known = cache[key] { return known }
        if cache.count > 8 { cache.removeAll() }
        let model = SkyArcModel(date: date, place: place, withPlanets: withPlanets)
        cache[key] = model
        return model
    }

    var phaseText: String { T(phase.name.key) + " · " + T("phase.lit", Int((phase.illuminated * 100).rounded())) }

    func timeText(_ date: Date?) -> String {
        date.map { DateText.nearTime($0, reference: self.date, zone: place.timeZone) } ?? "–"
    }

    /// Für VoiceOver: dieselbe Aussage als Satz.
    var spoken: String {
        func line(_ body: Planet, _ pass: SkyDay.Pass) -> String {
            let name = TransitText.body(body)
            if pass.rise == nil && pass.set == nil { return T(pass.isUp ? "arc.a11y.always" : "arc.a11y.never", name) }
            return T(pass.isUp ? "arc.a11y.up" : "arc.a11y.down", name, timeText(pass.rise), timeText(pass.set))
        }
        return [line(.sun, sunPass), line(.moon, moonPass), phaseText].joined(separator: ". ")
    }
}

/// Himmelsbogen über die ganze Breite: links Aufgang, rechts Untergang, Mond in echter Phase und Neigung, Sonne als oranger Punkt.
/// Steht ein Körper unter dem Horizont, wandert er blass unter der Linie von rechts zurück nach links.
struct SkyArc: View {
    let model: SkyArcModel
    static let archHeight: CGFloat = 150
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Große Schrift: Die Uhrzeiten stehen unter der Zeichnung, sonst lägen sie auf Bogen und Mond.
        let below = typeSize >= .xLarge
        VStack(spacing: 0) {
            Canvas { context, size in draw(context, size) }
                .frame(height: Self.archHeight + 34)
                .overlay(alignment: .bottom) { if !below { allTimes.offset(y: 8) } }
                .padding(.bottom, 8)
            if below { allTimes }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(model.spoken)
    }

    private var allTimes: some View {
        HStack(alignment: .top) {
            times(sun: model.sunPass.rise, moon: model.moonPass.rise, arrow: "arrow.up", edge: .leading)
            Spacer(minLength: 8)
            times(sun: model.sunPass.set, moon: model.moonPass.set, arrow: "arrow.down", edge: .trailing)
        }
    }

    private func times(sun: Date?, moon: Date?, arrow: String, edge: HorizontalAlignment) -> some View {
        VStack(alignment: edge, spacing: 2) {
            timeRow(sun, arrow: arrow) { Circle().fill(Ink.sun).frame(width: 8, height: 8) }
            timeRow(moon, arrow: arrow) { MoonDisc(illuminated: model.phase.illuminated, brightSide: model.brightSide).frame(width: 10, height: 10) }
        }
    }

    private func timeRow<Mark: View>(_ date: Date?, arrow: String, @ViewBuilder mark: () -> Mark) -> some View {
        HStack(spacing: 4) {
            mark().frame(width: 12)
            Image(systemName: arrow).font(.system(size: 9, weight: .semibold)).foregroundStyle(Ink.mute)
            Text(model.timeText(date)).font(InkFont.mono(13)).foregroundStyle(Ink.ink).lineLimit(1).minimumScaleFactor(0.7)
        }
    }

    /// Punkt auf dem Bogen bzw. auf dem flachen Weg unter dem Horizont.
    static func point(_ at: SkyDay.ArcPlace, width: CGFloat) -> CGPoint {
        let horizon = archHeight
        let a = width / 2 - 14, b = horizon - 16
        if at.isUp {
            let angle = Double.pi * (1 - at.t)
            return CGPoint(x: width / 2 + a * CGFloat(cos(angle)), y: horizon - b * CGFloat(sin(angle)))
        }
        // Unter dem Horizont bleibt links und rechts Platz für die Uhrzeiten.
        let inset: CGFloat = 112
        let x = (width - inset) - CGFloat(at.t) * (width - 2 * inset)
        return CGPoint(x: x, y: horizon + 18)
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let w = size.width
        var arch = Path()
        for i in 0...120 {
            let p = Self.point(SkyDay.ArcPlace(isUp: true, t: Double(i) / 120), width: w)
            if i == 0 { arch.move(to: p) } else { arch.addLine(to: p) }
        }
        context.stroke(arch, with: .color(Ink.midnight), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        var horizon = Path()
        horizon.move(to: CGPoint(x: 0, y: Self.archHeight))
        horizon.addLine(to: CGPoint(x: w, y: Self.archHeight))
        context.stroke(horizon, with: .color(Ink.line), lineWidth: 1)

        let moonAt = Self.point(model.moon, width: w), sunAt = Self.point(model.sun, width: w)
        var taken: [CGRect] = [CGRect(x: moonAt.x - 18, y: moonAt.y - 18, width: 36, height: 36),
                               CGRect(x: sunAt.x - 11, y: sunAt.y - 11, width: 22, height: 22)]
        // Planeten: kleiner Punkt auf dem Bogen, Name innen. Was sich überdecken würde, steht nur in der Liste darunter.
        for (body, at) in model.planets.sorted(by: { $0.value.t < $1.value.t }) {
            let p = Self.point(at, width: w)
            context.fill(Path(ellipseIn: CGRect(x: p.x - 5, y: p.y - 5, width: 10, height: 10)), with: .color(Ink.sheet))
            context.fill(Path(ellipseIn: CGRect(x: p.x - 3.5, y: p.y - 3.5, width: 7, height: 7)), with: .color(Ink.midnight))
            let label = context.resolve(Text(TransitText.body(body)).font(.system(size: 12, weight: .medium)).foregroundColor(Ink.ink))
            let box = label.measure(in: CGSize(width: 120, height: 20))
            let dx = w / 2 - p.x, dy = Self.archHeight - p.y
            let length = max(1, (dx * dx + dy * dy).squareRoot())
            let middle = CGPoint(x: p.x + dx / length * (box.width / 2 + 10), y: p.y + dy / length * 10 + 6)
            let rect = CGRect(x: middle.x - box.width / 2, y: middle.y - box.height / 2, width: box.width, height: box.height)
            if !taken.contains(where: { $0.intersects(rect.insetBy(dx: -3, dy: -1)) }), rect.maxY < Self.archHeight - 2 {
                taken.append(rect)
                context.draw(label, at: middle)
            }
        }

        var sunLayer = context
        sunLayer.opacity = model.sun.isUp ? 1 : 0.45
        sunLayer.fill(Path(ellipseIn: CGRect(x: sunAt.x - 10, y: sunAt.y - 10, width: 20, height: 20)), with: .color(Ink.sheet))
        sunLayer.fill(Path(ellipseIn: CGRect(x: sunAt.x - 7, y: sunAt.y - 7, width: 14, height: 14)), with: .color(Ink.sun))

        var moonLayer = context
        moonLayer.opacity = model.moon.isUp ? 1 : 0.45
        let radius: CGFloat = 14   // 28 pt, über wie unter dem Horizont (D1)
        let gap = radius + 4
        moonLayer.fill(Path(ellipseIn: CGRect(x: moonAt.x - gap, y: moonAt.y - gap, width: 2 * gap, height: 2 * gap)), with: .color(Ink.sheet))
        MoonDisc.draw(in: moonLayer, center: moonAt, radius: radius, illuminated: model.phase.illuminated, brightSide: model.brightSide)
    }
}

/// Bild der Begrüßungsseite: der Himmelsbogen mit dem Mond, wie er heute wirklich aussieht. Die Phase ist überall auf der Erde dieselbe,
/// deshalb braucht es dafür weder Ort noch Geburtsdaten.
struct WelcomeSky: View {
    var body: some View {
        let phase = MoonPhase(at: SkyClock.now)
        VStack(spacing: 10) {
            Canvas { context, size in
                let place = SkyDay.ArcPlace(isUp: true, t: 0.32)
                var arch = Path()
                for i in 0...120 {
                    let p = SkyArc.point(SkyDay.ArcPlace(isUp: true, t: Double(i) / 120), width: size.width)
                    if i == 0 { arch.move(to: p) } else { arch.addLine(to: p) }
                }
                context.stroke(arch, with: .color(Ink.midnight), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                var horizon = Path()
                horizon.move(to: CGPoint(x: 0, y: SkyArc.archHeight))
                horizon.addLine(to: CGPoint(x: size.width, y: SkyArc.archHeight))
                context.stroke(horizon, with: .color(Ink.line), lineWidth: 1)
                let at = SkyArc.point(place, width: size.width)
                context.fill(Path(ellipseIn: CGRect(x: at.x - 34, y: at.y - 34, width: 68, height: 68)), with: .color(Ink.sheet))
                MoonDisc.draw(in: context, center: at, radius: 28, illuminated: phase.illuminated, brightSide: phase.isWaxing ? 90 : 270)
            }
            .frame(height: SkyArc.archHeight + 2)
            .padding(.top, 12)
            Text(T("welcome.moon", T(phase.name.key), Int((phase.illuminated * 100).rounded())))
                .font(InkFont.text(15))
                .foregroundStyle(Ink.mute)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Mondscheibe in echter Phase: heller Teil und Schatten, gedreht wie am Himmel des Betrachters.
struct MoonDisc: View {
    let illuminated: Double
    let brightSide: Double

    var body: some View {
        Canvas { context, size in
            Self.draw(in: context, center: CGPoint(x: size.width / 2, y: size.height / 2), radius: min(size.width, size.height) / 2 - 0.5,
                      illuminated: illuminated, brightSide: brightSide)
        }
        .accessibilityHidden(true)
    }

    /// Umriss des beleuchteten Teils; ohne Drehung liegt die helle Seite rechts.
    static func litPath(center: CGPoint, radius r: CGFloat, illuminated k: Double, brightSide: Double) -> Path {
        let turn = (brightSide - 90) * .pi / 180
        func place(_ x: Double, _ y: Double) -> CGPoint {
            let rx = x * cos(turn) - y * sin(turn), ry = x * sin(turn) + y * cos(turn)
            return CGPoint(x: center.x + CGFloat(rx) * r, y: center.y + CGFloat(ry) * r)
        }
        var path = Path()
        let steps = 40
        for i in 0...steps {
            let a = -Double.pi / 2 + Double.pi * Double(i) / Double(steps)
            let p = place(cos(a), sin(a))
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        for i in 0...steps {
            let a = Double.pi / 2 - Double.pi * Double(i) / Double(steps)
            path.addLine(to: place((1 - 2 * k) * cos(a), sin(a)))
        }
        path.closeSubpath()
        return path
    }

    static func draw(in context: GraphicsContext, center: CGPoint, radius: CGFloat, illuminated: Double, brightSide: Double) {
        let disc = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius))
        context.fill(disc, with: .color(Ink.moonShade))
        context.fill(litPath(center: center, radius: radius, illuminated: illuminated, brightSide: brightSide), with: .color(Ink.moonLight))
        context.stroke(disc, with: .color(Ink.moonEdge), lineWidth: 1)
    }
}
