import SwiftUI
import PhotoCore

/// Fehler-Sammlung über alle Arbeiten, nach Fach gefiltert, dazu ein Übungsblatt als PDF.
/// Alles wird auf dem Gerät erzeugt; das Blatt enthält keine Namen.
struct MistakeCollectionView: View {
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
        let goal = Insights.goals(corrections).first { subject == nil || $0.subject == subject }
        MarginPage {
            if available.count > 1 {
                SubjectCapsules(subjects: available, selection: $subject).padding(.vertical, 10)
            }
        } lined: {
            if let goal { goalCard(goal) }
            sheetPart(isMain: goal == nil || goalPracticed)
            if shown.isEmpty {
                MarginRow(vertical: 12) { Text(T("collection.empty")).sized(17).foregroundStyle(Color.subtleText).wraps() }
            }
            ForEach(shown) { correction in
                if let analysis = correction.analysis { workSection(correction, analysis) }
            }
        }
        .childPage(T("collection.title"))
        .onAppear {
            // Aktuelles Fach übernehmen; Fächer mischen nur auf ausdrückliche Wahl („Alle“).
            guard !didSetSubject else { return }
            didSetSubject = true
            subject = initialSubject ?? (available.count > 1 ? corrections.max(by: { $0.createdAt < $1.createdAt })?.subject : nil)
        }
        .sheet(isPresented: $showSheet) {
            SheetPreview(title: T("collection.sheet.title"),
                         page: SheetPages(pages: PracticeSheet.pages(items: chosen, date: .now))) {
                PracticeSheet.makePDF(items: chosen, date: .now)
            }
        }
    }

    private func goalCard(_ goal: LearningGoal) -> some View {
        LearningGoalCard(goal: goal, onPracticed: { goalPracticed = $0 }) { practiced in
            let button = Button(T("goal.practice")) {
                Haptics.tick()
                subject = goal.subject
                showSheet = true
            }
            if practiced {
                button.buttonStyle(OutlineButtonStyle(minHeight: 46))
            } else {
                button.buttonStyle(InkButtonStyle(compact: true))
            }
        }
    }

    // MARK: Übungsblatt

    private func sheetPart(isMain: Bool) -> some View {
        MarginRow(vertical: 14) {
            VStack(alignment: .leading, spacing: 10) {
                BlockTitle(T("collection.sheet.title"))
                Text(T("collection.sheet.body")).sized(15).foregroundStyle(Color.subtleText).wraps()
                if !sheetItems.isEmpty { picker }
                let make = Button(chosen.count == 1 ? T("collection.sheet.make.one") : T("collection.sheet.make.n", chosen.count)) {
                    Haptics.tick()
                    showSheet = true
                }
                .disabled(chosen.isEmpty)
                if isMain {
                    make.buttonStyle(InkButtonStyle(compact: true))
                } else {
                    make.buttonStyle(OutlineButtonStyle(minHeight: 46))
                }
            }
        }
    }

    private var picker: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { showPicker.toggle() }
            } label: {
                HStack(spacing: 10) {
                    Text(T("collection.pick", chosen.count, sheetItems.count)).sized(17).foregroundStyle(Color.ink).wraps()
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    RowChevron(name: "chevron.down", flipped: showPicker)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if showPicker { ForEach(sheetItems) { pickRow($0) } }
        }
    }

    private func pickRow(_ item: PracticeSheet.Item) -> some View {
        let off = excluded.contains(item.id)
        return Button {
            Haptics.tick()
            if off { excluded.remove(item.id) } else { excluded.insert(item.id) }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: off ? "circle" : "checkmark.circle.fill").sized(17)
                    .foregroundStyle(off ? Color.ringOff : Color.ink)
                Text(item.question).sized(15).foregroundStyle(Color.ink).wraps()
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(off ? [] : .isSelected)
    }

    // MARK: Fehler je Arbeit

    /// Eine Arbeit mit ihren Fehlern: jede als eigene Heftzeile, die Lösung erst auf Tippen.
    private func workSection(_ correction: Correction, _ analysis: CorrectionAnalysis) -> some View {
        let source = HomeView.source(of: correction, analysis)
        let wrong = analysis.isOpenWork ? [] : ThinkFlow.order(analysis.tasks)
        let texts = analysis.shownTextReview?.corrections ?? []
        return VStack(alignment: .leading, spacing: 0) {
            MarginRow(vertical: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    BlockTitle(correction.displayTitle)
                    Text(correction.createdAt.longDay).sized(15).foregroundStyle(Color.subtleText)
                }
            }
            .padding(.top, 14)
            ForEach(wrong, id: \.self) { index in
                MistakeRow(task: analysis.tasks[index], source: source, index: index)
            }
            ForEach(Array(texts.enumerated()), id: \.offset) { _, item in
                MarginRow(.again, vertical: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.original + " → " + item.corrected).sized(17, .semibold).foregroundStyle(Color.ink).wraps()
                        if !item.rule.isEmpty { Text(item.rule).sized(15).foregroundStyle(Color.subtleText).wraps() }
                    }
                }
            }
        }
    }
}

