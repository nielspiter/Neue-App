import SwiftUI
import PhotoCore

/// Fragebogen als Seite aus dem eigenen Lernplan: Jede Frage ist eine verdeckte Stelle. Grün ist die gefragte, grau kommt noch,
/// beantwortete stehen offen mit Marker da und lassen sich antippen, um sie zu ändern.
struct PlanQuestions: View {
    let onFinish: (OnboardingAnswers) -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title3) private var stripHeight: CGFloat = 26
    @State private var answers: OnboardingAnswers
    @State private var index: Int
    /// Während der Streifen abgezogen wird, zählt kein zweiter Tipp.
    @State private var isMoving = false

    init(onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.onFinish = onFinish
        var saved = OnboardingStore.load()
        let questions = AppRecipe.questions
        // Weiter bei der ersten offenen Frage; sind alle beantwortet (Einführung noch einmal), von vorn.
        var start = Self.firstOpen(questions, saved) ?? 0
        // Nur für Bildschirmfotos: `-shotAt 1` beginnt bei der zweiten Frage, die davor sind beantwortet.
        let shot = UserDefaults.standard.integer(forKey: "shotAt")
        if shot > 0, shot < questions.count {
            for (i, question) in questions.enumerated() { saved[question.id] = i < shot ? Self.options(question).first?.id : nil }
            start = shot
        }
        _answers = State(initialValue: saved)
        _index = State(initialValue: start)
    }

    static func options(_ question: OnboardingQuestion) -> [OnboardingOption] {
        if case .choice(let options) = question.kind { return options }
        return []
    }

    static func firstOpen(_ questions: [OnboardingQuestion], _ answers: OnboardingAnswers) -> Int? {
        questions.firstIndex { answers[$0.id] == nil }
    }

    private var questions: [OnboardingQuestion] { AppRecipe.questions }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if typeSize.isAccessibilitySize { counter } else { sheet }
                if questions.indices.contains(index) {
                    page(questions[index])
                        .id(index)
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .topCover()
        .bogenHintergrund()
    }

    // MARK: Seite des Lernplans

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("plan.title"))
                .font(.system(.title3, design: .serif).weight(.semibold))
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 44)
                .accessibilityAddTraits(.isHeader)
            ForEach(questions.indices, id: \.self) { i in line(i) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Palette.margin)
        .padding(.vertical, 12)
        .background(Palette.card)
        .pageEdges()
        .overlay(alignment: .topTrailing) {
            if index > 0 { backButton.padding(12) }
        }
        .padding(.top, 8)
    }

    private func line(_ i: Int) -> some View {
        let question = questions[i]
        let answer = Self.options(question).first { $0.id == answers[question.id] }?.title
        return Button { go(to: i) } label: {
            HStack(spacing: 10) {
                Text(label(question.id)).fontWeight(i == index ? .semibold : .regular)
                ZStack(alignment: .leading) {
                    Text(AttributedString.marked(answer ?? " ", answer != nil))
                    Color.clear
                        .frame(width: 160, height: stripHeight)
                        .overlay {
                            StripShape(size: CGSize(width: 160, height: stripHeight), peeled: answer == nil ? 0 : 1, lifted: i == index && answer == nil,
                                       resting: i != index)
                        }
                }
                Spacer(minLength: 0)
            }
            .font(.system(.title3, design: .serif))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Palette.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(answer == nil || i == index)
        .accessibilityLabel(label(question.id))
        .accessibilityValue(answer ?? T("q.open"))
    }

    private func label(_ id: String) -> String {
        switch id {
        case "level": return T("q.line.level")
        case "exam": return T("plan.exam")
        default: return T("plan.minutes")
        }
    }

    /// Größte Schrift: nur der Stand, damit Frage und Antworten im ersten Bild stehen.
    private var counter: some View {
        HStack(spacing: 12) {
            if index > 0 { backButton }
            Text(String(format: CoreText.current("onboarding.counter"), locale: AppSprache.locale, index + 1, questions.count))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
        }
        .frame(minHeight: 44)
        .padding(.horizontal, Palette.margin)
        .padding(.top, 8)
    }

    private var backButton: some View {
        RoundButton(symbol: "chevron.left", label: CoreText.current("common.back")) { go(to: index - 1) }
    }

    // MARK: Frage

    private func page(_ question: OnboardingQuestion) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(question.title, size: typeSize.isAccessibilitySize ? 34 : 30)
            if let subtitle = question.subtitle {
                Text(subtitle).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            }
            VStack(spacing: 0) {
                ForEach(Self.options(question)) { option in row(option, question) }
            }
            // Antworten bleiben auch in größter Schrift kleiner als die Frage.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.top, 12)
            // Der Preis steht schon hier, nicht erst nach dem Fragebogen (Messlatte A2).
            if index == questions.count - 1, !core.purchases.hasAccess {
                Text(priceHint).font(.footnote).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 20)
            }
        }
        .padding(.horizontal, Palette.margin)
        .padding(.top, 24)
        .padding(.bottom, 24)
    }

    private func row(_ option: OnboardingOption, _ question: OnboardingQuestion) -> some View {
        let isChosen = answers[question.id] == option.id
        return Button { choose(option, question) } label: {
            HStack(spacing: 12) {
                Text(option.title).fontWeight(.semibold).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if isChosen { Image(systemName: "checkmark").font(.body.weight(.semibold)) }
            }
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 10)
            .frame(minHeight: 58)
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    private func choose(_ option: OnboardingOption, _ question: OnboardingQuestion) {
        guard !isMoving else { return }
        isMoving = true
        Haptics.tick()
        withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.4)) { answers[question.id] = option.id }
        // Nach jeder Frage speichern: Wer die App zwischendurch schließt, fängt nicht von vorn an.
        OnboardingStore.save(answers)
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 300 : 700))
            isMoving = false
            if index + 1 < questions.count { go(to: index + 1) } else { onFinish(answers) }
        }
    }

    private func go(to i: Int) {
        guard !isMoving, questions.indices.contains(i) else { return }
        withAnimation(.easeOut(duration: reduceMotion ? 0 : 0.25)) { index = i }
    }

    // MARK: Preis

    /// Derselbe Satz wie im Fragebogen des Kerns.
    private var priceHint: String {
        let purchases = core.purchases
        if let yearly = purchases.yearly {
            return priceText(yearly.displayPrice, "period.year", trial: purchases.trialDays(for: yearly))
        }
        if let monthly = purchases.monthly {
            return priceText(monthly.displayPrice, "period.month", trial: purchases.trialDays(for: monthly))
        }
        #if DEBUG
        // Bildschirmfotos: Im Simulator liefert Apple keinen Preis, dann steht der geplante da.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let sample = purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppSprache.locale))
            return priceText(sample, "period.year", trial: purchases.config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), locale: AppSprache.locale, core.gate.freeScans)
    }

    private func priceText(_ price: String, _ period: String, trial: Int) -> String {
        let free = core.gate.freeScans
        let unit = CoreText.current(period)
        if trial > 0 {
            return String(format: CoreText.current("onboarding.price.trial"), locale: AppSprache.locale, free, price, unit, trial)
        }
        return String(format: CoreText.current("onboarding.price"), locale: AppSprache.locale, free, price, unit)
    }
}
