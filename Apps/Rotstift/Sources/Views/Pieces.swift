import SwiftUI
import PhotoCore

/// Für wen die Auswertung gezeigt wird. Die Lösung steht nur in der Elternansicht von selbst da.
enum Audience: String, CaseIterable {
    case adult, child
    var title: String { T("audience.\(rawValue)") }
}

/// Umschalter „Eltern / Kind“ rechts oben.
struct AudienceMenu: View {
    @Binding var audience: Audience

    var body: some View {
        Menu {
            Picker(T("audience.label"), selection: $audience) {
                ForEach(Audience.allCases, id: \.self) { Text($0.title).tag($0) }
            }
        } label: {
            HStack(spacing: 4) {
                Text(audience.title).font(.system(size: 16, weight: .semibold))
                Image(systemName: "chevron.down").font(.system(size: 11, weight: .bold))
            }
            .foregroundStyle(Color.ink)
        }
        .accessibilityLabel(T("audience.label") + ": " + audience.title)
    }
}

/// Fächer als waagrecht rollende Kapseln statt Segmentschalter: jedes Fach ganz lesbar, feste Reihenfolge
/// (`Subject.allCases`), wächst mit der Schriftgröße. Gewählt in Tinte, sonst feiner Rand.
struct SubjectCapsules: View {
    let subjects: [Subject]
    @Binding var selection: Subject?

