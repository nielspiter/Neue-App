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

    /// Fragt iOS um Erlaubnis und plant. nil: Mitteilungen sind für Homevia nicht erlaubt, oder iOS hat sie nicht angenommen.
    static func planen(jetzt: Date = Date()) async -> Date? {
        let zentrale = UNUserNotificationCenter.current()
        guard (try? await zentrale.requestAuthorization(options: [.alert, .sound])) == true else { return nil }
        let teile = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: zeitpunkt(ab: jetzt))
        let inhalt = UNMutableNotificationContent()
        inhalt.title = T("start.button.setup")
        inhalt.body = T("setup.remind.notif")
        let ausloeser = UNCalendarNotificationTrigger(dateMatching: teile, repeats: false)
        try? await zentrale.add(UNNotificationRequest(identifier: mitteilungsID, content: inhalt, trigger: ausloeser))
        return await geplant()
    }

    /// Was wirklich bei iOS liegt: Nur das zeigt die App an.
    static func geplant() async -> Date? {
        let alle = await UNUserNotificationCenter.current().pendingNotificationRequests()
        let meine = alle.first { $0.identifier == mitteilungsID }
        return (meine?.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate()
    }

    static func loeschen() {
        let zentrale = UNUserNotificationCenter.current()
        zentrale.removePendingNotificationRequests(withIdentifiers: [mitteilungsID])
        zentrale.removeDeliveredNotifications(withIdentifiers: [mitteilungsID])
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

    /// `vorbei`: Der Versuch hat geendet oder nie begonnen.
    static func von(_ z: TunnelZustand, fehler: Bool, liefSchon: Bool, vorbei: Bool) -> ErstesLicht {
        if liefSchon { return .nurEingerichtet }
        switch z {
        case .verbunden: return .steht
        case .verbindet: return .versucht
        case .aus, .nichtEingerichtet, .trennt: return fehler || vorbei ? .nichtJetzt : .versucht
        }
    }

    var titelKey: String { self == .steht ? "setup.done.on" : "setup.done.ready" }

    var satzKey: String? {
        switch self {
        case .versucht: return "setup.done.trying"
        case .nichtJetzt: return "setup.done.notyet"
        case .steht: return "setup.done.end"
        case .nurEingerichtet: return nil
        }
    }
}
