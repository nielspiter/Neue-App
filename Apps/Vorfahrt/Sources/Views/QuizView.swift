import SwiftUI
import PhotoCore

/// Eine Frage: Kreuzung oder Schild randlos oben (nur wenn die Frage eines hat), Text, Antworten oder Zahlenfeld.
/// Vorher die Lage klein, der Fragesatz groß; nach dem Prüfen bleibt die Frage über dem Urteil stehen, bei Kreuzungen folgt darauf die Reihenfolge. Gemeinsam für Übung, Übungsprüfung und Nachlesen.
struct QuestionBody: View {
    let question: Question
    @Binding var selected: Set<Int>
    @Binding var number: String
    /// Nach dem Prüfen.
    var revealed = false
    var focus: FocusState<Bool>.Binding
    /// Antworten, deren Begründung auf- oder zugetippt wurde.
    @State private var toggled: Set<Int> = []
    @Environment(\.dynamicTypeSize) private var typeSize

    private var hasFigure: Bool { question.scene != nil || question.sign != nil }

    @ViewBuilder var body: some View {
        if revealed, let scene = question.scene { solved(scene) } else { plain }
    }

    private var plain: some View {
        VStack(alignment: .leading, spacing: 0) {
            QuestionFigure(question: question, revealed: revealed, large: typeSize.isAccessibilitySize)
            VStack(alignment: .leading, spacing: 0) {
                if revealed { verdict } else { ask }
                if question.isNumber {
                    numberField.padding(.top, 14)
                } else if revealed {
                    solvedAnswers.padding(.top, 6)
                } else {
                    answers.padding(.top, 2)
                }
            }
            .padding(.horizontal, 24).padding(.top, hasFigure ? 16 : revealed ? 4 : 10)
        }
    }

    /// Der Fragetext wächst nur bis etwa 27 pt, sonst passt bei größter Schrift keine Antwort mehr auf den Bildschirm.
    private var ask: some View {
        let parts = QuizView.parts(question.text)
        return VStack(alignment: .leading, spacing: 4) {
            if !parts.lead.isEmpty { Text(parts.lead).font(AppFont.text(15)).foregroundStyle(Palette.muted).padding(.bottom, 6) }
            Text(parts.question).font(AppFont.head(19, relativeTo: .title3)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T(question.isNumber ? "quiz.enterNumber" : "quiz.several", question.points))
                .font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    enum Verdict: String { case right, missed = "wrong", wrongPick }

    /// Drei Urteile: alles richtig, nur etwas übersehen („Nicht ganz.“), etwas Falsches gewählt oder eingetippt („Das stimmt nicht.“).
    static func verdict(_ q: Question, selected: Set<Int>, number: Double?) -> Verdict {
        if q.isNumber { return q.isCorrect(number: number) ? .right : .wrongPick }
        if q.isCorrect(selected: selected) { return .right }
        return selected.contains { q.answers.indices.contains($0) && !q.answers[$0].correct } ? .wrongPick : .missed
    }

    /// Was nach dem Prüfen von der Frage stehen bleibt: der ganze Text, bei Kreuzungen der Fragesatz, denn die Lage zeigt das Bild.
    static func kept(_ q: Question) -> String { q.scene == nil ? q.text : QuizView.parts(q.text).question }

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 6) {
            keptQuestion
            verdictBand(Self.verdict(question, selected: selected, number: Self.parse(number)), tip: Self.tip(question))
        }
    }

