import SwiftUI
import UIKit
import UniformTypeIdentifiers
import UserNotifications
import PhotoCore

// MARK: - Entdecker-Rang (wächst mit den Funden, fällt nie zurück)

struct ExplorerRank: Equatable {
    let level: Int
    let minFinds: Int
    let nextAt: Int?

    static let steps = [0, 5, 15, 30, 60, 100]

    static func of(finds count: Int) -> ExplorerRank {
        let index = steps.lastIndex { count >= $0 } ?? 0
        return ExplorerRank(level: index, minFinds: steps[index], nextAt: index + 1 < steps.count ? steps[index + 1] : nil)
    }

    var title: String { T("rank.\(level)") }
    var symbol: String { ["pawprint.fill", "magnifyingglass", "map.fill", "leaf.fill", "globe.europe.africa.fill", "crown.fill"][level] }

    /// Fortschritt bis zum nächsten Rang (0...1).
    func progress(finds count: Int) -> Double {
        guard let nextAt else { return 1 }
        return Double(count - minFinds) / Double(nextAt - minFinds)
    }
}

// MARK: - Entdecker-Buch als PDF (für Eltern, Großeltern, Kita)

/// Ein Fund als einfache Daten, damit das Buch außerhalb von SwiftData gezeichnet werden kann.
struct BookEntry: Sendable {
    let name: String
    let date: Date
    let category: String
    let explanation: [String]
    let funFact: String
    let photo: Data?
}

struct ExplorerBook: Transferable {
    let title: String
    let entries: [BookEntry]

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .pdf) { book in
            SentTransferredFile(try book.write())
        }
        .suggestedFileName(T("book.file") + ".pdf")
    }

    private static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("entdecker-buch", isDirectory: true) }

    /// Frühere Buch-Dateien löschen (beim Start und bei „Alle Daten löschen“); geteilt sind sie dann längst.
    static func removeOldFiles() { try? FileManager.default.removeItem(at: folder) }

    func write() throws -> URL {
        try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let url = Self.folder.appendingPathComponent("\(T("book.file")).pdf")
        try render().write(to: url, options: .atomic)
        return url
    }

    /// DIN A4, eine Seite je Fund, vorne ein Deckblatt.
    func render() -> Data {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 48
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let accent = UIColor(rgb: 0xD9480F)
        func draw(_ text: String, font: UIFont, color: UIColor = .black, at y: CGFloat, width: CGFloat = page.width - 2 * margin) -> CGFloat {
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineSpacing = 3
            let attributed = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: paragraph])
            let rect = attributed.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
            attributed.draw(with: CGRect(x: margin, y: y, width: width, height: rect.height), options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
            return y + ceil(rect.height)
        }
        let rounded: (CGFloat, UIFont.Weight) -> UIFont = { size, weight in
            let base = UIFont.systemFont(ofSize: size, weight: weight)
            return base.fontDescriptor.withDesign(.rounded).map { UIFont(descriptor: $0, size: size) } ?? base
        }
        return renderer.pdfData { ctx in
            ctx.beginPage()
            var y: CGFloat = 220
            y = draw(title, font: rounded(34, .heavy), color: accent, at: y)
            y = draw(T("book.cover", entries.count), font: rounded(16, .regular), color: .darkGray, at: y + 12)
            for entry in entries {
                ctx.beginPage()
                var y: CGFloat = margin
                if let data = entry.photo, let image = UIImage(data: data) {
                    let side: CGFloat = 260
                    // Sticker sind freigestellt: ganz zeigen, nicht beschneiden.
                    let scale = min(side / image.size.width, side / image.size.height)
                    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
                    image.draw(in: CGRect(x: margin, y: y + (side - size.height) / 2, width: size.width, height: size.height))
                    y += side + 20
                }
                y = draw(entry.name, font: rounded(30, .bold), at: y)
                y = draw("\(entry.category) · \(entry.date.shown(.long))", font: rounded(13, .medium), color: .gray, at: y + 4)
                y += 16
                for sentence in entry.explanation { y = draw(sentence, font: rounded(16, .regular), at: y) + 6 }
                if !entry.funFact.isEmpty {
                    y = draw(T("result.fact"), font: rounded(15, .bold), color: accent, at: y + 14)
                    y = draw(entry.funFact, font: rounded(16, .regular), at: y + 4)
                }
                _ = draw(T("book.footer"), font: rounded(10, .regular), color: .gray, at: page.height - margin)
            }
        }
    }
}

// MARK: - Erinnerung für Eltern: Entdeckertour am Wochenende

/// Samstag 10 Uhr, wöchentlich. „An“ heißt immer: Mitteilungen sind erlaubt und die Erinnerung ist bei iOS wirklich eingetragen.
enum WeekendReminder {
    static let id = "kids.weekend"

    enum State: Equatable {
        case off, on
        /// Mitteilungen sind für diese App abgeschaltet.
        case blocked
    }

    static func state() async -> State {
        let center = UNUserNotificationCenter.current()
        let planned = await center.pendingNotificationRequests().contains { $0.identifier == id }
        let status = await center.notificationSettings().authorizationStatus
        if status == .denied { return .blocked }
        return planned && (status == .authorized || status == .provisional) ? .on : .off
    }

    /// Fragt beim ersten Einschalten nach der Erlaubnis für Mitteilungen und gibt zurück, was jetzt wirklich gilt.
    static func set(_ on: Bool) async -> State {
        guard on else {
            let center = UNUserNotificationCenter.current()
            center.removePendingNotificationRequests(withIdentifiers: [id])
            center.removeDeliveredNotifications(withIdentifiers: [id])
            return .off
        }
        guard await Reminders.requestPermission() else { return .blocked }
        await Reminders.scheduleWeekly(id: id, weekday: 7, hour: 10, title: T("reminder.title"), body: T("reminder.body"))
        return await state()
    }

    /// Nach einem Sprachwechsel die geplante Mitteilung in der neuen Sprache eintragen.
    static func refreshTexts() async {
        if await state() == .on { _ = await set(true) }
    }
}
