import SwiftUI
import SwiftData
import PhotoCore

/// Stand des Einstiegs. Derselbe Speicherplatz wie im Kern (`CoreRoot`): `core.resetOnboarding()` setzt ihn zurück, und
/// `-shotStage` wählt ihn für Bildschirmfotos.
enum StartStage: Int {
    case questions = 0, lastPeriod = 1, done = 2
    static let key = "core.stage"
    static let pageKey = "core.onboarding.index"
}

/// Wurzel der App: fünf kurze Seiten, die Frage nach der letzten Periode, dann die App. Eine Bezahlseite kommt nie von
/// selbst.
struct StartRoot: View {
    @Environment(CycleStore.self) private var store
    @AppStorage(StartStage.key) private var stage = StartStage.questions.rawValue

    var body: some View {
        Group {
            switch StartStage(rawValue: stage) ?? .questions {
            case .questions:
                StartFlow {
                    AppRecipe.apply($0)
                    store.settings = CycleSettings.load()
                    move(to: .lastPeriod)
                }
            case .lastPeriod: PlanView { move(to: .done) }
            case .done: RootView()
            }
        }
        .transition(.opacity)
    }

    private func move(to next: StartStage) {
        withAnimation(.easeInOut) { stage = next.rawValue }
    }
}

/// Fragebogen: Begrüßung, Ziel, Länge von Zyklus und Periode, Geburtsjahr. Antworten werden nach jeder Seite gespeichert;
/// wer die App schließt, macht dort weiter.
struct StartFlow: View {
    enum Page: Int, CaseIterable { case welcome, goal, cycle, period, birth }

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    let onFinish: (OnboardingAnswers) -> Void
    @State private var page: Page
    @State private var answers: OnboardingAnswers
    @State private var isTooYoung = false

    static let minimumAge = 16

    init(onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.onFinish = onFinish
        let defaults = UserDefaults.standard
        let shot = defaults.integer(forKey: "shotQuestion")
        _page = State(initialValue: Page(rawValue: shot > 0 ? shot : defaults.integer(forKey: StartStage.pageKey)) ?? .welcome)
        _answers = State(initialValue: OnboardingStore.load())
    }

