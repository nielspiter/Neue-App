import SwiftUI
import PhotoCore

/// Begrüßung: eine Skriptseite, auf der sich der erste Streifen gerade ablöst.
struct WelcomePage: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var peeled: CGFloat = 0

    static let seenKey = "welcome.seen"

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            let height = isLarge ? 180 : min(400, geo.size.height * 0.54)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    picture(height: height)
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("sample.label")).font(.footnote).foregroundStyle(Palette.muted)
                        PageTitle(T("welcome.title"), size: 38)
                        Text(T("welcome.body")).foregroundStyle(Palette.ink)
                        Text(T("disclaimer.short")).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Palette.margin)
                    .padding(.top, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .topCover()
        .bottomArea { Button(CoreText.current("common.continue"), action: onContinue).buttonStyle(.ink) }
        .bogenHintergrund()
        .task {
            guard !reduceMotion else { peeled = 0.5; return }
            try? await Task.sleep(for: .milliseconds(500))
            withAnimation(.easeInOut(duration: 0.9)) { peeled = 0.5 }
        }
    }

    /// Der obere Teil der Seite; die Zeilen stehen gerade und ganz da.
    @ViewBuilder
    private func picture(height: CGFloat) -> some View {
        if let first = SampleDeck.places("diabetes").first {
            PageWindow(page: SampleDeck.ref("diabetes"), marks: SampleDeck.marks("diabetes", peeled: [0: peeled]), place: first, target: height,
                       zoom: isLarge ? 1.5 : 1.15)
                .pageEdges()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("sample.a11y"))
                .accessibilityAddTraits(.isImage)
        }
    }
}
