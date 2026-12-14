import Foundation
import WireGuardKit

/// Übersetzt die geprüfte `WireGuardKonfig` (eigener Leser, getestet in der App) in die Typen von WireGuardKit.
enum WireGuardUebersetzung {
    static func tunnelKonfiguration(_ k: WireGuardKonfig, name: String?) -> TunnelConfiguration? {
        guard let privat = PrivateKey(base64Key: k.schnittstelle.privaterSchluessel) else { return nil }
        var schnittstelle = InterfaceConfiguration(privateKey: privat)
        var adressen: [IPAddressRange] = []
        for a in k.schnittstelle.adressen {
            guard let r = IPAddressRange(from: a) else { return nil }
            adressen.append(r)
        }
        schnittstelle.addresses = adressen
        var dns: [DNSServer] = []
        for d in k.schnittstelle.dns {
            if let s = DNSServer(from: d) { dns.append(s) } else { schnittstelle.dnsSearch.append(d) }
        }
        schnittstelle.dns = dns
        if let mtu = k.schnittstelle.mtu { schnittstelle.mtu = UInt16(clamping: mtu) }

        var peers: [PeerConfiguration] = []
        for g in k.gegenstellen {
            guard let oeffentlich = PublicKey(base64Key: g.oeffentlicherSchluessel) else { return nil }
            var peer = PeerConfiguration(publicKey: oeffentlich)
            if let psk = g.gemeinsamerSchluessel {
                guard let p = PreSharedKey(base64Key: psk) else { return nil }
                peer.preSharedKey = p
            }
            var erlaubt: [IPAddressRange] = []
            for ip in g.erlaubteIPs {
                guard let r = IPAddressRange(from: ip) else { return nil }
                erlaubt.append(r)
            }
            peer.allowedIPs = erlaubt
            if let ep = g.endpunkt {
                guard let e = Endpoint(from: ep) else { return nil }
                peer.endpoint = e
            }
            if let ka = g.keepalive { peer.persistentKeepAlive = UInt16(clamping: ka) }
            peers.append(peer)
        }
        return TunnelConfiguration(name: name, interface: schnittstelle, peers: peers)
    }
}
