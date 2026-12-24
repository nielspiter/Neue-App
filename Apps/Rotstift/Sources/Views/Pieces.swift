import SwiftUI
import PhotoCore

/// Für wen die Auswertung formuliert ist.
enum Audience: String, CaseIterable {
    case adult, child
    var title: String { T("audience.\(rawValue)") }
}

/// Farbe passend zur Note (Design-Standard 23:25: keine Ampel als Markenfarbe): immer Graphit,
/// schwächere Ergebnisse werden stattdessen mit Textmarker-Gelb hinterlegt (siehe Aufrufer).
func gradeColor(_ quality: Double) -> Color {
    Color.primary
}

/// Halber Haken: kurzer Schenkel und nur die halbe Länge des langen Schenkels (statt „½“, das in Bruchaufgaben verwechselbar wäre).
struct HalfCheck: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.36, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.68, y: rect.minY + rect.height * 0.45))
        return path
    }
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

/// Kleines Notenkästchen für Listen.
struct GradeBadge: View {
    @Environment(\.theme) private var theme
    let grade: Grade

    var body: some View {
        Text(grade.short)
            .font(.system(.headline, design: .default).weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(theme.accent)
            .frame(minWidth: 40, minHeight: 40)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(theme.accent.opacity(0.6), lineWidth: 1.5)
            )
            .accessibilityLabel(grade.spoken)
    }
}

/// Fach mit Symbol.
struct SubjectLabel: View {
    @Environment(\.theme) private var theme
    let subject: Subject

    var body: some View {
        Label(subject.title, systemImage: subject.symbol)
            .font(.system(.caption, weight: .semibold))
            .foregroundStyle(theme.accentSecondary)
    }
}

