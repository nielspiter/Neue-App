import SwiftUI
import PhotoCore

/// Farben der zwei Figuren eines Plans: links, wer einlädt, rechts, wer mitkommt.
struct DuoColors: Equatable {
    var host: Color
    var guest: Color = Palette.you
}

/// Jede andere Person hat überall dieselbe Farbe: Kreis, Punkt und Figur im Ortsbild. Jade ist immer man selbst.
enum PersonTint {
    static let all = [Palette.olive, Palette.ochre, Palette.blue, Palette.plum, Palette.brick]

    static func index(_ id: UUID) -> Int { Int(id.uuid.15) % all.count }
    static func color(_ id: UUID) -> Color { all[index(id)] }
}

extension DatingService {
    func colors(for plan: DatePlan) -> DuoColors {
        guard isMine(plan) else { return DuoColors(host: PersonTint.color(plan.ownerID)) }
        let other = meeting(for: plan.id)?.partnerID ?? incoming(for: plan.id).first { $0.status != .declined }?.applicantID
        return DuoColors(host: Palette.you, guest: other.map(PersonTint.color) ?? Palette.you)
    }
}

/// Gezeichneter Ort mit zwei Figuren. Der Stand des Plans steht im Bild: Neben der ersten Person ist der Platz frei
/// (gestrichelt), halb gefüllt (beworben), oder beide stehen zusammen (zugesagt).
struct PlaceScene: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let motif: PlaceMotif
    let light: DayLight
    let state: PlanState
    let colors: DuoColors

    /// Maße der Zeichnung.
    static let size = CGSize(width: 1_200, height: 660)
    static let ratio: CGFloat = 1_200 / 660

    var body: some View {
        GeometryReader { geo in
            let scale = max(geo.size.width / Self.size.width, geo.size.height / Self.size.height)
            ZStack {
                Image(motif.imageName(light)).resizable()
                figure(.full, color: colors.host, x: state == .agreed ? 570 : 552, scale: scale)
                if let guest = guestLook {
                    figure(guest, color: colors.guest, x: state == .agreed ? 636 : 652, scale: scale)
                }
            }
            .frame(width: Self.size.width * scale, height: Self.size.height * scale)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.5), value: state)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private var guestLook: Figure.Look? {
        switch state {
        case .free: return .open
        case .applied: return .half
        case .agreed: return .full
        case .closed: return nil
        }
    }

    private func figure(_ look: Figure.Look, color: Color, x: CGFloat, scale: CGFloat) -> some View {
        Figure(look: look, color: color, onDark: light == .night)
            .frame(width: Figure.size.width * scale, height: Figure.size.height * scale)
            // Füße bei y = 622 der Zeichnung.
            .position(x: x * scale, y: (622 + 10 - Figure.size.height / 2) * scale)
    }
}

/// Eine Figur im Mantel mit Schal, aus der Entfernung gesehen: nie das Abbild einer Person.
struct Figure: View {
    enum Look { case full, half, open }
    let look: Look
    let color: Color
    var onDark = false