    /// Nach dem Prüfen so groß wie davor: Die Frage bleibt das Größte im Text, Urteil und Antworten ordnen sich unter.
    private var keptQuestion: some View {
        Text(Self.kept(question)).font(AppFont.head(19, relativeTo: .title3)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityLabel(question.text)
    }

    /// Der erste Satz der Erklärung steht gleich beim Urteil, nicht erst unter allen Antworten. Unter einem Bild fehlt dafür der Platz:
    /// Dort öffnet ihn „Regel dazu“.
    static func tip(_ q: Question) -> String? {
        guard q.scene == nil, q.sign == nil else { return nil }
        let tip: String = QuizView.split(q.explanation).tip
        return tip.isEmpty ? nil : tip
    }

    /// Ruhiges Band: dasselbe Kästchen wie an den Antworten, das Urteil und, wo Platz ist, der Grund. Farbe tragen nur Zeichen und Wort.
    private func verdictBand(_ result: Verdict, tip: String?) -> some View {
        let state: AnswerRow.Outcome = Self.outcome(result)
        return HStack(alignment: .top, spacing: typeSize.isAccessibilitySize ? 12 : 14) {
            AnswerBox(outcome: state, chosen: true).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            VStack(alignment: .leading, spacing: 1) {
                Text(T("quiz.\(result.rawValue)")).font(AppFont.head(18, relativeTo: .title3)).foregroundStyle(AnswerBox.color(state))
                    .accessibilityAddTraits(.isHeader)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                if let tip { Text(tip).font(AppFont.text(15)).foregroundStyle(Palette.ink) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 1)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 7)
        .background { RoundedRectangle(cornerRadius: Radius.card).fill(Palette.card).padding(.horizontal, -12) }
    }

    static func outcome(_ result: Verdict) -> AnswerRow.Outcome {
        switch result {
        case .right: .right
        case .missed: .missed
        case .wrongPick: .wrong
        }
    }

    // MARK: Auflösung einer Kreuzung

    /// Wie bei den anderen Fragen: erst die Frage, dann ob richtig oder falsch, dann die Lösung („Erst Grau, dann Blau, dann Sie.“),
    /// darunter die Kreuzung mit Nummern und Namen.
    private func solved(_ scene: JunctionScene) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                keptQuestion
                verdictBand(Self.verdict(question, selected: selected, number: nil), tip: nil)
                // Bei großer Schrift darf jedes Wort allein umbrechen, sonst wäre der letzte Teil breiter als die Seite.
                Text(typeSize >= .xxLarge ? JunctionView.orderText(scene, sign: question.sign) : JunctionView.heading(scene, sign: question.sign))
                    .font(AppFont.head(25)).tracking(-0.3)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 24).padding(.bottom, 8)
            QuestionFigure(question: question, revealed: true, large: typeSize.isAccessibilitySize, solved: true)
            Group {
                if let reasons = JunctionView.reasons(question) { carReasons(reasons) } else { solvedAnswers }
            }
            .padding(.horizontal, 24).padding(.top, 10)
        }
    }

    /// Je Auto ein Satz, in der Reihenfolge, in der gefahren wird. Falsch gewählte Antworten stehen darunter.
    private func carReasons(_ reasons: [(car: JunctionView.Car, answer: Int)]) -> some View {
        let wrong: [Int] = selected.sorted().filter { question.answers.indices.contains($0) && !question.answers[$0].correct }
        return VStack(alignment: .leading, spacing: 6) {
            ForEach(reasons, id: \.answer) { item in
                carRow(JunctionView.label(item.car), answer: item.answer)
            }
            ForEach(wrong, id: \.self) { i in carRow(question.answers[i].text, answer: i) }
        }
    }

    private func carRow(_ name: String, answer i: Int) -> some View {
        let answer: Question.Answer = question.answers[i]
        let outcome: AnswerRow.Outcome = AnswerRow.outcome(chosen: selected.contains(i), correct: answer.correct)
        return SolvedRow(title: name, outcome: outcome, why: answer.why, short: true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(SolvedRow.spoken(name, outcome: outcome, why: answer.why))
    }

    // MARK: Auflösung der Antworten

    /// Alles richtig: Diese Begründung bleibt offen stehen, die erste einer richtigen Antwort.
    static func mainReason(_ q: Question, selected: Set<Int>) -> Int? {
        guard q.isCorrect(selected: selected) else { return nil }
        return q.answers.firstIndex { $0.correct && $0.why != nil }
    }

    /// Falsches und Übersehenes ist immer begründet; bei den übrigen öffnet und schließt ein Tipp auf die Antwort.
    static func showsReason(_ i: Int, of q: Question, selected: Set<Int>, toggled: Set<Int>) -> Bool {
        guard q.answers.indices.contains(i) else { return false }
        let outcome: AnswerRow.Outcome = AnswerRow.outcome(chosen: selected.contains(i), correct: q.answers[i].correct)
        if SolvedRow.stands(outcome) { return true }
        return (mainReason(q, selected: selected) == i) != toggled.contains(i)
    }

    /// Gleiche Reihenfolge wie in der Frage. Haarlinien nur zwischen nicht gewählten Zeilen, die getönten Blöcke trennen sich selbst.
    private var solvedAnswers: some View {
        let outcomes: [AnswerRow.Outcome] = question.answers.enumerated().map {
            AnswerRow.outcome(chosen: selected.contains($0.offset), correct: $0.element.correct)
        }
        return VStack(spacing: 0) {
            ForEach(Array(outcomes.enumerated()), id: \.offset) { i, outcome in
                if i > 0 {
                    if SolvedRow.tints(outcome) || SolvedRow.tints(outcomes[i - 1]) {
                        Color.clear.frame(height: 6)
                    } else {
                        StopLine()
                    }
                }
                solvedAnswer(i, outcome)
            }
        }
    }

    @ViewBuilder private func solvedAnswer(_ i: Int, _ outcome: AnswerRow.Outcome) -> some View {
        let answer: Question.Answer = question.answers[i]
        let spoken: String = SolvedRow.spoken(answer.text, outcome: outcome, why: answer.why)
        let traits: AccessibilityTraits = selected.contains(i) ? .isSelected : []
        if SolvedRow.stands(outcome) || answer.why == nil {
            SolvedRow(title: answer.text, outcome: outcome, why: answer.why)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken)
                .accessibilityAddTraits(traits)
        } else {
            let open: Bool = Self.showsReason(i, of: question, selected: selected, toggled: toggled)
            Button {
                Haptic.tap()
                withAnimation(.easeOut(duration: 0.2)) { toggled.formSymmetricDifference([i]) }
            } label: {
                SolvedRow(title: answer.text, outcome: outcome, why: answer.why, open: open, folds: true)
            }
            .buttonStyle(QuietPress())
            // Vorlesehilfen hören die Begründung immer, auch zugeklappt.
            .accessibilityLabel(spoken)
            .accessibilityAddTraits(traits)
        }
    }

    private var answers: some View {
        VStack(spacing: 0) {
            ForEach(Array(question.answers.enumerated()), id: \.offset) { i, a in
                let on = selected.contains(i)
                Button {
                    Haptic.tap()
                    if on { selected.remove(i) } else { selected.insert(i) }
                } label: {
                    AnswerRow(text: a.text, chosen: on, correct: nil)
                }
                .buttonStyle(QuietPress())
                .accessibilityAddTraits(on ? .isSelected : [])
                StopLine()
            }
        }
    }

    private var numberField: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            TextField("0", text: $number)
                .keyboardType(.decimalPad)
                .focused(focus)
                .font(AppFont.number(48)).foregroundStyle(Palette.ink)
                .frame(maxWidth: 180).frame(minHeight: 64)
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.ink).frame(height: 1.5) }
                .disabled(revealed)
            if let unit = question.unit { Text(unit).font(AppFont.text(20)).foregroundStyle(Palette.muted) }
            Spacer(minLength: 0)
        }
    }

    /// Die Zifferntastatur schreibt in manchen Regionen andere Ziffern (٥٠) und ein eigenes Komma; beides zählt wie 50.
    static func parse(_ s: String) -> Double? {
        var plain = ""
        for c in s.trimmingCharacters(in: .whitespaces) {
            if let digit = c.wholeNumberValue, (0...9).contains(digit) { plain += String(digit) }
            else if c == "," || c == "\u{066B}" { plain += "." }
            else { plain.append(c) }
        }
        return Double(plain)
    }
}

