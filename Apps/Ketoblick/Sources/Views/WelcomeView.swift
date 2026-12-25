import SwiftUI
import PhotoCore

/// Begrüßung: eine volle Dose und die eine Frage, die die App beantwortet.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Beispieltag mit einem Budget von 30 g: 11 + 9 + 4 + 3 = 27.
    private static var tiles: [BoxTile] {
        [
            BoxTile(id: "tofu", name: T("welcome.tofu"), net: 11, image: MealPhotos.sample("demo-tofu")),
            BoxTile(id: "salad", name: T("welcome.salad"), net: 9, image: MealPhotos.sample("demo-salat")),
            BoxTile(id: "chicken", name: T("welcome.chicken"), net: 4, image: MealPhotos.sample("demo-chicken")),
            BoxTile(id: "egg", name: T("welcome.egg"), net: 3, image: MealPhotos.sample("demo-ei"))
        ]
    }

    var body: some View {
        GeometryReader { screen in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // So hoch, dass der Satz zum Datenschutz auf üblichen Geräten ganz über dem Knopf endet.
                    box(height: isLarge ? 230 : min(max(screen.size.height - 470, 230), 404))
                        .padding(.top, 6)
                    Text(T("welcome.sample"))
                        .font(.footnote)
                        .foregroundStyle(Tone.mute)
                        .padding(.top, 16)
                    PageTitle(T("welcome.title")).padding(.top, 14)
                    Text(T("welcome.body")).padding(.top, 10)
                    if isLarge { button.padding(.top, 20) }
                    Text(T("welcome.privacy"))
                        .font(.footnote)
                        .foregroundStyle(Tone.mute)
                        .padding(.top, 16)
                }
                .font(.body)
                .foregroundStyle(Tone.text)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Metric.margin)
                .padding(.bottom, 24)
            }
            .bottomActions(isFixed: !isLarge) { button }
        }
        .pageGround()
    }

    private var button: some View {
        Button(T("welcome.next"), action: onContinue).buttonStyle(MainButtonStyle())
    }

    private func box(height: CGFloat) -> some View {
        LunchBox(tiles: Self.tiles, budget: 30) { tile, _ in
            TileCaption(padding: 12) {
                Text(T("unit.g", tile.net.whole)).font(.body.weight(.semibold))
                Text(tile.name).font(.footnote)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        } free: { _ in
            VStack(spacing: 0) {
                Text(T("unit.g", "3")).fontWeight(.semibold)
                Text(T("box.free.word"))
            }
            .font(.footnote)
            .foregroundStyle(Tone.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
        }
        .frame(height: height)
        // Beschriftung auf dem Bild bleibt klein; Titel und Text darunter wachsen voll mit.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("welcome.box.a11y"))
    }
}
