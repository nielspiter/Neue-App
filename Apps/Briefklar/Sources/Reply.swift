import Foundation
import UIKit

/// Feste Antwort-Bausteine. Der Text steht in der App und ändert sich nicht von Brief zu Brief;
/// eingesetzt werden nur Briefdatum, Zeichen und Betrag aus dem Brief. Platzhalter in [eckigen Klammern]
/// füllt der Nutzer selbst. Die Briefe sind auf Deutsch, weil Behörden in DE, AT und CH Deutsch erwarten.
enum ReplyTemplates {
    enum Kind: String, CaseIterable, Identifiable {
        /// Entwurf der KI, passend zum Brief.
        case ai
        /// Forderung nachweisen lassen, ohne sie anzuerkennen.
        case proof
        case objection
        case extensionRequest
        case instalments
        case documents

        var id: String { rawValue }
        var title: String { T("template.\(rawValue)") }
    }

    /// Ehrlicher Hinweis, wofür eine Vorlage nicht reicht.
    static func caution(_ kind: Kind, analysis: LetterAnalysis, country: String = Letters.country, checked: Set<String> = []) -> String? {
        switch kind {
        case .ai: return ScamCheck.evidence(for: analysis, country: country, checked: checked).isEmpty ? nil : T("scam.advice")
        case .extensionRequest:
            let hasRemedy = analysis.letterType == "decision" || analysis.allDeadlines.contains { $0.kind == "objection" }
            return hasRemedy ? T("writer.note.noExtension") : nil
        case .objection:
            let remedy = Remedy.find(for: analysis)
            if let remedy, !remedy.hasTemplate { return remedy.whereText }
            var notes = [T("writer.note.form")]
            if !(remedy?.isNamed ?? false) { notes.append(T("remedy.unnamed")) }
            if let remedy, remedy.isNamed, !remedy.place.isEmpty { notes.append(remedy.whereText) }
            // In Österreich und der Schweiz gehört die Begründung meist gleich in den Brief.
            if country != "DE" { notes.append(T("writer.note.reasons")) }
            return notes.joined(separator: " ")
        case .instalments: return T("writer.note.instalments")
        case .proof: return T("writer.note.proof")
        default: return nil
        }
    }

    struct Draft: Equatable {
        var subject: String
        var body: String
    }

    /// Zahlungsforderung, die man erst prüfen sollte: Inkasso, Mahnung oder Zweifel am Brief.
    static func isDoubtfulClaim(_ analysis: LetterAnalysis, country: String = Letters.country, checked: Set<String> = []) -> Bool {
        if analysis.sender.kind == "debt_collector" || analysis.letterType == "warning" { return true }
        if analysis.letterType == "reminder", !analysis.amounts.isEmpty { return true }
        // Ein Bescheid oder eine Kündigung bleibt, was er ist: Dort hilft kein Schreiben zur Forderung.
        guard Remedy.find(for: analysis) == nil, !Termination.applies(to: analysis) else { return false }
        return ScamCheck.hidesDemand(analysis.deadline.kind, in: analysis, country: country, checked: checked)
    }

    /// Entwurf der KI, wenn er zum Brief passen kann. Nie ein Widerspruch ans Amt, wenn der Brief eine Klage nennt.
    /// Warnzeichen verdrängen ihn nicht, dann steht ein Hinweis dabei.
    static func aiReply(for analysis: LetterAnalysis, country: String = Letters.country) -> LetterAnalysis.Reply? {
        let reply = analysis.reply
        guard reply.needed, !reply.body.isEmpty else { return nil }
        let used = Remedy.words(in: reply.subject + "\n" + reply.body)
        if let remedy = Remedy.find(for: analysis) {
            let isForeignDraft = Remedy.hasForeignWord(reply.subject + "\n" + reply.body)
            // Solange der Weg offen ist, gibt es keinen Entwurf dazu.
            if !remedy.choices.isEmpty, analysis.deadline.kind == "objection" || !used.isEmpty || isForeignDraft { return nil }
            // Ein anderes Wort als im Brief, oder ein Rechtsmittel, das nicht mit einem Brief ans Amt geht.
            if !used.isEmpty { guard remedy.hasTemplate, used.allSatisfy({ $0 == remedy.word }) || (!remedy.isNamed && Remedy.isOneLetterWord(used)) else { return nil } }
            // Dasselbe in einer anderen Sprache: „Par la présente, je forme recours …“
            if !remedy.hasTemplate, !remedy.isForeignLetter, isForeignDraft { return nil }
        }
        return reply
    }