    /// Feste Reihenfolge wie `Subject.allCases`, jedes Fach einmal – egal in welcher Reihenfolge die Fächer ankommen.
    static func order<S: Sequence>(_ subjects: S) -> [Subject] where S.Element == Subject {
        let present = Set(subjects)
        return Subject.allCases.filter { present.contains($0) }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                capsule(T("collection.all"), value: nil)
                ForEach(SubjectCapsules.order(subjects), id: \.self) { subject in
                    capsule(subject.title, value: subject)
                }
            }
            .padding(.horizontal, Raster.side)
        }
    }

    private func capsule(_ title: String, value: Subject?) -> some View {
        let selected = selection == value
        return Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) { selection = value }
        } label: {
            Text(title)
                .sized(15, .semibold)
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(selected ? Color.onInk : Color.ink)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(Capsule().fill(selected ? Color.ink : Color.clear))
                .overlay(Capsule().strokeBorder(selected ? Color.clear : Color.hairline, lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

extension String {
    /// Themen wie „Plus/Minus“ nicht nach dem Schrägstrich umbrechen (Rotstift-D22): Wortverbinder U+2060 dahinter.
    var keepingSlashTogether: String {
        replacingOccurrences(of: "/", with: "/\u{2060}")
    }

    /// Rechnungen nicht am Zeilenende zerreißen („7 · / 8 weniger“): geschützte Leerzeichen um das Rechenzeichen, „=“ bleibt
    /// beim Ergebnis.
    var keepingSums: String {
        replacingOccurrences(of: "(?<=[0-9]) ([·×∙⋅:÷+−–-]) (?=[0-9])", with: "\u{00A0}$1\u{00A0}", options: .regularExpression)
            .replacingOccurrences(of: "= (?=[0-9])", with: "=\u{00A0}", options: .regularExpression)
            .replacingOccurrences(of: " =$", with: "\u{00A0}=", options: .regularExpression)
    }

    /// Weiche Trennstellen in langen Wörtern, nach den Regeln der gewählten Sprache; sichtbar nur, wo wirklich getrennt wird.
    var softHyphenated: String {
        let locale = Locale(identifier: AppSprache.code) as CFLocale
        guard CFStringIsHyphenationAvailableForLocale(locale) else { return self }
        return split(separator: " ", omittingEmptySubsequences: false).map { part -> String in
            let word = String(part)
            guard word.count >= 10 else { return word }
            let result = NSMutableString(string: word)
            let length = result.length
            var index = length
            while index > 0 {
                let found = CFStringGetHyphenationLocationBeforeIndex(word as CFString, index, CFRange(location: 0, length: length), 0, locale, nil)
                guard found > 0, found < index else { break }
                if found >= 3 && length - found >= 3 { result.insert("\u{00AD}", at: found) }
                index = found
            }
            return result as String
        }
        .joined(separator: " ")
    }

    /// „12. November“ bleibt am Zeilenende zusammen.
    var unbroken: String { replacingOccurrences(of: " ", with: "\u{00A0}") }

    /// Aufgabe ohne das „=“ am Ende („7 · 8“).
    var withoutEquals: String {
        let text = trimmingCharacters(in: .whitespacesAndNewlines)
        return text.hasSuffix("=") ? String(text.dropLast()).trimmingCharacters(in: .whitespaces) : text
    }
}

/// Angaben mit Trennpunkt. Passt nicht alles in eine Zeile, wechselt die letzte Angabe ganz in die nächste; ein Punkt
/// steht nie allein am Zeilenende.
struct DotLine: View {
    let parts: [String]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Text(parts.joined(separator: " · ")).lineLimit(1)
            VStack(alignment: .leading, spacing: 2) {
                Text(parts.dropLast().joined(separator: " · ")).lineLimit(1)
                Text(parts.last ?? "").lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 2) {
                ForEach(parts.indices, id: \.self) { Text(parts[$0]).fixedSize(horizontal: false, vertical: true) }
            }
        }
        .multilineTextAlignment(.leading)
        .accessibilityElement(children: .combine)
    }
}

/// „0 von 1 Punkt“, „2,5 von 4 Punkten“.
func pointsText(_ awarded: Double, _ maximum: Double) -> String {
    T(maximum == 1 ? "task.points.one" : "task.points", awarded.points, maximum.points)
}

extension TaskResult {
    /// „Teilweise (1 von 2 Punkten)“.
    var partlyTitle: String { T("task.decide.partly", pointsText(pointsAwarded, pointsMax)) }
}

/// Vermerke zur gelesenen Antwort („So gelesen, von Hand als falsch gewertet.“), klein unter der Antwort.
struct RemarkLines: View {
    let task: TaskResult

    var body: some View {
        ForEach(task.remarks, id: \.self) { Text($0).sized(15).foregroundStyle(Color.subtleText).wraps() }
    }
}

/// Eine Aufgabe in der Elternansicht: eigene Heftzeile, Lösung („Nur für Eltern“), Punkte und Hinweis.
/// Aufgeklappt mit Abschrift, Fehlerart, Herkunft der Bewertung und den Reglern für die Punkte.
struct TaskCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var task: TaskResult
    /// Ändern auch der Höchstpunkte (wenn sie nicht auf dem Blatt standen).
    var maxEditable = false
    /// Aus bei Aufsätzen und freien Texten: dort gibt es Hinweise statt Punkte.
    var showsPoints = true
    /// Foto und Stellen, damit die Aufgabe ihre eigene Heftzeile zeigt; leer = getippte Aufgabe.
    var source = SheetSource()
    var index = 0
    var fitting: [PhotoMark]?
    /// Die Fragen sind besprochen: Fehler sind durchgestrichen statt gelb.
    var isSolved = false
    /// Steigt, wenn diese Aufgabe von außen geöffnet werden soll (Tippen auf ihre Zeile auf dem Foto); 0 = nie.
    var openSignal = 0
    var onChange: (() -> Void)?
    @State private var expanded = UserDefaults.standard.bool(forKey: "shotExpand")

    private var isMistake: Bool { !task.excluded && !task.needsCheck && task.verdict != .correct }
    private var strip: PhotoMark? { isMistake || task.needsCheck ? source.mark(for: index) : nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let strip { SheetLine(source: source, mark: strip, fitting: fitting, solved: isSolved && isMistake).accessibilityHidden(true) }
            MarginRow(strip == nil ? MarginSign.of(task) : nil, vertical: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    Button {
                        withAnimation(.easeOut(duration: 0.22)) { expanded.toggle() }
                    } label: { headline }
                    .buttonStyle(.plain)
                    .accessibilityHint(expanded ? T("a11y.collapse") : T("a11y.expand"))
                    if expanded { details.transition(.opacity) }
                }
            }
        }
        .onChange(of: openSignal) { _, signal in
            guard signal > 0 else { return }
            withAnimation(.easeOut(duration: 0.22)) { expanded = true }
        }
    }

    private var pointsLabel: String {
        if task.excluded { return T("excluded.short") }
        if task.needsCheck { return T("state.notGraded.short") }
        return showsPoints ? pointsText(task.pointsAwarded, task.pointsMax) : ""
    }

    private var title: String {
        if isMistake && !task.correctAnswer.isEmpty { return task.solutionText }
        let answer = task.answerText
        return task.needsCheck ? task.label : [task.question, answer].filter { !$0.isEmpty }.joined(separator: " ")
    }

    private var headline: some View {
        let layout = typeSize.isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        return VStack(alignment: .leading, spacing: 3) {
            if isMistake {
                ParentsOnly()
                if strip == nil { Text(task.label + " · " + task.question).sized(15).foregroundStyle(Color.subtleText).wraps() }
            }
            layout {
                Text(title.keepingSums).sized(17, isMistake ? .semibold : .regular).foregroundStyle(Color.ink).wraps()
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 8) {
                    Text(pointsLabel).sized(15).monospacedDigit().foregroundStyle(Color.subtleText)
                    RowChevron(name: "chevron.down", flipped: expanded)
                }
            }
            RemarkLines(task: task)
            if isMistake && !task.noteAdult.isEmpty {
                Text(task.noteAdult.keepingSums).sized(15).foregroundStyle(Color.subtleText).wraps()
            }
        }
        .multilineTextAlignment(.leading)
        .frame(minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var originText: String {
        if task.confirmed { return T("task.origin.confirmed") }
        let points = maxEditable ? T("task.origin.pointsEstimated") : T("task.origin.pointsPrinted")
        return T(task.needsCheck ? "task.origin.unsure" : "task.origin.ai", points)
    }

    @ViewBuilder private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Getippt, was auf dem Foto steht: so lässt sich die Lesung immer vergleichen.
            line(task.needsCheck ? T("task.answer.read") : T("task.answer"),
                 task.studentAnswer.isEmpty ? task.answerText : task.question + " " + task.studentAnswer)
            if !task.readingNote.isEmpty { line(T("task.reading.title"), task.readingNote) }
            if task.excluded || task.needsCheck {
                Text(task.excluded ? T("task.excluded.body") : task.unreadable ? T("task.unreadable.body")
                     : task.doubt != .none ? task.doubtText : T("open.what"))
                    .sized(15).foregroundStyle(Color.subtleText).wraps()
                decision
            } else {
                if task.errorKind != .none { line(T("task.kind"), task.errorKind.title) }
                if isMistake && !task.explanationChild.isEmpty { explanation }
                // Herkunft der Bewertung: woher Punkte und Urteil stammen und wie sicher sie sind.
                if showsPoints {
                    Text(originText).sized(13).foregroundStyle(Color.subtleText).wraps()
                    editor
                }
            }
        }
    }

    /// Zwei Sätze zum Vorlesen; „einfacher“ und „ausführlicher“ auf Tippen.
    private var explanation: some View {
        let hint = PracticeSheet.safeHint(task.hintChild, answer: task.correctAnswer)
        let advice: String = task.errorKind == .none ? "" : task.errorKind.advice
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("explain.title")).sized(13).foregroundStyle(Color.subtleText).wraps()
            ExplanationSteps(explanation: task.explanationChild, extras: [hint, advice]) { text in
                Text(text.keepingSums).sized(17).wraps()
            }
        }
    }

    /// Punkte selbst festlegen, bei geschätzten auch die Höchstpunkte.
    private var editor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Stepper(value: Binding(get: { task.pointsAwarded }, set: { task.setPoints($0); onChange?() }),
                    in: 0...max(task.pointsMax, 0), step: 0.5) {
                Text(T("task.edit.points", task.pointsAwarded.points)).sized(15, .semibold).monospacedDigit().wraps()
            }
            if maxEditable {
                Stepper(value: Binding(get: { task.pointsMax }, set: {
                    task.pointsMax = max($0, 0.5)
                    task.setPoints(task.pointsAwarded)
                    onChange?()
                }), in: 0.5...50, step: 0.5) {
                    Text(T("task.edit.max", task.pointsMax.points)).sized(15).monospacedDigit().wraps()
                }
            }
        }
    }

    /// Weitere offene oder ausgenommene Stellen: jederzeit doch noch entscheiden.
    private var decision: some View {
        FlowLayout(spacing: 8) {
            Button(T("task.decide.correct")) { decide { $0.decide(correct: true) } }
            Button(T("task.decide.wrong")) { decide { $0.decide(correct: false) } }
            if task.isPartlyOpen { Button(task.partlyTitle) { decide { $0.decidePartly() } } }
            if task.unreadable {
                Button(T("task.decide.exclude")) { decide { $0.exclude() } }
            } else {
                Button(T("task.decide.unreadable")) { decide { $0.markUnreadable() } }
            }
        }
        .buttonStyle(QuietButtonStyle())
    }

    private func decide(_ change: (inout TaskResult) -> Void) {
        Haptics.tick()
        var copy = task
        change(&copy)
        withAnimation(.easeOut(duration: 0.25)) { task = copy }
        onChange?()
    }

    private func line(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).sized(13).foregroundStyle(Color.subtleText)
            Text(value).sized(17).monospacedDigit().wraps()
        }
    }
}

