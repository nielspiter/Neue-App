import SwiftUI
import PhotoCore

/// Was auf einer Denkfrage-Seite schon passiert ist und welcher Schritt als Nächstes angeboten wird.
/// Reihenfolge: Denkfrage → Tipp → Lösungsweg. Die Lösung steht nie von selbst da.
struct ThinkState: Equatable {
    enum Step: Equatable { case check, hint, way, next }

    /// Eingabefeld vorhanden (nur bei eindeutig rechenbaren Aufgaben).
    let hasField: Bool
    /// Es gibt einen Tipp, der die Lösung nicht verrät.
    let hasHint: Bool
    var attempts = 0
    var hintShown = false
    var wayShown = false
    /// Selbst herausgefunden.
    var solved = false

    var isFinished: Bool { solved || wayShown }

    /// Hauptknopf.
    var main: Step {
        if isFinished { return .next }
        if hasField { return attempts >= 2 ? .way : .check }
        return hasHint && !hintShown ? .hint : .way
    }

    /// Leiser zweiter Weg darunter; `nil` = keiner.
    var side: Step? {
        guard !isFinished, hasField else { return nil }
        if attempts >= 2 { return .check }
        if hasHint && !hintShown { return .hint }
        // „Lösungsweg ansehen“ erst nach dem Tipp, ohne Tipp nach der ersten eigenen Antwort.
        return hintShown || attempts > 0 ? .way : nil
    }

    /// Eigene Antwort geprüft: richtig → geschafft; falsch oder leer → der Tipp öffnet sich.
    mutating func answered(right: Bool) {
        if right {
            solved = true
        } else {
            attempts += 1
            if hasHint { hintShown = true }
        }
    }
}

/// Kinderansicht: eine Fehleraufgabe je Seite. Eigene Heftzeile, Denkfrage, bei Rechenaufgaben ein Feld für die Antwort.
struct ThinkPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let task: TaskResult
    let index: Int
    let source: SheetSource
    /// Satz ganz oben („4 Aufgaben stimmen schon“); leer = keiner.
    let headline: String
    let isLast: Bool
    let onNext: () -> Void
    @State private var state: ThinkState
    @State private var input = ""
    @FocusState private var focused: Bool

    private let hint: String

    init(task: TaskResult, index: Int, source: SheetSource, headline: String, isLast: Bool, onNext: @escaping () -> Void) {
        self.task = task
        self.index = index
        self.source = source
        self.headline = headline
        self.isLast = isLast
        self.onNext = onNext
        let hint = PracticeSheet.safeHint(task.hintChild, answer: task.correctAnswer)
        self.hint = hint
        var state = ThinkState(hasField: AnswerCheck.expected(for: task) != nil, hasHint: !hint.isEmpty)
        // Nur für Bildschirmfotos: `-shotHint YES` Tipp offen, `-shotSolved YES` selbst herausgefunden.
        if UserDefaults.standard.bool(forKey: "shotHint") || UserDefaults.standard.bool(forKey: "shotSolved") { state.hintShown = state.hasHint }
        if UserDefaults.standard.bool(forKey: "shotSolved") { state.solved = true }
        _state = State(initialValue: state)
    }

    var body: some View {
        ScrollViewReader { reader in
            MarginPage {
                EmptyView()
            } lined: {
                if !headline.isEmpty { topRow }
                sheet
                if state.isFinished { solution } else { question }
            } foot: {
                buttons
            }
            .onChange(of: focused) { _, on in
                guard on else { return }
                // Das Blatt rollt weg, Aufgabe und Feld bleiben über der Tastatur sichtbar.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(300))
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                        reader.scrollTo(typeSize.isLarge ? "field" : "question", anchor: .top)
                    }
                }
            }
            .task {
                guard typeSize.isLarge, UserDefaults.standard.bool(forKey: "shotHint") else { return }
                try? await Task.sleep(for: .milliseconds(700))
                reader.scrollTo("field", anchor: .top)
            }
        }
    }

    private var topRow: some View {
        MarginRow(.right, vertical: 12) { Text(headline).sized(17, .semibold).wraps() }
            .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var sheet: some View {
        if let mark = source.mark(for: index) {
            SheetLine(source: source, mark: mark)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("think.sheet.a11y", task.label, task.question, task.studentAnswer))
        } else {
            MarginRow(MarginSign.of(task)) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.label).sized(15).foregroundStyle(Color.subtleText)
                    Text(task.question.keepingSums).sized(20).wraps()
                    if !task.studentAnswer.isEmpty {
                        Text(T("collection.wrote", task.studentAnswer)).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                }
            }
        }
    }

    private var thinkText: String { task.thinkQuestion.isEmpty ? T("child.think.default") : task.thinkQuestion }

    // MARK: Frage

    private var question: some View {
        MarginRow(vertical: 20) {
            VStack(alignment: .leading, spacing: 0) {
                Text(thinkText.keepingSums).lineSpacing(2).sized(27, .semibold).wraps().id("question")
                    .accessibilityAddTraits(.isHeader)
                if state.hasField { field.padding(.top, 20).id("field") }
                if state.attempts > 0 {
                    Text(state.hintShown ? T("think.notyet") : T("think.notyet.plain"))
                        .sized(17, .semibold).wraps().padding(.top, 14)
                }
                if state.hintShown { note(T("practice.hint"), hint).padding(.top, 20) }
            }
        }
    }

    private var field: some View {
        let layout = typeSize.isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return layout {
            Text(task.question.keepingSums).sized(26).monospacedDigit().wraps()
            TextField("", text: $input)
                .keyboardType(keyboard)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(check)
                .sized(26)
                .monospacedDigit()
                .padding(.horizontal, 16)
                .frame(minWidth: 124, maxWidth: typeSize.isLarge ? 200 : 124, minHeight: 56)
                .overlay { shape.strokeBorder(Color.ink, lineWidth: 1.5) }
                .contentShape(Rectangle())
                .onTapGesture { focused = true }
                .accessibilityLabel(T("think.field.a11y", task.question))
        }
    }

    private var keyboard: UIKeyboardType {
        guard let expected = AnswerCheck.expected(for: task) else { return .default }
        if AnswerCheck.isPlainNumber(expected) { return .numberPad }
        return expected < 0 ? .numbersAndPunctuation : .decimalPad
    }

    private func note(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).sized(15).foregroundStyle(Color.subtleText)
            Text(text.keepingSums).sized(17).wraps()
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Weg

    private var solution: some View {
        VStack(alignment: .leading, spacing: 0) {
            MarginRow(vertical: 18) {
                VStack(alignment: .leading, spacing: 20) {
                    Text(thinkText.keepingSums).sized(20, .semibold).wraps()
                    if state.hintShown { note(T("practice.hint"), hint) }
                }
            }
            if state.solved {
                MarginRow(.right, vertical: 10, signOffset: 4) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text((task.question + " " + task.correctAnswer).keepingSums).sized(26).monospacedDigit().wraps()
                        Text(T("think.found")).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                }
                .accessibilityElement(children: .combine)
            }
            MarginRow(vertical: 16) {
                note(T("child.way"), task.explanationChild.isEmpty ? T("task.right.is", task.correctAnswer) : task.explanationChild)
            }
        }
        .transition(.opacity)
    }

    // MARK: Knöpfe

    private var buttons: some View {
        VStack(spacing: 4) {
            Button(title(state.main)) { act(state.main) }.buttonStyle(InkButtonStyle())
            if let side = state.side {
                Button(title(side)) { act(side) }.buttonStyle(QuietButtonStyle(wide: true))
            }
        }
    }

    private func title(_ step: ThinkState.Step) -> String {
        switch step {
        case .check: return T("think.check")
        case .hint: return T("child.think.hint")
        case .way: return T("child.think.reveal")
        case .next: return isLast ? T("think.done") : T("think.next")
        }
    }

    private func act(_ step: ThinkState.Step) {
        switch step {
        case .check: check()
        case .hint:
            Haptics.tick()
            withAnimation(.easeOut(duration: 0.2)) { state.hintShown = true }
        case .way:
            Haptics.tick()
            focused = false
            withAnimation(.easeOut(duration: 0.25)) { state.wayShown = true }
        case .next:
            Haptics.tap()
            onNext()
        }
    }

    private func check() {
        let right = AnswerCheck.isRight(input, for: task)
        if right {
            focused = false
            Haptics.success()
        } else {
            Haptics.tick()
        }
        withAnimation(.easeOut(duration: 0.25)) { state.answered(right: right) }
    }
}

