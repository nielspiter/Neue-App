import SwiftUI
import PhotoCore

/// Korrekturbogen als PDF: Aufgabe für Aufgabe mit Punkten, Fehlerart und Hinweis, dazu Übungen.
/// Wird auf dem Gerät erzeugt und ist frei, auch ohne Abo. Enthält keine Namen.
enum CorrectionSheet {
    /// Breite einer A4-Seite in Punkten.
    static let pageWidth: CGFloat = 595
    /// Höhe einer A4-Seite in Punkten (Seitenverhältnis 1 : 1,414).
    static let pageHeight: CGFloat = 842

    /// „2027-01-01“ nach der Uhr des iPhones. `.iso8601` allein rechnet in Weltzeit: kurz nach Mitternacht stünde der Vortag da.
    static func fileDay(_ date: Date, timeZone: TimeZone = .current) -> String {
        date.formatted(Date.ISO8601FormatStyle(timeZone: timeZone).year().month().day())
    }

    @MainActor
    static func makePDF(analysis: CorrectionAnalysis, date: Date) -> URL? {
        let name = T("sheet.filename", CorrectionSheet.fileDay(date))
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).pdf")
        return SheetPager.render(pages(analysis: analysis, date: date), to: url) ? url : nil
    }

    /// Der Bogen, auf A4-Seiten verteilt.
    @MainActor
    static func pages(analysis: CorrectionAnalysis, date: Date) -> [AnyView] {
        SheetPager.pages(CorrectionSheetPage(analysis: analysis, date: date).blocks, spacing: 14)
    }
}

/// Verteilt ein Blatt auf echte A4-Seiten: Umbruch nur zwischen Abschnitten, nie mitten in einer Aufgabe.
/// Vorher war das PDF eine einzige, beliebig lange Seite und wurde beim Drucken winzig oder abgeschnitten.
enum SheetPager {
    static let margin: CGFloat = 40
    static var contentWidth: CGFloat { CorrectionSheet.pageWidth - 2 * margin }
    static var contentHeight: CGFloat { CorrectionSheet.pageHeight - 2 * margin }

    /// Welche Abschnitte auf welche Seite kommen. Ein Abschnitt, der allein höher als eine Seite ist, steht für sich.
    static func split(heights: [CGFloat], spacing: CGFloat, available: CGFloat) -> [[Int]] {
        var pages: [[Int]] = []
        var current: [Int] = []
        var used: CGFloat = 0
        for (index, height) in heights.enumerated() {
            let needed = current.isEmpty ? height : used + spacing + height
            if !current.isEmpty && needed > available {
                pages.append(current)
                current = [index]
                used = height
            } else {
                current.append(index)
                used = needed
            }
        }
        if !current.isEmpty { pages.append(current) }
        return pages
    }

    @MainActor
    static func pages(_ blocks: [AnyView], spacing: CGFloat) -> [AnyView] {
        let heights = blocks.map { height(of: $0) }
        return split(heights: heights, spacing: spacing, available: contentHeight).map { indices in
            AnyView(SheetPaper(blocks: indices.map { blocks[$0] }, spacing: spacing))
        }
    }

    /// Höhe eines Abschnitts in Seitenbreite.
    @MainActor
    private static func height(of block: AnyView) -> CGFloat {
        let renderer = ImageRenderer(content: block.frame(width: contentWidth, alignment: .leading))
        renderer.proposedSize = ProposedViewSize(width: contentWidth, height: nil)
        var result: CGFloat = 0
        renderer.render { size, _ in result = size.height }
        return result
    }

    /// Alle Seiten in ein PDF.
    @MainActor
    static func render(_ pages: [AnyView], to url: URL) -> Bool {
        var first = CGRect(x: 0, y: 0, width: CorrectionSheet.pageWidth, height: CorrectionSheet.pageHeight)
        guard !pages.isEmpty, let pdf = CGContext(url as CFURL, mediaBox: &first, nil) else { return false }
        for page in pages {
            let renderer = ImageRenderer(content: page)
            renderer.proposedSize = ProposedViewSize(width: CorrectionSheet.pageWidth, height: nil)
            renderer.render { size, draw in
                let box = CGRect(origin: .zero, size: CGSize(width: size.width, height: max(size.height, CorrectionSheet.pageHeight)))
                let data = withUnsafeBytes(of: box) { Data($0) }
                pdf.beginPDFPage([kCGPDFContextMediaBox as String: data] as CFDictionary)
                // Inhalt oben auf der Seite beginnen lassen.
                pdf.translateBy(x: 0, y: box.height - size.height)
                draw(pdf)
                pdf.endPDFPage()
            }
        }
        pdf.closePDF()
        return isComplete(url, pages: pages.count)
    }

    /// Erst nach dem Schließen zeigt sich, ob alles auf dem iPhone ankam (Speicher voll): Die Datei muss sich öffnen lassen und jede Seite haben.
    static func isComplete(_ url: URL, pages: Int) -> Bool {
        guard let document = CGPDFDocument(url as CFURL) else { return false }
        return document.numberOfPages == pages
    }
}

