import SwiftUI
import PhotoCore

/// Projekt als PDF: Foto, Einschätzung, Annahmen, Angebote und echte Kosten. Entsteht auf dem iPhone,
/// wird nirgends hochgeladen und ist immer frei teilbar (auch ohne Abo).
struct ReportCard: View {
    @Environment(\.theme) private var theme
    let item: RepairCase
    let analysis: RepairAnalysis

    @State private var fileURL: URL?

    var body: some View {
        TitledCard(title: T("report.title"), systemImage: "doc.richtext") {
            Text(T("report.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if let fileURL {
                ShareLink(item: fileURL) {
                    Label(T("report.share"), systemImage: "square.and.arrow.up")
                }
                .font(theme.font(.subheadline, weight: .semibold))
            } else {
                Button {
                    fileURL = ReportPDF.make(item: item, analysis: analysis)
                } label: {
                    Label(T("report.make"), systemImage: "doc.badge.plus")
                }
                .font(theme.font(.subheadline, weight: .semibold))
            }
        }
    }
}

@MainActor
enum ReportPDF {
    /// Schreibt das PDF in den temporären Ordner und gibt die Datei zurück (`nil`, wenn es nicht klappt).
    static func make(item: RepairCase, analysis: RepairAnalysis) -> URL? {
        let page = ReportPage(item: item, analysis: analysis, photo: item.photo.flatMap(UIImage.init(data:)))
            .frame(width: 595)
            .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: page)
        renderer.proposedSize = ProposedViewSize(width: 595, height: nil)
        let safeTitle = item.title.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator: "-")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Handfest-\(safeTitle.isEmpty ? "Projekt" : safeTitle).pdf")
        var ok = false
        renderer.render { size, draw in
            var box = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
            pdf.beginPDFPage(nil)
            draw(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
            ok = true
        }
        return ok ? url : nil
    }
}

/// Inhalt des PDFs: schlicht, schwarz auf weiß, gut lesbar beim Ausdrucken.
struct ReportPage: View {
    let item: RepairCase
    let analysis: RepairAnalysis
    let photo: UIImage?

    private var currency: String { analysis.proCost.currency }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(item.title).font(.title2.bold())
            Text(T("report.date", item.createdAt.formatted(date: .long, time: .omitted)))
                .font(.footnote).foregroundStyle(.secondary)
            if let photo {
                Image(uiImage: photo).resizable().scaledToFit().frame(maxHeight: 220)
            }
            if !analysis.issue.summary.isEmpty { Text(analysis.issue.summary).font(.body) }
            section(T("report.estimate")) {
                line(T("result.proCost"), Money.range(analysis.proCost))
                line(T("report.confidence"), T("conf.\(analysis.confidenceLevel.rawValue)"))
                ForEach(analysis.costParts, id: \.self) { part in
                    line(part.label, Euro.range(part.low, part.high, currency: currency))
                }
                Text(PriceBasis.text(date: item.createdAt)).font(.caption).foregroundStyle(.secondary)
            }
            if !analysis.assumptions.isEmpty {
                section(T("result.assumptions")) {
                    ForEach(analysis.assumptions, id: \.self) { Text("• " + $0).font(.callout) }
                }
            }
            if !item.quotes.isEmpty {
                section(T("quote.title")) {
                    ForEach(item.quotes) { quote in
                        line(quote.company.isEmpty ? T("quote.unnamed") : quote.company,
                             Euro.amount(quote.amount, currency: currency) + " · "
                                + QuoteCheck.verdict(amount: quote.amount, estimate: analysis.proCost, confidence: analysis.confidenceLevel).title)
                    }
                }
            }
            if item.isDone {
                section(T("case.done")) {
                    line(T("case.done.cost"), Euro.amount(item.finalCost, currency: currency))
                }
            }
            if !analysis.questionsForPro.isEmpty {
                section(T("case.questions")) {
                    ForEach(analysis.questionsForPro, id: \.self) { Text("• " + $0).font(.callout) }
                }
            }
            Divider()
            Text(T("result.disclaimer")).font(.caption).foregroundStyle(.secondary)
            Text(T("report.footer")).font(.caption).foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.black)
        .background(Color.white)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            content()
        }
    }

    private func line(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).font(.callout)
            Spacer()
            Text(value).font(.callout.weight(.semibold)).monospacedDigit()
        }
    }
}
