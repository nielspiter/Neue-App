import Foundation

/// WireGuard-Einstellungen, wie sie die FRITZ!Box (FRITZ!OS 7.50+) als Datei oder QR-Code ausgibt („wg-quick“-Format).
/// Phase 2, Schritt 1: nur Lesen und Prüfen (rein, ohne Netzwerk, testbar). Der Tunnel selbst kommt mit der
/// Packet-Tunnel-Erweiterung (TECHNIK.md „WireGuard“). Der private Schlüssel gehört später in den Schlüsselbund.
struct WireGuardKonfig: Equatable {
    struct Schnittstelle: Equatable {
        var privaterSchluessel: String
        var adressen: [String]
        var dns: [String]
        var mtu: Int?
    }

    struct Gegenstelle: Equatable {
        var oeffentlicherSchluessel: String
        var gemeinsamerSchluessel: String?
        var erlaubteIPs: [String]
        /// "abc123.myfritz.net:51820" (bei IPv6 "[…]:port").
        var endpunkt: String?
        var keepalive: Int?
    }

    var schnittstelle: Schnittstelle
    var gegenstellen: [Gegenstelle]

    private var wege: Set<String> { Set(gegenstellen.flatMap { $0.erlaubteIPs.map { $0.lowercased() } }) }
    /// Alle IPv4-Ziele (auch in zwei Hälften eingetragen).
    private var allesV4: Bool { wege.contains("0.0.0.0/0") || wege.isSuperset(of: ["0.0.0.0/1", "128.0.0.0/1"]) }
    private var allesV6: Bool { wege.contains("::/0") || wege.isSuperset(of: ["::/1", "8000::/1"]) }

    /// Geht der Verkehr über Zuhause (0.0.0.0/0 bzw. ::/0) oder nur der ins Heimnetz?
    var allesUeberZuhause: Bool { allesV4 || allesV6 }

    /// Beide Adressarten laufen durch den Tunnel, und er hat für beide eine eigene Adresse. Fehlt IPv6, kann in manchem WLAN ein Teil des
    /// Verkehrs daneben laufen: Dann sagt Homevia nicht „geschützt“, nur „Tunnel steht“.
    var vollerTunnel: Bool {
        allesV4 && allesV6 && schnittstelle.adressen.contains { $0.contains(":") } && schnittstelle.adressen.contains { $0.contains(".") }
    }

    /// Adresse des Routers ohne Port, z. B. für die WLAN-Prüfung „Zuhause erreichbar?“.
    var serverName: String? {
        guard let ep = gegenstellen.first?.endpunkt else { return nil }
        return WireGuardKonfig.endpunktTeile(ep)?.host
    }

    /// Fehler als Text-Schlüssel (Übersetzung in Localizable.strings), damit Tests ohne Übersetzung laufen.
    enum Fehler: String, Error, Equatable {
        case leer = "wg.error.empty"
        case keinInterface = "wg.error.noInterface"
        case keinPeer = "wg.error.noPeer"
        case privaterSchluessel = "wg.error.privateKey"
        case oeffentlicherSchluessel = "wg.error.publicKey"
        case gemeinsamerSchluessel = "wg.error.presharedKey"
        case adresse = "wg.error.address"
        case erlaubteIPs = "wg.error.allowedIPs"
        case endpunkt = "wg.error.endpoint"
        case zahl = "wg.error.number"
        case unbekannteZeile = "wg.error.line"
    }

    // MARK: Lesen

