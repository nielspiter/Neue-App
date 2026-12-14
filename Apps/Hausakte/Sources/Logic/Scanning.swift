import UIKit
import Vision
import PDFKit

/// Texterkennung auf dem Gerät (Vision, SOLL.md P4). Die Bilder verlassen das iPhone nicht.
enum TextRecognizer {
    /// Sprachen der Erkennung (die 8 Sprachen der App); Vision nimmt nur, was es auf dem Gerät kann.
    static let languages = ["de-DE", "en-US", "fr-FR", "es-ES", "it-IT", "pt-BR", "nl-NL", "pl-PL"]

    /// Text einer Seite, Zeile für Zeile von oben nach unten.
    static func recognize(_ image: UIImage) async -> String {
        guard let cg = image.cgImage else { return "" }
        let orientation = image.cgOrientation
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let request = VNRecognizeTextRequest()
                request.recognitionLevel = .accurate
                request.usesLanguageCorrection = true
                if let supported = try? request.supportedRecognitionLanguages() {
                    let wanted = languages.filter { supported.contains($0) }
                    if !wanted.isEmpty { request.recognitionLanguages = wanted }
                }
                let handler = VNImageRequestHandler(cgImage: cg, orientation: orientation, options: [:])
                try? handler.perform([request])
                let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
                continuation.resume(returning: lines.joined(separator: "\n"))
            }
        }
    }

    static func recognize(pages: [UIImage]) async -> [String] {
        var out: [String] = []
        for page in pages { out.append(await recognize(page)) }
        return out
    }
}

extension UIImage {
    var cgOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}

/// PDF-Erzeugung (PDFKit/UIKit, nur auf dem Gerät). Kein Wasserzeichen (SOLL.md 8).
enum PDFMaker {
    /// DIN A4 in Punkten.
    static let a4 = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)

    /// Seitenbilder als PDF: jede Seite A4, Bild eingepasst, als JPEG verkleinert (Speicher schonen).
    static func pdf(from pages: [UIImage]) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: a4)
        return renderer.pdfData { ctx in
            for image in pages {
                ctx.beginPage()
                let img = image.jpegData(compressionQuality: 0.72).flatMap(UIImage.init(data:)) ?? image
                let size = img.size
                guard size.width > 0, size.height > 0 else { continue }
                let scale = min(a4.width / size.width, a4.height / size.height)
                let w = size.width * scale, h = size.height * scale
                img.draw(in: CGRect(x: (a4.width - w) / 2, y: (a4.height - h) / 2, width: w, height: h))
            }
        }
    }

    static func pageCount(_ data: Data) -> Int { PDFDocument(data: data)?.pageCount ?? 0 }

    /// Erste Seite als kleines Bild (Deckblatt, Seitenstreifen).
    static func thumbnail(of url: URL, page: Int = 0, width: CGFloat = 240) -> UIImage? {
        guard let doc = PDFDocument(url: url), let p = doc.page(at: page) else { return nil }
        let bounds = p.bounds(for: .mediaBox)
        let height = bounds.width > 0 ? width * bounds.height / bounds.width : width * 1.414
        return p.thumbnail(of: CGSize(width: width, height: height), for: .mediaBox)
    }
}

/// Gescannte Seiten sofort sichern, bevor die Erkennung läuft: Bricht die App ab, öffnet der Laufzettel beim
/// nächsten Start wieder mit denselben Seiten (nur auf dem Gerät, `Application Support/Inbox`).
enum ScanInbox {
    static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Inbox", isDirectory: true)
    }

    static func save(_ images: [UIImage], in dir: URL = directory) {
        clear(in: dir)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for (i, image) in images.enumerated() {
            guard let data = image.jpegData(compressionQuality: 0.9) else { continue }
            let url = dir.appendingPathComponent(String(format: "page-%03d.jpg", i + 1))
            try? data.write(to: url, options: [.atomic, .completeFileProtection])
        }
    }

    static func load(from dir: URL = directory) -> [UIImage] {
        let files = (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? []
        return files.filter { $0.hasSuffix(".jpg") }.sorted()
            .compactMap { UIImage(contentsOfFile: dir.appendingPathComponent($0).path) }
    }

    static func clear(in dir: URL = directory) {
        try? FileManager.default.removeItem(at: dir)
    }
}

extension DocStore {
    /// Texterkennung für ein schon abgelegtes Papier im Hintergrund zu Ende führen (Teilen und Ansehen warten nie darauf).
    func recognizeLater(_ id: UUID, pages: [UIImage]) {
        Task { @MainActor in
            let texts = await TextRecognizer.recognize(pages: pages)
            guard var doc = docs.first(where: { $0.id == id }) else { return }
            doc.pageTexts = texts
            if doc.deadline == nil, let hit = DeadlineFinder.find(pages: texts) { doc.deadline = hit.deadline }
            update(doc)
        }
    }
}