/// Kreuzung oder Schild am Mast, randlos über der Frage.
struct QuestionFigure: View {
    let question: Question
    var revealed = false
    /// Sehr große Schrift: niedriger, alle Autos bleiben ganz zu sehen.
    var large = false
    /// Auflösung in der Übung: Kreuzung so groß wie möglich.
    var solved = false

    /// Mit Beschriftung steht oben rechts der Name des blauen Autos; dann rückt das Schild in die freie Ecke unten links.
    private func signCorner(_ scene: JunctionScene) -> Alignment {
        revealed && scene != .left ? .bottomLeading : .topTrailing
    }

    var body: some View {
        if let scene = question.scene {
            JunctionView(scene: scene, sign: question.sign, showsOrder: revealed, size: large ? .large : solved ? .solved : .normal)
                .overlay(alignment: signCorner(scene)) {
                    if let sign = question.sign { SignView(number: sign, size: large ? 48 : 56).padding(12) }
                }
        } else if let sign = question.sign {
            // Vor und nach dem Prüfen gleich groß, damit nichts springt.
            let height: CGFloat = 180, size: CGFloat = 138
            ZStack(alignment: .top) {
                Palette.sky
                Rectangle().fill(Color(hex: 0x9AA3AD)).frame(width: 8, height: height / 2).offset(y: height / 2)
                SignView(number: sign, size: size).padding(.top, (height - size) / 2 - 4)
            }
            .frame(height: height).clipped()
        }
    }
}

