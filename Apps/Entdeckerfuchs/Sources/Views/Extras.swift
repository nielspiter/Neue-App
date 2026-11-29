import SwiftUI
import UIKit
import UniformTypeIdentifiers
import UserNotifications
import PhotoCore

// MARK: - Frag den Fuchs (Nachfragen zum Fund)

/// Drei Fragen, die ein neugieriges Kind als Nächstes stellen würde. Die Antworten kamen schon mit dem Ergebnis,
/// darum öffnen sie sofort, auch ohne Internet, und kosten keine Entdeckung.
struct FollowUpBlock: View {
    @Environment(\.theme) private var theme
    let followUps: [FollowUp]
    let reader: ReadAloud
    var bigText = false
    @State private var open: Set<Int> = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(T("followup.title"), systemImage: "bubble.left.and.text.bubble.right.fill")
                .font(theme.heading(.title3))
            ForEach(Array(followUps.enumerated()), id: \.offset) { index, item in
                VStack(alignment: .leading, spacing: 10) {
                    Button {
                        withAnimation(.snappy) {
                            if open.contains(index) { open.remove(index) } else { open.insert(index); reader.speak([item.question, item.answer]) }
                        }
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Image(systemName: open.contains(index) ? "chevron.down.circle.fill" : "questionmark.circle.fill")
                                .foregroundStyle(theme.accent)
                            Text(item.question)
                                .font(theme.font(bigText ? .title3 : .body, weight: .semibold))
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("followup.hint"))
                    if open.contains(index) {
                        Text(item.answer)
                            .font(theme.font(bigText ? .title3 : .body))
                            .padding(.leading, 30)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.accent.opacity(open.contains(index) ? 0.10 : 0.05), in: RoundedRectangle(cornerRadius: 18))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .onAppear {
            // Bildschirmfotos: die erste Frage aufgeklappt zeigen.
            if UserDefaults.standard.bool(forKey: "seedDemo") || UserDefaults.standard.bool(forKey: "shotScan") { open = [0] }
        }
    }
}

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

struct RankCard: View {
    @Environment(\.theme) private var theme
    let count: Int

    var body: some View {
        let rank = ExplorerRank.of(finds: count)
        HStack(spacing: 14) {
            Image(systemName: rank.symbol)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(theme.gradient, in: Circle())
            VStack(alignment: .leading, spacing: 6) {
                Text(T("rank.label", rank.title)).font(theme.heading(.headline))
                if let next = rank.nextAt {
                    ProgressView(value: rank.progress(finds: count)).tint(theme.accent)
                    Text(T("rank.next", next - count, ExplorerRank.of(finds: next).title))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                } else {
                    Text(T("rank.top")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .accessibilityElement(children: .combine)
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

extension BookEntry {
    /// Liest denselben Zustand wie Album und Verlauf: Vermutungen tragen ihr Fragezeichen auch im PDF (Nr. 37).
    init(find: Find) {
        let a = find.analysis
        self.init(name: find.listName, date: find.date,
                  category: [find.category.title, find.certaintyNote].compactMap { $0 }.joined(separator: " · "),
                  explanation: a?.explanation ?? [], funFact: a?.funFact ?? "", photo: find.photo)
    }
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

    func write() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(T("book.file")).pdf")
        try render().write(to: url, options: .atomic)
        return url
    }

    /// DIN A4, eine Seite je Fund, vorne ein Deckblatt.
    func render() -> Data {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 48
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let accent = UIColor(red: 0.886, green: 0.384, blue: 0.169, alpha: 1)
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
                    let scale = max(side / image.size.width, side / image.size.height)
                    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
                    ctx.cgContext.saveGState()
                    UIBezierPath(roundedRect: CGRect(x: margin, y: y, width: side, height: side), cornerRadius: 24).addClip()
                    image.draw(in: CGRect(x: margin + (side - size.width) / 2, y: y + (side - size.height) / 2, width: size.width, height: size.height))
                    ctx.cgContext.restoreGState()
                    y += side + 20
                }
                y = draw(entry.name, font: rounded(30, .bold), at: y)
                y = draw("\(entry.category) · \(entry.date.formatted(date: .long, time: .omitted))", font: rounded(13, .medium), color: .gray, at: y + 4)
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

enum WeekendReminder {
    static let key = "kids.weekendReminder"
    static let id = "kids.weekend"

    /// Samstag 10 Uhr, wöchentlich. Fragt beim ersten Einschalten nach der Erlaubnis für Mitteilungen.
    static func set(_ on: Bool) async -> Bool {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard on else { return false }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }
        let content = UNMutableNotificationContent()
        content.title = T("reminder.title")
        content.body = T("reminder.body")
        var when = DateComponents()
        when.weekday = 7
        when.hour = 10
        let request = UNNotificationRequest(identifier: id, content: content,
                                            trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: true))
        try? await center.add(request)
        return true
    }
}

// MARK: - So erkennst du es (Merkmale wie in einem Bestimmungsbuch)

struct FeatureChips: View {
    @Environment(\.theme) private var theme
    let features: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(T("features.title"), systemImage: "eye.fill").font(theme.heading(.headline))
            ForEach(Array(features.enumerated()), id: \.offset) { _, feature in
                Label(feature, systemImage: "checkmark.circle.fill")
                    .font(theme.font(.body, weight: .medium))
                    .labelStyle(.titleAndIcon)
                    .foregroundStyle(.primary)
                    .tint(theme.accentSecondary)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}
