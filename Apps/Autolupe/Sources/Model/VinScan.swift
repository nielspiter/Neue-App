import Foundation

/// Fahrgestellnummer aus gelesenem Text oder Strichcode heraussuchen (Kamera-Scan, alles auf dem iPhone).
///
/// Quellen: Strichcode in der Fahrertür/B-Säule (Code 39, in Nordamerika oft mit führendem „I“),
/// 2D-Code, Schild unten an der Frontscheibe, Fahrzeugschein Feld E. Texterkennung verwechselt gern
/// O/0, I/1 und Q/0; diese Buchstaben gibt es in Fahrgestellnummern nie, darum werden sie ersetzt.
extension VIN {
    /// Beste Fahrgestellnummer aus mehreren gelesenen Zeilen, oder nil.
    /// Vorrang: Prüfziffer stimmt > Hersteller bekannt > Zeile war genau eine Nummer.
    static func bestCandidate(in lines: [String]) -> VIN? {
        var best: (vin: VIN, score: Int)?
        for line in lines {
            for candidate in candidates(in: line) {
                let score = candidate.score
                if best == nil || score > best!.score {
                    best = (candidate.vin, score)
                }
            }
        }
        return best?.vin
    }

    struct ScanCandidate: Equatable {
        let vin: VIN
        let exact: Bool

        var score: Int {
            (vin.checkResult == .valid ? 4 : 0) + (vin.manufacturer != nil ? 2 : 0) + (exact ? 1 : 0)
        }
    }

    /// Alle möglichen Nummern einer Zeile (jede Gruppe für sich; sonst die ganze Zeile ohne Leerzeichen).
    static func candidates(in line: String) -> [ScanCandidate] {
        let tokens = line.uppercased()
            .split { !($0.isASCII && ($0.isLetter || $0.isNumber)) }
            .map(String.init)
        var result = candidates(fromTokens: tokens)
        // Nummer auf mehrere Gruppen verteilt („WVW ZZZ AUZ …“): nur wenn die ganze Zeile genau eine Nummer ist.
        let joined = tokens.joined()
        if result.isEmpty, tokens.count > 1, joined.count == 17 || (joined.count == 18 && joined.first == "I") {
            result = candidates(fromTokens: [joined])
        }
        return result
    }

    private static func candidates(fromTokens sources: [String]) -> [ScanCandidate] {
        var result: [ScanCandidate] = []
        for source in sources {
            var token = source
            // Code 39 in Nordamerika: 18 Zeichen mit führendem „I“ (Import-Kennzeichen).
            if token.count == 18, token.first == "I" { token.removeFirst() }
            guard token.count >= 17 else { continue }
            let fixed = Array(repairOCR(token))
            for start in 0...(fixed.count - 17) {
                let vin = VIN(String(fixed[start..<(start + 17)]))
                guard vin.isWellFormed, looksLikeVIN(vin.text) else { continue }
                let candidate = ScanCandidate(vin: vin, exact: fixed.count == 17)
                if !result.contains(candidate) { result.append(candidate) }
            }
        }
        return result
    }

    /// O und Q → 0, I → 1 (kommen in Fahrgestellnummern nie vor).
    static func repairOCR(_ text: String) -> String {
        String(text.map { ch -> Character in
            switch ch {
            case "O", "Q": return "0"
            case "I": return "1"
            default: return ch
            }
        })
    }

    /// Eine echte Nummer hat Buchstaben und Ziffern und endet (laufende Nummer) mit mindestens 4 Ziffern.
    static func looksLikeVIN(_ text: String) -> Bool {
        guard text.contains(where: \.isLetter), text.contains(where: \.isNumber) else { return false }
        return text.suffix(4).allSatisfy(\.isNumber)
    }
}
