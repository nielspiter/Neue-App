import Foundation

// Nur für die Prüfung der E-Rechnungen (qa/e-rechnung-pruefen.sh), nicht Teil der App: schreibt die Beispiele aus
// Tests/EInvoiceCases.swift mit dem echten Rechnungs-Code als XML-Dateien. Läuft ohne iPhone-Simulator.
// Aufruf: erzeuger <Zielordner> <Pfad zu de.lproj/Localizable.strings>

let texts: [String: String] = {
    let raw = (try? String(contentsOfFile: CommandLine.arguments[2], encoding: .utf8)) ?? ""
    let line = try! NSRegularExpression(pattern: "^\"([^\"]+)\" = \"((?:[^\"\\\\]|\\\\.)*)\";", options: .anchorsMatchLines)
    var result: [String: String] = [:]
    for match in line.matches(in: raw, range: NSRange(raw.startIndex..., in: raw)) {
        guard let key = Range(match.range(at: 1), in: raw), let value = Range(match.range(at: 2), in: raw) else { continue }
        result[String(raw[key])] = String(raw[value])
    }
    return result
}()

/// Wie `T()` der App, aber nur Deutsch und nur Text-Platzhalter (der Reihe nach oder mit Nummer).
func T(_ key: String, _ args: CVarArg...) -> String {
    var text = texts[key] ?? key
    for (index, arg) in args.enumerated() {
        text = text.replacingOccurrences(of: "%\(index + 1)$@", with: "\(arg)")
        if let range = text.range(of: "%@") { text.replaceSubrange(range, with: "\(arg)") }
    }
    return text.replacingOccurrences(of: "%%", with: "%")
}

/// Hier gibt es nur die deutschen Texte.
func allTexts(_ key: String) -> [String] { [T(key)] }

#if os(Linux)
extension Data.WritingOptions { static var completeFileProtection: Data.WritingOptions { .atomic } }
#endif

/// Die App speichert Bilder; hier gibt es keine.
enum ImageStore {
    static func delete(_ name: String) {}
    static func deleteAll() {}
    static func signatureName(for id: UUID) -> String { id.uuidString }
}

@main
struct Erzeuger {
    @MainActor
    static func main() throws {
        let target = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        for sample in EInvoiceCases.all() {
            let missing = Checklist.check(sample.document, company: sample.company).filter { !$0.ok }.map { "\($0.key)" }
            guard missing.isEmpty else {
                FileHandle.standardError.write(Data("\(sample.name): Prüfliste der App unvollständig: \(missing)\n".utf8))
                exit(1)
            }
            try Data(sample.xml.utf8).write(to: target.appendingPathComponent(sample.name + ".xml"))
        }
        // Grenzfälle: Was die Prüfliste durchlässt, muss gültig sein; der Rest ist gesperrt und wird nur aufgezählt.
        var blocked = ""
        for edge in EInvoiceCases.edgeCases() {
            if edge.gaps.isEmpty {
                try Data(edge.sample.xml.utf8).write(to: target.appendingPathComponent("grenzfall-" + edge.sample.name + ".xml"))
            } else {
                blocked += "grenzfall-\(edge.sample.name) gesperrt (\(edge.gaps.map { "\($0)" }.joined(separator: ", ")))\n"
            }
        }
        try Data(blocked.utf8).write(to: target.deletingLastPathComponent().appendingPathComponent("gesperrt.txt"))
        print(EInvoiceCases.all().count)
    }
}
