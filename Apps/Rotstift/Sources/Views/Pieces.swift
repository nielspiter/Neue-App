import SwiftUI
import PhotoCore

/// Für wen die Auswertung formuliert ist.
enum Audience: String, CaseIterable {
    case adult, child
    var title: String { T("audience.\(rawValue)") }
}

/// Notenvorschlag, handgezogen in Koralle eingekreist wie vom Lehrer (Markenzeichen „Rotstift-Note“, Rotstift-D8).
struct GradeStamp: View {
    @Environment(\.theme) private var theme
    let grade: Grade
    var size: CGFloat = 112

    var body: some View {
        ZStack {
            HandCircle()
                .stroke(AppRecipe.coral, style: StrokeStyle(lineWidth: size >= 80 ? 2.5 : 2, lineCap: .round, lineJoin: .round))
                .rotationEffect(.degrees(-6))
                .padding(2)
            VStack(spacing: 0) {
                Text(grade.short)
                    .font(.system(size: size * (grade.short.count > 2 ? 0.32 : 0.4), weight: .light, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                if size >= 80 {
                    Text(grade.word)
                        .font(.system(size: size * 0.11, weight: .medium, design: .default))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            .foregroundStyle(theme.accent)
            .padding(size * 0.12)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(grade.spoken)
    }
}

/// Farben für Urteile (Rotstift-D9, ein Farbsystem): Haken in Graphit, Kreuz und „?“ in Koralle – in der Liste wie auf dem Foto.
/// Richtig und falsch unterscheiden sich immer auch durch die Form (Haken, Kreuz, Fragezeichen), nie nur durch die Farbe.
/// Kleine Akzente, nie als Fläche oder Hintergrund.
extension Color {
    /// Richtig: Häkchen in Graphit #1C1C1E, im Dunkelmodus hell.
    static let verdictRight = Color(UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.94, green: 0.94, blue: 0.95, alpha: 1)
        : UIColor(red: 0x1C / 255, green: 0x1C / 255, blue: 0x1E / 255, alpha: 1) })
    /// Falsch: Kreuz in Koralle (Rotstift-D1).
    static let verdictWrong = AppRecipe.coral
    /// Offen: Fragezeichen, Warnpunkt – ebenfalls Koralle.
    static let verdictOpen = AppRecipe.coral
    /// Koralle für kleine Schrift („offen“, Hinweise): dunkler (#C8372D, Kontrast über 4,5 : 1 auf Weiß), im Dunkelmodus #FF8A7F.
    static let coralText = Color(UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(red: 0xFF / 255, green: 0x8A / 255, blue: 0x7F / 255, alpha: 1)
        : UIColor(red: 0xC8 / 255, green: 0x37 / 255, blue: 0x2D / 255, alpha: 1) })
}

extension PhotoMark.Kind {
    /// Ein Zeichen je Urteil, gleich auf dem Foto, in der Aufgabenliste und in den Kinder-Chips (Rotstift-D24):
    /// offen „?“ im Kreis, richtig Haken, teilweise halber Haken, falsch und ohne Antwort Kreuz.
    static func of(verdict: Verdict, open: Bool) -> PhotoMark.Kind {
        if open { return .question }
        switch verdict {
        case .correct: return .check
        case .partly: return .half
        case .wrong, .unanswered: return .cross
        }
    }
}

/// Handstrich-Zeichen in der Farbe seines Urteils (Rotstift-D9/D24): Haken und halber Haken Graphit, Kreuz und „?“ Koralle,
/// überall dieselbe Strichstärke. `onPaper`: auf dem Foto des Blatts (immer weißes Papier) feste helle-Modus-Farben,
/// sonst verschwände der helle Graphit des Dunkelmodus auf dem Papier.
struct MarkGlyph: View {
    let kind: PhotoMark.Kind
    var variant = 0
    var size: CGFloat = 22
    var onPaper = false
    /// Anteil des gezeichneten Strichs (0…1), für das Nachziehen auf dem Foto.
    var progress: CGFloat = 1
    /// Kinderansicht: „noch einmal“ (Schleife) statt Kreuz.
    var gentle = false
    /// Strichstärke; überall gleich, nur auf kleinen Vorschauen dünner.
    var lineWidth: CGFloat = MarkGlyph.standardLine

    static let standardLine: CGFloat = 2.5

    private var shape: AnyShape {
        gentle && kind == .cross ? AnyShape(AgainMark(variant: variant)) : AnyShape(HandMark(kind: kind, variant: variant))
    }

    var body: some View {
        shape
            .trim(from: 0, to: progress)
            .stroke(MarkGlyph.color(kind, onPaper: onPaper),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
    }

    static func color(_ kind: PhotoMark.Kind, onPaper: Bool) -> Color {
        switch kind {
        case .check, .half: return onPaper ? Color(hex: 0x1C1C1E) : Color.verdictRight
        case .cross, .question: return onPaper ? Color(hex: 0xFF5A4E) : AppRecipe.coral
        }
    }
}

/// Zeichen in der Randspalte (Markenzeichen, Rotstift-D4/D9/D24): derselbe Handstrich wie auf dem Foto, 22 pt, ohne Kreisfläche.
/// Nicht gewertete Aufgaben tragen einen grauen Strich (auf dem Foto haben sie kein Zeichen).
struct VerdictMark: View {
    let verdict: Verdict
    /// Offen (unsicher gelesen, noch nicht bewertet): Fragezeichen statt Haken oder Kreuz.
    var isOpen = false
    /// Nicht gewertet: grauer Strich.
    var excluded = false
    /// Fassung des Handstrichs (wie auf dem Foto: Index der Aufgabe).
    var variant = 0
    /// Kinderansicht: Schleife statt Kreuz.
    var gentle = false
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 22

    var body: some View {
        ZStack {
            if excluded && !isOpen {
                Image(systemName: "minus").font(.system(size: 20, weight: .semibold)).foregroundStyle(.secondary)
            } else {
                MarkGlyph(kind: PhotoMark.Kind.of(verdict: verdict, open: isOpen), variant: variant,
                          size: min(size, 30), gentle: gentle)
            }
        }
        .frame(width: 32, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isOpen ? T("state.notGraded") : excluded ? T("excluded.short") : T("verdict.\(verdict.rawValue)"))
    }
}

/// Graue Kapsel-Linie #E6E8EB (im Dunkelmodus eine leise helle Linie), für Kapseln und Nebenknöpfe.
extension Color {
    static let chipBorder = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.18)
                                            : UIColor(red: 0xE6 / 255, green: 0xE8 / 255, blue: 0xEB / 255, alpha: 1) })
}