/// Richtige Aufgaben in einer Zeile („b, c, d und f stimmen“), aufklappbar; so steht oben nur, was Aufmerksamkeit braucht.
enum RightTasks {
    /// Entschieden, gewertet und richtig.
    static func isRight(_ task: TaskResult) -> Bool { !task.needsCheck && !task.excluded && task.verdict == .correct }

    static func line(_ tasks: [TaskResult]) -> String {
        let right = tasks.filter(isRight)
        let numbers = right.map { $0.number.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        if right.count == 1 { return numbers.isEmpty ? T("tasks.right.unnamed", 1) : T("tasks.right.one", numbers[0]) }
        guard numbers.count == right.count, right.count <= 12 else { return T("tasks.right.unnamed", right.count) }
        return T("tasks.right.many", list(numbers))
    }

    /// „a und e“, „b, c und d“ in der Sprache der App.
    static func list(_ numbers: [String]) -> String {
        let formatter = ListFormatter()
        formatter.locale = AppSprache.locale
        return formatter.string(from: numbers) ?? numbers.joined(separator: ", ")
    }
}

/// Aufklappbare Zeile mit Haken: was schon stimmt.
struct RightRow<Content: View>: View {
    let title: String
    @Binding var open: Bool
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MarginRow(.right, vertical: 8, signOffset: 11) {
                Button {
                    withAnimation(.easeOut(duration: 0.22)) { open.toggle() }
                } label: {
                    HStack(spacing: 10) {
                        Text(title).sized(17, .semibold).foregroundStyle(Color.ink)
                            .multilineTextAlignment(.leading).wraps()
                            .frame(maxWidth: .infinity, alignment: .leading)
                        RowChevron(name: "chevron.down", flipped: open)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(open ? T("a11y.collapse") : T("a11y.expand"))
            }
            if open { content }
        }
    }
}

/// Statt einer Note: warum (noch) keine Note da ist und was zu tun ist.
struct GradeHoldCard: View {
    let hold: GradeHold
    var onConfirmPoints: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).sized(17, .semibold).wraps()
            Text(message).sized(15).foregroundStyle(Color.subtleText).wraps()
            if hold == .estimatedPoints, let onConfirmPoints {
                Button(T("hold.points.confirm"), action: onConfirmPoints)
                    .buttonStyle(QuietButtonStyle())
                    .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private var title: String {
        switch hold {
        case .openWork: return T("hold.open.title")
        case .needsCheck(let n): return n == 1 ? T("hold.check.title.one") : T("hold.check.title", n)
        case .estimatedPoints: return T("hold.points.title")
        case .nothingGraded: return T("hold.none.title")
        }
    }

    private var message: String {
        switch hold {
        case .openWork: return T("hold.open.body")
        case .needsCheck: return T("hold.check.body")
        case .estimatedPoints: return T("hold.points.body")
        case .nothingGraded: return T("hold.none.body")
        }
    }
}

/// Übungsaufgabe mit Tipp, Lösung auf Wunsch und Haken „geschafft“.
struct PracticeCard: View {
    let index: Int
    let item: PracticeItem
    let isDone: Bool
    var onToggle: (() -> Void)?
    @State private var showHint = false
    @State private var showAnswer = false