/// Eine Antwort mit Kästchen, nur Haarlinien: vor dem Prüfen und beim Nachlesen (die Auflösung zeigt `SolvedRow`). Nach dem Prüfen gibt es vier Zustände, jeder mit einem Wort:
/// richtig gewählt (grün gefüllt, Haken), übersehen (gelbbrauner Rahmen mit Ausrufezeichen, denn es war nicht angekreuzt), falsch gewählt
/// (rot gefüllt, Kreuz), sonst zurückhaltend. Zeichen, Wort und Farbe sind auf jedem Schirm dieselben.
struct AnswerRow: View {
    enum Outcome: Equatable { case right, missed, wrong, neutral }

    let text: String
    let chosen: Bool
    /// nil = noch nicht geprüft.
    let correct: Bool?
    /// Ein Satz Begründung, erst nach dem Prüfen.
    var why: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    static func outcome(chosen: Bool, correct: Bool) -> Outcome {
        correct ? (chosen ? .right : .missed) : (chosen ? .wrong : .neutral)
    }

    private var outcome: Outcome? { correct.map { Self.outcome(chosen: chosen, correct: $0) } }

    private var note: String? { Self.word(outcome) }

    static func word(_ outcome: Outcome?) -> String? {
        switch outcome {
        case .right: T("quiz.state.right")
        case .missed: T("quiz.state.missed")
        case .wrong: T("quiz.state.wrong")
        case .neutral, nil: nil
        }
    }

    /// Vermerk und Begründung in einem Absatz: „Fehlte. Beim Linksabbiegen …“
    private var reason: Text? {
        let because = why.map { Text($0).font(AppFont.text(16)).foregroundColor(Palette.ink) }
        guard let note else { return because }
        let word = Text(note + (because == nil ? "" : ". ")).font(AppFont.text(16, weight: .semibold))
            .foregroundColor(AnswerBox.color(outcome ?? .neutral))
        if let because { return word + because }
        return word
    }

