import SwiftUI
import PhotoCore

/// Begrüßung: dieselben Zähne am Fenster und unter der Lampe. Das Blatt verrät den Unterschied.
struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    var body: some View {
        PhotoTopPage(isBehindClock: true) {
            SamplePair(top: .welcomeWindow, bottom: .welcomeLamp, topLabel: T("welcome.window"), bottomLabel: T("welcome.lamp"),
                       topHeight: 266, bottomHeight: 218, topAnchor: 0.6)
        } content: {
            VStack(alignment: .leading, spacing: 12) {
                TitleText(T("welcome.title"))
                Text(T("welcome.body")).font(.body).foregroundStyle(Smile.ink)
                Text(T("welcome.note")).font(.subheadline).foregroundStyle(Smile.mute)
                if typeSize.isAccessibilitySize { button.padding(.top, 8) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Smile.margin)
            .padding(.top, 26)
            .padding(.bottom, 24)
        }
        .bottomActions(isShown: !typeSize.isAccessibilitySize) { button }
    }

    private var button: some View {
        Button(T("welcome.go")) {
            Haptics.tap()
            onContinue()
        }
        .buttonStyle(PillStyle())
    }
}
