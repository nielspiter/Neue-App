import SwiftUI
import PhotoCore

/// Rechenregeln des halb geöffneten Fächers (getestet): Streifen 46 × 210, um einen Punkt unten in der Mitte über 120 Grad gedreht.
enum FanGeometry {
    static let strip = CGSize(width: 46, height: 210)
    static let spread: Double = 120
    static let lift: CGFloat = 18
    /// Abstand des Drehpunkts zur Unterkante der Streifen.
    static let pivotInset: CGFloat = 14

    static func angle(_ index: Int, of count: Int, spread: Double = FanGeometry.spread) -> Double {
        guard count > 1 else { return 0 }
        return -spread / 2 + spread * Double(index) / Double(count - 1)
    }

    /// Platzbedarf in Entwurfsgröße; darüber bleibt Luft für einen angehobenen Streifen.
    static var size: CGSize {
        let radians = CGFloat(spread / 2 * .pi / 180)
        let reach = strip.height - pivotInset
        let halfWidth = reach * sin(radians) + strip.width / 2 * cos(radians)
        let below = pivotInset * cos(radians) + strip.width / 2 * sin(radians)
        return CGSize(width: 2 * halfWidth + 4, height: lift + reach + max(below, pivotInset) + 2)
    }
}

/// Wie das Musterbuch aufgeschlagen liegt (getestet).
struct FanPose: Equatable {
    /// Größe eines Streifens in Entwurfsgröße.
    let strip: CGSize
    /// Winkel des ersten und letzten Streifens in Grad (0 = senkrecht).
    let first: Double
    let last: Double
    /// Lage der Niete in der Fläche und ihr Abstand zur Unterkante der Streifen.
    let pivot: CGPoint
    let inset: CGFloat
    let size: CGSize

    /// Klein und symmetrisch: Listen, Vergleich, Teilbild.
    static let half = FanPose(
        strip: FanGeometry.strip, first: -FanGeometry.spread / 2, last: FanGeometry.spread / 2,
        pivot: CGPoint(x: FanGeometry.size.width / 2, y: FanGeometry.lift + FanGeometry.strip.height - FanGeometry.pivotInset),
        inset: FanGeometry.pivotInset, size: FanGeometry.size
    )
    /// Groß, in der linken unteren Ecke vernietet: Der Bogen füllt die Breite, links ragt er über den Rand.
    static let corner = FanPose(
        strip: CGSize(width: 62, height: 350), first: -3, last: 87,
        pivot: CGPoint(x: 38, y: 344), inset: 22, size: CGSize(width: 393, height: 388)
    )

    func angle(_ index: Int, of count: Int) -> Double {
        guard count > 1 else { return (first + last) / 2 }
        return first + (last - first) * Double(index) / Double(count - 1)
    }

    /// Zusammengeklappt: alle Streifen liegen übereinander.
    var closed: Double { self == .corner ? first : 0 }
}

/// Stoffstreifen: oben mit der Zickzackschere geschnitten, unten leicht gerundet.
struct SwatchShape: Shape {
    var teeth = 7

    func path(in rect: CGRect) -> Path {
        let count = max(teeth, 2)
        let step = rect.width / CGFloat(count)
        let depth = min(step * 0.72, rect.height * 0.12)
        let radius = min(rect.width * 0.1, 6, rect.height / 3)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + depth))
        for index in 0..<count {
            let x = rect.minX + CGFloat(index) * step
            path.addLine(to: CGPoint(x: x + step / 2, y: rect.minY))
            path.addLine(to: CGPoint(x: x + step, y: rect.minY + depth))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - radius, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - radius), control: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Feines Gewebe über einer Farbe. Hell und dunkel gleichen sich aus, der Farbton bleibt derselbe.
