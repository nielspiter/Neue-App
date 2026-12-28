import StoreKit
import StoreKitTest
import XCTest

/// Nur auf dem Wegwerf-Prüfzweig: zeigt, was der Kern verschluckt (Fehler, Laden, Angebot). Entscheidet nichts,
/// die Entscheidung fällt weiter in `StoreFlowTests`.
@MainActor
final class StoreProbeTests: XCTestCase {
    func testShowWhatTheStoreAnswers() async throws {
        let ids = ["wortlaut.premium.yearly", "wortlaut.premium.monthly"]
        let system = ProcessInfo.processInfo
        #if arch(arm64)
        let arch = "arm64"
        #else
        let arch = "x86_64"
        #endif
        say("iOS \(system.operatingSystemVersionString), \(arch), App \(Bundle.main.bundleIdentifier ?? "ohne Kennung")")
        await ask(ids, "ohne Test-Laden")
        let session = try SKTestSession(configurationFileNamed: "Store")
        session.disableDialogs = true
        session.resetToDefaultState()
        session.clearTransactions()
        say("Test-Laden angelegt, Land \(session.storefront), Sprache \(session.locale.identifier)")
        // Klare Obergrenze: 12 Fragen mit je 5 s Pause, also gut eine Minute.
        for turn in 1...12 {
            if await ask(ids, "mit Test-Laden, Frage \(turn)") { break }
            try? await Task.sleep(nanoseconds: 5_000_000_000)
        }
        let shop = await Storefront.current
        say("Storefront \(shop?.countryCode ?? "keine") \(shop?.id ?? "")")
        session.clearTransactions()
    }

    @discardableResult
    private func ask(_ ids: [String], _ title: String) async -> Bool {
        let start = Date()
        do {
            let found = try await Product.products(for: ids)
            let time = String(format: "%.2f", Date().timeIntervalSince(start))
            say("\(title): \(found.count) Produkte nach \(time) s")
            for product in found {
                let offer = product.subscription?.introductoryOffer
                let period = offer.map { "\($0.period.value) \($0.period.unit)" } ?? "keine Gratis-Zeit"
                say("  \(product.id) \(product.displayPrice), \(period)")
            }
            return !found.isEmpty
        } catch {
            let time = String(format: "%.2f", Date().timeIntervalSince(start))
            say("\(title): Fehler nach \(time) s: \(String(reflecting: error)) | \(error as NSError)")
            return false
        }
    }

    private func say(_ text: String) { print("KAUF-PROBE: \(text)") }
}
