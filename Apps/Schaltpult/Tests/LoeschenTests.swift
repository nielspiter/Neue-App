import PhotoCore
import Security
import XCTest
@testable import Schaltpult

/// Was „Alle Daten löschen“ wirklich vom iPhone nimmt.
@MainActor
final class LoeschenTests: XCTestCase {
    /// Q6: „Alle Daten löschen“ nimmt Sprache, zufällige Kennung und den Ausweis für Google TV mit.
    func testAllesLoeschen() {
        let d = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
        for k in LocalData.keys { d.set("x", forKey: k) }
        XCTAssertTrue(LocalData.keys.contains(AppLang.key))
        // Ohne Signatur hat der Testlauf manchmal keinen Schlüsselbund: Dann bleibt die Prüfung der Einträge aus.
        let alt = DeviceID.value, hatSchluesselbund = SecItemCopyMatching(LocalData.abuseID as CFDictionary, nil) == errSecSuccess
        let ausweis = (try? ATVIdentity.get()) != nil
        LocalData.erase(d)
        for k in LocalData.keys { XCTAssertNil(d.object(forKey: k), k) }
        XCTAssertEqual(SecItemCopyMatching(LocalData.abuseID as CFDictionary, nil) == errSecSuccess, false)
        if hatSchluesselbund { XCTAssertNotEqual(DeviceID.value, alt, "beim nächsten Foto entsteht eine neue Kennung") }
        XCTAssertFalse(ATVIdentity.exists)
        if ausweis { XCTAssertNotNil(try? ATVIdentity.get(), "ein neuer Ausweis lässt sich anlegen") }
        LocalData.erase(d)
        print("Schlüsselbund im Test: Kennung \(hatSchluesselbund), Ausweis \(ausweis)")
    }
}
