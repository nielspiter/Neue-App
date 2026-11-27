import Foundation
import Security

/// Kleiner Speicher im Schlüsselbund des iPhones. Bleibt auch nach Neuinstallation erhalten,
/// damit Gratis-Analysen nicht durch Löschen und Neuladen der App zurückgesetzt werden.
enum Keychain {
    static func string(for key: String) -> String? {
        var query = baseQuery(key)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func set(_ value: String, for key: String) {
        let data = Data(value.utf8)
        let query = baseQuery(key)
        let status = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var add = query
            add[kSecValueData as String] = data
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            SecItemAdd(add as CFDictionary, nil)
        }
    }

    static func delete(_ key: String) {
        SecItemDelete(baseQuery(key) as CFDictionary)
    }

    private static func baseQuery(_ key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Bundle.main.bundleIdentifier ?? "photocore",
            kSecAttrAccount as String: key
        ]
    }
}

/// Zufällige Geräte-Kennung, nur für den Missbrauchsschutz im Proxy. Enthält keine persönlichen Daten.
public enum DeviceID {
    public static var value: String {
        if let existing = Keychain.string(for: "device-id") { return existing }
        let new = UUID().uuidString
        Keychain.set(new, for: "device-id")
        return new
    }
}
