import StoreKit
import SwiftUI
import PhotoCore

/// Fragebogen der App: dieselben Fragen und Antworten wie im Rezept, gezeigt als kleine Outfits. Oben läuft der Faden mit
/// jeder Antwort weiter; wo die Nadel steht, ist man gerade. Der Fragebogen des Kerns kennt nur Zeilen mit Zeichen.
struct StyleQuestions: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Wer die App zwischendurch schließt, fängt nicht von vorn an.
    @AppStorage("stilfaden.question") private var saved = 0
    @State private var index: Int
    @State private var answers = OnboardingStore.load()
    let onFinish: () -> Void

    private let questions = AppRecipe.questions

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
        // Nur für automatische Bildschirmfotos: `-shotQuestion 2` beginnt bei der dritten Frage.
        let defaults = UserDefaults.standard
        let start = defaults.object(forKey: "shotQuestion") == nil ? defaults.integer(forKey: "stilfaden.question") : defaults.integer(forKey: "shotQuestion")
        _index = State(initialValue: min(max(start, 0), AppRecipe.questions.count - 1))
    }

    private var question: OnboardingQuestion { questions[min(index, questions.count - 1)] }
    private var isLast: Bool { index >= questions.count - 1 }

    private var isMulti: Bool {
        if case .multiChoice = question.kind { return true }
        return false
    }

    private var options: [OnboardingOption] {
        switch question.kind {
        case .choice(let list), .multiChoice(let list): return list
        default: return []
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            GeometryReader { geo in
                ScrollView { page(height: geo.size.height) }
                    .scrollBounceBehavior(.basedOnSize)
            }
            .id(question.id)
            .transition(.opacity)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .pageGround()
    }

    // MARK: Faden

    private var header: some View {
        HStack(spacing: 12) {
            Button(action: back) { RoundSymbol(systemImage: "chevron.left") }
                .buttonStyle(.plain)
                .opacity(index > 0 ? 1 : 0).disabled(index == 0).accessibilityHidden(index == 0)
                .accessibilityLabel(CoreText.current("common.back"))
            Spacer(minLength: 0)
            Text(counter).font(.subheadline).monospacedDigit().foregroundStyle(Tone.muted).lineLimit(1)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .padding(.horizontal, 24)
        .frame(height: 60)
        .background { ProgressThread(share: CGFloat(index + 1) / CGFloat(max(questions.count, 1)), startsAtEdge: index == 0) }
    }

    private var counter: String {
        String(format: CoreText.current("onboarding.counter"), locale: AppLang.locale, index + 1, questions.count)
    }

    // MARK: Frage

    private func page(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(question.title).font(Face.hero).tracking(-0.6).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            if let subtitle = question.subtitle {
                Text(subtitle).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
            choices(height: height).padding(.top, 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24).padding(.top, 10).padding(.bottom, 20)
    }

    @ViewBuilder
    private func choices(height: CGFloat) -> some View {
        let shows = StyleOutfit.isDrawn(question.id)
        if shows && !typeSize.isAccessibilitySize {
            let columns = ClosetGrid.equal(typeSize >= .xxLarge ? 2 : 3, spacing: 10)
            LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                ForEach(options) { option in button(option) { tile(option, height: figureHeight(height)) } }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(options) { option in button(option) { row(option, shows: shows) } }
            }
        }
    }

    /// Zwei Reihen Outfits passen mit ihren Namen auf eine Seite; auf kleinen iPhones wird gerollt.
    private func figureHeight(_ height: CGFloat) -> CGFloat {
        let names: CGFloat = question.id == "colors" ? 66 : 26
        return min(max((height - 170 - 2 * (names + 20)) / 2, 130), 214)
    }

    private func isOn(_ option: OnboardingOption) -> Bool { answers.list(question.id).contains(option.id) }

    private func button<Content: View>(_ option: OnboardingOption, @ViewBuilder label: () -> Content) -> some View {
        Button { choose(option) } label: { label() }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([option.title, option.subtitle].compactMap { $0 }.joined(separator: ", "))
            .accessibilityAddTraits(isOn(option) ? [.isButton, .isSelected] : .isButton)
    }

    private func tile(_ option: OnboardingOption, height: CGFloat) -> some View {
        let on = isOn(option)
        return VStack(spacing: 4) {
            OutfitFigure(pieces: StyleOutfit.pieces(question.id, option.id), height: height, showsShoes: question.id != "colors")
                // Alle stehen auf derselben Linie, so ist jeder Name gleich weit unter seinem Bild, auch bei kurzen Hosen.
                .frame(height: height, alignment: .bottom)
            Text(option.title).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 10).padding(.bottom, 8).padding(.horizontal, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .pickMark(on, corner: 16)
        .contentShape(Rectangle())
    }

    private func row(_ option: OnboardingOption, shows: Bool) -> some View {
        let on = isOn(option)
        return HStack(spacing: 16) {
            if shows {
                OutfitFigure(pieces: StyleOutfit.pieces(question.id, option.id), height: 130, showsShoes: question.id != "colors")
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(option.title).font(Face.strong).foregroundStyle(Tone.ink)
                if let subtitle = option.subtitle { Text(subtitle).font(.subheadline).foregroundStyle(Tone.muted) }
                if question.id == "closet" { ClosetRail(count: StyleOutfit.railCount(option.id)).padding(.top, 10) }
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(on ? Tone.ink : Tone.muted)
        }
        .padding(.vertical, 16)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Hairline() }
    }

    // MARK: Unten

    private var footer: some View {
        VStack(spacing: 8) {
            if isMulti {
                Button(CoreText.current("common.continue")) { next(from: question.id) }
                    .buttonStyle(.ink).disabled(answers[question.id] == nil)
            }
            // Der Preis wird schon hier genannt, nicht erst nach dem Fragebogen (Messlatte A2).
            if isLast, !core.purchases.hasAccess {
                Text(StylePrice.hint(core)).font(Face.small).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, isMulti || isLast ? 8 : 0).padding(.bottom, isMulti || isLast ? 16 : 0)
        .background(Tone.page)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    // MARK: Handlungen

    private func choose(_ option: OnboardingOption) {
        Haptics.tick()
        let id = question.id
        guard isMulti else {
            answers[id] = option.id
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 280_000_000)
                next(from: id)
            }
            return
        }
        var list = answers.list(id)
        if let place = list.firstIndex(of: option.id) { list.remove(at: place) } else { list.append(option.id) }
        answers[id] = list.isEmpty ? nil : list.joined(separator: ",")
    }

    /// `id` schützt vor doppeltem Weiterspringen, wenn eine Antwort schnell zweimal angetippt wird.
    private func next(from id: String) {
        guard question.id == id else { return }
        OnboardingStore.save(answers)
        if isLast {
            saved = 0
            onFinish()
        } else {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { index += 1 }
            saved = index
        }
    }

    private func back() {
        guard index > 0 else { return }
        Haptics.tick()
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { index -= 1 }
        saved = index
    }
}

/// Der Faden über den Fragen: so weit genäht, wie man ist, vorn die Nadel.
struct ProgressThread: View, Animatable {
    var share: CGFloat
    /// Bei der ersten Frage kommt er vom Bildrand, danach hinter dem Zurück-Knopf hervor.
    let startsAtEdge: Bool

    var animatableData: CGFloat {
        get { share }
        set { share = newValue }
    }

    var body: some View {
        GeometryReader { geo in
            // Rechts bleibt Platz für die Nadel und den Zähler.
            let left: CGFloat = startsAtEdge ? -10 : 68, room = max(geo.size.width - 68 - 160, 40)
            let end = 68 + room * min(max(share, 0), 1), wide = max(geo.size.width, 1)
            ThreadLine(points: Self.points(from: left / wide, to: end / wide), endsUpright: false, width: 3, into: -8)
            Needle(x: end, y: geo.size.height * 0.5, angle: -8, length: 56, width: 4)
        }
        .accessibilityHidden(true)
    }

    private static func points(from left: CGFloat, to end: CGFloat) -> [CGPoint] {
        let long = end - left
        return [CGPoint(x: left, y: 0.56), CGPoint(x: left + long * 0.35, y: 0.42), CGPoint(x: left + long * 0.7, y: 0.62), CGPoint(x: end, y: 0.5)]
    }
}

/// Wie voll der Schrank ist, als Reihe von Teilen auf der Stange.
struct ClosetRail: View {
    let count: Int

    private static let pieces: [(GarmentCut, String)] = [
        (.tee, "#F4F2EE"), (.trousers, "#1F2A44"), (.knit, "#8E8E93"), (.shirt, "#A9C3E6"), (.dress, "#8C2F39"), (.coat, "#C19A6B"),
        (.jeans, "#5F83B5"), (.tee, "#2F6FD1"), (.skirt, "#3F7F5F"), (.knit, "#E0B24A"), (.shirt, "#F4F2EE"), (.chino, "#D8C3A5")
    ]

    var body: some View {
        HStack(alignment: .top, spacing: -16) {
            ForEach(0..<min(count, Self.pieces.count), id: \.self) { index in
                GarmentFigure(cut: Self.pieces[index].0, hex: Self.pieces[index].1).frame(width: 38, height: 54, alignment: .top)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Welches Outfit zu einer Antwort steht. Nur Stoff-Satz, keine Fotos: Werden dessen Bilder ersetzt, ändert sich alles mit.
enum StyleOutfit {
    /// Fragen, deren Antworten sich als Outfit zeigen lassen.
    static func isDrawn(_ question: String) -> Bool { ["style", "occasions", "colors"].contains(question) }

    static func railCount(_ option: String) -> Int {
        switch option {
        case "small": return 3
        case "medium": return 7
        default: return 12
        }
    }

    static func pieces(_ question: String, _ option: String) -> [FigurePiece] {
        switch question + "." + option {
        case "style.classic": return outfit(.shirt, "#A9C3E6", .trousers, "#1F2A44", .loafer, "#5A3A25")
        case "style.casual", "occasions.casual": return outfit(.tee, "#F4F2EE", .jeans, "#5F83B5", .sneaker, "#F4F2EE")
        case "style.minimal": return outfit(.knit, "#8E8E93", .chino, "#1B1B1D", .sneaker, "#F4F2EE")
        case "style.sporty", "occasions.sport": return outfit(.tee, "#2F6FD1", .shorts, "#8E8E93", .sneaker, "#F4F2EE")
        case "style.creative": return outfit(.knit, "#E0B24A", .skirt, "#3F7F5F", .loafer, "#8C2F39")
        case "occasions.work": return outfit(.shirt, "#A9C3E6", .trousers, "#1B1B1D", .loafer, "#5A3A25")
        case "occasions.date": return [FigurePiece(.dress, .dress, "#8C2F39"), FigurePiece(.shoes, .loafer, "#1B1B1D")]
        case "occasions.festive":
            return outfit(.shirt, "#F4F2EE", .trousers, "#1B1B1D", .loafer, "#1B1B1D") + [FigurePiece(.outerwear, .coat, "#1F2A44")]
        case "occasions.outdoor":
            return outfit(.knit, "#D8C3A5", .jeans, "#5F83B5", .sneaker, "#5A3A25") + [FigurePiece(.outerwear, .coat, "#6B6F45")]
        case "colors.neutral": return outfit(.knit, "#D8C3A5", .trousers, "#1B1B1D", .sneaker, "#F4F2EE")
        case "colors.earth": return outfit(.knit, "#C19A6B", .chino, "#6B6F45", .loafer, "#A5522D")
        case "colors.dark": return outfit(.knit, "#7A2436", .trousers, "#1F2A44", .loafer, "#23402F")
        case "colors.pastel": return outfit(.shirt, "#C9B6E4", .chino, "#A9C3E6", .sneaker, "#B5C7AE")
        case "colors.bright": return outfit(.tee, "#C8322B", .jeans, "#2F6FD1", .sneaker, "#E8B931")
        default: return []
        }
    }

    private static func outfit(_ top: GarmentCut, _ topHex: String, _ bottom: GarmentCut, _ bottomHex: String,
                               _ shoes: GarmentCut, _ shoesHex: String) -> [FigurePiece] {
        [FigurePiece(.top, top, topHex), FigurePiece(.bottom, bottom, bottomHex), FigurePiece(.shoes, shoes, shoesHex)]
    }
}

/// Preis-Satz unter der letzten Frage, mit denselben Worten wie im Kern.
enum StylePrice {
    @MainActor
    static func hint(_ core: CoreServices) -> String {
        let free = core.gate.freeScans, purchases = core.purchases
        if let yearly = purchases.yearly {
            return text(free: free, price: yearly.displayPrice, trial: purchases.trialDays(for: yearly))
        }
        // Automatische Bildschirmfotos: Apple liefert im Simulator keinen Preis, dann steht der geplante da.
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let config = purchases.config
            return text(free: free, price: config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLang.locale)), trial: config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), locale: AppLang.locale, free)
    }

    static func text(free: Int, price: String, trial: Int) -> String {
        let year = CoreText.current("period.year")
        if trial > 0 { return String(format: CoreText.current("onboarding.price.trial"), locale: AppLang.locale, free, price, year, trial) }
        return String(format: CoreText.current("onboarding.price"), locale: AppLang.locale, free, price, year)
    }
}
