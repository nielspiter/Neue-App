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
/// Die Lösung steht erst da, wenn das Kind sie gefunden oder selbst nach dem Weg gefragt hat.
struct ThinkPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let task: TaskResult
    let index: Int
    let source: SheetSource
    /// Die nächste Frage: Ihre Heftzeile steht unter dem Erfolg, ihr Buchstabe auf dem Knopf. `nil` = das war die letzte.
    let next: Next?
    let onNext: () -> Void
    @State private var state: ThinkState
    /// Wie weit Gelb und Strich auf der Heftzeile gezeichnet sind; läuft einmal, wenn die Antwort stimmt.
    @State private var solveStep = SolveStep.checked
    @State private var panelVisible = true
    @State private var input = ""
    @FocusState private var focused: Bool

    private let hint: String

    struct Next: Equatable {
        let index: Int
        let number: String
    }

    /// Die Frage nach `position` in der Reihenfolge des Blatts.
    static func next(after position: Int, in order: [Int], tasks: [TaskResult]) -> Next? {
        guard let index = order[safe: position + 1], let task = tasks[safe: index] else { return nil }
        return Next(index: index, number: task.number.trimmingCharacters(in: .whitespaces))
    }

    /// „Prüfen“ ist erst aktiv, wenn etwas im Feld steht.
    static func canCheck(_ input: String) -> Bool {
        !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(task: TaskResult, index: Int, source: SheetSource, next: Next?, onNext: @escaping () -> Void) {
        self.task = task
        self.index = index
        self.source = source
        self.next = next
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
                sheet.padding(.top, Raster.sheetTop)
                if state.isFinished { solution } else { question }
            } foot: {
                buttons
            }
            .onChange(of: focused) { _, on in
                guard on else { return }
                // Auf hohen iPhones passen Heftzeile, Frage, Feld und Knöpfe über die Tastatur. Sonst rollt die Heftzeile weg.
                guard typeSize.isLarge || ThinkPage.isShortScreen else { return }
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(300))
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                        reader.scrollTo(typeSize.isLarge ? "field" : "question", anchor: .top)
                    }
                }
            }
            .task { await openKeyboard() }
            .task {
                guard typeSize.isLarge, UserDefaults.standard.bool(forKey: "shotHint") else { return }
                try? await Task.sleep(for: .milliseconds(700))
                reader.scrollTo("field", anchor: .top)
            }
        }
    }

    /// Tastatur und Seite haben nur auf hohen iPhones zugleich Platz.
    private static var isShortScreen: Bool { UIScreen.main.bounds.height < 800 }

    /// Bei einer Rechnung steht die Schreibmarke gleich im Feld. Nicht bei großer Schrift, auf kleinen iPhones und mit
    /// VoiceOver: Dort käme die Tastatur der Frage in die Quere.
    @MainActor private func openKeyboard() async {
        guard state.hasField, !state.isFinished, !state.hintShown, !typeSize.isLarge, !ThinkPage.isShortScreen,
              !UIAccessibility.isVoiceOverRunning else { return }
        try? await Task.sleep(for: .milliseconds(450))
        guard !Task.isCancelled, !state.isFinished else { return }
        focused = true
    }

    @ViewBuilder private var sheet: some View {
        if let mark = source.mark(for: index) {
            SheetLine(source: source, mark: mark, solved: state.solved, answer: besideAnswer, solveStep: solveStep)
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
                    RemarkLines(task: task)
                }
            }
        }
    }

    private var thinkText: String { task.thinkQuestion.isEmpty ? T("child.think.default") : task.thinkQuestion }

    // MARK: Frage

    private var question: some View {
        MarginRow(vertical: 20) {
            VStack(alignment: .leading, spacing: 0) {
                Text(thinkText.keepingSums).lineSpacing(2).sized(26, .semibold).wraps().id("question")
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
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        return layout {
            Text(task.question.keepingSums).sized(sumSize, .light).lineLimit(1).minimumScaleFactor(0.5)
            TextField("", text: $input)
                .keyboardType(keyboard)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(check)
                .sized(sumSize)
                .padding(.horizontal, 16)
                .frame(minWidth: 120, maxWidth: typeSize.isLarge ? 220 : 134, minHeight: 72)
                .overlay { shape.strokeBorder(Color.ink, lineWidth: 2) }
                .contentShape(Rectangle())
                .onTapGesture { focused = true }
                .accessibilityLabel(T("think.field.a11y", task.question))
        }
    }

    /// Kurze Rechnungen groß wie auf dem Blatt; lange kleiner, damit das Feld daneben passt.
    private var sumSize: CGFloat { task.question.count <= 10 ? 44 : 30 }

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

    @ViewBuilder private var solution: some View {
        VStack(alignment: .leading, spacing: 0) {
            if state.solved {
                found
            } else {
                MarginRow(vertical: 20) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(thinkText.keepingSums).sized(20, .semibold).wraps()
                        if state.hintShown { note(T("practice.hint"), hint) }
                        VStack(alignment: .leading, spacing: 6) {
                            BlockTitle(T("child.way"))
                            ExplanationSteps(explanation: wayText, extras: moreHint) { text in
                                WayPicture(question: task.question, text: text)
                            }
                            Text(T("child.way.doubt")).sized(15).foregroundStyle(Color.subtleText).wraps().padding(.top, 6)
                        }
                        .accessibilityElement(children: .contain)
                    }
                }
            }
            if let next, let mark = source.mark(for: next.index) {
                VStack(alignment: .leading, spacing: 4) {
                    MarginRow(vertical: 0) { Text(T("think.upnext")).sized(15).foregroundStyle(Color.subtleText).wraps() }
                    SheetLine(source: source, mark: mark)
                }
                .padding(.vertical, 12)
                .accessibilityHidden(true)
            }
        }
        .transition(.opacity)
    }

    /// Die richtige Lösung steht im Heft neben der durchgestrichenen, wenn sie dort hinpasst; leer = sie steht darunter.
    private var besideAnswer: String {
        guard let mark = source.mark(for: index) else { return "" }
        let answer = Solved.answer(task)
        return SheetCrop.fits(answer, beside: mark) ? answer : ""
    }

    /// Selbst herausgefunden: ein Satz mit Haken, darunter der Weg als Bild und Text.
    private var found: some View {
        MarginRow(.right, vertical: 22, signOffset: 4) {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("think.found")).sized(26, .bold).wraps().accessibilityAddTraits(.isHeader)
                    if besideAnswer.isEmpty { Text(rightAnswer.keepingSums).sized(26).wraps() }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("think.found") + ", " + rightAnswer)
                .accessibilityAddTraits(.isHeader)
                ExplanationSteps(explanation: wayText, extras: moreHint) { text in
                    WayPicture(question: task.question, text: text, changed: solveStep >= .answered)
                }
            }
        }
        .opacity(panelVisible ? 1 : 0)
    }

    private var rightAnswer: String { SolvedSum(task: task, index: index).spoken }

    /// Der Tipp kommt bei „ausführlicher“ dazu, außer er steht schon da.
    private var moreHint: [String] { state.hintShown ? [] : [hint] }

    private var wayText: String {
        task.explanationChild.isEmpty ? task.solutionText : task.explanationChild
    }

    // MARK: Knöpfe

    /// Hauptknopf und leiser zweiter Weg nebeneinander über der Tastatur; wird es zu breit, untereinander.
    @ViewBuilder private var buttons: some View {
        if let side = state.side {
            if typeSize.isLarge {
                // Beide Knöpfe passen ganz unter das Feld.
                stacked(side).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        mainButton
                        sideButton(side).fixedSize(horizontal: true, vertical: false)
                    }
                    stacked(side)
                }
            }
        } else {
            mainButton
        }
    }

    private func stacked(_ side: ThinkState.Step) -> some View {
        VStack(spacing: 10) {
            mainButton
            sideButton(side)
        }
    }

    private var mainButton: some View {
        Button(title(state.main)) { act(state.main) }.buttonStyle(InkButtonStyle()).disabled(isBlocked(state.main))
    }

    private func sideButton(_ step: ThinkState.Step) -> some View {
        Button(title(step)) { act(step) }.buttonStyle(QuietButtonStyle(wide: true)).disabled(isBlocked(step))
    }

    private func isBlocked(_ step: ThinkState.Step) -> Bool { step == .check && !ThinkPage.canCheck(input) }

    private func title(_ step: ThinkState.Step) -> String {
        switch step {
        case .check: return T("think.check")
        case .hint: return T("child.think.hint")
        case .way: return T("child.think.reveal")
        case .next:
            guard let next else { return T("think.done") }
            return next.number.isEmpty ? T("think.next") : T("think.next.task", next.number)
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
        guard ThinkPage.canCheck(input) else { return }
        guard AnswerCheck.isRight(input, for: task) else {
            Haptics.tick()
            withAnimation(.easeOut(duration: 0.25)) { state.answered(right: false) }
            return
        }
        focused = false
        Haptics.success()
        if !reduceMotion {
            solveStep = .before
            panelVisible = false
        }
        withAnimation(.easeOut(duration: 0.25)) { state.answered(right: true) }
        guard !reduceMotion else { return }
        Task { @MainActor in
            // Erst kommt der Satz, dann wird auf dem Heft aus Gelb der Strich, daneben erscheint die Lösung und die Reihe fällt weg.
            try? await Task.sleep(for: .milliseconds(120))
            withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) { panelVisible = true }
            for moment in SolveStep.timeline {
                try? await Task.sleep(for: .milliseconds(moment.wait))
                solveStep = moment.step
            }
        }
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
                              next: ThinkPage.next(after: position, in: order, tasks: analysis.tasks)) {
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

}

/// Kreuz zum Schließen: das einzige Kreuz der App. In der Kopfleiste zeichnet iOS den runden Grund selbst, genau wie beim
/// Zurück-Pfeil; ein eigener 44er-Rahmen machte daraus ab iOS 26 ein breites Oval.
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.ink)
        }
        .accessibilityLabel(T("common.close"))
    }
}
