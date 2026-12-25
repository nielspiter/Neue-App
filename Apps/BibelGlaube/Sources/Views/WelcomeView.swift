import SwiftUI
import PhotoCore

/// Begrüßung vor dem Fragebogen: das aufgeschlagene Buch (Markenzeichen) groß, ein Satz, ein Knopf. Eigene Seite, weil die Erklärseite des
/// Kerns nur ein Symbol zeigen kann (Wunsch an den Kern in APP.md).
struct WelcomeView: View {
    static let seenKey = "bibel.welcomed"
    /// Schlüssel des Kerns für den Stand des Einstiegs (0 = Fragebogen, 1 = erster Plan, 2 = App).
    static let stageKey = "core.stage"

    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 40
    @ScaledMetric(relativeTo: .body) private var subSize: CGFloat = 19
    /// Platz für Titel und Satz unter dem Bild.
    @ScaledMetric(relativeTo: .body) private var textRoom: CGFloat = 166

    private var isLargeType: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if !isLargeType { picture(width: geo.size.width, room: geo.size.height - textRoom) }
                    words.padding(.top, isLargeType ? 24 : 12)
                    if isLargeType {
                        continueButton
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                            .padding(.top, 24)
                        picture(width: geo.size.width, room: .infinity).padding(.top, 60)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .scrollEdges()
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .bottomAction(isFixed: !isLargeType) { continueButton }
        .paperBackground()
    }

    private func picture(width: CGFloat, room: CGFloat) -> some View {
        RisingScene(name: BookImage.scene("einstieg"), size: CGSize(width: 393, height: 562), width: width, room: room, lift: 39)
            .padding(.horizontal, -24)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("q.welcome.title"))
                .font(.system(size: min(titleSize, 52), weight: .bold))
                .tracking(-1.2)
                .foregroundStyle(Palette.ink)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Text(T("q.welcome.sub"))
                .font(.system(size: subSize))
                .foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var continueButton: some View {
        Button {
            Haptics.tap()
            onContinue()
        } label: {
            Text(CoreText.current("common.continue")).frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.ink)
    }
}
