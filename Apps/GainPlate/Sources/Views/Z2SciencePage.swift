import SwiftUI

/// GP-0134 (Inventar Nr. 43): Seite „So rechnet GainPlate“ (nur Stufe 2). Kurze Karten je Thema, eine Karte mit den
/// Grenzen der App und ein Weg zu „Quellen und Methoden“. Scrollt bei großer Schrift, Tippflächen mindestens 44 pt.
struct Z2SciencePage: View {
    @Environment(PlanStore.self) private var planStore
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let numbers: Bool = Z2Science.showsNumbers(GateState.current(plan: planStore.plan))
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("ns.help3.science.intro"))
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(Z2Science.topics(showsNumbers: numbers)) { topic in
                    card(topic, numbers: numbers)
                }
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Label(T("z2.science.limits.title"), systemImage: "info.circle")
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("ns.help3.science.limits"))
                        .font(.body)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                NavigationLink {
                    SourcesMethodsView()
                } label: {
                    HStack {
                        Text(T("z2.science.sources"))
                            .font(.body.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: style.spacing.s)
                        Image(systemName: "chevron.right")
                            .accessibilityHidden(true)
                    }
                    .foregroundColor(style.primaryText.color)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .surfaceCard()
            }
            .padding(style.spacing.m)
        }
        .background(style.background.color.ignoresSafeArea())
        .navigationTitle(T("z2.science.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func card(_ topic: Z2Science.Topic, numbers: Bool) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Label(T(Z2Science.titleKey(topic)), systemImage: Z2Science.symbol(topic))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(T(Z2Science.textKey(topic, showsNumbers: numbers)))
                .font(.body)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if let source = Z2Science.source(topic, showsNumbers: numbers) {
                Text(source)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(T("z2.science.source.a11y", source))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
