import SwiftUI
import PhotoCore

/// Erste Seite: ein Link, daraus die Zutaten in ihrer echten Menge. Danach kommen die drei Fragen des Kerns.
struct WillkommenView: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var schrift: CGFloat = 1

    static let seenKey = "welcome.seen"

    private var large: Bool { typeSize.isAccessibilitySize }

    /// Reis, Zitronen und Brühe des Beispiels mit ihrer Menge.
    private func schilder(_ zutaten: [RezeptZutat]) -> [Schild] {
        guard !large else { return [] }
        let lines = T("demo.risotto.ing").components(separatedBy: "|").map { IngredientParser.parse($0.trimmingCharacters(in: .whitespaces)) }
        let gezeigt: Set<ZutatForm> = [.reis, .zitrone, .bruehe]
        return zutaten.filter { gezeigt.contains($0.form) && $0.id < lines.count }.map { zutat -> Schild in
            let line = lines[zutat.id]
            return Schild(zutat: zutat.id, menge: IngredientFormat.bigAmount(line), name: line.kurz, faktor: min(1.25, max(0.9, schrift)))
        }
    }

    private var adresse: String {
        "kochtagebuch.de/" + StepIngredients.words(T("demo.risotto.title")).joined(separator: "-")
    }

    var body: some View {
        let zutaten = Beispiele.zutaten("risotto")
        GeometryReader { proxy in
            let top = proxy.safeAreaInsets.top
            let whole = proxy.size.height + top + proxy.safeAreaInsets.bottom
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BildKopf(zutaten: zutaten, top: top, knoepfe: 67, height: (whole * (large ? 0.36 : 0.577)).rounded(),
                            luft: 2, schilder: schilder(zutaten))
                        .overlay(alignment: .top) { link }
                    VStack(alignment: .leading, spacing: 12) {
                        FittedTitle(T("q.welcome.title"), size: 38, limit: 62)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("q.welcome.sub"))
                            .font(Typo.body())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .rollEnde()
                    .padding(.bottom, 24)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .festerFuss {
                Button(T("cook.next")) {
                    Haptics.tap()
                    onContinue()
                }
                .buttonStyle(FilledButtonStyle())
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
            }
            .uhrUeberBild(top)
        }
        .screenBg()
    }

    /// Die Adresse, aus der das Rezept kam.
    private var link: some View {
        HStack(spacing: 10) {
            Image(systemName: "link")
                .font(.system(size: 17, weight: .medium))
            Text(verbatim: adresse)
                .font(.system(size: 17))
                .lineLimit(1)
                .truncationMode(.tail)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.tinte)
        .padding(.horizontal, 18)
        .frame(height: 48)
        .background(Capsule().fill(Palette.schild))
        .padding(.horizontal, 20)
        .padding(.top, 3)
        .accessibilityHidden(true)
    }
}
