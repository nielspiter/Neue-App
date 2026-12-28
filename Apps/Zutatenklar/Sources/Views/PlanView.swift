import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen (Gestaltungsbericht D6): worauf geprüft wird, wie Unklares dann aussieht und was mit den Daten
/// passiert. Der Preis steht eine Seite vorher (`QuestionsView`). Danach geht es direkt in die App (keine Bezahlseite vor dem ersten Ergebnis).
struct PlanView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let profile: DietProfile
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("plan.headline", profile.diets.map(\.title).joined(separator: ", ")))
                    .font(ZKStyle.head(34)).accessibilityAddTraits(.isHeader)
                Text(T("mark.pair", T("profile.strict"), profile.strictness.title))
                    .font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                    .padding(.top, 20)
                // Große Schrift: Der Datenschutz-Satz bleibt im ersten Bild, das lange Beispiel folgt darunter.
                if typeSize.isAccessibilitySize { data }
                example.padding(.top, 20)
                if profile.diets.contains(.kosher) {
                    Text(T("plan.kosher")).font(ZKStyle.text(17)).padding(.top, 24)
                }
                if !typeSize.isAccessibilitySize { data }
            }
            .foregroundStyle(ZKStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 44)
            .padding(.bottom, 24)
        }
        .overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(ZKStyle.page, ignoresSafeAreaEdges: .top)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.start"), action: onContinue)
                .buttonStyle(ZKBlockButtonStyle())
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(ZKStyle.page)
        }
        .background(ZKStyle.page.ignoresSafeArea())
        .shotScreen("pruefprofil")
    }

    private var data: some View { Text(T("plan.data.line")).font(ZKStyle.text(17)).padding(.top, 24) }

    /// So sieht ein Ergebnis dann aus: die Beispiel-Packung, mit dem eigenen Profil gerechnet. Auf dem Foto ist nur die Gelatine
    /// angestrichen; darunter stehen alle auffälligen Zutaten der Liste, damit nichts als unbedenklich erscheint.
    @ViewBuilder private var example: some View {
        if let demo = DemoData.reading() {
            let results = Rules.results(for: demo, overrides: [:], profile: profile)
            let flagged = results.filter { $0.worst != .fits }
            let gelatine = flagged.first { $0.entry?.id == "e441" }
            let title = T("mark.example", demo.product.name, profile.diets.map(\.title).joined(separator: ", "))
            let word = (flagged.map(\.worst).max() ?? .fits).word
            VStack(alignment: .leading, spacing: 10) {
                Text(T("mark.pair", title, word)).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                if !typeSize.isAccessibilitySize { LabelPhoto(verdict: gelatine?.worst ?? .fits) }
                MarkedText(words: MarkedWord.split(flagged, closing: ""), size: 19, line: 32)
            }
        }
    }

    /// A2: Preis früh nennen. Ohne geladene Preise ein ehrlicher Satz ohne Zahl.
    @MainActor static func priceText(_ core: CoreServices) -> String {
        if let yearly = core.purchases.yearly {
            if let monthly = core.purchases.monthly {
                return T("plan.price.both", AppRecipe.freeScans, yearly.textPrice, monthly.textPrice)
            }
            return T("plan.price.yearly", AppRecipe.freeScans, yearly.textPrice)
        }
        return T("plan.price.none", AppRecipe.freeScans)
    }
}

extension PlanView {
    /// FM2: „Erste Zutatenliste prüfen“ öffnet wirklich die Kamera, nicht nur die Startseite.
    @MainActor static func startFirstCheck(_ core: CoreServices, then next: () -> Void) {
        core.wantsImmediateScan = true
        next()
    }
}
