import SwiftUI
import PhotoCore

/// Erste Seite der App: der Winkel zwischen dem Mond von heute und der eigenen Geburt, darunter, was daraus wird.
struct WelcomeView: View {
    let onNext: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Vor dem Fragebogen, solange der Einstieg nicht begonnen hat; nach „Alle Daten löschen“ wieder.
    static func isShown(stage: Int, isDone: Bool) -> Bool { stage == 0 && !isDone }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                WelcomeDome().padding(.top, big ? 8 : 24)
                VStack(alignment: .leading, spacing: 0) {
                    Headline(text: T("welcome.title"))
                    Text(T("welcome.text")).font(InkFont.text(17)).foregroundStyle(Ink.ink).padding(.top, 16)
                    Text(T("welcome.mirror")).font(InkFont.text(17)).foregroundStyle(Ink.ink).padding(.top, 12)
                    Text(T("welcome.local")).font(InkFont.text(15)).foregroundStyle(Ink.mute).padding(.top, 14)
                    // Bei großer Schrift rollt der Knopf mit.
                    if big { button.padding(.top, 24) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Ink.gutter)
                .padding(.top, big ? 24 : 40)
            }
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !big { button.padding(.horizontal, Ink.gutter).padding(.vertical, 10).background(Ink.sheet.ignoresSafeArea()) }
        }
        .background(Ink.sheet.ignoresSafeArea())
        .coversStatusBar()
        .dynamicTypeSize(...InkFont.largest)
    }

    private var button: some View {
        InkButton(title: T("welcome.next")) {
            Haptics.tap()
            onNext()
        }
    }
}