/// Alle Fehler einer gespeicherten Arbeit nacheinander, als eigenes Fenster („Fehler ansehen“ in der Arbeit, erste Zeile auf Heute).
struct ThinkFlow: View {
    @Environment(\.dismiss) private var dismiss
    let analysis: CorrectionAnalysis
    let source: SheetSource
    /// Alle Seiten gesehen: Der Schritt „Fehler verstehen“ hakt sich ab.
    let onAllSeen: () -> Void
    @State private var position = 0

    /// Aufgaben mit Fehlern in der Reihenfolge des Blatts.
    static func order(_ tasks: [TaskResult]) -> [Int] {
        tasks.indices.filter { !tasks[$0].needsCheck && !tasks[$0].excluded && tasks[$0].verdict != .correct }
    }

    var body: some View {
        let order = ThinkFlow.order(analysis.tasks)
        NavigationStack {
            Group {
                if let index = order[safe: position] {
                    ThinkPage(task: analysis.tasks[index], index: index, source: source,
                              headline: position == 0 ? ThinkFlow.headline(analysis) : "",
                              isLast: position == order.count - 1) {
                        if position < order.count - 1 {
                            withAnimation(.easeInOut(duration: 0.25)) { position += 1 }
                        } else {
                            dismiss()
                        }
                    }
                    .id(position)
                    .transition(.opacity)
                }
            }
            .childPage(T("think.position", position + 1, max(order.count, 1)))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { CloseButton { dismiss() } }
            }
        }
        // Eigenes Fenster über der App: Hier gibt es keine Menüleiste.
        .environment(\.shellBarInset, 0)
        .onAppear { if order.count <= 1 { onAllSeen() } }
        .onChange(of: position) { _, now in
            if now >= order.count - 1 { onAllSeen() }
        }
    }

    /// Was schon stimmt; leer, wenn noch nichts stimmt.
    static func headline(_ analysis: CorrectionAnalysis) -> String {
        analysis.correctCount == 0 ? "" : CorrectionResultView.childHeadline(correct: analysis.correctCount, graded: analysis.gradedCount)
    }
}

/// Kreuz zum Schließen – das einzige Kreuz der App.
struct CloseButton: View {
    /// Runde Fläche, wenn der Knopf nicht in einer Kopfleiste steht (Bezahlseite).
    var filled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.ink)
                .frame(width: 44, height: 44)
                .background { if filled { Circle().fill(Color.surface) } }
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("common.close"))
    }
}
