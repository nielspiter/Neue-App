import SwiftUI
import PhotoCore

/// Korrekturbogen als PDF: Aufgabe für Aufgabe mit Punkten, Fehlerart und Hinweis, dazu Übungen.
/// Wird auf dem Gerät erzeugt und ist frei, auch ohne Abo. Enthält keine Namen.
enum CorrectionSheet {
    /// Breite einer A4-Seite in Punkten.
    static let pageWidth: CGFloat = 595
    /// Höhe einer A4-Seite in Punkten (Seitenverhältnis 1 : 1,414).
    static let pageHeight: CGFloat = 842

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
/// Rotstift-D29: Das Blatt füllt die Breite und ist mindestens so hoch wie eine A4-Seite; die Höhe des Rahmens folgt der
/// verkleinerten Seite (vorher blieb die unverkleinerte Höhe stehen, darunter lag eine große leere Fläche).
struct SheetPreview<Page: View>: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let page: Page
    let makePDF: @MainActor () -> URL?
    @State private var url: URL?
    /// Gemessene Höhe der Seite in voller Größe (595 pt breit).
    @State private var pageHeight: CGFloat = CorrectionSheet.pageHeight

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let scale = SheetPreview.scale(forWidth: geo.size.width)
                ScrollView {
                    page
                        .frame(width: CorrectionSheet.pageWidth)
                        .frame(minHeight: CorrectionSheet.pageHeight, alignment: .top)
                        .background(Color.white)
                        .background {
                            GeometryReader { inner in
                                Color.clear
                                    .onAppear { pageHeight = inner.size.height }
                                    .onChange(of: inner.size.height) { _, height in pageHeight = height }
                            }
                        }
                        .scaleEffect(scale, anchor: .topLeading)
                        .frame(width: CorrectionSheet.pageWidth * scale, height: pageHeight * scale, alignment: .topLeading)
                        .overlay(Rectangle().strokeBorder(Color.hairline, lineWidth: 1))
                        .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                }
            }
            .background(Color(uiColor: .systemBackground))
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
        // Gleicher Untergrund wie die übrigen Fenster der App (Rotstift-D28).
        .presentationBackground(Color(uiColor: .systemBackground))
    }

    /// Verkleinerung, mit der ein A4-Blatt die verfügbare Breite bis auf 16 pt Rand je Seite füllt (nie vergrößert).
    static func scale(forWidth width: CGFloat) -> CGFloat {
        guard width > 0 else { return 1 }
        return min(1, max(0.1, (width - 32) / CorrectionSheet.pageWidth))
    }
}
