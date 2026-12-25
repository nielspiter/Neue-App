import SwiftUI
import StoreKit
import PhotoCore

/// Einrichtung durch die Eltern (Platz "persönlicher Plan" im Einstieg): immer erst die Elternsperre, dann die Zustimmung
/// zur KI-Auswertung mit Namen der Dienste, der Preis-Hinweis und die Foto-Einstellung fürs Album.
struct ParentSetupView: View {
    let onContinue: () -> Void

    var body: some View {
        ParentGated(reason: T("gate.reason.setup"), onCancel: onContinue, speaks: false) {
            ConsentView(showsLater: true, onDone: onContinue)
        }
    }
}

/// Zustimmung der Eltern (auch später aus dem Elternbereich oder vor der ersten Entdeckung).
struct ConsentView: View {
    @Environment(CoreServices.self) private var core
    @AppStorage(Prefs.keepPhotos) private var keepPhotos = true
    let showsLater: Bool
    let onDone: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(T("consent.title"))
                    .font(.fox(.largeTitle, .heavy))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                point(T("consent.photo.title"), T("consent.photo", AppRecipe.aiService.name))
                point(T("consent.people.title"), T("consent.people"))
                point(T("consent.ai.title"), T("consent.ai"))
                point(T("consent.price.title"), priceText)
                Toggle(isOn: $keepPhotos) { point(T("consent.keep"), T("consent.keep.sub")) }.tint(Color.foxOrange)
                Text(T("consent.footer")).font(.fox(.footnote)).foregroundStyle(Color.foxQuiet)
            }
            .foregroundStyle(Color.foxInk)
            .padding(24)
            .padding(.top, 8)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                Button(T("consent.agree")) {
                    ParentConsent.give(core: core)
                    Haptics.success()
                    onDone()
                }
                .buttonStyle(FoxButtonStyle(height: 56))
                Button(T(showsLater ? "consent.later" : "common.cancel"), action: onDone).buttonStyle(QuietButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .background(Color.foxPaper.ignoresSafeArea())
        }
        .foxBackground()
        .task { await core.purchases.loadProducts() }
    }

    private var priceText: String {
        if let yearly = core.purchases.yearly {
            return T("consent.price.real", AppRecipe.freePerDay, yearly.displayPrice)
        }
        return T("consent.price", AppRecipe.freePerDay)
    }

    private func point(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.fox(.headline, .bold))
            Text(text).font(.fox(.body)).foregroundStyle(Color.foxQuiet)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
