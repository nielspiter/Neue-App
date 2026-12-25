import SwiftUI

/// Begrüßung: ein Versprechen, ein Satz und groß die Kehre der App: Die Verspätung geht hin, das Geld kommt zurück.
struct WelcomeView: View {
    let onStart: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 9) {
                    ReturnSymbol().stroke(Palette.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                        .frame(width: 28, height: 28).accessibilityHidden(true)
                    Text("Restitu").font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent)
                }
                .frame(minHeight: 44)
                .padding(.leading, -3)
                Text(T("q.welcome.title")).font(Typo.sentence(38, .semibold)).sentenceStyle()
                    .minimumScaleFactor(0.8)
                    .padding(.top, 14)
                    .accessibilityAddTraits(.isHeader)
                Text(T("q.welcome.sub")).font(Typo.text(17)).foregroundStyle(Palette.muted).lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
                example.padding(.top, big ? 28 : 48)
                if big { footer.padding(.top, 32) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .fixedFooter(shown: !big) { footer }
        .background(Palette.paper.ignoresSafeArea())
        .statusBarShield(Palette.paper)
    }

    private var example: some View {
        let amount = 400.0.money()
        let delay = T("welcome.lane.delay", LetterBuilder.duration(220))
        let m = big ? LaneMetrics.largeBleed : .welcome
        return VStack(alignment: .leading, spacing: 6) {
            Text(T("sample.note")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.subtle)
            if big { Text(delay).font(Typo.text(17)).foregroundStyle(Palette.ink) }
            ZStack(alignment: .topLeading) {
                ReturnLane(metrics: m, value: 1, head: Palette.accent)
                LaneInner(metrics: m) { BigNumber(text: amount, size: big ? 52 : 56) }
                if !big {
                    LaneCaption(text: delay, metrics: m)
                    LaneCaption(text: T("welcome.lane.account"), metrics: m, isBottom: true)
                }
            }
            if big { Text(T("welcome.lane.account")).font(Typo.text(17)).foregroundStyle(Palette.ink) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([T("sample.note"), delay, amount, T("welcome.lane.account")].joined(separator: ", "))
        .accessibilityIdentifier("welcomeExample")
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(T("welcome.scope")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            MainButton(title: T("welcome.start"), action: onStart)
                .accessibilityIdentifier("welcomeStart")
        }
    }
}
