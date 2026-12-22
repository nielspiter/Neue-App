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
