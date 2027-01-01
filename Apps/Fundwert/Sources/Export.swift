import SwiftUI
import PhotoCore

/// Ausgaben der Sammlung ohne KI: Wertzeile, Tabelle (CSV) und Bericht (PDF). Alles entsteht auf dem iPhone;
/// verschickt wird nur, was der Besitzer selbst über das Teilen-Menü weitergibt.
extension Valuation {
    /// Der Wert eines Stücks in einer Zeile, mit Herkunft (Gutachten, selbst nachgesehen, Schätzung, offen).
    static func valueLine(for find: Find) -> String {
        guard let analysis = find.analysis else { return T("export.value.none") }
        if find.beispiel { return T("export.example") }
        let currency = analysis.value.normalized.currency
        if find.appraisedValue > 0 { return T("inventory.appraised", Geld.format(find.appraisedValue, currency: currency)) }
        if find.checkedValue > 0 { return T("detail.checked", Geld.format(find.checkedValue, currency: currency)) }
        if isUndetermined(analysis) { return T("inventory.undetermined") }
        if isValueUnclear(analysis) { return T("export.value.unclear", Geld.range(analysis.value.normalized)) }
        return T("inventory.estimated", Geld.range(analysis.value.normalized))
    }

    /// Tabelle für Tabellenprogramme: eine Zeile je Stück, Semikolon getrennt, Werte in Anführungszeichen.
    static func csv(of finds: [Find]) -> String {
        let header = T("export.csv.header")
        let rows = finds.map { find -> String in
            let analysis = find.analysis
            let estimate = analysis?.value.normalized
            // Ein Beispiel ist kein eigenes Stück: keine Beträge, nur der Hinweis in „Herkunft des Werts“.
            let showRange = !find.beispiel && (analysis.map { !isUndetermined($0) } ?? false)
            let appraised = find.beispiel ? 0 : find.appraisedValue
            let checked = find.beispiel ? 0 : find.checkedValue
            let hasAmount = showRange || appraised > 0 || checked > 0 || find.paidPrice > 0
            let cells: [String] = [
                find.title,
                analysis?.object.categoryTitle ?? "",
                analysis?.period.label ?? "",
                analysis?.object.material ?? "",
                showRange ? Money.plain(estimate?.low ?? 0) : "",
                showRange ? Money.plain(estimate?.high ?? 0) : "",
                appraised > 0 ? Money.plain(appraised) : "",
                checked > 0 ? Money.plain(checked) : "",
                hasAmount ? estimate?.currency ?? "" : "",
                valueSource(find),
                analysis?.condition.title ?? "",
                find.shelf,
                find.paidPrice > 0 ? Money.plain(find.paidPrice) : "",
                Datum.kurz(find.createdAt)
            ]
            return cells.map(csvCell).joined(separator: ";")
        }
        return ([header] + rows).joined(separator: "\n")
    }

    /// Ein Name wie „=…“ oder „- Vase“ ist Text, keine Formel (Tabellenprogramme rechneten sonst oder zeigten einen Fehler).
    static func csvCell(_ text: String) -> String {
        let value = text.first.map { "=+-@".contains($0) } == true ? "'" + text : text
        return "\"" + value.replacingOccurrences(of: "\"", with: "'") + "\""
    }

    /// Datei-Inhalt für Tabellenprogramme: Mit der Kennung am Anfang zeigt Excel Umlaute richtig an.
    static func csvFile(_ text: String) -> Data { Data([0xEF, 0xBB, 0xBF]) + Data(TableRegion.adapted(text).utf8) }

    /// Woher der Wert stammt, in Worten (Spalte der Tabelle).
    static func valueSource(_ find: Find) -> String {
        guard let analysis = find.analysis else { return "" }
        if find.beispiel { return T("export.example") }
        if find.appraisedValue > 0 { return T("export.source.appraisal") }
        if find.checkedValue > 0 { return T("export.source.checked") }
        if isUndetermined(analysis) { return T("export.source.undetermined") }
        if isValueUnclear(analysis) { return T("export.source.unclear") }
        return T("export.source.estimate")
    }
}

