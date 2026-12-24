import SwiftUI
import PhotoCore

/// Begrüßung vor dem Fragebogen: das Bücherregal (Markenzeichen) füllt sich einmal von links. Eigene Seite, weil die
/// Erklärseite des Kerns nur ein Symbol zeigen kann (Wunsch an den Kern in APP.md).
struct WelcomeView: View {
    static let seenKey = "bibel.welcomed"
    /// Schlüssel des Kerns für den Stand des Einstiegs (0 = Fragebogen, 1 = erster Plan, 2 = App).
    static let stageKey = "core.stage"

    let onContinue: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sweep = 0.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("q.welcome.title"))
                    .font(AppFont.pageTitle)
                    .titleSize()
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 48)
                Text(T("q.welcome.sub"))
                    .font(AppFont.text(17))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                BookShelf(read: [], current: nil, height: 140, sweep: sweep)
                    .accessibilityHidden(true)
                    .padding(.top, 32)
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(["q.welcome.b1", "q.welcome.b2", "q.welcome.b3"], id: \.self) { key in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Palette.accent)
                                .accessibilityHidden(true)
                            Text(T(key)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.top, 32)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .statusBarCover()
        .bottomAction {
            Button {
                Haptics.tap()
                onContinue()
            } label: {
                Text(CoreText.current("common.continue")).frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.ink)
        }
        .paperBackground()
        .onAppear {
            guard sweep == 0 else { return }
            if reduceMotion { sweep = 1 } else { withAnimation(.easeOut(duration: 0.8)) { sweep = 1 } }
        }
    }
}
