import SwiftUI

/// Bildzeichen von Apple, die in den gezeichneten Schildern vorkommen. Ein Test prüft, dass es jedes wirklich gibt
/// (ein falscher Name bliebe sonst einfach leer).
enum SignSymbol: String, CaseIterable {
    case walk = "figure.walk", run = "figure.run", bike = "bicycle", car = "car.fill", skid = "car.rear.and.tire.marks"
    case truck = "truck.box.fill", bus = "bus.fill", tram = "tram.fill", house = "house.fill"
    case right = "arrow.right"
    case downRight = "arrow.down.right", turnRight = "arrow.turn.up.right", uturn = "arrow.uturn.left", ring = "arrow.turn.right.up"
}

/// Verkehrszeichen, selbst und vereinfacht gezeichnet nach den Formen der StVO (keine fremden Bilder).
/// Die Farben sind die der echten Schilder und bleiben auch im Dunkeln gleich.
struct SignView: View {
    let number: String
    var size: CGFloat = 120

    /// Zeichen, die hier gezeichnet werden (andere zeigt die Kamera als Foto).
    static let drawn: Set<String> = [
        "101", "102", "103", "114", "124", "125", "131", "133", "136", "138", "151",
        "201", "205", "206", "208", "301", "306", "307", "308", "720",
        "209", "215", "220", "222", "224", "237", "239", "240", "242.1", "244.1", "245", "250", "251", "253", "254", "259",
        "262", "264", "265", "267", "270.1", "272", "274", "274.1", "274.2", "276", "277", "278", "282", "283", "286",
        "310", "314", "325.1", "330.1", "331.1", "350", "357"
    ]
    /// Zeichen mit Namen in allen acht Sprachen („sign.<Nummer>“).
    static let named: Set<String> = ["101", "201", "205", "206", "215", "220", "250", "267", "274", "283", "286", "301", "306", "720"]

    private var base: String { SignCatalog.base(number) }
    private var value: String { number.split(separator: "-").dropFirst().first.map(String.init) ?? "30" }

    var body: some View {
        ZStack { drawing }
            .frame(width: size, height: size)
            .accessibilityElement()
            .accessibilityLabel(Self.named.contains(base) ? T("sign.\(base)") : T("signs.number", base))
    }

    @ViewBuilder private var drawing: some View {
        if base.hasPrefix("1") { danger }
        else if PrioritySigns.numbers.contains(base) { priority }
        else if base.hasPrefix("3") { guide }
        else if ["209", "215", "220", "222", "224", "237", "239", "240", "242.1", "244.1", "245"].contains(base) { mandatory }
        else { forbidden }
    }

    // MARK: Gruppen

    @ViewBuilder private var danger: some View {
        let s = size
        switch base {
        case "101": warning { text("!", 0.5).offset(y: size * 0.07) }
        case "102": warning {
            ZStack { bar(0.09, 0.36, 45); bar(0.09, 0.36, -45) }
        }
        case "103": warning {
            Path { p in
                p.move(to: CGPoint(x: s * 0.12, y: s * 0.36)); p.addLine(to: CGPoint(x: s * 0.12, y: s * 0.24))
                p.addQuadCurve(to: CGPoint(x: s * 0.26, y: s * 0.05), control: CGPoint(x: s * 0.12, y: s * 0.12))
            }
            .stroke(Color.black, style: StrokeStyle(lineWidth: s * 0.08, lineJoin: .round))
            .frame(width: s * 0.36, height: s * 0.36)
        }
        case "114": warning { symbol(.skid, 0.32, 0.285) }
        case "124": warning {
            VStack(spacing: s * 0.01) { ForEach(0..<3, id: \.self) { i in symbol(.car, 0.13 + CGFloat(i) * 0.04, 0.1 + CGFloat(i) * 0.02) } }
        }
        case "125": warning { HStack(spacing: s * 0.03) { arrow(0.13, 0.33, up: false); arrow(0.13, 0.33) } }
        case "131": warning {
            VStack(spacing: s * 0.018) {
                dot(Palette.signRed); dot(Palette.signYellow); dot(Color(hex: 0x1B8A4B))
            }
            .padding(s * 0.025).background(Color.black, in: RoundedRectangle(cornerRadius: s * 0.04))
        }
        case "133": warning { symbol(.walk, 0.3, 0.37) }
        case "136": warning { HStack(spacing: 0) { symbol(.run, 0.2, 0.25); symbol(.run, 0.17, 0.21) } }
        case "138": warning { symbol(.bike, 0.36, 0.23) }
        case "151": warning { symbol(.tram, 0.28, 0.32) }
        default: unknown
        }
    }

