import SwiftUI
import StoreKit
import PhotoCore

/// Einrichtung durch die Eltern (Platz "persönlicher Plan" im Einstieg): Elternsperre, dann Zustimmung zur
/// KI-Auswertung mit Namen der Dienste, ehrlicher Preis-Hinweis und die Foto-Einstellung fürs Album.
struct ParentSetupView: View {
    let onContinue: () -> Void
    @State private var passed = false

    var body: some View {
        if passed || ParentConsent.isGiven {
            ConsentView(showsLater: true, onDone: onContinue)
        } else {
            ParentGateView(reason: T("gate.reason.setup"), onPass: { withAnimation { passed = true } }, onCancel: onContinue)
        }
    }
}

/// Zustimmung der Eltern (auch später aus dem Elternbereich oder vor der ersten Entdeckung).
struct ConsentView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @AppStorage("kids.keepPhotos") private var keepPhotos = false
    let showsLater: Bool
    let onDone: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    FoxView(size: 70)
                    Text(T("consent.title")).font(theme.heading(.title))
                }
                point("photo.badge.arrow.down.fill", T("consent.p.photo"))
                point("person.crop.circle.badge.xmark", T("consent.p.people"))
                point("iphone", T("consent.p.local"))
                point("exclamationmark.bubble.fill", T("consent.p.ai"))
                point("hand.raised.fill", T("consent.p.noads"))
                VStack(alignment: .leading, spacing: 6) {
                    Label(T("consent.price.title"), systemImage: "eurosign.circle.fill")
                        .font(theme.font(.headline, weight: .bold))
                    Text(priceText).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardSurface()
                Toggle(isOn: $keepPhotos) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("consent.keep")).font(theme.font(.body, weight: .semibold))
                        Text(T("consent.keep.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                .tint(theme.accent)
                .padding(16)
                .cardSurface()
                Button(T("consent.agree")) {
                    ParentConsent.give(core: core)
                    Haptics.success()
                    onDone()
                }
                .buttonStyle(.primary)
                if showsLater {
                    Button(T("consent.later"), action: onDone)
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
                Text(T("consent.footer")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            .padding(24)
        }
        .screenBackground()
        .task { await core.purchases.loadProducts() }
    }

    private var priceText: String {
        if let yearly = core.purchases.yearly {
            return T("consent.price.real", AppRecipe.freePerDay, yearly.displayPrice)
        }
        return T("consent.price", AppRecipe.freePerDay)
    }

    private func point(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text).font(theme.font(.body))
        } icon: {
            Image(systemName: symbol).foregroundStyle(theme.accent).font(.title3)
        }
    }
}
