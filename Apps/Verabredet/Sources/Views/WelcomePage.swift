import SwiftUI
import PhotoCore

/// Erste Seite der App, vor den Fragen: wie sie heißt, was sie tut und dass noch alles Beispiele sind. Ein Bild, ein Satz, ein Knopf.
struct WelcomePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    private var big: Bool { typeSize.isAccessibilitySize }
    private var guest: Seat { SampleContent.people.first.map { Seat.person($0) } ?? .nobody }

    /// Bei sehr großer Schrift und auf kleinen Geräten flacher: Der Name der App steht auf der ersten Seite.
    private var pictureHeight: CGFloat { min(424, Typo.screenHeight * (big ? 0.3 : 0.5)) }
    /// Die Kreise enden unter den Füßen von Stuhl und Tisch.
    private var circle: CGFloat { big ? 120 : min(120, pictureHeight * 0.28) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BleedPicture(motif: .cafe, light: .day, left: guest, right: .me, state: .free,
                                 // Im flachen Rahmen der ganze Tisch mit Lampe, nicht der hohe Ausschnitt: Der schnitte sie oben ab.
                                 crop: big ? .wide : .tall,
                                 height: pictureHeight, circle: circle, spoken: false, over: big ? 0.58 : 0.5)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Txt(T("welcome.kicker"), .note, Palette.accent, weight: .semibold).padding(.top, 16)
                        Txt(T("welcome.title"), .hero).padding(.top, 6).accessibilityAddTraits(.isHeader)
                        Txt(T("welcome.lead"), .lead).padding(.top, 10)
                        if big { VStack(alignment: .leading, spacing: 14) { foot }.padding(.top, 34) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Palette.margin)
                }
                .padding(.bottom, 20)
            }
            .scrollForScreenshots()
            .ignoresSafeArea(.container, edges: .top)
            .modifier(ClearPictureTop())
            .clearHomeBar(big)
            if !big { BottomArea(line: false) { foot } }
        }
        .paperBackground()
    }

    @ViewBuilder
    private var foot: some View {
        Pill(C("common.continue")) {
            Haptics.tap()
            onContinue()
        }
        .accessibilityIdentifier("welcomeContinue")
        FootLine(text: T("welcome.foot"), centered: !big)
    }
}

/// Zeigt vor dem Fragebogen des Kerns einmal die eigene erste Seite. Danach nie wieder, außer nach „Begrüßung neu starten“ oder
/// „Alle Daten löschen“.
struct WelcomeGate<Content: View>: View {
    /// Stand des Einstiegs im Kern: 0 = Fragen.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage(Prefs.welcomeKey) private var seen = false
    private let content: Content

    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        if Welcome.shows(stage: stage, seen: seen, shotQuestion: UserDefaults.standard.integer(forKey: "shotQuestion")) {
            WelcomePage { Welcome.finish() }
        } else {
            content
        }
    }
}
