import SwiftUI
import SwiftData
import Observation

/// Etwas ließ sich nicht sichern (meist ist der Speicher des iPhones voll). `RootView` sagt es, gleich auf welcher Seite.
@MainActor
@Observable
final class SicherHinweis {
    static let shared = SicherHinweis()
    var offen = false
}

extension ModelContext {
    /// Der eine Weg zu sichern. Geht es nicht, steht alles wieder wie davor, und die App sagt es: Nichts sieht gesichert aus, das es nicht ist.
    /// `meldet`: Blätter liegen über `RootView`, sagen es selbst (`sicherHinweis`) und bleiben mit dem Getippten offen.
    @MainActor
    @discardableResult
    func sichern(meldet: Bool = true, durch schreiben: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let schreiben { try schreiben(self) } else { try save() }
            return true
        } catch {
            rollback()
            if meldet { SicherHinweis.shared.offen = true }
            return false
        }
    }
}

private struct SicherHinweisImmer: ViewModifier {
    @Bindable var hinweis: SicherHinweis

    func body(content: Content) -> some View { content.sicherHinweis($hinweis.offen) }
}

extension View {
    /// „Nicht gespeichert“ mit dem, was zu tun ist.
    func sicherHinweis(_ offen: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: offen) {
            Button(role: .cancel) {} label: { Text(verbatim: "OK") }
        } message: {
            Text(T("save.failed.text"))
        }
    }

    @MainActor
    func meldetNichtGesichert() -> some View { modifier(SicherHinweisImmer(hinweis: SicherHinweis.shared)) }
}

/// Eine gelöschte Sendung mit allen Angaben, damit „Rückgängig“ genau sie zurückbringt.
struct SendungKopie {
    private let uuid: UUID
    private let number: String
    private let carrierID: String
    private let title: String
    private let createdAt: Date
    private let expectedDate: Date?
    private let note: String
    private let stand: Shipment.Snapshot
    private let code: String
    private let ort: String
    private let adresse: String
    private let frist: Date?

    init(_ s: Shipment) {
        uuid = s.uuid
        number = s.number
        carrierID = s.carrierID
        title = s.title
        createdAt = s.createdAt
        expectedDate = s.expectedDate
        note = s.note
        stand = s.snapshot
        code = s.pickupCode
        ort = s.pickupPlaceRaw
        adresse = s.pickupAddress
        frist = s.pickupDeadline
    }

    func neu() -> Shipment {
        let s = Shipment(number: number, carrierID: carrierID, title: title, createdAt: createdAt)
        s.uuid = uuid
        s.expectedDate = expectedDate
        s.note = note
        s.restore(stand)
        s.pickupCode = code
        s.pickupPlaceRaw = ort
        s.pickupAddress = adresse
        s.pickupDeadline = frist
        return s
    }
}

/// Dasselbe für eine Retoure.
struct RetourenKopie {
    private let uuid: UUID
    private let title: String
    private let shop: String
    private let amount: Double
    private let currency: String
    private let returnBy: Date?
    private let stand: ReturnCase.Snapshot
    private let number: String
    private let carrierID: String
    private let createdAt: Date

    init(_ r: ReturnCase) {
        uuid = r.uuid
        title = r.title
        shop = r.shop
        amount = r.amount
        currency = r.currency
        returnBy = r.returnBy
        stand = r.snapshot
        number = r.number
        carrierID = r.carrierID
        createdAt = r.createdAt
    }

    func neu() -> ReturnCase {
        let r = ReturnCase(title: title, shop: shop, amount: amount, returnBy: returnBy, createdAt: createdAt)
        r.uuid = uuid
        r.currency = currency
        r.number = number
        r.carrierID = carrierID
        r.restore(stand)
        return r
    }
}
