import Foundation

/// Art des Tunnels. IPSec und IKEv2 baut iOS selbst; WireGuard läuft über die eigene Packet-Tunnel-Erweiterung (Tunnel/).
enum TunnelArt: String, Codable, CaseIterable, Identifiable {
    /// FRITZ!Box-VPN mit IPSec (IKEv1, Gruppenname + gemeinsamer Schlüssel + Benutzer/Kennwort „XAuth“).
    case fritzIPSec
    /// Eigener Server oder Router mit IKEv2 (Benutzer/Kennwort).
    case ikev2
    /// WireGuard (FRITZ!OS 7.50+ oder eigener Router): Einstellungen per QR-Code/Datei, Text im Schlüsselbund (`passwortRef`).
    case wireGuard

    /// Text-Schlüssel für die Art (Zuhause-Liste, Einrichten).
    var textKey: String {
        switch self {
        case .fritzIPSec: return "kind.fritz"
        case .ikev2: return "kind.ikev2"
        case .wireGuard: return "kind.wireguard"
        }
    }

    var id: String { rawValue }
}

/// Verweis auf einen Eintrag im Schlüsselbund des Geräts. Das Geheimnis selbst steht nie in der JSON-Datei.
struct KeychainRef: Codable, Equatable, Hashable {
    let account: String
}

/// Ein „Zuhause“: der Router (oder Server), zu dem der Tunnel führt.
struct HomeTunnel: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var name: String
    var art: TunnelArt
    /// MyFRITZ!-Adresse oder DynDNS-Name, z. B. "abc123.myfritz.net".
    var serverAdresse: String
    /// Benutzername (FRITZ!Box-Benutzer bzw. IKEv2-Konto).
    var konto: String
    /// FRITZ!Box: Gruppenname (meist gleich dem Benutzernamen). IKEv2: Kennung des Servers (Remote-ID).
    var gruppe: String
    /// Kennwort des Kontos – nur als Schlüsselbund-Verweis. Bei WireGuard: die ganze Konfiguration (wg-quick-Text).
    var passwortRef: KeychainRef?
    /// Gemeinsamer Schlüssel (Shared Secret, nur IPSec) – nur als Schlüsselbund-Verweis.
    var geheimnisRef: KeychainRef?
    var angelegt: Date
    /// WireGuard: true = nur das Heimnetz läuft durch den Tunnel, das Internet direkt. nil = alles oder (ältere Einträge) unbekannt.
    var nurHeimnetz: Bool?
    /// WireGuard: true = IPv4 und IPv6 laufen nachweislich durch den Tunnel. nil bei IPSec/IKEv2: Dort bestimmt es der Router, die App erfährt es nicht.
    var vollerTunnel: Bool?

    init(id: UUID = UUID(), name: String, art: TunnelArt, serverAdresse: String, konto: String, gruppe: String,
         passwortRef: KeychainRef? = nil, geheimnisRef: KeychainRef? = nil, angelegt: Date = Date()) {
        self.id = id
        self.name = name
        self.art = art
        self.serverAdresse = serverAdresse
        self.konto = konto
        self.gruppe = gruppe
        self.passwortRef = passwortRef
        self.geheimnisRef = geheimnisRef
        self.angelegt = angelegt
    }

    /// Zuhause aus geprüften WireGuard-Einstellungen (ohne Schlüsselbund; den Verweis setzt `AppDaten`).
    /// Leerer Name → `ersatzName` (die App gibt „Zuhause“ in der gewählten Sprache; diese Datei läuft auch in der Erweiterung ohne Texte).
    static func wireGuard(name: String, ersatzName: String, konfig: WireGuardKonfig, id: UUID = UUID()) -> HomeTunnel {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        var home = HomeTunnel(id: id, name: n.isEmpty ? ersatzName : n, art: .wireGuard,
                              serverAdresse: konfig.serverName ?? "", konto: "", gruppe: "")
        home.nurHeimnetz = !konfig.allesUeberZuhause
        home.vollerTunnel = konfig.vollerTunnel
        return home
    }

    /// Neue Angaben, gleiche Kennung (Schlüsselbund-Verweise setzt `AppDaten`).
    func geaendert(mit e: EinrichtungsEingabe) -> HomeTunnel {
        var neu = self
        neu.name = e.name.trimmingCharacters(in: .whitespacesAndNewlines)
        neu.art = e.art
        neu.serverAdresse = HomeTunnel.bereinigteAdresse(e.serverAdresse)
        neu.konto = e.konto.trimmingCharacters(in: .whitespacesAndNewlines)
        neu.gruppe = e.wirksameGruppe
        return neu
    }

    /// Schlüsselbund-Namen für die Geheimnisse dieses Zuhauses.
    var passwortKonto: String { "\(id.uuidString).passwort" }
    var geheimnisKonto: String { "\(id.uuidString).geheimnis" }

    /// Server-Adresse ohne Leerzeichen, ohne "https://" und ohne Pfad.
    static func bereinigteAdresse(_ eingabe: String) -> String {
        var s = eingabe.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        for prefix in ["https://", "http://"] where s.hasPrefix(prefix) {
            s = String(s.dropFirst(prefix.count))
        }
        if let slash = s.firstIndex(of: "/") { s = String(s[..<slash]) }
        return s
    }

    /// Plausibel ist ein Name mit Punkt aus Buchstaben, Ziffern, Bindestrich und Punkt (oder eine IPv4-Adresse).
    static func adresseIstPlausibel(_ adresse: String) -> Bool {
        let s = bereinigteAdresse(adresse)
        guard s.count >= 4, s.count <= 253, s.contains("."), !s.hasPrefix("."), !s.hasSuffix("."), !s.contains("..") else {
            return false
        }
        let erlaubt = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-.")
        return s.unicodeScalars.allSatisfy { erlaubt.contains($0) }
    }
}

