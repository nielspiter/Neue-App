import SwiftUI
import PhotoCore

/// Erste Seite der App: die Frage, um die es geht, und ein echtes Beispiel im Leuchtstift. Liegt vor den Fragen des Kerns.
struct IntroView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void

    nonisolated static let storageKey = "zutatenklar.intro"
    /// Nur vor der ersten Frage und nur, solange der Einstieg nicht gesehen wurde.
    nonisolated static func isDue(stage: Int, seen: Bool) -> Bool { stage == 0 && !seen }

    /// Das Beispiel gilt für Halal in üblicher Auslegung und kommt aus derselben Rechnung wie jedes Ergebnis.
    static let exampleProfile = DietProfile(diets: [.halal], strictness: .normal)

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("intro.title")).font(.system(size: ZKStyle.fitting(T("intro.title"), size: 40, largest: 60, width: ZKStyle.contentWidth), weight: .semibold))
                        .tracking(-1).foregroundStyle(ZKStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("intro.text")).font(ZKStyle.text(19)).foregroundStyle(ZKStyle.ink).lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
                    example.padding(.top, 34)
                    Spacer(minLength: 24)
                    Text(T("plan.price.line", AppRecipe.freeScans)).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("common.next"), action: onNext)
                        .buttonStyle(ZKBlockButtonStyle())
                        .accessibilityIdentifier("intro.next")
                        .padding(.top, 16)
                }
                .fixedSize(horizontal: false, vertical: big)
                .frame(maxWidth: .infinity, minHeight: max(0, geo.size.height - 32), alignment: .topLeading)
                .padding(.horizontal, ZKStyle.margin)
                .padding(.top, 24)
                .padding(.bottom, 8)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(ZKStyle.page.ignoresSafeArea())
    }

    @ViewBuilder private var example: some View {
        if let demo = DemoData.reading() {
            let results = Rules.results(for: demo, overrides: [:], profile: Self.exampleProfile)
            if let main = HomeSpot.bigItem(results) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("mark.example", demo.product.name, Self.exampleProfile.diets.map(\.title).joined(separator: ", ")))
                        .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).fixedSize(horizontal: false, vertical: true)
                    MarkerHero(title: main.ingredient.printed, field: main.field, verdict: main.worst, size: big ? 62 : 76).padding(.top, 10)
                    if !big {
                        MarkedText(words: MarkedWord.split(Self.others(results, besides: main), closing: ""), tint: ZKStyle.mute).padding(.top, 20)
                    }
                }
            }
        }
    }

    /// Ein paar weitere Zutaten derselben Packung: drei unauffällige und die, bei der die Auslegungen auseinandergehen.
    static func others(_ results: [IngredientResult], besides main: IngredientResult) -> [IngredientResult] {
        let plain = results.filter { $0.worst == .fits }
        let disputed = results.first { $0.worst != .fits && $0.disputed && $0.index != main.index }
        return Array(plain.prefix(3)) + [disputed].compactMap { $0 }
    }
}
