import Foundation
import PhotoCore
import SwiftData

/// Beispieldaten für Bildschirmfotos in der CI (`-seedDemo YES`, Auswahl mit `-demo`). Gespeichert wird dabei nur im Arbeitsspeicher.
@MainActor
enum DemoData {
    /// Arten: "" = heute kommt etwas · eins = nur ein Paket, heute · heute3 = drei heute · fuenf = fünf heute · abholung = nichts heute, keine Termine · zweiabholen, drei = zwei, drei Abholungen ·
    /// lang = lange Liste · ohne = keine Termine · problem = nur Ausnahmen · problemname = Problem mit langem Namen · frist = Abholung ohne Code und Tag ·
    /// ohnefrist = Code ohne Tag · nachbar = beim Nachbarn · letzter = letzter Abholtag · langername = Abholung mit langem Namen ·
    /// tage3, tage14 = so viele Tage bleiben mit heute.
    /// Retouren: "" = eine Woche Zeit · frist2 = zwei Tage · zwei = zwei abzuschicken · geld = zwei abgeschickt · weg = alles abgeschickt · verpasst · ueberfaellig (geschätzter Geldtag vorbei) · eigenertag (selbst eingetragener vorbei) · ohnefrist.
    static func seed(into context: ModelContext, art: String = "", retouren welche: String = "", code: String = "") {
        guard ((try? context.fetchCount(FetchDescriptor<Shipment>())) ?? 0) == 0 else { return }
        for s in offene(art) + zugestellte() { context.insert(s) }
        // Startargumente haben keine Leerzeichen: „4829_1376“.
        if !code.isEmpty { for s in (try? context.fetch(FetchDescriptor<Shipment>())) ?? [] where s.needsPickup { s.pickupCode = code.replacingOccurrences(of: "_", with: " ") } }
        for r in retouren(welche) { context.insert(r) }
        try? context.save()
    }