    /// Welche Bausteine zu diesem Brief passen (der KI-Entwurf zuerst, wenn es ihn gibt; bei zweifelhaften Forderungen
    /// zuerst die Bitte um einen Nachweis). Für Klage und Berufung gibt es keine Vorlage.
    static func kinds(for analysis: LetterAnalysis, country: String = Letters.country, checked: Set<String> = []) -> [Kind] {
        var kinds: [Kind] = []
        let isDoubtful = isDoubtfulClaim(analysis, country: country, checked: checked)
        let allowsObjection = Remedy.find(for: analysis)?.hasTemplate ?? true
        if isDoubtful { kinds.append(.proof) }
        if aiReply(for: analysis, country: country) != nil { kinds.append(.ai) }
        if allowsObjection, analysis.letterType == "decision" || analysis.deadline.kind == "objection" { kinds.append(.objection) }
        // Beim Gericht hilft keine Verlängerung. Andere Fristen im selben Brief dürfen sie behalten.
        let allowsExtension = allowsObjection || analysis.allDeadlines.contains { ["respond", "submit_documents"].contains($0.kind) }
        if !allowsObjection { kinds.append(.documents) }
        if analysis.deadline.kind != "none", allowsExtension { kinds.append(.extensionRequest) }
        if !analysis.amounts.isEmpty || ["bill", "reminder", "warning"].contains(analysis.letterType) { kinds.append(.instalments) }
        if !kinds.contains(.documents) { kinds.append(.documents) }
        for kind in Kind.allCases where kind != .ai && !kinds.contains(kind) {
            if kind == .proof || (kind == .objection && !allowsObjection) || (kind == .extensionRequest && !allowsExtension) { continue }
            kinds.append(kind)
        }
        return kinds
    }

    /// Das Wort aus der Rechtsbehelfsbelehrung; steht keines im zitierten Satz, das im Land übliche (nur als Vorschlag in einer Lücke).
    static func remedyWord(for analysis: LetterAnalysis, country: String = Letters.country) -> String {
        if let found = Remedy.find(for: analysis), found.isNamed { return found.word }
        switch country {
        case "AT": return "Beschwerde"
        case "CH": return "Einsprache"
        default: return analysis.sender.kind == "tax_office" ? "Einspruch" : "Widerspruch"
        }
    }

    // MARK: Werte aus dem Brief

    /// Schlüssel, unter dem ein am Brief geprüfter Wert gemerkt wird (`LetterCase.checkedValues`).
    static func key(_ index: Int, _ amount: LetterAnalysis.Amount) -> String { "a\(index):\(amount.value)" }
    static func key(_ index: Int, _ reference: LetterAnalysis.Reference) -> String { "r\(index):\(reference.value)" }

    /// Bezeichnung im deutschen Brief. Steht dort ein Wort aus einer anderen Sprache, heißt es neutral „Ihr Zeichen“.
    private static func germanLabel(_ label: String) -> String {
        let known = #"nummer|zeichen|nr\b|zweck|kennung|geschäftszahl|\bgz\b|\baz\b"#
        return label.range(of: known, options: [.regularExpression, .caseInsensitive]) != nil ? label : "Ihr Zeichen"
    }

    /// Aktenzeichen für den Betreff. Unsicher Gelesenes erst nach „Stimmt“, vorher eine Lücke zum Ausfüllen.
    private static func referenceLine(_ analysis: LetterAnalysis, checked: Set<String>) -> String {
        let usable = analysis.references.enumerated().filter {
            !$0.element.label.localizedCaseInsensitiveContains("IBAN") && !IBANCheck.looksLikeIBAN($0.element.value)
        }
        return usable.prefix(2).map { index, reference in
            let label = germanLabel(reference.label)
            let isSafe = !reference.isUncertain || checked.contains(key(index, reference))
            return isSafe ? "\(label): \(reference.value)" : "[\(label), bitte vom Brief abschreiben]"
        }.joined(separator: ", ")
    }

    /// Der fällige Betrag: der eine, der im Fristsatz oder in der Handlung dazu steht. Sonst keiner.
    static func dueAmount(_ analysis: LetterAnalysis, checked: Set<String> = []) -> LetterAnalysis.Amount? {
        let safe = analysis.amounts.enumerated().filter { !$0.element.isUncertain || checked.contains(key($0.offset, $0.element)) }.map(\.element)
        let deadlines = analysis.allDeadlines.filter { $0.kind == "pay" }
        for text in deadlines.map(\.quote) + deadlines.map(\.action) {
            let numbers = Letters.numbers(in: text)
            let found = safe.filter { amount in numbers.contains { abs($0 - amount.value) < 0.005 } }
            if let first = found.first, found.allSatisfy({ $0.value == first.value && $0.currency == first.currency }) { return first }
        }
        return nil
    }

    /// Betrag im deutschen Brief, gleich welche Sprache die App spricht: „412,50 €“.
    static func germanMoney(_ amount: LetterAnalysis.Amount) -> String {
        let code = amount.currency.count == 3 ? amount.currency.uppercased() : "EUR"
        return amount.value.formatted(.currency(code: code).locale(Locale(identifier: "de_DE")))
    }

