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
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    WallPicture(image: DemoPhoto.image("murento-ecke-3"), outline: DemoOutline.cornerToday, part: part, lineWidth: 4.5, showsFinger: true,
                                // Weniger nah heran als sonst: Das hohe Bild würde sonst weich.
                                zoom: 1.45)
                        .frame(height: max(170, geo.size.height * (typeSize.isAccessibilitySize ? 0.3 : 0.56)))
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle(text: T("q.welcome.title"))
                        Text(T("welcome.body")).font(Style.text(17)).foregroundStyle(Style.ink).padding(.top, 10)
                        Text(T("q.welcome.foot")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute).padding(.top, 14)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .statusBarShield()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(CoreText.current("common.continue"), action: onNext)
                .buttonStyle(.chalkPrimary)
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 10)
                .background(Style.paper)
        }
        .wandBackground()
        .onAppear {
            if reduceMotion { part = Self.drawn } else { withAnimation(.easeInOut(duration: 1.6).delay(0.3)) { part = Self.drawn } }
        }
    }
}
