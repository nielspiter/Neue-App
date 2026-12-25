import SwiftUI
import StoreKit
import PhotoCore

/// Fragen am Anfang: Jede Antwort steht auf einem Brett, das gewählte Brett wird schwarz. Was jemand nicht verträgt, ist durchgestrichen.
/// Das Brett oben zeigt, wie weit man ist.
struct KitchenQuestions: View {
    @Environment(CoreServices.self) private var core
    @AppStorage("restlos.question") private var storedIndex = 0
    @State private var answers = OnboardingStore.load()
    @State private var index: Int

    let questions: [OnboardingQuestion]
    /// Zurück vor der ersten Frage.
    let onBack: () -> Void
    let onDone: () -> Void

    init(questions: [OnboardingQuestion], onBack: @escaping () -> Void, onDone: @escaping () -> Void) {
        self.questions = questions
        self.onBack = onBack
        self.onDone = onDone
        // Weiter bei der Frage vom letzten Mal; `-shotQuestion 1` beginnt für Bildschirmfotos bei der zweiten.
        let shot = UserDefaults.standard.integer(forKey: "shotQuestion")
        let start = shot > 0 ? shot : UserDefaults.standard.integer(forKey: "restlos.question")
        _index = State(initialValue: min(max(start, 0), max(questions.count - 1, 0)))
    }

    private var isLast: Bool { index >= questions.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            header
            if questions.indices.contains(index) {
                page(questions[index])
                    .id(index)
                    .transition(.opacity)
            }
        }
        .seite()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                RunderKnopf(symbol: "chevron.left", label: CoreText.current("common.back"), action: back)
                Text(T("balance.of", index + 1, questions.count)).foregroundStyle(Kante.grau)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Kante.rand)
            FortschrittsBrett(fertig: index + 1, alle: questions.count)
        }
        .padding(.top, 8)
    }

    private func page(_ question: OnboardingQuestion) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(text: question.title).padding(.horizontal, Kante.rand).padding(.top, 28)
                if let subtitle = question.subtitle {
                    Text(subtitle).font(.subheadline).foregroundStyle(Kante.grau)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Kante.rand)
                        .padding(.top, 10)
                }
                VStack(spacing: 4) { options(question) }.padding(.top, 20)
                if isLast, !core.purchases.hasAccess {
                    Text(priceHint).font(.subheadline).foregroundStyle(Kante.grau)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Kante.rand)
                        .padding(.top, 28)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if case .multiChoice = question.kind {
                Button(CoreText.current("common.continue")) { next(from: question.id) }
                    .buttonStyle(KantenKnopf())
                    .disabled(answers[question.id] == nil)
                    .padding(.horizontal, Kante.rand)
                    .padding(.vertical, 12)
                    .background(Kante.grund)
            }
        }
    }

    @ViewBuilder
    private func options(_ question: OnboardingQuestion) -> some View {
        switch question.kind {
        case .choice(let list):
            ForEach(list) { option in
                row(option, isOn: answers[question.id] == option.id, isStruck: false) {
                    answers[question.id] = option.id
                    // Kurz stehen lassen, damit man das schwarze Brett sieht.
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 280_000_000)
                        next(from: question.id)
                    }
                }
            }
        case .multiChoice(let list):
            ForEach(list) { option in
                let isOn = answers.list(question.id).contains(option.id)
                row(option, isOn: isOn, isStruck: isOn && !option.isExclusive) { toggle(option, of: list, in: question.id) }
            }
        default:
            EmptyView()
        }
    }

    private func row(_ option: OnboardingOption, isOn: Bool, isStruck: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) { action() }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                FachZeile(name: option.title, rechts: "", haken: isOn, gestrichen: isStruck, brettFarbe: isOn ? Kante.tinte : Kante.brett)
                if let subtitle = option.subtitle {
                    Text(subtitle).font(.subheadline).foregroundStyle(Kante.grau)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Kante.rand)
                        .padding(.vertical, 6)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([option.title, option.subtitle].compactMap { $0 }.joined(separator: ", "))
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// „Nichts davon“ schließt alle anderen aus und umgekehrt.
    private func toggle(_ option: OnboardingOption, of list: [OnboardingOption], in id: String) {
        var ids = answers.list(id)
        if option.isExclusive {
            ids = ids == [option.id] ? [] : [option.id]
        } else {
            let exclusive = list.filter(\.isExclusive).map(\.id)
            ids.removeAll { exclusive.contains($0) }
            if let position = ids.firstIndex(of: option.id) { ids.remove(at: position) } else { ids.append(option.id) }
        }
        answers[id] = ids.isEmpty ? nil : ids.joined(separator: ",")
    }

    private func back() {
        guard index > 0 else { return onBack() }
        withAnimation(.easeInOut(duration: 0.25)) { index -= 1 }
        storedIndex = index
    }

    /// `id` schützt vor doppeltem Weiterspringen, wenn eine Antwort schnell zweimal angetippt wird.
    private func next(from id: String) {
        guard questions.indices.contains(index), questions[index].id == id else { return }
        // Nach jeder Frage speichern: Wer die App zwischendurch schließt, fängt nicht von vorn an.
        OnboardingStore.save(answers)
        if isLast {
            storedIndex = 0
            onDone()
        } else {
            withAnimation(.easeInOut(duration: 0.25)) { index += 1 }
            storedIndex = index
        }
    }

    /// Der Preis steht schon hier, nicht erst nach den Fragen. Käufer sehen immer den Preis von Apple.
    private var priceHint: String {
        let free = core.gate.freeScans
        if let yearly = core.purchases.yearly {
            return priceText(free, yearly.displayPrice, "period.year", core.purchases.trialDays(for: yearly))
        }
        if let monthly = core.purchases.monthly {
            return priceText(free, monthly.displayPrice, "period.month", core.purchases.trialDays(for: monthly))
        }
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let config = core.purchases.config
            return priceText(free, config.sampleYearlyPrice.formatted(.currency(code: "EUR")), "period.year", config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), free)
    }

    private func priceText(_ free: Int, _ price: String, _ period: String, _ trial: Int) -> String {
        let name = CoreText.current(period)
        return trial > 0
            ? String(format: CoreText.current("onboarding.price.trial"), free, price, name, trial)
            : String(format: CoreText.current("onboarding.price"), free, price, name)
    }
}
