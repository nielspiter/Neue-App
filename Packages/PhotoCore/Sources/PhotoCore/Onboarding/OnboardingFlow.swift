import SwiftUI

/// Fragebogen: eine Frage pro Bildschirm, Fortschrittsbalken, große Antwort-Knöpfe.
public struct OnboardingFlow: View {
    @Environment(\.theme) private var theme
    let questions: [OnboardingQuestion]
    let minimumAge: Int?
    let onFinish: (OnboardingAnswers) -> Void

    @State private var answers: OnboardingAnswers
    @State private var index = 0
    @State private var forward = true
    @State private var blockedByAge = false

    public init(questions: [OnboardingQuestion], minimumAge: Int?, initial: OnboardingAnswers = OnboardingAnswers(), onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.questions = questions
        self.minimumAge = minimumAge
        self.onFinish = onFinish
        _answers = State(initialValue: initial)
    }

    private var visible: [OnboardingQuestion] { questions.filter { $0.isVisible(answers) } }
    private var current: OnboardingQuestion? { visible.indices.contains(index) ? visible[index] : nil }

    public var body: some View {
        VStack(spacing: 0) {
            header
            if blockedByAge, let minimumAge {
                AgeBlockedView(minimumAge: minimumAge) {
                    withAnimation { blockedByAge = false }
                }
            } else if let question = current {
                QuestionPage(question: question, answers: $answers, onAutoAdvance: next)
                    .id(question.id)
                    .transition(.asymmetric(
                        insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                        removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)
                    ))
                footer(for: question)
            }
        }
        .background(Color.screenBackground.ignoresSafeArea())
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: index)
    }

    private var header: some View {
        HStack(spacing: 14) {
            Button {
                Haptics.tap()
                forward = false
                if index > 0 { index -= 1 }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 40, height: 40)
                    .background(Color.cardBackground, in: Circle())
            }
            .opacity(index > 0 && !blockedByAge ? 1 : 0)
            .disabled(index == 0 || blockedByAge)
            .accessibilityLabel(L("common.back"))

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.15))
                    Capsule().fill(theme.gradient)
                        .frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: 8)
            .accessibilityLabel(L("onboarding.progress"))
            .accessibilityValue("\(Int(progress * 100)) %")
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 4)
        .tint(.primary)
    }

    private var progress: Double {
        guard !visible.isEmpty else { return 0 }
        return Double(index + 1) / Double(visible.count)
    }

    @ViewBuilder
    private func footer(for question: OnboardingQuestion) -> some View {
        let hideButton: Bool = { if case .choice = question.kind { return true } else { return false } }()
        VStack {
            if !hideButton {
                Button(index == visible.count - 1 ? L("onboarding.finish") : L("common.continue")) {
                    next()
                }
                .buttonStyle(.primary)
                .disabled(question.needsAnswer && answers[question.id] == nil)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .frame(minHeight: hideButton ? 16 : 80)
    }

    private func next() {
        guard let question = current else { return }
        Haptics.tap()
        if case .birthYear = question.kind, let minimumAge, let year = answers.int(question.id),
           !AgeGate.isOldEnough(birthYear: year, minimumAge: minimumAge) {
            withAnimation { blockedByAge = true }
            return
        }
        forward = true
        if index + 1 < visible.count {
            index += 1
        } else {
            onFinish(answers)
        }
    }
}

/// Inhalt einer einzelnen Frage.
struct QuestionPage: View {
    @Environment(\.theme) private var theme
    let question: OnboardingQuestion
    @Binding var answers: OnboardingAnswers
    let onAutoAdvance: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(question.title)
                        .font(theme.font(.largeTitle, weight: .bold))
                        .fixedSize(horizontal: false, vertical: true)
                    if let subtitle = question.subtitle {
                        Text(subtitle)
                            .font(theme.font(.body))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 18)
                content
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    @ViewBuilder
    private var content: some View {
        switch question.kind {
        case .info(let systemImage, let bullets):
            InfoContent(systemImage: systemImage, bullets: bullets)
        case .choice(let options):
            VStack(spacing: 12) {
                ForEach(options) { option in
                    OptionButton(option: option, selected: answers[question.id] == option.id) {
                        answers[question.id] = option.id
                        Haptics.tick()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { onAutoAdvance() }
                    }
                }
            }
        case .multiChoice(let options):
            VStack(spacing: 12) {
                ForEach(options) { option in
                    let selectedIDs = answers.list(question.id)
                    OptionButton(option: option, selected: selectedIDs.contains(option.id), multi: true) {
                        Haptics.tick()
                        var ids = selectedIDs
                        if option.id == "none" {
                            ids = ["none"]
                        } else {
                            ids.removeAll { $0 == "none" }
                            if let i = ids.firstIndex(of: option.id) { ids.remove(at: i) } else { ids.append(option.id) }
                        }
                        answers[question.id] = ids.isEmpty ? nil : ids.joined(separator: ",")
                    }
                }
            }
        case .number(let unit, let range, let step, let defaultValue):
            NumberInput(
                value: Binding(
                    get: { answers.double(question.id) ?? defaultValue(answers) },
                    set: { answers[question.id] = NumberInput.string($0, step: step) }
                ),
                unit: unit, range: range, step: step
            )
            .onAppear {
                if answers[question.id] == nil {
                    answers[question.id] = NumberInput.string(min(max(defaultValue(answers), range.lowerBound), range.upperBound), step: step)
                }
            }
        case .birthYear:
            let thisYear = Calendar.current.component(.year, from: .now)
            Picker("", selection: Binding(
                get: { answers.int(question.id) ?? thisYear - 25 },
                set: { answers[question.id] = String($0) }
            )) {
                ForEach((thisYear - 90...thisYear - 10).reversed(), id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            .onAppear {
                if answers[question.id] == nil { answers[question.id] = String(thisYear - 25) }
            }
        }
    }
}

struct InfoContent: View {
    @Environment(\.theme) private var theme
    let systemImage: String
    let bullets: [String]
    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Image(systemName: systemImage)
                .font(.system(size: 64, weight: .semibold))
                .foregroundStyle(theme.gradient)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .scaleEffect(appeared ? 1 : 0.6)
                .opacity(appeared ? 1 : 0)
            ForEach(Array(bullets.enumerated()), id: \.offset) { offset, bullet in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(theme.accent)
                        .font(.title3)
                    Text(bullet).font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)
                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15 + Double(offset) * 0.12), value: appeared)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { appeared = true }
        }
    }
}

