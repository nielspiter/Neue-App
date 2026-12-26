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
    @State private var dogFace = DemoPet.sofaLook()
    @State private var catFace = DemoPet.windowLook()
    /// Auf dem Sofafoto reicht der Kopf bis an den Bildrand; im kleinen Kreis steht deshalb das Porträt.
    @State private var dogPortrait = DemoPet.portraitLook()

    enum Step: Int, CaseIterable { case species, age, concerns, checkup }

    init(onBack: @escaping () -> Void, onFinish: @escaping () -> Void) {
        self.onBack = onBack
        self.onFinish = onFinish
        var known = OnboardingStore.load()
        Self.fillForShot(&known)
        _answers = State(initialValue: known)
        // Bildschirmfotos: `-shotQuestion 0…3`. Sonst dort weiter, wo die erste Antwort fehlt.
        if let shot = UserDefaults.standard.string(forKey: "shotQuestion").flatMap(Int.init) {
            _step = State(initialValue: Step(rawValue: shot) ?? .species)
        } else {
            _step = State(initialValue: Step.allCases.first { known[Self.key($0)] == nil } ?? .species)
        }
    }

    /// Bildschirmfotos springen mitten in die Fragen: Dann gelten Hund und Maul als schon beantwortet, wie auf dem echten Weg.
    private static func fillForShot(_ answers: inout OnboardingAnswers) {
        guard let shot = UserDefaults.standard.string(forKey: "shotQuestion").flatMap(Int.init) else { return }
        if shot > 0, answers["species"] == nil { answers["species"] = Species.dog.rawValue }
        if shot > 1, answers["concerns"] == nil { answers["concerns"] = BodyArea.mouth.rawValue }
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
    }

    @ViewBuilder
    private var checkupPage: some View {
        title(T("q.checkup.title"), T("q.checkup.sub"))
        if let look { calmHead(look) }
        rows(["lt6", "lt12", "gt12", "unknown"].map { WordOption(id: $0, title: T("q.checkup.\($0)")) }, step: .checkup)
        // Der Preis steht schon hier, nicht erst nach den Fragen.
        if !core.purchases.hasAccess {
            Text(priceHint).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Das Tier von eben ohne Marken: Hier geht es um den Termin, nicht um eine Stelle.
    private func calmHead(_ look: PetLook) -> some View {
        GeometryReader { geo in
            let side: CGFloat = 86
            let box = CGRect(x: side, y: 14, width: geo.size.width - side * 2, height: geo.size.height - 20)
            let close = look.isCutout ? PhotoStage.closeUp(look.anchors, in: box) : nil
            let stage = close ?? PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
            PetPhoto(look: look, stage: stage, fadesBelow: close != nil)
        }
        .frame(height: 200)
            .overlay(alignment: .bottomTrailing) {
                Text(T("welcome.example")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Hund und Katze zeigen die Stellen am Beispiel, der Rest und alle anderen Tiere als Wörter.
    @ViewBuilder
    private var concernsPage: some View {
        let mapped: [BodyArea] = look.map { ConcernMap.areas($0.anchors) } ?? []
        let chosen = answers.list("concerns")
        title(T("q.concerns.title"))
        VStack(alignment: .leading, spacing: 14) {
            if let look {
                ConcernMap(look: look, areas: mapped, species: species, chosen: Set(chosen)) { toggle($0.rawValue) }
                    .frame(height: 330)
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
            // Über dem Kopf steht der Name des Auges.
            let box = CGRect(x: Self.label, y: 38, width: size.width - Self.label * 2, height: size.height - 44)
            let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
            ZStack(alignment: .topLeading) {
                PetPhoto(look: look, stage: stage) { tap($0) }
                ForEach(areas) { area in
                    if let point = look.anchors.point(area, side: nil) {
                        let above: CGFloat? = area == .eye ? AnchorNames.eyeHeight(look, stage: stage) : nil
                        spot(area, at: stage.place(point), width: size.width, eyeAt: above, inward: eyeShift(stage),
                             scale: stage.ringScale(look.anchors))
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// So weit zur Stirn hin knickt die Linie zum Auge ab, damit sie das Ohr nicht kreuzt.
    private func eyeShift(_ stage: PhotoStage) -> CGFloat {
        guard let left = look.anchors.points["eye.left"], let right = look.anchors.points["eye.right"] else { return 0 }
        return abs(stage.place(left).x - stage.place(right).x) * 0.3
    }

    private static func shift(_ area: BodyArea) -> CGFloat {
        switch area {
        case .eye: return -12
        case .mouth: return 24
        case .paw: return -8
        default: return 0
        }
    }

    @ViewBuilder
    private func spot(_ area: BodyArea, at place: CGPoint, width: CGFloat, eyeAt: CGFloat?, inward: CGFloat,
                      scale: CGFloat) -> some View {
        let isOn = chosen.contains(area.rawValue)
        // Auge und Maul liegen dicht untereinander: rechts beschriftet und etwas auseinandergezogen.
        let isLeft = area == .ear || area == .paw
        let y: CGFloat = eyeAt ?? (place.y + Self.shift(area))
        let via: CGPoint? = eyeAt.map { CGPoint(x: place.x - inward, y: $0) }
        let color: Color = isOn ? Palette.action : Palette.done
        LinkLine(from: CGPoint(x: isLeft ? Self.label + 4 : width - Self.label - 4, y: y), to: place, via: via, endGap: isOn ? 13 * scale + 3 : 11,
                 color: color, width: isOn ? 2 : 1.2)
            .id("\(area.rawValue)\(isOn)")
        if isOn {
            SpotRing(color: Palette.action, diameter: 26 * scale, width: 3.5 * scale, rim: 2.5 * scale).position(place).allowsHitTesting(false)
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
