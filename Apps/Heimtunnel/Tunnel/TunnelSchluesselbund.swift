import Foundation
import Security

/// Liest in der Erweiterung den wg-quick-Text über den persistenten Schlüsselbund-Verweis aus dem Protokoll.
/// Die App legt den Eintrag in der gemeinsamen Schlüsselbund-Gruppe an (Berechtigung keychain-access-groups).
enum TunnelSchluesselbund {
    static func text(persistentRef: Data?) -> String? {
        guard let ref = persistentRef else { return nil }
        let query: [String: Any] = [
            kSecValuePersistentRef as String: ref,
            kSecReturnData as String: true
        ]
        var ergebnis: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &ergebnis)
        guard status == errSecSuccess, let data = ergebnis as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