    /// Vorfahrt und Bahnübergang: auf einem Raster von 100 × 100 gezeichnet (`PrioritySigns`).
    @ViewBuilder private var priority: some View {
        let number = base
        Canvas { base, size in
            var ctx = base
            let k = size.width / 106
            ctx.scaleBy(x: k, y: k)
            ctx.translateBy(x: 3, y: 3)
            PrioritySigns.draw(number, ctx)
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder private var mandatory: some View {
        let s = size
        switch base {
        case "209": blueCircle { symbol(.turnRight, 0.58, 0.58, .white) }
        case "215":
            blueCircle { EmptyView() }
            ForEach(0..<3, id: \.self) { i in
                symbol(.ring, 0.26, 0.26, .white).offset(y: -s * 0.24).rotationEffect(.degrees(Double(i) * 120))
            }
        case "220":
            Rectangle().fill(Palette.signBlue).frame(width: s, height: s * 0.36)
            arrow(0.26, 0.9, .white, shaft: 0.72).rotationEffect(.degrees(90))
            text("Einbahnstraße", 0.092).offset(x: -s * 0.085)
        case "222": blueCircle { symbol(.downRight, 0.56, 0.56, .white) }
        case "224":
            Circle().fill(Palette.signYellow)
            Circle().stroke(Color(hex: 0x1B7A43), lineWidth: s * 0.08).padding(s * 0.04)
            Text(verbatim: "H").font(.system(size: s * 0.5, weight: .bold)).foregroundStyle(Color(hex: 0x1B7A43))
        case "237": blueCircle { symbol(.bike, 0.68, 0.5, .white) }
        case "239": blueCircle { symbol(.walk, 0.5, 0.62, .white) }
        case "240": blueCircle {
            VStack(spacing: s * 0.03) {
                symbol(.walk, 0.3, 0.33, .white)
                Rectangle().fill(.white).frame(width: s * 0.7, height: s * 0.03)
                symbol(.bike, 0.42, 0.26, .white)
            }
        }
        case "242.1": zone(label: "ZONE") { blueDisc(.walk, 0.3, 0.42) }
        case "244.1": zone(label: "Fahrradstraße") { blueDisc(.bike, 0.42, 0.28) }
        case "245": blueCircle { symbol(.bus, 0.5, 0.5, .white) }
        default: unknown
        }
    }

    @ViewBuilder private var forbidden: some View {
        let s = size
        switch base {
        case "250": prohibition { EmptyView() }
        case "251": prohibition { symbol(.car, 0.54, 0.44) }
        case "253": prohibition { symbol(.truck, 0.56, 0.4) }
        case "254": prohibition { symbol(.bike, 0.58, 0.38) }
        case "259": prohibition { symbol(.walk, 0.4, 0.56) }
        case "262": prohibition { text("5,5t", 0.31) }
        case "264": prohibition { HStack(spacing: s * 0.03) { wedge(90); text("2m", 0.25); wedge(-90) } }
        case "265": prohibition { VStack(spacing: 0) { wedge(180); text("3,8m", 0.23); wedge(0) } }
        case "267":
            Circle().fill(Palette.signRed)
            Rectangle().fill(.white).frame(width: s * 0.72, height: s * 0.18)
        case "270.1": zone(label: "ZONE") {
            disc(Palette.signRed, 0.56) { Circle().fill(.white).padding(s * 0.05).overlay { text("Umwelt", 0.12) } }
        }
        case "272": prohibition { ZStack { symbol(.uturn, 0.46, 0.46); slash } }
        case "274": prohibition { text(value, value.count > 2 ? 0.36 : 0.48) }
        case "274.1": zone(label: "ZONE") {
            disc(Palette.signRed, 0.56) { Circle().fill(.white).padding(s * 0.05).overlay { text("30", 0.27) } }
        }
        case "274.2": zone(label: "ZONE", grey: true) {
            disc(Color(hex: 0x8A8F95), 0.56) { Circle().fill(.white).padding(s * 0.04).overlay { text("30", 0.27, Color(hex: 0x8A8F95)) } }
        }
        case "276": prohibition { HStack(spacing: s * 0.02) { symbol(.car, 0.32, 0.3, Palette.signRed); symbol(.car, 0.32, 0.3) } }
        case "277": prohibition { HStack(spacing: s * 0.02) { symbol(.truck, 0.35, 0.3, Palette.signRed); symbol(.car, 0.29, 0.27) } }
        case "278": ended { text(number == "278" ? "60" : value, 0.48, Color(hex: 0x8A8F95)) }
        case "282": ended { EmptyView() }
        case "283", "286":
            Circle().fill(Palette.signBlue)
            Circle().stroke(Palette.signRed, lineWidth: s * 0.1).padding(s * 0.05)
            slash
            if base == "283" { slash.scaleEffect(x: -1) }
        default: unknown
        }
    }

    @ViewBuilder private var guide: some View {
        let s = size
        switch base {
        case "310":
            RoundedRectangle(cornerRadius: s * 0.05).fill(Palette.signYellow).frame(width: s, height: s * 0.62)
            RoundedRectangle(cornerRadius: s * 0.04).stroke(Color.black, lineWidth: s * 0.02).frame(width: s * 0.94, height: s * 0.56)
            text("Ortsname", 0.165)
        case "314": blueSquare { Text(verbatim: "P").font(.system(size: s * 0.66, weight: .bold)).foregroundStyle(.white) }
        case "325.1":
            RoundedRectangle(cornerRadius: s * 0.05).fill(Palette.signBlue).frame(width: s, height: s * 0.68)
            HStack(alignment: .bottom, spacing: s * 0.03) {
                symbol(.walk, 0.26, 0.44, .white); symbol(.run, 0.2, 0.26, .white)
                VStack(spacing: s * 0.04) { symbol(.house, 0.26, 0.22, .white); symbol(.car, 0.24, 0.17, .white) }
            }
        case "330.1": blueSquare {
            ZStack {
                road.fill(.white)
                Rectangle().fill(Palette.signBlue).frame(width: s * 0.06, height: s * 0.74)
                Rectangle().fill(.white).frame(width: s * 0.66, height: s * 0.09).offset(y: -s * 0.1)
                    .overlay(Rectangle().stroke(Palette.signBlue, lineWidth: s * 0.02).frame(width: s * 0.68, height: s * 0.11).offset(y: -s * 0.1))
            }
            .frame(width: s * 0.7, height: s * 0.74)
        }
        case "331.1": blueSquare { symbol(.car, 0.66, 0.54, .white) }
        case "350": blueSquare {
            ZStack {
                TriangleShape().fill(.white).frame(width: s * 0.8, height: s * 0.74)
                symbol(.walk, 0.3, 0.36).offset(y: s * 0.1)
            }
        }
        case "357": blueSquare {
            ZStack(alignment: .top) {
                Rectangle().fill(.white).frame(width: s * 0.16, height: s * 0.6).offset(y: s * 0.1)
                Rectangle().fill(Palette.signRed).frame(width: s * 0.52, height: s * 0.16)
            }
            .frame(height: s * 0.7)
        }
        default: unknown
        }
    }

    // MARK: Bausteine

    private var unknown: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Radius.small).stroke(Palette.outline, lineWidth: 1.5)
            Text(verbatim: number).font(.system(size: size * 0.2, weight: .semibold)).foregroundStyle(Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.5).padding(4)
        }
    }

    private var road: Path {
        let w = size * 0.7, h = size * 0.74
        return Path { p in
            p.move(to: CGPoint(x: w * 0.36, y: 0)); p.addLine(to: CGPoint(x: w * 0.64, y: 0))
            p.addLine(to: CGPoint(x: w * 0.86, y: h)); p.addLine(to: CGPoint(x: w * 0.14, y: h)); p.closeSubpath()
        }
    }

    private var slash: some View {
        Rectangle().fill(Palette.signRed).frame(width: size * 0.88, height: size * 0.09).rotationEffect(.degrees(45))
    }

    /// Bildzeichen in einem festen Kasten (Anteile der Schildgröße): So bleibt zum Rand immer derselbe Abstand.
    private func symbol(_ n: SignSymbol, _ w: CGFloat, _ h: CGFloat, _ color: Color = .black) -> some View {
        Image(systemName: n.rawValue).resizable().scaledToFit().fontWeight(.bold)
            .frame(width: size * w, height: size * h).foregroundStyle(color)
    }

    private func arrow(_ w: CGFloat, _ h: CGFloat, _ color: Color = .black, shaft: CGFloat = 0.4, up: Bool = true) -> some View {
        LongArrow(shaft: shaft).fill(color).frame(width: size * w, height: size * h).rotationEffect(.degrees(up ? 0 : 180))
    }

    private func text(_ t: String, _ part: CGFloat, _ color: Color = .black) -> some View {
        Text(verbatim: t).font(.system(size: size * part, weight: .bold)).foregroundStyle(color).lineLimit(1).fixedSize()
    }

    private func bar(_ w: CGFloat, _ h: CGFloat, _ angle: Double) -> some View {
        Rectangle().fill(.black).frame(width: size * w, height: size * h).rotationEffect(.degrees(angle))
    }

    private func dot(_ c: Color) -> some View { Circle().fill(c).frame(width: size * 0.085, height: size * 0.085) }

    private func wedge(_ angle: Double) -> some View {
        TriangleShape().fill(.black).frame(width: size * 0.12, height: size * 0.12).rotationEffect(.degrees(angle))
    }

    private func warning<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        ZStack {
            Canvas { base, size in
                var ctx = base
                let k = size.width / 106
                ctx.scaleBy(x: k, y: k)
                ctx.translateBy(x: 3, y: 3)
                PrioritySigns.warningFrame(ctx)
            }
            .frame(width: size, height: size)
            // Das Bild steht auf einer Grundlinie knapp über dem roten Rand, dort ist das Dreieck am breitesten.
            content().frame(width: size, height: size * 0.6, alignment: .bottom)
                .scaleEffect(0.86, anchor: .bottom).offset(y: -size * 0.04)
        }
    }

    private func prohibition<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        ZStack {
            Circle().fill(Palette.signRed)
            Circle().fill(.white).scaleEffect(0.78)
            content()
        }
    }

    private func ended<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        ZStack {
            Circle().fill(.white)
            content()
            ForEach(-2..<3, id: \.self) { i in
                Rectangle().fill(.black).frame(width: size * 0.9, height: size * 0.02)
                    .rotationEffect(.degrees(-45)).offset(x: size * 0.045 * CGFloat(i), y: size * 0.045 * CGFloat(i))
            }
            Circle().stroke(Color.black.opacity(0.7), lineWidth: 1)
        }
        .clipShape(Circle())
    }

    private func blueCircle<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        ZStack { Circle().fill(Palette.signBlue); content() }
    }

    private func blueSquare<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.05).fill(Palette.signBlue).padding(size * 0.03)
            content()
        }
    }

    private func disc<C: View>(_ c: Color, _ part: CGFloat, @ViewBuilder _ content: () -> C) -> some View {
        ZStack { Circle().fill(c); content() }.frame(width: size * part * 1.1, height: size * part * 1.1)
    }

    private func blueDisc(_ n: SignSymbol, _ w: CGFloat, _ h: CGFloat) -> some View {
        disc(Palette.signBlue, 0.56) { symbol(n, w, h, .white) }
    }

    /// Hochformat-Tafel mit rundem Zeichen und Wort darunter.
    private func zone<C: View>(label: String, grey: Bool = false, @ViewBuilder _ content: () -> C) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.04).fill(.white)
            VStack(spacing: size * 0.04) {
                content()
                Text(verbatim: label).font(.system(size: size * 0.16, weight: .bold)).foregroundStyle(grey ? Color(hex: 0x8A8F95) : .black)
                    .lineLimit(1).minimumScaleFactor(0.5).padding(.horizontal, size * 0.04)
            }
            if grey {
                ForEach(-1..<2, id: \.self) { i in
                    Rectangle().fill(.black).frame(width: size * 1.05, height: size * 0.015)
                        .rotationEffect(.degrees(-50)).offset(x: size * 0.05 * CGFloat(i), y: size * 0.05 * CGFloat(i))
                }
            }
            RoundedRectangle(cornerRadius: size * 0.04).stroke(Color.black.opacity(0.6), lineWidth: 1)
        }
        .frame(width: size * 0.78, height: size * 0.96)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.04))
    }
}

