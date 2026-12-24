import Foundation
import CryptoKit
import CommonCrypto

/// Datensicherung als verschlüsselte Datei zum Selbst-Speichern (z. B. in „Dateien“ oder auf einem Stick).
/// Verschlüsselt mit AES-GCM; der Schlüssel entsteht aus dem Kennwort mit PBKDF2-HMAC-SHA256 (zufälliges Salz,
/// 600.000 Runden nach OWASP „Password Storage Cheat Sheet“), damit sich Kennwörter nicht schnell durchprobieren lassen.
/// Dateien der ersten Fassung (Kennung …1, HKDF) lassen sich weiter öffnen.
/// Ohne Kennwort lässt sich die Datei nicht öffnen. Belegfotos sind nicht enthalten.
enum Backup {
    enum Failure: Error, Equatable {
        case wrongPassword
        case unreadable
    }

    static let firstMagic = Data("PENDELPLAN1".utf8)
    static let magic = Data("PENDELPLAN2".utf8)
    static let rounds: UInt32 = 600_000
    static let fileExtension = "pendelplan"

    private static func key(password: String, salt: Data) throws -> SymmetricKey {
        let secret = Array(password.utf8CString.dropLast())
        let saltBytes = [UInt8](salt)
        var derived = [UInt8](repeating: 0, count: 32)
        let status = CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2), secret, secret.count, saltBytes, saltBytes.count,
                                          CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), rounds, &derived, derived.count)
        guard Int(status) == Int(kCCSuccess) else { throw Failure.unreadable }
        return SymmetricKey(data: derived)
    }

    private static func firstKey(password: String, salt: Data) -> SymmetricKey {
        HKDF<SHA256>.deriveKey(inputKeyMaterial: SymmetricKey(data: Data(password.utf8)),
                               salt: salt, info: Data("pendelplan-backup".utf8), outputByteCount: 32)
    }

    /// Verschlüsselte Datei: Kennung + 16 Byte Salz + AES-GCM (Nonce, Text, Prüfwert).
    static func seal(_ data: AppData, password: String) throws -> Data {
        let plain = try JSONEncoder.store.encode(data)
        var salt = Data(count: 16)
        for index in 0..<16 { salt[index] = UInt8.random(in: 0...255) }
        let box = try AES.GCM.seal(plain, using: try key(password: password, salt: salt))
        guard let combined = box.combined else { throw Failure.unreadable }
        return magic + salt + combined
    }

    static func open(_ input: Data, password: String) throws -> AppData {
        let file = Data(input) // Indizes ab 0, auch wenn ein Ausschnitt übergeben wurde
        let kind = file.prefix(magic.count)
        guard file.count > magic.count + 16, kind == magic || kind == firstMagic else { throw Failure.unreadable }
        let salt = file.subdata(in: magic.count..<(magic.count + 16))
        let body = file.subdata(in: (magic.count + 16)..<file.count)
        let secret = kind == magic ? try key(password: password, salt: salt) : firstKey(password: password, salt: salt)
        let plain: Data
        do {
            let box = try AES.GCM.SealedBox(combined: body)
            plain = try AES.GCM.open(box, using: secret)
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
        return Exports.write(sealed, name: name)
    }
}

/// Dateien zum Teilen: ein eigener Ordner im Zwischenspeicher, der beim Start und beim Löschen aller Daten geleert wird.
enum Exports {
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Weitergabe", isDirectory: true) }

    static func write(_ data: Data, name: String) -> URL? {
        let url = folder.appendingPathComponent(name)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            return url
        } catch {
            return nil
        }
    }

    static func clear() { try? FileManager.default.removeItem(at: folder) }
}