/// Eine Papierseite: immer weiß, mindestens A4.
struct SheetPaper: View {
    let blocks: [AnyView]
    let spacing: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(blocks.indices, id: \.self) { index in
                blocks[index].frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(SheetPager.margin)
        .frame(width: CorrectionSheet.pageWidth, alignment: .topLeading)
        .frame(minHeight: CorrectionSheet.pageHeight, alignment: .top)
        .foregroundStyle(.black)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}

/// Alle Seiten untereinander für die Vorschau, mit einer feinen Linie dazwischen.
struct SheetPages: View {
    let pages: [AnyView]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(pages.indices, id: \.self) { index in
                if index > 0 { Rectangle().fill(Color(white: 0.8)).frame(height: 2) }
                pages[index]
            }
        }
    }
}

/// Knopf „Korrekturbogen teilen“: erzeugt das PDF und öffnet das Teilen-Fenster.
struct SheetShareButton: View {
    let analysis: CorrectionAnalysis
    let date: Date
    @State private var showPreview = ScreenshotSupport.open == "bogen"

    var body: some View {
        Button { showPreview = true } label: {
            MarginLinkLabel(title: T("sheet.share"))
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showPreview) {
            SheetPreview(title: T("sheet.preview.title"), page: SheetPages(pages: CorrectionSheet.pages(analysis: analysis, date: date))) {
                CorrectionSheet.makePDF(analysis: analysis, date: date)
            }
        }
    }
}

/// Inhalt des Korrekturbogens in Abschnitten, immer hell und schlicht wie ein Blatt Papier.
@MainActor
struct CorrectionSheetPage {
    let analysis: CorrectionAnalysis
    let date: Date

    /// Tinte und Textmarker, fest hell wie Papier – unabhängig vom Dunkelmodus.
    private let ink = Color.onMarker

