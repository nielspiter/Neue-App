import UIKit
import Vision
import PDFKit
import Observation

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

    /// `notLoaded`: Die Datei selbst kam nicht an, etwa weil sie noch in iCloud liegt. Das ist etwas anderes als eine falsche Art von Datei.
    enum ReadError: Error { case unreadable, locked, notLoaded }

    /// Datei aus „Dateien“ einlesen: PDF (ohne Passwort) oder Bild.
    static func read(_ url: URL) throws -> PageSource {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else { throw ReadError.notLoaded }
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
/// Erst wenn alle Seiten geschrieben sind, wird aus `<Kennung>.<Gesamtzahl>.teil` der Ordner `<Kennung>`. Ordner und Dateien nennen die Gesamtzahl:
/// Fehlt nach einem Abbruch eine Seite, auch die erste, ist das beim Laden zu sehen und wird gesagt (`Gap`). Vorhandene Seiten löscht nur der Nutzer.
enum ScanInbox {
    /// Sichern und Löschen nacheinander und nicht im Hauptfaden: Viele Seiten sollen die App nicht anhalten.
    static let queue = DispatchQueue(label: "akte.inbox", qos: .userInitiated)

    /// Von einem Papier sind nicht alle Seiten da. `total` ist `nil` bei Seiten aus früheren Fassungen, die keine Gesamtzahl kannten.
    struct Gap: Equatable {
        let saved: Int
        let total: Int?

        var text: String { total.map { T("inbox.gap", saved, $0) } ?? T("inbox.gap.unknown") }

        /// „Verloren“ steht nur da, wenn wirklich Seiten fehlen.
        var body: String {
            if saved == 0 { return T("inbox.lost.body") }
            return total == nil ? T("inbox.gap.unknown.body") : T("inbox.gap.body")
        }
    }

    /// Ein gesichertes Papier, das noch nicht abgelegt ist.
    struct Pending: Identifiable {
        let id: UUID
        let source: PageSource
        var gap: Gap?
        /// Der Nutzer hat „Ablegen“ mit den geretteten Seiten gewählt (`acceptRest`).
        var isAccepted = false
        /// Für dieses Papier wurde ein anderes neu gescannt (`Intake.replacing`).
        var replaces: UUID?
    }

    static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Inbox", isDirectory: true)
    }

    private static let partial = "teil"
    /// Steht im Ordnernamen statt der Gesamtzahl: Seiten aus einer früheren Fassung.
    private static let adopted = "alt"
    /// Leere Datei neben den Seiten, siehe `acceptRest`.
    private static let accepted = "rest"
    /// Datei neben den Seiten mit der Kennung des Papiers, das dieses ersetzt.
    private static let replaced = "ersetzt"
    /// Endung eines Ordners, der nicht mehr gilt und nur noch zu löschen ist. Umbenannt wird in einem Schritt, gelöscht Datei für Datei: Endet die
    /// App dabei, bleibt so kein halbes Papier zurück.
    private static let gone = ".weg"

    private static func folder(_ id: UUID, in dir: URL) -> URL { dir.appendingPathComponent(id.uuidString, isDirectory: true) }
    private static func partialFolder(_ id: UUID, _ mark: String, in dir: URL) -> URL {
        dir.appendingPathComponent([id.uuidString, mark, partial].joined(separator: "."), isDirectory: true)
    }

    private static func goneFolder(_ id: UUID, in dir: URL) -> URL {
        dir.appendingPathComponent([id.uuidString, UUID().uuidString].joined(separator: ".") + gone, isDirectory: true)
    }

    private static func names(in dir: URL) -> [String] { (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? [] }

    /// Sichert alle Seiten. `false`, wenn eine fehlt (Speicher voll): Dann bleibt, was geschrieben ist, als unvollständig liegen. Lagen unter
    /// der Kennung schon Seiten (andere Reihenfolge), gehen sie erst, wenn alle neuen geschrieben sind.
    @discardableResult
    static func save(_ source: PageSource, id: UUID = UUID(), replacing old: UUID? = nil, in dir: URL = directory,
                     writer: (Data, URL) throws -> Void = ScanInbox.write) -> Bool {
        let part = partialFolder(id, String(source.pageCount), in: dir)
        // Reste eines gescheiterten Versuchs in anderer Reihenfolge dürfen sich nicht mit den neuen Seiten mischen.
        try? FileManager.default.removeItem(at: part)
        do { try FileManager.default.createDirectory(at: part, withIntermediateDirectories: true) } catch { return false }
        if let old { try? Data(old.uuidString.utf8).write(to: part.appendingPathComponent(replaced)) }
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
        let whole = folder(id, in: dir), before = goneFolder(id, in: dir)
        let hadPages = FileManager.default.fileExists(atPath: whole.path)
        do {
            if hadPages { try FileManager.default.moveItem(at: whole, to: before) }
        } catch {
            return false
        }
        do {
            try FileManager.default.moveItem(at: part, to: whole)
        } catch {
            if hadPages { try? FileManager.default.moveItem(at: before, to: whole) }
            return false
        }
        if hadPages { try? FileManager.default.removeItem(at: before) }
        return true
    }

    static func write(_ data: Data, to url: URL) throws {
        try data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    /// Alle gesicherten Papiere, das älteste zuerst. Was sich gerade nicht lesen lässt (iPhone gesperrt), fehlt hier und bleibt für das nächste
    /// Mal liegen: Es ist nicht verloren.
    static func pending(in dir: URL = directory, reader: (URL) throws -> Data = { try Data(contentsOf: $0) }) -> [Pending] {
        adoptOldPages(in: dir)
        for name in names(in: dir) where name.hasSuffix(gone) { try? FileManager.default.removeItem(at: dir.appendingPathComponent(name)) }
        let folders = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.creationDateKey])) ?? []
        func created(_ url: URL) -> Date { (try? url.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? .distantPast }
        func paper(_ url: URL) throws -> Pending? {
            let parts = url.lastPathComponent.components(separatedBy: ".")
            guard let id = UUID(uuidString: parts[0]) else { return nil }
            return try read(url, id: id, total: parts.count > 2 ? Int(parts[1]) : nil, reader: reader)
        }
        // Ganze Ordner zuerst: Daneben kann vom Umstellen noch ein angefangener mit derselben Kennung liegen.
        let whole = Set(folders.map(\.lastPathComponent).filter { UUID(uuidString: $0) != nil })
        let sorted = folders.map { (url: $0, date: created($0)) }.sorted { $0.date < $1.date }.map(\.url)
        return sorted.compactMap { url -> Pending? in
            let name = url.lastPathComponent
            guard whole.contains(name) else { return whole.contains(name.components(separatedBy: ".")[0]) ? nil : try? paper(url) }
            do {
                let kept = try paper(url)
                if let kept, kept.gap == nil { return kept }
                // Fehlen darin Seiten und liegt die neue Fassung ganz daneben, gilt sie (frühere Fassungen löschten zuerst).
                let others = try sorted.filter { $0.lastPathComponent.hasPrefix(name + ".") }.compactMap { try paper($0) }
                return others.first { $0.gap == nil } ?? kept ?? others.first
            } catch {
                return nil
            }
        }
    }

    /// Wirft, wenn sich eine Datei gerade nicht lesen lässt.
    private static func read(_ folder: URL, id: UUID, total marked: Int?, reader: (URL) throws -> Data) throws -> Pending? {
        let all = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        let old = replacedID(in: folder)
        if all.contains("source.pdf"), let data = try content(of: folder.appendingPathComponent("source.pdf"), reader) {
            return Pending(id: id, source: .pdf(data), replaces: old)
        }
        let files = all.filter { $0.hasSuffix(".jpg") }.sorted()
        let images = try files.compactMap { try image(at: folder.appendingPathComponent($0), reader) }
        let total = marked ?? files.compactMap { Self.total(in: $0) }.max()
        // Ein leerer Ordner ohne Gesamtzahl gehört zu keinem Papier.
        if all.isEmpty, total == nil {
            try? FileManager.default.removeItem(at: folder)
            return nil
        }
        let gap = images.count == total ? nil : Gap(saved: images.count, total: total)
        return Pending(id: id, source: .images(images), gap: gap, isAccepted: all.contains(accepted), replaces: old)
    }

    /// Vermerkt vor dem Schreiben der PDF, dass sie nur aus den geretteten Seiten besteht. Endet die App vor dem Verzeichnis, ist nur so zu
    /// wissen, dass ihr Seiten fehlen: An der PDF selbst ist es nicht zu sehen.
    static func acceptRest(_ id: UUID, in dir: URL = directory) {
        for name in names(in: dir) where name.hasPrefix(id.uuidString) {
            let mark = dir.appendingPathComponent(name).appendingPathComponent(accepted)
            FileManager.default.createFile(atPath: mark.path, contents: Data())
        }
    }

    private static func replacedID(in folder: URL) -> UUID? {
        guard let data = try? Data(contentsOf: folder.appendingPathComponent(replaced)) else { return nil }
        return UUID(uuidString: String(decoding: data, as: UTF8.self))
    }

    /// `nil`, wenn die Datei fehlt oder kaputt ist. Bei gesperrtem iPhone (Dateischutz) wirft es.
    private static func content(of url: URL, _ reader: (URL) throws -> Data) throws -> Data? {
        do {
            return try reader(url)
        } catch CocoaError.fileReadNoPermission {
            throw CocoaError(.fileReadNoPermission)
        } catch {
            return nil
        }
    }

    /// Nur ganze Bilder: Ein abgeschnittenes JPEG ließe sich öffnen, wäre aber unten grau.
    private static func image(at url: URL, _ reader: (URL) throws -> Data) throws -> UIImage? {
        guard let data = try content(of: url, reader), data.suffix(2).elementsEqual([0xFF, 0xD9]) else { return nil }
        return UIImage(data: data)
    }

    /// „page-003-of-020.jpg“ → 20.
    private static func total(in name: String) -> Int? {
        let parts = name.replacingOccurrences(of: ".jpg", with: "").components(separatedBy: "-of-")
        return parts.count == 2 ? Int(parts[1]) : nil
    }

    /// Frühere Fassungen legten die Seiten ohne eigenen Ordner und ohne Gesamtzahl ab. Endet die App dabei, geht es beim nächsten Mal in demselben
    /// Ordner weiter: Aus einem Papier werden nie zwei.
    static func adoptOldPages(in dir: URL, move: (URL, URL) throws -> Void = { try FileManager.default.moveItem(at: $0, to: $1) }) {
        let all = names(in: dir)
        let old = all.filter { $0.hasSuffix(".jpg") || $0 == "source.pdf" }.sorted()
        guard !old.isEmpty else { return }
        let started = all.first { $0.hasSuffix("." + adopted + "." + partial) }
        let target = started.map { dir.appendingPathComponent($0, isDirectory: true) } ?? partialFolder(UUID(), adopted, in: dir)
        guard (try? FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)) != nil else { return }
        for name in old { try? move(dir.appendingPathComponent(name), target.appendingPathComponent(name)) }
    }

    /// Was noch abzulegen ist. Papiere, die schon in der Akte stehen (App gleich nach dem Ablegen beendet), räumt das weg.
    static func waiting(filed: Set<UUID>, in dir: URL = directory) async -> [Pending] { await check(filed: filed, in: dir).pending }

    /// Wie `waiting`; `replaced` sind die Papiere, an deren Stelle ein abgelegtes oder ganz gesichertes getreten ist. Sie sind hier schon geräumt.
    static func check(filed: Set<UUID>, in dir: URL = directory) async -> (pending: [Pending], replaced: Set<UUID>) {
        await withCheckedContinuation { continuation in
            queue.async { continuation.resume(returning: settle(filed: filed, in: dir)) }
        }
    }

    private static func settle(filed: Set<UUID>, in dir: URL) -> (pending: [Pending], replaced: Set<UUID>) {
        // Neues Papier → altes, wie `Intake` es beim Sichern vermerkt hat.
        var links: [UUID: UUID] = [:]
        for name in names(in: dir) where !name.hasSuffix(gone) {
            guard let id = UUID(uuidString: name.components(separatedBy: ".")[0]) else { continue }
            if let old = replacedID(in: dir.appendingPathComponent(name)) { links[id] = old }
        }
        var replaced: Set<UUID> = []
        func follow(_ id: UUID) {
            var next = links[id]
            while let old = next, old != id, replaced.insert(old).inserted { next = links[old] }
        }
        filed.forEach(follow)
        filed.union(replaced).forEach { clear($0, in: dir) }
        var left = pending(in: dir)
        for paper in left where paper.gap == nil { follow(paper.id) }
        // Vom neuen Scan ist keine Seite da, das alte Papier aber wartet noch: Eines genügt.
        let waiting = Set(left.map(\.id)).subtracting(replaced)
        let empty = left.filter { paper in paper.source.pageCount == 0 && paper.replaces.map(waiting.contains) == true }.map(\.id)
        let out = replaced.union(empty)
        out.forEach { clear($0, in: dir) }
        left.removeAll { out.contains($0.id) }
        return (left, replaced)
    }

    /// Ein Papier: abgelegt, verworfen oder neu gescannt.
    static func clear(_ id: UUID, in dir: URL = directory) {
        for name in names(in: dir) where name.hasPrefix(id.uuidString) {
            var url = dir.appendingPathComponent(name)
            if !name.hasSuffix(gone) {
                let target = goneFolder(id, in: dir)
                if (try? FileManager.default.moveItem(at: url, to: target)) != nil { url = target }
            }
            try? FileManager.default.removeItem(at: url)
        }
    }

    /// Alles („Alle Daten löschen“).
    static func clear(in dir: URL = directory) {
        try? FileManager.default.removeItem(at: dir)
    }
}