extension Money {
    /// Zahl ohne Währungszeichen und Tausenderpunkt (für Tabellen und zum Vorfüllen von Feldern). Cent bleiben erhalten, mit dem
    /// Dezimalzeichen der Sprache; `SoldItems.parse` liest beides zurück.
    static func plain(_ value: Double) -> String {
        guard value.isFinite, abs(value) < 1_000_000_000 else { return "" }
        guard Geld.hatCent(value) else { return String(Int(value.rounded())) }
        let cents = Int((abs(value) * 100).rounded())
        let sign = value < 0 ? "-" : ""
        let rest = cents % 100
        return sign + String(cents / 100) + (FundLanguage.locale.decimalSeparator ?? ",") + (rest < 10 ? "0" : "") + String(rest)
    }
}

/// Angaben im Bericht zu einem Stück, auf so viele Seiten verteilt, wie sie brauchen: Lange Notizen werden nie abgeschnitten.
enum BerichtSeiten {
    struct Fact: Equatable {
        let label: String
        let value: String
    }

    /// Platz für Angaben: auf der ersten Seite unter Foto und Name, auf den folgenden Seiten fast das ganze Blatt.
    static let firstHeight: CGFloat = 440
    static let nextHeight: CGFloat = 660
    static let width: CGFloat = 515
    private static let gap: CGFloat = 14

    static func facts(_ find: Find) -> [Fact] {
        var result: [Fact] = []
        func add(_ label: String, _ value: String) {
            if !value.isEmpty { result.append(Fact(label: label, value: value)) }
        }
        if let analysis = find.analysis {
            let klaerung = Klaerung.fuer(find)
            // Aufgehoben: Im Bericht steht, dass es ein Hinweis war und was der Besitzer dazu angegeben hat.
            let aufgehoben = klaerung.isEmpty && !Klaerung.gefunden(find).isEmpty ? Klaerung.antwort(find.klaerungRaw)?.text ?? "" : ""
            add(T("clear.title"), klaerung.isEmpty ? aufgehoben : klaerung.map(\.text).joined(separator: " "))
            add(T("result.condition"), analysis.condition.summary.isEmpty ? analysis.condition.title : analysis.condition.summary)
            add(T("dossier.damages"), analysis.condition.damages.joined(separator: "; "))
            add(T("dossier.marks"), analysis.marks.map { "\($0.name) (\($0.location))" }.joined(separator: "; "))
            if let id = analysis.identification {
                add(T("export.pdf.identification"), Certainty(id.confidence).identityTitle + ". " + id.reason)
            }
            add(T("detail.checklist"), analysis.checklist
                .map { (find.checked.contains($0.id) ? "✓ " : "○ ") + $0.title }.joined(separator: "\n"))
            add(T("dossier.ownerFacts"), find.ownerFacts)
            add(T("export.pdf.notes"), find.notes)
            if find.paidPrice > 0 {
                add(T("detail.flea.paid"), Geld.format(find.paidPrice, currency: analysis.value.normalized.currency))
            }
        }
        return result
    }

    /// Weitere Fotos und Belegfotos für eigene Seiten, sechs je Seite.
    static func weitereFotos(_ find: Find) -> [[Data]] {
        let alle = find.morePhotos + find.evidence.sorted { $0.key < $1.key }.map(\.value)
        return stride(from: 0, to: alle.count, by: 6).map { Array(alle[$0..<min($0 + 6, alle.count)]) }
    }

    static func height(_ fact: Fact) -> CGFloat {
        let box = (fact.value as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: UIFont.systemFont(ofSize: 11)], context: nil)
        // Beschriftung, Abstand und etwas Luft für kleine Unterschiede beim Umbruch.
        return ceil(box.height * 1.08) + 16 + gap
    }

    static func split(_ facts: [Fact]) -> [[Fact]] {
        var pages: [[Fact]] = [[]]
        var room = firstHeight
        for fact in facts.flatMap(pieces) {
            let needed = height(fact)
            if needed > room, !(pages.count > 1 && pages[pages.count - 1].isEmpty) {
                pages.append([])
                room = nextHeight
            }
            pages[pages.count - 1].append(fact)
            room -= needed
        }
        return pages
    }

    /// Sehr lange Angaben an Wortgrenzen teilen, damit jedes Teil auf eine Seite passt.
    private static func pieces(_ fact: Fact) -> [Fact] {
        guard height(fact) > firstHeight else { return [fact] }
        // Wörter samt folgendem Leerzeichen oder Zeilenwechsel.
        var words: [String] = []
        var word = ""
        for character in fact.value {
            word.append(character)
            if character == " " || character.isNewline {
                words.append(word)
                word = ""
            }
        }
        if !word.isEmpty { words.append(word) }
        var result: [Fact] = []
        var part = ""
        for word in words {
            let longer = part + word
            if !part.isEmpty, height(Fact(label: fact.label, value: longer)) > firstHeight {
                result.append(Fact(label: result.isEmpty ? fact.label : "", value: part))
                part = word
            } else {
                part = longer
            }
        }
        if !part.isEmpty { result.append(Fact(label: result.isEmpty ? fact.label : "", value: part)) }
        return result
    }
}