/// Nebenknopf (Rotstift-D18): weiß mit 1-pt-Rand, Graphit-Text, mindestens 44 pt hoch. Neben genau einem schwarzen Hauptknopf.
struct OutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, weight: .semibold))
            .foregroundStyle(AppRecipe.graphite)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.horizontal, 16)
            .background(Capsule().fill(Color.primary.opacity(configuration.isPressed ? 0.08 : 0)))
            .overlay(Capsule().strokeBorder(Color.chipBorder, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(isEnabled ? 1 : 0.4)
    }
}

/// Fächer als waagrecht rollende Kapseln (Rotstift-D17) statt Segmentschalter: jedes Fach ganz lesbar, feste Reihenfolge
/// (`Subject.allCases`), wächst mit der Schriftgröße. Gewählt Graphit mit weißer Schrift, sonst 1-pt-Rand.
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
            .padding(.vertical, 1)
        }
        .scrollClipDisabled()
    }

    private func capsule(_ title: String, value: Subject?) -> some View {
        let selected = selection == value
        return Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) { selection = value }
        } label: {
            Text(title)
                .font(.system(.subheadline, weight: .semibold))
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(selected ? AppRecipe.onGraphite : AppRecipe.graphite)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Capsule().fill(selected ? AppRecipe.graphite : Color.clear))
                .overlay(Capsule().strokeBorder(selected ? Color.clear : Color.chipBorder, lineWidth: 1))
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
}

