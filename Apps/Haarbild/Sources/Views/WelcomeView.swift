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
                        picture(top: top).frame(height: min(500, total * (isLarge ? 0.4 : 0.58)))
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
                        .padding(.top, 22)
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
        SeamImage(before: DemoArt.hair(zone: .crown, step: 1), after: DemoArt.hair(zone: .crown, step: 2), crop: HairZone.crown.wide)
            .overlay(alignment: .top) { PhotoShade(height: top + 110) }
            .overlay(alignment: .top) {
                HStack(spacing: 0) {
                    PhotoLabel(text: T("timeline.before")).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, Ink.margin)
                    PhotoLabel(text: T("tab.today")).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 16)
                }
                .padding(.top, top + 5)
            }
            .overlay(alignment: .bottomTrailing) { ExampleTag().padding(.trailing, Ink.margin).padding(.bottom, 14) }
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

/// Kennzeichnet mit KI erzeugte Bilder als Beispiel.
struct ExampleTag: View {
    var body: some View {
        Text(T("example"))
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Ink.glass, in: Capsule())
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
