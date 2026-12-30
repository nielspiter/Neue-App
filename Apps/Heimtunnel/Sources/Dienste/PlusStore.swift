import Foundation
import StoreKit

/// Kennung des Einmalkaufs in App Store Connect (nicht verbrauchbar).
enum Produkt {
    static let plusID = "com.nielspiter.heimtunnel.plus"
}

/// Einmalkauf „Heimtunnel Plus“ über StoreKit 2 (nicht verbrauchbar, kein Abo).
@MainActor
final class PlusStore: ObservableObject {
    private let produktID = Produkt.plusID
    private static let merkSchluessel = "plus.gekauft"

    @Published private(set) var produkt: Product?
    @Published private(set) var gekauft: Bool
    @Published private(set) var kaufLaeuft = false
    @Published private(set) var laedt = false
    private var warDa = false
    /// Der App Store hat keinen Preis geliefert, und gerade fragt niemand: Dann hilft nur ein neuer Versuch.
    var preisFehlt: Bool { produkt == nil && warDa && !laedt }
    /// Hinweis nach Kauf/Wiederherstellen als Text-Schlüssel.
    @Published var hinweisKey: String?

    private var updates: Task<Void, Never>?

    /// Startargument `-plus YES` (Bildschirmfotos, Tests) schaltet Plus ohne Kauf frei.
    private var testFreischaltung: Bool { UserDefaults.standard.bool(forKey: "plus") }

    var hatPlus: Bool { gekauft || testFreischaltung }
    var freischaltung: Freischaltung { Freischaltung(plus: hatPlus) }

    init() {
        gekauft = UserDefaults.standard.bool(forKey: Self.merkSchluessel)
        updates = Task { [weak self] in
            for await ergebnis in Transaction.updates {
                await self?.verarbeiten(ergebnis)
            }
        }
    }

    func laden() async {
        laedt = true
        defer {
            warDa = true
            laedt = false
        }
        do {
            produkt = try await Product.products(for: [produktID]).first
        } catch {
            produkt = nil
        }
        await berechtigungPruefen()
    }

    func berechtigungPruefen() async {
        var hat = false
        for await ergebnis in Transaction.currentEntitlements {
            if case .verified(let t) = ergebnis, t.productID == produktID, t.revocationDate == nil {
                hat = true
            }
        }
        setzen(hat)
    }

    func kaufen() async {
        guard let produkt, !kaufLaeuft else { return }
        kaufLaeuft = true
        defer { kaufLaeuft = false }
        do {
            let ergebnis = try await produkt.purchase()
            switch ergebnis {
            case .success(let pruefung):
                if case .verified(let t) = pruefung {
                    await t.finish()
                    setzen(true)
                    hinweisKey = "pay.thanks"
                } else {
                    hinweisKey = "pay.error"
                }
            case .pending:
                hinweisKey = "pay.pending"
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            hinweisKey = "pay.error"
        }
    }

    func wiederherstellen() async {
        hinweisKey = nil
        do {
            try await AppStore.sync()
        } catch {
            hinweisKey = Self.hinweis(nach: error)
            return
        }
        await berechtigungPruefen()
        hinweisKey = gekauft ? "pay.restore.ok" : "pay.restore.none"
    }

    /// Wer bei der Anmeldung selbst „Abbrechen“ tippt, bekommt keine Fehlermeldung.
    nonisolated static func hinweis(nach fehler: Error) -> String? {
        if case StoreKitError.userCancelled = fehler { return nil }
        return "pay.restore.failed"
    }

    private func verarbeiten(_ ergebnis: VerificationResult<Transaction>) async {
        guard case .verified(let t) = ergebnis else { return }
        if t.productID == produktID {
            setzen(t.revocationDate == nil)
        }
        await t.finish()
    }

    private func setzen(_ wert: Bool) {
        gekauft = wert
        UserDefaults.standard.set(wert, forKey: Self.merkSchluessel)
    }
}
