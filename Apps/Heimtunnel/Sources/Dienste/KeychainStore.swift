import Foundation
import Security

/// Kennwörter und gemeinsame Schlüssel im Schlüsselbund des Geräts (kSecClassGenericPassword).
/// Für das iOS-VPN braucht es einen „persistenten Verweis“ (persistentRef) auf den Eintrag.
struct KeychainStore {
    var service = "com.nielspiter.heimtunnel"

    enum KeychainFehler: Error { case status(OSStatus) }

    private func basis(_ konto: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: konto
        ]
    }

    /// Legt den Eintrag an oder ersetzt ihn. Gibt den Verweis zurück, der im Modell gespeichert wird.
    @discardableResult
    func speichern(_ wert: String, konto: String) throws -> KeychainRef {
        loeschen(konto: konto)
        var query = basis(konto)
        query[kSecValueData as String] = Data(wert.utf8)
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else { throw KeychainFehler.status(status) }
        return KeychainRef(account: konto)
    }

    func lesen(_ ref: KeychainRef) -> String? {
        var query = basis(ref.account)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// Persistenter Verweis für `NEVPNProtocol.passwordReference` / `sharedSecretReference`.
    func persistentRef(_ ref: KeychainRef?) -> Data? {
        guard let ref else { return nil }
        var query = basis(ref.account)
        query[kSecReturnPersistentRef as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    func loeschen(konto: String) {
        _ = SecItemDelete(basis(konto) as CFDictionary)
    }

    func loeschen(_ ref: KeychainRef?) {
        guard let ref else { return }
        loeschen(konto: ref.account)
    }
}
