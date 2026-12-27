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

/// Seiten sofort sichern, bevor die Erkennung läuft: Endet die App, öffnet sich „Ablegen“ beim nächsten Start wieder mit denselben Seiten
/// (nur auf dem Gerät, `Application Support/Inbox`). Je Papier ein Ordner, benannt nach der Kennung, die das Papier auch in der Akte bekommt.
/// Erst wenn alle Seiten geschrieben sind, wird aus `<Kennung>.teil` der Ordner `<Kennung>`. Jede Datei nennt die Gesamtzahl der Seiten: Fehlt
/// nach einem Abbruch eine, ist das beim Laden zu sehen und wird gesagt (`Gap`). Vorhandene Seiten löscht nur der Nutzer.
enum ScanInbox {
    /// Sichern und Löschen nacheinander und nicht im Hauptfaden: Viele Seiten sollen die App nicht anhalten.
    static let queue = DispatchQueue(label: "akte.inbox", qos: .userInitiated)

    /// Von einem Papier sind nicht alle Seiten da. `total` ist `nil` bei Seiten aus früheren Fassungen, die keine Gesamtzahl kannten.
    struct Gap: Equatable {
        let saved: Int
        let total: Int?

        var text: String { total.map { T("inbox.gap", saved, $0) } ?? T("inbox.gap.unknown") }
    }

    /// Ein gesichertes Papier, das noch nicht abgelegt ist.
    struct Pending: Identifiable {
        let id: UUID
        let source: PageSource
        var gap: Gap?
    }

    static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Inbox", isDirectory: true)
    }

    private static let partial = "teil"

    private static func folder(_ id: UUID, in dir: URL) -> URL { dir.appendingPathComponent(id.uuidString, isDirectory: true) }
    private static func partialFolder(_ id: UUID, in dir: URL) -> URL { folder(id, in: dir).appendingPathExtension(partial) }

    /// Sichert alle Seiten. `false`, wenn eine fehlt (Speicher voll): Dann bleibt, was geschrieben ist, als unvollständig liegen.
    @discardableResult
    static func save(_ source: PageSource, id: UUID = UUID(), in dir: URL = directory,
                     writer: (Data, URL) throws -> Void = ScanInbox.write) -> Bool {
        let part = partialFolder(id, in: dir)
        do { try FileManager.default.createDirectory(at: part, withIntermediateDirectories: true) } catch { return false }
        var isWhole = true
        switch source {
        case .images(let images):
            for (i, image) in images.enumerated() {
                autoreleasepool {
                    let name = String(format: "page-%03d-of-%03d.jpg", i + 1, images.count)
                    do {
                        guard let data = image.jpegData(compressionQuality: 0.9) else { throw CocoaError(.fileWriteUnknown) }
                        try writer(data, part.appendingPathComponent(name))
                    } catch {
                        isWhole = false
                    }
                }
            }
        case .pdf(let data):
            do { try writer(data, part.appendingPathComponent("source.pdf")) } catch { isWhole = false }
        }
        guard isWhole else { return false }
        do { try FileManager.default.moveItem(at: part, to: folder(id, in: dir)) } catch { return false }
        return true
    }

    static func write(_ data: Data, to url: URL) throws {
        try data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    /// Alle gesicherten Papiere, das älteste zuerst.
    static func pending(in dir: URL = directory) -> [Pending] {
        adoptOldPages(in: dir)
        let folders = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.creationDateKey])) ?? []
        func created(_ url: URL) -> Date { (try? url.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? .distantPast }
        return folders.map { (url: $0, date: created($0)) }.sorted { $0.date < $1.date }.compactMap { read($0.url) }
    }

    private static func read(_ folder: URL) -> Pending? {
        guard let id = UUID(uuidString: folder.deletingPathExtension().lastPathComponent) else { return nil }
        if let data = try? Data(contentsOf: folder.appendingPathComponent("source.pdf")) { return Pending(id: id, source: .pdf(data)) }
        guard let all = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return nil }
        // Abbruch vor der ersten Seite: Es gibt nichts zu retten.
        if all.isEmpty { try? FileManager.default.removeItem(at: folder) }
        let files = all.filter { $0.hasSuffix(".jpg") }.sorted()
        let images = files.compactMap { image(at: folder.appendingPathComponent($0)) }
        guard !images.isEmpty else { return nil }
        let total = files.compactMap { Self.total(in: $0) }.max()
        let gap = images.count == total ? nil : Gap(saved: images.count, total: total)
        return Pending(id: id, source: .images(images), gap: gap)
    }

    /// Nur ganze Bilder: Ein abgeschnittenes JPEG ließe sich öffnen, wäre aber unten grau.
    private static func image(at url: URL) -> UIImage? {
        guard let data = try? Data(contentsOf: url), data.suffix(2).elementsEqual([0xFF, 0xD9]) else { return nil }
        return UIImage(data: data)
    }

    /// „page-003-of-020.jpg“ → 20.
    private static func total(in name: String) -> Int? {
        let parts = name.replacingOccurrences(of: ".jpg", with: "").components(separatedBy: "-of-")
        return parts.count == 2 ? Int(parts[1]) : nil
    }

    /// Frühere Fassungen legten die Seiten ohne eigenen Ordner und ohne Gesamtzahl ab.
    private static func adoptOldPages(in dir: URL) {
        let fm = FileManager.default
        let old = ((try? fm.contentsOfDirectory(atPath: dir.path)) ?? []).filter { $0.hasSuffix(".jpg") || $0 == "source.pdf" }
        guard !old.isEmpty else { return }
        let target = partialFolder(UUID(), in: dir)
        guard (try? fm.createDirectory(at: target, withIntermediateDirectories: true)) != nil else { return }
        for name in old { try? fm.moveItem(at: dir.appendingPathComponent(name), to: target.appendingPathComponent(name)) }
    }

    /// Was noch abzulegen ist. Papiere, die schon in der Akte stehen (App gleich nach dem Ablegen beendet), räumt das weg.
    static func waiting(filed: Set<UUID>, in dir: URL = directory) async -> [Pending] {
        await withCheckedContinuation { continuation in
            queue.async {
                filed.forEach { clear($0, in: dir) }
                continuation.resume(returning: pending(in: dir))
            }
        }
    }

    /// Ein Papier: abgelegt, verworfen oder neu gescannt.
    static func clear(_ id: UUID, in dir: URL = directory) {
        try? FileManager.default.removeItem(at: folder(id, in: dir))
        try? FileManager.default.removeItem(at: partialFolder(id, in: dir))
    }

    /// Alles („Alle Daten löschen“).
    static func clear(in dir: URL = directory) {
        try? FileManager.default.removeItem(at: dir)
    }
}

/// Was nach einem Abbruch wieder zum Ablegen erscheint.
@MainActor
enum Recovery {
    /// Zuerst eine fertige PDF ohne Eintrag in der Akte, dann gesicherte Seiten. Beide können dasselbe Papier sein (gleiche Kennung); die PDF
    /// ist dann immer vollständig.
    static func next(in store: DocStore, inbox: [ScanInbox.Pending]) -> ScannedPages? {
        guard !store.isUnreadable else { return nil }
        for id in store.orphans {
            if let data = try? Data(contentsOf: store.pdfURL(id)), PDFMaker.pageCount(data) > 0 { return ScannedPages(id: id, source: .pdf(data)) }
        }
        let filed = Set(store.docs.map(\.id))
        return inbox.first { !filed.contains($0.id) }.map { ScannedPages(id: $0.id, source: $0.source, gap: $0.gap) }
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
