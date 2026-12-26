import StoreKit
import SwiftUI
import PhotoCore

/// Die beiden Fragen nach der Begrüßung, wie auf Papier: Antworten als Zeilen, die gewählte ist eingekringelt.
/// Dieselben Fragen, dieselbe Speicherung und derselbe Preishinweis wie im Fragebogen des Kerns, nur ohne Kästen.
struct QuestionsPage: View {
    /// Bei welcher Frage der Nutzer zuletzt war; mit dem Vorsatz der App, damit „Alle Daten löschen“ auch das löscht.
    static let indexKey = "wandklar.question"

    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(QuestionsPage.indexKey) private var index = 0
    @State private var answers = OnboardingStore.load()
    /// Verhindert doppeltes Weiterspringen, wenn eine Antwort schnell zweimal angetippt wird.
    @State private var isMoving = false
    let questions: [OnboardingQuestion]
    let finishTitle: String
    let onFinish: () -> Void

    private var position: Int { min(max(index, 0), max(questions.count - 1, 0)) }

    var body: some View {
        Group {
            if questions.indices.contains(position) { page(questions[position]).id(position) }
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if questions.indices.contains(position) { bottom(questions[position]) }
        }
        .wandBackground()
        .onAppear(perform: prepareShot)
    }

    private func page(_ question: OnboardingQuestion) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: question.title)
                if let subtitle = question.subtitle {
                    Text(subtitle).font(Style.text(17)).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }
                rows(question).padding(.top, 14)
                // Bei großer Schrift rollt der Hinweis mit, sonst nähme er den Antworten den Platz.
                if showsPrice, typeSize.isAccessibilitySize { priceText.padding(.top, 20) }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 10)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func rows(_ question: OnboardingQuestion) -> some View {
        let options = Self.options(question)
        let chosen = answers.list(question.id)
        return VStack(spacing: 0) {
            ForEach(options) { option in
                Button { tap(option, in: question) } label: {
                    CheckRow(title: option.title, checked: chosen.contains(option.id), last: option.id == options.last?.id, ringed: true)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("question.\(option.id)")
            }
        }
    }

    /// Links zurück (erst ab der zweiten Frage), rechts „2 von 2“.
    private var topBar: some View {
        HStack {
            if position > 0 {
                RoundButton(symbol: "chevron.left", label: CoreText.current("common.back")) { move(to: position - 1) }
            }
            Spacer(minLength: 0)
            Text(String(format: CoreText.current("onboarding.counter"), position + 1, questions.count))
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute).monospacedDigit()
        }
        .frame(minHeight: 44)
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 6)
        .background(Style.paper)
    }

    /// Der Preis steht schon bei der letzten Frage (Messlatte A2). Eine einfache Auswahl geht ohne Knopf weiter.
    @ViewBuilder private func bottom(_ question: OnboardingQuestion) -> some View {
        if Self.isMultiple(question) {
            VStack(alignment: .leading, spacing: 12) {
                if showsPrice, !typeSize.isAccessibilitySize { priceText }
                Button(position == questions.count - 1 ? finishTitle : CoreText.current("common.continue")) { advance() }
                    .buttonStyle(.chalkPrimary)
                    .disabled(answers[question.id] == nil)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 10)
            .background(Style.paper)
        }
    }

    // MARK: Ablauf

    private func tap(_ option: OnboardingOption, in question: OnboardingQuestion) {
        guard !isMoving else { return }
        Haptics.tick()
        guard Self.isMultiple(question) else {
            answers[question.id] = option.id
            isMoving = true
            Task { @MainActor in
                // Kurz stehen lassen, damit der Kringel um die Antwort zu sehen ist.
                try? await Task.sleep(for: .milliseconds(320))
                isMoving = false
                advance()
            }
            return
        }
        let ids = Self.selection(answers.list(question.id), tapping: option, options: Self.options(question))
        answers[question.id] = ids.isEmpty ? nil : ids.joined(separator: ",")
    }

    /// „Nichts davon“ und die anderen Antworten schließen sich aus; nochmals antippen nimmt eine Antwort zurück.
    static func selection(_ current: [String], tapping option: OnboardingOption, options: [OnboardingOption]) -> [String] {
        if option.isExclusive { return current == [option.id] ? [] : [option.id] }
        let exclusive = Set(options.filter(\.isExclusive).map(\.id))
        var next = Set(current).subtracting(exclusive)
        if next.contains(option.id) { next.remove(option.id) } else { next.insert(option.id) }
        return options.map(\.id).filter(next.contains)
    }

    private func advance() {
        // Nach jeder Frage speichern: Wer die App zwischendurch schließt, fängt nicht von vorn an.
        OnboardingStore.save(answers)
        if position + 1 < questions.count {
            move(to: position + 1)
        } else {
            index = 0
            onFinish()
        }
    }

    private func move(to next: Int) {
        if reduceMotion { index = next } else { withAnimation(.easeInOut(duration: 0.25)) { index = next } }
    }

    private static func options(_ question: OnboardingQuestion) -> [OnboardingOption] {
        switch question.kind {
        case .choice(let options), .multiChoice(let options): return options
        default: return []
        }
    }

    private static func isMultiple(_ question: OnboardingQuestion) -> Bool {
        if case .choice = question.kind { return false }
        return true
    }

    // MARK: Preis

    private var showsPrice: Bool { position == questions.count - 1 && !core.purchases.hasAccess }

    private var priceText: some View {
        Text(priceHint).font(Style.label()).foregroundStyle(Style.mute).fixedSize(horizontal: false, vertical: true)
    }

    private var priceHint: String {
        let free = core.gate.freeScans, purchases = core.purchases
        if let product = purchases.yearly {
            return hint(free: free, price: product.displayPrice, trial: purchases.trialDays(for: product))
        }
        #if DEBUG
        // Bildschirmfotos: Im Simulator liefert Apple keinen Preis, dann steht der geplante da.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let price = purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLanguage.locale))
            return hint(free: free, price: price, trial: purchases.config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), free)
    }

    private func hint(free: Int, price: String, trial: Int) -> String {
        let year = CoreText.current("period.year")
        if trial > 0 { return String(format: CoreText.current("onboarding.price.trial"), free, price, year, trial) }
        return String(format: CoreText.current("onboarding.price"), free, price, year)
    }

    /// Nur für Bildschirmfotos: `-shotQuestion 1` beginnt bei der zweiten Frage, `-shotAnswer kids` kringelt eine Antwort ein.
    private func prepareShot() {
        #if DEBUG
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "shotQuestion") != nil { index = defaults.integer(forKey: "shotQuestion") }
        if let answer = defaults.string(forKey: "shotAnswer"), questions.indices.contains(position) { answers[questions[position].id] = answer }
        #endif
    }
}
