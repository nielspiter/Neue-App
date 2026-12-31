import SwiftUI
import PhotoCore

/// Erste Seite: ein Foto der Wand, um dessen Fleck gerade ein Kringel gezogen wird. Danach folgen die beiden Fragen.
struct WelcomePage: View {
    static let key = "wandklar.welcomed"

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void
    @State private var part: CGFloat = 0

    /// So weit ist der Finger am Ende der Bewegung: fast herum, aber noch auf der Wand.
    private static let drawn: CGFloat = 0.86

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                WholeBlocksScroll {
                    WallPicture(image: DemoPhoto.image("murento-ecke-3"), outline: DemoOutline.cornerToday, part: part, lineWidth: 4.5, showsFinger: true,
                                // Weniger nah heran als sonst: Das hohe Bild würde sonst weich.
                                zoom: 1.45,
                                // Flaches Bild: weniger Luft um den Kringel, sonst füllt das Foto die Breite nicht.
                                margin: isLarge ? 10 : 18)
                        .frame(height: max(170, geo.size.height * (isLarge ? 0.3 : 0.56)))
                    PageTitle(text: T("q.welcome.title")).padding(.horizontal, Style.gutter).padding(.top, 20)
                    paragraph(Text(T("welcome.body")).font(Style.text(17)).foregroundStyle(Style.ink)).padding(.top, 10)
                    paragraph(Text(T("q.welcome.foot")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute))
                        .padding(.top, 14)
                        .padding(.bottom, 20)
                }
            }
            Button(CoreText.current("common.continue"), action: onNext)
                .buttonStyle(.chalkPrimary)
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 10)
        }
        .statusBarShield()
        .wandBackground()
        .onAppear {
            if reduceMotion { part = Self.drawn } else { withAnimation(.easeInOut(duration: 1.6).delay(0.3)) { part = Self.drawn } }
        }
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    private func paragraph(_ text: Text) -> some View {
        text.fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Style.gutter)
            // Größer stünde neben Foto und festem Knopf kein ganzer Absatz mehr im ersten Bild.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}
