import Foundation
import UIKit

/// Feste Antwort-Bausteine. Der Text steht in der App und ändert sich nicht von Brief zu Brief;
/// eingesetzt werden nur Briefdatum, Zeichen und Betrag aus dem Brief. Platzhalter in [eckigen Klammern]
/// füllt der Nutzer selbst. Die Briefe sind auf Deutsch, weil Behörden in DE, AT und CH Deutsch erwarten.
enum ReplyTemplates {
    enum Kind: String, CaseIterable, Identifiable {
        /// Entwurf der KI, passend zum Brief.
        case ai
        case objection
        case extensionRequest
        case instalments
        case documents

        var id: String { rawValue }
        var title: String { T("template.\(rawValue)") }
    }

    /// Ehrlicher Hinweis, wofür eine Vorlage nicht reicht.
    static func caution(_ kind: Kind, analysis: LetterAnalysis) -> String? {
        switch kind {
        case .extensionRequest:
            let hasRemedy = analysis.letterType == "decision" || analysis.allDeadlines.contains { $0.kind == "objection" }
            return hasRemedy ? T("writer.note.noExtension") : nil
        case .objection: return T("writer.note.form")
        default: return nil
        }
    }

    struct Draft: Equatable {
        var subject: String
        var body: String
    }

    /// Welche Bausteine zu diesem Brief passen (der KI-Entwurf zuerst, wenn es ihn gibt).
    static func kinds(for analysis: LetterAnalysis) -> [Kind] {
        var kinds: [Kind] = []
        if analysis.reply.needed && !analysis.reply.body.isEmpty { kinds.append(.ai) }
        if analysis.letterType == "decision" || analysis.deadline.kind == "objection" { kinds.append(.objection) }
        if analysis.deadline.kind != "none" { kinds.append(.extensionRequest) }
        if !analysis.amounts.isEmpty || ["bill", "reminder", "warning"].contains(analysis.letterType) { kinds.append(.instalments) }
        kinds.append(.documents)
        for kind in Kind.allCases where kind != .ai && !kinds.contains(kind) { kinds.append(kind) }
        return kinds
    }

    /// Das Wort aus der Rechtsbehelfsbelehrung; steht keines im zitierten Satz, das im Land übliche.
    static func remedyWord(for analysis: LetterAnalysis, country: String = Letters.country) -> String {
        let quotes = analysis.allDeadlines.map(\.quote).joined(separator: " ").lowercased()
        for word in ["Einspruch", "Widerspruch", "Beschwerde", "Einsprache"] where quotes.contains(word.lowercased()) { return word }
        switch country {
        case "AT": return "Beschwerde"
        case "CH": return "Einsprache"
        default: return analysis.sender.kind == "tax_office" ? "Einspruch" : "Widerspruch"
        }
    }

    /// Der KI-Entwurf endet oft mit „[Vorname Nachname] [Adresse] [Unterschrift]“. Das setzt schon das PDF ein.
    static func withoutSignature(_ body: String) -> String {
        var lines = body.components(separatedBy: "\n")
        while let last = lines.last {
            let rest = last.replacingOccurrences(of: #"\[[^\]]*\]"#, with: "", options: .regularExpression)
                .trimmingCharacters(in: CharacterSet.whitespaces.union(.punctuationCharacters))
            guard rest.isEmpty else { break }
            lines.removeLast()
        }
        return lines.joined(separator: "\n")
    }

    /// Noch auszufüllende Stellen in [eckigen Klammern].
    static func openPlaceholders(_ texts: String...) -> Int {
        texts.reduce(0) { sum, text in
            guard let expression = try? NSRegularExpression(pattern: #"\[[^\]\n]+\]"#) else { return sum }
            return sum + expression.numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text))
        }
    }

