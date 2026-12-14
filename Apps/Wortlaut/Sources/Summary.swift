import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Zusammenfassung nur mit Apples Sprachmodell **auf diesem iPhone** (iOS 26 und Apple Intelligence).
/// Ohne dieses Modell gibt es keine Zusammenfassung; die App zeigt dann ehrlich die markierten Stellen.
enum OnDeviceSummary {
    static var isAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            if case .available = SystemLanguageModel.default.availability { return true }
        }
        #endif
        return false
    }

    /// Längere Abschriften werden gekürzt, damit sie in das kleine Modell passen.
    static let maxCharacters = 12_000

    static func summarize(_ text: String, languageCode: String) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            guard isAvailable, !text.isEmpty else { return nil }
            let english = languageCode.hasPrefix("en")
            let instructions = english
                ? "Summarize the conversation transcript in 3 to 6 short bullet points, then list agreed tasks with \"Task:\". Use only facts from the text."
                : "Fasse die Abschrift eines Gesprächs in 3 bis 6 kurzen Stichpunkten zusammen und nenne danach vereinbarte Aufgaben mit „Aufgabe:“. Nur Fakten aus dem Text."
            let session = LanguageModelSession(instructions: instructions)
            do {
                let response = try await session.respond(to: String(text.prefix(maxCharacters)))
                let content = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
                return content.isEmpty ? nil : content
            } catch {
                return nil
            }
        }
        #endif
        return nil
    }
}
