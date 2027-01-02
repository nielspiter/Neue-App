import SwiftUI
import SwiftData

/// Bauart eines gezeichneten Pakets: drei Maße, jedes auch gespiegelt. Sagt nichts über Größe oder Inhalt und wird nie vorgelesen.
struct PaketForm: Equatable {
    /// `mittel` und `klein` kommen nur im Stapel vor.
    enum Mass: Int { case breit, gleich, hoch, mittel, klein }
    let mass: Mass
    var gespiegelt = false

    init(_ mass: Mass, gespiegelt: Bool = false) {
        self.mass = mass
        self.gespiegelt = gespiegelt
    }

    /// Dieselbe Sendung hat überall und nach jedem Start dasselbe Bild (`hashValue` wechselt je Start).
    init(_ id: UUID) {
        let nummer = withUnsafeBytes(of: id.uuid) { $0.reduce(0) { $0 + Int($1) } } % 6
        self.init(Mass(rawValue: nummer % 3) ?? .breit, gespiegelt: nummer > 2)
    }

    /// Breite, Tiefe, Höhe. Fast gleicher Rauminhalt, damit keine Form „klein“ oder „groß“ wirkt.
    var kanten: (w: CGFloat, d: CGFloat, h: CGFloat) {
        switch mass {
        case .breit: return (1.48, 1.00, 0.66)
        case .gleich: return (1.14, 0.96, 0.86)
        case .hoch: return (0.96, 0.88, 1.10)
        case .mittel: return (1.12, 0.84, 0.52)
        case .klein: return (0.84, 0.70, 0.44)
        }
    }
}

/// Paketzeichnung, eine Stelle für die ganze App. Bedeutung überall gleich:
/// ohne Band = nur eingetragen · Band = unterwegs · Band und Etikett = abholbereit · offen = Retoure noch bei dir · gestrichelt = nichts da.
struct PaketBild: View, Animatable {
    /// `leer`: nur gestrichelt.
    enum Art { case zu, offen, leer }

    let form: PaketForm
    var art = Art.zu
    var etikett = false
    let breite: CGFloat
    var hoehe: CGFloat? = nil
    /// 0 = kein Klebeband (die Naht ist zu sehen), 1 = zugeklebt. Dazwischen zieht es sich von hinten nach vorn.
    var band: Double = 1
    /// Fester Strich, damit alle Pakete eines Stapels gleich gezeichnet sind.
    var strich: CGFloat? = nil
    /// Nur bei `zu`: So weit sind die Klappen schon offen. Der Karton steht dabei auf derselben Ecke und behält seinen Platz auf der Seite.
    var auf: Double = 0

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(band, auf) }
        set { (band, auf) = (newValue.first, newValue.second) }
    }

    var body: some View {
        let platz = self.riss
        let riss = art == .zu && auf > 0 ? platz.aufgeklappt(form, CGFloat(auf)) : platz
        Canvas { ctx, _ in
            switch art {
            case .leer: riss.zeichneLeer(ctx)
            case .offen: riss.zeichneOffen(ctx)
            case .zu where auf > 0: riss.zeichneOffen(ctx, etikett: etikett)
            case .zu: riss.zeichneZu(ctx, band: CGFloat(band), etikett: etikett)
            }
        }
        .frame(width: riss.groesse.width, height: riss.groesse.height)
        .offset(x: platz.fuss.x - riss.fuss.x, y: platz.fuss.y - riss.fuss.y)
        .frame(width: platz.groesse.width, height: platz.groesse.height, alignment: .topLeading)
        .scaleEffect(x: form.gespiegelt ? -1 : 1, y: 1)
        .accessibilityHidden(true)
    }

    var groesse: CGSize { riss.groesse }

    private var riss: PaketRiss { PaketRiss(form: form, auf: art == .offen ? 1 : 0, breite: breite, hoehe: hoehe, strich: strich) }
}

