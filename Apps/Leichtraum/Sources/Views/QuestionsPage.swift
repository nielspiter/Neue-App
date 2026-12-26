import StoreKit
import SwiftUI
import PhotoCore

/// Die zwei Fragen am Anfang: große Textzeilen mit Haarlinien, ein Tipp genügt. Ersetzt den Fragebogen des Kerns
/// und nutzt dessen Speicher, damit man nach einer Pause dort weitermacht, wo man war.
struct QuestionsPage: View {
    @Environment(CoreServices.self) private var core
    @AppStorage("core.onboarding.index") private var savedIndex = 0
    let questions: [OnboardingQuestion]
    let onFinish: (OnboardingAnswers) -> Void

    @State private var answers = OnboardingStore.load()
    @State private var index: Int
    /// Sperrt weitere Tipps, bis die nächste Frage da ist.
    @State private var isMoving = false

    init(questions: [OnboardingQuestion], onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.questions = questions
        self.onFinish = onFinish
        // `-shotQuestion 1` (nur Bildschirmfotos) beginnt bei der zweiten Frage.
        let defaults = UserDefaults.standard
        let shot = defaults.integer(forKey: "shotQuestion")
        let start = shot > 0 ? shot : defaults.integer(forKey: "core.onboarding.index")
        _index = State(initialValue: min(max(start, 0), max(questions.count - 1, 0)))
    }

    var body: some View {
        ScrollView {
            if questions.indices.contains(index) {
                page(questions[index])
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        // Jede Frage beginnt oben.
        .id(index)
        .transition(.opacity)
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .leichtPage()
    }

    private var header: some View {
        HStack(spacing: 14) {
            RoundButton(symbol: "chevron.left", label: CoreText.current("common.back"), action: back)
                .opacity(index > 0 ? 1 : 0)
                .disabled(index == 0)
                .accessibilityHidden(index == 0)
            HStack(spacing: 5) {
                ForEach(questions.indices, id: \.self) { step in
                    Capsule().fill(step <= index ? Style.ink : Style.line).frame(height: 5)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(CoreText.current("onboarding.progress"))
            .accessibilityValue("\(index + 1) / \(questions.count)")
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 8)
        .background(Style.page, ignoresSafeAreaEdges: .top)
    }

    private func page(_ question: OnboardingQuestion) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: question.title).padding(.top, 12)
            if let subtitle = question.subtitle {
                Text(subtitle).font(.body).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
            VStack(spacing: 0) {
                ForEach(options(question)) { option in
                    if option.id != options(question).first?.id { Hairline() }
                    AnswerLine(option: option, isOn: answers[question.id] == option.id) { choose(question, option) }
                }
            }
            .padding(.top, 20)
            // Der Preis steht schon hier, nicht erst nach den Fragen.
            if index == questions.count - 1, !core.purchases.hasAccess {
                Text(priceHint).font(.footnote).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 24)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Style.gutter)
        .padding(.bottom, 28)
    }

    private func options(_ question: OnboardingQuestion) -> [OnboardingOption] {
        if case .choice(let options) = question.kind { return options }
        return []
    }

    // MARK: Weiter und zurück

    private func choose(_ question: OnboardingQuestion, _ option: OnboardingOption) {
        guard !isMoving else { return }
        isMoving = true
        Haptics.tick()
        answers[question.id] = option.id
        // Nach jeder Frage speichern: Wer die App zwischendurch schließt, fängt nicht von vorn an.
        OnboardingStore.save(answers)
        Task { @MainActor in
            // Kurz warten, damit der Haken zu sehen ist.
            try? await Task.sleep(for: .milliseconds(280))
            isMoving = false
            if index + 1 < questions.count {
                savedIndex = index + 1
                withAnimation(.easeInOut(duration: 0.25)) { index += 1 }
            } else {
                savedIndex = 0
                onFinish(answers)
            }
        }
    }

    private func back() {
        guard index > 0, !isMoving else { return }
        Haptics.tap()
        savedIndex = index - 1
        withAnimation(.easeInOut(duration: 0.25)) { index -= 1 }
    }

    // MARK: Preis

    /// Derselbe Satz wie im Fragebogen des Kerns: Gratis-Fotos, Gratis-Tage, Preis von Apple.
    private var priceHint: String {
        let free = core.gate.freeScans
        if let product = core.purchases.yearly ?? core.purchases.monthly {
            let period = product.id == core.purchases.config.yearlyID ? "period.year" : "period.month"
            return price(free, product.displayPrice, CoreText.current(period), core.purchases.trialDays(for: product))
        }
        #if DEBUG
        // Automatische Bildschirmfotos: Apple liefert im Simulator keinen Preis, dann steht der geplante da.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let config = core.purchases.config
            return price(free, config.sampleYearlyPrice.formatted(.currency(code: "EUR")), CoreText.current("period.year"), config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), locale: Locale.current, free)
    }

    private func price(_ free: Int, _ amount: String, _ period: String, _ trial: Int) -> String {
        if trial > 0 {
            return String(format: CoreText.current("onboarding.price.trial"), locale: Locale.current, free, amount, period, trial)
        }
        return String(format: CoreText.current("onboarding.price"), locale: Locale.current, free, amount, period)
    }
}

/// Eine Antwort als große Textzeile, gewählt mit Haken rechts.
private struct AnswerLine: View {
    @ScaledMetric(relativeTo: .title2) private var unit: CGFloat = 1
    let option: OnboardingOption
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        // Platz für den Haken ist immer frei, damit beim Antippen nichts umbricht.
        let width = UIScreen.main.bounds.width - 2 * Style.gutter - 32
        let size = TitleFit.size(option.title, wanted: min(24 * unit, 44), width: width)
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.title).font(.system(size: size)).tracking(-0.02 * size).foregroundStyle(Style.ink)
                    if let subtitle = option.subtitle { Text(subtitle).font(.subheadline).foregroundStyle(Style.mute) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "checkmark").font(.system(size: 18, weight: .semibold)).foregroundStyle(Style.ink)
                    .frame(width: 20)
                    .opacity(isOn ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 68)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
