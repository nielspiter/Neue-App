import StoreKit
import SwiftUI
import PhotoCore

/// Zwei kurze Fragen vor dem ersten Tier: Tierart und Alter ändern die Warnzeichen und wie früh die App zum Tierarzt rät.
/// Die letzte Vorsorge trägt man in der Akte ein (`checkupDialog`), sie ändert nur den Termin.
struct PetQuestions: View {
    let onBack: () -> Void
    let onFinish: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var answers: OnboardingAnswers
    @State private var step: Step
    @State private var dog = DemoPet.dogLook()
    @State private var cat = DemoPet.catLook()
    @State private var dogFace = DemoPet.sofaLook()
    @State private var catFace = DemoPet.windowLook()
    /// Auf dem Sofafoto reicht der Kopf bis an den Bildrand; im kleinen Kreis steht deshalb das Porträt.
    @State private var dogPortrait = DemoPet.portraitLook()

    enum Step: Int, CaseIterable { case species, age }

    init(onBack: @escaping () -> Void, onFinish: @escaping () -> Void) {
        self.onBack = onBack
        self.onFinish = onFinish
        var known = OnboardingStore.load()
        Self.fillForShot(&known)
        // Antwort einer früheren Fassung: Sie gehörte zum vorigen Tier und darf nicht zum nächsten wandern.
        known["checkup"] = nil
        _answers = State(initialValue: known)
        // Bildschirmfotos: `-shotQuestion 0…1`. Sonst dort weiter, wo die erste Antwort fehlt.
        if let shot = UserDefaults.standard.string(forKey: "shotQuestion").flatMap(Int.init) {
            _step = State(initialValue: Step(rawValue: shot) ?? .species)
        } else {
            _step = State(initialValue: Step.allCases.first { known[Self.key($0)] == nil } ?? .species)
        }
    }

    /// Bildschirmfotos springen mitten in die Fragen: Dann gilt der Hund als schon gewählt, wie auf dem echten Weg.
    private static func fillForShot(_ answers: inout OnboardingAnswers) {
        guard let shot = UserDefaults.standard.string(forKey: "shotQuestion").flatMap(Int.init) else { return }
        if shot > 0, answers["species"] == nil { answers["species"] = Species.dog.rawValue }
    }

    private static func key(_ step: Step) -> String {
        switch step {
        case .species: return "species"
        case .age: return "age"
        }
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var species: Species { Species(raw: answers["species"]) }
    /// Beispieltier der gewählten Art; andere Tierarten und sehr große Schrift kommen ohne Bild aus.
    private var look: PetLook? {
        guard !isLarge else { return nil }
        return species == .dog ? dog : (species == .cat ? cat : nil)
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    switch step {
                    case .species: speciesPage
                    case .age: agePage
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 14)
                .padding(.bottom, 24)
            }
            .id(step)
            .scrollBounceBehavior(.basedOnSize)
        }
        .paper()
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            RoundButton(symbol: "chevron.left", label: T("common.back"), action: back)
            HStack(spacing: 5) {
                ForEach(Step.allCases, id: \.rawValue) { item in
                    Capsule().fill(item.rawValue <= step.rawValue ? Palette.action : Palette.line).frame(height: 5)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(CoreText.current("onboarding.progress"))
            .accessibilityValue("\((step.rawValue + 1) * 100 / Step.allCases.count) %")
            // Gleicht den Zurück-Knopf aus.
            Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
        }
        .padding(.horizontal, 24)
        .padding(.top, 6)
        .padding(.bottom, 2)
    }