/// Ein gesammelter Fehler: die eigene Heftzeile, darunter auf Wunsch Lösung und Erklärung.
struct MistakeRow: View {
    let task: TaskResult
    let source: SheetSource
    let index: Int
    @State private var open = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let mark = source.mark(for: index) {
                SheetLine(source: source, mark: mark)
                MarginRow(vertical: 10) { answer }
            } else {
                MarginRow(MarginSign.of(task), vertical: 10) {
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(task.question).sized(17, .semibold).foregroundStyle(Color.ink).wraps()
                            if !task.studentAnswer.isEmpty {
                                Text(T("collection.wrote", task.studentAnswer)).sized(15).foregroundStyle(Color.subtleText).wraps()
                            }
                        }
                        answer
                    }
                }
            }
        }
    }

    @ViewBuilder private var answer: some View {
        if open {
            VStack(alignment: .leading, spacing: 4) {
                ParentsOnly()
                if !task.correctAnswer.isEmpty {
                    Text(T("task.right.is", task.correctAnswer)).sized(17, .semibold).foregroundStyle(Color.ink).wraps()
                }
                if !task.explanationChild.isEmpty { Text(task.explanationChild).sized(17).foregroundStyle(Color.ink).wraps() }
            }
        } else {
            Button(T("child.think.reveal")) {
                Haptics.tick()
                withAnimation(.easeOut(duration: 0.2)) { open = true }
            }
            .buttonStyle(QuietButtonStyle())
            .accessibilityLabel(T("child.think.reveal") + ", " + task.question)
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
        return SheetPager.render(pages(items: items, date: date), to: url) ? url : nil
    }

    /// Aufgaben auf A4-Seiten, die Lösungen beginnen immer auf einer eigenen Seite.
    @MainActor
    static func pages(items: [Item], date: Date) -> [AnyView] {
        let tasks = SheetPager.pages(PracticeSheetPage(items: items, date: date).blocks, spacing: 16)
        let solutions = SheetPager.pages(PracticeSolutionsPage(items: items).blocks, spacing: 10)
        return tasks + solutions
    }
}

/// Aufgaben: Frage, Tipp ohne Lösung, Schreiblinien. In Abschnitten, damit nie eine Aufgabe zerschnitten wird.
@MainActor
struct PracticeSheetPage {
    let items: [PracticeSheet.Item]
    let date: Date

    var blocks: [AnyView] {
        var list: [AnyView] = [AnyView(head)]
        for index in items.indices { list.append(AnyView(row(index))) }
        let foot = Text(T("collection.solutions.next")).font(.system(size: 9)).foregroundStyle(Color(white: 0.35))
        list.append(AnyView(foot))
        return list
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("collection.sheet.heading")).font(.system(size: 22, weight: .bold))
            // Namensfeld zum Ausfüllen auf Papier; Margino selbst druckt keinen Namen.
            HStack(alignment: .bottom, spacing: 18) {
                HStack(alignment: .bottom, spacing: 6) {
                    Text(T("collection.sheet.name")).font(.system(size: 11, weight: .semibold))
                    Rectangle().fill(Color.gray.opacity(0.6)).frame(height: 0.6)
                }
                HStack(alignment: .bottom, spacing: 6) {
                    Text(T("collection.sheet.date")).font(.system(size: 11, weight: .semibold))
                    Text(date.local(date: .numeric, time: .omitted)).font(.system(size: 11)).foregroundStyle(Color(white: 0.35))
                }
                .fixedSize()
            }
            Divider()
        }
    }

    private func row(_ index: Int) -> some View {
        let item = items[index]
        return VStack(alignment: .leading, spacing: 5) {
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
}

/// Lösungen, getrennt von den Aufgaben (zum Weglegen oder für Erwachsene).
@MainActor
struct PracticeSolutionsPage {
    let items: [PracticeSheet.Item]

    var blocks: [AnyView] {
        let head = VStack(alignment: .leading, spacing: 10) {
            Text(T("collection.solutions")).font(.system(size: 18, weight: .bold))
            Divider()
        }
        let foot = Text(T("sheet.footer")).font(.system(size: 9)).foregroundStyle(Color(white: 0.35))
        var list: [AnyView] = [AnyView(head)]
        for index in items.indices { list.append(AnyView(row(index))) }
        list.append(AnyView(foot))
        return list
    }

    private func row(_ index: Int) -> some View {
        Text("\(index + 1). \(items[index].answer.isEmpty ? "–" : items[index].answer)").font(.system(size: 11))
            .fixedSize(horizontal: false, vertical: true)
    }
}
