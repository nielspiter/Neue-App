import UIKit
import Vision
import PDFKit

/// Eine erkannte Zeile mit ihrer Lage auf der Seite (0…1, Ursprung oben links).
struct TextLine: Equatable, Sendable {
    var text: String
    var box: CGRect
    /// Wie sicher die Erkennung ist (0…1). Text aus der Textebene einer PDF ist immer sicher.
    var confidence: Float = 1
    /// Andere Lesarten der Erkennung, die wahrscheinlichste zuerst.
    var others: [String] = []

    /// Darunter gilt eine Zeile als unsicher gelesen.
    static let sureFrom: Float = 0.8

    /// Beschriftung und Wert einer Tabelle („Kündigungsfrist    3 Monate zum 31.03.2028“) meldet die Erkennung als zwei Stücke.
    /// Stehen sie auf gleicher Höhe und nah beieinander, gehören sie in eine Zeile; getrennte Spalten bleiben getrennt.
    static func mergeRows(_ lines: [TextLine]) -> [TextLine] {
        var out: [TextLine] = []
        for line in lines {
            let i = out.lastIndex { left in
                let overlap = min(left.box.maxY, line.box.maxY) - max(left.box.minY, line.box.minY)
                let gap = line.box.minX - left.box.maxX
                let small = min(left.box.height, line.box.height), large = max(left.box.height, line.box.height)
                return overlap > 0.6 * small && small > 0.65 * large && gap > -0.01 && gap < 0.1
                    && left.text.filter(\.isLetter).count >= 4
            }
            guard let i else { out.append(line); continue }
            out[i] = TextLine(text: out[i].text + " " + line.text, box: out[i].box.union(line.box),
                              confidence: min(out[i].confidence, line.confidence))
        }
        return out
    }
}

/// Gelesener Text je Seite und die Zeilen, bei denen die Erkennung unsicher war.
struct Reading: Equatable, Sendable {
    var texts: [String] = []
    var unsure: Set<String> = []
    /// Andere Lesarten unsicherer Zeilen.
    var others: [String: [String]] = [:]

    mutating func add(_ lines: [TextLine]) {
        texts.append(lines.map(\.text).joined(separator: "\n"))
        for line in lines where line.confidence < TextLine.sureFrom {
            let text = line.text.trimmingCharacters(in: .whitespaces)
            unsure.insert(text)
            if !line.others.isEmpty { others[text] = line.others }
        }
    }
}

/// Texterkennung auf dem Gerät (Vision, SOLL.md P4). Die Bilder verlassen das iPhone nicht.
enum TextRecognizer {
    /// Sprachen der Erkennung (die 8 Sprachen der App); Vision nimmt nur, was es auf dem Gerät kann.
    static let languages = ["de-DE", "en-US", "fr-FR", "es-ES", "it-IT", "pt-BR", "nl-NL", "pl-PL"]