/// Rechnet die Kanten eines Pakets in Bildpunkte um und zeichnet sie.
private struct PaketRiss {
    typealias Punkt = (x: CGFloat, y: CGFloat, z: CGFloat)

    let w: CGFloat, d: CGFloat, h: CGFloat
    let linie: CGFloat, ecke: CGFloat, klein: Bool, gross: Bool
    let groesse: CGSize
    private let links: CGFloat, oben: CGFloat, mass: CGFloat, rand: CGFloat
    private let klappen: [[Punkt]]
    /// Wie weit die Klappen offen sind, null bis eins.
    private let auf: CGFloat

    /// Breite läuft nach rechts unten, Tiefe nach links unten, Höhe nach oben.
    fileprivate static func projiziere(_ p: Punkt) -> CGPoint {
        CGPoint(x: 0.93 * p.x - 0.50 * p.y, y: 0.23 * p.x + 0.40 * p.y - 0.92 * p.z)
    }

    /// `fest`: Maßstab eines anderen Risses statt der Höchstmaße.
    init(form: PaketForm, auf: CGFloat, breite: CGFloat, hoehe: CGFloat?, strich: CGFloat? = nil, fest: CGFloat? = nil) {
        let k = form.kanten
        self.w = k.w
        self.d = k.d
        self.h = k.h
        let linie: CGFloat = strich ?? (breite <= 60 ? 1.25 : breite < 100 ? 1.5 : 2)
        self.linie = linie
        ecke = max(1.2, breite * 0.018)
        klein = strich == nil && breite <= 64
        gross = breite >= 100

        let (w, d, h) = (k.w, k.d, k.h)
        // Klappen: a = Länge der vorderen und hinteren, b = der seitlichen, je fünf Prozent eingezogen.
        let a: CGFloat = 0.46 * d, b: CGFloat = 0.36 * w
        let x0: CGFloat = 0.05 * w, x1: CGFloat = 0.95 * w, y0: CGFloat = 0.05 * d, y1: CGFloat = 0.95 * d
        let hinten = Self.klappe(a, auf, y: -0.62, z: 0.62), links = Self.klappe(b, auf, y: -0.80, z: 0.34)
        let rechts = Self.klappe(b, auf, y: -0.72, z: 0.10), vorn = Self.klappe(a, auf, y: -0.70, z: -0.42)
        let hintenY: CGFloat = hinten.innen, hintenZ: CGFloat = h + hinten.hoch
        let linksX: CGFloat = links.innen, linksZ: CGFloat = h + links.hoch
        let rechtsX: CGFloat = w - rechts.innen, rechtsZ: CGFloat = h + rechts.hoch
        let vornY: CGFloat = d - vorn.innen, vornZ: CGFloat = h + vorn.hoch
        let hintere: [Punkt] = [(0, 0, h), (w, 0, h), (x1, hintenY, hintenZ), (x0, hintenY, hintenZ)]
        let linke: [Punkt] = [(0, 0, h), (0, d, h), (linksX, y1, linksZ), (linksX, y0, linksZ)]
        let rechte: [Punkt] = [(w, 0, h), (w, d, h), (rechtsX, y1, rechtsZ), (rechtsX, y0, rechtsZ)]
        let vordere: [Punkt] = [(0, d, h), (w, d, h), (x1, vornY, vornZ), (x0, vornY, vornZ)]
        let klappen: [[Punkt]] = auf > 0 ? [hintere, linke, rechte, vordere] : []
        self.klappen = klappen
        self.auf = auf

        let koerper: [Punkt] = [(0, 0, h), (w, 0, h), (w, 0, 0), (w, d, 0), (0, d, 0), (0, d, h)]
        let alle: [CGPoint] = (koerper + klappen.flatMap { $0 }).map { Self.projiziere($0) }
        let xs = alle.map(\.x), ys = alle.map(\.y)
        let minX = xs.min() ?? 0, maxX = xs.max() ?? 1, minY = ys.min() ?? 0, maxY = ys.max() ?? 1
        let m = linie / 2 + 0.3
        var s = (breite - 2 * m) / (maxX - minX)
        if let hoehe { s = min(s, (hoehe - 2 * m) / (maxY - minY)) }
        if let fest { s = fest }
        self.links = minX
        oben = minY
        mass = s
        rand = m
        groesse = CGSize(width: (maxX - minX) * s + 2 * m, height: (maxY - minY) * s + 2 * m)
    }