    static func lesen(_ text: String) -> Result<WireGuardKonfig, Fehler> {
        enum Abschnitt { case keiner, interface, peer }
        var abschnitt = Abschnitt.keiner
        var interfaceWerte: [String: String]?
        var peerWerte: [[String: String]] = []

        let zeilen = text.replacingOccurrences(of: "\r\n", with: "\n").split(separator: "\n", omittingEmptySubsequences: false)
        var irgendwas = false
        for roh in zeilen {
            var zeile = String(roh)
            if let raute = zeile.firstIndex(of: "#") { zeile = String(zeile[..<raute]) }
            zeile = zeile.trimmingCharacters(in: .whitespaces)
            if zeile.isEmpty { continue }
            irgendwas = true
            let klein = zeile.lowercased()
            if klein == "[interface]" {
                guard interfaceWerte == nil else { return .failure(.unbekannteZeile) }
                abschnitt = .interface
                interfaceWerte = [:]
                continue
            }
            if klein == "[peer]" {
                abschnitt = .peer
                peerWerte.append([:])
                continue
            }
            guard let gleich = zeile.firstIndex(of: "=") else { return .failure(.unbekannteZeile) }
            let schluessel = zeile[..<gleich].trimmingCharacters(in: .whitespaces).lowercased()
            let wert = zeile[zeile.index(after: gleich)...].trimmingCharacters(in: .whitespaces)
            switch abschnitt {
            case .keiner:
                return .failure(.unbekannteZeile)
            case .interface:
                // Mehrfach erlaubt (Address, DNS): Werte mit Komma anhängen.
                if let alt = interfaceWerte?[schluessel], !alt.isEmpty { interfaceWerte?[schluessel] = alt + "," + wert }
                else { interfaceWerte?[schluessel] = wert }
            case .peer:
                let i = peerWerte.count - 1
                if let alt = peerWerte[i][schluessel], !alt.isEmpty { peerWerte[i][schluessel] = alt + "," + wert }
                else { peerWerte[i][schluessel] = wert }
            }
        }
        guard irgendwas else { return .failure(.leer) }
        guard let iw = interfaceWerte else { return .failure(.keinInterface) }
        guard !peerWerte.isEmpty else { return .failure(.keinPeer) }

        guard let priv = iw["privatekey"], istSchluessel(priv) else { return .failure(.privaterSchluessel) }
        let adressen = liste(iw["address"])
        guard !adressen.isEmpty, adressen.allSatisfy(istCIDR) else { return .failure(.adresse) }
        var mtu: Int?
        if let m = iw["mtu"] {
            guard let z = Int(m), (576...9000).contains(z) else { return .failure(.zahl) }
            mtu = z
        }
        let schnittstelle = Schnittstelle(privaterSchluessel: priv, adressen: adressen, dns: liste(iw["dns"]), mtu: mtu)

        var gegenstellen: [Gegenstelle] = []
        for pw in peerWerte {
            guard let pub = pw["publickey"], istSchluessel(pub) else { return .failure(.oeffentlicherSchluessel) }
            var psk: String?
            if let p = pw["presharedkey"] {
                guard istSchluessel(p) else { return .failure(.gemeinsamerSchluessel) }
                psk = p
            }
            let erlaubt = liste(pw["allowedips"])
            guard !erlaubt.isEmpty, erlaubt.allSatisfy(istCIDR) else { return .failure(.erlaubteIPs) }
            var endpunkt: String?
            if let ep = pw["endpoint"] {
                guard endpunktTeile(ep) != nil else { return .failure(.endpunkt) }
                endpunkt = ep
            }
            var keepalive: Int?
            if let k = pw["persistentkeepalive"] {
                if k.lowercased() != "off" {
                    guard let z = Int(k), (0...65_535).contains(z) else { return .failure(.zahl) }
                    keepalive = z == 0 ? nil : z
                }
            }
            gegenstellen.append(Gegenstelle(oeffentlicherSchluessel: pub, gemeinsamerSchluessel: psk, erlaubteIPs: erlaubt,
                                            endpunkt: endpunkt, keepalive: keepalive))
        }
        return .success(WireGuardKonfig(schnittstelle: schnittstelle, gegenstellen: gegenstellen))
    }

    // MARK: Schreiben (für die Erweiterung, gleiches Format)

    var wgQuickText: String {
        var z = ["[Interface]", "PrivateKey = \(schnittstelle.privaterSchluessel)",
                 "Address = \(schnittstelle.adressen.joined(separator: ", "))"]
        if !schnittstelle.dns.isEmpty { z.append("DNS = \(schnittstelle.dns.joined(separator: ", "))") }
        if let mtu = schnittstelle.mtu { z.append("MTU = \(mtu)") }
        for g in gegenstellen {
            z.append("")
            z.append("[Peer]")
            z.append("PublicKey = \(g.oeffentlicherSchluessel)")
            if let psk = g.gemeinsamerSchluessel { z.append("PresharedKey = \(psk)") }
            z.append("AllowedIPs = \(g.erlaubteIPs.joined(separator: ", "))")
            if let ep = g.endpunkt { z.append("Endpoint = \(ep)") }
            if let k = g.keepalive { z.append("PersistentKeepalive = \(k)") }
        }
        return z.joined(separator: "\n") + "\n"
    }

