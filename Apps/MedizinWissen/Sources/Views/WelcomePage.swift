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
            let height = isLarge ? 210 : min(440, geo.size.height * 0.54)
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
                    .padding(.top, 4)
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

    /// Die obere Hälfte der Seite, etwas größer als der Bildschirm und leicht gedreht.
    private func picture(height: CGFloat) -> some View {
        GeometryReader { geo in
            let width = geo.size.width * 1.5
            PageLoader(page: SampleDeck.ref("diabetes")) { image in
                ScriptPage(image: image, marks: SampleDeck.marks("diabetes", peeled: [0: peeled]), width: width)
                    .rotationEffect(.degrees(-2.4), anchor: .topLeading)
                    .offset(x: -width * 0.055, y: 14)
            }
            .frame(width: geo.size.width, height: height, alignment: .topLeading)
            .clipped()
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom).frame(height: height * 0.3)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("sample.a11y"))
        .accessibilityAddTraits(.isImage)
    }
}