    /// Freie Kante einer Klappe: liegt bei null flach nach innen auf dem Karton und dreht sich bis zu ihrem Platz am offenen (`y`, `z` als Anteil der Länge).
    private static func klappe(_ laenge: CGFloat, _ auf: CGFloat, y: CGFloat, z: CGFloat) -> (innen: CGFloat, hoch: CGFloat) {
        guard auf < 1 else { return (y * laenge, z * laenge) }
        var ziel = atan2(z, y)
        if ziel < 0 { ziel += 2 * .pi }
        let winkel: CGFloat = ziel * auf
        let radius: CGFloat = laenge * (1 + (hypot(y, z) - 1) * auf)
        return (radius * cos(winkel), radius * sin(winkel))
    }

    /// Vordere untere Ecke, auf der der Karton steht.
    var fuss: CGPoint { q(w, d, 0) }

    /// Derselbe Karton mit offenen Klappen, bis 15 Prozent kleiner, damit sie neben dem Titel und unter der Statusleiste Platz haben.
    func aufgeklappt(_ form: PaketForm, _ auf: CGFloat) -> PaketRiss {
        PaketRiss(form: form, auf: auf, breite: gross ? 100 : 80, hoehe: nil, strich: linie, fest: mass * (1 - 0.15 * auf))
    }