/// Bericht als PDF: je Stück so viele Seiten wie nötig oder eine Übersicht der Sammlung (DIN A4).
@MainActor
enum PDFReport {
    static let page = CGSize(width: 595, height: 842)

    static func piece(_ find: Find) -> URL? {
        let pages = BerichtSeiten.split(BerichtSeiten.facts(find))
        let fotos = BerichtSeiten.weitereFotos(find)
        let count = pages.count + fotos.count
        var views = pages.enumerated().map { index, facts in
            AnyView(PiecePage(find: find, facts: facts, pageNumber: index + 1, pageCount: count))
        }
        for (index, seite) in fotos.enumerated() {
            views.append(AnyView(PhotoPage(title: find.title, fotos: seite, pageNumber: pages.count + index + 1, pageCount: count)))
        }
        return render(views, name: T("export.pdf.piece.file", safeName(find.title)))
    }

    static func collection(_ finds: [Find]) -> URL? {
        let chunks = stride(from: 0, to: max(finds.count, 1), by: 8).map { Array(finds[$0..<min($0 + 8, finds.count)]) }
        let pages = chunks.enumerated().map { index, part in
            AnyView(CollectionPage(finds: part, all: finds, pageNumber: index + 1, pageCount: chunks.count))
        }
        return render(pages, name: T("export.pdf.collection.file"))
    }

    private static func safeName(_ text: String) -> String {
        String(text.filter { $0.isLetter || $0.isNumber || $0 == " " }.prefix(40)).trimmingCharacters(in: .whitespaces)
    }

    private static func render(_ pages: [AnyView], name: String) -> URL? {
        guard let url = try? Ablage.file(name + ".pdf") else { return nil }
        var box = CGRect(origin: .zero, size: page)
        guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return nil }
        for view in pages {
            let renderer = ImageRenderer(content: view.frame(width: page.width, height: page.height).background(Color.white)
                .environment(\.colorScheme, .light))
            renderer.render { _, draw in
                pdf.beginPDFPage(nil)
                draw(pdf)
                pdf.endPDFPage()
            }
        }
        pdf.closePDF()
        guard istVollstaendig(url, seiten: pages.count) else {
            try? FileManager.default.removeItem(at: url)
            return nil
        }
        return url
    }

    /// Ist der Speicher voll, meldet das Schreiben keinen Fehler, und die Datei bleibt leer oder abgeschnitten. Darum noch einmal öffnen.
    static func istVollstaendig(_ url: URL, seiten: Int) -> Bool {
        CGPDFDocument(url as CFURL)?.numberOfPages == seiten
    }
}

/// Fußzeile jeder Berichtsseite: Herkunft und Grenzen der Werte.
private struct ReportFooter: View {
    var page: String = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Rectangle().fill(Color.black.opacity(0.15)).frame(height: 0.5)
            HStack(alignment: .top) {
                Text(T("export.pdf.footer")).font(.system(size: 8)).foregroundStyle(.black.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 12)
                Text(page).font(.system(size: 8)).foregroundStyle(.black.opacity(0.6))
            }
        }
    }
}

private struct PiecePage: View {
    let find: Find
    let facts: [BerichtSeiten.Fact]
    let pageNumber: Int
    let pageCount: Int

