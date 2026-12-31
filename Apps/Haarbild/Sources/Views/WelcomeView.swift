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
            let total = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            // Kleines iPhone: Das Bild ist flacher, damit der Text darunter ganz zu sehen ist.
            let isShort = total < 700
            VStack(spacing: 0) {
                if isLarge { largePage(height: total * (isShort ? 0.3 : 0.36)) } else { page(height: min(460, total * (isShort ? 0.43 : 0.5))) }
                // Der Knopf steht immer fest; größte Schrift: Der Hinweis steht mit im Text.
                VStack(alignment: .leading, spacing: 10) {
                    if !isLarge { note }
                    // Nur so groß, dass für Text und Hinweis darüber Platz bleibt.
                    button.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                }
                .padding(.horizontal, Ink.margin)
                .padding(.top, 6)
                .padding(.bottom, 10)
            }
        }
        // Das Bild beginnt unter Uhr, Netz und Akku; dahinter liegt immer die Seitenfarbe.
        .inkPage()
    }

    private func page(height: CGFloat) -> some View {
        GeometryReader { inner in
            ScrollView {
                PageStack(fold: inner.size.height, maxGap: .greatestFiniteMagnitude) {
                    picture.frame(height: height)
                    ExampleNote()
                    title
                    text
                    Color.clear.frame(height: 20)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// Größte Schrift: Erklärtext und Hinweis stehen ganz im ersten Bild. Dafür gibt zuerst das Foto nach, dann die Schrift, aber nie unter
    /// die größte übliche Stufe. Reicht auch das nicht, rollt die Seite.
    private func largePage(height: CGFloat) -> some View {
        ViewThatFits(in: .vertical) {
            whole(height)
            whole(height).dynamicTypeSize(...DynamicTypeSize.accessibility3)
            whole(height).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            whole(height).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            whole(height).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            ScrollView { whole(height).dynamicTypeSize(...DynamicTypeSize.accessibility1) }
                .scrollBounceBehavior(.basedOnSize)
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func whole(_ height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            picture.frame(minHeight: 96, idealHeight: 96, maxHeight: height)
            ExampleNote()
            title
            text
            note.padding(.horizontal, Ink.margin).padding(.top, 12).padding(.bottom, 6)
        }
    }

    private var title: some View {
        Text(T("welcome.title")).headline()
            .padding(.horizontal, Ink.margin)
            .padding(.top, 12)
    }

    private var text: some View {
        Text(T("welcome.text")).font(.body).foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Ink.margin)
            .padding(.top, 10)
    }

    private var picture: some View {
        SeamImage(before: DemoArt.hair(zone: .crown, step: 0), after: DemoArt.hair(zone: .crown, step: 2),
                  crop: HairZone.crown.wide, shade: 96)
            .overlay(alignment: .top) {
                HStack(spacing: 0) {
                    PhotoLabel(text: T("timeline.before")).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, Ink.margin)
                    PhotoLabel(text: T("tab.today")).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 16)
                }
                .padding(.top, 14)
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
        if ScreenshotSupport.showsSamples { ExampleNote().dynamicTypeSize(...DynamicTypeSize.xxLarge) }
    }
}