    private func q(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGPoint {
        let p = Self.projiziere((x, y, z))
        return CGPoint(x: (p.x - links) * mass + rand, y: (p.y - oben) * mass + rand)
    }

    private func mitte(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    private func flaeche(_ punkte: [CGPoint]) -> Path {
        var p = Path()
        p.addLines(punkte)
        p.closeSubpath()
        return p
    }

    private func strich(_ punkte: [CGPoint]) -> Path {
        var p = Path()
        p.addLines(punkte)
        return p
    }

    private func gerundet(_ punkte: [CGPoint]) -> Path {
        var p = Path()
        let n = punkte.count
        for i in 0..<n {
            let a = punkte[(i + n - 1) % n], b = punkte[i], c = punkte[(i + 1) % n]
            let ein = mitte(b, a, min(0.45, ecke / hypot(a.x - b.x, a.y - b.y)))
            let aus = mitte(b, c, min(0.45, ecke / hypot(c.x - b.x, c.y - b.y)))
            if i == 0 { p.move(to: ein) } else { p.addLine(to: ein) }
            p.addQuadCurve(to: aus, control: b)
        }
        p.closeSubpath()
        return p
    }

    private var umriss: Path { gerundet([q(0, 0, h), q(w, 0, h), q(w, 0, 0), q(w, d, 0), q(0, d, 0), q(0, d, h)]) }
    private var deckel: [CGPoint] { [q(0, 0, h), q(w, 0, h), q(w, d, h), q(0, d, h)] }
    private var kante: StrokeStyle { StrokeStyle(lineWidth: linie, lineCap: .round, lineJoin: .round) }

    private func waende(_ ctx: GraphicsContext) {
        ctx.fill(flaeche([q(-0.1, d, h), q(w, d, h), q(w, d, -0.2), q(-0.1, d, -0.2)]), with: .color(Palette.vorn))
        ctx.fill(flaeche([q(w, -0.1, h), q(w, d, h), q(w, d, -0.2), q(w, -0.1, -0.2)]), with: .color(Palette.seite))
    }

    /// Innenkanten enden kurz vor dem Umriss, wie mit der Feder gezogen.
    private func innenkanten(_ ctx: GraphicsContext, bis anteile: (CGFloat, CGFloat, CGFloat), farbe: Color, stil: StrokeStyle) {
        let j = q(w, d, h)
        for (ende, t) in [(q(0, d, h), anteile.0), (q(w, 0, h), anteile.1), (q(w, d, 0), anteile.2)] {
            ctx.stroke(strich([j, mitte(j, ende, t)]), with: .color(farbe), style: stil)
        }
    }

    private var gestrichelt: StrokeStyle { StrokeStyle(lineWidth: linie, lineCap: .round, dash: [linie * 3, linie * 3.2]) }

    func zeichneLeer(_ ctx: GraphicsContext) {
        ctx.stroke(umriss, with: .color(Palette.leer), style: gestrichelt)
        innenkanten(ctx, bis: (0.94, 0.94, 0.94), farbe: Palette.leer, stil: gestrichelt)
    }

    func zeichneZu(_ ctx: GraphicsContext, band: CGFloat, etikett: Bool) {
        var innen = ctx
        innen.clip(to: umriss)
        waende(innen)
        innen.fill(flaeche(deckel), with: .color(Palette.deckel))
        if band < 1 {
            innen.stroke(strich([q(w / 2, d * 0.03, h), q(w / 2, d, h)]), with: .color(Palette.kante),
                         style: StrokeStyle(lineWidth: linie * 0.8, lineCap: .round))
        }
        if band > 0 { klebeband(innen, band) }
        if etikett { aufkleber(innen) }
        innenkanten(ctx, bis: (0.95, 0.93, 0.90), farbe: Palette.kante, stil: kante)
        ctx.stroke(umriss, with: .color(Palette.kante), style: kante)
    }

    private func klebeband(_ ctx: GraphicsContext, _ anteil: CGFloat) {
        let halb: CGFloat = (klein ? 0.273 : 0.21) / 2
        let t0 = w / 2 - halb, t1 = w / 2 + halb
        // Erst läuft das Band über den Deckel, dann ein Stück vorn herunter.
        let vorne = d * min(1, anteil / 0.6)
        ctx.fill(flaeche([q(t0, 0, h), q(t1, 0, h), q(t1, vorne, h), q(t0, vorne, h)]), with: .color(Palette.band))
        guard anteil > 0.6 else { return }
        let unten = h - min(0.30, h * 0.46) * (anteil - 0.6) / 0.4
        let halbeZaehne = (klein ? 2 : 4) * 2
        var punkte = [q(t0, d, h), q(t1, d, h)]
        for i in 0...halbeZaehne {
            let x = t1 + (t0 - t1) * CGFloat(i) / CGFloat(halbeZaehne)
            punkte.append(q(x, d, min(h, unten + (i.isMultiple(of: 2) ? 0.045 : 0))))
        }
        ctx.fill(flaeche(punkte), with: .color(Palette.bandVorn))
    }

    private var etikettMass: (a0: CGFloat, a1: CGFloat, v0: CGFloat, v1: CGFloat) {
        let a0 = w * (klein ? 0.62 : w > 1.4 ? 0.07 : 0.08), a1 = w * (klein ? 0.92 : 0.36)
        let v0 = h * (klein ? 0.16 : 0.18), v1 = h * (klein ? 0.60 : 0.66)
        return (a0, a1, v0, v1)
    }

    private var etikettFlaeche: Path {
        let (a0, a1, v0, v1) = etikettMass
        return flaeche([q(a0, d, v1), q(a1, d, v1), q(a1, d, v0), q(a0, d, v0)])
    }

    private func aufkleber(_ ctx: GraphicsContext) {
        let (a0, a1, v0, v1) = etikettMass
        let form = etikettFlaeche
        ctx.fill(form, with: .color(Palette.etikett))
        if klein {
            ctx.stroke(form, with: .color(Palette.etikettStrich), lineWidth: 0.9)
            return
        }
        let striche: [(hoehe: CGFloat, laenge: CGFloat)] = [(0.64, 0.60), (0.34, 0.40)]
        for s in striche {
            let z = v0 + (v1 - v0) * s.hoehe
            let anfang = q(a0 + (a1 - a0) * 0.16, d, z), ende = q(a0 + (a1 - a0) * (0.16 + s.laenge), d, z)
            ctx.stroke(strich([anfang, ende]), with: .color(Palette.etikettStrich), style: StrokeStyle(lineWidth: gross ? 2 : 1.5, lineCap: .round))
        }
    }

    func zeichneOffen(_ ctx: GraphicsContext, etikett: Bool = false) {
        guard klappen.count == 4 else { return }
        func klappe(_ i: Int) {
            let p = gerundet(klappen[i].map { q($0.x, $0.y, $0.z) })
            ctx.fill(p, with: .color(Palette.deckel))
            ctx.stroke(p, with: .color(Palette.kante), style: kante)
        }
        // Halb offen liegen auch die hinteren Klappen noch über der Öffnung.
        if auf >= 1 { klappe(0); klappe(1) }
        var innen = ctx
        innen.clip(to: umriss)
        let tiefe = min(h * 0.7, 0.55)
        innen.fill(flaeche(deckel), with: .color(Palette.boden))
        innen.fill(flaeche([q(0, 0, h), q(0, d, h), q(0, d, h - tiefe), q(0, 0, h - tiefe)]), with: .color(Palette.wand))
        innen.stroke(strich([q(0, 0, h), q(0, 0, h - tiefe)]), with: .color(Palette.kante), style: kante)
        waende(innen)
        if etikett { aufkleber(innen) }
        innenkanten(ctx, bis: (1, 1, 1), farbe: Palette.kante, stil: kante)
        ctx.stroke(strich([q(w, 0, h), q(0, 0, h), q(0, d, h)]), with: .color(Palette.kante), style: kante)
        ctx.stroke(strich([q(0, d, h), q(0, d, 0), q(w, d, 0), q(w, 0, 0), q(w, 0, h)]), with: .color(Palette.kante), style: kante)
        if auf < 1 { klappe(0); klappe(1) }
        klappe(2)
        klappe(3)
    }
}

/// Zwei oder drei verschiedene Pakete aufeinander, alle in derselben Projektion und im selben Maßstab.
struct StapelRiss {
    struct Stueck {
        let form: PaketForm
        let ecke: CGPoint
        let breite: CGFloat
    }

    /// Von unten nach oben.
    let stuecke: [Stueck]
    let groesse: CGSize

    /// So viele werden gezeichnet: zwei sind zwei, alles darüber drei.
    static func gezeichnet(_ anzahl: Int) -> Int { min(3, max(2, anzahl)) }

    init(anzahl: Int, breite: CGFloat, hoehe: CGFloat) {
        typealias Teil = (form: PaketForm, x: CGFloat, y: CGFloat, z: CGFloat)
        let alle: [Teil] = [(PaketForm(.breit), 0, 0, 0), (PaketForm(.mittel), 0.10, 0.10, 0.66), (PaketForm(.klein), 0.30, 0.12, 1.18)]
        let teile = Array(alle.prefix(Self.gezeichnet(anzahl)))
        func ecken(_ t: Teil) -> [CGPoint] {
            let k = t.form.kanten
            var punkte: [CGPoint] = []
            for a: CGFloat in [0, 1] {
                for b: CGFloat in [0, 1] {
                    for c: CGFloat in [0, 1] { punkte.append(PaketRiss.projiziere((t.x + a * k.w, t.y + b * k.d, t.z + c * k.h))) }
                }
            }
            return punkte
        }
        func rahmen(_ punkte: [CGPoint]) -> CGRect {
            let xs = punkte.map(\.x), ys = punkte.map(\.y)
            let x0 = xs.min() ?? 0, y0 = ys.min() ?? 0
            return CGRect(x: x0, y: y0, width: (xs.max() ?? 1) - x0, height: (ys.max() ?? 1) - y0)
        }
        // Rundum Platz für den Strich, damit er nirgends angeschnitten ist.
        let luft: CGFloat = 2 * (StapelBild.strich / 2 + 0.3)
        let ganz = rahmen(teile.flatMap(ecken))
        let mass = min((breite - luft) / ganz.width, (hoehe - luft) / ganz.height)
        stuecke = teile.map { t in
            let r = rahmen(ecken(t))
            return Stueck(form: t.form, ecke: CGPoint(x: (r.minX - ganz.minX) * mass, y: (r.minY - ganz.minY) * mass), breite: r.width * mass + luft)
        }
        groesse = CGSize(width: ganz.width * mass + luft, height: ganz.height * mass + luft)
    }
}

struct StapelBild: View {
    nonisolated static let strich: CGFloat = 2
    let anzahl: Int
    let breite: CGFloat
    let hoehe: CGFloat
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        let riss = StapelRiss(anzahl: anzahl, breite: breite, hoehe: hoehe)
        ZStack(alignment: .topLeading) {
            ForEach(riss.stuecke.indices, id: \.self) { i in
                let s = riss.stuecke[i]
                PaketBild(form: s.form, breite: s.breite, strich: Self.strich).offset(x: s.ecke.x, y: s.ecke.y)
                    // Kommt eins an, geht das oberste nach oben weg.
                    .transition(ruhig ? AnyTransition.opacity : AnyTransition.offset(y: -12).combined(with: AnyTransition.opacity))
            }
        }
        .frame(width: riss.groesse.width, height: riss.groesse.height, alignment: .topLeading)
        .accessibilityHidden(true)
    }
}

/// Stück eines Klebebands: Felder `von` bis `bis`. Links auf Wunsch gezackt abgerissen, rechts am Ende kaum gerundet.
struct BandStueck: Shape {
    let felder: Int
    let von: Int
    let bis: Int
    var gezackt = false
    var ende = false
    /// Um so viele Felder nach rechts gerückt. Was dabei über die Zeile hinausginge, fällt weg.
    var versatz: CGFloat = 0
    /// Von links so weit abgerissen: null = ganz, eins = nichts mehr da. Die gezackte Kante läuft mit.
    var riss: CGFloat = 0

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(versatz, riss) }
        set { (versatz, riss) = (newValue.first, newValue.second) }
    }

    func path(in r: CGRect) -> Path {
        let feld = r.width / CGFloat(max(1, felder))
        let x1 = min(r.maxX, r.minX + feld * (CGFloat(bis) + versatz))
        let anfang = min(r.maxX, r.minX + feld * (CGFloat(von) + versatz)), x0 = anfang + (x1 - anfang) * riss
        var p = Path()
        // Schmaler als die Zacken tief sind: noch nichts zu sehen.
        let tiefe: CGFloat = 5, zacken = 6
        guard x1 - x0 > tiefe else { return p }
        let ecke: CGFloat = ende ? 2 : 0
        p.move(to: CGPoint(x: x0, y: r.minY))
        p.addLine(to: CGPoint(x: x1 - ecke, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: x1, y: r.minY + ecke), control: CGPoint(x: x1, y: r.minY))
        p.addLine(to: CGPoint(x: x1, y: r.maxY - ecke))
        p.addQuadCurve(to: CGPoint(x: x1 - ecke, y: r.maxY), control: CGPoint(x: x1, y: r.maxY))
        p.addLine(to: CGPoint(x: x0, y: r.maxY))
        if gezackt {
            for i in 1..<zacken {
                p.addLine(to: CGPoint(x: x0 + (i.isMultiple(of: 2) ? 0 : tiefe), y: r.maxY - r.height * CGFloat(i) / CGFloat(zacken)))
            }
        }
        p.closeSubpath()
        return p
    }
}