    var body: some View {
        HStack(alignment: outcome == nil ? .center : .top, spacing: big ? 12 : 14) {
            AnswerBox(outcome: outcome, chosen: chosen)
            VStack(alignment: .leading, spacing: 3) {
                Text(big ? Hyphens.soft(text, language: ContentLang.current) : text).font(AppFont.text(17))
                    .foregroundStyle(outcome == .neutral ? Palette.reading : Palette.ink)
                    .accessibilityLabel(text)
                if let reason { reason }
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            .padding(.top, outcome == nil ? 0 : 2)
            Spacer(minLength: 0)
        }
        // Nach dem Prüfen enger: So bleibt auch auf dem kleinen iPhone Platz für die Erklärung darunter.
        .padding(.vertical, outcome == nil ? 11 : 8)
        .frame(minHeight: 56)
        // Gleiche Obergrenze wie die Frage: Sonst wären die Antworten größer als sie und lange Wörter zerbrächen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Eine Antwort in der Auflösung. Richtig gewählt, übersehen und falsch gewählt haben je eigenes Zeichen, Wort und getönten Grund; nicht
/// gewählte falsche Antworten bleiben eine ruhige Zeile. Bei Richtigem und nicht Gewähltem öffnet ein Tipp die Begründung (Pfeil rechts).
struct SolvedRow: View {
    let title: String
    let outcome: AnswerRow.Outcome
    var why: String?
    /// Begründung sichtbar.
    var open = true
    /// Antippbar: zeigt den Pfeil.
    var folds = false
    /// Unter der Kreuzung: Name des Autos und Vermerk in einer Zeile, bei Richtigem gleich mit der kurzen Begründung.
    var short = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Die Begründung steht immer offen da.
    static func stands(_ outcome: AnswerRow.Outcome) -> Bool { outcome == .missed || outcome == .wrong }

    /// Getönter Block mit Wort: alles außer nicht gewählten falschen Antworten.
    static func tints(_ outcome: AnswerRow.Outcome) -> Bool { outcome != .neutral }

    /// Hier zählt, was angekreuzt wurde: „Richtig gewählt“. Beim Nachlesen (`AnswerRow`) heißt es nur „Richtig“.
    static func word(_ outcome: AnswerRow.Outcome) -> String? {
        outcome == .right ? T("quiz.state.rightPick") : AnswerRow.word(outcome)
    }

    static func spoken(_ title: String, outcome: AnswerRow.Outcome, why: String?) -> String {
        let parts: [String?] = [title, word(outcome), why]
        return parts.compactMap { $0 }.joined(separator: ". ")
    }

    private var loud: Bool { Self.tints(outcome) }
    private var color: Color { AnswerBox.color(outcome) }
    private var word: String { Self.word(outcome) ?? "" }
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        HStack(alignment: .top, spacing: big ? 12 : 14) {
            AnswerBox(outcome: outcome, chosen: outcome == .right || outcome == .wrong)
            VStack(alignment: .leading, spacing: 1) {
                if short { shortLines } else { lines }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 2)
            Spacer(minLength: 0)
            if folds { Chevron(symbol: open ? "chevron.up" : "chevron.down").frame(height: 26) }
        }
        .padding(.vertical, 6)
        .frame(minHeight: folds ? 44 : nil)
        .background { if loud { tint } }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .contentShape(Rectangle())
    }

    /// Der Grund ragt etwas in den Seitenrand, damit alle Kästchen und Texte untereinander stehen.
    private var tint: some View {
        RoundedRectangle(cornerRadius: Radius.card).fill(color.opacity(0.1)).padding(.horizontal, -12)
    }

    @ViewBuilder private var lines: some View {
        if loud {
            Text(word).font(AppFont.text(14, weight: .semibold)).foregroundStyle(color)
        }
        Text(big ? Hyphens.soft(title, language: ContentLang.current) : title)
            .font(AppFont.text(16, weight: loud ? .semibold : .regular))
            .foregroundStyle(outcome == .neutral ? Palette.reading : Palette.ink)
        if open, let why { reason(why) }
    }

    /// Richtiges braucht nur eine Zeile: „Grau: Richtig gewählt. Kommt von rechts.“
    @ViewBuilder private var shortLines: some View {
        let name: Text = Text(title + ": ").font(AppFont.text(16, weight: .semibold)).foregroundColor(Palette.ink)
        let state: Text = Text(word).font(AppFont.text(16, weight: .semibold)).foregroundColor(color)
        if outcome == .right, let why {
            let because: Text = Text(". " + why).font(AppFont.text(15)).foregroundColor(Palette.ink)
            name + state + because
        } else {
            name + state
            if let why { reason(why) }
        }
    }

    private func reason(_ why: String) -> some View {
        Text(why).font(AppFont.text(15)).foregroundStyle(Palette.ink)
    }
}

/// Das Kästchen vor einer Antwort.
struct AnswerBox: View {
    let outcome: AnswerRow.Outcome?
    let chosen: Bool
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 26

    var body: some View {
        let s = min(side, 30)
        let shape = RoundedRectangle(cornerRadius: s * 0.3)
        ZStack {
            if let fill { shape.fill(fill) } else { shape.strokeBorder(edge, lineWidth: outcome == .missed ? 2.2 : 1.6) }
            if let symbol = Self.symbol(outcome, chosen: chosen) {
                Image(systemName: symbol).font(.system(size: s * 0.5, weight: .bold))
                    .foregroundStyle(symbolColor)
            }
        }
        .frame(width: s, height: s)
        .opacity(outcome == .neutral ? 0.8 : 1)
        .accessibilityHidden(true)
    }

    private var edge: Color { outcome == .missed ? Palette.warn : Palette.outline }

    private var symbolColor: Color {
        if outcome == .missed { return Palette.warn }
        return Palette.onAccent
    }

    private var fill: Color? {
        switch outcome {
        case .right: Palette.ok
        case .wrong: Palette.bad
        case .missed, .neutral: nil
        case nil: chosen ? Palette.accent : nil
        }
    }

    static func color(_ outcome: AnswerRow.Outcome) -> Color {
        switch outcome {
        case .right: Palette.ok
        case .missed: Palette.warn
        case .wrong: Palette.bad
        case .neutral: Palette.ink
        }
    }

    /// Jeder Zustand hat sein eigenes Zeichen.
    static func symbol(_ outcome: AnswerRow.Outcome?, chosen: Bool) -> String? {
        switch outcome {
        case .right: "checkmark"
        case .missed: "exclamationmark"
        case .wrong: "xmark"
        case .neutral: nil
        case nil: chosen ? "checkmark" : nil
        }
    }
}

/// Kopf einer Frage: oben Schließen, „8 von 15“ und rechts die Aktionen, darunter über die ganze Breite die Straße als Balken,
/// in der Prüfung darunter die Restzeit. Vorlesehilfen lesen „Frage 8 von 15“ und das Thema.
struct QuestionHeader<Trailing: View>: View {
    let index: Int
    let total: Int
    /// Für Vorlesehilfen, z. B. das Thema.
    var spoken = ""
    /// Zeile unter der Straße, nur in der Prüfung (Restzeit).
    var detail: String?
    var detailColor = Palette.muted
    /// Schon beantwortete Fragen (gelber Teil der Straße).
    let done: Int
    let closeLabel: String
    let onClose: () -> Void
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 10) {
                IconButton(symbol: "xmark", label: closeLabel, action: onClose)
                counter
                Spacer(minLength: 0)
                trailing()
            }
            RoadStrip(total: total, done: done).accessibilityHidden(true)
            if let detail {
                Text(detail).font(AppFont.text(15)).foregroundStyle(detailColor)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .padding(.horizontal, 24).padding(.bottom, typeSize.isAccessibilitySize ? 12 : 4)
        // Bei sehr großer Schrift rollt die Seite fast immer: klare Kante statt angeschnittener Zeile im Nichts.
        .overlay(alignment: .bottom) { if typeSize.isAccessibilitySize { StopLine() } }
    }

    private var counter: some View {
        Text(T("quiz.count", index + 1, total)).font(AppFont.text(17, weight: .semibold)).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityLabel(T("exam.question", index + 1, total) + (spoken.isEmpty ? "" : ", " + spoken))
    }
}

/// Übungsrunde: Tagesetappe, Thema, gemerkte Fragen, Fragen zu einem Schild. Nach jeder Antwort Rückmeldung und Erklärung.
struct QuizView: View {
    let questions: [Question]
    /// Schon vor dieser Runde beantwortete Fragen der Etappe: Der Balken zählt überall dieselbe Etappe.
    var offset = 0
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
    /// Die Erklärung beginnt erst unter dem Rand: Dann sagt eine Zeile am Fuß, dass sie folgt.
    @State private var ruleBelow = false
    @State private var sight = RuleSight()
    @FocusState private var typing: Bool