    var body: some View {
        NavigationStack {
            Group {
                if isTooYoung { tooYoung } else { question }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if showsBar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { back() } label: { Image(systemName: "chevron.left") }
                            .accessibilityLabel(T("core.common.back"))
                    }
                    ToolbarItem(placement: .principal) {
                        Text(T("core.onboarding.counter", page.rawValue + 1, Page.allCases.count))
                            .font(Typo.label)
                            .foregroundStyle(Palette.mute)
                    }
                }
            }
            .toolbar(showsBar ? .visible : .hidden, for: .navigationBar)
            .toolbarBackground(Palette.bg, for: .navigationBar)
        }
        .tint(Palette.ink)
        .limitsLargestType()
        .task { await core.purchases.loadProducts() }
    }

    /// Zurück-Knopf und Zähler in der Leiste des Systems, wie auf den Unterseiten der App.
    private var showsBar: Bool { page != .welcome && !isTooYoung }

    private var question: some View {
        Group {
            if page == .welcome { welcome } else { form }
        }
        .id(page)
        .transition(.opacity)
        .coversStatusBar()
    }

    /// Der Knopf steht auf jeder Seite fest unten, auch in größter Schrift.
    private var form: some View {
        FootPage(pinsFoot: true) {
            switch page {
            case .welcome: EmptyView()
            case .goal: goal
            case .cycle:
                lengthPage(T("q.cycle.title"), T("q.cycle.sub"), key: "cycle", range: 21...45, usual: 28)
            case .period:
                lengthPage(T("q.period.title"), T("q.period.sub"), key: "period", range: 2...10, usual: 5)
            case .birth: birth
            }
        } foot: {
            continueButton
            if page == .birth {
                if !canContinue {
                    note(T("core.onboarding.birthYear.hint"))
                } else if !typeSize.isAccessibilitySize {
                    note(priceText)
                }
            }
        }
    }

    private var continueButton: some View {
        Button { next() } label: { Text(T("core.common.continue")) }
            .buttonStyle(PillStyle(kind: canContinue ? .main : .idle))
            .disabled(!canContinue)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(Typo.note)
            .foregroundStyle(Palette.mute)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    // MARK: Weiter und zurück

    private var birthYear: Int? { answers.int("birthYear") }
    private var canContinue: Bool { page != .birth || birthYear != nil }

    private func next() {
        switch page {
        case .goal: if answers["goal"] == nil { answers["goal"] = "track" }
        case .cycle: if answers["cycle"] == nil { answers["cycle"] = "28" }
        case .period: if answers["period"] == nil { answers["period"] = "5" }
        case .welcome, .birth: break
        }
        OnboardingStore.save(answers)
        Haptics.tap()
        if let following = Page(rawValue: page.rawValue + 1) {
            show(following)
        } else if let birthYear, AgeGate.age(birthYear: birthYear, calendar: TextLanguage.calendar) >= Self.minimumAge {
            onFinish(answers)
        } else {
            withAnimation(Motion.selectAnimation) { isTooYoung = true }
        }
    }

    private func back() {
        OnboardingStore.save(answers)
        if let previous = Page(rawValue: page.rawValue - 1) { show(previous) }
    }

    private func show(_ next: Page) {
        UserDefaults.standard.set(next.rawValue, forKey: StartStage.pageKey)
        withAnimation(Motion.selectAnimation) { page = next }
    }

    // MARK: Seiten

    private var welcome: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                WelcomePicture().padding(.top, 14)
                AppTitle(T("q.welcome.title")).padding(.horizontal, Metrics.gutter).padding(.top, 30)
                NoteText(T("q.welcome.sub"), font: Typo.body).padding(.horizontal, Metrics.gutter).padding(.top, 10).padding(.bottom, 12)
            }
            // Der Knopf und der Schutzhinweis stehen immer im ersten Bild.
            FootBar(isCut: false) {
                continueButton
                note(T("q.welcome.b4"))
            }
        }
        .appBackground()
    }

    private func heading(_ title: String, _ sub: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            AppTitle(title)
            NoteText(sub, font: Typo.body)
        }
    }

    private var goal: some View {
        VStack(alignment: .leading, spacing: 26) {
            heading(T("q.goal.title"), T("q.goal.sub"))
            GoalPicker(goal: Binding(get: { answers["goal"] == "conceive" ? .conceive : .track },
                                     set: { answers["goal"] = $0 == .conceive ? "conceive" : "track" }))
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 12)
    }

    private func lengthPage(_ title: String, _ sub: String, key: String, range: ClosedRange<Int>, usual: Int) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            heading(title, sub)
            HStack(spacing: 12) {
                if !typeSize.isAccessibilitySize {
                    LengthPicture(days: answers.int(key) ?? usual, isPeriod: page == .period)
                }
                Picker(title, selection: Binding(get: { answers.int(key) ?? usual }, set: { answers[key] = "\($0)" })) {
                    ForEach(Array(range), id: \.self) { days in Text(T("hist.days", days)).tag(days) }
                }
                .pickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
                .clipped()
            }
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 12)
    }

    /// Geburtsjahr ohne Vorwahl: Niemand übernimmt aus Versehen ein vorgeschlagenes Jahr.
    private var birth: some View {
        let year = TextLanguage.calendar.component(.year, from: .now)
        return VStack(alignment: .leading, spacing: 20) {
            heading(T("q.birth.title"), T("q.birth.sub"))
            Picker(T("q.birth.title"), selection: Binding(get: { birthYear ?? 0 }, set: { answers["birthYear"] = $0 == 0 ? nil : "\($0)" })) {
                Text(T("core.onboarding.birthYear.choose")).tag(0)
                ForEach(Array((year - 100...year).reversed()), id: \.self) { Text(verbatim: "\($0)").tag($0) }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            // Größte Schrift: Der Preis steht unter der Auswahl, sonst bliebe über dem Knopf kein Platz für die Frage.
            if typeSize.isAccessibilitySize, canContinue { note(priceText) }
        }
        .padding(.horizontal, Metrics.gutter)
        .padding(.top, 12)
    }

    private var tooYoung: some View {
        FootPage(pinsFoot: true) {
            heading(T("core.age.blocked.title", Self.minimumAge), T("core.age.blocked.body"))
                .padding(.horizontal, Metrics.gutter)
                .padding(.top, 60)
        } foot: {
            Button { isTooYoung = false } label: { Text(T("core.age.blocked.back")) }
                .buttonStyle(PillStyle())
        }
    }

    /// Der Preis steht schon hier, nicht erst auf der Bezahlseite.
    private var priceText: String {
        if let product = core.purchases.yearly ?? core.purchases.monthly {
            let period = product.id == core.purchases.yearly?.id ? T("core.period.year") : T("core.period.month")
            return priceText(NoBreak.all(product.textPrice), period, trial: core.purchases.trialDays(for: product))
        }
        #if DEBUG
        // Bildschirmfotos: Apple liefert im Simulator keinen Preis, dann der geplante Beispielpreis.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let style = Decimal.FormatStyle.Currency(code: "EUR", locale: AppLanguageChoice.locale)
            return priceText(NoBreak.all(style.format(Decimal(AppRecipe.sampleYearly))), T("core.period.year"),
                             trial: core.purchases.config.trialDays)
        }
        #endif
        return T("core.onboarding.price.nofree.unknown")
    }

    private func priceText(_ price: String, _ period: String, trial: Int) -> String {
        trial > 0 ? T("core.onboarding.price.nofree.trial", price, period, trial) : T("core.onboarding.price.nofree", price, period)
    }
}