    /// Tag mit fester Uhrzeit vor 9:41, der Uhr auf den Fotos. Ohne Angabe 7:05.
    private static func tag(_ n: Int, _ stunde: Int = 7, _ minute: Int = 5) -> Date {
        let tag = TextLanguage.calendar.date(byAdding: .day, value: n, to: .now) ?? .now
        return TextLanguage.calendar.date(bySettingHour: stunde, minute: minute, second: 0, of: tag) ?? tag
    }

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
        let id = kennung(form)
        // Am selben Tag Eingetragenes behält seine Reihenfolge: je Sendung eine Sekunde später.
        let s = Shipment(number: nummern[dienst.id] ?? "00340434161234564418", carrierID: dienst.id,
                         title: schluessel.isEmpty ? "" : T(schluessel), createdAt: tag(-seit).addingTimeInterval(Double(zaehler)))
        s.uuid = id
        if stand != .added {
            // Erst heute Eingetragenes war auch erst heute unterwegs.
            s.record(.inTransit, at: tag(-min(1, seit), 7, 30))
            let heute = stand == .outForDelivery || stand == .pickupReady
            if stand != .inTransit { s.record(stand, at: tag(heute ? 0 : -min(1, seit), 8, 12)) }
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
        let papier = sendung("demo.paper", Carriers.dhl, form: 1, .outForDelivery, erwartet: 0, seit: 1)
        let kanne = sendung("demo.teapot", Carriers.hermes, form: 5, .outForDelivery, erwartet: 0, seit: 0)
        let kaffee = abholung("demo.coffee", Carriers.dpd, form: 2, code: "7 041 556", ort: .parcelShop, adresse: "", frist: 7)
        let tinte = abholung("demo.ink", Carriers.gls, form: 0, code: "GX4 92K", ort: .parcelShop, adresse: "", frist: 10)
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
        case "eins": return [schuhe]
        case "abholung": return [jacke()] + ohneTage()
        case "ohne": return ohneTage() + [sendung("demo.socks", Carriers.post, form: 2, seit: 6)]
        case "frist": return [jacke(frist: nil, code: "")] + ohneTage()
        case "ohnefrist": return [jacke(frist: nil)] + ohneTage()
        case "nachbar":
            let nebenan = jacke(code: "")
            nebenan.pickupPlace = .neighbour
            nebenan.pickupAddress = ""
            return [nebenan] + ohneTage()
        case "letzter": return [jacke(frist: 0)] + ohneTage()
        case "langername":
            let geschenk = jacke()
            geschenk.title = T("demo.gift")
            return [geschenk] + ohneTage()
        case "tage3": return [jacke(frist: 2)] + ohneTage()
        case "tage14": return [jacke(frist: 13)] + ohneTage()
        case "heute3": return [schuhe, papier, kanne, jacke(), buecher]
        case "zweiabholen": return [jacke(), kaffee, schuhe, buecher]
        case "drei": return [schuhe, papier, kanne, jacke(), kaffee, tinte] + ausnahmen() + [buecher, lampe, kabel]
        case "fuenf":
            return [schuhe, papier, kanne,
                    sendung("demo.coffee", Carriers.dpd, form: 2, .outForDelivery, erwartet: 0, seit: 0),
                    sendung("demo.ink", Carriers.gls, form: 0, .outForDelivery, erwartet: 0, seit: 0), jacke(), buecher, lampe, kabel]
        case "problem":
            // Seit vorgestern überfällig und damit das Älteste: Es steht im Kopf.
            let alt = sendung("demo.gift", Carriers.dhl, form: 4, .added, erwartet: -2, seit: 6)
            alt.record(.inTransit, at: tag(-3))
            alt.record(.outForDelivery, at: tag(-2))
            return ausnahmen() + [alt, sendung("", Carriers.dhl, form: 4, seit: 3)]
        case "problemname":
            let post = Shipment(number: "00340434161234564418", carrierID: Carriers.post.id, title: T("demo.gift"), createdAt: tag(-5))
            post.uuid = kennung(4)
            post.record(.inTransit, at: tag(-3))
            post.record(.problem, at: tag(-2))
            return [post]
        case "lang":
            let mitTag = [buecher, sendung("demo.gift", Carriers.dhl, form: 4, erwartet: 1), lampe,
                          sendung("demo.sparepart", Carriers.postAT, form: 1, erwartet: 5), sendung("demo.backpack", Carriers.dhl, form: 5, erwartet: 6)]
            let ohneTag = [sendung("demo.tirebags", Carriers.ups, form: 5, .added, seit: 6), sendung("demo.rod", Carriers.gls, form: 4, seit: 8), sendung("demo.socks", Carriers.post, form: 2, seit: 9),
                           sendung("demo.phonecase", Carriers.amazon, form: 3, seit: 10), sendung("demo.teapot", Carriers.dhl, form: 1, seit: 11),
                           sendung("demo.shears", Carriers.hermes, form: 5, seit: 12), sendung("demo.calendar", Carriers.dhl, form: 0, seit: 13),
                           sendung("", Carriers.dhl, form: 4, seit: 14)]
            return [schuhe, jacke(), kaffee, tinte] + ausnahmen() + mitTag + [kabel] + ohneTag
        default: return [schuhe, jacke(), buecher, lampe, kabel]
        }
    }

    private static func zugestellte() -> [Shipment] {
        let liste: [(String, Carrier, Int)] = [("demo.headphones", Carriers.dhl, 1), ("demo.dogfood", Carriers.hermes, 4), ("demo.lamp", Carriers.dpd, 7),
                                               ("demo.advent", Carriers.amazon, 22), ("demo.raincoat", Carriers.gls, 26), ("demo.bakingtin", Carriers.dhl, 41)]
        return liste.map { name, dienst, vor in
            let s = sendung(name, dienst, form: 2, .added, seit: vor + 3)
            s.record(.inTransit, at: tag(-vor - 1))
            s.record(.delivered, at: tag(-vor))
            return s
        }
    }

    private static func retouren(_ art: String) -> [ReturnCase] {
        let fristen: [String: Int] = ["frist2": 2, "zwei": 2, "verpasst": -2]
        let kleid = ReturnCase(title: T("demo.dress"), shop: "Modehaus Lindner", amount: 49.95, returnBy: art == "ohnefrist" ? nil : tag(fristen[art] ?? 7), createdAt: tag(-5))
        kleid.uuid = kennung(0)
        func geschickt(_ name: String, _ laden: String, _ betrag: Double, form: UInt8, vor tage: Int) -> ReturnCase {
            let r = ReturnCase(title: T(name), shop: laden, amount: betrag, returnBy: tag(20), createdAt: tag(-tage - 4))
            r.uuid = kennung(form)
            r.sentAt = tag(-tage)
            r.refundBy = Ledger.defaultRefundBy(sentAt: tag(-tage))
            return r
        }
        let stiefel = geschickt("demo.boots", "Schuhhaus Bremer", 89.95, form: 4, vor: art == "ueberfaellig" || art == "eigenertag" ? 18 : 4)
        if art == "eigenertag" { stiefel.refundBy = Ledger.noon(tag(-3)) }
        let hoerer = geschickt("demo.headphones", "Klangwerk", 79.90, form: 1, vor: 2)
        let jacke = ReturnCase(title: T("demo.raincoat"), shop: "Nordwind", amount: 64, returnBy: tag(12), createdAt: tag(-3))
        jacke.uuid = kennung(5)
        let hemd = geschickt("demo.shirt", "Modehaus Lindner", 19.99, form: 2, vor: 15)
        hemd.refundedAt = tag(-5)
        switch art {
        case "zwei": return [kleid, jacke, stiefel, hemd]
        case "geld": return [kleid, stiefel, hoerer, hemd]
        case "weg", "ueberfaellig", "eigenertag": return [stiefel, hoerer, hemd]
        default: return [kleid, stiefel, hemd]
        }
    }
}
