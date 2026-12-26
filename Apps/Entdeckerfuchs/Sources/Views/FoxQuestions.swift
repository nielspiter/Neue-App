import SwiftUI
import PhotoCore

/// Die drei Fragen an die Eltern in der Welt des Fuchses: Er sitzt auf der Wiese und hört zu, Frage und Antworten liegen in der
/// Kammer darunter. Antworten und Stand werden dort gespeichert, wo auch der Kern sie sucht.
struct FoxQuestions: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let questions: [OnboardingQuestion]
    let onFinish: () -> Void

    @State private var answers = OnboardingStore.load()
    @State private var index = FoxQuestions.startIndex

    private static let indexKey = "core.onboarding.index"

    /// Weiter, wo die Eltern zuletzt waren. Bildschirmfotos: `-shotQuestion 2` zeigt die dritte Frage.
    private static var startIndex: Int {
        ShotArgs.string("shotQuestion").flatMap { Int($0) } ?? UserDefaults.standard.integer(forKey: indexKey)
    }

    private var safeIndex: Int { min(max(index, 0), max(questions.count - 1, 0)) }

    var body: some View {
        VStack(spacing: 0) {
            header
            if questions.indices.contains(safeIndex) {
                page(questions[safeIndex])
            }
        }
        .topBar(.burrowSky)
        .background { SkyAndEarth() }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(spacing: 14) {
            if safeIndex > 0 {
                Button(action: back) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color.foxInk)
                        .frame(width: 44, height: 44)
                        .background(Color.foxSky, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(C("common.back"))
            }
            progressBar
        }
        .frame(height: 44)
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(Color.burrowSky)
    }

    /// Je Frage ein Abschnitt. Die noch offenen sind bis zum rechten Rand zu sehen.
    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(questions.indices, id: \.self) { step in
                Capsule()
                    .fill(step <= safeIndex ? Color.foxOrange : Color.stone)
                    .frame(height: 8)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(C("onboarding.progress"))
        .accessibilityValue(C("onboarding.counter", safeIndex + 1, questions.count))
    }

    // MARK: Frage

    private func page(_ question: OnboardingQuestion) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                stage
                room(question)
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
            }
            .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -400) }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .background(Color.earth)
        .id(question.id)
        .safeAreaInset(edge: .bottom, spacing: 0) { footer(question) }
    }

    /// Bei jeder Frage tut der Fuchs etwas anderes: Er hört zu, schnuppert an einem Fund, und beim Vorlesen erzählt er selbst.
    private var stage: some View {
        let big = typeSize.isAccessibilitySize
        let sniffs = safeIndex == 1
        let pose: FoxView.Pose = sniffs ? .sniff : safeIndex == 0 ? .sit : .wave
        let width: CGFloat = sniffs ? 150 : 104
        return HillStage(height: big ? 52 : 160) {
            if !big {
                HStack(alignment: .bottom, spacing: 0) {
                    FoxView(pose: pose, width: width, look: CGPoint(x: 0.4, y: 0.6), mood: safeIndex == 2 ? .amazed : .calm)
                        .padding(.bottom, -1)
                    if sniffs, let find = HeroStickers.image("dandelion") {
                        StickerImage(image: find, size: 84, alignment: .bottom, grounded: true)
                    }
                }
            }
        }
    }

    private func room(_ question: OnboardingQuestion) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text(question.title)
                    .font(.fox(.title, .heavy))
                    .accessibilityAddTraits(.isHeader)
                if let subtitle = question.subtitle {
                    Text(subtitle).font(.fox(.body, .medium))
                }
                if isMulti(question) {
                    Text(C("onboarding.multiple")).font(.fox(.subheadline, .bold))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            VStack(spacing: 10) {
                ForEach(options(question)) { option in row(option, in: question) }
            }
        }
        .foregroundStyle(Color.foxInk)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 32)
        .padding(.bottom, 26)
        .chamber(seed: 3)
    }

    private func row(_ option: OnboardingOption, in question: OnboardingQuestion) -> some View {
        let multi = isMulti(question)
        let active = answers.list(question.id).contains(option.id)
        let ink = active ? Color.white : Color.foxInk
        let mark = active ? "checkmark.square.fill" : "square"
        return Button { choose(option, in: question) } label: {
            HStack(spacing: 14) {
                if let symbol = option.systemImage {
                    Image(systemName: symbol)
                        .font(.fox(.title3, .semibold))
                        .foregroundStyle(active ? Color.white : Color.foxAccentText)
                        .frame(width: 30)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.title).font(.fox(.headline, .bold))
                    if let subtitle = option.subtitle {
                        Text(subtitle).font(.fox(.subheadline, .medium))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if multi {
                    Image(systemName: mark).font(.fox(.title3, .semibold)).accessibilityHidden(true)
                }
            }
            .foregroundStyle(ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .background(active ? Color.foxOrange : Color.foxSky, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(active ? [.isSelected, .isButton] : [.isButton])
    }

    // MARK: Fuß

    /// Eine einzelne Antwort führt von selbst weiter, nur die Mehrfachauswahl braucht einen Knopf. Preise stehen hier nie.
    @ViewBuilder private func footer(_ question: OnboardingQuestion) -> some View {
        let isLast = safeIndex == questions.count - 1
        if isMulti(question) || isLast {
            EarthFooter(spacing: 8) {
                if isMulti(question) {
                    Button(isLast ? T("q.finish") : C("common.continue")) { next(from: question.id) }
                        .buttonStyle(FoxButtonStyle())
                        .disabled(answers[question.id] == nil)
                }
                if isLast {
                    Text(T("q.free", AppRecipe.freePerDay))
                        .font(.fox(.callout, .bold))
                        .foregroundStyle(Color.foxInk)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                }
            }
        }
    }

    // MARK: Ablauf

    private func isMulti(_ question: OnboardingQuestion) -> Bool {
        if case .multiChoice = question.kind { return true }
        return false
    }

    private func options(_ question: OnboardingQuestion) -> [OnboardingOption] {
        switch question.kind {
        case .choice(let list), .multiChoice(let list): return list
        default: return []
        }
    }

    private func choose(_ option: OnboardingOption, in question: OnboardingQuestion) {
        Haptics.tick()
        guard isMulti(question) else {
            answers[question.id] = option.id
            // Kurz zeigen, was gewählt ist.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { next(from: question.id) }
            return
        }
        var chosen = answers.list(question.id)
        if let place = chosen.firstIndex(of: option.id) { chosen.remove(at: place) } else { chosen.append(option.id) }
        answers[question.id] = chosen.isEmpty ? nil : chosen.joined(separator: ",")
    }

    /// `id` schützt vor doppeltem Weiterspringen, wenn eine Antwort schnell zweimal angetippt wird.
    private func next(from id: String) {
        guard questions.indices.contains(safeIndex), questions[safeIndex].id == id else { return }
        OnboardingStore.save(answers)
        if safeIndex + 1 < questions.count {
            move(to: safeIndex + 1)
        } else {
            UserDefaults.standard.set(0, forKey: Self.indexKey)
            withAnimation(.easeInOut) { onFinish() }
        }
    }

    private func back() {
        Haptics.tap()
        move(to: safeIndex - 1)
    }

    private func move(to step: Int) {
        withAnimation(.easeInOut(duration: 0.25)) { index = step }
        UserDefaults.standard.set(step, forKey: Self.indexKey)
    }
}
