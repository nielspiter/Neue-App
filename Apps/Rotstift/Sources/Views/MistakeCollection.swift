import SwiftUI
import PhotoCore

/// Fehler-Sammlung über alle Arbeiten, nach Fach gefiltert, dazu ein Übungsblatt als PDF.
/// Alles wird auf dem Gerät erzeugt; das Blatt enthält keine Namen.
struct MistakeCollectionView: View {
    @Environment(\.theme) private var theme
    let corrections: [Correction]
    /// Fach, mit dem die Sammlung öffnet (z. B. vom Lernziel); sonst das Fach der letzten Arbeit.
    var initialSubject: Subject? = nil
    @State private var subject: Subject?
    @State private var didSetSubject = false
    @State private var showSheet = ScreenshotSupport.open == "sheet"

    private var sheetItems: [PracticeSheet.Item] { PracticeSheet.items(from: shown.prefix(6).compactMap(\.analysis)) }
    /// Abgewählte Aufgaben; neu hinzugekommene sind von selbst ausgewählt.
    @State private var excluded = Set<String>()
    @State private var showPicker = false
    private var chosen: [PracticeSheet.Item] { sheetItems.filter { !excluded.contains($0.id) } }

    /// Gleiche Reihenfolge wie im Lernstand (`Subject.allCases`, Rotstift-D17).
    private var available: [Subject] {
        SubjectCapsules.order(corrections.map(\.subject))
    }

    /// Das Lernziel ist noch nicht geübt: dann ist „Diese Woche üben“ der eine schwarze Hauptknopf und
    /// „Übungsblatt erstellen“ ein Nebenknopf; sonst umgekehrt (Rotstift-D18: genau ein schwarzer Knopf).
    @State private var goalPracticed = false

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
                    SubjectCapsules(subjects: available, selection: $subject)
                }
                let goal = Insights.goals(corrections).first(where: { subject == nil || $0.subject == subject })
                if let goal {
                    LearningGoalCard(goal: goal, onPracticed: { goalPracticed = $0 }) { practiced in
                        let button = Button {
                            Haptics.tick()
                            subject = goal.subject
                            showSheet = true
                        } label: {
                            Label(T("goal.practice"), systemImage: "pencil.and.list.clipboard")
                        }
                        if practiced {
                            button.buttonStyle(OutlineButtonStyle())
                        } else {
                            button.buttonStyle(.primary)
                        }
                    }
                }
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("collection.sheet.title"), systemImage: "doc.on.clipboard")
                            .font(theme.font(.headline, weight: .semibold))
                        Text(T("collection.sheet.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                        if !sheetItems.isEmpty {
                            DisclosureGroup(isExpanded: $showPicker) {
                                VStack(alignment: .leading, spacing: 0) {
                                    ForEach(sheetItems) { item in
                                        Button {
                                            Haptics.tick()
                                            if excluded.contains(item.id) { excluded.remove(item.id) } else { excluded.insert(item.id) }
                                        } label: {
                                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                                Image(systemName: excluded.contains(item.id) ? "circle" : "checkmark.circle.fill")
                                                    .foregroundStyle(excluded.contains(item.id) ? Color.secondary : theme.accent)
                                                Text(item.question).font(.subheadline).foregroundStyle(.primary)
                                                    .multilineTextAlignment(.leading)
                                                    .fixedSize(horizontal: false, vertical: true)
                                                Spacer(minLength: 0)
                                            }
                                            .padding(.vertical, 8)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityAddTraits(excluded.contains(item.id) ? [] : .isSelected)
                                    }
                                }
                                .padding(.top, 4)
                            } label: {
                                Text(T("collection.pick", chosen.count, sheetItems.count)).font(.subheadline.weight(.semibold))
                            }
                        }
                        let makeButton = Button {
                            Haptics.tick()
                            showSheet = true
                        } label: {
                            Label(chosen.count == 1 ? T("collection.sheet.make.one") : T("collection.sheet.make.n", chosen.count),
                                  systemImage: "printer")
                        }
                        .disabled(chosen.isEmpty)
                        if goal != nil && !goalPracticed {
                            makeButton.buttonStyle(OutlineButtonStyle())
                        } else {
                            makeButton.buttonStyle(.primary)
                        }
                    }
                }
                if shown.isEmpty {
                    Text(T("collection.empty")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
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
        .onAppear {
            // Aktuelles Fach übernehmen; Fächer mischen nur auf ausdrückliche Wahl („Alle“).
            guard !didSetSubject else { return }
            didSetSubject = true
            subject = initialSubject ?? (available.count > 1 ? corrections.max(by: { $0.createdAt < $1.createdAt })?.subject : nil)
        }
        // Die Seite hat ihre eigene Aktion (Übungsblatt); der schwebende Foto-Knopf würde nur die Liste verdecken.
        .hidesShellScanButton()
        .sheet(isPresented: $showSheet) {
            SheetPreview(title: T("collection.sheet.title"),
                         page: VStack(spacing: 16) {
                             PracticeSheetPage(items: chosen, date: .now)
                             PracticeSolutionsPage(items: chosen)
                         }) {
                PracticeSheet.makePDF(items: chosen, date: .now)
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
                                Text(T("collection.wrote", task.studentAnswer)).font(.system(.footnote))
                                    .foregroundStyle(Color.coralText)
                            }
                            if !task.correctAnswer.isEmpty {
                                Text(T("collection.right", task.correctAnswer)).font(.system(.footnote))
                                    .foregroundStyle(Color.verdictRight)
                            }
                            if !task.explanationChild.isEmpty {
                                Text(task.explanationChild).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    if let review = analysis.shownTextReview, !review.corrections.isEmpty {
                        if !analysis.mistakes.isEmpty { Divider() }
                        ForEach(Array(review.corrections.enumerated()), id: \.offset) { _, item in
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text(item.original).strikethrough().foregroundStyle(Color.coralText)
                                Image(systemName: "arrow.right").font(.caption).foregroundStyle(Color.subtleText)
                                Text(item.corrected).bold().foregroundStyle(Color.verdictRight)
                                if !item.rule.isEmpty {
                                    Text("· " + item.rule).foregroundStyle(Color.subtleText)
                                }
                            }
                            .font(.system(.footnote))
                        }
                    }
                }
            }
        }
    }
}

