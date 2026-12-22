import SwiftUI
import PhotoCore

/// Korrekturbogen als PDF: Aufgabe für Aufgabe mit Punkten, Fehlerart und Hinweis, dazu Übungen.
/// Wird auf dem Gerät erzeugt und ist frei, auch ohne Abo. Enthält keine Namen.
enum CorrectionSheet {
    /// Breite einer A4-Seite in Punkten.
    static let pageWidth: CGFloat = 595

    @MainActor
    static func makePDF(analysis: CorrectionAnalysis, date: Date) -> URL? {
        let renderer = ImageRenderer(content: CorrectionSheetPage(analysis: analysis, date: date).frame(width: pageWidth))
        renderer.proposedSize = ProposedViewSize(width: pageWidth, height: nil)
        let name = T("sheet.filename", date.formatted(.iso8601.year().month().day()))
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

/// Knopf „Korrekturbogen teilen“: erzeugt das PDF und öffnet das Teilen-Fenster.
struct SheetShareButton: View {
    let analysis: CorrectionAnalysis
    let date: Date
    @State private var showPreview = ScreenshotSupport.open == "bogen"

    var body: some View {
        Button { showPreview = true } label: {
            Label(T("sheet.share"), systemImage: "doc.richtext")
        }
        .accessibilityLabel(T("sheet.share"))
        .sheet(isPresented: $showPreview) {
            SheetPreview(title: T("sheet.preview.title"), page: CorrectionSheetPage(analysis: analysis, date: date)) {
                CorrectionSheet.makePDF(analysis: analysis, date: date)
            }
        }
    }
}

/// Inhalt des PDFs, immer hell und schlicht wie ein Blatt Papier.
struct CorrectionSheetPage: View {
    let analysis: CorrectionAnalysis
    let date: Date

    /// Koralle in Schriftstärke (Rotstift-D9), fest hell wie Papier.
    private let red = Color(hex: 0xC8372D)
    /// Graphit für Haken (richtig, teilweise), fest dunkel wie auf Papier – unabhängig vom Dunkelmodus.
    private let graphite = Color(hex: 0x1C1C1E)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(analysis.openCount > 0 ? T("sheet.title.draft") : T("sheet.title")).font(.system(size: 22, weight: .semibold, design: .default))
                    Text("\(analysis.subjectKind.title) · \(analysis.topic)").font(.system(size: 12))
                    Text(date.formatted(date: .long, time: .omitted)).font(.system(size: 11)).foregroundStyle(Color(white: 0.35))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(analysis.openCount > 0
                         ? T("result.counts", analysis.correctCount, analysis.mistakes.count, analysis.openCount)
                         : T("task.points", analysis.pointsAwarded.points, analysis.pointsMax.points))
                        .font(.system(size: 16, weight: .semibold, design: .default))
                    Text(gradeLine).font(.system(size: 12, weight: .semibold)).foregroundStyle(red)
                        .multilineTextAlignment(.trailing)
                    if let note = analysis.excludedNote {
                        Text(note).font(.system(size: 11)).foregroundStyle(Color(white: 0.35))
                    }
                }
            }
            Rectangle().fill(red).frame(height: 1.5)