/// Vorschaubild einer Arbeit (oder ein Fach-Symbol, wenn kein Foto gespeichert ist).
struct SheetThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    let subject: Subject
    var width: CGFloat = 46

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    Color.cardBackground
                    VStack(alignment: .leading, spacing: width * 0.08) {
                        ForEach(0..<4, id: \.self) { _ in
                            Capsule().fill(Color.secondary.opacity(0.18)).frame(height: max(2, width * 0.05))
                        }
                    }
                    .padding(width * 0.16)
                    Image(systemName: subject.symbol)
                        .font(.system(size: width * 0.36, weight: .semibold))
                        .foregroundStyle(theme.accentSecondary)
                }
            }
        }
        .frame(width: width, height: width * 1.32)
        .clipShape(shape)
        .overlay(shape.strokeBorder(Color.secondary.opacity(0.25), lineWidth: 1))
        .accessibilityHidden(true)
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

    /// Eine Strichstärke für alle Handstrich-Zeichen.
    static let lineWidth: CGFloat = 2.5

    var body: some View {
        HandMark(kind: kind, variant: variant)
            .trim(from: 0, to: progress)
            .stroke(MarkGlyph.color(kind, onPaper: onPaper),
                    style: StrokeStyle(lineWidth: MarkGlyph.lineWidth, lineCap: .round, lineJoin: .round))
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

    var body: some View {
        ZStack {
            if excluded && !isOpen {
                Image(systemName: "minus").font(.system(size: 22, weight: .bold)).foregroundStyle(.secondary)
            } else {
                MarkGlyph(kind: PhotoMark.Kind.of(verdict: verdict, open: isOpen), variant: variant, size: 22)
            }
        }
        .frame(width: 34, height: 34)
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
         showsReadingNote: Bool = true, openSignal: Int = 0, markVariant: Int = 0, showsPoints: Bool = true, onChange: (() -> Void)? = nil) {
        _task = task
        self.showsPoints = showsPoints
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

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { expanded.toggle() }
            } label: {
                HStack(alignment: .center, spacing: 12) {
                    VerdictMark(verdict: task.verdict, isOpen: task.needsCheck, excluded: task.excluded, variant: markVariant)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.label).font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
                        Text(task.question).font(theme.font(.subheadline, weight: .semibold))
                            .multilineTextAlignment(.leading)
                            .lineLimit(expanded || large ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                        if task.needsCheck {
                            Label(audience == .adult ? (task.unreadable ? T("task.unreadable.badge") : T("task.check.badge")) : T("child.open"),
                                  systemImage: "questionmark.circle.fill")
                                .font(.system(.caption, weight: .semibold))
                                .foregroundStyle(Color.coralText)
                        }
                        if large { pointsText }
                    }
                    Spacer(minLength: 6)
                    if !large { pointsText }
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(expanded ? 180 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(expanded ? T("a11y.collapse") : T("a11y.expand"))

            if expanded { details.transition(.opacity.combined(with: .move(edge: .top))) }
        }
        .padding(14)
        .cardSurface()
        .onChange(of: openSignal) { _, signal in
            guard signal > 0 else { return }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { expanded = true }
        }
        .overlay {
            if task.needsCheck {
                RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                    .strokeBorder(AppRecipe.coral, lineWidth: 1)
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
                    Label(T("task.reading", task.readingNote), systemImage: "eye.trianglebadge.exclamationmark")
                        .font(theme.font(.subheadline)).foregroundStyle(Color.coralText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                answerLine(task.needsCheck ? T("task.answer.read") : T("task.answer"),
                           task.studentAnswer.isEmpty ? T("task.noAnswer") : task.studentAnswer,
                           strike: task.verdict == .wrong && !task.needsCheck)
                if task.verdict != .correct || task.needsCheck {
                    answerLine(T("task.correct"), task.correctAnswer, strike: false)
                }
                if task.excluded {
                    Label(T("task.excluded.body"), systemImage: "minus.circle")
                        .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    if editable { decision }
                } else if task.needsCheck {
                    // Offen: keine Fehlerursache, erst entscheiden.
                    if editable { decision }
                } else {
                if !task.noteAdult.isEmpty {
                    Text(task.noteAdult).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if task.errorKind != .none {
                    Label(task.errorKind.title, systemImage: task.errorKind.symbol)
                        .font(.system(.caption, weight: .semibold))
                        .foregroundStyle(theme.accentSecondary)
                }
                // Herkunft der Bewertung: woher Punkte und Urteil stammen und wie sicher sie sind.
                if showsPoints {
                    Label(originText, systemImage: task.confirmed ? "person.crop.circle.badge.checkmark" : "sparkles")
                        .font(.system(.caption)).foregroundStyle(Color.subtleText)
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
            } else if task.verdict != .correct && !task.thinkQuestion.isEmpty && !revealed {
                // Astra 2-b: erst selbst überlegen, dann die Erklärung.
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("child.think.title")).font(.system(.caption, weight: .semibold)).foregroundStyle(Color.subtleText)
                    Text(task.thinkQuestion).font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                    // Stufe 2: ein Tipp, der den ersten Schritt zeigt, aber nicht die Lösung.
                    if hintShown && !childHint.isEmpty {
                        Label(childHint, systemImage: "lightbulb.fill")
                            .font(theme.font(.body))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(10)
                            .background(AppRecipe.marker.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        if !childHint.isEmpty && !hintShown {
                            Button {
                                withAnimation(.easeOut(duration: 0.2)) { hintShown = true }
                            } label: { Label(T("child.think.hint"), systemImage: "lightbulb.fill") }
                                .font(.system(.subheadline, weight: .semibold))
                                .buttonStyle(.bordered).tint(.primary)
                        }
                        Button {
                            withAnimation(.easeOut(duration: 0.2)) { revealed = true }
                        } label: { Label(T("child.think.reveal"), systemImage: "eye") }
                            .font(.system(.subheadline, weight: .semibold))
                            .buttonStyle(.bordered).tint(.primary)
                    }
                }
            } else {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: task.verdict == .correct ? "checkmark" : "lightbulb")
                        .foregroundStyle(task.verdict == .correct ? Color.primary : theme.accentSecondary)
                    Text(task.explanationChild).font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if task.verdict != .correct && !task.correctAnswer.isEmpty {
                    answerLine(T("task.correct.child"), task.correctAnswer, strike: false)
                }
            }
        }
        .padding(.leading, large ? 0 : 46)
    }

    /// Punkte selbst festlegen; bei unsicheren Aufgaben zusätzlich „Stimmt so“.
    private var editor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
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
            if task.confirmed {
                Label(T("task.check.done"), systemImage: "checkmark.seal")
                    .font(.system(.caption)).foregroundStyle(Color.subtleText)
            }
        }
    }

    /// Offene Aufgabe am Blatt prüfen und entscheiden. Erst danach gibt es Haken, Kreuz und Punkte.
    private var decision: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            Text(T("task.decide.title")).font(theme.font(.subheadline, weight: .semibold))
            let choices = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
            choices {
                Button {
                    Haptics.tick(); task.decide(correct: true); onChange?()
                } label: { Label(T("task.decide.correct"), systemImage: "checkmark") }
                    .buttonStyle(DecisionChipStyle())
                Button {
                    Haptics.tick(); task.decide(correct: false); onChange?()
                } label: { Label(T("task.decide.wrong"), systemImage: "xmark") }
                    .buttonStyle(DecisionChipStyle())
            }
            if !task.unreadable {
                Button {
                    Haptics.tick(); task.markUnreadable(); onChange?()
                } label: { Label(T("task.decide.unreadable"), systemImage: "eye.slash") }
                    .buttonStyle(DecisionChipStyle())
            } else {
                Text(T("task.unreadable.body")).font(.system(.caption)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    Haptics.tick(); task.exclude(); onChange?()
                } label: { Label(T("task.decide.exclude"), systemImage: "minus.circle") }
                    .buttonStyle(DecisionChipStyle())
            }
        }
    }

    private func answerLine(_ label: String, _ value: String, strike: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.system(.caption)).foregroundStyle(Color.subtleText)
            Text(value)
                .font(.system(.body, design: .monospaced))
                .strikethrough(strike, color: theme.accent)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Statt einer Note: warum (noch) keine Note da ist und was zu tun ist.