    // MARK: Hilfen

    static func liste(_ wert: String?) -> [String] {
        (wert ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// WireGuard-Schlüssel: 32 Byte in Base64 (44 Zeichen mit „=“ am Ende).
    static func istSchluessel(_ s: String) -> Bool {
        guard s.count == 44, s.hasSuffix("="), let d = Data(base64Encoded: s) else { return false }
        return d.count == 32
    }

    /// "10.0.0.2/32", "192.168.178.0/24", "fd00::2/128" oder eine Adresse ohne Maske.
    static func istCIDR(_ s: String) -> Bool {
        let teile = s.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard teile.count == 1 || teile.count == 2 else { return false }
        let adresse = teile[0]
        let istV6 = adresse.contains(":")
        if istV6 {
            guard istIPv6(adresse) else { return false }
        } else {
            guard istIPv4(adresse) else { return false }
        }
        if teile.count == 2 {
            guard let maske = Int(teile[1]), maske >= 0, maske <= (istV6 ? 128 : 32) else { return false }
        }
        return true
    }

    static func istIPv4(_ s: String) -> Bool {
        let t = s.split(separator: ".", omittingEmptySubsequences: false)
        guard t.count == 4 else { return false }
        return t.allSatisfy { teil in
            guard !teil.isEmpty, teil.count <= 3, teil.allSatisfy(\.isNumber), let z = Int(teil) else { return false }
            return z <= 255
        }
    }

    static func istIPv6(_ s: String) -> Bool {
        guard s.count >= 2, s.count <= 39 else { return false }
        let erlaubt = CharacterSet(charactersIn: "0123456789abcdefABCDEF:")
        guard s.unicodeScalars.allSatisfy({ erlaubt.contains($0) }) else { return false }
        let doppel = s.components(separatedBy: "::").count - 1
        guard doppel <= 1 else { return false }
        let gruppen = s.split(separator: ":", omittingEmptySubsequences: true)
        guard gruppen.allSatisfy({ $0.count <= 4 }) else { return false }
        return doppel == 1 ? gruppen.count <= 7 : gruppen.count == 8
    }

    /// Zerlegt "host:port" bzw. "[v6]:port". Host darf ein Name (MyFRITZ!, DynDNS) oder eine IP sein.
    static func endpunktTeile(_ s: String) -> (host: String, port: Int)? {
        let host: String
        let portText: String
        if s.hasPrefix("[") {
            guard let zu = s.firstIndex(of: "]") else { return nil }
            host = String(s[s.index(after: s.startIndex)..<zu])
            let rest = s[s.index(after: zu)...]
            guard rest.hasPrefix(":") else { return nil }
            portText = String(rest.dropFirst())
            guard istIPv6(host) else { return nil }
        } else {
            guard let doppelpunkt = s.lastIndex(of: ":") else { return nil }
            host = String(s[..<doppelpunkt])
            portText = String(s[s.index(after: doppelpunkt)...])
            guard !host.contains(":"), !host.isEmpty else { return nil }
            guard istIPv4(host) || HomeTunnel.adresseIstPlausibel(host) else { return nil }
        }
        guard let port = Int(portText), (1...65_535).contains(port) else { return nil }
        return (host.lowercased(), port)
    }
}

extension WireGuardKonfig {
    /// Wo kein Keepalive eingetragen ist, alle 25 s eines (so wie es die FRITZ!Box vorgibt). Ein eingetragener Wert bleibt.
    func mitKeepalive(_ sekunden: Int = 25) -> WireGuardKonfig {
        var neu = self
        for i in neu.gegenstellen.indices where neu.gegenstellen[i].keepalive == nil { neu.gegenstellen[i].keepalive = sekunden }
        return neu
    }
}
