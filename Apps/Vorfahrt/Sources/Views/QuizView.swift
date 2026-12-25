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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if revealed, question.scene == nil, let sign = question.sign {
                // Nach dem Prüfen: Schild klein neben der Frage, damit Bild, Urteil und Antworten zusammen zu sehen sind.
                HStack(alignment: .center, spacing: 16) {
                    SignView(number: sign, size: 72)
                    title
                }
            } else {
                QuestionFigure(question: question, small: revealed || typeSize.isAccessibilitySize)
                title
            }
            if revealed { verdict } else {
                Text(question.isNumber ? T("quiz.enterNumber") : T("quiz.tapAll"))
                    .font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            if question.isNumber { numberField } else { answers }
        }
    }

    /// Der Fragetext wächst nur bis etwa 30 pt, sonst passt bei größter Schrift keine Antwort mehr auf den Bildschirm.
    private var title: some View {
        Text(question.text)
            .font(AppFont.head(revealed ? 20 : 24, relativeTo: .title2)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityAddTraits(.isHeader)
    }

    private var isRight: Bool {
        question.isNumber ? question.isCorrect(number: Self.parse(number)) : question.isCorrect(selected: selected)
    }

    private var verdict: some View {
        Label(isRight ? T("quiz.right") : T("quiz.wrong"), systemImage: isRight ? "checkmark" : "xmark")
            .font(AppFont.head(20, relativeTo: .title3)).foregroundStyle(isRight ? Palette.ok : Palette.bad)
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
                    AnswerRow(text: a.text, chosen: on, correct: revealed ? a.correct : nil, why: revealed ? a.why : nil)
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
    /// Niedriger: nach dem Prüfen und bei sehr großer Schrift.
    var small = false
    var body: some View {
        if let scene = question.scene {
            JunctionView(scene: scene, height: small ? 160 : 210)
                .overlay(alignment: .topTrailing) {
                    if let sign = question.sign { SignView(number: sign, size: small ? 44 : 58).padding(12) }
                }
        } else if let sign = question.sign {
            SignView(number: sign, size: small ? 92 : 128)
                .frame(maxWidth: .infinity).padding(.vertical, small ? 14 : 22)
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
    /// Ein Satz Begründung, erst nach dem Prüfen.
    var why: String?
    var showsNote = true

    private var tone: Color? {
        guard let correct else { return nil }
        return correct ? Palette.ok : chosen ? Palette.bad : nil
    }

    /// Was nach dem Prüfen unter der Antwort steht: die eigene Wahl oder die übersehene richtige Antwort.
    private var note: String? {
        guard let correct, showsNote else { return nil }
        return chosen ? T("quiz.yours") : correct ? T("quiz.missed") : nil
    }

    /// Falsch und nicht gewählt: tritt zurück, hier war nichts zu tun.
    private var quiet: Bool { correct == false && !chosen }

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
                Text(text).font(AppFont.text(17)).foregroundStyle(quiet ? Palette.muted : Palette.ink)
                if let note { Text(note).font(AppFont.smallBold).foregroundStyle(tone ?? Palette.muted) }
                if let why { Text(why).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted) }
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16).padding(.vertical, 13)
        .frame(minHeight: 60)
        // Etwas unter der größten Stufe: Drei Antworten sollen noch als Auswahl zu erkennen sein.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Radius.card).stroke(tone ?? (chosen ? Palette.accent : .clear), lineWidth: 2))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(correct == nil ? "" : (correct == true ? T("result.solution") : chosen ? T("quiz.wrong") : ""))
    }
}

/// Kopf einer Frage: Schließen, Nummer mit Thema und Punkten, rechts eine Aktion, darunter der Straßenstreifen.
struct QuestionHeader<Trailing: View>: View {
    let index: Int
    let total: Int
    let detail: String
    var detailColor = Palette.muted
    /// Schon beantwortete Fragen (gelbe Markierungen).
    let done: Int
    let closeLabel: String
    let onClose: () -> Void
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 8) {
                IconButton(symbol: "xmark", label: closeLabel, action: onClose)
                Spacer(minLength: 4)
                VStack(spacing: 1) {
                    Text("\(index + 1) / \(total)").font(AppFont.bodyBold).foregroundStyle(Palette.ink)
                        .accessibilityLabel(T("exam.question", index + 1, total))
                    Text(detail).font(AppFont.small).foregroundStyle(detailColor).lineLimit(1).minimumScaleFactor(0.6)
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                Spacer(minLength: 4)
                trailing()
            }
            RoadStrip(total: total, done: done).padding(.horizontal, 12)
        }
        .padding(.horizontal, 12).padding(.top, 4)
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
    @State private var index = 0
    @State private var selected: Set<Int> = []
    @State private var numberText = ""
    @State private var checked = false
    @State private var wrong: [Question] = []
    @State private var notice: Notice?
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
                            if checked { feedback(q) }
                        }
                        .padding(.horizontal, 24).padding(.top, 16).padding(.bottom, 28)
                        .id("top")
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .id(q.id)
                    .onChange(of: checked) { _, on in
                        if on { withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo("top", anchor: .top) } }
                    }
                }
                footer(q)
            }
        }
        .asphalt()
        .onAppear(perform: showShot)
        .notice($notice)
    }

    private func header(_ q: Question) -> some View {
        let flagged = store.state(q.id).flagged
        return QuestionHeader(index: index, total: questions.count,
                              detail: T(q.topic.titleKey) + " · \(q.points)\u{00A0}" + T("quiz.points"),
                              done: index + (checked ? 1 : 0), closeLabel: T("quiz.quit.title"), onClose: close) {
            IconButton(symbol: flagged ? "bookmark.fill" : "bookmark", label: flagged ? T("quiz.unflag") : T("quiz.flag")) { store.toggleFlag(q) }
        }
    }

    private func close() {
        // Noch nichts beantwortet: ohne Nachfrage schließen.
        if index == 0, !checked { dismiss(); return }
        notice = Notice(title: T("quiz.quit.title"), text: T("quiz.quit.msg"),
                        actions: [.init(title: T("quiz.quit.yes"), weight: .danger) { dismiss() }])
    }

    /// Unter den Antworten: bei Zahlenfragen der richtige Wert, dann die Regel dahinter mit Fundstelle.
    private func feedback(_ q: Question) -> some View {
        let parts = Self.split(q.explanation)
        return VStack(alignment: .leading, spacing: 6) {
            if q.isNumber, !isRight(q), let n = q.number {
                Text(T("quiz.correctNumber", n.formatted(.number.locale(AppLang.locale)), q.unit ?? ""))
                    .font(AppFont.bodyBold).foregroundStyle(Palette.ink)
            }
            Text(parts.tip).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            if !parts.rest.isEmpty {
                Text(parts.rest).font(AppFont.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func footer(_ q: Question) -> some View {
        LaneButton(title: checked ? (index + 1 == questions.count ? T("quiz.finish") : T("quiz.next")) : T("quiz.check")) { advance(q) }
            .disabled(!hasInput(q))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 24).padding(.vertical, 10)
            .softFooter()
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
            index += 1; selected = []; numberText = ""; checked = false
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