struct Weave: View {
    var body: some View {
        Canvas { context, size in
            var weft = Path()
            var warp = Path()
            for y in stride(from: CGFloat(0.5), to: size.height, by: 3) {
                weft.move(to: CGPoint(x: 0, y: y))
                weft.addLine(to: CGPoint(x: size.width, y: y))
            }
            for x in stride(from: CGFloat(0.5), to: size.width, by: 3) {
                warp.move(to: CGPoint(x: x, y: 0))
                warp.addLine(to: CGPoint(x: x, y: size.height))
            }
            context.stroke(weft, with: .color(.white.opacity(0.07)), lineWidth: 0.8)
            context.stroke(warp, with: .color(.black.opacity(0.04)), lineWidth: 0.8)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Ein Stoffmuster in einer Farbe: das Grundmotiv der ganzen App.
struct SwatchFace: View {
    let color: UInt32
    var teeth = 7
    var isWoven = true

    var body: some View {
        let shape = SwatchShape(teeth: teeth)
        shape
            .fill(Color(hex: color))
            .overlay { if isWoven { Weave().clipShape(shape) } }
            .overlay { shape.stroke(edge, lineWidth: 0.5) }
    }

    private var edge: Color {
        ColorMath.luminance(color) > 0.25 ? Color.black.opacity(0.14) : Color.white.opacity(0.22)
    }
}

/// Das Markenzeichen: ein aufgeschlagenes Musterbuch aus echten Palettenfarben. Antippen zieht einen Streifen heraus,
/// noch einmal tippen zeigt die Farbe bildschirmfüllend.
struct ColorFan: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let colors: [NamedColor]
    var pose: FanPose = .half
    var lifted: NamedColor? = nil
    /// `true`: Der Fächer klappt beim Erscheinen auf.
    var opens = true
    var onTap: ((NamedColor) -> Void)? = nil
    @State private var isOpen = false

    private var unfolded: Bool { isOpen || !opens || reduceMotion }

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.width / pose.size.width
            ZStack(alignment: .topLeading) {
                ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                    strip(color, index: index, scale: scale)
                }
                rivet(scale)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .aspectRatio(pose.size.width / pose.size.height, contentMode: .fit)
        .onAppear {
            guard opens, !reduceMotion else { return }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.82).delay(0.1)) { isOpen = true }
        }
        .accessibilityElement(children: onTap == nil ? .ignore : .contain)
        .accessibilityLabel(onTap == nil ? colors.map(\.name).joined(separator: ", ") : T("fan.a11y"))
    }

    private func strip(_ color: NamedColor, index: Int, scale: CGFloat) -> some View {
        let isLifted = lifted == color
        let angle = unfolded ? pose.angle(index, of: colors.count) : pose.closed
        let width = pose.strip.width * scale
        let height = pose.strip.height * scale
        let anchor = UnitPoint(x: 0.5, y: 1 - pose.inset / pose.strip.height)
        let left = pose.pivot.x * scale - width / 2
        let top = (pose.pivot.y + pose.inset - pose.strip.height) * scale
        return SwatchFace(color: color.hex, isWoven: scale > 0.7)
            .shadow(color: .black.opacity(0.26), radius: 1.6 * scale, x: -1.2 * scale, y: 0.5 * scale)
            .frame(width: width, height: height)
            .contentShape(Rectangle())
            .onTapGesture { tapped(color) }
            .allowsHitTesting(onTap != nil)
            .accessibilityElement()
            .accessibilityLabel(color.name)
            .accessibilityHint(T("swatch.hint"))
            .accessibilityAddTraits(isLifted ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { tapped(color) }
            .offset(y: isLifted ? -FanGeometry.lift * scale : 0)
            .rotationEffect(.degrees(angle), anchor: anchor)
            .offset(x: left, y: top)
    }

    /// Niete im Drehpunkt, wie bei einem echten Musterbuch.
    private func rivet(_ scale: CGFloat) -> some View {
        let side: CGFloat = (pose == .corner ? 12 : 9) * scale
        return Circle()
            .fill(Color.white)
            .overlay { Circle().strokeBorder(Color.black.opacity(0.2), lineWidth: 0.5) }
            .overlay { Circle().fill(Color.black.opacity(0.16)).padding(side * 0.3) }
            .frame(width: side, height: side)
            .offset(x: pose.pivot.x * scale - side / 2, y: pose.pivot.y * scale - side / 2)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func tapped(_ color: NamedColor) {
        Haptics.tick()
        onTap?(color)
    }
}

/// Der große Fächer am Seitenanfang, randlos. Die Seite selbst hat Ränder, darum wird er darüber hinausgezogen.
struct CoverFan: View {
    let colors: [NamedColor]
    var body: some View {
        ColorFan(colors: colors, pose: .corner)
            .frame(maxWidth: 460, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, -Ink.margin)
    }
}

/// Großer Fächer mit Farbnamen in der freien Ecke und Vollbild: überall dort, wo man die eigenen Farben erkundet.
struct InteractiveFan: View {
    let colors: [NamedColor]
    /// Platz rechts oben für ein Schließen-Kreuz.
    var topInset: CGFloat = 0
    @State private var lifted: NamedColor?
    @State private var shown: NamedColor?

    var body: some View {
        ColorFan(colors: colors, pose: .corner, lifted: lifted) { color in
            if lifted == color {
                shown = color
            } else {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { lifted = color }
            }
        }
        .frame(maxWidth: 460, alignment: .leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topTrailing) {
            Text(lifted?.name ?? T("fan.hint"))
                .font(Face.font(15, lifted == nil ? .regular : .semibold, relativeTo: .subheadline))
                .foregroundStyle(lifted == nil ? Ink.quiet : Ink.text)
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
                .frame(width: 124, alignment: .trailing)
                .padding(.top, topInset)
                .padding(.trailing, Ink.margin)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, -Ink.margin)
        .fullScreenCover(item: $shown) { color in
            ColorShowView(colors: colors, start: color)
        }
    }
}

/// Farben zum Meiden: schmale, durchgestrichene Streifen.
struct AvoidStrips: View {
    let colors: [NamedColor]
    var height: CGFloat = 40
    var showsNames = false

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(colors) { color in
                VStack(spacing: 6) {
                    SwatchFace(color: color.hex, teeth: 9)
                        .frame(height: height)
                        .overlay { StrikeLine().stroke(strike(color), style: StrokeStyle(lineWidth: 2, lineCap: .round)) }
                    if showsNames {
                        Text(color.name).quietText(13).multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement()
                .accessibilityLabel(color.name)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func strike(_ color: NamedColor) -> Color {
        ColorMath.luminance(color.hex) > 0.55 ? Color.black.opacity(0.75) : Color.white.opacity(0.9)
    }
}

private struct StrikeLine: Shape {
    func path(in rect: CGRect) -> Path {
        let inner = rect.insetBy(dx: 9, dy: 9)
        var path = Path()
        path.move(to: CGPoint(x: inner.minX, y: inner.maxY))
        path.addLine(to: CGPoint(x: inner.maxX, y: inner.minY))
        return path
    }
}

/// Gemerkte Palettenfarben (nur auf dem iPhone).
enum FavoriteColors {
    static let key = "farbsaison.favorites"

    static func contains(_ color: NamedColor, in stored: String) -> Bool {
        stored.split(separator: ",").contains(Substring(color.id))
    }

    /// Gemerkte Farben zuerst, sonst bleibt die Reihenfolge der Palette.
    static func sorted(_ colors: [NamedColor], stored: String) -> [NamedColor] {
        colors.filter { contains($0, in: stored) } + colors.filter { !contains($0, in: stored) }
    }

    static func toggled(_ color: NamedColor, in stored: String) -> String {
        var ids = stored.split(separator: ",").map(String.init)
        if let index = ids.firstIndex(of: color.id) { ids.remove(at: index) } else { ids.append(color.id) }
        return ids.joined(separator: ",")
    }
}

/// Farbe bildschirmfüllend zum Danebenhalten im Laden. Der Bildschirm wird dafür hell gestellt und danach zurück;
/// wischen zeigt die nächste Farbe.
struct ColorShowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(FavoriteColors.key) private var favorites = ""
    let colors: [NamedColor]
    @State private var current: NamedColor
    @State private var oldBrightness: CGFloat?

    init(colors: [NamedColor], start: NamedColor) {
        self.colors = colors
        _current = State(initialValue: start)
    }

    private var tint: Color { Ink.on(current.hex) }
    private var isFavorite: Bool { FavoriteColors.contains(current, in: favorites) }

    var body: some View {
        TabView(selection: $current) {
            ForEach(colors) { color in
                Color(hex: color.hex).ignoresSafeArea().tag(color)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
        .background(Color(hex: current.hex).ignoresSafeArea())
        .overlay(alignment: .topTrailing) { CloseButton(tint: tint) { dismiss() } }
        .overlay(alignment: .bottomLeading) { caption }
        .statusBarHidden()
        .onAppear(perform: brighten)
        .onDisappear(perform: restore)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { brighten() } else { restore() }
        }
    }

    private var caption: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text(current.name).font(Face.font(34, .semibold, relativeTo: .largeTitle)).tracking(-0.6)
                Text(T("show.hint")).font(Face.font(15, relativeTo: .subheadline))
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 16)
            Button {
                Haptics.tick()
                favorites = FavoriteColors.toggled(current, in: favorites)
            } label: {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.title2)
                    .frame(width: 48, height: 48)
            }
            .accessibilityLabel(isFavorite ? T("favorite.remove") : T("favorite.add"))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var screen: UIScreen? {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen }.first
    }

    private func brighten() {
        guard oldBrightness == nil, let screen else { return }
        oldBrightness = screen.brightness
        screen.brightness = 1
    }

    private func restore() {
        guard let old = oldBrightness else { return }
        screen?.brightness = old
        oldBrightness = nil
    }
}

/// Schließen-Kreuz ohne Kreis, frei auf der Fläche.
struct CloseButton: View {
    var tint: Color = Ink.text
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 48, height: 48)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("common.close"))
        .padding(.trailing, 8)
    }
}
