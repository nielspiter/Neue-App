import SwiftUI

/// Begrüßung: Zeichen und Name, ein Versprechen, ein Satz – und darunter groß das Ergebnis: der eigene Brief mit Stempel.
/// Der Brief füllt den Platz bis zum Knopf; bei großer Schrift rollt die Seite.
struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            ReturnMark().fill(Palette.accent).frame(width: 26, height: 25).accessibilityHidden(true)
                            Text("Restitu").font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent)
                        }
                        .padding(.bottom, 8)
                        Text(T("q.welcome.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("q.welcome.sub")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    SheetOnDesk(parts: SampleLetter.parts(), paidOn: .now, isSample: true)
                        .frame(minHeight: 320, maxHeight: .infinity)
                        .padding(.top, 24)
                        .accessibilityIdentifier("welcomeExample")
                }
                .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .topLeading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            MainButton(title: T("welcome.start"), action: onStart)
                .accessibilityIdentifier("welcomeStart")
                .padding(.horizontal, 20).padding(.vertical, 12)
                .background(Palette.paper)
        }
        .background(Palette.paper.ignoresSafeArea())
        .statusBarShield(Palette.paper)
    }
}