/// Seiten auf dem Weg zum Ablegen: sichern, melden, was nicht gesichert ist, und danach räumen.
@MainActor
@Observable
final class Intake {
    /// Papiere, deren Seiten nicht (ganz) gesichert sind; „Ablegen“ sagt das.
    private(set) var unsaved: Set<UUID> = []
    /// „Neu scannen“: Das nächste gesicherte Papier ersetzt dieses.
    @ObservationIgnored var replacing: UUID?
    /// Neues Papier → altes. Das alte geht erst, wenn das neue gesichert oder abgelegt ist.
    @ObservationIgnored private var old: [UUID: UUID] = [:]
    @ObservationIgnored private let dir: URL
    @ObservationIgnored private let writer: (Data, URL) throws -> Void

    init(dir: URL = ScanInbox.directory, writer: @escaping (Data, URL) throws -> Void = ScanInbox.write) {
        self.dir = dir
        self.writer = writer
    }

    /// Sichert die Seiten im Hintergrund.
    func secure(_ source: PageSource, id: UUID, store: DocStore, done: (() -> Void)? = nil) {
        if let replacing { old[id] = replacing }
        replacing = nil
        let dir = self.dir, writer = self.writer, before = old[id]
        ScanInbox.queue.async {
            let isSaved = ScanInbox.save(source, id: id, replacing: before, in: dir, writer: writer)
            Task { @MainActor in
                if isSaved {
                    self.unsaved.remove(id)
                    self.dropOld(of: id, store: store)
                } else {
                    self.unsaved.insert(id)
                }
                done?()
            }
        }
    }