/// Abgerissenes Stück Klebeband, an beiden Enden gezackt: Rest in der Zeile „Rückgängig“ und Klebestreifen am Etikettfeld.
struct BandRest: Shape {
    func path(in r: CGRect) -> Path {
        let zacken = 6, tiefe = min(4, r.width / 3)
        func y(_ i: Int) -> CGFloat { r.minY + r.height * CGFloat(i) / CGFloat(zacken) }
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.minY))
        for i in 0...zacken { p.addLine(to: CGPoint(x: r.maxX - (i.isMultiple(of: 2) ? 0 : tiefe), y: y(i))) }
        for i in (0...zacken).reversed() { p.addLine(to: CGPoint(x: r.minX + (i.isMultiple(of: 2) ? 0 : tiefe), y: y(i))) }
        p.closeSubpath()
        return p
    }
}

struct BandTrennung: Shape {
    let felder: Int
    let bis: Int
    var versatz: CGFloat = 0

    var animatableData: CGFloat {
        get { versatz }
        set { versatz = newValue }
    }

    func path(in r: CGRect) -> Path {
        var p = Path()
        let feld = r.width / CGFloat(max(1, felder))
        for i in 1..<max(2, bis) where i < bis {
            let x = r.minX + feld * (CGFloat(i) + versatz)
            if x < r.maxX - 0.5 { p.addRect(CGRect(x: x - 0.5, y: r.minY, width: 1, height: r.height)) }
        }
        return p
    }
}