/// Gerader Pfeil nach oben, wie auf den Tafeln für Gegenverkehr und Einbahnstraße.
struct LongArrow: Shape {
    /// Breite des Schafts im Verhältnis zur Spitze.
    var shaft: CGFloat = 0.4
    func path(in r: CGRect) -> Path {
        let head = min(r.width * 0.8, r.height * 0.5), half = r.width * shaft / 2
        return Path { p in
            p.move(to: CGPoint(x: r.midX, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.minY + head)); p.addLine(to: CGPoint(x: r.midX + half, y: r.minY + head))
            p.addLine(to: CGPoint(x: r.midX + half, y: r.maxY)); p.addLine(to: CGPoint(x: r.midX - half, y: r.maxY))
            p.addLine(to: CGPoint(x: r.midX - half, y: r.minY + head)); p.addLine(to: CGPoint(x: r.minX, y: r.minY + head))
            p.closeSubpath()
        }
    }
}

/// Zeichen 201 bis 308 und Grünpfeil auf einem Raster von 100 × 100, nach StVO Anlage 1 bis 3.
enum PrioritySigns {
    static let numbers: Set<String> = ["201", "205", "206", "208", "301", "306", "307", "308", "720"]

    static func draw(_ number: String, _ ctx: GraphicsContext) {
        switch number {
        case "201": cross(ctx)
        case "205": giveWay(ctx)
        case "206": stop(ctx)
        case "208":
            ring(ctx)
            arrow(ctx, x: 37, y: 51, width: 20, height: 46, shaft: 8, .black, up: false)
            arrow(ctx, x: 63, y: 49, width: 20, height: 46, shaft: 8, Palette.signRed, up: true)
        case "301":
            warningFrame(ctx)
            fill(ctx, [(50, 32), (59.5, 46.5), (54, 46.5), (54, 75), (46, 75), (46, 46.5), (40.5, 46.5)], .black)
            ctx.fill(Path(CGRect(x: 34.5, y: 57.5, width: 31, height: 5)), with: .color(.black))
        case "306": diamond(ctx)
        case "307":
            diamond(ctx)
            for k in [-8.0, -4, 0, 4, 8] {
                var p = Path()
                p.move(to: CGPoint(x: 26.5 + k, y: 73.5 + k)); p.addLine(to: CGPoint(x: 73.5 + k, y: 26.5 + k))
                ctx.stroke(p, with: .color(.black), lineWidth: 2)
            }
        case "308":
            ctx.fill(Path(roundedRect: CGRect(x: 3, y: 3, width: 94, height: 94), cornerRadius: 6), with: .color(Palette.signBlue))
            arrow(ctx, x: 33, y: 58, width: 20, height: 50, shaft: 8, Palette.signRed, up: false)
            arrow(ctx, x: 64, y: 50, width: 30, height: 72, shaft: 13, .white, up: true)
        case "720":
            ctx.fill(Path(roundedRect: CGRect(x: 8, y: 8, width: 84, height: 84), cornerRadius: 3), with: .color(.black))
            fill(ctx, [(20, 44), (52, 44), (52, 29), (82, 50), (52, 71), (52, 56), (20, 56)], Color(hex: 0x12A150))
        default: break
        }
    }

