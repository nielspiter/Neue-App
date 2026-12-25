import SwiftUI
import PhotoCore

/// Eine Frage: Schild oder gezeichnete Kreuzung (nur wenn die Frage eines hat), Text, Antworten oder Zahlenfeld.
/// Gemeinsam für Übung, Übungsprüfung und Nachlesen.
struct QuestionBody: View {
    let question: Question
    @Binding var selected: Set<Int>
    @Binding var number: String
    /// Richtig und falsch einfärben (nach dem Prüfen).
    var revealed = false
    var focus: FocusState<Bool>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            QuestionFigure(question: question)
            Text(question.text)
                .font(AppFont.head(24, relativeTo: .title2)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(question.isNumber ? T("quiz.enterNumber") : T("quiz.tapAll"))
                .font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if question.isNumber { numberField } else { answers }
        }
    }

    private var answers: some View {
        VStack(spacing: 10) {
            ForEach(Array(question.answers.enumerated()), id: \.offset) { i, a in
                let on = selected.contains(i)
                Button {
                    guard !revealed else { return }
                    Haptic.tap()
                    if on { selected.remove(i) } else { selected.insert(i) }
                } label: {
                    AnswerRow(text: a.text, chosen: on, correct: revealed ? a.correct : nil)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    private var numberField: some View {
        HStack(spacing: 12) {
            TextField("0", text: $number)
                .keyboardType(.decimalPad)
                .focused(focus)
                .font(AppFont.head(34)).foregroundStyle(Palette.ink)
                .padding(.horizontal, 16).frame(minHeight: 64)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.small))
                .overlay(RoundedRectangle(cornerRadius: Radius.small).stroke(Palette.outline, lineWidth: 1))
                .disabled(revealed)
            if let unit = question.unit { Text(unit).font(AppFont.head(24)).foregroundStyle(Palette.muted) }
        }
    }

    static func parse(_ s: String) -> Double? {
        Double(s.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces))
    }
}

/// Schild und/oder Kreuzung einer Frage.
struct QuestionFigure: View {
    let question: Question
    var body: some View {
        if let scene = question.scene {
            JunctionView(scene: scene)
                .overlay(alignment: .topTrailing) {
                    if let sign = question.sign { SignView(number: sign, size: 58).padding(12) }
                }
        } else if let sign = question.sign {
            SignView(number: sign, size: 116)
                .frame(maxWidth: .infinity).padding(.vertical, 22)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.card))
        }
    }
}

/// Eine Antwort mit Kästchen. Nach dem Prüfen: richtig = Haken grün, falsch angekreuzt = Kreuz rot (nie nur Farbe).
/// Gefüllt ist nur das Kästchen, das man selbst angekreuzt hat; darunter steht es auch in Worten.
struct AnswerRow: View {
    let text: String
    let chosen: Bool
    /// nil = noch nicht geprüft.
    let correct: Bool?

    private var tone: Color? {
        guard let correct else { return nil }
        return correct ? Palette.ok : chosen ? Palette.bad : nil
    }

    /// Was nach dem Prüfen unter der Antwort steht: die eigene Wahl oder die übersehene richtige Antwort.
    private var note: String? {
        guard let correct else { return nil }
        return chosen ? T("quiz.yours") : correct ? T("quiz.missed") : nil
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 7).fill(chosen ? tone ?? Palette.accent : .clear)
                RoundedRectangle(cornerRadius: 7).stroke(tone ?? (chosen ? Palette.accent : Palette.outline), lineWidth: 1.5)
                if let tone {
                    Image(systemName: tone == Palette.ok ? "checkmark" : "xmark").font(.system(size: 13, weight: .bold)).foregroundStyle(chosen ? Palette.bg : tone)
                } else if chosen {
                    Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Palette.onAccent)
                }
            }
            .frame(width: 26, height: 26).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(text).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                if let note { Text(note).font(AppFont.small).foregroundStyle(tone ?? Palette.muted) }
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(minHeight: 60)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Radius.card).stroke(tone ?? (chosen ? Palette.accent : .clear), lineWidth: 2))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(correct == nil ? "" : (correct == true ? T("result.solution") : chosen ? T("quiz.wrong") : ""))
    }
}

/// Dünner Fortschritt über den Fragen.
struct ProgressLine: View {
    let part: Double
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.line)
                Capsule().fill(Palette.ink).frame(width: geo.size.width * min(1, max(0, part)))
            }
        }
        .frame(height: 3).accessibilityHidden(true)
    }
}

/// Übungsrunde: Tagesetappe, Thema, gemerkte Fragen, Fragen zu einem Schild. Nach jeder Antwort Rückmeldung und Erklärung.
struct QuizView: View {
    let questions: [Question]
    /// Antworten zählen für den Fortschritt der Tagesetappe (Heute: „noch N Fragen“).
    var countsForLeg = false
    var started = Date.now
    var onFinish: (_ wrong: [Question]) -> Void

