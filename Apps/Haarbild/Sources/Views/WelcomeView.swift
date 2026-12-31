import SwiftUI
import PhotoCore

enum Welcome {
    /// Merkt sich, dass die Begrüßung schon zu sehen war.
    static let seenKey = "haarbild.welcomed"
}

/// Einstieg: zwei Fotos derselben Stelle, eine Naht. Danach folgt der Fragebogen.
struct WelcomeView: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            let top = geo.safeAreaInsets.top
            let total = geo.size.height + top + geo.safeAreaInsets.bottom
            // Kleines iPhone: Das Bild ist flacher, damit der Text darunter ganz zu sehen ist.
            let isShort = total < 700
            let share: CGFloat = isLarge ? (isShort ? 0.34 : 0.4) : (isShort ? 0.46 : 0.56)
            VStack(spacing: 0) {
                GeometryReader { inner in
                    ScrollView {
                        PageStack(fold: inner.size.height + top, maxGap: .greatestFiniteMagnitude) {
                            picture(top: top).frame(height: min(500, total * share))
                            ExampleNote()
                            Text(T("welcome.title")).headline()
                                .padding(.horizontal, Ink.margin)
                                .padding(.top, 12)
                            Text(T("welcome.text")).font(.body).foregroundStyle(Ink.text)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, Ink.margin)
                                .padding(.top, 10)
                            if isLarge { note.padding(.horizontal, Ink.margin).padding(.top, 20) }
                            Color.clear.frame(height: 20)
                        }
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .ignoresSafeArea(edges: .top)
                }
                // Der Knopf steht immer fest; größte Schrift: Der Hinweis rollt mit dem Text.
                VStack(alignment: .leading, spacing: 10) {
                    if !isLarge { note }
                    button
                }
                .padding(.horizontal, Ink.margin)
                .padding(.top, 6)
                .padding(.bottom, 10)
            }
        }
        .background(Ink.page.ignoresSafeArea())
        .statusBarHidden()
    }

    private func picture(top: CGFloat) -> some View {
        SeamImage(before: DemoArt.hair(zone: .crown, step: 0), after: DemoArt.hair(zone: .crown, step: 2),
                  crop: HairZone.crown.wide, shade: top + 110)
            .overlay(alignment: .top) {
                HStack(spacing: 0) {
                    PhotoLabel(text: T("timeline.before")).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, Ink.margin)
                    PhotoLabel(text: T("tab.today")).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 16)
                }
                .padding(.top, top + 5)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("welcome.a11y"))
    }

    private var note: some View {
        Text(T("welcome.note")).font(.footnote).foregroundStyle(Ink.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var button: some View {
        Button(CoreText.current("common.continue"), action: onContinue)
            .buttonStyle(InkButton())
            .accessibilityIdentifier("welcome.continue")
    }
}

/// Kennzeichnet mit KI erzeugte Bilder, überall gleich: rechts unter dem Bild, derselbe Satz.
struct ExampleNote: View {
    var body: some View {
        Text(T("q.examples")).font(.footnote).foregroundStyle(Ink.muted)
            .multilineTextAlignment(.trailing)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 8)
    }
}

/// Derselbe Hinweis auf Seiten, die sonst eigene Fotos zeigen: nur, solange dort Beispieldaten liegen (Test-Builds).
struct SampleNote: View {
    var body: some View {
        if ScreenshotSupport.showsSamples { ExampleNote() }
    }
}