/// Klebeband aus gleich breiten Feldern. Es heißt überall dasselbe: So viele Tage bleiben. VoiceOver übergeht es.
struct Klebeband: View {
    let felder: Int
    /// Belegte Felder von links. Danach ist das Band zu Ende, der Rest der Zeile bleibt leer.
    let belegt: Int
    /// So weit von links nach rechts abgerissen.
    var riss: CGFloat = 0
    /// Feld von gestern: `true` = hängt noch links am Band, `false` = reißt ab, das Band rückt nach. `nil` = keins.
    var gestern: Bool? = nil
    var hoehe: CGFloat = 16
    /// Farbe zwischen den Feldern: der Grund, auf dem das Band klebt.
    var fuge: Color = Palette.grund
    var farbe: Color = Palette.band

    var body: some View {
        let voll = min(felder, belegt)
        let versatz: CGFloat = gestern == true ? 1 : 0
        ZStack {
            BandStueck(felder: felder, von: 0, bis: voll, gezackt: true, ende: true, versatz: versatz, riss: riss).fill(farbe)
            BandTrennung(felder: felder, bis: voll, versatz: versatz).fill(fuge)
            if let gestern {
                BandStueck(felder: felder, von: 0, bis: 1, gezackt: true).fill(farbe)
                    .modifier(Abriss(ab: !gestern))
            }
        }
        .frame(height: hoehe)
        .accessibilityHidden(true)
    }

