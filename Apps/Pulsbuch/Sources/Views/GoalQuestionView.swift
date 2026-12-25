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

/// „Hat Ihr Arzt einen Zielbereich genannt?“ Drei übliche Ziele als Striche auf einer Skala, dazu ein eigener Wert oder später.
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
    /// Punkte je mmHg auf allen Karten.
    static let unit: CGFloat = 2.5

    let onBack: () -> Void
    let onContinue: () -> Void
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var choice: Choice?
    @State private var showsEditor = false

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            head
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("q.target.title")).font(Praxis.title()).kerning(-0.5).foregroundStyle(Praxis.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("q.target.sub")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                    Text(T("q.target.both")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink).padding(.top, 14)
                    if isLarge {
                        ForEach(Self.presets, id: \.systolicBelow) { row(.preset($0), "\($0.systolicBelow)/\($0.diastolicBelow)", nil) }
                    } else {
                        HStack(spacing: 10) { ForEach(Self.presets, id: \.systolicBelow) { card($0) } }
                    }
                    other
                    row(.later, T("q.target.unknown"), T("q.target.unknown.sub"))
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 24)
                .padding(.bottom, 32)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softEdges()
            Button {
                guard let choice else { return }
                people.setTarget(choice.target, for: Person.mainID)
                onContinue()
            } label: { Text(T("q.finish")) }
                .buttonStyle(ActionButtonStyle())
                .disabled(choice == nil)
                .accessibilityIdentifier("goal.continue")
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 12)
        }
        .readableWidth()
        .background(Praxis.paper.ignoresSafeArea())
        .sheet(isPresented: $showsEditor) {
            TargetEditor(person: Person(id: Person.mainID, name: "", target: choice?.target)) { choice = .other($0) }
        }
    }

    private var head: some View {
        HStack(spacing: 14) {
            Button(action: onBack) {
                Image(systemName: "chevron.left").font(.system(size: 18, weight: .medium)).foregroundStyle(Praxis.ink)
                    .frame(width: 44, height: 44)
                    .background(Praxis.card, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.back"))
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { _ in Capsule().fill(Praxis.ink).frame(height: 5) }
            }
            .accessibilityHidden(true)
        }
        .frame(minHeight: 56)
        .padding(.horizontal, Praxis.gutter)
    }

    /// Karte mit Strich vom oberen bis zum unteren Ziel. Höhere Ziele stehen höher.
    private func card(_ target: TargetRange) -> some View {
        let isOn = choice == .preset(target)
        let highest = Self.presets.map(\.systolicBelow).max() ?? 140
        let lowest = Self.presets.map(\.diastolicBelow).min() ?? 80
        let height = CGFloat(target.systolicBelow - target.diastolicBelow) * Self.unit
        return Button { pick(.preset(target)) } label: {
            VStack(alignment: .leading, spacing: 24) {
                SpanNumbers(systolic: target.systolicBelow, diastolic: target.diastolicBelow, size: 32, height: height, width: 12, gap: 11,
                            unit: Self.unit, color: Praxis.data)
                    .padding(.top, CGFloat(highest - target.systolicBelow) * Self.unit)
                    .frame(height: CGFloat(highest - lowest) * Self.unit, alignment: .top)
                RadioMark(isOn: isOn)
            }
            .padding(.horizontal, 13)
            .padding(.top, 21)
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
            .padding(.horizontal, 14)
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
        choice = value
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

private struct RadioMark: View {
    let isOn: Bool

    var body: some View {
        Circle().strokeBorder(isOn ? Praxis.ink : Praxis.radio, lineWidth: isOn ? 7 : 2)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }
}
