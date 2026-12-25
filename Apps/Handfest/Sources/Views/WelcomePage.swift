import SwiftUI
import PhotoCore

/// Die erste Seite: der Raum mit der gemessenen Wand und was daraus wird. Versprochen wird nur, was die App kann: Maße
/// eintippen, sie rechnet. Danach beginnt der Fragebogen des Kerns.
struct WelcomePage: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Anteil am Fortschrittsbalken; der Fragebogen danach beginnt bei einem Drittel.
    private static let progress: CGFloat = 0.25

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ViewThatFits(in: .vertical) {
            content
            ScrollView { content }.scrollBounceBehavior(.basedOnSize)
        }
        .ignoresSafeArea(edges: .top)
        .coversStatusBar()
        .overlay(alignment: .top) { if !isLarge { bar } }
        .safeAreaInset(edge: .bottom, spacing: 0) { if !isLarge { button.padding(.bottom, 16) } }
        .background(Palette.canvas.ignoresSafeArea())
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Der Raum füllt, was die Texte übrig lassen.
            RoomPicture().frame(minHeight: 250, idealHeight: isLarge ? 320 : 250, maxHeight: isLarge ? 320 : .infinity)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("welcome.title"))
                    .font(.appSize(isLarge ? 34 : 46, .light, relativeTo: .largeTitle))
                    .tracking(-1)
                    .lineLimit(isLarge ? nil : 2)
                    .minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                Text(T("welcome.text"))
                    .font(.app(.body))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                Text(T("welcome.local"))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                if isLarge { button.padding(.vertical, 28) }
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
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
        .accessibilityHidden(true)
    }
}

/// Der Raum aus `quelle/raum.py`: Rückwand genau 4,80 × 2,50 m mit einer Tür, 10,11 m². Zahl und Skala sind echte Schrift
/// darüber. Alle Maße gelten für 393 Punkte Breite und wachsen mit dem Bild.
private struct RoomPicture: View {
    @Environment(\.colorScheme) private var scheme

    private static let size = CGSize(width: 393, height: 490)
    /// Linke Kante der Wand, Boden und Punkte je Meter im Bild.
    private static let wallX: CGFloat = 28.5
    private static let floor: CGFloat = 330
    private static let metre: CGFloat = 70

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.width / Self.size.width
            ZStack(alignment: .topLeading) {
                Image("raum").resizable()
                if scheme == .dark { Color.black.opacity(0.14) }
                fade(from: .top, length: 165 * scale)
                VStack { Spacer(minLength: 0); fade(from: .bottom, length: 96 * scale) }
                Canvas { context, _ in drawScale(context, scale: scale) }
                area(scale)
            }
            .frame(width: proxy.size.width, height: Self.size.height * scale)
            // Wird es eng, fehlt oben ein Stück Decke; Wand und Skala bleiben ganz.
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .bottom)
            .clipped()
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    private func fade(from edge: UnitPoint, length: CGFloat) -> some View {
        LinearGradient(stops: [.init(color: Palette.canvas, location: edge == .top ? 0.3 : 0.04), .init(color: Palette.canvas.opacity(0), location: 1)],
                       startPoint: edge, endPoint: edge == .top ? .bottom : .top)
            .frame(height: length)
    }

    private func area(_ scale: CGFloat) -> some View {
        let number = Text(verbatim: SiteMeasurement.metres(10_110)).font(.appFixed(58 * scale, .light))
        let unit = Text(verbatim: "\u{00A0}" + DocumentPDF.unitText(.squareMetre)).font(.appFixed(26 * scale))
        return (number + unit)
            .foregroundStyle(Palette.onLime)
            .fixedSize()
            .offset(x: 46 * scale, y: 165 * scale)
    }

    /// Ein Strich sind 10 cm, wie im Aufmaß.
    private func drawScale(_ context: GraphicsContext, scale: CGFloat) {
        let color = Palette.onLime.opacity(0.75)
        for index in 0...48 {
            let length: CGFloat = index % 10 == 0 ? 14 : (index % 5 == 0 ? 9 : 5)
            let x = (Self.wallX + CGFloat(index) * Self.metre / 10) * scale
            ScalePen.tick(context, x: x, y: (Self.floor + 5) * scale, length: length * scale, color: color)
        }
        for metre in 1...4 {
            let text = Text(verbatim: metre == 4 ? "4\u{00A0}m" : "\(metre)").font(.appFixed(13 * scale)).foregroundColor(Palette.onLime)
            context.draw(text, at: CGPoint(x: (Self.wallX + CGFloat(metre) * Self.metre) * scale, y: (Self.floor + 28) * scale), anchor: .center)
        }
    }
}