    @Environment(LearningStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var index = 0
    @State private var selected: Set<Int> = []
    @State private var numberText = ""
    @State private var checked = false
    @State private var wrong: [Question] = []
    @State private var confirmQuit = false
    @State private var showFull = false
    @FocusState private var typing: Bool

    private var q: Question? { questions.indices.contains(index) ? questions[index] : nil }

    var body: some View {
        VStack(spacing: 0) {
            if let q {
                header(q)
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            QuestionBody(question: q, selected: $selected, number: $numberText, revealed: checked, focus: $typing)
                            if checked { feedback(q).id("feedback") }
                        }
                        .padding(.horizontal, 24).padding(.top, 20).padding(.bottom, 28)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .id(q.id)
                    .onChange(of: checked) { _, on in
                        if on { withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo("feedback", anchor: .bottom) } }
                    }
                }
                footer(q)
            }
        }
        .asphalt()
        .onAppear(perform: showShot)
        .confirmationDialog(T("quiz.quit.title"), isPresented: $confirmQuit, titleVisibility: .visible) {
            Button(T("quiz.quit.yes"), role: .destructive) { dismiss() }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private func header(_ q: Question) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                IconButton(symbol: "xmark", label: T("quiz.quit.title")) {
                    // Noch nichts beantwortet: ohne Nachfrage schließen.
                    if index == 0, !checked { dismiss() } else { confirmQuit = true }
                }
                Spacer(minLength: 4)
                VStack(spacing: 1) {
                    Text("\(index + 1) / \(questions.count)").font(AppFont.bodyBold).foregroundStyle(Palette.ink)
                        .accessibilityLabel(T("exam.question", index + 1, questions.count))
                    Text(T(q.topic.titleKey)).font(AppFont.small).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.7)
                }
                Spacer(minLength: 4)
                let flagged = store.state(q.id).flagged
                IconButton(symbol: flagged ? "bookmark.fill" : "bookmark", label: flagged ? T("quiz.unflag") : T("quiz.flag")) { store.toggleFlag(q) }
            }
            ProgressLine(part: Double(index + (checked ? 1 : 0)) / Double(max(1, questions.count))).padding(.horizontal, 12)
        }
        .padding(.horizontal, 12).padding(.top, 4)
    }

    private func feedback(_ q: Question) -> some View {
        let right = isRight(q)
        // Kurz-Tipp vor der ausführlichen Erklärung: erster Satz, Rest auf Wunsch.
        let parts = Self.split(q.explanation)
        return VStack(alignment: .leading, spacing: 8) {
            Label(right ? T("quiz.right") : T("quiz.wrong"), systemImage: right ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(AppFont.head(20)).foregroundStyle(right ? Palette.ok : Palette.bad)
            if q.isNumber, !right, let n = q.number {
                Text(T("quiz.correctNumber", n.formatted(.number.locale(AppLang.locale)), q.unit ?? ""))
                    .font(AppFont.bodyBold).foregroundStyle(Palette.ink)
            }
            Text(parts.tip).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            if !parts.rest.isEmpty {
                if showFull {
                    Text(parts.rest).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                } else {
                    UnderlineButton(title: T("quiz.more")) { showFull = true }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 6)
    }

    private func footer(_ q: Question) -> some View {
        // Sehr große Schrift: Punkte über den Knopf, damit „Prüfen“ in eine Zeile passt.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 16))
        return layout {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(q.points)").font(AppFont.head(22)).foregroundStyle(Palette.ink)
                Text(T("quiz.points")).font(AppFont.small).foregroundStyle(Palette.muted)
            }
            .accessibilityElement(children: .combine)
            LaneButton(title: checked ? (index + 1 == questions.count ? T("quiz.finish") : T("quiz.next")) : T("quiz.check")) { advance(q) }
                .disabled(!hasInput(q))
        }
        .padding(.horizontal, 24).padding(.vertical, 10)
        .background(Palette.bg)
        .overlay(alignment: .top) { StopLine() }
    }

    // MARK: Ablauf

    private func hasInput(_ q: Question) -> Bool {
        checked || (q.isNumber ? QuestionBody.parse(numberText) != nil : !selected.isEmpty)
    }

    private func isRight(_ q: Question) -> Bool {
        q.isNumber ? q.isCorrect(number: QuestionBody.parse(numberText)) : q.isCorrect(selected: selected)
    }

    private func advance(_ q: Question) {
        if !checked {
            typing = false
            let right = isRight(q)
            store.record(q, correct: right, leg: countsForLeg, started: started)
            if !right { wrong.append(q) }
            Haptic.result(right)
            checked = true
        } else if index + 1 < questions.count {
            index += 1; selected = []; numberText = ""; checked = false; showFull = false
        } else {
            onFinish(wrong)
        }
    }

    /// Nur für automatische Bildschirmfotos (`-shotFeedback YES`): Rückmeldung nach einer falschen Antwort, ohne etwas zu speichern.
    private func showShot() {
        guard UserDefaults.standard.bool(forKey: "shotFeedback"), let q else { return }
        selected = [q.answers.firstIndex { !$0.correct } ?? 0]
        checked = true
    }

    /// Teilt eine Erklärung in den ersten Satz (Kurz-Tipp) und den Rest.
    static func split(_ text: String) -> (tip: String, rest: String) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        var i = t.startIndex
        while i < t.endIndex {
            let c = t[i]
            let n = t.index(after: i)
            if ".!?".contains(c), n < t.endIndex, t[n] == " " {
                // Abkürzungen wie „z. B.“, „Abs.“, „Nr.“ und Zahlen wie „3.“ sind kein Satzende.
                let word = (t[t.startIndex..<i].split(separator: " ").last.map(String.init) ?? "")
                    .trimmingCharacters(in: .punctuationCharacters)
                let abbreviations: Set<String> = ["Abs", "Nr", "bzw", "ggf", "inkl", "ca", "usw", "Kl", "vgl", "etc", "Art", "Anl"]
                if word.count >= 2, !abbreviations.contains(word), !word.allSatisfy(\.isNumber) {
                    return (String(t[...i]), String(t[n...]).trimmingCharacters(in: .whitespaces))
                }
            }
            i = n
        }
        return (t, "")
    }
}

struct IconButton: View {
    let symbol: String
    let label: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
