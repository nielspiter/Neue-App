import SwiftUI
import PhotoCore

/// Begrüßung vor dem Fragebogen: das aufgeschlagene Buch (Markenzeichen), bis Psalm 23 gelesen, wird einmal golden. Eigene Seite, weil die
/// Erklärseite des Kerns nur ein Symbol zeigen kann (Wunsch an den Kern in APP.md).
struct WelcomeView: View {
    static let seenKey = "bibel.welcomed"
    /// Schlüssel des Kerns für den Stand des Einstiegs (0 = Fragebogen, 1 = erster Plan, 2 = App).
    static let stageKey = "core.stage"

    let onContinue: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var sweep = 0.0

    private var isLargeType: Bool { typeSize.isAccessibilitySize }

    private static let place = ChapterRef(book: "PSA", chapter: 23)
    /// Zum Zeigen: Anfang der Bibel bis Psalm 22 gelesen, dazu ein Evangelium.
    private static let example: Set<ChapterRef> = {
        let start = Bible.allChapters.prefix { $0 != ChapterRef(book: "PSA", chapter: 23) }
        return Set(start).union(Bible.chapters(of: "MRK"))
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                OpenBook(read: Self.example, leaves: [BookLeaf(ref: Self.place)], place: Self.place, height: isLargeType ? 170 : 250,
                         bodyHeight: isLargeType ? 110 : 170, top: 8, ribbonLabel: Self.place.label, sweep: sweep)
                    .accessibilityHidden(true)
                    .padding(.top, isLargeType ? 24 : 72)
                Text(T("q.welcome.title"))
                    .font(.largeTitle.weight(.bold))
                    .titleSize()
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, isLargeType ? 20 : 40)
                Text(T("q.welcome.sub"))
                    .font(AppFont.text(17))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
                if isLargeType {
                    continueButton
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .padding(.top, 24)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .statusBarCover()
        .bottomAction(isFixed: !isLargeType) { continueButton }
        .paperBackground()
        .onAppear {
            guard sweep == 0 else { return }
            if reduceMotion { sweep = 1 } else { withAnimation(.easeInOut(duration: 1.4)) { sweep = 1 } }
        }
    }

    private var continueButton: some View {
        Button {
            Haptics.tap()
            onContinue()
        } label: {
            Text(CoreText.current("common.continue")).frame(maxWidth: .infinity, minHeight: 54)
        }
        .buttonStyle(.ink)
    }
}