    /// Das Feld von gestern kippt, fällt und verschwindet.
    private struct Abriss: ViewModifier {
        let ab: Bool

        func body(content: Content) -> some View {
            content.rotationEffect(.degrees(ab ? 6 : 0), anchor: .topLeading).offset(y: ab ? 48 : 0).opacity(ab ? 0 : 1)
        }
    }
}

/// Großes Band der Frist, die im Kopf steht: überall gleich, für Abholungen und für die nächste Retoure. Der Satz dazu ist die Lagezeile.
/// Nichts bei mehr als vierzehn Tagen, nach Ablauf und ohne Tag; bei sehr großer Schrift ohne Beschriftung. VoiceOver übergeht es.
struct FristGross: View {
    let bis: Date?
    /// Gesetzt bei Abholungen: Beim ersten Blick an einem neuen Tag reißt das Feld von gestern ab.
    var abholung: UUID? = nil
    /// So weit abgerissen. Bei „Bewegung reduzieren“ bleibt es ganz.
    var riss: CGFloat = 0
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Query private var shipments: [Shipment]
    @AppStorage(LookVariant.storageKey) private var gestaltung = LookVariant.classic.rawValue

    var body: some View {
        if let ganz = FristBand.make(bis: bis, now: nav.heute) {
            // Neue Gestaltung: dieselbe Zählweise und Farbe wie auf dem Start.
            let neu: Bool = LookVariant.shown(gestaltung) == .bold
            let band: FristBand = neu ? ganz.verbleibend : ganz
            let farbe: Color = neu && !Frist(bis, now: nav.heute).knapp ? Palette.bandRuhig : Palette.band
            if stufe.isAccessibilitySize {
                Klebeband(felder: band.plaetze, belegt: band.tage.count, riss: ruhig ? 0 : riss, hoehe: 20, farbe: farbe).frame(maxWidth: band.breiteste)
            } else {
                FristBandAnsicht(band: band, riss: ruhig ? 0 : riss, neuerTag: neuerTag, farbe: farbe)
                    .onAppear(perform: merke)
                    .id(band.tage.first)
            }
        }
    }

