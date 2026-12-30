import SwiftUI

/// Begrüßung: groß das Band der App (die Verspätung geht hin, das Geld kommt zurück), darunter ein Versprechen und ein Knopf.
struct WelcomeView: View {
    let onStart: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    ReturnSymbol().stroke(Palette.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                        .frame(width: 26, height: 26).accessibilityHidden(true)
                    Text("Restitu").font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent)
                }
                .frame(minHeight: 44)
                .padding(.leading, -3)
                example.padding(.top, big ? 12 : 28)
                Text(T("q.welcome.title")).font(Typo.text(36, .semibold, .largeTitle)).tracking(-0.7).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, big ? 28 : 48)
                    .accessibilityAddTraits(.isHeader)
                Text(T("q.welcome.sub")).font(Typo.text(17)).foregroundStyle(Palette.ink).lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                Text(T("welcome.scope")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                Text(T("privacy.line")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                    .accessibilityIdentifier("welcomePrivacy")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, BandMetrics.edge)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Ein kurzes Wort: Der Knopf bleibt auch bei größter Schrift fest und immer erreichbar.
        .fixedFooter { start }
        .background(Palette.paper.ignoresSafeArea())
        .statusBarShield(Palette.paper)
    }

    private var example: some View {
        let amount = 400.0.money()
        let delay = T("welcome.lane.delay", LetterBuilder.duration(220))
        return VStack(alignment: .leading, spacing: 14) {
            BandView(metrics: .large, look: .whole, backText: delay, backSize: 17, amount: amount, run: 0.8)
                .padding(.horizontal, -BandMetrics.edge)
            Text(T("welcome.sample")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([T("welcome.sample"), delay, amount].joined(separator: ", "))
        .accessibilityIdentifier("welcomeExample")
    }

    private var start: some View {
        MainButton(title: T("welcome.start"), action: onStart).accessibilityIdentifier("welcomeStart")
    }
}
