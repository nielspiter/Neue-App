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
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        picture(top: top).frame(height: min(500, total * (isLarge ? 0.4 : 0.56)))
                        ExampleNote()
                        VStack(alignment: .leading, spacing: 0) {
                            Text(T("welcome.title")).headline()
                            Text(T("welcome.text")).font(.body).foregroundStyle(Ink.text)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 10)
                            if isLarge {
                                note.padding(.top, 20)
                                button.padding(.top, 20)
                            }
                        }
                        .padding(.horizontal, Ink.margin)
                        .padding(.top, 12)
                        .padding(.bottom, 20)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
                .ignoresSafeArea(edges: .top)
                if !isLarge {
                    VStack(alignment: .leading, spacing: 10) {
                        note
                        button
                    }
                    .padding(.horizontal, Ink.margin)
                    .padding(.top, 6)
                    .padding(.bottom, 10)
                }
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
