import SwiftUI
import PhotoCore

/// Ausgaben der Sammlung ohne KI: Wertzeile, Tabelle (CSV) und Bericht (PDF). Alles entsteht auf dem iPhone;
/// verschickt wird nur, was der Besitzer selbst über das Teilen-Menü weitergibt.
extension Valuation {
    /// Der Wert eines Stücks in einer Zeile, mit Herkunft (Gutachten, selbst nachgesehen, Schätzung, offen).
    static func valueLine(for find: Find) -> String {
        guard let analysis = find.analysis else { return T("export.value.none") }
        let currency = analysis.value.normalized.currency
        if find.appraisedValue > 0 { return T("inventory.appraised", Money.format(find.appraisedValue, currency: currency)) }
        if find.checkedValue > 0 { return T("detail.checked", Money.format(find.checkedValue, currency: currency)) }
        if isUndetermined(analysis) { return T("inventory.undetermined") }
        if isValueUnclear(analysis) { return T("export.value.unclear", Money.range(analysis.value.normalized)) }
        return T("inventory.estimated", Money.range(analysis.value.normalized))
    }

    /// Tabelle für Tabellenprogramme: eine Zeile je Stück, Semikolon getrennt, Werte in Anführungszeichen.
    static func csv(of finds: [Find]) -> String {
        let header = T("export.csv.header")
        let rows = finds.map { find -> String in
            let analysis = find.analysis
            let estimate = analysis?.value.normalized
            let showRange = analysis.map { !isUndetermined($0) } ?? false
            let cells: [String] = [
                find.title,
                analysis?.object.categoryTitle ?? "",
                analysis?.period.label ?? "",
                analysis?.object.material ?? "",
                showRange ? Money.plain(estimate?.low ?? 0) : "",
                showRange ? Money.plain(estimate?.high ?? 0) : "",
                find.appraisedValue > 0 ? Money.plain(find.appraisedValue) : "",
                find.checkedValue > 0 ? Money.plain(find.checkedValue) : "",
                valueSource(find),
                analysis?.condition.title ?? "",
                find.shelf,
                find.paidPrice > 0 ? Money.plain(find.paidPrice) : "",
                find.createdAt.formatted(date: .numeric, time: .omitted)
            ]
            return cells.map { "\"" + $0.replacingOccurrences(of: "\"", with: "'") + "\"" }.joined(separator: ";")
        }
        return ([header] + rows).joined(separator: "\n")
    }

    /// Woher der Wert stammt, in Worten (Spalte der Tabelle).
    static func valueSource(_ find: Find) -> String {
        guard let analysis = find.analysis else { return "" }
        if find.appraisedValue > 0 { return T("export.source.appraisal") }
        if find.checkedValue > 0 { return T("export.source.checked") }
        if isUndetermined(analysis) { return T("export.source.undetermined") }
        if isValueUnclear(analysis) { return T("export.source.unclear") }
        return T("export.source.estimate")
    }
}

extension Money {
    /// Zahl ohne Währungszeichen und Tausenderpunkt (für Tabellen).
    static func plain(_ value: Double) -> String { String(Int(value.rounded())) }
}

/// Bericht als PDF: eine Seite je Stück oder eine Übersicht der Sammlung (DIN A4).
@MainActor
enum PDFReport {
    static let page = CGSize(width: 595, height: 842)

    static func piece(_ find: Find) -> URL? {
        render([AnyView(PiecePage(find: find))], name: T("export.pdf.piece.file", safeName(find.title)))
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
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name + ".pdf")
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
        return url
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

    var body: some View {
        let analysis = find.analysis
        VStack(alignment: .leading, spacing: 14) {
            Text(T("export.pdf.piece.title", Date.now.formatted(date: .long, time: .omitted)))
                .font(.system(size: 10, weight: .semibold)).foregroundStyle(.black.opacity(0.55))
            HStack(alignment: .top, spacing: 18) {
                if let data = find.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill().frame(width: 200, height: 200).clipped()
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(find.title).font(.system(size: 20, weight: .bold, design: .serif)).foregroundStyle(.black)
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
            if let analysis {
                fact(T("result.condition"), analysis.condition.summary.isEmpty ? analysis.condition.title : analysis.condition.summary)
                if !analysis.condition.damages.isEmpty {
                    fact(T("dossier.damages"), analysis.condition.damages.joined(separator: "; "))
                }
                if !analysis.marks.isEmpty {
                    fact(T("dossier.marks"), analysis.marks.map { "\($0.name) (\($0.location))" }.joined(separator: "; "))
                }
                if let id = analysis.identification {
                    fact(T("export.pdf.identification"), Certainty(id.confidence).identityTitle + ". " + id.reason)
                }
                let checks = analysis.checklist.map { item in
                    (find.checked.contains(item.id) ? "✓ " : "○ ") + item.title
                }
                if !checks.isEmpty { fact(T("detail.checklist"), checks.joined(separator: "\n")) }
                if !find.notes.isEmpty { fact(T("export.pdf.notes"), find.notes) }
                if find.paidPrice > 0 {
                    fact(T("detail.flea.paid"), Money.format(find.paidPrice, currency: analysis.value.normalized.currency))
                }
            }
            Spacer(minLength: 0)
            ReportFooter()
        }
        .padding(40)
    }

    private func fact(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.system(size: 9, weight: .semibold)).foregroundStyle(.black.opacity(0.55))
            Text(value).font(.system(size: 11)).foregroundStyle(.black).fixedSize(horizontal: false, vertical: true)
        }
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
                Text(T("export.pdf.collection.title")).font(.system(size: 22, weight: .bold, design: .serif)).foregroundStyle(.black)
                let totals = Valuation.totals(of: all)
                Text(T("inventory.total", Money.range(totals.estimate), totals.count)).font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.black)
                if totals.unclearCount > 0 {
                    Text(T("collection.unclear", totals.unclearCount)).font(.system(size: 10)).foregroundStyle(.black.opacity(0.7))
                }
                Text(Date.now.formatted(date: .long, time: .omitted)).font(.system(size: 10)).foregroundStyle(.black.opacity(0.55))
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