/// Eine Aufgabe: Randzeichen, Frage, Punkte. Aufklappbar mit Antwort, Lösung und Erklärung.
/// Für Erwachsene lassen sich die Punkte ändern; unsichere Aufgaben sind markiert und werden bestätigt.
struct TaskCard: View {
    @Environment(\.theme) private var theme
    @Binding var task: TaskResult
    let audience: Audience
    /// Punkte ändern und bestätigen erlaubt.
    var editable = true
    /// Ändern auch der Höchstpunkte (wenn sie nicht auf dem Blatt standen).
    var maxEditable = false
    var onChange: (() -> Void)?
    /// Hinweis zur Lesung („124 oder 144?“) zeigen; aus, wenn ihn die Leseprüfung darüber schon zeigt.
    var showsReadingNote = true
    /// Steigt, wenn diese Aufgabe von außen geöffnet werden soll (Tippen auf ihr Zeichen auf dem Foto); 0 = nie.
    var openSignal = 0
    /// Fassung des Handstrichs vorn (wie auf dem Foto: Index der Aufgabe).
    var markVariant = 0
    /// Aus bei Aufsätzen und freien Texten: dort gibt es Hinweise statt Punkte.
    var showsPoints = true
    /// Foto und Zeichen, damit die Aufgabe ihre eigene Heftzeile zeigt; leer = getippte Aufgabe.
    var source = SheetSource()
    /// Index der Aufgabe auf dem Blatt.
    var index = 0
    /// Haarlinie darunter (aus bei der letzten).
    var divider = true
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Ab den Bedienungshilfe-Schriftgrößen stehen Punkte unter der Frage und Einzelheiten über die volle Breite.
    private var large: Bool { typeSize >= .accessibility1 }
    @State private var expanded = false
    /// Kinderansicht: Erklärung nach der Denkfrage aufgedeckt.
    @State private var revealed = UserDefaults.standard.bool(forKey: "shotReveal")
    @State private var hintShown = UserDefaults.standard.bool(forKey: "shotHint")
    /// Tipp nur, wenn er die Lösung nicht verrät.
    private var childHint: String { PracticeSheet.safeHint(task.hintChild, answer: task.correctAnswer) }

    init(task: Binding<TaskResult>, audience: Audience, editable: Bool = true, maxEditable: Bool = false,
         showsReadingNote: Bool = true, openSignal: Int = 0, markVariant: Int = 0, showsPoints: Bool = true,
         source: SheetSource = SheetSource(), index: Int = 0, divider: Bool = true, onChange: (() -> Void)? = nil) {
        _task = task
        self.showsPoints = showsPoints
        self.source = source
        self.index = index
        self.divider = divider
        self.markVariant = markVariant
        self.audience = audience
        self.editable = editable
        self.maxEditable = maxEditable
        self.showsReadingNote = showsReadingNote
        self.openSignal = openSignal
        self.onChange = onChange
        // Nur für Bildschirmfotos (`-shotExpand YES`): unsichere Aufgaben aufgeklappt zeigen.
        _expanded = State(initialValue: (UserDefaults.standard.bool(forKey: "shotExpand") && task.wrappedValue.needsCheck)
            || (UserDefaults.standard.bool(forKey: "shotExpandWrong") && !task.wrappedValue.needsCheck && task.wrappedValue.verdict == .wrong))
    }

    /// Fürs Kind steht statt des Kreuzes die Schleife „noch einmal“.
    private var gentle: Bool { audience == .child }
    private var isMistake: Bool { !task.excluded && !task.needsCheck && task.verdict != .correct }