    /// Zeilen einer Seite mit ihrer Lage, von oben nach unten.
    static func lines(in image: UIImage) async -> [TextLine] {
        guard let cg = image.cgImage else { return [] }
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
                let found: [TextLine] = (request.results ?? []).compactMap { r in
                    let candidates = r.topCandidates(3)
                    guard let top = candidates.first else { return nil }
                    let b = r.boundingBox
                    return TextLine(text: top.string, box: CGRect(x: b.minX, y: 1 - b.maxY, width: b.width, height: b.height),
                                    confidence: top.confidence, others: candidates.dropFirst().map(\.string))
                }
                // Ein Firmenzeichen vor dem Namen ist kein Buchstabe des Namens.
                continuation.resume(returning: TextLine.mergeRows(found.map { $0.withoutLogo(in: image) }))
            }
        }
    }

    /// Text einer Seite, Zeile für Zeile von oben nach unten.
    static func recognize(_ image: UIImage) async -> String {
        await lines(in: image).map(\.text).joined(separator: "\n")
    }

    static func read(pages: [UIImage]) async -> Reading {
        var out = Reading()
        for page in pages { out.add(await lines(in: page)) }
        return out
    }

    /// Text aller Seiten einer PDF: Hat eine Seite schon eine Textebene (eingelesenes PDF), wird sie genommen, sonst
    /// wird das Seitenbild gelesen. Seite für Seite, damit auch lange PDFs wenig Speicher brauchen.
    static func read(pdf: PDFDocument) async -> Reading {
        var out = Reading()
        for i in 0..<pdf.pageCount {
            guard let page = pdf.page(at: i) else { out.texts.append(""); continue }
            let layer = page.string?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if layer.count >= 20 {
                out.texts.append(layer)
            } else {
                out.add(await lines(in: PDFMaker.image(of: page, width: 1700)))
            }
        }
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

    /// Bild einer Seite in der gewünschten Breite (Pixel), auf weißem Grund.
    static func image(of page: PDFPage, width: CGFloat) -> UIImage {
        let bounds = page.bounds(for: .mediaBox)
        let turned = abs(page.rotation) % 180 == 90
        let w = turned ? bounds.height : bounds.width, h = turned ? bounds.width : bounds.height
        guard w > 0, h > 0, let ref = page.pageRef else { return UIImage() }
        let size = CGSize(width: width, height: (width * h / w).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            let cg = ctx.cgContext
            cg.interpolationQuality = .high
            cg.translateBy(x: 0, y: size.height)
            cg.scaleBy(x: size.width / w, y: -size.height / h)
            // Berücksichtigt Drehung und Ursprung der Seite.
            cg.concatenate(ref.getDrawingTransform(.mediaBox, rect: CGRect(x: 0, y: 0, width: w, height: h), rotate: 0,
                                                   preserveAspectRatio: true))
            cg.drawPDFPage(ref)
        }
    }
}

/// Was abgelegt werden soll: gescannte Seiten oder ein eingelesenes PDF (bleibt unverändert, mit seiner Textebene).
enum PageSource {
    case images([UIImage])
    case pdf(Data)

    var pageCount: Int {
        switch self {
        case .images(let images): return images.count
        case .pdf(let data): return PDFMaker.pageCount(data)
        }
    }

    func pdfData() -> Data {
        switch self {
        case .images(let images): return PDFMaker.pdf(from: images)
        case .pdf(let data): return data
        }
    }

    /// Erste Seite als Vorschau.
    func previews() -> [UIImage] {
        switch self {
        case .images(let images): return Array(images.prefix(1))
        case .pdf(let data):
            guard let pdf = PDFDocument(data: data) else { return [] }
            return pdf.page(at: 0).map { [PDFMaker.image(of: $0, width: 1060)] } ?? []
        }
    }

    func read() async -> Reading {
        switch self {
        case .images(let images): return await TextRecognizer.read(pages: images)
        case .pdf(let data):
            guard let pdf = PDFDocument(data: data) else { return Reading() }
            return await TextRecognizer.read(pdf: pdf)
        }
    }

    func texts() async -> [String] { await read().texts }

    enum ReadError: Error { case unreadable, locked }

    /// Datei aus „Dateien“ einlesen: PDF (ohne Passwort) oder Bild.
    static func read(_ url: URL) throws -> PageSource {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else { throw ReadError.unreadable }
        return try read(data)
    }

    static func read(_ data: Data) throws -> PageSource {
        if let pdf = PDFDocument(data: data) {
            if pdf.isLocked { throw ReadError.locked }
            guard pdf.pageCount > 0 else { throw ReadError.unreadable }
            return .pdf(data)
        }
        if let image = UIImage(data: data) { return .images([image]) }
        throw ReadError.unreadable
    }
}

/// Seiten sofort sichern, bevor die Erkennung läuft: Bricht die App ab, öffnet der Laufzettel beim
/// nächsten Start wieder mit denselben Seiten (nur auf dem Gerät, `Application Support/Inbox`).
enum ScanInbox {
    /// Sichern und Löschen nacheinander und nicht im Hauptfaden: Viele Seiten sollen die App nicht anhalten.
    static let queue = DispatchQueue(label: "akte.inbox", qos: .userInitiated)