            ForEach(analysis.tasks.indices, id: \.self) { index in
                let task = analysis.tasks[index]
                HStack(alignment: .top, spacing: 10) {
                    Text(task.excluded ? "–" : task.needsCheck ? "?" : mark(task.verdict)).font(.system(size: 14, weight: .bold))
                        .foregroundStyle(markColor(task)).frame(width: 18)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(task.number)  \(task.question)").font(.system(size: 12, weight: .semibold))
                        Text(T("sheet.answer", task.studentAnswer.isEmpty ? T("task.noAnswer") : task.studentAnswer)).font(.system(size: 11))
                        if task.excluded {
                            Text(T("excluded.short")).font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(white: 0.35))
                        } else if task.needsCheck {
                            // Offen: weder Kreuz noch Punkte noch Fehlerursache.
                            Text(T("sheet.open")).font(.system(size: 11, weight: .semibold)).foregroundStyle(Color(hex: 0xC8372D))
                        } else {
                        if task.verdict != .correct && !task.correctAnswer.isEmpty {
                            Text(T("sheet.correct", task.correctAnswer)).font(.system(size: 11))
                        }
                        if !task.noteAdult.isEmpty {
                            Text(task.noteAdult).font(.system(size: 11)).foregroundStyle(Color(white: 0.35))
                        }
                        if task.errorKind != .none {
                            Text(task.errorKind.title).font(.system(size: 10, weight: .semibold)).foregroundStyle(red)
                        }
                        }
                    }
                    Spacer()
                    Text(task.needsCheck || task.excluded ? "–" : T("task.points", task.pointsAwarded.points, task.pointsMax.points))
                        .font(.system(size: 11, weight: .semibold)).monospacedDigit()
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            if !analysis.strengths.isEmpty || !analysis.practiceFocus.isEmpty {
                Rectangle().fill(Color.gray.opacity(0.4)).frame(height: 0.5)
                if !analysis.strengths.isEmpty {
                    Text(T("result.strengths")).font(.system(size: 12, weight: .semibold))
                    ForEach(analysis.strengths, id: \.self) { Text("• \($0)").font(.system(size: 11)) }
                }
                if !analysis.practiceFocus.isEmpty {
                    Text(T("result.focus")).font(.system(size: 12, weight: .semibold))
                    ForEach(analysis.practiceFocus, id: \.self) { Text("• \($0)").font(.system(size: 11)) }
                }
            }
            if !analysis.practice.isEmpty {
                Rectangle().fill(Color.gray.opacity(0.4)).frame(height: 0.5)
                Text(T("detail.practice")).font(.system(size: 12, weight: .semibold))
                ForEach(analysis.practice.indices, id: \.self) { index in
                    Text("\(index + 1). \(PracticeSheet.normalized(analysis.practice[index].question))").font(.system(size: 11))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(T("result.disclaimer")).font(.system(size: 9)).foregroundStyle(Color(white: 0.35)).padding(.top, 8)
            Text(T("sheet.footer")).font(.system(size: 9)).foregroundStyle(Color(white: 0.35))
        }
        .padding(40)
        .foregroundStyle(.black)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }

    private var gradeLine: String {
        switch analysis.gradeHold {
        case nil:
            let grade = GradingScale.current.grade(percent: analysis.percent, passMark: GradingScale.currentPassMark)
            return T("sheet.grade", grade.short, GradingScale.current.titleWithSource)
        case .openWork: return T("hold.open.title")
        case .needsCheck(let n): return n == 1 ? T("hold.check.title.one") : T("hold.check.title", n)
        case .estimatedPoints: return T("hold.points.title")
        }
    }

    /// Rotstift-D9 auf dem Bogen: Haken (richtig, teilweise) in Graphit, Kreuz und „?“ in Koralle, „–“ in Grau.
    private func markColor(_ task: TaskResult) -> Color {
        if task.excluded { return Color(white: 0.35) }
        if task.needsCheck { return red }
        switch task.verdict {
        case .correct, .partly: return graphite
        case .wrong: return red
        case .unanswered: return Color(white: 0.35)
        }
    }

    private func mark(_ verdict: Verdict) -> String {
        switch verdict {
        case .correct: return "✓"
        case .partly: return "½"
        case .wrong: return "✗"
        case .unanswered: return "–"
        }
    }
}

/// Vorschau eines Blattes (Korrekturbogen, Übungsblatt) vor dem Teilen oder Drucken.
struct SheetPreview<Page: View>: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let page: Page
    let makePDF: @MainActor () -> URL?
    @State private var url: URL?

    var body: some View {
        NavigationStack {
            ScrollView {
                page
                    .frame(width: CorrectionSheet.pageWidth)
                    .scaleEffect(previewScale, anchor: .top)
                    .frame(width: CorrectionSheet.pageWidth * previewScale, alignment: .top)
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .secondarySystemBackground))
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                ToolbarItem(placement: .primaryAction) {
                    if let url {
                        ShareLink(item: url) { Label(T("sheet.share"), systemImage: "square.and.arrow.up") }
                    } else {
                        ProgressView()
                    }
                }
            }
            .task { @MainActor in url = makePDF() }
        }
    }

    /// Ein A4-Blatt passt in die Breite des iPhones.
    private var previewScale: CGFloat {
        min(1, (UIScreen.main.bounds.width - 24) / CorrectionSheet.pageWidth)
    }
}