    var body: some View {
        MarginRow(isDone ? .right : .label("\(index + 1)", current: false)) {
            VStack(alignment: .leading, spacing: 10) {
                Text(item.question.keepingSums).sized(17, .semibold)
                    .foregroundStyle(isDone ? Color.subtleText : Color.ink).wraps()
                if showHint && !item.hint.isEmpty { Text(item.hint.keepingSums).sized(17).wraps() }
                if showAnswer { Text(T("task.right.is", item.answer)).sized(17).monospacedDigit().wraps() }
                FlowLayout(spacing: 8) {
                    if !item.hint.isEmpty && !showHint {
                        Button(T("child.think.hint")) { withAnimation { showHint = true } }
                    }
                    if !showAnswer {
                        Button(T("practice.answer")) { withAnimation { showAnswer = true } }
                    }
                    if let onToggle {
                        Button(isDone ? T("practice.undo") : T("practice.did")) {
                            Haptics.tick()
                            onToggle()
                        }
                    }
                }
                .buttonStyle(QuietButtonStyle())
            }
        }
    }
}

/// „Kann schon“ mit Haken, „Üben wir noch“ mit Stift.
struct StrengthsCard: View {
    let strengths: [String]
    let focus: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !strengths.isEmpty { row(.right, T("result.strengths"), strengths) }
            if !focus.isEmpty { row(.practise, T("result.focus"), focus) }
        }
    }

    private func row(_ sign: MarginSign, _ title: String, _ items: [String]) -> some View {
        MarginRow(sign, vertical: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).sized(15).foregroundStyle(Color.subtleText)
                ForEach(items, id: \.self) { text in Text(text).sized(17).wraps() }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

extension Double {
    /// Punkte ohne unnötige Nachkommastellen: 2, 1,5.
    var points: String {
        formatted(.number.precision(.fractionLength(0...1)).locale(AppSprache.locale))
    }

    var percentText: String {
        (self / 100).formatted(.percent.precision(.fractionLength(0)).locale(AppSprache.locale))
    }

    /// Mit einer Nachkommastelle, sobald der Wert nicht glatt ist: 66,7 % liegt unter der Grenze 67 %.
    var percentExact: String {
        (self / 100).formatted(.percent.precision(.fractionLength(0...1)).locale(AppSprache.locale))
    }
}

extension Date {
    var shortDay: String { local(.dateTime.day().month(.abbreviated)).unbroken }
    /// „12. November“
    var longDay: String { local(.dateTime.day().month(.wide)).unbroken }
}

/// Sprach- und Textkorrektur: Fehler im Original mit Textmarker, richtige Fassung, bessere Fassung, jede Regel erklärt.
struct TextReviewCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let review: TextReview
    /// Fürs Kind: erst die gelben Stellen mit Fehlerart und Regel, die Verbesserung je Stelle auf Tippen. Die ganzen Fassungen
    /// stehen nur in der Elternansicht.
    var forChild = false
    /// Nur die einzelnen Fehler, ohne den ganzen Text (Fehlersammlung: Der Text steht dort schon als Foto).
    var onlyMistakes = false
    @State private var copied: String?
    /// Stellen (Nummern in `corrections`), deren Verbesserung das Kind sehen wollte.
    @State private var revealed = Set<Int>()

    private func showsFix(_ index: Int) -> Bool { !forChild || revealed.contains(index) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !onlyMistakes {
                MarginRow {
                    VStack(alignment: .leading, spacing: 10) {
                        BlockTitle(T("text.title"))
                        Text(marked).lineSpacing(6).textSelection(.enabled).sized(17).wraps()
                    }
                }
            }
            ForEach(Array(review.corrections.enumerated()), id: \.offset) { index, correction in
                row(correction, index: index)
            }
            if !onlyMistakes {
                ForEach(versions.indices, id: \.self) { version(title: versions[$0].title, text: versions[$0].text) }
                if !feedback.isEmpty { MarginRow { Text(feedback).sized(17).wraps() } }
                // Ehrlich: Bei Handschrift kann die KI beim Lesen einzelne Fehler „glätten“ und übersehen.
                MarginRow { Text(T("text.limit")).sized(13).foregroundStyle(Color.subtleText).wraps() }
            }
        }
    }

    /// Ganze berichtigte und bessere Fassung; fürs Kind keine.
    var versions: [(title: String, text: String)] {
        guard !forChild else { return [] }
        var list: [(title: String, text: String)] = []
        if !review.correctedText.isEmpty { list.append((title: T("text.corrected"), text: review.correctedText)) }
        if !review.improvedText.isEmpty && review.improvedText != review.correctedText {
            list.append((title: T("text.improved"), text: review.improvedText))
        }
        return list
    }

    /// Satz zum Stand; fürs Kind nur, wenn er keine Verbesserung verrät.
    var feedback: String { forChild ? review.childSafe([review.levelFeedback]).first ?? "" : review.levelFeedback }

    /// „Zeitform · simple past“; fürs Kind ohne eine Regel, in der die Lösung steht.
    func hint(_ correction: TextCorrection, index: Int) -> String {
        let rule = showsFix(index) ? correction.rule : review.childSafe([correction.rule]).first ?? ""
        return correction.errorKind.title + (rule.isEmpty ? "" : " · " + rule)
    }

    /// Gelb hinterlegt, ohne gelben Rest am Zeilenende: Kurze Stellen („to long“) bleiben zusammen in einer Zeile. Passt das bei
    /// langen Stellen oder großer Schrift nicht, sind nur die Wörter gelb, nicht die Lücken dazwischen.
    static func highlighted(_ text: String, together: Bool) -> AttributedString {
        if together { return yellow(text.unbroken) }
        var result = AttributedString()
        for word in text.split(separator: " ") {
            if !result.characters.isEmpty { result += AttributedString(" ") }
            result += yellow(String(word))
        }
        return result
    }

    private static func yellow(_ text: String) -> AttributedString {
        var part = AttributedString(text)
        part.foregroundColor = Color.onMarker
        part.backgroundColor = Color.marker
        return part
    }

    private func staysTogether(_ text: String) -> Bool { !typeSize.isLarge && text.count <= 20 }

    private static func strong(_ text: String) -> AttributedString {
        var part = AttributedString(text)
        part.inlinePresentationIntent = .stronglyEmphasized
        return part
    }

    /// Original mit Textmarker auf den Fehlern und der Verbesserung direkt dahinter. Beide trennt nie ein Zeilenende: Dort liefe
    /// das Gelb über das Wort hinaus.
    var marked: AttributedString {
        let text = review.originalText
        var result = AttributedString()
        var cursor = text.startIndex
        for mark in review.markedRanges() where mark.range.lowerBound >= cursor {
            result += AttributedString(String(text[cursor..<mark.range.lowerBound]))
            result += highlight(String(text[mark.range]))
            if showsFix(mark.index) { result += TextReviewCard.strong("\u{00A0}" + mark.correction.corrected) }
            cursor = mark.range.upperBound
        }
        result += AttributedString(String(text[cursor...]))
        return result
    }

    private func highlight(_ text: String) -> AttributedString {
        TextReviewCard.highlighted(text, together: staysTogether(text))
    }

    private func version(title: String, text: String) -> some View {
        MarginRow {
            VStack(alignment: .leading, spacing: 8) {
                Text(title).sized(17, .semibold).wraps()
                Text(text).lineSpacing(5).textSelection(.enabled).sized(17).wraps()
                Button(copied == text ? T("text.copied") : T("text.copy")) {
                    UIPasteboard.general.string = text
                    Haptics.tap()
                    copied = text
                }
                .buttonStyle(QuietButtonStyle())
            }
        }
    }

    private func row(_ correction: TextCorrection, index: Int) -> some View {
        // „go → went“
        var fix = highlight(correction.original)
        if showsFix(index) {
            fix += AttributedString("\u{00A0}→ ")
            fix += TextReviewCard.strong(correction.corrected)
        }
        return MarginRow(.label("\(index + 1)", current: false), vertical: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(fix).sized(17).wraps()
                if showsFix(index) && !correction.explanation.isEmpty { Text(correction.explanation).sized(15).wraps() }
                Text(hint(correction, index: index))
                    .sized(13).foregroundStyle(Color.subtleText).wraps()
                if !showsFix(index) {
                    Button(T("practice.answer")) {
                        Haptics.tick()
                        withAnimation(.easeOut(duration: 0.2)) { _ = revealed.insert(index) }
                    }
                    .buttonStyle(QuietButtonStyle())
                    .padding(.top, 4)
                }
            }
        }
        // Mit Knopf bleibt er für VoiceOver einzeln erreichbar.
        .accessibilityElement(children: showsFix(index) ? .combine : .contain)
    }
}

