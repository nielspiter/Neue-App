import Foundation
import PhotoCore

/// Neue Gestaltung von „Senden“ (`LookVariant.bold`): was auf dem Blatt noch fehlt, genau dort, wo es später steht, von oben nach unten
/// gezählt. Gerechnet aus derselben Prüfung wie die Liste der Pflichtangaben (`SendSituation.checks`). Ohne Oberfläche, damit sie getestet werden kann.
struct SendGaps: Equatable {
    /// Stellen auf dem Blatt, von oben nach unten.
    enum Place: CaseIterable {
        case letterhead, recipient, below, foot

        /// Die Angaben an dieser Stelle in ihrer Reihenfolge. `partialTooLate` ist keine Angabe und fehlt hier mit Absicht.
        var keys: [ChecklistItem.Key] {
            switch self {
            case .letterhead: [.sellerName, .sellerAddress, .sellerEmail, .sellerContact]
            case .recipient: [.buyerName, .buyerAddress, .buyerEmail, .buyerVatID, .buyerReference, .number, .serviceDate]
            case .below: [.items, .taxRate, .taxNote, .skonto, .dueDate]
            case .foot: [.iban, .sellerTaxID]
            }
        }
    }

    struct Gap: Equatable, Identifiable {
        let key: ChecklistItem.Key
        /// 1, 2, 3 … von oben nach unten.
        let number: Int
        let place: Place
        /// Es steht schon etwas da, das nicht genügt, oder die Angabe erklärt sich nicht selbst: Der Grund steht gleich darunter.
        let needsReason: Bool
        var id: String { key.rawValue }
    }

    let all: [Gap]
    /// Alles, was fehlt, druckt die App danach auf jedes Angebot und jede Rechnung.
    let isOnceForAll: Bool

    var count: Int { all.count }
    var first: ChecklistItem.Key? { all.first?.key }
    func at(_ place: Place) -> [Gap] { all.filter { $0.place == place } }

    /// Nur bei einem Entwurf, den allein fehlende Angaben aufhalten. Gesperrte Rechnungen und ein Abschlag nach der Schlussrechnung
    /// brauchen einen anderen Weg und behalten die bisherige Seite.
    init?(doc: BillingDocument, situation: SendSituation, company: Company) {
        guard situation.isBlocked, !doc.isLocked else { return nil }
        let missing: Set<ChecklistItem.Key> = Set(situation.checks.filter { !$0.ok }.map(\.key))
        guard !missing.isEmpty, !missing.contains(.partialTooLate) else { return nil }
        var found: [Gap] = []
        for place in Place.allCases {
            for key in place.keys where missing.contains(key) {
                let reason: Bool = Self.needsReason(key, doc: doc, company: company)
                found.append(Gap(key: key, number: found.count + 1, place: place, needsReason: reason))
            }
        }
        // Kommt je eine neue Prüfung dazu, die hier keinen Platz hat, darf die Zahl nicht zu klein sein.
        guard found.count == missing.count else { return nil }
        all = found
        let printed: Set<ChecklistItem.Key> = [.sellerName, .sellerAddress, .sellerTaxID, .sellerEmail, .iban]
        isOnceForAll = missing.isSubset(of: printed)
    }

    private static func needsReason(_ key: ChecklistItem.Key, doc: BillingDocument, company: Company) -> Bool {
        func filled(_ texts: String...) -> Bool { texts.contains(where: FieldFormat.isFilled) }
        let seller = company.party, buyer = doc.customer
        switch key {
        case .sellerName, .buyerName: return false
        case .sellerAddress: return filled(seller.street, seller.postcode, seller.city)
        case .buyerAddress: return filled(buyer.street, buyer.postcode, buyer.city)
        case .sellerTaxID: return filled(seller.vatID, seller.taxNumber)
        case .sellerEmail: return filled(seller.email)
        case .buyerEmail: return filled(buyer.email)
        default: return true
        }
    }

    /// „Noch 3 Angaben, dann kann sie raus“.
    func title(isInvoice: Bool) -> String {
        switch (isInvoice, count == 1) {
        case (true, true): return T("send.gaps.one")
        case (true, false): return T("send.gaps.title", count)
        case (false, true): return T("send.gaps.offer.one")
        case (false, false): return T("send.gaps.offer", count)
        }
    }

    /// „Einmal eintragen, dann …“, nur wenn es für alles gilt, was fehlt.
    var note: String? {
        guard isOnceForAll else { return nil }
        return T(count == 1 ? "send.gaps.once.one" : "send.gaps.once")
    }

    /// Bei einer Prüfung statt eines Feldes („Steuersätze passen zum Betrieb“) steht „Fehlt:“ davor, sonst läse sie sich wie erledigt.
    static func label(_ key: ChecklistItem.Key) -> String {
        let name: String = T("check.\(key.rawValue)")
        let isRule: Bool = [.items, .taxRate, .skonto].contains(key)
        return isRule ? T("send.missingItem", name) : name
    }
}