    /// Legt ein Papier in die Akte und räumt seine Seiten. `isRest`: Es besteht nur aus den geretteten Seiten; das wird vor der PDF vermerkt.
    @discardableResult
    func file(_ doc: Doc, pdf: Data, isRest: Bool, store: DocStore) throws -> Doc {
        if isRest { acceptRest(doc.id) }
        let saved = try store.add(doc, pdf: pdf)
        filed(doc.id, store: store)
        return saved
    }

    /// Gleich wird mit fehlenden Seiten abgelegt.
    func acceptRest(_ id: UUID) { ScanInbox.acceptRest(id, in: dir) }

    /// Es liegt in der Akte: Nach einem Absturz soll es nicht noch einmal zum Ablegen erscheinen, auch das nicht, das es ersetzt.
    func filed(_ id: UUID, store: DocStore) {
        dropOld(of: id, store: store)
        clear(id)
    }

    /// Verworfen. Was es ersetzen sollte, bleibt und erscheint wieder.
    func discarded(_ id: UUID, store: DocStore) {
        old[id] = nil
        store.dropOrphan(id)
        clear(id)
    }

    private func dropOld(of id: UUID, store: DocStore) {
        guard let gone = old.removeValue(forKey: id) else { return }
        // Auch das, was dieses schon ersetzen sollte (zweimal neu gescannt, beide Male Speicher voll).
        dropOld(of: gone, store: store)
        store.dropOrphan(gone)
        clear(gone)
    }

