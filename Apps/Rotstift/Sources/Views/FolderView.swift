import SwiftUI
import SwiftData
import PhotoCore

/// Mappe: groß, was noch zu klären ist, darunter klein, was geklärt ist. Jede Arbeit ist ihr eigenes Blatt.
struct FolderView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @Query(sort: \Correction.createdAt, order: .reverse) private var corrections: [Correction]
    @State private var learnerFilter: Learner?
    @State private var subjectFilter: Subject?
    @State private var path: [Correction] = []
    /// Arbeit, die gerade gelöscht werden soll (Nachfrage nennt ihren Namen).
    @State private var pendingDelete: Correction?
    let onScan: () -> Void

    private var forLearner: [Correction] {
        guard let learnerFilter = Learner.effectiveFilter(learnerFilter, count: learnerCount) else { return corrections }
        return corrections.filter { $0.learner == learnerFilter }
    }

    private var subjects: [Subject] { SubjectCapsules.order(forLearner.map(\.subject)) }
    /// Fächer zum Auswählen erst, wenn die Mappe groß genug ist, dass man sonst suchen müsste.
    private var filtersSubjects: Bool { forLearner.count > 8 && subjects.count > 1 }

    private var shown: [Correction] {
        guard filtersSubjects, let subjectFilter, subjects.contains(subjectFilter) else { return forLearner }
        return forLearner.filter { $0.subject == subjectFilter }
    }

    var body: some View {
        NavigationStack(path: $path) {
            MarginPage(showsFoot: corrections.isEmpty) {
                PageTitle(T("tab.folder")) { trailing }
            } lined: {
                if corrections.isEmpty { empty } else { shelves }
            } foot: {
                ScanButton(action: onScan)
            }
            .rootPage()
            .navigationDestination(for: Correction.self) { CorrectionDetailView(correction: $0) }
            .alert(T("detail.delete.named", pendingDelete?.displayTitle ?? ""), isPresented: deleteAsked, presenting: pendingDelete) { item in
                // Erinnerung zur gelöschten Arbeit abbestellen (Rotstift-P6).
                Button(T("detail.delete"), role: .destructive) { FollowUp.delete([item], in: context) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { _ in
                Text(T("detail.delete.body"))
            }
            .task {
                // Nur für Bildschirmfotos (`-shotDetail YES`): gleich eine Arbeit öffnen.
                guard ScreenshotSupport.opensDetail, path.isEmpty else { return }
                try? await Task.sleep(for: .milliseconds(500))
                if let work = ScreenshotSupport.detail(from: corrections) { path = [work] }
            }
        }
    }

    @ViewBuilder private var trailing: some View {
        if !corrections.isEmpty {
            HStack(spacing: 14) {
                if learnerCount > 1 { LearnerFilterMenu(selection: $learnerFilter) }
                ScanSideButton(compact: true, action: onScan)
            }
        }
    }

    private var deleteAsked: Binding<Bool> {
        Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } })
    }

    private var empty: some View {
        MarginRow(vertical: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("folder.empty.title")).sized(27, .semibold).wraps()
                Text(T("folder.empty.body")).sized(17).foregroundStyle(Color.subtleText).wraps()
            }
        }
    }

    private var shelves: some View {
        let open = shown.filter { !WorkState($0).isDone }
        let done = shown.filter { WorkState($0).isDone }
        return VStack(alignment: .leading, spacing: 28) {
            if filtersSubjects { SubjectCapsules(subjects: subjects, selection: $subjectFilter) }
            if !open.isEmpty {
                section(T("folder.todo")) {
                    ForEach(open) { work in link(work) { OpenWorkCard(correction: work, showLearner: learnerCount > 1) } }
                }
            }
            if !done.isEmpty {
                section(T("folder.done")) {
                    let columns = Array(repeating: GridItem(.flexible(), spacing: 13, alignment: .top), count: typeSize.isLarge ? 1 : 2)
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 24) {
                        ForEach(done) { work in
                            link(work) { DoneWorkCard(correction: work, showSubject: subjects.count > 1, showLearner: learnerCount > 1) }
                        }
                    }
                }
            }
        }
        .padding(.top, 6)
        .padding(.bottom, 28)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).sized(17, .semibold).foregroundStyle(Color.ink).wraps().accessibilityAddTraits(.isHeader)
            content()
        }
        .padding(.horizontal, Raster.side)
    }

    private func link<Card: View>(_ correction: Correction, @ViewBuilder card: () -> Card) -> some View {
        NavigationLink(value: correction, label: card)
            .buttonStyle(.plain)
            .contextMenu {
                Button(role: .destructive) { pendingDelete = correction } label: {
                    Label(T("detail.delete"), systemImage: "trash")
                }
            }
            .accessibilityAction(named: Text(T("detail.delete"))) { pendingDelete = correction }
    }
}

