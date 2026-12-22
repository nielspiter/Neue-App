import SwiftUI
import PhotoCore

/// Rechenregeln des Farbfächers (getestet): Streifen 46 × 210, um einen Punkt unten in der Mitte über 120 Grad gedreht.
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

/// Das Markenzeichen: ein aufgeschlagener Farbfächer aus echten Palettenfarben. Antippen hebt einen Streifen an,
/// noch einmal tippen zeigt die Farbe bildschirmfüllend.
struct ColorFan: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let colors: [NamedColor]
    var lifted: NamedColor? = nil
    /// `true`: Der Fächer klappt beim Erscheinen auf.
    var opens = true
    var onTap: ((NamedColor) -> Void)? = nil
    @State private var isOpen = false

    private var unfolded: Bool { isOpen || !opens || reduceMotion }

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.width / FanGeometry.size.width
            ZStack(alignment: .top) {
                ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                    strip(color, index: index, scale: scale)
                }
                rivet(scale)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
        .aspectRatio(FanGeometry.size.width / FanGeometry.size.height, contentMode: .fit)
        .onAppear {
            guard opens, !reduceMotion else { return }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.82).delay(0.1)) { isOpen = true }
        }
        .accessibilityElement(children: onTap == nil ? .ignore : .contain)
        .accessibilityLabel(onTap == nil ? colors.map(\.name).joined(separator: ", ") : T("fan.a11y"))
    }

    private func strip(_ color: NamedColor, index: Int, scale: CGFloat) -> some View {
        let isLifted = lifted == color
        let angle = unfolded ? FanGeometry.angle(index, of: colors.count) : 0
        let height = FanGeometry.strip.height * scale
        let anchor = UnitPoint(x: 0.5, y: 1 - FanGeometry.pivotInset / FanGeometry.strip.height)
        return StripFace(color: color, radius: 10 * scale)
            .frame(width: FanGeometry.strip.width * scale, height: height)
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
            .offset(y: FanGeometry.lift * scale)
    }

    /// Niete im Drehpunkt, wie bei einem echten Farbfächer.
    private func rivet(_ scale: CGFloat) -> some View {
        let side = 9 * scale
        let y = (FanGeometry.lift + FanGeometry.strip.height - FanGeometry.pivotInset) * scale - side / 2
        return Circle()
            .fill(Color.white)
            .overlay { Circle().strokeBorder(Color.black.opacity(0.18), lineWidth: 0.5) }
            .frame(width: side, height: side)
            .offset(y: y)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func tapped(_ color: NamedColor) {
        Haptics.tick()
        onTap?(color)
    }
}

/// Ein Streifen: volle Farbe, feine Kante, damit auch Weiß und Nachbartöne getrennt bleiben.
struct StripFace: View {
    let color: NamedColor
    var radius: CGFloat = 10

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Color(hex: color.hex))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(edge, lineWidth: 0.75)
            }
    }

    private var edge: Color {
        ColorMath.luminance(color.hex) > 0.25 ? Color.black.opacity(0.14) : Color.white.opacity(0.28)
    }
}

/// Fächer mit Namenszeile und Vollbild: überall dort, wo man die eigenen Farben erkundet.
struct InteractiveFan: View {
    let colors: [NamedColor]
    @State private var lifted: NamedColor?
    @State private var shown: NamedColor?

    var body: some View {
        VStack(spacing: 4) {
            ColorFan(colors: colors, lifted: lifted) { color in
                if lifted == color {
                    shown = color
                } else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { lifted = color }
                }
            }
            .frame(maxWidth: 460)
            Text(lifted?.name ?? " ")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Ink.text)
                .lineLimit(1)
                .frame(minHeight: 22)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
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
                    StripFace(color: color, radius: 8)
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

    private var tint: Color { ColorMath.luminance(current.hex) > 0.6 ? .black : .white }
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
                Text(current.name).font(.title.weight(.semibold))
                Text(T("show.hint")).font(.footnote)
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