struct GradeHoldCard: View {
    @Environment(\.theme) private var theme
    let hold: GradeHold
    var onConfirmPoints: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).font(.title2).foregroundStyle(Color.coralText)
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(theme.font(.headline, weight: .semibold))
                Text(message).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
                if hold == .estimatedPoints, let onConfirmPoints {
                    // Weißer Chip mit feiner Linie (Rotstift-D10): sieht nicht mehr deaktiviert aus.
                    Button(T("hold.points.confirm"), action: onConfirmPoints)
                        .font(.system(.subheadline, weight: .semibold))
                        .buttonStyle(DecisionChipStyle())
                        .padding(.top, 2)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var symbol: String {
        switch hold {
        case .openWork: return "text.quote"
        case .needsCheck: return "questionmark.circle.fill"
        case .estimatedPoints: return "scalemass"
        case .nothingGraded: return "minus.circle"
        }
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
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Text("\(index + 1)")
                    .font(.system(.subheadline, design: .default).weight(.bold))
                    .foregroundStyle(theme.accentSecondary)
                    .frame(width: 26, height: 26)
                    .background(Circle().strokeBorder(theme.accentSecondary.opacity(0.5), lineWidth: 1.2))
                Text(item.question).font(theme.font(.body))
                    .strikethrough(isDone, color: .secondary)
                    .foregroundStyle(isDone ? Color.secondary : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if let onToggle {
                    Button {
                        Haptics.tick()
                        onToggle()
                    } label: {
                        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                            .font(.title2)
                            .foregroundStyle(isDone ? Color.verdictRight : Color.subtleText)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isDone ? T("practice.undo") : T("practice.done"))
                }
            }
            if showHint && !item.hint.isEmpty {
                Label(item.hint, systemImage: "lightbulb.fill")
                    .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
            }
            if showAnswer {
                Label(item.answer, systemImage: "checkmark.seal.fill")
                    .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(Color.verdictRight)
            }
            HStack(spacing: 16) {
                if !item.hint.isEmpty && !showHint {
                    Button(T("practice.hint")) { withAnimation { showHint = true } }
                }
                if !showAnswer {
                    Button(T("practice.answer")) { withAnimation { showAnswer = true } }
                }
            }
            .font(theme.font(.subheadline, weight: .semibold))
            .tint(theme.accent)
            .padding(.leading, 38)
        }
        .padding(14)
        .cardSurface()
    }
}