/// Ob an einer Arbeit noch etwas wartet und wie viel. Eine Frage ist ein Fehler, der noch nicht besprochen ist, oder eine Stelle,
/// die noch niemand sicher gelesen hat.
struct WorkState: Equatable {
    let isDone: Bool
    let mistakes: Int
    let questions: Int
    let isText: Bool

    @MainActor
    init(_ correction: Correction) {
        let analysis = correction.analysis
        isText = analysis?.isOpenWork ?? false
        let open = analysis?.openCount ?? 0
        mistakes = isText ? analysis?.shownTextReview?.corrections.count ?? 0 : ThinkFlow.order(analysis?.tasks ?? []).count
        let understood = correction.understoodAt != nil
        isDone = open == 0 && (understood || mistakes == 0)
        questions = open + (understood ? 0 : mistakes)
    }

    /// „2 Fragen“; in freien Texten „6 Fehler“; geklärt „1 Fehler geklärt“ oder „Alles stimmt!“.
    var line: String {
        if isDone {
            if mistakes == 0 { return T("child.head.all") }
            return mistakes == 1 ? T("folder.cleared.one") : T("folder.cleared", mistakes)
        }
        if isText { return questions == 1 ? T("text.count.one") : T("text.count", questions) }
        return questions == 1 ? T("folder.questions.one") : T("folder.questions", questions)
    }
}

/// Noch zu klären: das eigene Blatt groß, daneben Thema, Tag und wie viele Fragen warten.
private struct OpenWorkCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let correction: Correction
    let showLearner: Bool

    var body: some View {
        let layout = typeSize.isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        layout {
            SheetThumb(correction: correction, size: SheetThumb.large, isSolved: correction.understoodAt != nil)
            VStack(alignment: .leading, spacing: 4) {
                Text(correction.displayTitle.keepingSlashTogether).sized(17, .semibold).foregroundStyle(Color.ink).wraps()
                Text(correction.createdAt.dayWord().capitalizedStart).sized(15).foregroundStyle(Color.subtleText).wraps()
                WorkNotes(correction: correction, showLearner: showLearner)
                HStack(spacing: 8) {
                    MarginGlyph(sign: sign, size: typeSize.isLarge ? 36 : 24).accessibilityHidden(true)
                    Text(WorkState(correction).line).sized(17).foregroundStyle(Color.ink).wraps()
                }
                .padding(.top, 10)
            }
            .multilineTextAlignment(.leading)
            .padding(.top, typeSize.isLarge ? 0 : 6)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Wartet nur noch eine unsichere Lesung, steht deren Zeichen da.
    private var sign: MarginSign { correction.understoodAt != nil ? .open : .again }
}

/// Geklärt: klein, mit durchgestrichenen Fehlern.
private struct DoneWorkCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let correction: Correction
    let showSubject: Bool
    let showLearner: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            SheetThumb(correction: correction, size: typeSize.isLarge ? SheetThumb.large : SheetThumb.small(screen: UIScreen.main.bounds.width), isSolved: true)
                .padding(.bottom, 10)
            Text(correction.displayTitle.keepingSlashTogether).sized(15, .semibold).foregroundStyle(Color.ink).wraps()
            Text(day).sized(13).foregroundStyle(Color.subtleText).wraps()
            WorkNotes(correction: correction, showLearner: showLearner)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: "checkmark").sized(13, .medium)
                Text(WorkState(correction).line).sized(13).wraps()
            }
            .foregroundStyle(Color.ink)
            .padding(.top, 4)
            // In jedem Fach dasselbe: was richtig ist. Im Bild ist die alte Antwort durchgestrichen.
            if let words = RightWords.line(correction.analysis) {
                Text(words).sized(13).foregroundStyle(Color.subtleText).wraps()
            }
        }
        .multilineTextAlignment(.leading)
        // Bei sehr großer Schrift steht nur eine Karte in der Reihe: linksbündig wie die Überschrift.
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Bei mehreren Fächern „Mathe, 30. Oktober“; ohne Thema steht das Fach schon als Titel da.
    private var day: String {
        let word = correction.createdAt.dayWord()
        return showSubject && !correction.topic.isEmpty ? correction.subject.title + ", " + word : word.capitalizedStart
    }
}

