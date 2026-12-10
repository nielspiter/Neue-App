import Foundation

/// WW-0194 (Inhaber-Video 9.12.2026, Abgleich Punkt 3): Stand eines Teils bei einer Börse, immer mit Herkunft. Die eine
/// Stelle, an der entschieden wird, was die App über eine Anzeige sagen darf: Ohne Schnittstelle weiß Wiederwert nur, was
/// der Nutzer selbst bestätigt hat („Online – von dir bestätigt“); „laut <Börse>“ nur, wenn die Börse es gemeldet hat
/// (heute nur der vorbereitete eBay-Weg). Nie „online“ oder „verkauft“ ohne Quelle.
struct BoerseStand: Equatable {
    enum Kind: Int, Comparable {
        case none, prepared, handedOver, online, sold, removed
        static func < (lhs: Kind, rhs: Kind) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    let kind: Kind
    let source: BoerseListing.Origin

    static let none = BoerseStand(kind: .none, source: .user)

    static func of(_ listing: BoerseListing?) -> BoerseStand {
        guard let listing else { return .none }
        let kind: Kind
        switch listing.status {
        case .prepared: kind = .prepared
        case .handedOver: kind = .handedOver
        case .listed: kind = .online
        case .sold: kind = .sold
        case .removed: kind = .removed
        }
        return BoerseStand(kind: kind, source: listing.source)
    }

    /// Sichtbarer Text, z. B. „Online – von dir bestätigt“ oder „Online laut eBay“.
    func text(boerse name: String) -> String {
        switch (kind, source) {
        case (.none, _): return T("stand.none")
        case (.prepared, _): return T("stand.prepared")
        case (.handedOver, _): return T("stand.handedOver", name)
        case (.online, .user): return T("stand.online.user")
        case (.online, .boerse): return T("stand.online.boerse", name)
        case (.sold, .user): return T("stand.sold.user")
        case (.sold, .boerse): return T("stand.sold.boerse", name)
        case (.removed, _): return T("stand.removed", name)
        }
    }

    /// Zählt für „online“ in Übersicht und Tafel (egal, wer es bestätigt hat).
    var isOnline: Bool { kind == .online }
}

extension ClosetItem {
    /// WW-0194: Stand bei einer Börse mit Herkunft (aus `listings`, also samt Altbestand-Ableitung).
    func stand(on id: Boerse.ID) -> BoerseStand { BoerseStand.of(listing(on: id)) }
}
