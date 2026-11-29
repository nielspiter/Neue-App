import SwiftUI
import PhotoCore

/// Fehler-Sammlung über alle Arbeiten, nach Fach gefiltert, dazu ein Übungsblatt als PDF.
/// Alles wird auf dem Gerät erzeugt; das Blatt enthält keine Namen.
struct MistakeCollectionView: View {
    @Environment(\.theme) private var theme
    let corrections: [Correction]
    @State private var subject: Subject?
    @State private var showSheet = ScreenshotSupport.open == "sheet"

    private var sheetAnalyses: [CorrectionAnalysis] { shown.prefix(6).compactMap(\.analysis) }

    private var available: [Subject] {
        Array(Set(corrections.map(\.subject))).sorted { $0.rawValue < $1.rawValue }
    }

    private var shown: [Correction] {
        corrections
            .filter { subject == nil || $0.subject == subject }
            .filter { ($0.analysis.map(PracticeSheet.hasContent) ?? false) }
            .sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if available.count > 1 {
                    Picker(T("collection.subject"), selection: $subject) {
                        Text(T("collection.all")).tag(Subject?.none)
                        ForEach(available, id: \.self) { Text($0.title).tag(Subject?.some($0)) }
                    }
                    .pickerStyle(.segmented)
                }
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("collection.sheet.title"), systemImage: "doc.on.clipboard")
                            .font(theme.font(.headline, weight: .semibold))
                        Text(T("collection.sheet.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Button {
                            Haptics.tick()
                            showSheet = true
                        } label: {
                            Label(T("collection.sheet.make"), systemImage: "printer")
                        }
                        .buttonStyle(.primary)
                        .disabled(shown.isEmpty)
                    }
                }
                if shown.isEmpty {
                    Text(T("collection.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                ForEach(shown) { correction in
                    if let analysis = correction.analysis {
                        workSection(correction, analysis)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(T("collection.title"))
        // Die Seite hat ihre eigene Aktion (Übungsblatt); der schwebende Foto-Knopf würde nur die Liste verdecken.
        .hidesShellScanButton()
        .sheet(isPresented: $showSheet) {
            SheetPreview(title: T("collection.sheet.title"), page: PracticeSheetPage(analyses: sheetAnalyses, date: .now)) {
                PracticeSheet.makePDF(analyses: sheetAnalyses, date: .now)
            }
        }
    }

    private func workSection(_ correction: Correction, _ analysis: CorrectionAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(analysis.topic.isEmpty ? correction.subject.title : analysis.topic,
                          trailing: correction.createdAt.formatted(date: .abbreviated, time: .omitted))
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(analysis.mistakes.enumerated()), id: \.offset) { index, task in
                        if index > 0 { Divider() }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(task.question).font(theme.font(.subheadline, weight: .semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            if !task.studentAnswer.isEmpty {
                                Text(T("collection.wrote", task.studentAnswer)).font(theme.font(.footnote))
                                    .foregroundStyle(Color(hex: 0xC62F3A))
                            }
                            if !task.correctAnswer.isEmpty {
                                Text(T("collection.right", task.correctAnswer)).font(theme.font(.footnote))
                                    .foregroundStyle(Color(hex: 0x2E8B57))
                            }
                            if !task.explanationChild.isEmpty {
                                Text(task.explanationChild).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    if let review = analysis.shownTextReview, !review.corrections.isEmpty {
                        if !analysis.mistakes.isEmpty { Divider() }
                        ForEach(Array(review.corrections.enumerated()), id: \.offset) { _, item in
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text(item.original).strikethrough().foregroundStyle(Color(hex: 0xC62F3A))
                                Image(systemName: "arrow.right").font(.caption).foregroundStyle(.secondary)
                                Text(item.corrected).bold().foregroundStyle(Color(hex: 0x2E8B57))
                                if !item.rule.isEmpty {
                                    Text("· " + item.rule).foregroundStyle(.secondary)
                                }
                            }
                            .font(theme.font(.footnote))
                        }
                    }
                }
            }
        }
    }
}

/// Übungsblatt: falsche Aufgaben zum Nochmal-Lösen, die Übungen dazu und die Lösungen am Ende.
enum PracticeSheet {
    static func hasContent(_ analysis: CorrectionAnalysis) -> Bool {
        !analysis.mistakes.isEmpty || !analysis.practice.isEmpty || !(analysis.shownTextReview?.corrections.isEmpty ?? true)
    }

    @MainActor
    static func makePDF(analyses: [CorrectionAnalysis], date: Date) -> URL? {
        let renderer = ImageRenderer(content: PracticeSheetPage(analyses: analyses, date: date).frame(width: CorrectionSheet.pageWidth))
        renderer.proposedSize = ProposedViewSize(width: CorrectionSheet.pageWidth, height: nil)
        let name = T("collection.filename", date.formatted(.iso8601.year().month().day()))
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).pdf")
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

/// Inhalt des Übungsblatts, hell und schlicht wie Papier. Lösungen stehen getrennt am Ende.
struct PracticeSheetPage: View {
    let analyses: [CorrectionAnalysis]
    let date: Date

    private struct Item {
        var question: String
        var hint: String
        var answer: String
    }

    /// Gleiche Aufgaben aus mehreren Arbeiten nur einmal aufs Blatt.
    private var items: [Item] {
        var seen = Set<String>()
        return allItems.filter { seen.insert($0.question.lowercased().trimmingCharacters(in: .whitespaces)).inserted }
    }

    private var allItems: [Item] {
        analyses.flatMap { analysis -> [Item] in
            // Bei freien Texten ist die Schreibaufgabe selbst keine Übung: dort zählen die Textkorrekturen.
            let redo = analysis.isOpenWork ? [] : analysis.mistakes.filter { !$0.question.isEmpty }
                .map { Item(question: $0.question, hint: "", answer: $0.correctAnswer) }
            let text = (analysis.shownTextReview?.corrections ?? []).map {
                Item(question: T("collection.fix", $0.original), hint: $0.rule, answer: $0.corrected)
            }
            let practice = analysis.practice.map { Item(question: $0.question, hint: $0.hint, answer: $0.answer) }
            return redo + text + practice
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("collection.sheet.heading")).font(.system(size: 22, weight: .bold))
            Text(date.formatted(date: .long, time: .omitted)).font(.system(size: 11)).foregroundStyle(.gray)
            Divider()
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(index + 1). \(item.question)").font(.system(size: 12, weight: .semibold))
                    if !item.hint.isEmpty {
                        Text(T("collection.hint", item.hint)).font(.system(size: 10)).foregroundStyle(.gray)
                    }
                    Rectangle().fill(Color.gray.opacity(0.35)).frame(height: 0.5).padding(.top, 22)
                }
            }
            Divider().padding(.top, 10)
            Text(T("collection.solutions")).font(.system(size: 14, weight: .bold))
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Text("\(index + 1). \(item.answer)").font(.system(size: 10))
            }
            Text(T("sheet.footer")).font(.system(size: 8)).foregroundStyle(.gray).padding(.top, 8)
        }
        .foregroundStyle(.black)
        .padding(40)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}
