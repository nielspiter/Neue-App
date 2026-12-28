import AppIntents
import UIKit

/// „Nach Hause tunneln“ und „Trennen“ für Siri, die Kurzbefehle-App, Spotlight und (über einen Kurzbefehl) Kontrollzentrum und Widget.
/// Dieselben Handgriffe wie die Knöpfe auf „Unterwegs“, ohne die App zu öffnen. Die Antwort sagt nur, was iOS gemeldet hat.
@MainActor
enum Kurzbefehl {
    enum Ergebnis: Equatable {
        case steht(String), standSchon(String), verbindet(String)
        /// `pausiert`: Der Auto-Schutz ruht nun wie nach dem Knopf „Trennen“.
        case getrennt(pausiert: Bool)
        case keinTunnel
        /// Text-Schlüssel.
        case fehler(String)

        /// Antwort in der Sprache der App.
        var text: String {
            switch self {
            case .steht(let name): return T("intent.connect.done", name)
            case .standSchon(let name): return T("intent.connect.already", name)
            case .verbindet(let name): return T("intent.connect.pending", name)
            case .getrennt(let pausiert): return T(pausiert ? "intent.disconnect.paused" : "intent.disconnect.done")
            case .keinTunnel: return T("intent.disconnect.none")
            case .fehler(let key): return T(key)
            }
        }

        var istFehler: Bool {
            if case .fehler = self { return true }
            return false
        }
    }

    /// `vorne`: Ist die App gerade zu sehen? Liegt sie im Hintergrund, hält iOS sie danach wieder an: Was dann endet, hat sie nicht gesehen.
    static func verbinden(daten: AppDaten, tunnel: TunnelController, plus: PlusStore, frist: TimeInterval = 12,
                          vorne: @escaping @MainActor () -> Bool = { Kurzbefehl.appIstVorne() }) async -> Ergebnis {
        guard let home = daten.aktivesZuhause else { return .fehler("intent.error.nohome") }
        await lesen(daten: daten, tunnel: tunnel, plus: plus, vorne: vorne)
        defer { tunnel.imHintergrund = !vorne() }
        // iOS kennt noch kein VPN von Homevia und müsste erst fragen. Das geht nur in der App.
        guard tunnel.eingerichteteID != nil else { return .fehler("intent.error.open") }
        if tunnel.zustand == .verbunden, tunnel.laufendeID == home.id, tunnel.zugangOffen != home.id { return .standSchon(home.name) }
        await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus)
        let schluss = Date().addingTimeInterval(frist)
        repeat {
            if let key = tunnel.fehlerKey { return .fehler(key) }
            if tunnel.zustand == .verbunden { return .steht(home.name) }
            try? await Task.sleep(nanoseconds: 200_000_000)
        } while Date() < schluss && !Task.isCancelled
        if let key = tunnel.fehlerKey { return .fehler(key) }
        switch tunnel.zustand {
        case .verbunden: return .steht(home.name)
        case .verbindet: return .verbindet(home.name)
        case .aus, .nichtEingerichtet, .trennt: return .fehler("error.connection.failed")
        }
    }

    static func trennen(daten: AppDaten, tunnel: TunnelController, plus: PlusStore, frist: TimeInterval = 5,
                        vorne: @escaping @MainActor () -> Bool = { Kurzbefehl.appIstVorne() }) async -> Ergebnis {
        await lesen(daten: daten, tunnel: tunnel, plus: plus, vorne: vorne)
        defer { tunnel.imHintergrund = !vorne() }
        // Ohne Tunnel gibt es nichts zu trennen; der Auto-Schutz bleibt dann, wie er ist.
        guard tunnel.zustand != .aus, tunnel.zustand != .nichtEingerichtet else { return .keinTunnel }
        await tunnel.trennen()
        if let key = tunnel.fehlerKey { return .fehler(key) }
        let schluss = Date().addingTimeInterval(frist)
        while tunnel.zustand != .aus, tunnel.zustand != .nichtEingerichtet {
            guard Date() < schluss, !Task.isCancelled else { return .fehler("intent.error.stop") }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        return .getrennt(pausiert: tunnel.autoPausiert)
    }

    /// Erst lesen, was bei iOS steht. Was seit dem letzten Mal geschah, hat die App im Hintergrund nicht gesehen; ab hier sieht sie zu.
    private static func lesen(daten: AppDaten, tunnel: TunnelController, plus: PlusStore, vorne: @MainActor () -> Bool) async {
        TunnelBedienung.verdrahten(daten: daten, tunnel: tunnel, plus: plus)
        if !vorne() { tunnel.imHintergrund = true }
        await tunnel.laden()
        tunnel.imHintergrund = false
    }

    static func appIstVorne() -> Bool { UIApplication.shared.applicationState != .background }
}

/// Der Satz, den Siri oder die Kurzbefehle-App bei einem Fehler zeigt. So hält auch eine Automation an, statt ohne Tunnel weiterzumachen.
struct KurzbefehlFehler: Error, CustomLocalizedStringResourceConvertible {
    let text: String
    var localizedStringResource: LocalizedStringResource { "\(text)" }
}

struct NachHauseTunnelnIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.connect.title"
    static var description = IntentDescription("intent.connect.description")
    static var openAppWhenRun: Bool = false
    /// Nur am entsperrten iPhone: Den Schutz schaltet niemand vom Sperrbildschirm aus um.
    static var authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let ergebnis = await Kurzbefehl.verbinden(daten: AppBestand.daten, tunnel: AppBestand.tunnel, plus: AppBestand.plus)
        if ergebnis.istFehler { throw KurzbefehlFehler(text: ergebnis.text) }
        return .result(dialog: "\(ergebnis.text)")
    }
}

struct TunnelTrennenIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.disconnect.title"
    static var description = IntentDescription("intent.disconnect.description")
    static var openAppWhenRun: Bool = false
    static var authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let ergebnis = await Kurzbefehl.trennen(daten: AppBestand.daten, tunnel: AppBestand.tunnel, plus: AppBestand.plus)
        if ergebnis.istFehler { throw KurzbefehlFehler(text: ergebnis.text) }
        return .result(dialog: "\(ergebnis.text)")
    }
}

/// Fertige Kurzbefehle ohne Einrichtung, Sätze für Siri in allen Sprachen der App.
struct HomeviaKurzbefehle: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: NachHauseTunnelnIntent(),
            phrases: [
                "Nach Hause tunneln mit \(.applicationName)",
                "\(.applicationName) verbinden",
                "Tunnel home with \(.applicationName)",
                "Connect \(.applicationName)",
                "Connecter \(.applicationName)",
                "Conectar \(.applicationName)",
                "Connetti \(.applicationName)",
                "Ligar \(.applicationName)",
                "Verbind \(.applicationName)",
                "Połącz \(.applicationName)"
            ],
            shortTitle: "intent.connect.title",
            systemImageName: "house"
        )
        AppShortcut(
            intent: TunnelTrennenIntent(),
            phrases: [
                "\(.applicationName) trennen",
                "Tunnel trennen mit \(.applicationName)",
                "Disconnect \(.applicationName)",
                "Déconnecter \(.applicationName)",
                "Desconectar \(.applicationName)",
                "Disconnetti \(.applicationName)",
                "Desligar \(.applicationName)",
                "Verbreek \(.applicationName)",
                "Rozłącz \(.applicationName)"
            ],
            shortTitle: "intent.disconnect.title",
            systemImageName: "xmark.circle"
        )
    }
}