    /// Ersetzt im KI-Entwurf alles, was unsicher gelesen und noch nicht geprüft ist, durch eine Lücke.
    static func withoutUncertain(_ text: String, analysis: LetterAnalysis, checked: Set<String>) -> String {
        var result = text
        for (index, reference) in analysis.references.enumerated() where reference.isUncertain && !checked.contains(key(index, reference)) {
            let characters = reference.value.filter { !$0.isWhitespace }
            guard characters.count >= 3 else { continue }
            let pattern = "(?<![\\p{L}\\d])" + characters.map { NSRegularExpression.escapedPattern(for: String($0)) }.joined(separator: "\\s*") + "(?![\\p{L}\\d])"
            let gap = "[\(germanLabel(reference.label)), bitte vom Brief abschreiben]"
            result = result.replacingOccurrences(of: pattern, with: NSRegularExpression.escapedTemplate(for: gap), options: .regularExpression)
        }
        let doubtful = analysis.amounts.enumerated().filter { $0.element.isUncertain && !checked.contains(key($0.offset, $0.element)) }.map(\.element.value)
        guard !doubtful.isEmpty else { return result }
        guard let regex = try? NSRegularExpression(pattern: #"\d[\d.,\x{00A0}\x{202F}']*\d|\d"#) else { return result }
        for match in regex.matches(in: result, range: NSRange(result.startIndex..., in: result)).reversed() {
            guard let range = Range(match.range, in: result), let number = Letters.numbers(in: String(result[range])).first,
                  doubtful.contains(where: { abs($0 - number) < 0.005 }) else { continue }
            result.replaceSubrange(range, with: "[Betrag, bitte vom Brief abschreiben]")
        }
        return result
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

    /// - Parameter checked: am Brief bestätigte Werte (`LetterCase.checkedValues`).
    static func draft(_ kind: Kind, analysis: LetterAnalysis, checked: Set<String> = [], country: String = Letters.country,
                      now: Date = .now) -> Draft {
        let dated = analysis.letterDay(now: now).map { $0.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(Locale(identifier: "de_DE"))) } ?? "[Datum des Briefs]"
        let refs = referenceLine(analysis, checked: checked)
        let refLine = refs.isEmpty ? "" : ", \(refs)"
        let amount = dueAmount(analysis, checked: checked).map(germanMoney) ?? "[Betrag]"
        let greeting = "Sehr geehrte Damen und Herren,"
        let closing = "Mit freundlichen Grüßen"
        switch kind {
        case .ai:
            return Draft(subject: withoutUncertain(analysis.reply.subject, analysis: analysis, checked: checked),
                         body: withoutUncertain(withoutSignature(analysis.reply.body), analysis: analysis, checked: checked))
        case .objection:
            // Nennt der Satz kein Rechtsmittel, bleibt das Wort eine Lücke: Es muss zum Brief passen.
            let word = remedyWord(for: analysis, country: country)
            let remedy = !(Remedy.find(for: analysis)?.isNamed ?? false) ? "[\(word), bitte mit dem Ende des Bescheids vergleichen]" : word
            let reasons = country == "DE"
                ? "Die Begründung reiche ich bis zum [Datum] nach."
                : "Begründung: [warum der Bescheid aus Ihrer Sicht falsch ist und was sich ändern soll]"
            return Draft(
                subject: "\(remedy) gegen Ihr Schreiben vom \(dated)\(refLine)",
                body: """
                \(greeting)

                gegen Ihr Schreiben (Bescheid) vom \(dated) lege ich hiermit \(remedy) ein.

                \(reasons)

                Bitte bestätigen Sie mir den Eingang dieses Schreibens.

                \(closing)
                """
            )
        case .proof:
            return Draft(
                subject: "Bitte um Nachweis der Forderung, Ihr Schreiben vom \(dated)\(refLine)",
                body: """
                \(greeting)

                die Forderung aus Ihrem Schreiben vom \(dated) kann ich nicht nachvollziehen. Bitte weisen Sie mir nach, \
                von wem sie stammt, wofür sie verlangt wird und wie sich der Betrag zusammensetzt. \
                Schicken Sie mir dazu bitte eine Kopie des Vertrags oder der Rechnung und, falls Sie für jemand anderen schreiben, Ihre Vollmacht.

                Bis dahin bestreite ich die Forderung. Dieses Schreiben ist keine Anerkennung der Forderung.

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
                subject: "Bitte um Ratenzahlung, Ihr Schreiben vom \(dated)\(refLine)",
                body: """
                \(greeting)

                den in Ihrem Schreiben vom \(dated) genannten Betrag von \(amount) kann ich derzeit nicht auf einmal bezahlen.

                Ohne Anerkennung einer Rechtspflicht bitte ich deshalb um Ratenzahlung in Höhe von [Rate] monatlich, beginnend am [Datum]. \
                Bitte bestätigen Sie mir das schriftlich.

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
