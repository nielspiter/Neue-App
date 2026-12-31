import SwiftUI
import PhotoCore

/// Nach den Fragen des Kerns: erst das Ziel, dann der Plan.
struct StartView: View {
    let onContinue: () -> Void
    @AppStorage(GoalQuestionView.askedKey) private var isAsked = false

    /// Nur für automatische Bildschirmfotos: `-shotPlan YES` zeigt gleich den Plan.
    private var showsPlan: Bool {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotPlan") { return true }
        #endif
        return isAsked
    }

    var body: some View {
        if showsPlan {
            PlanView(onContinue: onContinue)
        } else {
            GoalQuestionView(onBack: { Self.backToQuestions() }, onContinue: { isAsked = true })
        }
    }

    /// Zurück zur letzten Frage des Kerns.
    static func backToQuestions() {
        UserDefaults.standard.set(1, forKey: "core.onboarding.index")
        UserDefaults.standard.set(0, forKey: "core.stage")
    }
}

/// „Hat Ihr Arzt ein Ziel genannt?“ Drei übliche Ziele, jedes als zwei Obergrenzen, dazu ein eigener Wert oder später.
/// Nichts ist vorgewählt: Das Ziel kommt aus der Praxis, nicht von der App.
struct GoalQuestionView: View {
    static let askedKey = "pulsbuch.goalAsked"

    enum Choice: Equatable {
        case preset(TargetRange)
        case other(TargetRange)
        case later

        var target: TargetRange? {
            switch self {
            case .preset(let target), .other(let target): return target
            case .later: return nil
            }
        }
    }

    static let presets = [TargetRange(systolicBelow: 130, diastolicBelow: 80), TargetRange(systolicBelow: 135, diastolicBelow: 85),
                          TargetRange(systolicBelow: 140, diastolicBelow: 90)]