    static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Inbox", isDirectory: true)
    }

    static func save(_ source: PageSource, in dir: URL = directory) {
        clear(in: dir)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        switch source {
        case .images(let images):
            for (i, image) in images.enumerated() {
                guard let data = image.jpegData(compressionQuality: 0.9) else { continue }
                write(data, dir.appendingPathComponent(String(format: "page-%03d.jpg", i + 1)))
            }
        case .pdf(let data):
            write(data, dir.appendingPathComponent("source.pdf"))
        }
    }

    private static func write(_ data: Data, _ url: URL) {
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    static func load(from dir: URL = directory) -> PageSource? {
        if let data = try? Data(contentsOf: dir.appendingPathComponent("source.pdf")) { return .pdf(data) }
        let files = (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? []
        let images = files.filter { $0.hasSuffix(".jpg") }.sorted()
            .compactMap { UIImage(contentsOfFile: dir.appendingPathComponent($0).path) }
        return images.isEmpty ? nil : .images(images)
    }

    static func clear(in dir: URL = directory) {
        try? FileManager.default.removeItem(at: dir)
    }
}

extension DocStore {
    /// Texterkennung für schon abgelegte Papiere im Hintergrund zu Ende führen (Teilen und Ansehen warten nie darauf).
    /// Läuft nach dem Ablegen, bei jedem Start und nach jedem Nachladen, falls die App vorher beendet wurde.
    func recognizePending() async {
        for doc in docs.filter(\.needsText) {
            // Inzwischen gelesen (Ablegen, zweiter Durchgang) oder gelöscht?
            guard docs.contains(where: { $0.id == doc.id && $0.needsText }) else { continue }
            await readText(of: doc.id)
        }
    }

    /// Verzeichnis neu lesen und unterbrochene Texterkennung fortsetzen. Die Papiere sind sofort da; die Aufgabe endet mit dem letzten Text.
    @discardableResult
    func reload() -> Task<Void, Never>? {
        load()
        guard !isUnreadable, docs.contains(where: \.needsText) else { return nil }
        return Task { await recognizePending() }
    }

    /// Text eines Papiers aus seiner PDF lesen und eintragen.
    func readText(of id: UUID) async {
        guard let doc = docs.first(where: { $0.id == id }), let pdf = PDFDocument(url: pdfURL(for: doc)) else { return }
        let reading = await TextRecognizer.read(pdf: pdf)
        applyText(reading.texts, unsure: reading.unsure, to: id)
    }

    /// Trägt erkannten Text ein und füllt nur Felder, die der Nutzer nicht selbst gesetzt hat. Unsicher gelesene Namen kommen
    /// nicht in den Titel.
    func applyText(_ texts: [String], unsure: Set<String> = [], to id: UUID, now: Date = AppClock.now) {
        guard var doc = docs.first(where: { $0.id == id }) else { return }
        // Papiere aus früheren Fassungen ohne Vermerk: „Sonstiges“ war dort nie eine bewusste Wahl.
        let again = doc.openFields == nil
        let open = Set(doc.openFields ?? (doc.pageTexts.isEmpty && doc.kind == .other ? Doc.OpenField.allCases : []))
        let draft = FilingDraft.make(pageTexts: texts, pdf: Data(), pageCount: doc.pageCount, now: now)
        doc.pageTexts = texts.isEmpty ? [""] : texts
        doc.openFields = nil
        if open.contains(.kind), draft.kind != .other { doc.kind = draft.kind }
        if open.contains(.folder), draft.kind != .other { doc.folder = draft.folder }
        if open.contains(.title) {
            let parts = Classifier.titleParts(text: texts.joined(separator: "\n"), kind: doc.kind, unsure: unsure)
            let title = parts.prefix(2).joined(separator: ", ")
            if !title.isEmpty { doc.title = title }
        }
        // Wie auf der Ablegen-Seite: nur, wenn genau eine Person des Haushalts auf dem Papier steht.
        if open.contains(.person), doc.personID == nil { doc.personID = FilingDraft.person(in: texts.joined(separator: "\n"), people: people) }
        if doc.deadline == nil, doc.noDeadline != true, open.contains(.deadline) || again { doc.deadline = draft.deadline }
        update(doc)
    }
}