    /// Rotes Dreieck mit runden Ecken, Spitze oben.
    static func warningFrame(_ ctx: GraphicsContext) {
        rounded(ctx, [(50, 7), (97, 88.5), (3, 88.5)], Palette.signRed, 6)
        rounded(ctx, [(50, 25), (80.5, 78), (19.5, 78)], .white, 2)
    }

    private static func polygon(_ list: [(Double, Double)]) -> Path {
        var p = Path()
        p.addLines(list.map { CGPoint(x: $0.0, y: $0.1) })
        p.closeSubpath()
        return p
    }

    private static func fill(_ ctx: GraphicsContext, _ list: [(Double, Double)], _ color: Color) {
        ctx.fill(polygon(list), with: .color(color))
    }

    private static func rounded(_ ctx: GraphicsContext, _ list: [(Double, Double)], _ color: Color, _ width: CGFloat) {
        let p = polygon(list)
        ctx.fill(p, with: .color(color))
        ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: width, lineJoin: .round))
    }

    /// Andreaskreuz: erst die Umrisse beider Balken, dann die Flächen. So bleibt der Umriss an der Kreuzung geschlossen.
    private static func cross(_ base: GraphicsContext) {
        func turned(_ draw: (GraphicsContext) -> Void) {
            for angle in [56.0, -56.0] {
                var ctx = base
                ctx.translateBy(x: 50, y: 50)
                ctx.rotate(by: .degrees(angle))
                draw(ctx)
            }
        }
        let bar = CGRect(x: -53, y: -8, width: 106, height: 16)
        turned { $0.stroke(Path(bar), with: .color(Color(hex: 0x7A828C)), lineWidth: 2.6) }
        turned { $0.fill(Path(bar), with: .color(.white)) }
        turned { ctx in
            ctx.fill(Path(CGRect(x: -53, y: -8, width: 25, height: 16)), with: .color(Palette.signRed))
            ctx.fill(Path(CGRect(x: 28, y: -8, width: 25, height: 16)), with: .color(Palette.signRed))
        }
    }

    private static func giveWay(_ ctx: GraphicsContext) {
        rounded(ctx, [(50, 93), (3, 11.5), (97, 11.5)], Palette.signRed, 6)
        rounded(ctx, [(50, 74), (20.5, 22.5), (79.5, 22.5)], .white, 2)
    }

    private static func stop(_ ctx: GraphicsContext) {
        func octagon(_ r: Double) -> Path {
            polygon((0..<8).map { i in
                let a = (22.5 + 45 * Double(i)) * Double.pi / 180
                return (50 + r * cos(a), 50 + r * sin(a))
            })
        }
        ctx.fill(octagon(52), with: .color(.white))
        ctx.stroke(octagon(52), with: .color(Color(hex: 0x9BA2AB)), lineWidth: 0.8)
        ctx.fill(octagon(48.5), with: .color(Palette.signRed))
        ctx.draw(Text(verbatim: "STOP").font(.system(size: 31, weight: .bold)).foregroundColor(.white), at: CGPoint(x: 50, y: 50))
    }

    private static func ring(_ ctx: GraphicsContext) {
        ctx.fill(Path(ellipseIn: CGRect(x: 2, y: 2, width: 96, height: 96)), with: .color(Palette.signRed))
        ctx.fill(Path(ellipseIn: CGRect(x: 12, y: 12, width: 76, height: 76)), with: .color(.white))
    }

    private static func diamond(_ base: GraphicsContext) {
        var ctx = base
        ctx.translateBy(x: 50, y: 50)
        ctx.rotate(by: .degrees(45))
        let outer = Path(roundedRect: CGRect(x: -34.5, y: -34.5, width: 69, height: 69), cornerRadius: 3.5)
        ctx.fill(outer, with: .color(.white))
        ctx.stroke(outer, with: .color(Color(hex: 0x4A4F57)), lineWidth: 1)
        ctx.fill(Path(roundedRect: CGRect(x: -24.5, y: -24.5, width: 49, height: 49), cornerRadius: 2.5), with: .color(Palette.signYellow))
    }

    /// Gerader Pfeil um seine Mitte.
    private static func arrow(_ ctx: GraphicsContext, x: Double, y: Double, width: Double, height: Double, shaft: Double, _ color: Color, up: Bool) {
        let f: Double = up ? 1 : -1
        let head = min(height * 0.45, width * 0.75)
        let tip = -height / 2, neck = tip + head
        let list: [(Double, Double)] = [(0, tip), (width / 2, neck), (shaft / 2, neck), (shaft / 2, height / 2),
                                        (-shaft / 2, height / 2), (-shaft / 2, neck), (-width / 2, neck)]
        fill(ctx, list.map { (x + $0.0, y + f * $0.1) }, color)
    }
}