/// Was beim Einrichten noch fehlt (Schlüssel der Texte, damit Tests ohne Übersetzung laufen).
enum EingabeFehler: String, Equatable, CaseIterable {
    case nameFehlt = "setup.error.name"
    case adresseFehlt = "setup.error.address"
    case adresseUngueltig = "setup.error.addressInvalid"
    case kontoFehlt = "setup.error.account"
    case kennwortFehlt = "setup.error.password"
    case geheimnisFehlt = "setup.error.secret"
}

/// Eingaben im Assistenten, bevor sie zu einem `HomeTunnel` + Schlüsselbund-Einträgen werden.
struct EinrichtungsEingabe: Equatable {
    var name = ""
    var art: TunnelArt = .fritzIPSec
    var serverAdresse = ""
    var konto = ""
    var kennwort = ""
    var gruppe = ""
    var geheimnis = ""

    func fehler() -> [EingabeFehler] {
        var out: [EingabeFehler] = []
        let leer: (String) -> Bool = { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        if leer(name) { out.append(.nameFehlt) }
        if leer(serverAdresse) {
            out.append(.adresseFehlt)
        } else if !HomeTunnel.adresseIstPlausibel(serverAdresse) {
            out.append(.adresseUngueltig)
        }
        if leer(konto) { out.append(.kontoFehlt) }
        if kennwort.isEmpty { out.append(.kennwortFehlt) }
        if art == .fritzIPSec && geheimnis.isEmpty { out.append(.geheimnisFehlt) }
        return out
    }

    /// Führt diese Eingabe woanders hin oder meldet sich anders an? Der Name allein zählt nicht.
    func andererZugang(als alt: EinrichtungsEingabe) -> Bool {
        func kern(_ e: EinrichtungsEingabe) -> [String] {
            [e.art.rawValue, HomeTunnel.bereinigteAdresse(e.serverAdresse), e.konto.trimmingCharacters(in: .whitespacesAndNewlines), e.kennwort,
             e.wirksameGruppe, e.art == .fritzIPSec ? e.geheimnis : ""]
        }
        return kern(self) != kern(alt)
    }

    /// Gruppenname: bei der FRITZ!Box ohne eigene Angabe gleich dem Benutzernamen (so legt die FRITZ!Box ihn an).
    var wirksameGruppe: String {
        let g = gruppe.trimmingCharacters(in: .whitespacesAndNewlines)
        if !g.isEmpty { return g }
        return art == .fritzIPSec ? konto.trimmingCharacters(in: .whitespacesAndNewlines) : ""
    }
}