    private func clear(_ id: UUID) {
        unsaved.remove(id)
        let dir = self.dir
        ScanInbox.queue.async { ScanInbox.clear(id, in: dir) }
    }

    #if DEBUG
    /// Nur für das Foto dieses Hinweises.
    func showUnsaved(_ id: UUID) { unsaved.insert(id) }
    #endif
}

/// Was nach einem Abbruch wieder zum Ablegen erscheint.
@MainActor
enum Recovery {
    /// Räumt, was schon abgelegt, gelöscht oder ersetzt ist, und nennt das nächste wartende Papier.
    static func offer(in store: DocStore, dir: URL = ScanInbox.directory) async -> ScannedPages? {
        let done = Set(store.docs.map(\.id)).union(store.index.trashed ?? [])
        let found = await ScanInbox.check(filed: done, in: dir)
        found.replaced.forEach(store.dropOrphan)
        return next(in: store, inbox: found.pending)
    }

    /// Zuerst eine fertige PDF ohne Eintrag in der Akte, dann gesicherte Seiten. Beide können dasselbe Papier sein (gleiche Kennung). Die PDF
    /// gilt als vollständig, außer der Nutzer hat sie aus dem geretteten Rest abgelegt (`ScanInbox.acceptRest`). Ohne eine
    /// einzige Seite (`pageCount == 0`) bleibt nur der Hinweis.
    static func next(in store: DocStore, inbox: [ScanInbox.Pending]) -> ScannedPages? {
        guard !store.isUnreadable else { return nil }
        for id in store.orphans {
            if let data = try? Data(contentsOf: store.pdfURL(id)), PDFMaker.pageCount(data) > 0 {
                let rest = inbox.first { $0.id == id && $0.isAccepted && $0.gap?.saved == PDFMaker.pageCount(data) }
                return ScannedPages(id: id, source: .pdf(data), gap: rest?.gap)
            }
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
        // Inzwischen andere Seiten: Dieser Text gehört zur alten Fassung.
        guard docs.first(where: { $0.id == id })?.revision == doc.revision else { return }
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