    private var neuerTag: Bool { abholung.map { !ruhig && BandMerker.istNeuerTag($0, now: nav.heute) } ?? false }

    private func merke() {
        guard let abholung else { return }
        BandMerker.merke(abholung, offen: shipments.filter(\.needsPickup).map(\.uuid), now: nav.heute)
    }

    /// Höhe mit Beschriftung, null ohne Band.
    static func hoehe(_ bis: Date?, now: Date, stufe: DynamicTypeSize) -> CGFloat {
        guard FristBand.make(bis: bis, now: now) != nil else { return 0 }
        if stufe.isAccessibilitySize { return 20 }
        let s = min(stufe, .xLarge)
        return 16 + Mass.eng + Stil.klein.satz(s).zeile + Stil.text.satz(s).zeile
    }
}

/// Klebeband der Abholfrist mit Wochentag und Zahl unter den Feldern. Es wird von Tag zu Tag um ein Feld kürzer.
struct FristBandAnsicht: View {
    let band: FristBand
    let riss: CGFloat
    let farbe: Color
    @State private var gestern: Bool?

    /// `neuerTag`: seit gestern zum ersten Mal zu sehen, das Feld von gestern reißt jetzt ab.
    init(band: FristBand, riss: CGFloat = 0, neuerTag: Bool = false, farbe: Color = Palette.band) {
        self.band = band
        self.farbe = farbe
        self.riss = riss
        _gestern = State(initialValue: neuerTag ? true : nil)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Mass.eng) {
            Klebeband(felder: band.plaetze, belegt: band.tage.count, riss: riss, gestern: gestern, farbe: farbe)
            HStack(spacing: 0) {
                if band.jederTagBeschriftet {
                    ForEach(Array(band.tage.enumerated()), id: \.offset) { i, tag in
                        beschriftung(tag, letzter: i == band.tage.count - 1).frame(maxWidth: .infinity)
                    }
                    ForEach(band.tage.count..<band.plaetze, id: \.self) { _ in Color.clear.frame(maxWidth: .infinity, maxHeight: 1) }
                } else if let erster = band.tage.first, let letzter = band.tage.last {
                    let feld = band.feldBreite(in: Mass.textBreite)
                    beschriftung(erster, letzter: false).frame(minWidth: feld)
                    Spacer(minLength: 0)
                    beschriftung(letzter, letzter: true).frame(minWidth: feld)
                }
            }
            // Acht Spalten: Mehr passt nicht nebeneinander. Bei sehr großer Schrift entfällt das Band ganz.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .frame(maxWidth: band.breiteste)
        .accessibilityHidden(true)
        .onAppear {
            guard gestern == true else { return }
            withAnimation(.easeIn(duration: 0.35).delay(0.4)) { gestern = false }
        }
    }

    private func beschriftung(_ tag: Date, letzter: Bool) -> some View {
        VStack(spacing: 0) {
            Text(FristBand.tagName(tag, locale: AppLang.locale))
                .schrift(.klein).foregroundStyle(Palette.neben)
            Text(tag.formatted(.appDatum.day().locale(AppLang.locale)).filter(\.isNumber))
                .schrift(letzter ? .stark : .text).foregroundStyle(Palette.text)
        }
        .lineLimit(1)
        .fixedSize()
    }
}