    static let size = CGSize(width: 120, height: 250)

    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / Self.size.width, y: size.height / Self.size.height)
            context.translateBy(x: 60, y: 240)
            switch look {
            case .full: drawFull(&context)
            case .half, .open: drawOutline(&context)
            }
        }
        .accessibilityHidden(true)
    }

    private static let head = Path(ellipseIn: CGRect(x: -26, y: -229, width: 52, height: 52))

    private static let coat: Path = {
        var p = Path()
        p.move(to: CGPoint(x: -29, y: -146))
        p.addQuadCurve(to: CGPoint(x: -6, y: -172), control: CGPoint(x: -29, y: -172))
        p.addLine(to: CGPoint(x: 6, y: -172))
        p.addQuadCurve(to: CGPoint(x: 29, y: -146), control: CGPoint(x: 29, y: -172))
        p.addLine(to: CGPoint(x: 37, y: -46))
        p.addQuadCurve(to: CGPoint(x: 29, y: -38), control: CGPoint(x: 37, y: -38))
        p.addLine(to: CGPoint(x: -29, y: -38))
        p.addQuadCurve(to: CGPoint(x: -37, y: -46), control: CGPoint(x: -37, y: -38))
        p.closeSubpath()
        return p
    }()

    private static let scarf: Path = {
        var p = Path()
        p.move(to: CGPoint(x: -19, y: -176))
        p.addQuadCurve(to: CGPoint(x: 19, y: -176), control: CGPoint(x: 0, y: -164))
        p.addLine(to: CGPoint(x: 19, y: -162))
        p.addQuadCurve(to: CGPoint(x: -19, y: -162), control: CGPoint(x: 0, y: -150))
        p.closeSubpath()
        p.move(to: CGPoint(x: 8, y: -160))
        p.addLine(to: CGPoint(x: 20, y: -163))
        p.addLine(to: CGPoint(x: 23, y: -120))
        p.addLine(to: CGPoint(x: 11, y: -118))
        p.closeSubpath()
        return p
    }()

    private func drawFull(_ context: inout GraphicsContext) {
        context.fill(Path(ellipseIn: CGRect(x: -44, y: -5, width: 88, height: 14)), with: .color(Color.black.opacity(0.2)))
        for x in [CGFloat(-19), CGFloat(5)] {
            let leg = Path(roundedRect: CGRect(x: x, y: -44, width: 14, height: 44), cornerRadius: 4)
            context.fill(leg, with: .color(Palette.hex(0x22312D)))
        }
        context.fill(Self.head, with: .color(color))
        context.fill(Self.coat, with: .color(color))
        context.fill(Self.scarf, with: .color(Palette.hex(0xFFF7E2)))
    }

    private func drawOutline(_ context: inout GraphicsContext) {
        let line: Color = onDark ? .white : Palette.hex(0x0A5C48)
        let style = look == .half ? StrokeStyle(lineWidth: 5, lineCap: .round)
            : StrokeStyle(lineWidth: 5, lineCap: .round, dash: [11, 9])
        for path in [Self.head, Self.coat] {
            context.fill(path, with: .color(Color.white.opacity(onDark ? 0.16 : 0.5)))
        }
        if look == .half {
            context.drawLayer { layer in
                layer.clip(to: Path(CGRect(x: -60, y: -105, width: 120, height: 110)))
                layer.fill(Self.coat, with: .color(color))
            }
        }
        for path in [Self.head, Self.coat] { context.stroke(path, with: .color(line), style: style) }
    }
}

/// Das Bild eines Plans: Ort und Licht aus Text und Uhrzeit, die Uhrzeit groß im Himmel.
struct PlanPicture: View {
    let what: String
    let start: Date
    let state: PlanState
    let colors: DuoColors
    var showsTime = true
    var ratio: CGFloat = PlaceScene.ratio

    private var light: DayLight { .of(start) }

    var body: some View {
        Color.clear
            .aspectRatio(ratio, contentMode: .fit)
            .overlay { PlaceScene(motif: .of(what), light: light, state: state, colors: colors) }
            .overlay(alignment: .topLeading) {
                if showsTime {
                    Text(start.timeText).font(Typo.mono(38, .largeTitle))
                        .foregroundStyle(light == .night ? Color.white : Palette.hex(light == .day ? 0x20332E : 0x2A1E30))
                        .lineLimit(1)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .padding(.leading, 18)
                        .padding(.top, 12)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Palette.pictureRadius, style: .continuous))
    }
}

/// Ortsbild ohne Plan (Begrüßung, leere Seiten, Plus).
struct MoodPicture: View {
    let motif: PlaceMotif
    let light: DayLight
    var state: PlanState = .free
    var colors = DuoColors(host: Palette.you, guest: Palette.ochre)
    var ratio: CGFloat = PlaceScene.ratio

    var body: some View {
        Color.clear
            .aspectRatio(ratio, contentMode: .fit)
            .overlay { PlaceScene(motif: motif, light: light, state: state, colors: colors) }
            .clipShape(RoundedRectangle(cornerRadius: Palette.pictureRadius, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Begrüßung: ein Treffen im Bild, darunter in drei Zeilen, wie es dazu kommt.
struct WelcomeHero: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MoodPicture(motif: .street, light: .dusk, state: .agreed).padding(.bottom, 14)
            ForEach(1...3, id: \.self) { n in
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("q.welcome.l\(n)")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                    Text(T("q.welcome.l\(n).d")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 11)
                .accessibilityElement(children: .combine)
                Hair()
            }
            NoteLine(text: T("q.welcome.foot")).padding(.top, 12)
        }
    }
}