    var body: some View {
        MarginRow(divider: divider) {
            VerdictMark(verdict: task.verdict, isOpen: task.needsCheck, excluded: task.excluded, variant: markVariant, gentle: gentle)
        } content: {
            VStack(alignment: .leading, spacing: 10) {
                Button {
                    withAnimation(.easeOut(duration: 0.22)) { expanded.toggle() }
                } label: { headline }
                .buttonStyle(.plain)
                .accessibilityHint(expanded ? T("a11y.collapse") : T("a11y.expand"))
                .accessibilityLabel(headlineSpoken)

                if isMistake { mistakeNote }
                if expanded { details.transition(.opacity) }
            }
        }
        .onChange(of: openSignal) { _, signal in
            guard signal > 0 else { return }
            withAnimation(.easeOut(duration: 0.22)) { expanded = true }
        }
    }

    private var headlineSpoken: String {
        [task.label, task.question, task.studentAnswer, pointsLabel].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Kopf einer Aufgabe: Nummer und Punkte klein, darunter die eigene Heftzeile (sonst die getippte Aufgabe).
    private var headline: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(task.label).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !large && audience == .adult { pointsText }
                Image(systemName: "chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.subtleText)
                    .rotationEffect(.degrees(expanded ? 180 : 0))
                    .accessibilityHidden(true)
            }
            if let mark = source.mark(for: index) {
                SheetLine(source: source, mark: mark)
            } else {
                Text(task.question).font(theme.font(.body, weight: .semibold))
                    .multilineTextAlignment(.leading)
                    .lineLimit(expanded || large ? nil : 3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if task.needsCheck {
                Text(audience == .adult ? (task.unreadable ? T("task.unreadable.badge") : T("task.check.badge")) : T("child.open"))
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(Color.coralText)
            }
            if large && audience == .adult { pointsText }
        }
        .contentShape(Rectangle())
    }

    /// Was bei einem Fehler ohne Aufklappen dasteht: für Erwachsene die Lösung und der Grund, fürs Kind die Denkfrage.
    @ViewBuilder private var mistakeNote: some View {
        if audience == .adult {
            VStack(alignment: .leading, spacing: 4) {
                if !task.correctAnswer.isEmpty {
                    Text(T("task.right.is", task.correctAnswer))
                        .font(.system(.body, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !task.noteAdult.isEmpty {
                    Text(task.noteAdult).font(.note(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        } else {
            ladder
        }
    }

    /// Kinderansicht, drei Stufen: Denkfrage → Tipp → Lösungsweg. Die Lösung steht nie von selbst da.
    @ViewBuilder private var ladder: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(task.thinkQuestion.isEmpty ? T("child.think.default") : task.thinkQuestion)
                .font(.note())
                .fixedSize(horizontal: false, vertical: true)
            if hintShown && !childHint.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("practice.hint")).font(.system(.footnote, weight: .semibold)).foregroundStyle(Color.subtleText)
                    Text(childHint).font(.system(.body)).fixedSize(horizontal: false, vertical: true)
                }
            }
            if revealed {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("child.way")).font(.system(.footnote, weight: .semibold)).foregroundStyle(Color.subtleText)
                    Text(task.explanationChild.isEmpty ? task.correctAnswer : task.explanationChild)
                        .font(.system(.body)).fixedSize(horizontal: false, vertical: true)
                }
            } else {
                FlowLayout(spacing: 8) {
                    if !childHint.isEmpty && !hintShown {
                        Button(T("child.think.hint")) {
                            Haptics.tick()
                            withAnimation(.easeOut(duration: 0.2)) { hintShown = true }
                        }
                    }
                    Button(T("child.think.reveal")) {
                        Haptics.tick()
                        withAnimation(.easeOut(duration: 0.2)) { revealed = true }
                    }
                }
                .font(.system(.subheadline, weight: .semibold))
                .buttonStyle(DecisionChipStyle())
            }
        }
    }

    private var pointsLabel: String {
        if task.excluded { return T("excluded.short") }
        if task.needsCheck { return T("state.notGraded.short") }
        return showsPoints ? T("task.points", task.pointsAwarded.points, task.pointsMax.points) : ""
    }

    /// Offen: keine Punkte zeigen (auch keine 0), erst nach der Entscheidung werten.
    private var pointsText: some View {
        Text(pointsLabel)
            .font(theme.font(.subheadline, weight: .semibold))
            .monospacedDigit()
            .foregroundStyle(task.needsCheck ? Color.coralText : Color.subtleText)
    }

    private var originText: String {
        if task.confirmed { return T("task.origin.confirmed") }
        let points = maxEditable ? T("task.origin.pointsEstimated") : T("task.origin.pointsPrinted")
        return T(task.needsCheck ? "task.origin.unsure" : "task.origin.ai", points)
    }

    @ViewBuilder
    private var details: some View {
        VStack(alignment: .leading, spacing: 10) {
            if audience == .adult {
                if !task.readingNote.isEmpty && showsReadingNote {
                    Text(T("task.reading", task.readingNote))
                        .font(.system(.subheadline)).foregroundStyle(Color.coralText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Getippt, was auf dem Foto steht: so lässt sich die Lesung immer vergleichen.
                answerLine(task.needsCheck ? T("task.answer.read") : T("task.answer"),
                           task.studentAnswer.isEmpty ? T("task.noAnswer") : task.question + " " + task.studentAnswer)
                if task.needsCheck {
                    answerLine(T("task.correct"), task.correctAnswer)
                }
                if task.excluded {
                    Text(T("task.excluded.body"))
                        .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    if editable { decision }
                } else if task.needsCheck {
                    // Offen: keine Fehlerursache, erst entscheiden.
                    if editable { decision }
                } else {
                    if task.errorKind != .none {
                        answerLine(T("task.kind"), task.errorKind.title)
                    }
                    // Herkunft der Bewertung: woher Punkte und Urteil stammen und wie sicher sie sind.
                    if showsPoints {
                        Text(originText)
                            .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                        if editable { editor }
                    }
                }
            } else if task.excluded {
                Text(T("child.excluded.detail")).font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
            } else if task.needsCheck {
                Text(T("child.open.detail")).font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
            } else if task.verdict == .correct && !task.explanationChild.isEmpty {
                Text(task.explanationChild).font(.note(.body))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                answerLine(T("task.answer"), task.studentAnswer.isEmpty ? T("task.noAnswer") : task.question + " " + task.studentAnswer)
            }
        }
    }

    /// Punkte selbst festlegen; bei unsicheren Aufgaben zusätzlich „Stimmt so“.
    private var editor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Stepper(value: Binding(get: { task.pointsAwarded }, set: { task.setPoints($0); onChange?() }),
                    in: 0...max(task.pointsMax, 0), step: 0.5) {
                Text(T("task.edit.points", task.pointsAwarded.points))
                    .font(.system(.subheadline, weight: .semibold)).monospacedDigit()
            }
            if maxEditable {
                Stepper(value: Binding(get: { task.pointsMax }, set: {
                    task.pointsMax = max($0, 0.5)
                    task.setPoints(task.pointsAwarded)
                    onChange?()
                }), in: 0.5...50, step: 0.5) {
                    Text(T("task.edit.max", task.pointsMax.points))
                        .font(.system(.subheadline)).monospacedDigit()
                }
            }
        }
    }

    /// Offene Aufgabe am Blatt prüfen und entscheiden. Erst danach gibt es Haken, Kreuz und Punkte.
    private var decision: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("task.decide.title")).font(theme.font(.subheadline, weight: .semibold))
            let choices = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
            choices {
                Button {
                    Haptics.tick(); task.decide(correct: true); onChange?()
                } label: { Text(T("task.decide.correct")).font(.system(.subheadline, weight: .semibold)) }
                    .buttonStyle(DecisionChipStyle())
                Button {
                    Haptics.tick(); task.decide(correct: false); onChange?()
                } label: { Text(T("task.decide.wrong")).font(.system(.subheadline, weight: .semibold)) }
                    .buttonStyle(DecisionChipStyle())
            }
            if !task.unreadable {
                Button {
                    Haptics.tick(); task.markUnreadable(); onChange?()
                } label: { Text(T("task.decide.unreadable")).font(.system(.subheadline, weight: .semibold)) }
                    .buttonStyle(DecisionChipStyle())
            } else {
                Text(T("task.unreadable.body")).font(.system(.caption)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    Haptics.tick(); task.exclude(); onChange?()
                } label: { Text(T("task.decide.exclude")).font(.system(.subheadline, weight: .semibold)) }
                    .buttonStyle(DecisionChipStyle())
            }
        }
    }

    private func answerLine(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.system(.footnote)).foregroundStyle(Color.subtleText)
            Text(value)
                .font(.system(.body)).monospacedDigit()
                .fixedSize(horizontal: false, vertical: true)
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
        let formatter = ListFormatter()
        formatter.locale = AppSprache.locale
        return T("tasks.right.many", formatter.string(from: numbers) ?? numbers.joined(separator: ", "))
    }
}

