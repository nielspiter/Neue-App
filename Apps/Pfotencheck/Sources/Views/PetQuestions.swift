import StoreKit
import SwiftUI
import PhotoCore

/// Vier kurze Fragen vor dem ersten Tier. Die Tierart wählt man am Gesicht, die Stellen am Tier: genau so, wie es später in der App geht.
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

    enum Step: Int, CaseIterable { case species, age, concerns, checkup }

    init(onBack: @escaping () -> Void, onFinish: @escaping () -> Void) {
        self.onBack = onBack
        self.onFinish = onFinish
        let known = OnboardingStore.load()
        _answers = State(initialValue: known)
        // Bildschirmfotos: `-shotQuestion 0…3`. Sonst dort weiter, wo die erste Antwort fehlt.
        if let shot = UserDefaults.standard.string(forKey: "shotQuestion").flatMap(Int.init) {
            _step = State(initialValue: Step(rawValue: shot) ?? .species)
        } else {
            _step = State(initialValue: Step.allCases.first { known[Self.key($0)] == nil } ?? .species)
        }
    }

    private static func key(_ step: Step) -> String {
        switch step {
        case .species: return "species"
        case .age: return "age"
        case .concerns: return "concerns"
        case .checkup: return "checkup"
        }
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var species: Species { Species(raw: answers["species"]) }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    switch step {
                    case .species: speciesPage
                    case .age: agePage
                    case .concerns: concernsPage
                    case .checkup: checkupPage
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
        .bottomAction(when: step == .concerns) {
            Button(T("setup.next")) { next(from: .concerns) }.buttonStyle(.primary)
                .disabled(answers["concerns"] == nil)
        }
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
                face(.dog, dog)
                face(.cat, cat)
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
        rows([
            WordOption(id: "young", title: T("age.young"), detail: T("age.young.sub")),
            WordOption(id: "adult", title: T("age.adult")),
            WordOption(id: "senior", title: T("age.senior"), detail: T("age.senior.sub"))
        ], step: .age)
    }

    @ViewBuilder
    private var checkupPage: some View {
        title(T("q.checkup.title"), T("q.checkup.sub"))
        rows(["lt6", "lt12", "gt12", "unknown"].map { WordOption(id: $0, title: T("q.checkup.\($0)")) }, step: .checkup)
        // Der Preis steht schon hier, nicht erst nach den Fragen.
        if !core.purchases.hasAccess {
            Text(priceHint).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Hund und Katze zeigen die Stellen am Beispiel, der Rest und alle anderen Tiere als Wörter.
    @ViewBuilder
    private var concernsPage: some View {
        let look: PetLook? = isLarge ? nil : (species == .dog ? dog : (species == .cat ? cat : nil))
        let mapped: [BodyArea] = look.map { ConcernMap.areas($0.anchors) } ?? []
        let chosen = answers.list("concerns")
        title(T("q.concerns.title"))
        VStack(alignment: .leading, spacing: 14) {
            if let look {
                ConcernMap(look: look, areas: mapped, species: species, chosen: Set(chosen)) { toggle($0.rawValue) }
                    .frame(height: species == .dog ? 330 : 226)
            }
            Text((look == nil ? "" : T("welcome.example") + " · ") + CoreText.current("onboarding.multiple"))
                .font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            FlowLayout(spacing: 8) {
                ForEach([BodyArea.eye, .ear, .mouth, .paw, .skin, .coat, .figure].filter { !mapped.contains($0) }) { area in
                    WordChip(title: Spots.areaName(area, species), selected: chosen.contains(area.rawValue)) { toggle(area.rawValue) }
                }
                WordChip(title: T("q.concerns.none"), selected: chosen.contains("none")) { toggle("none") }
            }
        }
    }

    private func rows(_ options: [WordOption], step: Step) -> some View {
        VStack(spacing: 10) {
            ForEach(options) { option in
                let isOn = answers[Self.key(step)] == option.id
                Button {
                    Haptics.tick()
                    choose(option.id, step)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(option.title).font(AppFont.strong).foregroundStyle(isOn ? Palette.page : Palette.ink)
                        if !option.detail.isEmpty {
                            Text(option.detail).font(AppFont.small).foregroundStyle(isOn ? Palette.page : Palette.muted)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
                    .background(isOn ? Palette.ink : Palette.field, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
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
        // Anderes Tier: Die Stellen von vorher könnten nicht mehr passen.
        if from == .species, answers["species"] != value { answers["concerns"] = nil }
        answers[Self.key(from)] = value
        OnboardingStore.save(answers)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 280_000_000)
            next(from: from)
        }
    }

    private func toggle(_ value: String) {
        answers["concerns"] = Self.toggled(value, in: answers.list("concerns"))
    }

    /// „Nichts Bestimmtes“ schließt alles andere aus. Ohne Auswahl `nil`.
    static func toggled(_ value: String, in list: [String]) -> String? {
        var next = list
        if let index = next.firstIndex(of: value) {
            next.remove(at: index)
        } else if value == "none" {
            next = ["none"]
        } else {
            next.removeAll { $0 == "none" }
            next.append(value)
        }
        return next.isEmpty ? nil : next.joined(separator: ",")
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

    /// Gleiche Sätze wie im Fragebogen des Kerns; der Betrag kommt von Apple.
    private var priceHint: String {
        let free = core.gate.freeScans
        if let yearly = core.purchases.yearly {
            return priceHint(free, price: yearly.displayPrice, trial: core.purchases.trialDays(for: yearly))
        }
        #if DEBUG
        if ScreenshotSupport.isRunning {
            let config = core.purchases.config
            return priceHint(free, price: config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLang.locale)), trial: config.trialDays)
        }
        #endif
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
                let stage = PhotoStage.cover(CGRect(x: 0, y: 0, width: side, height: side), box: look.anchors.face, aspect: look.anchors.aspect)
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

/// Stellen am Beispieltier zum Antippen: das Wort daneben, eine Linie, der Ring wird blau.
struct ConcernMap: View {
    let look: PetLook
    let areas: [BodyArea]
    let species: Species
    let chosen: Set<String>
    let onToggle: (BodyArea) -> Void

    private static let label: CGFloat = 86

    static func areas(_ anchors: PetAnchors) -> [BodyArea] {
        [BodyArea.eye, .ear, .mouth, .paw].filter { anchors.point($0, side: nil) != nil }
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let box = CGRect(x: Self.label, y: 0, width: size.width - Self.label * 2, height: size.height - 6)
            let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
            ZStack(alignment: .topLeading) {
                PetPhoto(look: look, stage: stage) { tap($0) }
                ForEach(areas) { area in
                    if let point = look.anchors.point(area, side: nil) {
                        spot(area, at: stage.place(point), width: size.width)
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    @ViewBuilder
    private func spot(_ area: BodyArea, at place: CGPoint, width: CGFloat) -> some View {
        let isOn = chosen.contains(area.rawValue)
        // Auge und Maul liegen dicht untereinander: rechts beschriftet und etwas auseinandergezogen.
        let isLeft = area == .ear || area == .paw
        let y: CGFloat = area == .eye ? place.y - 12 : (area == .mouth ? place.y + 24 : place.y)
        let color: Color = isOn ? Palette.action : Palette.done
        LinkLine(from: CGPoint(x: isLeft ? Self.label + 4 : width - Self.label - 4, y: y), to: place, endGap: isOn ? 16 : 8, color: color,
                 width: isOn ? 2 : 1.2)
            .id("\(area.rawValue)\(isOn)")
        if isOn {
            SpotRing(color: Palette.action, diameter: 26, width: 3.5).position(place).allowsHitTesting(false)
        } else {
            SpotDot().position(place).allowsHitTesting(false)
        }
        Button {
            Haptics.tick()
            onToggle(area)
        } label: {
            Text(Spots.areaName(area, species)).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(isOn ? Palette.action : Palette.ink)
                .lineLimit(3)
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(isLeft ? .trailing : .leading)
                .frame(width: Self.label, alignment: isLeft ? .trailing : .leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .position(x: isLeft ? Self.label / 2 : width - Self.label / 2, y: y)
    }

    private func tap(_ point: PhotoPoint) {
        let near = areas.compactMap { area in look.anchors.point(area, side: nil).map { (area: area, distance: look.anchors.distance($0, point)) } }
            .min { $0.distance < $1.distance }
        guard let near, near.distance <= 0.1 else { return }
        Haptics.tick()
        onToggle(near.area)
    }
}
