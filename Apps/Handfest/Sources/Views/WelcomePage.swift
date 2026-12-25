import SwiftUI
import PhotoCore

/// Die erste Seite: die gemessene Wand, maßstäblich über die ganze Breite, und der Betrag, der daraus wird. Versprochen wird nur,
/// was die App kann: Maße eintippen, sie rechnet. Danach beginnt der Fragebogen des Kerns.
struct WelcomePage: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Anteil am Fortschrittsbalken; der Fragebogen danach beginnt bei einem Drittel.
    private static let progress: CGFloat = 0.25

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ViewThatFits(in: .vertical) {
            content.frame(maxHeight: .infinity, alignment: .top)
            ScrollView { content }.scrollBounceBehavior(.basedOnSize)
        }
        .overlay(alignment: .top) { if !isLarge { bar } }
        .coversStatusBar()
        .safeAreaInset(edge: .bottom, spacing: 0) { if !isLarge { button.padding(.vertical, 16).background(Palette.canvas) } }
        .background(Palette.canvas.ignoresSafeArea())
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            WallPicture().padding(.top, isLarge ? 16 : 53)
            VStack(alignment: .leading, spacing: 0) {
                WallPrice().padding(.top, 14)
                Text(T("welcome.title"))
                    .font(isLarge ? .appFixed(50, .light) : .appSize(46, .light, relativeTo: .largeTitle))
                    .tracking(-1)
                    .lineLimit(isLarge ? nil : 2)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 36)
                Text(T("welcome.text"))
                    .font(.app(.body))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                Text(T("welcome.local"))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                if isLarge { button.padding(.vertical, 28) }
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var button: some View {
        Button {
            Haptics.tap()
            onContinue()
        } label: { Text(coreText("common.continue")) }
            .buttonStyle(InkPillStyle())
            .padding(.horizontal, isLarge ? 0 : 20)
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

/// Die Wand 4,80 × 2,50 m mit einer Tür von 0,90 × 2,10 m, 0,45 m vor dem rechten Rand; darunter das Maßband, ein Strich je 10 cm.
/// Alles ist aus der Breite gerechnet: Sie ist genau 4,80 m.
private struct WallPicture: View {
    private static let wall = CGSize(width: 4.8, height: 2.5)
    private static let door = CGRect(x: 4.8 - 0.45 - 0.9, y: 0, width: 0.9, height: 2.1)
    private static let handle: CGFloat = 1.05
    private static let tape: CGFloat = 36

    var body: some View {
        VStack(spacing: 0) {
            Canvas { context, size in drawWall(context, size: size) }
                .aspectRatio(Self.wall.width / Self.wall.height, contentMode: .fit)
                .overlay { GeometryReader { proxy in words(scale: proxy.size.width / 393) } }
            Canvas { context, size in drawTape(context, size: size) }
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
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.lime))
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

    private func drawTape(_ context: GraphicsContext, size: CGSize) {
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band))
        let metre = size.width / Self.wall.width
        for index in 1..<48 {
            let length: CGFloat = index % 10 == 0 ? 14 : (index % 5 == 0 ? 9 : 5)
            ScalePen.tick(context, x: CGFloat(index) * metre / 10, y: 0, length: length, color: Palette.muted)
        }
        for number in 1...4 {
            let text = Text(verbatim: number == 4 ? "4\u{00A0}m" : "\(number)").font(.appFixed(13)).foregroundColor(Palette.ink)
            context.draw(text, at: CGPoint(x: CGFloat(number) * metre, y: 25), anchor: .center)
        }
    }
}