    static func draft(_ kind: Kind, analysis: LetterAnalysis) -> Draft {
        let dated = analysis.dateOfLetter.map { $0.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(Locale(identifier: "de_DE"))) } ?? "[Datum des Briefs]"
        let refs = analysis.references.filter { !$0.label.localizedCaseInsensitiveContains("IBAN") }.prefix(2)
            .map { "\($0.label): \($0.value)" }.joined(separator: ", ")
        let refLine = refs.isEmpty ? "" : ", \(refs)"
        let amount = analysis.amounts.first.map(Letters.money) ?? "[Betrag]"
        let remedy = remedyWord(for: analysis)
        let greeting = "Sehr geehrte Damen und Herren,"
        let closing = "Mit freundlichen Grüßen"
        switch kind {
        case .ai:
            return Draft(subject: analysis.reply.subject, body: withoutSignature(analysis.reply.body))
        case .objection:
            return Draft(
                subject: "\(remedy) gegen Ihr Schreiben vom \(dated)\(refLine)",
                body: """
                \(greeting)

                gegen Ihr Schreiben (Bescheid) vom \(dated) lege ich hiermit \(remedy) ein. \
                Falls die Rechtsbehelfsbelehrung ein anderes Rechtsmittel nennt, \
                gilt dieses Schreiben als solches.

                Die Begründung reiche ich bis zum [Datum] nach. Bitte bestätigen Sie mir den Eingang dieses Schreibens.

                \(closing)
                """
            )
        case .extensionRequest:
            return Draft(
                subject: "Bitte um Verlängerung der Frist, Ihr Schreiben vom \(dated)\(refLine)",
                body: """
                \(greeting)

                vielen Dank für Ihr Schreiben vom \(dated). Die darin gesetzte Frist kann ich leider nicht einhalten, \
                weil [kurzer Grund, zum Beispiel: mir noch Unterlagen fehlen].

                Ich bitte Sie daher, die Frist bis zum [neues Datum] zu verlängern. Bitte bestätigen Sie mir die Verlängerung kurz.

                \(closing)
                """
            )
        case .instalments:
            return Draft(
                subject: "Antrag auf Ratenzahlung, Ihr Schreiben vom \(dated)\(refLine)",
                body: """
                \(greeting)

                den in Ihrem Schreiben vom \(dated) genannten Betrag von \(amount) kann ich derzeit nicht auf einmal bezahlen.

                Ich beantrage deshalb eine Ratenzahlung in Höhe von [Betrag] monatlich, beginnend am [Datum]. \
                Bitte bestätigen Sie mir diese Vereinbarung schriftlich.

                \(closing)
                """
            )
        case .documents:
            return Draft(
                subject: "Nachreichung von Unterlagen, Ihr Schreiben vom \(dated)\(refLine)",
                body: """
                \(greeting)

                bezugnehmend auf Ihr Schreiben vom \(dated) sende ich Ihnen anbei die angeforderten Unterlagen:

                - [Unterlage 1]
                - [Unterlage 2]

                Bitte bestätigen Sie mir den Eingang.

                \(closing)
                """
            )
        }
    }
}

/// Absender (Name und Anschrift). Wird einmal eingetragen und nur auf dem iPhone gespeichert.
enum SenderProfile {
    static let nameKey = "briefklar.sender.name"
    static let addressKey = "briefklar.sender.address"
    static let placeKey = "briefklar.sender.place"

    static func delete() {
        for key in [nameKey, addressKey, placeKey] { UserDefaults.standard.removeObject(forKey: key) }
    }
}

/// Der Antwortbrief als PDF in Briefform (Absender, Empfänger, Ort und Datum, Betreff, Text, Unterschrift).
enum ReplyPDF {
    /// A4 mit Rand.
    private final class Pages: UIPrintPageRenderer {
        static let page = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        override var paperRect: CGRect { Self.page }
        override var printableRect: CGRect { Self.page.insetBy(dx: 64, dy: 56) }
    }

    private static var folder: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("briefklar-pdf", isDirectory: true)
    }

    /// Löscht alle erstellten PDFs (beim Schließen des Schreib-Fensters und bei „Alle Daten löschen“).
    static func deleteAll() {
        try? FileManager.default.removeItem(at: folder)
    }

    static func make(senderName: String, senderAddress: String, recipient: String, subject: String, body: String,
                     place: String, date: Date) -> URL? {
        func esc(_ text: String) -> String {
            text.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;")
                .replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "\n", with: "<br>")
        }
        let dateText = date.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(Locale(identifier: "de_DE")))
        let name = senderName.isEmpty ? "[Vorname Nachname]" : senderName
        let address = senderAddress.isEmpty ? "[Straße Hausnummer]\n[PLZ Ort]" : senderAddress
        let html = """
        <html><body style="font-family: -apple-system, Helvetica; font-size: 11pt; line-height: 1.4; color: #000;">
        <div style="font-size: 9pt;">\(esc(name))<br>\(esc(address))</div>
        <div style="margin-top: 36pt;">\(esc(recipient.isEmpty ? "[Empfänger]\n[Anschrift]" : recipient))</div>
        <div style="margin-top: 30pt; text-align: right;">\(esc(place.isEmpty ? "[Ort]" : place)), \(dateText)</div>
        <div style="margin-top: 20pt; font-weight: bold;">\(esc(subject))</div>
        <div style="margin-top: 16pt;">\(esc(body))</div>
        <div style="margin-top: 40pt;">______________________________<br>\(esc(name))</div>
        </body></html>
        """
        let formatter = UIMarkupTextPrintFormatter(markupText: html)
        let renderer = Pages()
        renderer.addPrintFormatter(formatter, startingAtPageAt: 0)
        let data = NSMutableData()
        UIGraphicsBeginPDFContextToData(data, Pages.page, nil)
        for index in 0..<max(renderer.numberOfPages, 1) {
            UIGraphicsBeginPDFPage()
            renderer.drawPage(at: index, in: UIGraphicsGetPDFContextBounds())
        }
        UIGraphicsEndPDFContext()
        let url = folder.appendingPathComponent("\(T("writer.filename")).pdf")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
