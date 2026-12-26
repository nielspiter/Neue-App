import Foundation
import UserNotifications

/// Zeigt eine Mitteilung auf diesem iPhone und nimmt sie wieder weg. In Tests eine Attrappe.
protocol MeldeZentrale {
    func zeigen(_ text: Ausfallmeldung.Text)
    func zurueckziehen()
}

/// „Tunnel beendet“: Gibt die Erweiterung einen abgerissenen Tunnel auf, surft das iPhone ohne Schutz weiter. Das sagt diese Mitteilung, auch
/// wenn die App zu ist. Sie entsteht auf dem iPhone, nichts geht hinaus. Diese Datei gehört zu App und Erweiterung.
/// - Nur wenn der Nutzer es wollte: Dann liegt der Satz in seiner Sprache in der gemeinsamen Ablage (die Erweiterung hat keine Texte).
/// - Einmal je Ausfall: Der Merker bleibt, bis das Zuhause wieder antwortet; dann verschwindet auch die Mitteilung.
/// - Nie nach Trennen von Hand und nie, wo die Notbremse das Internet wirklich anhält (`haeltAn`): Da surft niemand ohne Schutz.
enum Ausfallmeldung {
    struct Text: Codable, Equatable {
        var titel: String
        var satz: String
    }

    /// Wie der Tunnel endete.
    enum Ende { case aufgegeben, getrennt }

    static let kennung = "tunnel-ausfall"
    /// Einstellung: der Satz, den der Nutzer bekommen will. Fehlt er, kommt keine Mitteilung.
    static let textKonto = "ausfalltext"
    /// Merker: Dieser Ausfall ist schon gemeldet.
    static let merkerKonto = "ausfallgemeldet"

    static var zentrale: MeldeZentrale = IPhoneZentrale()

    // MARK: Einstellung (App)

    static var istAn: Bool { VerbindungsProtokoll.daten(textKonto) != nil }

    static func einschalten(_ text: Text) {
        guard let data = try? JSONEncoder().encode(text) else { return }
        VerbindungsProtokoll.ablegen(data, konto: textKonto)
    }

    static func ausschalten() {
        VerbindungsProtokoll.loeschen(textKonto)
        vergessen()
    }

    // MARK: Ablauf (Erweiterung)

    /// Steht so in der VPN-Konfiguration: Der Auto-Schutz greift auch im Mobilfunk.
    static let mobilMerker = "auchMobilfunk"

    /// Notbremse, Auto-Schutz und Mobilfunk, wie sie bei iOS stehen. Die App legt sie nach jedem gelungenen Schreiben und bei jedem Öffnen ab,
    /// die Erweiterung liest sie beim Aufgeben: Ein Tunnel steht oft Stunden, und wer dazwischen einen Schalter umlegt, soll trotzdem richtig
    /// Bescheid bekommen.
    struct Schalter: Codable, Equatable {
        var notbremse: Bool
        var automatisch: Bool
        var auchMobil: Bool
    }

    static let schalterKonto = "ausfallschalter"

    static var schalter: Schalter? {
        VerbindungsProtokoll.daten(schalterKonto).flatMap { try? JSONDecoder().decode(Schalter.self, from: $0) }
    }

    static func merken(_ neu: Schalter) {
        guard neu != schalter, let data = try? JSONEncoder().encode(neu) else { return }
        VerbindungsProtokoll.ablegen(data, konto: schalterKonto)
    }

    static func haeltAn(_ s: Schalter, netz: NetzArt) -> Bool {
        haeltAn(notbremse: s.notbremse, automatisch: s.automatisch, auchMobil: s.auchMobil, netz: netz)
    }

    /// Hält iOS das Internet weiter an, wenn die Erweiterung aufgibt? Nur mit Notbremse und nur, wo iOS den Tunnel gleich wieder von selbst
    /// aufbaut. In einem vertrauten WLAN trennt iOS schon selbst; seinen Namen kennt die Erweiterung nicht.
    static func haeltAn(notbremse: Bool, automatisch: Bool, auchMobil: Bool, netz: NetzArt) -> Bool {
        guard notbremse, automatisch else { return false }
        switch netz {
        case .wlan: return true
        case .mobilfunk: return auchMobil
        case .kabel, .keines: return false
        }
    }

    static func beendet(_ ende: Ende, angehalten: Bool) {
        guard ende == .aufgegeben, !angehalten, VerbindungsProtokoll.daten(merkerKonto) == nil,
              let text = VerbindungsProtokoll.daten(textKonto).flatMap({ try? JSONDecoder().decode(Text.self, from: $0) }) else { return }
        VerbindungsProtokoll.ablegen(Data([1]), konto: merkerKonto)
        zentrale.zeigen(text)
    }

    /// Das Zuhause antwortet wieder (belegter Handschlag), oder die Merkzettel werden gelöscht.
    static func vergessen() {
        guard VerbindungsProtokoll.daten(merkerKonto) != nil else { return }
        VerbindungsProtokoll.loeschen(merkerKonto)
        zentrale.zurueckziehen()
    }

    private struct IPhoneZentrale: MeldeZentrale {
        func zeigen(_ text: Text) {
            let inhalt = UNMutableNotificationContent()
            inhalt.title = text.titel
            inhalt.body = text.satz
            inhalt.sound = .default
            UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: kennung, content: inhalt, trigger: nil))
        }

        func zurueckziehen() {
            let zentrale = UNUserNotificationCenter.current()
            zentrale.removePendingNotificationRequests(withIdentifiers: [kennung])
            zentrale.removeDeliveredNotifications(withIdentifiers: [kennung])
        }
    }
}
