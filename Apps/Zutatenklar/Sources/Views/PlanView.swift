import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen (Gestaltungsbericht D6): das Zeichen, worauf geprüft wird, was mit den Daten passiert und
/// was es kostet. Danach geht es direkt in die App (keine Bezahlseite vor dem ersten Ergebnis).
struct PlanView: View {
    @Environment(CoreServices.self) private var core
    let profile: DietProfile
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                AppMark(size: 64)
                Text(T("plan.headline", profile.diets.map(\.title).joined(separator: ", ")))
                    .font(ZKStyle.head(28)).fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 24)
                Text("\(T("profile.strict")): \(profile.strictness.title)")
                    .font(ZKStyle.text(17)).foregroundStyle(ZKStyle.mute)
                    .padding(.top, 8)
                if profile.diets.contains(.kosher) {
                    Text(T("plan.kosher")).font(ZKStyle.text(15)).padding(.top, 24)
                }
                Text(T("plan.data.line")).font(ZKStyle.text(15)).padding(.top, 24)
                Text(priceText).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).padding(.top, 12)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 48)
            .padding(.bottom, 24)
        }
        .overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(ZKStyle.page, ignoresSafeAreaEdges: .top)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.start"), action: onContinue)
                .buttonStyle(ZKBlockButtonStyle(height: 60))
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(ZKStyle.page)
        }
        .background(ZKStyle.page.ignoresSafeArea())
        .task { if core.purchases.products.isEmpty, !core.purchases.isLoading { await core.purchases.loadProducts() } }
    }

    /// A2: Preis früh nennen. Ohne geladene Preise ein ehrlicher Satz ohne Zahl.
    private var priceText: String {
        if let yearly = core.purchases.yearly {
            if let monthly = core.purchases.monthly {
                return T("plan.price.both", AppRecipe.freeScans, yearly.displayPrice, monthly.displayPrice)
            }
            return T("plan.price.yearly", AppRecipe.freeScans, yearly.displayPrice)
        }
        return T("plan.price.none", AppRecipe.freeScans)
    }
}