/// Die gewählte Zahl als Pflanze: beim Zyklus der Stiel von einer Periode bis zur nächsten, je länger, desto höher; bei der
/// Periode je Tag eine Blüte.
private struct LengthPicture: View {
    let days: Int
    let isPeriod: Bool
    private static let width: CGFloat = 140
    private static let height: CGFloat = 296

    var body: some View {
        Canvas { context, _ in
            if isPeriod { period(context) } else { cycle(context) }
        }
        .frame(width: Self.width, height: Self.height)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Unten die Periode, mit der der Zyklus beginnt, oben als Umriss die nächste. 5,4 Punkte je Tag, ab null.
    private func cycle(_ c: GraphicsContext) {
        let x = Self.width / 2, base = Self.height - 22
        let top = base - CGFloat(days) * 5.4
        c.stem(from: CGPoint(x: x, y: base - 26), to: CGPoint(x: x, y: top + 34))
        c.bloom(CGPoint(x: x, y: base), 20)
        c.bloom(CGPoint(x: x, y: top), 28, outline: true)
    }

    /// Je Tag eine Blüte, abwechselnd rechts und links wie auf „Heute“; heller geht der Zyklus weiter.
    private func period(_ c: GraphicsContext) {
        let x = Self.width / 2, base = Self.height - 6, step: CGFloat = 24
        let last = base - 10 - CGFloat(days - 1) * step
        c.stem(from: CGPoint(x: x, y: last), to: CGPoint(x: x, y: 8), color: Palette.stemSoft)
        c.stem(from: CGPoint(x: x, y: base), to: CGPoint(x: x, y: last))
        for index in 0..<days {
            let y = base - 10 - CGFloat(index) * step
            let side: CGFloat = index.isMultiple(of: 2) ? 1 : -1
            var twig = Path()
            twig.move(to: CGPoint(x: x, y: y + 5))
            twig.addQuadCurve(to: CGPoint(x: x + side * 17, y: y - 2), control: CGPoint(x: x + side * 8, y: y + 4))
            c.stem(twig, width: 2.2, color: Palette.stem)
            c.bloom(CGPoint(x: x + side * 26, y: y - 3), 12)
        }
    }
}

/// Zwei große Flächen: „Zyklus verfolgen“ mit der Blüte, „Kinderwunsch“ mit den fruchtbaren Tagen am Stiel.
struct GoalPicker: View {
    @Binding var goal: CycleSettings.Goal
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 12) {
            tile(.track, T("q.goal.track"), T("q.goal.track.sub"))
            tile(.conceive, T("q.goal.conceive"), T("q.goal.conceive.sub"))
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("me.goal"))
    }

    /// „Periode, Beschwerden, Stimmung“ als drei Zeilen, das Komma bleibt am Ende der Zeile.
    static func lines(_ list: String) -> [String] {
        let parts = list.components(separatedBy: ", ")
        return parts.enumerated().map { $0.offset < parts.count - 1 ? $0.element + "," : $0.element }
    }

    private func tile(_ value: CycleSettings.Goal, _ title: String, _ sub: String) -> some View {
        let isOn = goal == value, isLarge = typeSize.isAccessibilitySize
        let shape = RoundedRectangle(cornerRadius: Metrics.goal, style: .continuous)
        return Button {
            goal = value
            Haptics.tick()
        } label: {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title).font(Typo.section).foregroundStyle(Palette.ink)
                    // Jeder Begriff auf eigener Zeile: Im Fließtext trennte das iPhone lange Wörter.
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Self.lines(sub), id: \.self) { Text($0) }
                    }
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    Spacer(minLength: 12)
                    RadioMark(isOn: isOn)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                if !isLarge { GoalPicture(goal: value) }
            }
            .frame(maxWidth: .infinity, minHeight: isLarge ? 0 : 196, alignment: .leading)
            .clipShape(shape)
            .overlay { shape.strokeBorder(isOn ? Palette.action : Palette.line, lineWidth: isOn ? 2 : 1) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}

