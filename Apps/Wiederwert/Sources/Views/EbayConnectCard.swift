import SwiftUI
import AuthenticationServices
import PhotoCore

/// WW-0081 (nur mit `NewSurface.isOn`): Karte „Mit eBay verbinden“ auf der eBay-Seite des Einstell-Assistenten.
/// Erscheint nur, wenn eBay-Schlüssel hinterlegt sind und der Vermittler den Code tauschen kann (`EbayConnect.state`);
/// sonst bleibt alles wie bisher (Kopier-Knöpfe). Anmeldung im Systemfenster von Apple, Passwort nur bei eBay.
struct EbayConnectCard: View {
    @Environment(\.webAuthenticationSession) private var authSession
    var config = EbayConnect.Config.fromBundle()
    var exchange: EbayConnect.Exchange = EbayConnect.NoExchange()
    var store = EbayTokenStore()
    @State private var tick = 0
    @State private var failed = false

    var body: some View {
        let _ = tick
        let state = EbayConnect.state(config: config, token: store.load(), exchangeAvailable: exchange.isAvailable, now: .now)
        if state != .notAvailable {
            Card(padding: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("ebay.connect.title")).textRole(.bodyStrong).accessibilityAddTraits(.isHeader)
                    switch state {
                    case .connected(let until):
                        Text(T("ebay.connect.until", until.formatted(date: .abbreviated, time: .omitted)))
                            .textRole(.note).foregroundStyle(Color.quietText)
                        Button(T("ebay.connect.disconnect"), role: .destructive) {
                            store.delete()
                            tick += 1
                        }
                        .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                    default:
                        Text(T("ebay.connect.lead")).textRole(.note).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("ebay.connect.button")) { Task { await connect() } }
                            .buttonStyle(.borderedProminent)
                            .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                        if failed {
                            Text(T("ebay.connect.failed")).textRole(.note).foregroundStyle(Color.openText)
                        }
                    }
                }
            }
        }
    }

    @MainActor
    private func connect() async {
        failed = false
        let state = UUID().uuidString
        guard let url = EbayConnect.authorizeURL(config: config, state: state) else { failed = true; return }
        do {
            let callback = try await authSession.authenticate(using: url, callbackURLScheme: EbayConnect.callbackScheme)
            guard let code = EbayConnect.code(from: callback, expectedState: state) else { failed = true; return }
            let token = try await exchange.token(for: code, now: .now)
            failed = !store.save(token)
        } catch {
            failed = true
        }
        tick += 1
    }
}
