import Foundation
import Vision

/// Liest den Text auf Fotos, nur auf dem iPhone. Damit prüft das feste Betrugs-Netz auch Bildschirmfotos.
enum PhotoText {
    /// Leerer Text, wenn nichts zu lesen ist.
    static func read(_ images: [Data]) async -> String {
        await Task.detached(priority: .userInitiated) {
            images.map(lines).joined(separator: "\n")
        }.value
    }

    private static func lines(_ image: Data) -> String {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        request.recognitionLanguages = ["de-DE", "en-US", "fr-FR", "es-ES", "it-IT", "pt-BR"]
        try? VNImageRequestHandler(data: image, options: [:]).perform([request])
        // Zeilen einer Sprechblase gehören zusammen; ein Umbruch wäre für das Netz ein Satzende.
        return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
    }
}