    let onBack: () -> Void
    let onContinue: () -> Void
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var choice: Choice?
    /// Das gewählte Ziel über 135/85 gilt laut Praxis für zu Hause.
    @State private var isConfirmed = false
    @State private var showsEditor = false
    /// Neue Gestaltung: eigene Seite zu einem Ziel, das sich zu Hause nicht vergleichen lässt.
    @State private var showsPractice = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        VStack(spacing: 0) {
            if showsPractice, let target = choice?.target {
                head(onBack: { show(practice: false) })
                BoldPracticePage(target: target, onOther: { show(practice: false) }, onContinue: finish)
            } else {
                question
            }
        }
        .readableWidth()
        .background(Praxis.paper.ignoresSafeArea())
        .onAppear {
            #if DEBUG
            // Nur für automatische Bildschirmfotos: `-shotGoal 140` wählt eine Karte vor, `-shotPractice YES` öffnet die Seite dazu.
            let wanted = UserDefaults.standard.integer(forKey: "shotGoal")
            if let target = Self.presets.first(where: { $0.systolicBelow == wanted }) { choice = .preset(target) }
            if isBold, UserDefaults.standard.bool(forKey: "shotPractice"), BoldPracticePage.isNeeded(choice?.target) { showsPractice = true }
            #endif
        }
        .sheet(isPresented: $showsEditor) {
            TargetEditor(person: Person(id: Person.mainID, name: "", target: choice?.target?.confirmed(isConfirmed))) {
                choice = .other($0.confirmed(false))
                isConfirmed = $0.forHome == true
            }
        }
    }

    private func show(practice: Bool) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { showsPractice = practice }
    }

    private func finish() {
        guard let choice else { return }
        people.setTarget(choice.target?.confirmed(isConfirmed), for: Person.mainID)
        onContinue()
    }

    private var question: some View {
        VStack(spacing: 0) {
            head(onBack: onBack)
            // Der Knopf steht immer unten, auch wenn unter den Karten der Hinweis zum Praxisziel dazukommt.
            FittingPage(sizes: [8], isPinned: true) { top in
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("q.target.title")).font(Praxis.title(28)).kerning(-0.5).foregroundStyle(Praxis.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("q.target.home")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                        .accessibilityIdentifier("goal.home")
                    Text(T("q.target.sub")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    Text(T("q.target.both")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink).padding(.top, 8)
                    if isLarge {
                        ForEach(Self.presets, id: \.systolicBelow) { row(.preset($0), "\($0.systolicBelow)/\($0.diastolicBelow)", nil) }
                    } else {
                        HStack(spacing: 10) { ForEach(Self.presets, id: \.systolicBelow) { card($0) } }
                    }
                    if case .preset(let target)? = choice { practiceNote(target) }
                    other
                    if case .other(let target)? = choice { practiceNote(target) }
                    row(.later, T("q.target.unknown"), T("q.target.unknown.sub"))
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, top)
                .padding(.bottom, 12)
            } foot: {
                Button {
                    if isBold, BoldPracticePage.isNeeded(choice?.target) { show(practice: true) } else { finish() }
                } label: { Text(T("q.finish")) }
                    .buttonStyle(ActionButtonStyle())
                    .disabled(choice == nil)
                    .accessibilityIdentifier("goal.continue")
                    .padding(.horizontal, Praxis.gutter)
                    .padding(.vertical, 12)
            }
        }
    }

    /// Gilt ein Ziel zu Hause nicht ohne Weiteres, steht das direkt unter der Wahl, die es betrifft. In der neuen Gestaltung hat ein Ziel, das
    /// sich nicht bestätigen lässt, dafür nach „Weiter“ eine eigene Seite.
    @ViewBuilder
    private func practiceNote(_ target: TargetRange) -> some View {
        if target.isAboveHomeLimit, !(isBold && BoldPracticePage.isNeeded(target)) {
            PracticeGoalConfirm(target: target, isConfirmed: $isConfirmed)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Praxis.soft, in: RoundedRectangle(cornerRadius: Praxis.radius))
                .transition(.opacity)
        }
    }

    private func head(onBack: @escaping () -> Void) -> some View {
        HStack(spacing: 14) {
            BackButton(action: onBack)
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { _ in Capsule().fill(Praxis.ink).frame(height: 5) }
            }
            .accessibilityHidden(true)
        }
        .frame(minHeight: 56)
        .padding(.horizontal, Praxis.gutter)
    }

    private static let cardInset: CGFloat = 13

    /// Karte mit zwei Obergrenzen: In jeder Zielzone steht ihre Zahl. Kein Strich dazwischen, das sähe aus wie ein Bereich.
    private func card(_ target: TargetRange) -> some View {
        let isOn = choice == .preset(target)
        return Button { pick(.preset(target)) } label: {
            VStack(alignment: .leading, spacing: 8) {
                GoalLimit(value: target.systolicBelow, size: 36)
                GoalLimit(value: target.diastolicBelow, size: 36)
                // Auf derselben Kante wie die Zahlen darüber und die Kreise der Zeilen darunter.
                RadioMark(isOn: isOn).padding(.leading, GoalLimit.inset)
            }
            .padding(.horizontal, Self.cardInset)
            .padding(.top, 14)
            .padding(.bottom, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .modifier(ChoiceCard(isOn: isOn))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(target.text)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { pick(.preset(target)) }
        .accessibilityIdentifier("goal.\(target.systolicBelow)")
    }

    private var other: some View {
        var own: TargetRange?
        if case .other(let target)? = choice { own = target }
        return choiceRow(isOn: own != nil, title: T("q.target.other"), detail: own?.text ?? T("q.target.other.sub")) { showsEditor = true }
    }

    private func row(_ value: Choice, _ title: String, _ detail: String?) -> some View {
        choiceRow(isOn: choice == value, title: title, detail: detail) { pick(value) }
    }

    private func choiceRow(isOn: Bool, title: String, detail: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                RadioMark(isOn: isOn)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                    if let detail { Text(detail).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute) }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.leading, isLarge ? 14 : Self.cardInset + GoalLimit.inset)
            .padding(.trailing, 14)
            .padding(.vertical, 12)
            .frame(minHeight: 66)
            .modifier(ChoiceCard(isOn: isOn))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func pick(_ value: Choice) {
        Haptics.tick()
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
            if choice != value { isConfirmed = false }
            choice = value
        }
    }
}

private struct ChoiceCard: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        content
            .background(Praxis.card, in: RoundedRectangle(cornerRadius: Praxis.radius))
            .overlay { if isOn { RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(Praxis.ink, lineWidth: 2) } }
            .contentShape(Rectangle())
    }
}

/// Auswahlkreis: gefüllter Ring = gewählt. Auch bei den Preisen.
struct RadioMark: View {
    let isOn: Bool

    var body: some View {
        Circle().strokeBorder(isOn ? Praxis.ink : Praxis.radio, lineWidth: isOn ? 7 : 2)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }
}