/// Übungsblatt: falsche Aufgaben zum Nochmal-Lösen, die Übungen dazu; Lösungen auf einer eigenen Seite.
enum PracticeSheet {
    struct Item: Identifiable, Equatable {
        var question: String
        var hint: String
        var answer: String
        var id: String { question.lowercased().trimmingCharacters(in: .whitespaces) }
    }

    static func hasContent(_ analysis: CorrectionAnalysis) -> Bool {
        !analysis.mistakes.isEmpty || !analysis.practice.isEmpty || !(analysis.shownTextReview?.corrections.isEmpty ?? true)
    }

    /// Höchstens so viele Aufgaben passen gut auf ein Blatt.
    static let maxItems = 10
    /// Tipps nur bei den ersten Aufgaben; danach ohne Hilfe üben.
    static let hintedItems = 3

    /// Alle Aufgaben fürs Blatt, gleiche Aufgaben aus mehreren Arbeiten nur einmal, höchstens zehn.
    static func items(from analyses: [CorrectionAnalysis]) -> [Item] {
        var seen = Set<String>()
        let unique = analyses.flatMap(items(of:)).map { item -> Item in
            var item = item
            item.question = normalized(item.question)
            return item
        }
        .filter { seen.insert($0.id).inserted }
        return Array(unique.prefix(maxItems))
    }

    /// Einheitliche Schreibweise: Rechenaufgaben enden auf „=“, ohne Fragezeichen dahinter.
    static func normalized(_ question: String) -> String {
        var q = question.trimmingCharacters(in: .whitespaces)
        for tail in ["= ?", "=?", "= _", "= ___"] where q.hasSuffix(tail) {
            q = String(q.dropLast(tail.count)).trimmingCharacters(in: .whitespaces) + " ="
        }
        return q
    }

    private static func items(of analysis: CorrectionAnalysis) -> [Item] {
        // Bei freien Texten ist die Schreibaufgabe selbst keine Übung: dort zählen die Textkorrekturen.
        let redo = analysis.isOpenWork ? [] : analysis.mistakes.filter { !$0.question.isEmpty }
            .map { Item(question: $0.question, hint: "", answer: $0.correctAnswer) }
        let review = analysis.shownTextReview
        let text = (review?.corrections ?? []).map { item -> Item in
            // Ganzer Satz statt Wortschnipsel, damit das Kind den Fehler im Zusammenhang findet.
            if let sentence = sentence(containing: item.original, in: review?.originalText ?? "") {
                let fixed = sentence.replacingOccurrences(of: item.original, with: item.corrected)
                return Item(question: T("collection.fix.sentence", sentence), hint: safeHint(item.rule, answer: item.corrected),
                            answer: fixed)
            }
            return Item(question: T("collection.fix", item.original), hint: safeHint(item.rule, answer: item.corrected),
                        answer: item.corrected)
        }
        let practice = analysis.practice.map { Item(question: $0.question, hint: safeHint($0.hint, answer: $0.answer), answer: $0.answer) }
        return redo + text + practice
    }