    var body: some View {
        let analysis = find.analysis
        VStack(alignment: .leading, spacing: 14) {
            Text(T("export.pdf.piece.title", Datum.lang(.now)))
                .font(.system(size: 10, weight: .semibold)).foregroundStyle(.black.opacity(0.55))
            if pageNumber == 1 {
                HStack(alignment: .top, spacing: 18) {
                    if let data = find.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill().frame(width: 200, height: 200).clipped()
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(find.title).font(.system(size: 20, weight: .bold)).foregroundStyle(.black)
                            .fixedSize(horizontal: false, vertical: true)
                        if let analysis {
                            Text(analysis.period.label).font(.system(size: 12)).foregroundStyle(.black.opacity(0.7))
                            if !analysis.object.material.isEmpty {
                                Text(analysis.object.material).font(.system(size: 12)).foregroundStyle(.black.opacity(0.7))
                            }
                        }
                        Text(Valuation.valueLine(for: find)).font(.system(size: 14, weight: .semibold)).foregroundStyle(.black)
                            .padding(.top, 6)
                    }
                }
            } else {
                Text(find.title).font(.system(size: 13, weight: .bold)).foregroundStyle(.black)
            }
            ForEach(facts.indices, id: \.self) { index in fact(facts[index].label, facts[index].value) }
            Spacer(minLength: 0)
            ReportFooter(page: pageCount > 1 ? "\(pageNumber)/\(pageCount)" : "")
        }
        .padding(40)
    }

    private func fact(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if !label.isEmpty { Text(label).font(.system(size: 9, weight: .semibold)).foregroundStyle(.black.opacity(0.55)) }
            Text(value).font(.system(size: 11)).foregroundStyle(.black).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Weitere Fotos und Belegfotos, zwei nebeneinander.
private struct PhotoPage: View {
    let title: String
    let fotos: [Data]
    let pageNumber: Int
    let pageCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(.system(size: 13, weight: .bold)).foregroundStyle(.black)
            ForEach(0..<((fotos.count + 1) / 2), id: \.self) { row in
                HStack(spacing: 14) {
                    ForEach(Array(fotos.dropFirst(row * 2).prefix(2).enumerated()), id: \.offset) { _, data in
                        if let image = UIImage(data: data) {
                            Image(uiImage: image).resizable().scaledToFit().frame(width: 250, height: 215)
                        }
                    }
                }
            }
            Spacer(minLength: 0)
            ReportFooter(page: "\(pageNumber)/\(pageCount)")
        }
        .padding(40)
    }
}

private struct CollectionPage: View {
    let finds: [Find]
    let all: [Find]
    let pageNumber: Int
    let pageCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if pageNumber == 1 {
                Text(T("export.pdf.collection.title")).font(.system(size: 22, weight: .bold)).foregroundStyle(.black)
                let totals = Valuation.totals(of: all)
                let lines = Valuation.sumLines(totals)
                ForEach(lines.indices, id: \.self) { index in
                    Text(lines[index]).font(.system(size: index == 0 ? 12 : 10, weight: index == 0 ? .semibold : .regular))
                        .foregroundStyle(.black.opacity(index == 0 ? 1 : 0.7))
                }
                Text(Datum.lang(.now)).font(.system(size: 10)).foregroundStyle(.black.opacity(0.55))
                    .padding(.bottom, 6)
            }
            ForEach(finds, id: \.id) { find in
                HStack(spacing: 12) {
                    if let data = find.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill().frame(width: 56, height: 56).clipped()
                    } else {
                        Rectangle().fill(Color.black.opacity(0.06)).frame(width: 56, height: 56)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(find.title).font(.system(size: 12, weight: .semibold)).foregroundStyle(.black).lineLimit(2)
                        Text([find.analysis?.period.label ?? "", find.shelf].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.system(size: 10)).foregroundStyle(.black.opacity(0.6))
                    }
                    Spacer(minLength: 8)
                    Text(Valuation.valueLine(for: find)).font(.system(size: 10, weight: .semibold)).foregroundStyle(.black)
                        .multilineTextAlignment(.trailing).frame(width: 180, alignment: .trailing)
                }
                Rectangle().fill(Color.black.opacity(0.08)).frame(height: 0.5)
            }
            Spacer(minLength: 0)
            ReportFooter(page: "\(pageNumber)/\(pageCount)")
        }
        .padding(40)
    }
}
