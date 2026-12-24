import Foundation
import SwiftData

/// Beispieldaten für Bildschirmfotos in der CI (`-seedDemo YES`, Auswahl mit `-demo`). Gespeichert wird dabei nur im Arbeitsspeicher.
@MainActor
enum DemoData {
    /// Arten: "" = heute kommt etwas · abholung = nichts heute, keine Termine · drei = drei heute, drei Abholungen, zwei Ausnahmen · zwei, fuenf = zwei, fünf heute ·
    /// lang = zwanzig Sendungen · ohne = keine Termine · problem = nur Ausnahmen · frist = Abholung ohne Code und Tag · letzter = letzter Abholtag ·
    /// langername = Abholung mit langem Namen · tage3, tage14 = so viele Tage bleiben mit heute ·
    /// retoure2 = Rücksendefrist in zwei Tagen
    static func seed(into context: ModelContext, art: String = "") {
        guard ((try? context.fetchCount(FetchDescriptor<Shipment>())) ?? 0) == 0 else { return }
        for s in offene(art) + zugestellte() { context.insert(s) }
        for r in retouren(kleidFrist: art == "retoure2" ? 2 : 7) { context.insert(r) }
        try? context.save()
    }

    private static func tag(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private static var zaehler: UInt8 = 0

    /// Feste Kennung, damit jede Beispiel-Sendung auf jedem Foto dieselbe Paketform hat (Summe der Bytes modulo sechs = `form`).
    private static func kennung(_ form: UInt8) -> UUID {
        zaehler = (zaehler + 1) % 42
        return UUID(uuid: (form, zaehler * 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))
    }

    private static func sendung(_ schluessel: String, _ dienst: Carrier, form: UInt8, _ stand: ShipmentStatus = .inTransit,
                                erwartet: Int? = nil, seit: Int = 2) -> Shipment {
        let nummern = ["dpd": "01505012345678", "hermes": "H1001234567890123456", "gls": "12345678901", "ups": "1Z999AA10123456784",
                       "amazon": "TBA123456789012", "dpag": "RR123456785DE", "postat": "1234567890123456789012"]
        let s = Shipment(number: nummern[dienst.id] ?? "00340434161234564418", carrierID: dienst.id,
                         title: schluessel.isEmpty ? "" : T(schluessel), createdAt: tag(-seit))
        s.uuid = kennung(form)
        if stand != .added {
            s.record(.inTransit, at: tag(-1))
            if stand != .inTransit { s.record(stand, at: stand == .outForDelivery ? .now : tag(-1)) }
        }
        s.expectedDate = erwartet.map { tag($0) }
        return s
    }

    private static func abholung(_ schluessel: String, _ dienst: Carrier, form: UInt8, code: String, ort: PickupPlace, adresse: String, frist: Int?) -> Shipment {
        let s = sendung(schluessel, dienst, form: form, .pickupReady, seit: 4)
        s.pickupCode = code
        s.pickupPlace = ort
        s.pickupAddress = adresse
        s.pickupDeadline = frist.map { Ledger.noon(tag($0)) }
        return s
    }

    private static func jacke(frist: Int? = 6, code: String = "482913") -> Shipment {
        abholung("demo.jacket", Carriers.dhl, form: 2, code: code, ort: .packstation, adresse: "Packstation 127, Lindenstraße 4", frist: frist)
    }

    private static func offene(_ art: String) -> [Shipment] {
        let schuhe = sendung("demo.shoes", Carriers.dpd, form: 0, .outForDelivery, erwartet: 0)
        let buecher = sendung("demo.book", Carriers.hermes, form: 3, erwartet: 1)
        let lampe = sendung("demo.floorlamp", Carriers.gls, form: 5, erwartet: 5)
        let kabel = sendung("demo.cable", Carriers.ups, form: 1, .added, seit: 5)
        func ausnahmen() -> [Shipment] {
            [sendung("demo.crib", Carriers.hermes, form: 4, .problem, seit: 6), sendung("demo.game", Carriers.dpd, form: 1, .delayed, seit: 5)]
        }
        func ohneTage() -> [Shipment] {
            [sendung("demo.shoes", Carriers.dpd, form: 0, seit: 1), sendung("demo.book", Carriers.hermes, form: 3, seit: 2),
             sendung("demo.floorlamp", Carriers.gls, form: 5, seit: 3), kabel]
        }
        switch art {
        case "abholung": return [jacke()] + ohneTage()
        case "ohne": return ohneTage() + [sendung("demo.socks", Carriers.post, form: 2, seit: 6)]
        case "frist": return [jacke(frist: nil, code: "")] + ohneTage()
        case "letzter": return [jacke(frist: 0)] + ohneTage()
        case "langername":
            let geschenk = jacke()
            geschenk.title = T("demo.gift")
            return [geschenk] + ohneTage()
        case "tage3": return [jacke(frist: 2)] + ohneTage()
        case "tage14": return [jacke(frist: 13)] + ohneTage()
        case "drei":
            return [schuhe, sendung("demo.paper", Carriers.dhl, form: 1, .outForDelivery, erwartet: 0, seit: 1),
                    sendung("demo.teapot", Carriers.dhl, form: 5, .outForDelivery, erwartet: 0, seit: 0), jacke(),
                    abholung("demo.coffee", Carriers.dpd, form: 2, code: "7 041 556", ort: .parcelShop, adresse: "", frist: 7),
                    abholung("demo.ink", Carriers.gls, form: 0, code: "GX4 92K", ort: .parcelShop, adresse: "", frist: 10)]
                + ausnahmen() + [buecher, lampe, kabel]
        case "zwei":
            return [schuhe, sendung("demo.paper", Carriers.dhl, form: 1, .outForDelivery, erwartet: 0, seit: 1), jacke(), buecher, lampe, kabel]
        case "fuenf":
            return [schuhe, sendung("demo.paper", Carriers.dhl, form: 1, .outForDelivery, erwartet: 0, seit: 1),
                    sendung("demo.teapot", Carriers.dhl, form: 5, .outForDelivery, erwartet: 0, seit: 0),
                    sendung("demo.coffee", Carriers.dpd, form: 2, .outForDelivery, erwartet: 0, seit: 0),
                    sendung("demo.ink", Carriers.gls, form: 0, .outForDelivery, erwartet: 0, seit: 0), jacke(), buecher, lampe, kabel]
        case "problem":
            let alt = sendung("demo.gift", Carriers.dhl, form: 4, seit: 4)
            alt.record(.outForDelivery, at: tag(-1))
            return ausnahmen() + [alt, sendung("", Carriers.dhl, form: 4, seit: 3)]
        case "lang":
            let mitTag = [buecher, sendung("demo.gift", Carriers.dhl, form: 4, erwartet: 1), sendung("demo.coffee", Carriers.dpd, form: 2, erwartet: 1), lampe,
                          sendung("demo.sparepart", Carriers.postAT, form: 1, erwartet: 5), sendung("demo.backpack", Carriers.dhl, form: 5, erwartet: 6)]
            let ohneTag = [sendung("demo.tirebags", Carriers.ups, form: 5, .added, seit: 6), sendung("demo.ink", Carriers.gls, form: 0, seit: 7),
                           sendung("demo.rod", Carriers.gls, form: 4, seit: 8), sendung("demo.socks", Carriers.post, form: 2, seit: 9),
                           sendung("demo.phonecase", Carriers.amazon, form: 3, seit: 10), sendung("demo.teapot", Carriers.dhl, form: 1, seit: 11),
                           sendung("demo.shears", Carriers.hermes, form: 5, seit: 12), sendung("demo.calendar", Carriers.dhl, form: 0, seit: 13),
                           sendung("", Carriers.dhl, form: 4, seit: 14)]
            return [schuhe, jacke()] + ausnahmen() + mitTag + [kabel] + ohneTag
        default: return [schuhe, jacke(), buecher, lampe, kabel]
        }
    }

    private static func zugestellte() -> [Shipment] {
        let liste: [(String, Carrier, Int)] = [("demo.headphones", Carriers.dhl, 1), ("demo.dogfood", Carriers.hermes, 4), ("demo.lamp", Carriers.dpd, 7),
                                               ("demo.advent", Carriers.amazon, 22), ("demo.raincoat", Carriers.gls, 26), ("demo.bakingtin", Carriers.dhl, 41)]
        return liste.map { name, dienst, vor in
            let s = sendung(name, dienst, form: 0, .added, seit: vor + 3)
            s.record(.delivered, at: tag(-vor))
            return s
        }
    }

    private static func retouren(kleidFrist: Int) -> [ReturnCase] {
        let kleid = ReturnCase(title: T("demo.dress"), shop: "Modehaus Lindner", amount: 49.95, returnBy: tag(kleidFrist), createdAt: tag(-5))
        kleid.uuid = kennung(0)
        let stiefel = ReturnCase(title: T("demo.boots"), shop: "Schuhhaus Bremer", amount: 89.95, returnBy: tag(20), createdAt: tag(-8))
        stiefel.uuid = kennung(1)
        stiefel.sentAt = tag(-4)
        stiefel.refundBy = Ledger.defaultRefundBy(sentAt: tag(-4))
        let hemd = ReturnCase(title: T("demo.shirt"), shop: "Modehaus Lindner", amount: 19.99, returnBy: tag(-10), createdAt: tag(-20))
        hemd.sentAt = tag(-15)
        hemd.refundedAt = tag(-5)
        return [kleid, stiefel, hemd]
    }
}
