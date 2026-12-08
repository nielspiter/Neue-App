import SwiftUI
import AuthenticationServices
import PhotoCore

/// WW-0081 (nur mit `NewSurface.isOn`): Karte „Mit eBay verbinden“ auf der eBay-Seite des Einstell-Assistenten.
/// Erscheint nur, wenn eBay-Schlüssel hinterlegt sind und der Vermittler den Code tauschen kann (`EbayConnect.state`);
/// sonst bleibt alles wie bisher (Kopier-Knöpfe). Anmeldung im Systemfenster von Apple, Passwort nur bei eBay.
struct EbayConnectCard: View {
    @Environment(\.webAuthenticationSession) private var authSession
    var config = EbayConnect.Config.fromBundle()
    var exchange: EbayConnect.Exchange = EbayProxyExchange()
    var store = EbayTokenStore()
    /// WW-0100: Teil, das veröffentlicht werden kann (von der eBay-Seite des Assistenten); `nil` = nur verbinden.
    var item: ClosetItem? = nil
    @Environment(\.modelContext) private var context
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @State private var tick = 0
    @State private var failed = false {
        // WW-0153 (A19): Fehler beim Verbinden auch für VoiceOver.
        didSet { if failed, !oldValue { Announce.say(T("ebay.connect.failed")) } }
    }
    @State private var publishing = false
    @State private var outcome: EbayPublisher.Outcome?

    var body: some View {
        let _ = tick
        let state = EbayConnect.state(config: config, token: store.load(), exchangeAvailable: exchange.isAvailable, now: .now)
        if state != .notAvailable {
            // WW-0143: Karte der neuen Oberfläche (Radius, Rand, Abstand aus `SurfaceStyle`) statt Kern-`Card`.
            EbayBox {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("ebay.connect.title")).textRole(.bodyStrong).accessibilityAddTraits(.isHeader)
                    switch state {
                    case .connected(let until):
                        Text(T("ebay.connect.until", until.formatted(date: .abbreviated, time: .omitted)))
                            .textRole(.note).foregroundStyle(Color.quietText)
                        if let item {
                            if case .published(_, let url)? = outcome {
                                // Form `Link(T(…), destination:)` bleibt (Datenblatt-Test kennt nur diese); die Fläche gibt der Rahmen.
                                Link(T("ebay.publish.done"), destination: url)
                                    .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                                    .contentShape(Rectangle())
                            } else {
                                Button(T("ebay.publish.button")) { Task { await publish(item) } }
                                    .buttonStyle(SurfacePrimaryButtonStyle())  // WW-0131
                                    .disabled(publishing || item.isListed(on: .ebay))
                                    .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                                // WW-0133: Lade-Zustand während des Veröffentlichens.
                                if publishing {
                                    HStack(spacing: 8) {
                                        ProgressView()
                                        Text(T("ebay.publish.running")).textRole(.note).foregroundStyle(Color.quietText)
                                    }
                                    .accessibilityElement(children: .combine)
                                }
                                if let outcome, let text = Self.message(outcome) {
                                    Text(text).textRole(.note).foregroundStyle(Color.openText)
                                }
                            }
                        }
                        Button(role: .destructive) {
                            store.delete()
                            tick += 1
                        } label: {
                            Text(T("ebay.connect.disconnect")).tapTarget(alignment: .leading)  // WW-0155
                        }
                    default:
                        Text(T("ebay.connect.lead")).textRole(.note).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("ebay.connect.button")) { Task { await connect() } }
                            .buttonStyle(SurfacePrimaryButtonStyle())  // WW-0131
                            .frame(minHeight: PremiumMetrics.tapTarget, alignment: .leading)
                        if failed {
                            Text(T("ebay.connect.failed")).textRole(.note).foregroundStyle(Color.openText)
                        }
                    }
                }
            }
        }
    }

    /// Kurzer Satz zum Ergebnis (Fehler); `nil` bei Erfolg.
    static func message(_ outcome: EbayPublisher.Outcome) -> String? {
        switch outcome {
        case .published: return nil
        case .notConnected: return T("ebay.publish.notConnected")
        case .needsPrice: return T("ebay.publish.needsPrice")
        case .photoFailed: return T("ebay.publish.photoFailed")
        case .failed: return T("ebay.publish.failed")
        }
    }

    /// WW-0100: nur auf diesen Tipp. Ungeprüft bis Sandbox.
    @MainActor
    private func publish(_ item: ClosetItem) async {
        publishing = true
        defer { publishing = false }
        let line = EbayHTTPLine()
        let token = await EbayPublisher.accessToken(store.load(), now: .now, exchange: exchange) { _ = store.save($0) }
        let facts = BoerseAssistant.facts(for: item, boerse: .ebay, setup: BoerseSetup.load(), showPrice: showPrice,
                                          confirmed: item.confirmedFacts)
        let result = await EbayPublisher.publish(facts: facts, itemID: item.id, photos: item.boersePhotos(), quantity: item.quantity,
                                                 token: token, uploader: line, line: line)
        EbayPublisher.record(result, on: item, now: .now)
        try? context.save()
        outcome = result
        tick += 1
        // WW-0133: Ergebnis auch für VoiceOver.
        Announce.say(Self.message(result) ?? T("ebay.publish.done"))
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
            // WW-0133: Abbrechen im Anmeldefenster ist kein Fehler.
            failed = !EbayConnect.isCancel(error)
        }
        tick += 1
    }
}

/// WW-0143: neu `surfaceCard()`, alt weiter der Kern-`Card`.
private struct EbayBox<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        if NewSurface.isOn {
            content().frame(maxWidth: .infinity, alignment: .leading).surfaceCard()
        } else {
            Card(padding: 16, content: content)
        }
    }
}