    /// Abschnitte von oben nach unten; zwischen ihnen darf eine neue Seite beginnen.
    var blocks: [AnyView] {
        var list: [AnyView] = [AnyView(head)]
        for task in analysis.tasks { list.append(AnyView(row(task))) }
        if !analysis.strengths.isEmpty { list.append(AnyView(bullets(T("result.strengths"), analysis.strengths))) }
        if !analysis.practiceFocus.isEmpty { list.append(AnyView(bullets(T("result.focus"), analysis.practiceFocus))) }
        for index in analysis.practice.indices { list.append(AnyView(practiceRow(index))) }
        list.append(AnyView(foot))
        return list
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(analysis.openCount > 0 ? T("sheet.title.draft") : T("sheet.title")).font(.system(size: 22, weight: .semibold))
                    Text(subtitle).font(.system(size: 12))
                    Text(date.local(date: .long, time: .omitted)).font(.system(size: 11)).foregroundStyle(gray)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    // Aufsatz oder alles ohne Wertung: keine Punkte, sonst wirkt der Hinweis wie eine Note.
                    if analysis.gradeHold != .openWork && analysis.gradeHold != .nothingGraded {
                        Text(headline).font(.system(size: 16, weight: .semibold))
                    }
                    Text(gradeLine).font(.system(size: 12, weight: .semibold)).foregroundStyle(ink)
                        .multilineTextAlignment(.trailing)
                    if let note = analysis.sideNote {
                        Text(note).font(.system(size: 11)).foregroundStyle(gray).multilineTextAlignment(.trailing)
                    }
                }
            }
            Rectangle().fill(ink).frame(height: 1.5)
        }
    }

    private var gray: Color { Color(white: 0.35) }

    private var subtitle: String {
        analysis.topic.isEmpty ? analysis.subjectKind.title : "\(analysis.subjectKind.title) · \(analysis.topic)"
    }

    private var headline: String {
        analysis.openCount > 0
            ? T("result.counts", analysis.correctCount, analysis.mistakes.count, analysis.openCount)
            : pointsText(analysis.pointsAwarded, analysis.pointsMax)
    }

    /// Eine Zeile unter der Aufgabe; `strong` = kräftig, `quiet` = grau.
    struct Line: Equatable {
        let text: String
        var size: CGFloat = 11
        var strong = false
        var quiet = false
    }

    /// Antwort samt Vermerk, danach Stand, Lösung und Fehlerart.
    static func lines(_ task: TaskResult) -> [Line] {
        var list = [Line(text: T("sheet.answer", task.answerText))]
        list += task.remarks.map { Line(text: $0, quiet: true) }
        if task.excluded {
            list.append(Line(text: T("excluded.short"), strong: true, quiet: true))
        } else if task.needsCheck {
            // Offen: weder Kreuz noch Punkte noch Fehlerursache.
            list.append(Line(text: T("sheet.open"), strong: true))
        } else {
            if task.verdict != .correct && !task.correctAnswer.isEmpty {
                list.append(Line(text: task.isSolutionDoubtful ? task.solutionText : T("sheet.correct", task.correctAnswer)))
            }
            if !task.noteAdult.isEmpty { list.append(Line(text: task.noteAdult, quiet: true)) }
            if task.errorKind != .none { list.append(Line(text: task.errorKind.title, size: 10, strong: true)) }
        }
        return list
    }

    private func row(_ task: TaskResult) -> some View {
        HStack(alignment: .top, spacing: 10) {
            sign(task).frame(width: 18, height: 18)
            VStack(alignment: .leading, spacing: 3) {
                Text("\(task.number)  \(task.question)").font(.system(size: 12, weight: .semibold))
                ForEach(Array(CorrectionSheetPage.lines(task).enumerated()), id: \.offset) { _, line in
                    Text(line.text).font(.system(size: line.size, weight: line.strong ? .semibold : .regular))
                        .foregroundStyle(line.quiet ? gray : ink)
                }
            }
            Spacer(minLength: 0)
            Text(taskPoints(task)).font(.system(size: 11, weight: .semibold)).monospacedDigit()
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func taskPoints(_ task: TaskResult) -> String {
        if task.needsCheck || task.excluded || analysis.isOpenWork { return "–" }
        return pointsText(task.pointsAwarded, task.pointsMax)
    }

    private func bullets(_ title: String, _ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Rectangle().fill(Color.gray.opacity(0.4)).frame(height: 0.5)
            Text(title).font(.system(size: 12, weight: .semibold)).padding(.top, 6)
            ForEach(items.indices, id: \.self) { index in
                Text("• \(items[index])").font(.system(size: 11)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func practiceRow(_ index: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if index == 0 {
                Rectangle().fill(Color.gray.opacity(0.4)).frame(height: 0.5)
                Text(T("detail.practice")).font(.system(size: 12, weight: .semibold)).padding(.top, 6)
            }
            Text("\(index + 1). \(PracticeSheet.normalized(analysis.practice[index].question))").font(.system(size: 11))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var foot: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("result.disclaimer")).font(.system(size: 9)).foregroundStyle(gray)
            Text(T("sheet.footer")).font(.system(size: 9)).foregroundStyle(gray)
        }
        .padding(.top, 8)
    }

    private var gradeLine: String {
        switch analysis.gradeHold {
        case nil:
            let grade = GradingScale.current.grade(percent: analysis.percent, passMark: GradingScale.currentPassMark)
            if grade.scale == .percent { return grade.spoken }
            return T("sheet.grade", grade.short, GradingScale.current.titleWithSource)
        case .openWork: return T("hold.open.title")
        case .needsCheck(let n): return n == 1 ? T("hold.check.title.one") : T("hold.check.title", n)
        case .estimatedPoints: return T("hold.points.title")
        case .nothingGraded: return T("hold.none.title")
        }
    }

    /// Dieselben Zeichen wie am Rand der App, in festen Papierfarben.
    @ViewBuilder private func sign(_ task: TaskResult) -> some View {
        switch MarginSign.of(task) {
        case .right:
            Image(systemName: "checkmark").font(.system(size: 11, weight: .medium)).foregroundStyle(ink)
        case .again:
            Circle().fill(Color.marker)
                .overlay { Image(systemName: "questionmark").font(.system(size: 10, weight: .bold)).foregroundStyle(ink) }
        case .partly:
            Circle().fill(Color.white)
                .overlay(alignment: .leading) { Rectangle().fill(Color.marker).frame(width: 9) }
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(ink, lineWidth: 1) }
        case .open:
            Circle().strokeBorder(ink, style: StrokeStyle(lineWidth: 1, dash: [2.4, 2.2]))
                .overlay { Image(systemName: "questionmark").font(.system(size: 9, weight: .semibold)).foregroundStyle(ink) }
        default:
            Image(systemName: "minus").font(.system(size: 10, weight: .medium)).foregroundStyle(gray)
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
    /// Das PDF ließ sich nicht schreiben, etwa weil das iPhone voll ist.
    @State private var hasFailed = false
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
            .background(Color.ground)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { CloseButton { dismiss() } }
                ToolbarItem(placement: .primaryAction) {
                    if let url {
                        ShareLink(item: url) { Label(T("sheet.share"), systemImage: "square.and.arrow.up") }
                    } else if !hasFailed {
                        ProgressView()
                    }
                }
            }
            .task { @MainActor in
                url = makePDF()
                hasFailed = url == nil
            }
            .alert(T("sheet.failed"), isPresented: $hasFailed) {
                Button(T("common.close"), role: .cancel) { dismiss() }
            }
        }
        // Gleicher Untergrund wie die übrigen Fenster der App (Rotstift-D28).
        .presentationBackground(Color.ground)
    }

    /// Verkleinerung, mit der ein A4-Blatt die verfügbare Breite bis auf 16 pt Rand je Seite füllt (nie vergrößert).
    static func scale(forWidth width: CGFloat) -> CGFloat {
        guard width > 0 else { return 1 }
        return min(1, max(0.1, (width - 32) / CorrectionSheet.pageWidth))
    }
}
