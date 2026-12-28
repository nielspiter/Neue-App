import SwiftUI
import PhotoCore

/// Die Frage am Anfang als eigene Seite (mehrere gehen auch): oben das Beispiel, das beim Haushalt sofort zeigt, für wen es giftig ist,
/// darunter vier große Flächen, jede ganz antippbar. Speichert wie der Fragebogen des Kerns (`OnboardingStore`, Stand nach jeder Frage).
struct QuestionsPage: View {
    let questions: [OnboardingQuestion]
    let finishTitle: String
    let onFinish: (OnboardingAnswers) -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var answers = OnboardingStore.load()
    @State private var index: Int

    private static let indexKey = "core.onboarding.index"

    init(questions: [OnboardingQuestion], finishTitle: String, onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.questions = questions
        self.finishTitle = finishTitle
        self.onFinish = onFinish
        // `-shotQuestion 1` beginnt für Bildschirmfotos bei der zweiten Frage; sonst dort weiter, wo man zuletzt war.
        let saved = UserDefaults.standard
        let shot = saved.integer(forKey: "shotQuestion")
        let start = shot > 0 ? shot : saved.integer(forKey: Self.indexKey)
        _index = State(initialValue: min(max(start, 0), max(questions.count - 1, 0)))
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var question: OnboardingQuestion { questions[index] }
    private var isLast: Bool { index == questions.count - 1 }
    private var chosen: [String] { answers.list(question.id) }

    private var options: [OnboardingOption] {
        if case .multiChoice(let options) = question.kind { return options }
        return []
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge {
                        if index > 0 { back(onPhoto: false).padding(.leading, 20).padding(.top, proxy.safeAreaInsets.top + 8) }
                    } else {
                        picture.frame(minHeight: 190, maxHeight: .infinity)
                            .overlay(alignment: .topLeading) {
                                if index > 0 { back(onPhoto: true).padding(.leading, 16).padding(.top, proxy.safeAreaInsets.top + 8) }
                            }
                    }
                    words.padding(.top, isLarge && index == 0 ? proxy.safeAreaInsets.top + 12 : 18)
                    choices.padding(.top, 16)
                    if isLarge { actions.padding(.top, 20) }
                }
                .padding(.bottom, 16)
                .frame(minHeight: proxy.size.height + proxy.safeAreaInsets.top, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .top) { TopVeil(height: proxy.safeAreaInsets.top + 12) }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge { actions.padding(.top, 8).padding(.bottom, 12).bottomBarBackground() }
        }
        .herbSheet()
    }

    // MARK: Foto

    /// Giftangaben des Beispiels, aber nur für die, die gerade angetippt sind. Für niemanden steht dort nichts, nie „ungiftig“.
    private var warnings: [(level: ToxicLevel, text: String)] {
        guard question.id == "household" else { return [] }
        let all = DemoGarden.toxicity(0)
        let shown = Toxicity(humans: chosen.contains("kids") ? all.humans : .safe,
                             dogs: chosen.contains("dog") ? all.dogs : .safe,
                             cats: chosen.contains("cat") ? all.cats : .safe,
                             note: "", source: "")
        return Household.statements(shown, members: chosen)
    }

    private var picture: some View {
        WaterPhoto(image: PhotoCache.demo("demo-scan"), level: nil)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    ExamplePill()
                    Text(T("q.welcome.l1")).herbFont(28).lineLimit(1).minimumScaleFactor(0.5).foregroundStyle(.white)
                    ForEach(warnings, id: \.text) { item in ToxicShield(level: item.level, text: item.text) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            }
            .accessibilityElement(children: .combine)
    }

    // MARK: Frage

    private var words: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Bei einer einzigen Frage gibt es keinen Fortschritt zu zeigen.
            if questions.count > 1 {
                HStack(spacing: 5) {
                    ForEach(questions.indices, id: \.self) { step in
                        Capsule().fill(step <= index ? Herb.jade : Herb.line).frame(width: 28, height: 5)
                    }
                }
                .padding(.bottom, 4)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(coreText("onboarding.progress"))
                .accessibilityValue("\(index + 1)/\(questions.count)")
            }
            PageTitle(question.title)
            if let subtitle = question.subtitle {
                Text(subtitle).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute).fixedSize(horizontal: false, vertical: true)
            }
            Text(coreText("onboarding.multiple")).font(HerbFont.scaled(15)).foregroundStyle(Herb.mute)
        }
        .padding(.horizontal, 20)
    }

    private var choices: some View {
        VStack(spacing: 8) {
            ForEach(options) { option in choice(option) }
        }
        .padding(.horizontal, 20)
    }

    private func choice(_ option: OnboardingOption) -> some View {
        let isOn = chosen.contains(option.id)
        return Button { toggle(option) } label: {
            HStack(spacing: 12) {
                Text(option.title).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "checkmark").opacity(isOn ? 1 : 0).accessibilityHidden(true)
            }
            .font(HerbFont.scaled(17, weight: .semibold))
            .foregroundStyle(isOn ? Herb.onJade : Herb.ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .frame(minHeight: 60)
            .background(RoundedRectangle(cornerRadius: Herb.radius, style: .continuous).fill(isOn ? Herb.jade : Herb.card))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// „Niemand davon“ verdrängt alle anderen und umgekehrt; noch einmal tippen nimmt die Wahl zurück.
    private func toggle(_ option: OnboardingOption) {
        Haptics.tick()
        var ids = chosen
        if option.isExclusive {
            ids = ids == [option.id] ? [] : [option.id]
        } else {
            let exclusive = Set(options.filter(\.isExclusive).map(\.id))
            ids.removeAll { exclusive.contains($0) }
            if let found = ids.firstIndex(of: option.id) { ids.remove(at: found) } else { ids.append(option.id) }
        }
        withAnimation(.easeInOut(duration: 0.2)) { answers[question.id] = ids.isEmpty ? nil : ids.joined(separator: ",") }
    }

    // MARK: Knöpfe

    private func back(onPhoto: Bool) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut) { index -= 1 }
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(onPhoto ? Color.white : Herb.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(onPhoto ? Herb.shade.opacity(0.62) : Herb.card))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(coreText("common.back"))
    }

    private var actions: some View {
        VStack(spacing: 6) {
            Button(action: next) { Text(isLast ? finishTitle : coreText("common.continue")) }
                .buttonStyle(BlockButtonStyle())
                .disabled(chosen.isEmpty)
            // Der Preis steht schon hier, nicht erst nach den Fragen (Messlatte A2).
            if isLast, !core.purchases.hasAccess {
                Text(priceHint)
                    .font(HerbFont.scaled(13))
                    .foregroundStyle(Herb.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 20)
    }

    private func next() {
        Haptics.tap()
        OnboardingStore.save(answers)
        if isLast {
            UserDefaults.standard.set(0, forKey: Self.indexKey)
            onFinish(answers)
        } else {
            withAnimation(.easeInOut) { index += 1 }
            UserDefaults.standard.set(index, forKey: Self.indexKey)
        }
    }

    /// Derselbe Satz wie im Fragebogen des Kerns: Preis und Testzeit kommen von Apple, ohne Antwort steht kein Betrag da.
    private var priceHint: String {
        let free = core.config.freeScans
        let purchases = core.purchases
        if let product = purchases.yearly ?? purchases.monthly {
            let period = coreText(purchases.yearly == nil ? "period.month" : "period.year")
            let trial = purchases.trialDays(for: product)
            if trial > 0 { return coreText("onboarding.price.trial", free, product.displayPrice, period, trial) }
            return coreText("onboarding.price", free, product.displayPrice, period)
        }
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let sample = purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(PlantLanguage.locale))
            return coreText("onboarding.price.trial", free, sample, coreText("period.year"), purchases.config.trialDays)
        }
        #endif
        return coreText("onboarding.price.free", free)
    }
}
