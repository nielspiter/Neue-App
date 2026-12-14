import Foundation
import CryptoKit

/// Datensicherung als verschlüsselte Datei zum Selbst-Speichern (z. B. in „Dateien“ oder auf einem Stick).
/// Verschlüsselt mit AES-GCM; der Schlüssel entsteht aus dem Kennwort (HKDF-SHA256 mit zufälligem Salz).
/// Ohne Kennwort lässt sich die Datei nicht öffnen. Belegfotos sind nicht enthalten.
enum Backup {
    enum Failure: Error, Equatable {
        case wrongPassword
        case unreadable
    }

    static let magic = Data("PENDELPLAN1".utf8)
    static let fileExtension = "pendelplan"

    private static func key(password: String, salt: Data) -> SymmetricKey {
        HKDF<SHA256>.deriveKey(inputKeyMaterial: SymmetricKey(data: Data(password.utf8)),
                               salt: salt, info: Data("pendelplan-backup".utf8), outputByteCount: 32)
    }

    /// Verschlüsselte Datei: Kennung + 16 Byte Salz + AES-GCM (Nonce, Text, Prüfwert).
    static func seal(_ data: AppData, password: String) throws -> Data {
        let plain = try JSONEncoder.store.encode(data)
        var salt = Data(count: 16)
        for index in 0..<16 { salt[index] = UInt8.random(in: 0...255) }
        let box = try AES.GCM.seal(plain, using: key(password: password, salt: salt))
        guard let combined = box.combined else { throw Failure.unreadable }
        return magic + salt + combined
    }

    static func open(_ input: Data, password: String) throws -> AppData {
        let file = Data(input) // Indizes ab 0, auch wenn ein Ausschnitt übergeben wurde
        guard file.count > magic.count + 16, file.prefix(magic.count) == magic else { throw Failure.unreadable }
        let salt = file.subdata(in: magic.count..<(magic.count + 16))
        let body = file.subdata(in: (magic.count + 16)..<file.count)
        let plain: Data
        do {
            let box = try AES.GCM.SealedBox(combined: body)
            plain = try AES.GCM.open(box, using: key(password: password, salt: salt))
        } catch {
            throw Failure.wrongPassword
        }
        do {
            return try JSONDecoder.store.decode(AppData.self, from: plain)
        } catch {
            throw Failure.unreadable
        }
    }

    static func writeFile(_ data: AppData, password: String) -> URL? {
        guard let sealed = try? seal(data, password: password) else { return nil }
        let name = "\(Brand.name)-\(CivilDay.today.iso).\(fileExtension)"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try sealed.write(to: url, options: [.atomic, .completeFileProtection])
            return url
        } catch {
            return nil
        }
    }
}
