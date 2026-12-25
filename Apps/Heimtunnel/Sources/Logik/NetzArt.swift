import Foundation
import Network

/// Woran das iPhone gerade hängt. Gemessen, nie geschlossen: Davon hängt ab, ob der Auto-Schutz greift und ob „angehalten“ stimmt.
enum NetzArt: Equatable, CaseIterable {
    case wlan, mobilfunk, kabel, keines

    /// Aus den Anschlüssen, wie iOS sie ordnet: Der erste echte trägt den Verkehr. Der eigene Tunnel (`.other`) zählt nicht.
    static func aus(_ anschluesse: [NWInterface.InterfaceType]) -> NetzArt {
        for anschluss in anschluesse {
            switch anschluss {
            case .wifi: return .wlan
            case .cellular: return .mobilfunk
            case .wiredEthernet: return .kabel
            case .loopback, .other: break
            @unknown default: break
            }
        }
        return .keines
    }

    /// Hält die Notbremse das Internet an, nennt iOS womöglich keinen Anschluss, obwohl das WLAN steht. Dann zählen die Geräte, die eine
    /// Adresse haben: `en0` ist das WLAN, `pdp_ip0` der Mobilfunk.
    static func aus(geraete: [String]) -> NetzArt {
        if geraete.contains("en0") { return .wlan }
        return geraete.contains("pdp_ip0") ? .mobilfunk : .keines
    }

    static func aus(_ anschluesse: [NWInterface.InterfaceType], geraete: [String]) -> NetzArt {
        let art = aus(anschluesse)
        return art == .keines ? aus(geraete: geraete) : art
    }

    static func aus(_ pfad: NWPath) -> NetzArt {
        aus(pfad.availableInterfaces.map(\.type), geraete: geraeteMitAdresse())
    }

    /// Das jetzige Netz, höchstens eine halbe Sekunde lang gesucht.
    static func jetzt() async -> NetzArt {
        guard let pfad = await NetzKennung.pfad() else { return aus(geraete: geraeteMitAdresse()) }
        return aus(pfad)
    }

    /// Namen der Netzgeräte, die laufen und eine brauchbare Adresse haben.
    static func geraeteMitAdresse() -> [String] {
        var liste: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&liste) == 0 else { return [] }
        defer { freeifaddrs(liste) }
        let laeuft = UInt32(IFF_UP) | UInt32(IFF_RUNNING)
        var namen: [String] = []
        var zeiger = liste
        while let geraet = zeiger {
            let g = geraet.pointee
            if g.ifa_flags & laeuft == laeuft, let adresse = g.ifa_addr, istBrauchbar(adresse) {
                namen.append(String(cString: g.ifa_name))
            }
            zeiger = g.ifa_next
        }
        return namen
    }

    /// Selbst vergebene Adressen (169.254…, fe80…) hat ein Gerät auch ohne Netz.
    private static func istBrauchbar(_ adresse: UnsafeMutablePointer<sockaddr>) -> Bool {
        switch Int32(adresse.pointee.sa_family) {
        case AF_INET:
            let roh = adresse.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { $0.pointee.sin_addr.s_addr }
            return UInt32(bigEndian: roh) >> 16 != 0xA9FE
        case AF_INET6:
            let anfang = adresse.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { $0.pointee.sin6_addr.__u6_addr.__u6_addr8 }
            return !(anfang.0 == 0xFE && anfang.1 & 0xC0 == 0x80)
        default:
            return false
        }
    }
}
