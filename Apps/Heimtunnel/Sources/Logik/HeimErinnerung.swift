import Foundation
import UserNotifications

/// „Zu Hause daran erinnern“: Wer die App im Café öffnet, kann dort nicht fertig einrichten. Eine Mitteilung am Abend um 19 Uhr, einmal. Sie liegt
/// nur bei iOS; ist ein Zuhause angelegt, verschwindet sie.
enum HeimErinnerung {
    static let mitteilungsID = "zuhause-einrichten"
    static let stunde = 19

    /// Heute um 19 Uhr. Ist das vorbei oder in weniger als 15 Minuten, morgen.
    static func zeitpunkt(ab jetzt: Date, kalender: Calendar = .current) -> Date {
        let abend = { (tag: Date) in kalender.date(bySettingHour: stunde, minute: 0, second: 0, of: tag) ?? tag }
        let heute = abend(jetzt)
        if heute.timeIntervalSince(jetzt) >= 15 * 60 { return heute }
        return abend(kalender.date(byAdding: .day, value: 1, to: jetzt) ?? jetzt)
    }

    /// Nur solange kein Zuhause da ist: Danach ist Homevia längst eingerichtet, und die Mitteilung stimmte nicht.
    static func wirdAngeboten(vorhanden: Int, bearbeitet: Bool) -> Bool { vorhanden == 0 && !bearbeitet }

    enum Ergebnis: Equatable {
        case geplant(Date)
        /// Mitteilungen sind für Homevia aus.
        case nichtErlaubt
        /// Erlaubt, aber iOS hat diese nicht angenommen.
        case nichtAngenommen

        var hinweisKey: String? {
            switch self {
            case .geplant: return nil
            case .nichtErlaubt: return "lost.blocked"
            case .nichtAngenommen: return "error.unknown"
            }
        }
    }

    /// Fragt iOS um Erlaubnis und plant.
    static func planen(jetzt: Date = Date(), zentrale: any Mitteilungszentrale = UNUserNotificationCenter.current()) async -> Ergebnis {
        guard await zentrale.erlaubnisFragen() else { return .nichtErlaubt }
        let teile = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: zeitpunkt(ab: jetzt))
        let inhalt = UNMutableNotificationContent()
        inhalt.title = T("start.button.setup")
        inhalt.body = T("setup.remind.notif")
        let ausloeser = UNCalendarNotificationTrigger(dateMatching: teile, repeats: false)
        do {
            try await zentrale.anlegen(UNNotificationRequest(identifier: mitteilungsID, content: inhalt, trigger: ausloeser))
        } catch {
            return .nichtAngenommen
        }
        guard let zeit = await geplant(zentrale) else { return .nichtAngenommen }
        return .geplant(zeit)
    }

    /// Was wirklich bei iOS liegt: Nur das zeigt die App an.
    static func geplant(_ zentrale: any Mitteilungszentrale = UNUserNotificationCenter.current()) async -> Date? {
        let alle = await zentrale.offene()
        let meine = alle.first { $0.identifier == mitteilungsID }
        return (meine?.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate()
    }

    static func loeschen() {
        let zentrale = UNUserNotificationCenter.current()
        zentrale.removePendingNotificationRequests(withIdentifiers: [mitteilungsID])
        zentrale.removeDeliveredNotifications(withIdentifiers: [mitteilungsID])
    }
}

/// Was die Erinnerung von der Mitteilungszentrale braucht; Tests setzen eine Attrappe ein.
protocol Mitteilungszentrale {
    func erlaubnisFragen() async -> Bool
    func anlegen(_ r: UNNotificationRequest) async throws
    func offene() async -> [UNNotificationRequest]
}

extension UNUserNotificationCenter: Mitteilungszentrale {
    func erlaubnisFragen() async -> Bool { (try? await requestAuthorization(options: [.alert, .sound])) ?? false }
    func anlegen(_ r: UNNotificationRequest) async throws { try await add(r) }
    func offene() async -> [UNNotificationRequest] { await pendingNotificationRequests() }
}