    /// Der Satz aus dem Text, in dem die Stelle steht (oder nil, wenn sie nicht wörtlich vorkommt).
    static func sentence(containing fragment: String, in text: String) -> String? {
        let fragment = fragment.trimmingCharacters(in: .whitespaces)
        guard !fragment.isEmpty, !text.isEmpty else { return nil }
        var found: String?
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { sub, _, _, stop in
            if let sub, sub.contains(fragment) {
                found = sub.trimmingCharacters(in: .whitespacesAndNewlines)
                stop = true
            }
        }
        guard let found, found.count <= 220 else { return nil }
        return found
    }

    /// Ein Tipp darf die Lösung nicht verraten; sonst fällt er weg.
    static func safeHint(_ hint: String, answer: String) -> String {
        let a = answer.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !a.isEmpty else { return hint }
        let h = hint.lowercased()
        let words = h.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
        let leaks = a.contains(where: { !$0.isLetter && !$0.isNumber }) ? h.contains(a) : words.contains(a)
        return leaks ? "" : hint
    }

    @MainActor
    static func makePDF(items: [Item], date: Date) -> URL? {
        let name = T("collection.filename", date.formatted(.iso8601.year().month().day()))
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name).pdf")
        let pages: [AnyView] = [AnyView(PracticeSheetPage(items: items, date: date)),
                                AnyView(PracticeSolutionsPage(items: items))]
        return renderPages(pages, to: url) ? url : nil
    }

    /// Mehrere Seiten in ein PDF, jede Seite so hoch wie ihr Inhalt.
    @MainActor
    static func renderPages(_ pages: [AnyView], to url: URL) -> Bool {
        var first = CGRect(x: 0, y: 0, width: CorrectionSheet.pageWidth, height: 842)
        guard let pdf = CGContext(url as CFURL, mediaBox: &first, nil) else { return false }
        for page in pages {
            let renderer = ImageRenderer(content: page.frame(width: CorrectionSheet.pageWidth))
            renderer.proposedSize = ProposedViewSize(width: CorrectionSheet.pageWidth, height: nil)
            renderer.render { size, draw in
                let box = CGRect(origin: .zero, size: CGSize(width: size.width, height: max(size.height, 842)))
                let data = withUnsafeBytes(of: box) { Data($0) }
                pdf.beginPDFPage([kCGPDFContextMediaBox as String: data] as CFDictionary)
                // Inhalt oben auf der Seite beginnen lassen.
                pdf.translateBy(x: 0, y: box.height - size.height)
                draw(pdf)
                pdf.endPDFPage()
            }
        }
        pdf.closePDF()
        return true
    }
}

/// Aufgabenseite: Frage, Tipp ohne Lösung, Schreiblinien.
struct PracticeSheetPage: View {
    let items: [PracticeSheet.Item]
    let date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("collection.sheet.heading")).font(.system(size: 22, weight: .bold))
            // Namensfeld zum Ausfüllen auf Papier; Rotstift selbst druckt keinen Namen.
            HStack(alignment: .bottom, spacing: 18) {
                HStack(alignment: .bottom, spacing: 6) {
                    Text(T("collection.sheet.name")).font(.system(size: 11, weight: .semibold))
                    Rectangle().fill(Color.gray.opacity(0.6)).frame(height: 0.6)
                }
                HStack(alignment: .bottom, spacing: 6) {
                    Text(T("collection.sheet.date")).font(.system(size: 11, weight: .semibold))
                    Text(date.formatted(date: .numeric, time: .omitted)).font(.system(size: 11)).foregroundStyle(Color(white: 0.35))
                }
                .fixedSize()
            }
            Divider()
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(index + 1). \(item.question)").font(.system(size: 12, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    if !item.hint.isEmpty && index < PracticeSheet.hintedItems {
                        Text(T("collection.hint", item.hint)).font(.system(size: 10)).foregroundStyle(Color(white: 0.35))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(0..<2, id: \.self) { _ in
                        Rectangle().fill(Color.gray.opacity(0.45)).frame(height: 0.6).padding(.top, 24)
                    }
                }
            }
            Text(T("collection.solutions.next")).font(.system(size: 9)).foregroundStyle(Color(white: 0.35)).padding(.top, 8)
        }
        .foregroundStyle(.black)
        .padding(40)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}

/// Lösungsseite, getrennt von den Aufgaben (zum Abschneiden oder für Erwachsene).
struct PracticeSolutionsPage: View {
    let items: [PracticeSheet.Item]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("collection.solutions")).font(.system(size: 18, weight: .bold))
            Divider()
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                Text("\(index + 1). \(item.answer.isEmpty ? "–" : item.answer)").font(.system(size: 11))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("sheet.footer")).font(.system(size: 8)).foregroundStyle(Color(white: 0.35)).padding(.top, 8)
        }
        .foregroundStyle(.black)
        .padding(40)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}