/// Statt einer Note: warum (noch) keine Note da ist und was zu tun ist.
struct GradeHoldCard: View {
    @Environment(\.theme) private var theme
    let hold: GradeHold
    var onConfirmPoints: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(theme.font(.headline, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
            Text(message).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                .fixedSize(horizontal: false, vertical: true)
            if hold == .estimatedPoints, let onConfirmPoints {
                Button(T("hold.points.confirm"), action: onConfirmPoints)
                    .font(.system(.subheadline, weight: .semibold))
                    .buttonStyle(DecisionChipStyle())
                    .padding(.top, 4)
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

/// Übungsaufgabe mit Tipp, Lösung und Haken "geschafft".
struct PracticeCard: View {
    @Environment(\.theme) private var theme
    let index: Int
    let item: PracticeItem
    let isDone: Bool
    var onToggle: (() -> Void)?
    @State private var showHint = false
    @State private var showAnswer = false

    var body: some View {
        MarginRow {
            Group {
                if isDone {
                    MarkGlyph(kind: .check, variant: index % 3, size: 20)
                } else {
                    Text("\(index + 1)").font(.system(.body)).monospacedDigit().foregroundStyle(Color.subtleText)
                }
            }
            .accessibilityHidden(true)
        } content: {
            VStack(alignment: .leading, spacing: 10) {
                Text(item.question).font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(isDone ? Color.subtleText : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                if showHint && !item.hint.isEmpty {
                    Text(item.hint).font(.note(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if showAnswer {
                    Text(T("task.right.is", item.answer))
                        .font(.system(.body)).monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
                FlowLayout(spacing: 8) {
                    if !item.hint.isEmpty && !showHint {
                        Button(T("practice.hint")) { withAnimation { showHint = true } }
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
                .font(.system(.subheadline, weight: .semibold))
                .buttonStyle(DecisionChipStyle())
            }
        }
    }
}

/// "Kann schon" und "Üben wir noch" nebeneinander.
struct StrengthsCard: View {
    @Environment(\.theme) private var theme
    let strengths: [String]
    let focus: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !strengths.isEmpty {
                row(T("result.strengths"), items: strengths, kind: .check, divider: !focus.isEmpty)
            }
            if !focus.isEmpty {
                row(T("result.focus"), items: focus, kind: .cross, divider: false)
            }
        }
    }

    private func row(_ title: String, items: [String], kind: PhotoMark.Kind, divider: Bool) -> some View {
        MarginRow(divider: divider) {
            MarkGlyph(kind: kind, size: 20, gentle: true).accessibilityHidden(true)
        } content: {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                ForEach(items, id: \.self) { text in
                    Text(text).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
                }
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
}

extension Date {
    var shortDay: String { local(.dateTime.day().month(.abbreviated)) }
}

/// Sprach- und Textkorrektur: Fehler im Original markiert, richtige Fassung, bessere Fassung, jede Regel erklärt.
struct TextReviewCard: View {
    @Environment(\.theme) private var theme
    let review: TextReview
    @State private var copied: String?

    private let red = Color.coralText
    private let green = Color.verdictRight

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader(T("text.title"), trailing: review.corrections.count == 1 ? T("text.count.one") : T("text.count", review.corrections.count))
            // Ehrlich und vor dem Text: Bei Handschrift kann die KI beim Lesen einzelne Fehler „glätten“ und übersehen.
            Text(T("text.limit"))
                .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                .fixedSize(horizontal: false, vertical: true)
            Text(marked)
                .font(.system(.body, design: .serif))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
            if !review.corrections.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(review.corrections.enumerated()), id: \.offset) { index, correction in
                        row(correction, index: index, divider: index < review.corrections.count - 1)
                    }
                }
            }
            if !review.correctedText.isEmpty {
                version(title: T("text.corrected"), text: review.correctedText)
            }
            if !review.improvedText.isEmpty && review.improvedText != review.correctedText {
                version(title: T("text.improved"), text: review.improvedText)
            }
            if !review.levelFeedback.isEmpty {
                Text(review.levelFeedback)
                    .font(.note(.body))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Original mit durchgestrichenen Fehlern und grüner Verbesserung direkt dahinter.
    private var marked: AttributedString {
        let text = review.originalText
        var result = AttributedString()
        var cursor = text.startIndex
        for mark in review.markedRanges() where mark.range.lowerBound >= cursor {
            result += AttributedString(String(text[cursor..<mark.range.lowerBound]))
            var wrong = AttributedString(String(text[mark.range]))
            wrong.foregroundColor = red
            wrong.strikethroughStyle = Text.LineStyle(pattern: .solid, color: red)
            result += wrong
            var fix = AttributedString(" " + mark.correction.corrected)
            fix.foregroundColor = green
            fix.inlinePresentationIntent = .stronglyEmphasized
            result += fix
            cursor = mark.range.upperBound
        }
        result += AttributedString(String(text[cursor...]))
        return result
    }

    private func version(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle().fill(Color.hairline).frame(height: 1).accessibilityHidden(true)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(title).font(theme.font(.headline, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button(copied == text ? T("text.copied") : T("text.copy")) {
                    UIPasteboard.general.string = text
                    Haptics.tap()
                    copied = text
                }
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(Color.primary)
                .frame(minHeight: 44)
            }
            Text(text)
                .font(.system(.body, design: .serif))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        }
    }

    private func row(_ correction: TextCorrection, index: Int, divider: Bool) -> some View {
        MarginRow(divider: divider) {
            Text("\(index + 1)").font(.system(.body)).monospacedDigit().foregroundStyle(Color.coralText)
        } content: {
            VStack(alignment: .leading, spacing: 4) {
                Text(fix(correction)).font(.system(.body))
                    .fixedSize(horizontal: false, vertical: true)
                if !correction.explanation.isEmpty {
                    Text(correction.explanation).font(.note(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(correction.errorKind.title + (correction.rule.isEmpty ? "" : " · " + correction.rule))
                    .font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// „freinds → friends“, falsch durchgestrichen, richtig kräftig.
    private func fix(_ correction: TextCorrection) -> AttributedString {
        var wrong = AttributedString(correction.original)
        wrong.foregroundColor = red
        wrong.strikethroughStyle = Text.LineStyle(pattern: .solid, color: red)
        var right = AttributedString(correction.corrected)
        right.inlinePresentationIntent = .stronglyEmphasized
        return wrong + AttributedString(" → ") + right
    }
}

// MARK: - Rückfrage zum Ergebnis

/// Antwort auf die Rückfrage, oben im Ergebnis.
struct AnswerCard: View {
    @Environment(\.theme) private var theme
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
        MarginRow(divider: false) {
            MarkGlyph(kind: .check, size: 20).accessibilityHidden(true)
        } content: {
            VStack(alignment: .leading, spacing: 10) {
                Text(question)
                    .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
                Text(parts.main)
                    .font(.note())
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
                if !parts.more.isEmpty {
                    if showMore {
                        Text(parts.more)
                            .font(theme.font(.body))
                            .foregroundStyle(Color.primary.opacity(0.8))
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                    Button(showMore ? T("answer.less") : T("answer.more")) {
                        withAnimation(.snappy) { showMore.toggle() }
                    }
                    .font(.subheadline.weight(.semibold))
                    .frame(minHeight: 44)
                }
            }
        }
    }
}

/// „Frag nach“: eigene Frage oder ein Vorschlag; dieselben Fotos werden mit der Frage neu ausgewertet.
struct AskCard: View {
    @Environment(\.theme) private var theme
    let asksLeft: Int
    let suggestions: [String]
    let onAsk: (String) -> Void
    /// Eigener Einleitungssatz (in der Mappe steht die Antwort nicht „oben im Ergebnis“).
    var intro: String? = nil
    /// Die Frage ist unterwegs (nur in der Mappe; im Ergebnis zeigt der Kern den Warteschirm).
    var busy = false
    /// Die Arbeit ist in der Mappe gespeichert (sonst sagt „alle Rückfragen gestellt“ nicht „bleibt gespeichert“).
    var isSaved = true
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        FlatBlock(spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(T("ask.title"))
                if busy {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(T("ask.busy")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    }
                    .frame(minHeight: 44)
                } else if asksLeft > 0 {
                    Text(intro ?? T("ask.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: 0) {
                        ForEach(suggestions, id: \.self) { suggestion in
                            Button { onAsk(suggestion) } label: {
                                HStack(spacing: 10) {
                                    Text(suggestion)
                                        .font(theme.font(.body))
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    RowChevron()
                                }
                                .padding(.vertical, 12)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Rectangle().fill(Color.hairline).frame(height: 1)
                        }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        TextField(T("ask.placeholder"), text: $text, axis: .vertical)
                            .lineLimit(1...4)
                            .focused($focused)
                            .submitLabel(.send)
                            .onSubmit(send)
                            .textFieldStyle(.roundedBorder)
                        Button(T("ask.send"), action: send)
                            .buttonStyle(OutlineButtonStyle())
                            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    Text((asksLeft == 1 ? T("ask.left.one") : T("ask.left", asksLeft)) + " " + T("ask.resend")).font(.system(.caption)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    // „Bleibt gespeichert“ nur, wenn die Arbeit wirklich gespeichert ist.
                    Text(isSaved ? T("ask.none") : T("ask.none.unsaved")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func send() {
        let question = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return }
        focused = false
        onAsk(question)
    }
}

extension Color {
    /// Nebentext: dunkler als das System-Grau, damit er auch draußen und mit großer Schrift lesbar bleibt.
    static let subtleText = Color.primary.opacity(0.68)
}

/// Feine Linie über einem weißen Fußbereich (#ECEDF0, im Dunkelmodus eine leise helle Linie).
struct FooterLine: View {
    var body: some View {
        Rectangle()
            .fill(Color.hairline)
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

extension Color {
    /// Feine Linie #ECEDF0 (Design-Standard), im Dunkelmodus eine leise helle Linie.
    static let hairline = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.14)
                                          : UIColor(red: 0xEC / 255, green: 0xED / 255, blue: 0xF0 / 255, alpha: 1) })
}
