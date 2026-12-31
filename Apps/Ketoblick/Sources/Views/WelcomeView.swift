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
        Group {
            if isLarge { largePage } else { page }
        }
        .pageGround()
    }

    private var page: some View {
        GeometryReader { screen in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // So hoch, dass der Satz zum Datenschutz auf üblichen Geräten ganz über dem Knopf endet.
                    box(height: min(max(screen.size.height - 470, 230), 404))
                        .padding(.top, 6)
                    sample.padding(.top, 16)
                    PageTitle(T("welcome.title")).padding(.top, 14)
                    bodyText.padding(.top, 10)
                    privacy.padding(.top, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Metric.margin)
                .padding(.bottom, 24)
            }
            .bottomActions(isFixed: true) { button }
        }
    }

    /// Größte Schrift: Der Knopf steht fest, darüber rollt der Rest; im ersten Bild stehen nur ganze Absätze.
    private var largePage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                Group {
                    box(height: 230).padding(.top, 6)
                    PageTitle(T("welcome.title")).padding(.top, 14).dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    sample.padding(.top, 14)
                    bodyText.padding(.top, 14)
                    privacy.padding(.top, 16).padding(.bottom, 16)
                }
                .padding(.horizontal, Metric.margin)
            }
            button
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.horizontal, Metric.margin)
                .padding(.top, 10)
                .padding(.bottom, 14)
        }
    }

    private var sample: some View { paragraph(T("welcome.sample"), .footnote, Tone.mute) }
    private var bodyText: some View { paragraph(T("welcome.body"), .body, Tone.text) }
    private var privacy: some View { paragraph(T("welcome.privacy"), .footnote, Tone.mute) }

    private func paragraph(_ text: String, _ font: Font, _ color: Color) -> some View {
        Text(text).font(font).foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var button: some View {
        Button(T("welcome.next"), action: onContinue).buttonStyle(MainButtonStyle())
    }

    private func box(height: CGFloat) -> some View {
        LunchBox(tiles: Self.tiles, budget: 30) { tile, size in
            // In einem niedrigen Fach stehen Gramm und Name nebeneinander, damit beides ganz zu lesen ist.
            let isLow = size.height < 76
            // In einem sehr schmalen Fach bleibt sonst neben dem Rand kein Platz für die Schrift; unten hält sie Abstand zur Rundung.
            let isNarrow = size.width < 40
            let layout = isLow ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 5)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            TileCaption(padding: isNarrow ? 3 : isLow ? 9 : 12) {
                layout {
                    Text(T("unit.g", tile.net.whole)).font(.body.weight(.semibold))
                    Text(tile.name).font(.footnote)
                }
                .padding(.bottom, isNarrow ? 9 : 0)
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