    private var q: Question? {
        questions.indices.contains(index) ? Self.localized(questions[index], in: store.bank) : nil
    }

    /// Dieselbe Frage in der gerade gewählten Sprache; die Reihenfolge der Antworten bleibt, damit die Kreuze stehen bleiben.
    static func localized(_ q: Question, in bank: [Question]) -> Question {
        guard let other = bank.first(where: { $0.id == q.id }) else { return q }
        let origins: [Int] = q.answers.enumerated().map { $1.origin ?? $0 }
        return other.ordered(by: origins)
    }

    var body: some View {
        VStack(spacing: 0) {
            if let q {
                header(q)
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            QuestionBody(question: q, selected: $selected, number: $numberText, revealed: checked, focus: $typing)
                            if checked {
                                // Unter einem Bild ist kein Platz mehr: Dort steht die Regel hinter einem Knopf, statt halb am Fuß zu hängen.
                                Explanation(question: q, showsNumber: !isRight(q), folds: hasFigure(q), tipAbove: QuestionBody.tip(q) != nil, onEnd: { noteRule(end: $0) }) {
                                    Task {
                                        try? await Task.sleep(nanoseconds: 60_000_000)
                                        withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo("rule", anchor: .bottom) }
                                    }
                                }
                                .padding(.horizontal, 24).id("rule")
                            }
                        }
                        .padding(.bottom, 24)
                        .id("top")
                    }
                    .shotScroll()
                    .coordinateSpace(.named(RuleSight.space))
                    .background {
                        GeometryReader { page in
                            let height: CGFloat = page.size.height
                            Color.clear
                                .onAppear { noteRule(page: height) }
                                .onChange(of: height) { _, new in noteRule(page: new) }
                        }
                    }
                    .overlay(alignment: .bottom) { if checked, ruleBelow { ruleHint(proxy) } }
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
        return QuestionHeader(index: offset + index, total: offset + questions.count,
                              spoken: T(q.topic.titleKey),
                              done: offset + index + (checked ? 1 : 0), closeLabel: T("quiz.quit.title"), onClose: close) {
            LanguageSwitch()
            IconButton(symbol: flagged ? "bookmark.fill" : "bookmark", label: flagged ? T("quiz.unflag") : T("quiz.flag")) { store.toggleFlag(q) }
        }
    }

