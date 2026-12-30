import SwiftUI
import PhotoCore

/// Die erste Seite: die gemessene, geflieste Wand, maßstäblich über die ganze Breite, und der Betrag, der daraus wird. Versprochen wird nur,
/// was die App kann: Maße eintippen, sie rechnet. Danach beginnt der Fragebogen des Kerns.
struct WelcomePage: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Anteil am Fortschrittsbalken; der Fragebogen danach beginnt bei einem Drittel.
    private static let progress: CGFloat = 0.25

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        // Wird es eng (kleinstes iPhone), rücken erst die Abstände zusammen, dann wird die Überschrift kleiner: Keine Zeile endet
        // halb über „Weiter“. Erst bei sehr großer Schrift rollt die Seite.
        ViewThatFits(in: .vertical) {
            content(.roomy).frame(maxHeight: .infinity, alignment: .top)
            content(.tight).frame(maxHeight: .infinity, alignment: .top)
            content(.small).frame(maxHeight: .infinity, alignment: .top)
            ScrollView { content(.small) }.scrollBounceBehavior(.basedOnSize)
        }
        .overlay(alignment: .top) { if !isLarge { bar } }
        .coversStatusBar()
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .background(Palette.canvas.ignoresSafeArea())
    }

    private enum Fit { case roomy, tight, small }

    private func content(_ fit: Fit) -> some View {
        let close = fit != .roomy
        let title: CGFloat = fit == .small ? 36 : 46
        return VStack(alignment: .leading, spacing: 0) {
            WallPicture().padding(.top, isLarge ? 16 : (close ? 44 : 53))
            VStack(alignment: .leading, spacing: 0) {
                WallPrice().padding(.top, close ? 8 : 14)
                Text(T("welcome.title"))
                    .font(isLarge ? .appFixed(50, .light) : .appSize(title, .light, relativeTo: .largeTitle))
                    .tracking(-1)
                    .lineLimit(isLarge ? nil : 2)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, close ? 16 : 36)
                Text(T("welcome.text"))
                    .font(.app(.body))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, close ? 8 : 12)
                Text(T("welcome.local"))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, close ? 8 : 14)
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 20)
            .padding(.bottom, close ? 4 : 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „Weiter“ steht immer fest unten, auch bei der größten Schrift; der Text endet darüber und läuft nicht unter den Home-Balken.
    private var footer: some View {
        button
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.vertical, isLarge ? 10 : 16)
            .frame(maxWidth: .infinity)
            .background(Palette.canvas)
            .overlay(alignment: .top) { if isLarge { Hairline() } }
    }

    private var button: some View {
        Button {
            Haptics.tap()
            onContinue()
        } label: { Text(coreText("common.continue")) }
            .buttonStyle(InkPillStyle())
            .padding(.horizontal, 20)
    }

    /// Steht genau dort, wo ihn der Fragebogen danach zeigt.
    private var bar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.ink.opacity(0.15))
                Capsule().fill(Palette.button).frame(width: proxy.size.width * Self.progress)
            }
        }
        .frame(height: 8)
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 12)
        .background(Palette.canvas)
        .accessibilityHidden(true)
    }
}

/// Was aus der Wand wird: 10,11 m² zu 78,00 € sind 788,58 €, gerechnet wie jede Position der App.
private struct WallPrice: View {
    private static let item = LineItem(title: "", quantityMilli: 10_110, unit: .squareMetre, unitPriceCents: 7_800)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SideBySide(alignment: .firstTextBaseline) {
                Text(T("sample.tiles"))
            } trailing: {
                Text(Self.item.netCents.euro).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            }
            .font(.app(.body, .medium))
            Text(Self.item.quantityText + " × " + Self.item.unitPriceCents.euro.unbroken)
                .font(.app(.subheadline))
                .monospacedDigit()
                .foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Die geflieste Wand 4,80 × 2,50 m mit einer Tür von 0,90 × 2,10 m, 0,45 m vor dem rechten Rand; darunter das Maßband, ein Strich je 10 cm.
/// Alles ist aus der Breite gerechnet: Sie ist genau 4,80 m.
private struct WallPicture: View {
    private static let wall = CGSize(width: WallPen.width, height: 2.5)
    private static let door = CGRect(x: 4.8 - 0.45 - 0.9, y: 0, width: 0.9, height: 2.1)
    private static let handle: CGFloat = 1.05
    private static let tape: CGFloat = 36

    var body: some View {
        VStack(spacing: 0) {
            Canvas { context, size in drawWall(context, size: size) }
                .aspectRatio(Self.wall.width / Self.wall.height, contentMode: .fit)
                .overlay { GeometryReader { proxy in words(scale: proxy.size.width / 393) } }
            Canvas { context, size in WallPen.tape(context, size: size) }
                .frame(height: Self.tape)
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("welcome.wall") + ": " + SiteMeasurement.metres(10_110) + " " + DocumentPDF.unitText(.squareMetre))
    }

    private func words(scale: CGFloat) -> some View {
        let number = Text(verbatim: SiteMeasurement.metres(10_110)).font(.appFixed(84 * scale, .light))
        let unit = Text(verbatim: "\u{00A0}" + DocumentPDF.unitText(.squareMetre)).font(.appFixed(34 * scale))
        return VStack(alignment: .leading, spacing: 12 * scale) {
            Text(T("welcome.wall")).font(.appFixed(17 * scale)).lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: 250 * scale, alignment: .leading)
            (number + unit).fixedSize().offset(x: -3 * scale)
        }
        .foregroundStyle(Palette.onLime)
        .padding(.leading, 20 * scale)
        .padding(.top, 14 * scale)
    }

    private func drawWall(_ context: GraphicsContext, size: CGSize) {
        let metre = size.width / Self.wall.width
        WallPen.tiles(context, size: size)
        let door = CGRect(x: Self.door.minX * metre, y: size.height - Self.door.height * metre,
                          width: Self.door.width * metre, height: Self.door.height * metre)
        context.fill(Path(door), with: .color(Palette.canvas))
        var leaf = Path()
        leaf.move(to: CGPoint(x: door.minX + 6, y: door.maxY))
        leaf.addLine(to: CGPoint(x: door.minX + 6, y: door.minY + 6))
        leaf.addLine(to: CGPoint(x: door.maxX - 6, y: door.minY + 6))
        leaf.addLine(to: CGPoint(x: door.maxX - 6, y: door.maxY))
        context.stroke(leaf, with: .color(Palette.tick), lineWidth: 1.2)
        let y = size.height - Self.handle * metre
        context.fill(Path(roundedRect: CGRect(x: door.minX + 13, y: y - 1.3, width: 15, height: 2.6), cornerRadius: 1.3), with: .color(Palette.ink))
        context.fill(Path(ellipseIn: CGRect(x: door.minX + 11, y: y - 3.4, width: 6.8, height: 6.8)), with: .color(Palette.ink))
    }
}