struct OptionButton: View {
    @Environment(\.theme) private var theme
    let option: OnboardingOption
    let selected: Bool
    var multi = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                if let systemImage = option.systemImage {
                    Image(systemName: systemImage)
                        .font(.title3.weight(.semibold))
                        .frame(width: 30)
                        .foregroundStyle(selected ? theme.onAccent : theme.accent)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(option.title).font(theme.font(.headline, weight: .semibold))
                    if let subtitle = option.subtitle {
                        Text(subtitle)
                            .font(theme.font(.subheadline))
                            .foregroundStyle(selected ? theme.onAccent.opacity(0.85) : .secondary)
                    }
                }
                Spacer(minLength: 0)
                if multi {
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(selected ? theme.onAccent : .secondary)
                }
            }
            .foregroundStyle(selected ? theme.onAccent : .primary)
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                    .fill(selected ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.cardBackground))
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Große Zahl mit Plus/Minus und Schieberegler.
struct NumberInput: View {
    @Environment(\.theme) private var theme
    @Binding var value: Double
    let unit: String
    let range: ClosedRange<Double>
    let step: Double

    static func string(_ value: Double, step: Double) -> String {
        step < 1 ? String(format: "%.1f", value) : String(Int(value.rounded()))
    }

    var body: some View {
        VStack(spacing: 22) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(display)
                    .font(.system(size: 64, weight: .bold, design: theme.fontDesign))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: value))
                Text(unit).font(theme.font(.title2, weight: .semibold)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 12)

            HStack(spacing: 18) {
                stepButton("minus") { change(-step) }
                Slider(value: Binding(get: { value }, set: { value = ($0 / step).rounded() * step }), in: range)
                    .tint(theme.accent)
                stepButton("plus") { change(step) }
            }
        }
    }

    private var display: String {
        step < 1 ? value.formatted(.number.precision(.fractionLength(1))) : value.formatted(.number.precision(.fractionLength(0)))
    }

    private func change(_ delta: Double) {
        Haptics.tick()
        withAnimation(.snappy) { value = min(max(value + delta, range.lowerBound), range.upperBound) }
    }

    private func stepButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .frame(width: 48, height: 48)
                .background(theme.accent.opacity(0.12), in: Circle())
                .foregroundStyle(theme.accent)
        }
        .buttonRepeatBehavior(.enabled)
    }
}