/// Die richtigen Lösungen zu den geklärten Fehlern, ganz kurz: „Richtig: liegt, Brief“.
@MainActor
enum RightWords {
    static let maxLength = 14

    /// Das eine Wort, in dem sich Antwort und Lösung unterscheiden; ist die Lösung selbst kurz, sie ganz. Sonst nichts.
    static func word(_ answer: String, right: String) -> String? {
        let old = answer.split(whereSeparator: \.isWhitespace), new = right.split(whereSeparator: \.isWhitespace)
        var found = right
        if new.count > 1 {
            let different = old.count == new.count ? zip(old, new).filter { $0.0 != $0.1 }.map { $0.1 } : []
            guard different.count == 1, let only = different.first else { return nil }
            found = String(only)
        }
        found = found.trimmingCharacters(in: CharacterSet(charactersIn: ".,;:!?").union(.whitespacesAndNewlines))
        return found.isEmpty || found.count > maxLength ? nil : found
    }

    static func list(_ analysis: CorrectionAnalysis) -> [String] {
        if analysis.isOpenWork {
            return (analysis.shownTextReview?.corrections ?? []).compactMap { word($0.original, right: $0.corrected) }
        }
        return ThinkFlow.order(analysis.tasks).compactMap { word(analysis.tasks[$0].studentAnswer, right: analysis.tasks[$0].correctAnswer) }
    }

    /// Höchstens drei; sind es mehr, zeigt das „…“ am Ende.
    static func line(_ analysis: CorrectionAnalysis?) -> String? {
        guard let analysis else { return nil }
        let words = list(analysis)
        guard !words.isEmpty else { return nil }
        return T("folder.right", words.prefix(3).joined(separator: ", ") + (words.count > 3 ? " …" : ""))
    }
}

/// Was nur manche Arbeiten haben: Lernprofil und nicht gewertete Aufgaben.
private struct WorkNotes: View {
    let correction: Correction
    let showLearner: Bool

    var body: some View {
        if showLearner {
            Label(correction.learner.title, systemImage: correction.learner.symbol).sized(13).foregroundStyle(Color.subtleText)
        }
        if correction.excludedTasks > 0 {
            Text(correction.excludedTasks == 1 ? T("excluded.one") : T("excluded.many", correction.excludedTasks))
                .sized(13).foregroundStyle(Color.subtleText).wraps()
        }
    }
}

/// Auswahl des Lernprofils (Tier-Symbole, keine Namen).
struct LearnerFilterMenu: View {
    @Binding var selection: Learner?

    var body: some View {
        Menu {
            Picker(T("learner.filter"), selection: $selection) {
                Text(T("learner.all")).tag(Learner?.none)
                ForEach(Learner.active) { learner in
                    Label(learner.title, systemImage: learner.symbol).tag(Learner?.some(learner))
                }
            }
        } label: {
            Text(selection?.title ?? T("learner.all")).sized(17, .semibold).foregroundStyle(Color.ink).frame(minHeight: 44)
        }
        .accessibilityLabel(T("learner.filter"))
    }
}