/// Der erste Versuch, Schritt für Schritt: Stand der Tunnel schon, ist er vorbei, und woran lag es?
@MainActor
struct ErsterVersuch: Equatable {
    private(set) var stand = false
    private(set) var vorbei = false
    /// Bleibt stehen, auch wenn „Unterwegs“ ihn nach einem Netzwechsel vergisst.
    private(set) var grund: String?

    mutating func zustand(_ alt: TunnelZustand, _ neu: TunnelZustand) {
        if neu == .verbunden { stand = true }
        if neu == .verbunden || neu == .verbindet { grund = nil }
        if alt == .verbindet || alt == .verbunden, neu != .verbunden, neu != .verbindet { vorbei = true }
    }

    mutating func fehler(_ key: String?) { if let key { grund = key } }

    mutating func niemandWartet() { vorbei = true }

    func licht(_ z: TunnelZustand, _ angelegt: TunnelBedienung.Angelegt) -> ErstesLicht {
        if angelegt == .pausiert, z != .verbunden, z != .verbindet { return .pausiert }
        return ErstesLicht.von(z, fehler: grund != nil, liefSchon: angelegt == .gespeichert, vorbei: vorbei, stand: stand)
    }

    /// Hängt vom Netz ab; alles andere (Kennwort, Angaben) stimmt in jedem Netz.
    private static let netzbedingt: Set<String> = ["error.net.none", "error.server.noanswer", "error.server.notfound", "error.connection.failed"]

    /// Warum es nicht ging. Der Satz über das eigene WLAN nur, wenn der Router im WLAN nicht antwortet; ein falsches Kennwort heißt immer so.
    static func warum(_ grund: String?, netz: NetzArt?, wireGuard: Bool, haelt: Bool) -> String {
        let key = grund ?? "error.connection.failed"
        let satz: String
        if key == "error.net.none" || (netz == .keines && netzbedingt.contains(key)) {
            satz = T("setup.done.nonet")
        } else if key == "error.server.noanswer" {
            let t = StartAnsicht.fehlerTexte(key, wireGuard: wireGuard)
            satz = netz == .wlan ? T("setup.done.notyet") : T(t.titel) + ". " + T(t.satz)
        } else {
            satz = T(key)
        }
        return haelt ? satz + " " + T("setup.done.brake") : satz
    }
}

/// Wie die erste Verbindung nach dem Einrichten ausgeht. Rein, testbar.
enum ErstesLicht: Equatable, CaseIterable {
    /// Homevia probiert es gerade.
    case versucht
    /// Der Tunnel steht wirklich: Erst jetzt gibt es Grün und Licht.
    case steht
    /// Es kam keine Verbindung zustande.
    case nichtJetzt
    /// Beim Einrichten lief schon ein anderer Tunnel: Über das neue Zuhause ist nur bekannt, dass es eingerichtet ist.
    case nurEingerichtet
    /// Er stand schon und ist seitdem beendet.
    case wiederGetrennt
    /// Der Auto-Schutz ist pausiert, darum verbindet Homevia nicht von selbst.
    case pausiert

    /// `vorbei`: Der Versuch hat geendet oder nie begonnen. `stand`: Der Tunnel stand auf dieser Seite schon einmal.
    static func von(_ z: TunnelZustand, fehler: Bool, liefSchon: Bool, vorbei: Bool, stand: Bool = false) -> ErstesLicht {
        if liefSchon { return .nurEingerichtet }
        switch z {
        case .verbunden: return .steht
        case .verbindet: return .versucht
        case .aus, .nichtEingerichtet, .trennt:
            if stand { return .wiederGetrennt }
            return fehler || vorbei ? .nichtJetzt : .versucht
        }
    }

    var titelKey: String { self == .steht ? "setup.done.on" : "setup.done.ready" }

    var satzKey: String? {
        switch self {
        case .versucht: return "setup.done.trying"
        case .nichtJetzt: return "setup.done.notyet"
        case .steht: return "setup.done.end"
        case .nurEingerichtet: return "setup.done.saved"
        case .wiederGetrennt: return "setup.done.ended"
        case .pausiert: return "setup.done.paused"
        }
    }
}
