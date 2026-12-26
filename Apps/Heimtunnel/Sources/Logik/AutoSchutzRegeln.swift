import Foundation
import NetworkExtension

/// Eine Regel in einfacher Form – unabhängig von NetworkExtension, damit Tests sie direkt vergleichen können.
/// Reihenfolge zählt: iOS nimmt die erste passende Regel.
enum SchutzRegel: Equatable {
    /// In diesen WLANs Tunnel trennen (vertraute Netze, z. B. zu Hause).
    case trennenInWLANs([String])
    /// In allen anderen WLANs Tunnel aufbauen.
    case verbindenImWLAN
    /// Im Mobilfunk Tunnel aufbauen.
    case verbindenImMobilfunk
    /// Im Mobilfunk nichts ändern (weder auf- noch abbauen).
    case mobilfunkIgnorieren
    /// In diesen WLANs (nil: in jedem) Tunnel aufbauen, wenn Apples Prüfseite antwortet, also niemand mehr eine Anmeldung verlangt.
    case verbindenWennFrei([String]?)
    /// In diesen WLANs (nil: in jedem) nichts ändern.
    case ruhenImWLAN([String]?)
}

/// Baut aus den Einstellungen die iOS-Regeln „bei Bedarf verbinden“ (SOLL „Technik“, Auto-Schutz).
enum AutoSchutzRegeln {
    /// Reine Beschreibung. Leer, wenn der Auto-Schutz aus ist.
    static func beschreibung(_ e: AutoSchutzEinstellungen) -> [SchutzRegel] {
        guard e.aktiv else { return [] }
        var regeln: [SchutzRegel] = []
        let vertraut = e.bereinigteWLANs
        if !vertraut.isEmpty { regeln.append(.trennenInWLANs(vertraut)) }
        regeln.append(.verbindenImWLAN)
        regeln.append(e.mobilfunkSchuetzen ? .verbindenImMobilfunk : .mobilfunkIgnorieren)
        return regeln
    }

    /// Regeln, solange sich jemand im WLAN `wlan` anmeldet (nil: Name unbekannt, dann gilt es für jedes fremde WLAN). Nur dieses WLAN ruht,
    /// und nur, bis Apples Prüfseite antwortet; alle anderen Regeln bleiben. iOS sieht bei jedem Netzwechsel nach und nimmt die erste passende
    /// Regel (developer.apple.com, NEOnDemandRule.probeURL und .ssidMatch, gelesen 25.12.2026).
    static func waehrendAnmeldung(_ e: AutoSchutzEinstellungen, wlan: String?) -> [SchutzRegel] {
        let namen = wlan.map { [$0] }
        var regeln = beschreibung(e)
        guard let stelle = regeln.firstIndex(of: .verbindenImWLAN) else { return regeln }
        regeln.insert(contentsOf: [.verbindenWennFrei(namen), .ruhenImWLAN(namen)], at: stelle)
        return regeln
    }

    static func verbindetImMobilfunk(_ regeln: [NEOnDemandRule]?) -> Bool {
        regeln?.contains { $0 is NEOnDemandRuleConnect && $0.interfaceTypeMatch == .cellular } == true
    }

    static func hatAusnahme(_ regeln: [NEOnDemandRule]?) -> Bool { regeln?.contains { $0.probeURL != nil } == true }

    /// Verschlüsselt, anders als `WLANPruefung.pruefSeite`: Eine Anmeldeseite kann diese Antwort nicht vortäuschen.
    static let freiProbe = URL(string: "https://captive.apple.com/hotspot-detect.html")

    /// Dieselben Regeln als NetworkExtension-Objekte für `NEVPNManager.onDemandRules`.
    static func regeln(_ e: AutoSchutzEinstellungen) -> [NEOnDemandRule] {
        beschreibung(e).map(onDemandRegel)
    }

    static func onDemandRegel(_ r: SchutzRegel) -> NEOnDemandRule {
        switch r {
        case .trennenInWLANs(let namen):
            let rule = NEOnDemandRuleDisconnect()
            rule.interfaceTypeMatch = .wiFi
            rule.ssidMatch = namen
            return rule
        case .verbindenImWLAN:
            let rule = NEOnDemandRuleConnect()
            rule.interfaceTypeMatch = .wiFi
            return rule
        case .verbindenImMobilfunk:
            let rule = NEOnDemandRuleConnect()
            rule.interfaceTypeMatch = .cellular
            return rule
        case .mobilfunkIgnorieren:
            let rule = NEOnDemandRuleIgnore()
            rule.interfaceTypeMatch = .cellular
            return rule
        case .verbindenWennFrei(let namen):
            // Ohne Prüfseite wäre es eine gewöhnliche Verbinden-Regel, und die Anmeldung hinge fest.
            guard let probe = freiProbe else { return onDemandRegel(.ruhenImWLAN(namen)) }
            let rule = NEOnDemandRuleConnect()
            rule.interfaceTypeMatch = .wiFi
            rule.ssidMatch = namen
            rule.probeURL = probe
            return rule
        case .ruhenImWLAN(let namen):
            let rule = NEOnDemandRuleIgnore()
            rule.interfaceTypeMatch = .wiFi
            rule.ssidMatch = namen
            return rule
        }
    }
}

/// Verkehrs-Regeln für den Tunnel selbst (rein, testbar). Gilt nur mit Plus, weil sie am Auto-Schutz hängt.
struct TunnelVerkehr: Equatable {
    /// Gesamter Verkehr nur durch den Tunnel (`includeAllNetworks`).
    var allesDurchTunnel: Bool
    /// Geräte im selben WLAN (Drucker, Fernseher) bleiben erreichbar (`excludeLocalNetworks`).
    var lokalesNetzFrei: Bool

    static let normal = TunnelVerkehr(allesDurchTunnel: false, lokalesNetzFrei: false)

    /// `nurHeimnetz`: Der Tunnel nimmt nur das Heimnetz an. Die Notbremse schickte trotzdem alles hinein: kein Internet. Darum dort nie.
    static func aus(_ e: AutoSchutzEinstellungen?, nurHeimnetz: Bool = false) -> TunnelVerkehr {
        guard let e, e.notbremse, !nurHeimnetz else { return .normal }
        return TunnelVerkehr(allesDurchTunnel: true, lokalesNetzFrei: true)
    }

    func anwenden(auf p: NEVPNProtocol) {
        p.includeAllNetworks = allesDurchTunnel
        p.excludeLocalNetworks = lokalesNetzFrei
    }
}
