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