/// "Kann schon" und "Üben wir noch" nebeneinander.
struct StrengthsCard: View {
    @Environment(\.theme) private var theme
    let strengths: [String]
    let focus: [String]

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                column(T("result.strengths"), items: strengths, symbol: "hand.thumbsup.fill", color: Color.verdictRight)
                if !focus.isEmpty {
                    Divider()
                    column(T("result.focus"), items: focus, symbol: "target", color: theme.accentSecondary)
                }
            }
        }
    }

    private func column(_ title: String, items: [String], symbol: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol)
                .font(theme.font(.subheadline, weight: .bold))
                .foregroundStyle(color)
            ForEach(items, id: \.self) { text in
                HStack(alignment: .top, spacing: 8) {
                    Circle().fill(color.opacity(0.6)).frame(width: 6, height: 6).padding(.top, 7)
                    Text(text).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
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
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(T("text.title"), trailing: review.corrections.count == 1 ? T("text.count.one") : T("text.count", review.corrections.count))
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("text.marked"), systemImage: "pencil.line")
                        .font(theme.font(.subheadline, weight: .bold)).foregroundStyle(red)
                    // Ehrlich und vor dem Text: Bei Handschrift kann die KI beim Lesen einzelne Fehler „glätten“ und übersehen.
                    Label(T("text.limit"), systemImage: "exclamationmark.circle")
                        .font(.system(.footnote, weight: .semibold)).foregroundStyle(Color.coralText)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(marked)
                        .font(.system(.body, design: .default))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                    if let top = review.kindCounts.first, review.corrections.count > 1 {
                        Label(T("text.mostly", top.0.title, top.1), systemImage: "target")
                            .font(.system(.footnote, weight: .semibold)).foregroundStyle(theme.accentSecondary)
                    }
                }
            }
            if !review.correctedText.isEmpty {
                versionCard(title: T("text.corrected"), symbol: "checkmark.seal.fill", text: review.correctedText, tint: green)
            }
            if !review.improvedText.isEmpty && review.improvedText != review.correctedText {
                versionCard(title: T("text.improved"), symbol: "sparkles", text: review.improvedText, tint: theme.accentSecondary)
            }
            if !review.corrections.isEmpty {
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Label(T("text.errors"), systemImage: "list.bullet.rectangle")
                            .font(theme.font(.subheadline, weight: .bold)).foregroundStyle(theme.accent)
                        ForEach(Array(review.corrections.enumerated()), id: \.offset) { index, correction in
                            if index > 0 { Divider() }
                            row(correction)
                        }
                    }
                }
            }
            if !review.levelFeedback.isEmpty {
                Label(review.levelFeedback, systemImage: "lightbulb")
                    .font(.system(.subheadline)).foregroundStyle(Color.subtleText)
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

    private func versionCard(title: String, symbol: String, text: String, tint: Color) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(title, systemImage: symbol).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(tint)
                    Spacer()
                    Button {
                        UIPasteboard.general.string = text
                        Haptics.tap()
                        copied = text
                    } label: {
                        Image(systemName: copied == text ? "checkmark" : "doc.on.doc")
                    }
                    .tint(tint)
                    .accessibilityLabel(T("text.copy"))
                }
                Text(text)
                    .font(.system(.body, design: .default))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
    }

    private func row(_ correction: TextCorrection) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(correction.original).strikethrough().foregroundStyle(red)
                Image(systemName: "arrow.right").font(.caption).foregroundStyle(Color.subtleText)
                Text(correction.corrected).bold().foregroundStyle(green)
            }
            .font(.system(.subheadline, design: .default))
            Text(correction.errorKind.title + (correction.rule.isEmpty ? "" : " · " + correction.rule))
                .font(.system(.caption, weight: .semibold)).foregroundStyle(theme.accentSecondary)
            if !correction.explanation.isEmpty {
                Text(correction.explanation).font(.system(.footnote)).foregroundStyle(Color.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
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
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(question, systemImage: "questionmark.bubble.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.accentSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(parts.main)
                    .font(theme.font(.body))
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
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("ask.title"), systemImage: "bubble.left.and.text.bubble.right")
                    .font(theme.font(.headline, weight: .semibold))
                if busy {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(T("ask.busy")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                    }
                    .frame(minHeight: 44)
                } else if asksLeft > 0 {
                    Text(intro ?? T("ask.body")).font(.system(.subheadline)).foregroundStyle(Color.subtleText)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(suggestions, id: \.self) { suggestion in
                        Button { onAsk(suggestion) } label: {
                            Label(suggestion, systemImage: "arrow.turn.down.right")
                                .font(theme.font(.subheadline))
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.bordered)
                        .tint(theme.accentSecondary)
                    }
                    HStack(spacing: 8) {
                        TextField(T("ask.placeholder"), text: $text, axis: .vertical)
                            .lineLimit(1...4)
                            .focused($focused)
                            .submitLabel(.send)
                            .onSubmit(send)
                            .textFieldStyle(.roundedBorder)
                        Button(action: send) {
                            Image(systemName: "arrow.up.circle.fill").font(.title2)
                        }
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityLabel(T("ask.send"))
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