    private func title(_ text: String, _ sub: String = "") -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text).font(AppFont.title).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            if !sub.isEmpty { Text(sub).font(AppFont.body).foregroundStyle(Palette.muted) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Seiten

    @ViewBuilder
    private var speciesPage: some View {
        title(T("q.species.title"))
        if isLarge {
            rows(Species.allCases.map { WordOption(id: $0.rawValue, title: T("species.\($0.rawValue)")) }, step: .species)
        } else {
            HStack(alignment: .top, spacing: 17) {
                face(.dog, dogFace)
                face(.cat, catFace)
            }
            FlowLayout(spacing: 8) {
                ForEach(Species.allCases.filter { $0 != .dog && $0 != .cat }) { item in
                    WordChip(title: T("species.\(item.rawValue)"), selected: answers["species"] == item.rawValue) { choose(item.rawValue, .species) }
                }
            }
            Text(T("q.species.photos")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
        }
    }

    private func face(_ item: Species, _ look: PetLook?) -> some View {
        let isOn = answers["species"] == item.rawValue
        return Button {
            Haptics.tick()
            choose(item.rawValue, .species)
        } label: {
            VStack(spacing: 12) {
                ExampleFace(look: look)
                    .clipShape(Circle().inset(by: isOn ? 2 : 0))
                    .overlay {
                        if isOn { GeometryReader { geo in SpotRing(color: Palette.action, diameter: geo.size.width - 5, width: 5) } }
                    }
                Text(T("species.\(item.rawValue)")).font(AppFont.section).foregroundStyle(Palette.ink)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    @ViewBuilder
    private var agePage: some View {
        title(T("q.age.title"))
        if look != nil {
            HStack(spacing: 18) {
                ExampleFace(look: species == .cat ? catFace : dogPortrait)
                    .frame(width: 124, height: 124)
                    .clipShape(Circle().inset(by: 2))
                    .overlay { SpotRing(color: Palette.action, diameter: 119, width: 5) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("species.\(species.rawValue)")).font(AppFont.section).foregroundStyle(Palette.ink)
                    Text(T("welcome.example")).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .combine)
        }
        rows([
            WordOption(id: "young", title: T("age.young"), detail: T("age.young.sub")),
            WordOption(id: "adult", title: T("age.adult")),
            WordOption(id: "senior", title: T("age.senior"), detail: T("age.senior.sub"))
        ], step: .age)
        // Der Preis steht schon hier, nicht erst nach den Fragen.
        if !core.purchases.hasAccess {
            Text(priceHint).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func rows(_ options: [WordOption], step: Step) -> some View {
        VStack(spacing: 0) {
            ForEach(options) { option in
                let isOn = answers[Self.key(step)] == option.id
                Button {
                    Haptics.tick()
                    choose(option.id, step)
                } label: {
                    VStack(spacing: 0) {
                        Hairline()
                        HStack(spacing: 14) {
                            ChoiceRing(isOn: isOn)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(option.title).font(AppFont.strong).foregroundStyle(Palette.ink)
                                if !option.detail.isEmpty {
                                    Text(option.detail).font(AppFont.small).foregroundStyle(Palette.muted)
                                }
                            }
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 12)
                        .frame(minHeight: 56)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    // MARK: Antworten

    /// Kurz sichtbar gewählt, dann von selbst weiter.
    private func choose(_ value: String, _ from: Step) {
        // Anderes Tier: Stellen aus einer früheren Fassung des Fragebogens könnten nicht mehr passen.
        if from == .species, answers["species"] != value { answers["concerns"] = nil }
        answers[Self.key(from)] = value
        OnboardingStore.save(answers)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 280_000_000)
            next(from: from)
        }
    }

    /// `from` schützt vor doppeltem Weiterspringen bei zweimal schnellem Tippen.
    private func next(from: Step) {
        guard step == from else { return }
        OnboardingStore.save(answers)
        if let following = Step(rawValue: from.rawValue + 1) { go(following) } else { onFinish() }
    }

    private func back() {
        if let earlier = Step(rawValue: step.rawValue - 1) { go(earlier) } else { onBack() }
    }

    private func go(_ next: Step) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { step = next }
    }

    // MARK: Preis

    /// Gleiche Sätze wie im Fragebogen des Kerns; der Betrag kommt aus derselben Quelle wie auf der Bezahlseite.
    private var priceHint: String {
        let free = core.gate.freeScans
        if let yearly = PlanLine.offers(core.purchases).first(where: \.isYearly) {
            return priceHint(free, price: yearly.price, trial: yearly.trialDays)
        }
        return String(format: CoreText.current("onboarding.price.free"), locale: AppLang.locale, free)
    }

    private func priceHint(_ free: Int, price: String, trial: Int) -> String {
        let year = CoreText.current("period.year")
        if trial > 0 { return String(format: CoreText.current("onboarding.price.trial"), locale: AppLang.locale, free, price, year, trial) }
        return String(format: CoreText.current("onboarding.price"), locale: AppLang.locale, free, price, year)
    }
}

/// Rundes Beispielgesicht, so breit wie sein Platz.
private struct ExampleFace: View {
    let look: PetLook?

    var body: some View {
        GeometryReader { geo in
            let side: CGFloat = geo.size.width
            if let look {
                let stage = PhotoStage.cover(CGRect(x: 0, y: 0, width: side, height: side), box: look.anchors.roundFace, aspect: look.anchors.aspect)
                Palette.field.overlay(alignment: .topLeading) {
                    Image(uiImage: look.image).resizable()
                        .frame(width: stage.frame.width, height: stage.frame.height)
                        .offset(x: stage.frame.minX, y: stage.frame.minY)
                }
            } else {
                Palette.field
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
