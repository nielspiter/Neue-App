import SwiftUI
import StoreKit
import PhotoCore

/// Einrichtung durch die Eltern (Platz "persönlicher Plan" im Einstieg): immer erst die Elternsperre, dann die Zustimmung
/// zur KI-Auswertung mit Namen der Dienste, der Preis-Hinweis und die Foto-Einstellung für den Bau.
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
    @Environment(\.openURL) private var openURL
    @AppStorage(Prefs.keepPhotos) private var keepPhotos = true
    let showsLater: Bool
    let onDone: () -> Void

    var body: some View {
        BurrowPage(header: {
            Text(T("consent.title"))
                .font(.fox(.largeTitle, .heavy))
                .foregroundStyle(Color.foxInk)
                .minimumScaleFactor(0.6)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .accessibilityAddTraits(.isHeader)
        }, content: {
            VStack(alignment: .leading, spacing: 24) {
                point(T("consent.photo.title"), T("consent.photo", AppRecipe.aiService.name))
                point(T("consent.people.title"), T("consent.people"))
                point(T("consent.ai.title"), T("consent.ai"))
                point(T("consent.price.title"), priceText)
                Toggle(isOn: $keepPhotos) { point(T("consent.keep"), T("consent.keep.sub")) }.tint(Color.foxOrange)
                point(T("consent.local.title"), T("consent.local"))
                // Diese Seite steht immer hinter der Elternsperre, darum darf der Link nach außen führen.
                Button { openURL(AppRecipe.legal.privacy) } label: {
                    Text(T("parents.privacy"))
                        .font(.fox(.body, .bold))
                        .underline()
                        .foregroundStyle(Color.foxAccentText)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(.isLink)
                Text(T("consent.footer")).font(.fox(.footnote)).foregroundStyle(Color.foxQuiet)
            }
            .foregroundStyle(Color.foxInk)
            .padding(.horizontal, 30)
            .padding(.top, 36)
            .padding(.bottom, 30)
            .chamber(seed: 3)
        })
        .topBar(.burrowSky)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            EarthFooter {
                Button(T("consent.agree")) {
                    ParentConsent.give(core: core)
                    Haptics.success()
                    onDone()
                }
                .buttonStyle(FoxButtonStyle())
                Button(T(showsLater ? "consent.later" : "common.cancel"), action: onDone).buttonStyle(QuietButtonStyle(onScene: true))
            }
        }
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