private struct GoalPicture: View {
    let goal: CycleSettings.Goal

    var body: some View {
        Canvas { c, size in
            let x: CGFloat = 74, bottom = size.height + 4
            if goal == .track {
                c.stem(from: CGPoint(x: x, y: bottom), to: CGPoint(x: x, y: 142), width: 6)
                c.bloom(CGPoint(x: x, y: 80), 54, count: 14)
            } else {
                c.stem(from: CGPoint(x: x, y: bottom), to: CGPoint(x: x, y: 72), width: 6)
                c.bloom(CGPoint(x: x, y: 36), 26, outline: true)
                // Wie auf „Heute“ und im Kalender: die hellblaue Fläche, darin je fruchtbarem Tag ein Punkt.
                let days = (0..<7).map { size.height - 14 - CGFloat($0) * 17 }
                c.fertileBand(x: x, from: days[6] - 13, to: days[0] + 13, width: 26)
                for y in days { c.dot(CGPoint(x: x, y: y), 7, color: Palette.fertile) }
            }
        }
        .frame(width: 148)
        .frame(minHeight: 196, maxHeight: .infinity)
        .accessibilityHidden(true)
    }
}

/// Begrüßung: Die Periode ist die volle Blüte, davor und danach liegen die Tage, an denen sie auch kommen könnte. Ohne
/// Zahlen, denn es gibt noch keine.
struct WelcomePicture: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei sehr großer Schrift und auf dem kleinen iPhone (SE) kleiner, damit Frage, Text und Knopf auf dem ersten Schirm stehen.
        let isShort: Bool = ReadableLayout.windowHeight < 700
        let scale: CGFloat = typeSize.isAccessibilitySize ? 0.55 : (isShort ? 0.78 : 1)
        Canvas { context, size in
            var c = context
            c.translateBy(x: (size.width - 393 * scale) / 2, y: 0)
            c.scaleBy(x: scale, y: scale)
            draw(c)
        }
        .frame(height: 404 * scale)
        .accessibilityHidden(true)
    }

    private func draw(_ c: GraphicsContext) {
        let x: CGFloat = 196
        var left = Path(), right = Path()
        left.move(to: CGPoint(x: x, y: 340))
        left.addCurve(to: CGPoint(x: 66, y: 262), control1: CGPoint(x: x, y: 288), control2: CGPoint(x: 66, y: 312))
        right.move(to: CGPoint(x: x, y: 340))
        right.addCurve(to: CGPoint(x: 330, y: 114), control1: CGPoint(x: x, y: 270), control2: CGPoint(x: 330, y: 290))
        c.stem(left, width: 4, color: Palette.stem)
        c.stem(right, width: 4, color: Palette.stem)
        c.stem(from: CGPoint(x: x, y: 400), to: CGPoint(x: x, y: 231), width: 7)
        c.bloom(CGPoint(x: 66, y: 212), 44, outline: true)
        c.bloom(CGPoint(x: x, y: 132), 92, count: 16)
        c.bloom(CGPoint(x: 330, y: 64), 44, outline: true)
    }
}