    /// „Regel dazu ↓“ am unteren Rand, solange sie unter einem Bild noch nicht zu sehen ist. Ein Tipp führt hin.
    private func ruleHint(_ proxy: ScrollViewProxy) -> some View {
        Button {
            withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo("rule", anchor: .bottom) }
        } label: {
            HStack(spacing: 8) {
                Text(T("quiz.rule")).font(AppFont.bodyBold).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                Chevron(symbol: "chevron.down")
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Palette.bg)
            .contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .overlay(alignment: .top) { StopLine() }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func noteRule(end: CGFloat? = nil, page: CGFloat? = nil) {
        if let end { sight.end = end }
        if let page { sight.page = page }
        let below: Bool = RuleSight.isBelow(end: sight.end, page: sight.page)
        if below != ruleBelow { ruleBelow = below }
    }

    private func close() {
        // Noch nichts beantwortet: ohne Nachfrage schließen.
        if index == 0, !checked { dismiss(); return }
        notice = Notice(title: T("quiz.quit.title"), text: T("quiz.quit.msg"),
                        actions: [.init(title: T("quiz.quit.yes"), weight: .danger) { dismiss() }])
    }

    private func footer(_ q: Question) -> some View {
        LaneButton(title: checked ? (index + 1 == questions.count ? T("quiz.finish") : T("quiz.next")) : T("quiz.check")) { advance(q) }
            .disabled(!hasInput(q))
            .padding(.horizontal, 24).padding(.vertical, 10)
            .fixedFooter()
    }

    // MARK: Ablauf

    private func hasInput(_ q: Question) -> Bool {
        checked || (q.isNumber ? QuestionBody.parse(numberText) != nil : !selected.isEmpty)
    }

    private func hasFigure(_ q: Question) -> Bool { q.scene != nil || q.sign != nil }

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
            index += 1; selected = []; numberText = ""; checked = false; ruleBelow = false
        } else {
            onFinish(wrong)
        }
    }

    /// Nur für automatische Bildschirmfotos: `-shotFeedback right|missed|wrong` = Rückmeldung, `-shotPick YES` = erste Antwort gewählt.
    /// Es wird nichts gespeichert.
    private func showShot() {
        guard let q else { return }
        if UserDefaults.standard.bool(forKey: "shotPick") { selected = [0] }
        guard let what = UserDefaults.standard.string(forKey: "shotFeedback") else { return }
        let right = q.answers.indices.filter { q.answers[$0].correct }
        switch what {
        case "right": selected = Set(right)
        case "missed": selected = Set(right.prefix(1))
        default: selected = Set(q.answers.indices.filter { !q.answers[$0].correct } + right.suffix(1))
        }
        checked = true
    }

    /// Der eigentliche Fragesatz für eine einzeilige Liste. Ist er zu kurz, um allein verständlich zu sein („Was gilt?“), der ganze Text.
    static func lastSentence(_ text: String) -> String {
        var rest = text
        while case let next = split(rest).rest, !next.isEmpty { rest = next }
        return rest.count >= 24 ? rest : text
    }

    /// Lage („Kreuzung ohne Zeichen …“) und Fragesatz. Ohne eigenen Fragesatz steht alles in der Frage.
    static func parts(_ text: String) -> (lead: String, question: String) {
        let question = lastSentence(text)
        guard question != text, text.hasSuffix(question) else { return ("", text) }
        return (String(text.dropLast(question.count)).trimmingCharacters(in: .whitespacesAndNewlines), question)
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

/// Merkt sich, wo die Erklärung endet und wie hoch der sichtbare Ausschnitt ist. Kein `Observable`: Rollen soll nichts neu zeichnen.
final class RuleSight {
    static let space = "quizPage"
    var end: CGFloat = 0
    var page: CGFloat = 0

    /// Der erste Satz der Erklärung (oder der Knopf dazu) ist noch nicht ganz zu sehen.
    static func isBelow(end: CGFloat, page: CGFloat) -> Bool {
        guard end > 0, page > 0 else { return false }
        return end > page + 1
    }
}

/// Unter den Antworten: bei Zahlenfragen der richtige Wert, dann die Regel dahinter mit Fundstelle. Unter einem Bild steht zuerst nur
/// „Regel dazu“; „Thema nachlesen“ folgt auf die aufgeklappte Regel.
struct Explanation: View {
    let question: Question
    var showsNumber = false
    /// Regel erst nach Antippen zeigen.
    var folds = false
    /// Der erste Satz steht schon beim Urteil (`QuestionBody.tip`): Hier folgt nur der Rest.
    var tipAbove = false
    /// Untere Kante des ersten Satzes oder des Knopfs dazu, im sichtbaren Ausschnitt.
    var onEnd: (CGFloat) -> Void = { _ in }
    var onOpen: () -> Void = {}
    @State private var open = false
    @State private var reading = false

    var body: some View {
        let parts = QuizView.split(question.explanation)
        VStack(alignment: .leading, spacing: 6) {
            if showsNumber, let n = question.number {
                Text(T("quiz.correctNumber", n.formatted(.number.locale(AppLang.locale)), question.unit ?? ""))
                    .font(AppFont.bodyBold).foregroundStyle(Palette.ink)
            }
            if folds, !open {
                // Der Rand der Zeile darf angeschnitten sein, ihr Text nicht.
                ruleLink.background { endProbe.padding(.bottom, 12) }
            } else {
                if !tipAbove {
                    Text(parts.tip).font(AppFont.body).foregroundStyle(Palette.ink).padding(.top, folds ? 10 : 0)
                        .background { endProbe }
                }
                if !parts.rest.isEmpty { Text(parts.rest).font(AppFont.body).foregroundStyle(Palette.ink) }
                readLink
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Steht der Satz schon oben, darf ein Messwert der vorigen Frage keinen Hinweis am Fuß zeigen.
        .onAppear { if tipAbove { onEnd(0) } }
        .sheet(isPresented: $reading) { TopicReader(topic: question.topic) }
    }

    private var endProbe: some View {
        GeometryReader { proxy in
            let end: CGFloat = proxy.frame(in: .named(RuleSight.space)).maxY
            Color.clear
                .onAppear { onEnd(end) }
                .onChange(of: end) { _, new in onEnd(new) }
        }
        .accessibilityHidden(true)
    }

    private var ruleLink: some View { RuleRow(title: T("quiz.rule"), symbol: "book.closed", arrow: "chevron.down") { open = true; onOpen() } }

    /// Erst nach dem Prüfen: Vorher stünde hier oft schon die Antwort, und der Lernstand wäre zu gut.
    private var readLink: some View {
        RuleRow(title: T("quiz.read"), symbol: "book", arrow: "chevron.right") { reading = true }
            .padding(.top, tipAbove ? 0 : 2)
            .accessibilityHint(T(question.topic.titleKey))
    }
}

/// Ganze antippbare Zeile unter der Auflösung: Zeichen, Text, Pfeil. Zeichen und Text stehen unter denen der Antworten.
struct RuleRow: View {
    let title: String
    let symbol: String
    let arrow: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                    .frame(width: 26).accessibilityHidden(true)
                Text(title).font(AppFont.bodyBold).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Chevron(symbol: arrow)
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background { RoundedRectangle(cornerRadius: Radius.card).fill(Palette.card).padding(.horizontal, -12) }
            .contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

/// Eine Frage zum Nachlesen: richtige Antworten und Begründung, ohne neu zu zählen.
struct QuestionReview: View {
    let question: Question
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack { Spacer(); IconButton(symbol: "xmark", label: T("common.close"), action: onClose) }
                    .padding(.horizontal, 24).padding(.vertical, 12)
                QuestionFigure(question: question, revealed: true)
                VStack(alignment: .leading, spacing: 0) {
                    Text(question.text).font(AppFont.head(20, relativeTo: .title3)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                    if let scene = question.scene {
                        Text(JunctionView.orderText(scene, sign: question.sign)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                    }
                    ForEach(Array(question.answers.enumerated()), id: \.offset) { i, a in
                        if i == 0 { StopLine().padding(.top, 14) }
                        // Hier zählt nur, was stimmt: richtige Antworten mit Haken, die anderen zurückhaltend.
                        AnswerRow(text: a.text, chosen: a.correct, correct: a.correct, why: a.why)
                        StopLine()
                    }
                    Explanation(question: question, showsNumber: true).padding(.top, 16)
                }
                .padding(.horizontal, 24).padding(.top, 16).padding(.bottom, 32)
            }
        }
        .asphalt()
        .presentationDragIndicator(.visible)
    }
}

/// Umschalter Deutsch/Englisch im Kopf einer Frage, 44 pt hoch; die gewählte Sprache ist gefüllt. Der Lernstand bleibt, nur die Sprache
/// der Fragen wechselt.
struct LanguageSwitch: View {
    @AppStorage(ContentLang.key) private var content = ""

    var body: some View {
        let english = ContentLang.resolve(choice: content, app: AppLang.current) == "en"
        Button { content = english ? "de" : "en" } label: {
            HStack(spacing: 0) {
                code("DE", on: !english)
                code("EN", on: english)
            }
            .padding(.horizontal, 4).frame(height: 44)
            .background(Palette.card, in: Capsule()).contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityLabel(english ? T("content.switchDE") : T("content.switchEN"))
        .accessibilityValue(english ? T("content.english") : T("content.german"))
    }

    private func code(_ text: String, on: Bool) -> some View {
        Text(verbatim: text).font(AppFont.text(15, weight: .semibold, relativeTo: .footnote))
            .foregroundStyle(on ? Palette.onAccent : Palette.ink)
            .fixedSize()
            .frame(minWidth: 34, minHeight: 36)
            .background { if on { Capsule().fill(Palette.accent) } }
    }
}

/// Runder Knopf im Kopf einer Seite, überall gleich.
struct IconButton: View {
    let symbol: String
    let label: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44).background(Palette.card, in: Circle()).contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
