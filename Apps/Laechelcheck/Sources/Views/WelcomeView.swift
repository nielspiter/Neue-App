import SwiftUI
import PhotoCore

/// Begrüßung: dieselben Zähne am Fenster und unter der Lampe. Das Blatt verrät den Unterschied.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    var body: some View {
        GeometryReader { geo in
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile): flachere Fotos, damit der Text ganz über dem Knopf steht.
            if geo.size.height < 700 { shortPage } else { page }
        }
    }

    private func photo(_ height: CGFloat) -> some View {
        SamplePair(top: .welcomeWindow, bottom: .welcomeLamp, topLabel: T("welcome.window"), bottomLabel: T("welcome.lamp"),
                   topHeight: height, bottomHeight: height)
    }

    private var page: some View {
        PhotoTopPage {
            photo(212)
        } content: {
            VStack(alignment: .leading, spacing: 12) {
                TitleText(T("welcome.title"))
                Text(T("welcome.body")).font(.body).foregroundStyle(Smile.ink)
                Text(T("welcome.note")).font(.subheadline).foregroundStyle(Smile.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Smile.margin)
            .padding(.top, 26)
            .padding(.bottom, 24)
        }
        .bottomActions { button }
    }

    private var shortPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                photo(typeSize.isAccessibilitySize ? 104 : 144)
                TitleText(T("welcome.title")).padding(.horizontal, Smile.margin).padding(.top, 22)
                Text(T("welcome.body")).font(.body).foregroundStyle(Smile.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Smile.margin).padding(.top, 12)
                Text(T("welcome.note")).font(.subheadline).foregroundStyle(Smile.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Smile.margin).padding(.top, 12)
            }
            .sharpTopEdge()
            button.padding(.horizontal, Smile.margin).padding(.top, 10).padding(.bottom, 12)
        }
        .overlay(alignment: .top) { StatusCover() }
        .background(Smile.page.ignoresSafeArea())
    }

    /// Steht immer fest unten; in größter Schrift nur so groß, dass für den Text darüber Platz bleibt.
    private var button: some View {
        Button(T("welcome.go")) {
            Haptics.tap()
            onContinue()
        }
        .buttonStyle(PillStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}