// MARK: - Rückfrage zum Ergebnis

/// Antwort auf die Rückfrage, oben im Ergebnis.
struct AnswerCard: View {
    let question: String
    let answer: String
    @State private var showMore = false

    /// Zuerst der Lernschritt (Regel + Beispiel), weitere Beispiele erst auf Wunsch.
    private var parts: (main: String, more: String) {
        for marker in ["\nMehr:", "\nMore:", "Mehr:", "More:"] {
            if let range = answer.range(of: marker) {
                return (String(answer[..<range.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines),
                        String(answer[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines))
            }
        }
        return (answer, "")
    }

    var body: some View {
        MarginRow {
            VStack(alignment: .leading, spacing: 8) {
                Text(question).sized(15).foregroundStyle(Color.subtleText).wraps()
                Text(parts.main.keepingSums).textSelection(.enabled).sized(20, .semibold).wraps()
                if !parts.more.isEmpty {
                    if showMore { Text(parts.more).textSelection(.enabled).sized(17).wraps() }
                    Button(showMore ? T("answer.less") : T("answer.more")) {
                        withAnimation(.easeOut(duration: 0.2)) { showMore.toggle() }
                    }
                    .buttonStyle(QuietButtonStyle())
                }
            }
        }
    }
}

/// „Frag nach“: eigene Frage oder ein Vorschlag; dieselben Fotos werden mit der Frage neu ausgewertet.
struct AskCard: View {
    let asksLeft: Int
    let suggestions: [String]
    let onAsk: (String) -> Void
    /// Eigener Einleitungssatz (in der Mappe steht die Antwort nicht „oben im Ergebnis“).
    var intro: String?
    /// Die Frage ist unterwegs (nur in der Mappe; im Ergebnis zeigt der Kern den Warteschirm).
    var busy = false
    /// Die Arbeit ist in der Mappe gespeichert (sonst sagt „alle Rückfragen gestellt“ nicht „bleibt gespeichert“).
    var isSaved = true
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        MarginRow {
            VStack(alignment: .leading, spacing: 12) {
                BlockTitle(T("ask.title"))
                if busy {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(T("ask.busy")).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                    .frame(minHeight: 44)
                } else if asksLeft > 0 {
                    form
                } else {
                    // „Bleibt gespeichert“ nur, wenn die Arbeit wirklich gespeichert ist.
                    Text(isSaved ? T("ask.none") : T("ask.none.unsaved")).sized(15).foregroundStyle(Color.subtleText).wraps()
                }
            }
        }
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(intro ?? T("ask.body")).sized(15).foregroundStyle(Color.subtleText).wraps()
            ForEach(suggestions, id: \.self) { suggestion in
                Button { onAsk(suggestion) } label: { MarginLinkLabel(title: suggestion) }
                    .buttonStyle(.plain)
            }
            TextField(T("ask.placeholder"), text: $text, axis: .vertical)
                .lineLimit(1...4)
                .focused($focused)
                .submitLabel(.send)
                .onSubmit(send)
                .sized(17)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(minHeight: 50)
                .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.hairline, lineWidth: 1.5) }
            Button(T("ask.send"), action: send)
                .buttonStyle(OutlineButtonStyle(minHeight: 48))
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Text((asksLeft == 1 ? T("ask.left.one") : T("ask.left", asksLeft)) + " " + T("ask.resend"))
                .sized(13).foregroundStyle(Color.subtleText).wraps()
        }
    }

    private func send() {
        let question = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return }
        focused = false
        onAsk(question)
    }
}
